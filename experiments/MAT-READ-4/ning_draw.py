"""MAT-READ-4b step 3 (approved by Thomas in the 4b brief): draw the dev set from Ning et al.'s 200 papers, seed 0: 5 papers with
a band gap in the hand annotation and 5 without. The annotation is read only to tell which papers have one. Nothing but the 10
drawn ids is printed or written: no other paper's flag, value or sentence, and no counts per group.

  python3 -I ning_draw.py <clone of wenkaining/Bandgap-Extraction-Comparison>

The annotation used is HOME_arxiv/manual_arxiv.xlsx (our readers take the arXiv versions). A paper "has a gap" when a row of
it has a number in the value column."""
import random
import re
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
NS = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"


def sheet_rows(path):
    """Rows of the first sheet as {column letters: text}."""
    z = zipfile.ZipFile(path)
    shared = ["".join(t.text or "" for t in si.iter(NS + "t")) for si in ET.fromstring(z.read("xl/sharedStrings.xml"))] \
        if "xl/sharedStrings.xml" in z.namelist() else []
    first = sorted(n for n in z.namelist() if re.fullmatch(r"xl/worksheets/sheet\d+\.xml", n))[0]
    for row in ET.fromstring(z.read(first)).iter(NS + "row"):
        out = {}
        for c in row.iter(NS + "c"):
            v = c.find(NS + "v")
            text = "".join(t.text or "" for t in c.iter(NS + "t")) if v is None else (shared[int(v.text)] if c.get("t") == "s" else v.text)
            out[re.sub(r"\d", "", c.get("r", ""))] = (text or "").strip()
        yield out


def key(x: str) -> str:
    return re.sub(r"[^a-z0-9]", "", x.lower().removesuffix(".pdf").removesuffix(".txt"))


def main(repo: str):
    papers = [line.split("\t") for line in (HERE / "ning_list.tsv").read_text().splitlines()[1:]]
    by_key = {}
    for index, doi, arxiv in papers:
        for k in (key(doi), key(arxiv), key(f"{index}_{doi}")):
            by_key[k] = index
    rows = sheet_rows(Path(repo) / "HOME_arxiv" / "manual_arxiv.xlsx")
    head = next(rows)
    name = {col: title.lower() for col, title in head.items()}
    ident = [c for c, t in name.items() if "doi" in t or "arxiv" in t or "file" in t or "paper" in t]
    value = [c for c, t in name.items() if "value" in t or "gap" in t]
    if not ident or not value:
        sys.exit(f"columns not found; header row: {list(head.values())}")
    has, current, unmatched, total = set(), None, 0, 0
    for r in rows:
        found = [by_key[key(r[c])] for c in ident if r.get(c) and key(r[c]) in by_key]
        if found:
            current = found[0]
        elif any(r.get(c) for c in ident):
            current, unmatched, total = None, unmatched + 1, total + 1
            continue
        total += 1
        if current and any(re.search(r"\d", r.get(c, "")) for c in value):      # an empty identifier cell repeats the one above
            has.add(current)
    if unmatched > total / 10:
        sys.exit(f"{unmatched} of {total} rows name a paper that is not in the list; identifier columns: {[name[c] for c in ident]}")
    rng = random.Random(0)
    ids = sorted((p for p in papers if p[0] in has), key=lambda p: int(p[0])), sorted((p for p in papers if p[0] not in has), key=lambda p: int(p[0]))
    drawn = sorted(rng.sample(ids[0], 5) + rng.sample(ids[1], 5), key=lambda p: int(p[0]))
    out = "index\tdoi\tarxiv_id\n" + "".join("\t".join(p) + "\n" for p in drawn)
    (HERE / "ning_dev.tsv").write_text(out)
    print(out + f"(rows that name no listed paper: {unmatched})")


if __name__ == "__main__":
    main(sys.argv[1])
