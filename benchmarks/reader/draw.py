"""Draw papers from OpenAlex with a seed: the pool is the frame of Fig. 1 (targets item 12).

  UNPAYWALL_EMAIL=... python3 draw.py --seed 7 --n 20 --out ../dev.json [--exclude ../test.json ...] [--mailto ADDRESS]

Writes {"query", "seed", "drawn", "responses" (sha256 of each API page), "papers": [...]}, papers
in the sample's order. The live API changes as OpenAlex updates, so the same seed on another day
can draw other papers: the written file is the draw, and its sha256 goes in every run's manifest.

The frame is: the filter above, an abstract of at least 150 words, and an open full text that
fetch.py's method gets on the day of the draw. A paper with a short abstract is passed over; one
with no open full text by that method is listed under "outside_frame" and counted. The draw goes
on in the same seeded order until n papers are fetchable, so the n are a uniform draw from the
frame.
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
FILTER = "type:article,language:en,open_access.is_oa:true,has_abstract:true"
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
    papers, page, pages, outside = [], 1, [], []
    while len(papers) < a.n:
        url = API + "?" + urllib.parse.urlencode({**params, "page": page})
        raw = urllib.request.urlopen(url, timeout=120).read()
        pages.append({"page": page, "sha256": hashlib.sha256(raw).hexdigest()})
        rows = json.loads(raw)["results"]
        if not rows:
            sys.exit(f"sample exhausted after {len(papers)} papers; raise the sample size")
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
                outside.append({"id": key, "doi": w.get("doi"), "reason": info["reason"]})
                continue
            papers.append(paper)
            if len(papers) == a.n:
                break
        page += 1
    q = {k: v for k, v in params.items() if k != "mailto"}
    json.dump({"query": API + "?" + urllib.parse.urlencode(q), "seed": a.seed,
               "drawn": datetime.date.today().isoformat(), "responses": pages,
               "note": "OpenAlex's live API changes daily: this file, not the seed, is the draw.",
               "outside_frame": outside,
               "papers": papers},
              open(a.out, "w"), indent=1, ensure_ascii=False)
    print(f"{len(papers)} papers, {len(outside)} outside the frame (no open full text by this method) -> {a.out}")


if __name__ == "__main__":
    main()
