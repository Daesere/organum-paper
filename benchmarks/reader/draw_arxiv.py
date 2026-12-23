"""Draw papers from arXiv with a seed: the frame of Fig. 1b, a narrower frame beside Fig. 1's.

  python3 draw_arxiv.py --seed 7 --n 150 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex \
      --window 2026-12-01 2026-12-21 --out ../test-1b-drawn.json

The frame, all fixed rules applied before any read:
- arXiv papers whose first version (v1) was submitted in the window, both days included, and whose
  primary category is one of --categories (cross-lists are listed by the API but left out);
- not withdrawn (no "withdrawn" in the arXiv comment), with an abstract of at least 150 words (Fig. 1's rule);
- not used before: no paper of any paper list under benchmarks/ (dev, test, audit) or of any run, matched
  by arXiv id, DOI and OpenAlex id;
- its v1 e-print is LaTeX source (fetch.py's first tier, tier "latexSource"); the bytes are kept, and the
  read fetches the same v1 e-print, so the text does not change if the paper is revised.

Each category's papers are listed in full (every API page's sha256 is recorded), sorted by id and shuffled
with the seed; the draw then takes one paper from each category in turn, in the order given, passing over
papers outside the frame, until n are drawn. freeze.py then keeps the first N with a scored claim, so
categories stay near equal but not exactly. Every paper passed over is counted, by category and reason,
under "funnel". The live API can change, so the written file, not the seed, is the draw.
"""
import argparse
import datetime
import hashlib
import json
import random
import re
import sys
import urllib.parse
import xml.etree.ElementTree as ET
from pathlib import Path

import fetch

API = "https://export.arxiv.org/api/query"
NS = {"a": "http://www.w3.org/2005/Atom", "x": "http://arxiv.org/schemas/atom",
      "o": "http://a9.com/-/spec/opensearch/1.1/"}
PAGE = 500
MIN_WORDS = 150
BENCH = Path(__file__).resolve().parent.parent
REASONS = ("primary_elsewhere", "outside_window", "already_used", "withdrawn", "short_abstract", "no_latex", "unfetchable")


def norm_arxiv(x):
    x = (x or "").strip()
    for p in ("arXiv:", "arxiv:", "https://arxiv.org/abs/", "http://arxiv.org/abs/"):
        if x.startswith(p):
            x = x[len(p):]
    return x.rsplit("v", 1)[0] if x[-1:].isdigit() and "v" in x.split(".")[-1] else x


def norm_doi(x):
    x = (x or "").strip().lower()
    for p in ("https://doi.org/", "http://doi.org/", "doi:"):
        if x.startswith(p):
            x = x[len(p):]
    return x


def pid(arxiv):
    """The paper's id: also its file and folder name (read.key_of leaves it as it is), e.g. arXiv_2612_01234."""
    return "arXiv_" + re.sub(r"\W", "_", arxiv)


def used(bench=BENCH):
    """Every paper benchmarks/ has seen: (ids, arXiv ids, DOIs)."""
    ids, arx, dois = set(), set(), set()
    for f in bench.rglob("*.json"):
        try:
            d = json.loads(f.read_text())
        except (ValueError, UnicodeDecodeError):
            continue
        for p in (d.get("papers") if isinstance(d, dict) and isinstance(d.get("papers"), list) else []):
            if isinstance(p, dict):
                ids.add(p.get("id"))
                arx.add(norm_arxiv(p.get("arxiv")))
                dois.add(norm_doi(p.get("doi")))
    for d in bench.glob("runs/*/papers/*"):
        ids.add(d.name)
    for x in list(ids):
        if isinstance(x, str) and x.startswith("arXiv:"):
            arx.add(norm_arxiv(x))
    return ids - {None, ""}, arx - {None, ""}, dois - {None, ""}


def entries(raw):
    """(total results, [entry dicts]) of one API page."""
    root = ET.fromstring(raw)
    total = int(root.findtext("o:totalResults", "0", NS))
    out = []
    for e in root.findall("a:entry", NS):
        url = e.findtext("a:id", "", NS)
        prim = e.find("x:primary_category", NS)
        out.append({"arxiv": norm_arxiv(url.rsplit("/abs/", 1)[-1]), "url": url,
                    "title": " ".join(e.findtext("a:title", "", NS).split()),
                    "abstract": " ".join(e.findtext("a:summary", "", NS).split()),
                    "published": e.findtext("a:published", "", NS)[:10],
                    "primary": prim.get("term") if prim is not None else None,
                    "comment": e.findtext("x:comment", "", NS) or "",
                    "doi": e.findtext("x:doi", None, NS)})
    return total, out


