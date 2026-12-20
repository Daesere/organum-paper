"""The seed sources, fetched the same way every time.

  python3 seeds.py --sources ../seed-sources.json --out ../seeds.json [--pin]

seed-sources.json pins each source: a fixed URL of one edition, the sha256 of its bytes, the
pages read (for a PDF) and the claims to read in it (or an "abstract" passage for the tagger):

  {"sources": [{"id": "seed_book_ch2", "url": "https://.../book-2e.pdf", "sha256": "<64 hex>",
                "pages": [31, 58], "claims": ["..."]}]}

Each URL is downloaded, its bytes must match the pinned sha256 (else nothing is written), and
the text comes from fetch.py's rule (to_text). The texts go to ~/organum-data/reader/seeds/ and
seeds.json lists them for `read.py --grow`. With --pin, a source with no sha256 yet gets the
one just downloaded, written back into seed-sources.json; check that edition before committing.
"""
import argparse
import json
from pathlib import Path

import fetch

TEXTS = Path.home() / "organum-data" / "reader" / "seeds"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sources", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--pin", action="store_true", help="record the sha256 of sources that have none")
    a = ap.parse_args()
    spec = json.load(open(a.sources))
    TEXTS.mkdir(parents=True, exist_ok=True)
    raws, papers, bad = {}, [], []
    for s in spec["sources"]:
        if s["url"] not in raws:
            raws[s["url"]] = fetch.get(s["url"])
        raw = raws[s["url"]]
        got = fetch.sha(raw)
        if not s.get("sha256"):
            if not a.pin:
                bad.append(f"{s['id']}: no pinned sha256 (downloaded {got}); run with --pin")
                continue
            s["sha256"] = got
        if s["sha256"] != got:
            bad.append(f"{s['id']}: bytes are {got}, pinned {s['sha256']}: the source changed")
            continue
        text, tier = fetch.to_text(raw, s.get("pages"))
        path = TEXTS / f"{s['id']}.txt"
        path.write_text(text)
        p = {"id": s["id"], "text_path": str(path),
             "source": {"url": s["url"], "raw_sha256": got, "pages": s.get("pages"), "tier": tier}}
        p.update({k: s[k] for k in ("claims", "abstract") if k in s})
        papers.append(p)
    if bad:
        raise SystemExit("\n".join(bad))
    if a.pin:
        json.dump(spec, open(a.sources, "w"), indent=1, ensure_ascii=False)
    json.dump({"sources": a.sources, "sources_sha256": fetch.sha(Path(a.sources).read_bytes()), "papers": papers},
              open(a.out, "w"), indent=1, ensure_ascii=False)
    print(f"{len(papers)} seed entries -> {a.out}")


if __name__ == "__main__":
    main()
