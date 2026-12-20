"""Draw papers from OpenAlex with a seed: the pool is the frame of Fig. 1 (targets item 12).

  UNPAYWALL_EMAIL=... python3 draw.py --seed 7 --n 20 --out ../dev.json [--exclude ../test.json ...] [--mailto ADDRESS]

Writes {"query", "seed", "drawn", "responses" (sha256 of each API page), "papers": [...]}, papers
in the sample's order. The live API changes as OpenAlex updates, so the same seed on another day
can draw other papers: the written file is the draw, and its sha256 goes in every run's manifest.

The frame is: works matching the filter above, so those where OpenAlex lists a PDF URL
(has_pdf_url), with an abstract of at least 150 words. arXiv and PMC copies carry such a URL in
all but about 1% of cases; those without one are outside the frame, since OpenAlex cannot OR two
filters. A paper with a short abstract is passed over. The first n others in the sample's order
are the draw. Each is fetched on the day of the draw (fetch.py; Unpaywall is its fallback); one
that cannot be fetched is listed under "unfetchable", counted and reported, and not replaced.
"""
import argparse
import datetime
import hashlib
import json
import os
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

import fetch

API = "https://api.openalex.org/works"
FILTER = "type:article,language:en,open_access.is_oa:true,has_abstract:true,has_pdf_url:true"
MIN_WORDS = 150


def abstract(inv):
    """OpenAlex gives abstracts as word -> positions."""
    if not inv:
        return ""
    words = sorted((p, w) for w, ps in inv.items() for p in ps)
    return " ".join(w for _, w in words)


def arxiv_id(work):
    for loc in work.get("locations") or []:
        for url in (loc.get("landing_page_url"), loc.get("pdf_url")):
            m = re.search(r"arxiv\.org/(?:abs|pdf)/([^\s?#]+?)(?:v\d+)?(?:\.pdf)?$", url or "")
            if m:
                return m.group(1)
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--n", type=int, required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--exclude", nargs="*", default=[], help="paper lists whose papers are never drawn again")
    ap.add_argument("--mailto", help="OpenAlex's polite pool asks for a contact address")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader" / "draw"))
    a = ap.parse_args()
    if not os.environ.get("UNPAYWALL_EMAIL"):
        sys.exit("set UNPAYWALL_EMAIL: Unpaywall is part of the fetch method, and so of the frame")
    lake = Path(a.data) / "lake"
    lake.mkdir(parents=True, exist_ok=True)
    excluded = set()
    for f in a.exclude:
        excluded |= {p["id"] for p in json.load(open(f))["papers"]}
    params = {"filter": FILTER, "sample": min(10000, max(200, 4 * a.n)), "seed": a.seed, "per_page": 200,
              "select": "id,doi,title,publication_date,abstract_inverted_index,locations"}
    if a.mailto:
        params["mailto"] = a.mailto
    papers, page, pages, unfetchable = [], 1, [], []
    while len(papers) + len(unfetchable) < a.n:
        url = API + "?" + urllib.parse.urlencode({**params, "page": page})
        raw = urllib.request.urlopen(url, timeout=120).read()
        pages.append({"page": page, "sha256": hashlib.sha256(raw).hexdigest()})
        rows = json.loads(raw)["results"]
        if not rows:
            sys.exit(f"sample exhausted after {len(papers) + len(unfetchable)} papers; raise the sample size")
        for w in rows:
            key = w["id"].rsplit("/", 1)[-1]
            text = abstract(w.get("abstract_inverted_index"))
            if key in excluded or len(text.split()) < MIN_WORDS:
                continue
            paper = {"id": key, "doi": w.get("doi"), "title": w.get("title"), "date": w.get("publication_date"),
                     "abstract": text, "arxiv": arxiv_id(w),
                     "pdf_urls": [l["pdf_url"] for l in w.get("locations") or [] if l.get("pdf_url")]}
            got, info = fetch.fetch_paper(paper, lake)
            if got is None:
                unfetchable.append({"id": key, "doi": w.get("doi"), "reason": info["reason"]})
            else:
                papers.append(paper)
            if len(papers) + len(unfetchable) == a.n:
                break
        page += 1
    q = {k: v for k, v in params.items() if k != "mailto"}
    json.dump({"query": API + "?" + urllib.parse.urlencode(q), "seed": a.seed,
               "drawn": datetime.date.today().isoformat(), "responses": pages,
               "note": "OpenAlex's live API changes daily: this file, not the seed, is the draw.",
               "unfetchable": unfetchable,
               "papers": papers},
              open(a.out, "w"), indent=1, ensure_ascii=False)
    print(f"{a.n} drawn, {len(papers)} fetched, {len(unfetchable)} unfetchable (not replaced) -> {a.out}")


if __name__ == "__main__":
    main()
