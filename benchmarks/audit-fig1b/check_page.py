"""Check that a built Fig. 1b audit page is blind, without saying anything about the run's decisions.

  python3 check_page.py fig1b-audit.html --set set --run ~/organum-data/reader/fig1b

Checks (on the set whose id is the one in --set's set.json, when the page holds several): the page holds exactly the set's items, in the set's order; its items and papers carry only the fields the page
shows; no judge's words appear outside the papers' own texts (no file name of a verdict, no "passes", and no sentence
of any judge's reasons, read from the run); no other arXiv paper's id appears in an item. On a failure it names the
check only, never the item, the claim or the words found, so running it unblinds nothing. Exit 0 if all hold.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ITEM_FIELDS = {"key", "claim", "title", "date", "abstract", "doi", "why_no_theorem", "marks", "theorem", "account", "n",
               "paper", "parts", "records", "others", "extra", "passages", "claim_at", "words"}
PAPER_FIELDS = {"id", "text", "pages", "note", "from", "tier", "pdf", "english"}
WORDS = ("judge-headline", "judge.json", "stratum", "gate judge", "headline judge", "\"passes")
ARXIV = re.compile(r"(?<![A-Za-z0-9])arXiv_\d{4}_\d{4,5}(?!\d)")


def norm(s):
    return " ".join(str(s).split())


def reasons(run):
    """Every judge's reason longer than 30 characters, from the run's verdict files (never printed)."""
    out = set()
    for f in list(run.glob("papers/*/judge.json")) + list(run.glob("papers/*/judge-headline.json")):
        for c in json.loads(f.read_text()).get("claims") or []:
            v = c.get("verdict") or {}
            for r in (v.get("records") or []) + [v.get("theorem") or {}] + (v.get("not_stated_marks") or []):
                w = norm(r.get("why") or "") if isinstance(r, dict) else ""
                if len(w) > 30:
                    out.add(w)
    return out


def check(html, items, run, set_id=None):
    """The page's data block is either one set ({"items", "papers", ...}) or several
    ({"title", "examples", "sets": [{"id", "title", "about", "items", "papers"}, ...]}); then the set whose id is
    set_id is checked, and the judges' reasons are looked for everywhere outside the papers' texts."""
    d = json.loads(re.search(r'(?s)<script type="application/json" id="data">(.*?)</script>', html)[1])
    failed = []
    if "sets" in d:
        mine = [s for s in d["sets"] if s.get("id") == set_id]
        if len(mine) != 1:
            return ["the page has no set (or more than one) with this set's id"]
        s = mine[0]
        for other in d["sets"]:
            other.pop("papers", None) if other is not s else None
        papers = s.pop("papers")
    else:
        s = d
        papers = d.pop("papers")
    if [i["key"] for i in s["items"]] != [i["key"] for i in items]:
        failed.append("the page's items are not the set's, in the set's order")
    if not {k for i in s["items"] for k in i} <= ITEM_FIELDS:
        failed.append("an item carries a field the page does not show")
    if not {k for p in papers.values() for k in p} <= PAPER_FIELDS:
        failed.append("a paper carries a field the page does not show")
    mine_text = norm(json.dumps({k: v for k, v in s.items() if k != "examples"}, ensure_ascii=False))
    if any(w in mine_text.lower() for w in WORDS):
        failed.append("a word of the pipeline's decisions appears outside the papers' texts")
    why = reasons(run)
    if not why:
        failed.append("no judge's reason found in the run folder (wrong --run?), so that check could not be made")
    elif any(r in norm(json.dumps(d, ensure_ascii=False)) for r in why):
        failed.append("a judge's reason appears outside the papers' texts")
    if any(set(ARXIV.findall(json.dumps(i))) - {i["paper"]} for i in s["items"]):
        failed.append("an item names another arXiv paper")
    return failed


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("page", type=Path)
    ap.add_argument("--set", type=Path, required=True)
    ap.add_argument("--run", type=Path, required=True)
    a = ap.parse_args()
    set_id = json.loads((a.set / "set.json").read_text()).get("id")
    failed = check(a.page.read_text(), json.loads((a.set / "items.json").read_text()), a.run.expanduser(), set_id)
    for f in failed:
        print("FAILED:", f)
    print("page is blind: every check holds" if not failed else f"{len(failed)} check(s) failed")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
