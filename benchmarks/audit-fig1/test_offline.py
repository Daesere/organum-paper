"""Tests of the offline page's generator.  python3 test_offline.py [the built page]

With a page, also checks that the page itself is blind. Nothing here prints a verdict or a stratum of an item."""
import json
import re
import sys
from pathlib import Path

import build
import offline
import score
import split

SET = build.HERE / "set"
ITEMS, EXAMPLES, BY_HAND, ENGLISH = (offline.load(SET / f) for f in ("items.json", "examples.json", "parts.json", "translations.json"))


def quotes(i):
    return [q for r in i["records"] for q in r["quotes"]] + i["other_quotes"]


def test_places():
    t = offline.Text("𝛼 The ef\ufb01cacy was 1 . 5 % in pre-\n  treated and co-\noperative mice, 1,234 of them")
    cut = lambda s, **k: t.text[slice(*t.find(s, **k))]
    assert cut("efficacy was 1.5%") == "ef\ufb01cacy was 1 . 5 %"
    assert cut("in pretreated") == "in pre-\n  treated"
    assert cut("pre-treated") == "pre-\n  treated"
    assert t.find("not there") is None and t.find("the efficacy") is None and cut("the EFFICACY", fold=True)
    a, b = t.find("mice, 1,234 of them")
    assert t.text[slice(*t.number("1234", (a, b)))] == "1,234" and t.number("7", (a, b)) is None
    u = offline.Text("dose one, then the dose table: dose 5")
    assert u.find("dose") == (0, 4) and u.find("dose", near=[(30, 36)]) == (31, 35)
    v = offline.Text("it compares, at 5 MPa")
    assert v.find("MPa", fold=True) == (5, 8) and v.find("MPa", fold=True, whole=True) == (18, 21)
    assert t.out((2, 5)) == [3, 6]                      # a browser counts the first letter as two


def test_newlines_separate_fields():
    assert offline.assignments('{ a := "x\n b := y"\n  c := { d := 1\n e := 2 }, f := [1,\n 2] }') == \
        [("a", '"x\n b := y"'), ("c", "{ d := 1\n e := 2 }"), ("f", "[1,\n 2]")]


def test_every_item_reads():
    """Every part has a reading, every passage a place, every number of a record a place in its own passages."""
    for i in ITEMS:
        t = offline.Text(" and\n".join(quotes(i)) + "\n" + i["claim"])
        o = offline.page_item(i, BY_HAND.get(i["key"], {}), ENGLISH, t)
        assert bool(o["parts"]) == bool(i["theorem"]) and o["claim_at"]
        assert all(p["at"] for p in o["passages"]), i["n"]
        for r, shown in zip(i["records"], o["records"]):
            assert len(shown["rows"]) > 0 and not any(x["what"] == "the value" for x in shown["rows"] if x["lean"].startswith("{"))
            found = {w["say"] for x in shown["rows"] for w in x["where"]}
            wanted = set(offline.numbers(re.sub(r"(?s).*?:=", "", r["src"], count=1)))
            assert wanted <= found, (i["n"], r["name"], wanted - found)
    for e in EXAMPLES:
        assert offline.page_item(e, BY_HAND.get(e["key"], {}), {}, None)["parts"]


def test_translations_belong_to_quotes():
    assert set(ENGLISH) <= {q for i in ITEMS for q in quotes(i)}


def test_translated_papers():
    """One text for each page, in order, and nothing for a paper without a translation."""
    import tempfile
    full = sorted((SET / "full").glob("*.txt"))
    assert {f.stem for f in full} <= {i["key"].split(":")[0] for i in ITEMS}
    for f in full:
        n = len(re.findall(r"(?m)^=== \d+$", f.read_text()))
        assert len(offline.translated(f, [0] * n)) == n
    assert offline.translated(SET / "full" / "none.txt", [0]) is None
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "x.txt"
        for bad in ("=== 1\na\n", "=== 2\na\n=== 1\nb\n", "=== 1\na\n=== 2\n", "x\n=== 1\na\n=== 2\nb\n"):
            f.write_text(bad)
            try:
                offline.translated(f, [0, 5])
            except SystemExit:
                continue
            raise AssertionError(bad)