def listing(cat, window, pages):
    """Every paper the API lists for a category in the window, sorted by id; pages' sha256 appended to pages."""
    lo, hi = (d.replace("-", "") for d in window)
    q = f"cat:{cat} AND submittedDate:[{lo}0000 TO {hi}2359]"
    got, start, total = [], 0, None
    while total is None or start < total:
        url = API + "?" + urllib.parse.urlencode({"search_query": q, "start": start, "max_results": PAGE,
                                                  "sortBy": "submittedDate", "sortOrder": "ascending"})
        raw = fetch.get(url)
        pages.append({"category": cat, "start": start, "sha256": hashlib.sha256(raw).hexdigest()})
        total, rows = entries(raw)
        if not rows:
            break
        got += rows
        start += len(rows)
    return sorted({r["arxiv"]: r for r in got}.values(), key=lambda r: r["arxiv"]), q


def reason(r, cat, window, seen):
    ids, arx, dois = seen
    if r["primary"] != cat:
        return "primary_elsewhere"
    if not (window[0] <= r["published"] <= window[1]):
        return "outside_window"
    if (r["arxiv"] in arx or pid(r["arxiv"]) in ids
            or norm_doi(r["doi"]) in dois or f"10.48550/arxiv.{r['arxiv']}".lower() in dois):
        return "already_used"
    if "withdrawn" in r["comment"].lower():
        return "withdrawn"
    if len(r["abstract"].split()) < MIN_WORDS:
        return "short_abstract"
    return None


def latex(r, lake):
    """(None, info) if the v1 e-print is LaTeX source and kept in the lake, else (reason, info)."""
    url = f"https://arxiv.org/e-print/{r['arxiv']}v1"
    try:
        raw = fetch.get(url)
    except Exception as e:      # noqa: BLE001
        return "unfetchable", {"url": url, "error": str(e)[:200]}
    _, tier = fetch.to_text(raw)
    if tier != "latexSource":
        return "no_latex", {"url": url, "tier": tier}
    (lake / fetch.sha(raw)).write_bytes(raw)
    return None, {"url": url, "tier": tier, "raw_sha256": fetch.sha(raw)}


def draw(cats, window, seed, n, lake, seen, list_fn=listing, latex_fn=latex):
    pages, queries, funnel, order = [], {}, {}, {}
    for c in cats:
        rows, queries[c] = list_fn(c, window, pages)
        random.Random(f"{seed}:{c}").shuffle(rows)
        order[c] = rows
        funnel[c] = {"listed": len(rows), **{k: 0 for k in REASONS}, "drawn": 0}
    papers, unfetchable, at = [], [], {c: 0 for c in cats}
    while len(papers) < n:
        progressed = False
        for c in cats:
            if len(papers) == n:
                break
            while at[c] < len(order[c]):
                r = order[c][at[c]]
                at[c] += 1
                why = reason(r, c, window, seen)
                info = None
                if why is None:
                    why, info = latex_fn(r, lake)
                if why:
                    funnel[c][why] += 1
                    if why == "unfetchable":
                        unfetchable.append({"id": pid(r["arxiv"]), "reason": info["error"]})
                    continue
                funnel[c]["drawn"] += 1
                papers.append({"id": pid(r["arxiv"]), "doi": r["doi"], "title": r["title"],
                               "date": r["published"], "abstract": r["abstract"], "arxiv": f"{r['arxiv']}v1",
                               "category": c, "pdf_urls": [], "eprint": info})
                progressed = True
                break
        if not progressed:
            sys.exit(f"the frame is exhausted after {len(papers)} papers: widen the window or lower n")
    for c in cats:
        funnel[c]["not_reached"] = len(order[c]) - at[c]
    return {"script": "draw_arxiv.py", "categories": cats, "window": list(window), "seed": seed,
            "queries": queries, "responses": pages, "funnel": funnel, "unfetchable": unfetchable, "papers": papers}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--n", type=int, required=True, help="papers drawn (freeze.py --n-papers keeps the first N with a claim)")
    ap.add_argument("--categories", nargs="+", required=True)
    ap.add_argument("--window", nargs=2, required=True, metavar=("FROM", "TO"), help="v1 submission dates, YYYY-MM-DD")
    ap.add_argument("--out", required=True)
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader" / "draw"))
    a = ap.parse_args()
    for d in a.window:
        datetime.date.fromisoformat(d)
    if a.window[1] >= datetime.date.today().isoformat():
        sys.exit("the window must close before the draw (its last day must be before today)")
    lake = Path(a.data) / "lake"
    lake.mkdir(parents=True, exist_ok=True)
    out = draw(a.categories, tuple(a.window), a.seed, a.n, lake, used())
    out["drawn"] = datetime.date.today().isoformat()
    out["note"] = "arXiv's API can change: this file, not the seed, is the draw."
    Path(a.out).write_text(json.dumps(out, indent=1, ensure_ascii=False))
    print(json.dumps(out["funnel"], indent=1))
    print(f"{len(out['papers'])} papers drawn -> {a.out}")


if __name__ == "__main__":
    main()