def test_an_export_is_scored():
    """The page's export has fields that score.py does not know; it must read it all the same (made-up answers)."""
    one = {"verdict": "not faithful", "reasons": ["theorem weaker"], "obstacle": None, "note": "", "seen": False, "later": True, "at": "2026-12-27T10:00:00.000Z"}
    ex = {"set": "fig1", "exported": "x", "answers": {i["key"]: one for i in ITEMS}}
    assert "INCOMPLETE" not in score.report(*score.rows_for(json.loads(json.dumps(ex))["answers"]))
    listed = [re.search(r"const REASONS=(\[.*?\]);", f.read_text())[1] for f in (build.HERE / "offline.html", SET / "index.html")]
    assert listed[0] == listed[1]                       # the same answers as on the hosted page


def test_two_sets_in_a_page():
    """A second set that comes as an export (text and sources.json, no Lean file): its own id, and its hashes are checked."""
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        sets = []
        for n, e in enumerate(EXAMPLES):
            pid, folder = f"arXiv_2611_{n:05d}", d / f"set{n}"
            (d / "papers" / pid).mkdir(parents=True)
            folder.mkdir()
            text = "\n".join([e["claim"], *quotes(e), *e.get("extra", [])]).encode()
            (d / "papers" / pid / "text.txt").write_bytes(text)
            files = {"set.json": {"id": f"s{n}", "title": f"Set {n}"}, "examples.json": EXAMPLES,
                     "items.json": [{**e, "n": 1, "key": f"{pid}:0", "account": None}],
                     "parts.json": {**{x["key"]: BY_HAND.get(x["key"], {}) for x in EXAMPLES}, f"{pid}:0": BY_HAND.get(e["key"], {})},
                     "sources.json": {pid: {"text_sha256": offline.sha(text), "url": "u", "tier": "latexSource", "hash_ok": True}}}
            for name, x in files.items():
                (folder / name).write_text(json.dumps(x))
            sets.append((folder, d, d))
        html, _ = offline.page(sets, "Both")
        got = json.loads(re.search(r'(?s)<script type="application/json" id="data">(.*?)</script>', html)[1])
        assert [s["id"] for s in got["sets"]] == ["s0", "s1"] and got["title"] == "Both"
        assert all(p["at"] for s in got["sets"] for i in s["items"] for p in i["passages"])
        (d / "papers" / "arXiv_2611_00001" / "text.txt").write_bytes(b"changed")
        for bad in (sets, [sets[0], sets[0]]):
            try:
                offline.page(bad)
            except SystemExit:
                continue
            raise AssertionError("built from a changed text, or with one set twice")


def test_an_export_of_two_sets_is_cut():
    one, two = {"set": "fig1", "exported": "x", "answers": {"a:0": {}}}, {"set": "other", "exported": "x", "answers": {"b:0": {}}}
    assert split.split({"exported": "x", "sets": [one, two]}) == {"fig1": one, "other": two}
    assert split.split(one) == {"fig1": one}


def test_the_page_is_blind(html=None):
    """No judge's words, no other paper's id, no name that sorts the items. The papers' own texts are left out of the search."""
    if html is None:
        return
    whole = json.loads(re.search(r'(?s)<script type="application/json" id="data">(.*?)</script>', html)[1])
    d = next(s for s in whole["sets"] if s["id"] == "fig1")       # ../audit-fig1b/check_page.py checks the Fig. 1b set
    assert [i["key"] for i in d["items"]] == [i["key"] for i in ITEMS]
    fields = {k for i in d["items"] for k in i}
    assert fields == {"key", "claim", "title", "date", "abstract", "doi", "why_no_theorem", "marks", "theorem", "account", "n", "paper",
                      "parts", "records", "others", "extra", "passages", "claim_at", "words"}, fields
    papers = d.pop("papers")
    assert {k for p in papers.values() for k in p} == {"id", "text", "pages", "note", "from", "tier", "pdf", "english"}
    text = build.norm(json.dumps(d, ensure_ascii=False))
    for word in ("judge-headline", "stratum", "gate judge", "headline judge", "\"passes"):
        assert word not in text.lower(), word
    reasons = {build.norm(r["why"]) for x in build.judged() for j in (x["gate"], x["headline"]) if j
               for r in j["verdict"]["records"] + [j["verdict"]["theorem"]] if len(r.get("why") or "") > 30}
    assert not any(r in text for r in reasons)
    for i in d["items"]:
        assert set(re.findall(r"W\d{6,}", json.dumps(i))) <= {i["paper"]}, i["n"]


if __name__ == "__main__":
    page = Path(sys.argv[1]).read_text() if len(sys.argv) > 1 else None
    for name, f in list(globals().items()):
        if name.startswith("test_"):
            f(page) if name == "test_the_page_is_blind" else f()
            print("ok" if page or name != "test_the_page_is_blind" else "no page given:", name)
