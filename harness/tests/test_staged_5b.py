"""MAT-READ-5b: the fill rules are in the prompt word for word, a paragraph naming two methods gives no block method, and the cut index
is what both stage-2 prompts carry. No model call."""
from organum_harness import staged_4b, staged_4c, staged_5b
from test_staged_4b import META, block, item, reader

TWO = "The SCAN gap is 1.1 eV and the MGGAC gap is 1.3 eV."
ONE = "The MGGAC gap is 1.3 eV."


def arm(tmp_path, **on):
    r = reader(tmp_path)
    r.__class__ = staged_5b.Reader5b
    r.trim = False
    for k, v in on.items():
        setattr(r, k, v)
    return r


def test_the_fill_rules_are_added_word_for_word_by_default(tmp_path):
    off, on = arm(tmp_path, fill=False).head("IDX"), arm(tmp_path).head("IDX")
    assert reader(tmp_path).fill and reader(tmp_path).own_method
    assert off == staged_4c.P2H % (arm(tmp_path).unit_block(), arm(tmp_path).methods or "(none found)", "IDX")
    assert on.count(staged_5b.FILL) == 1 and staged_5b.FILL not in off and on.replace("\n" + staged_5b.FILL + "\n", "") == off
    assert staged_5b.FILL.startswith("Subject is required: every value is about something;") and staged_5b.FILL.endswith(
        "for a value copied from cited work, the method word for 'as reported in the source'; none only if the paper says nothing about how it was obtained.")


def test_a_paragraph_naming_two_methods_sets_no_block_method(tmp_path):
    assert staged_5b.methods_named(TWO) == ["SCAN", "MGGAC"] and staged_5b.methods_named(ONE) == ["MGGAC"]
    assert staged_5b.methods_named("We obtain 1.34 eV from rMGGAC; the experimental value is 0.24 eV.") == ["rMGGAC", "experimental"]
    assert staged_5b.methods_named("The excitons were measured by magneto-PL.") == ["magneto-PL"]
    r = arm(tmp_path, own_method=True)
    r.paragraph = lambda base: {"P1": TWO, "P2": ONE, "T1": ""}[base]
    assert "method" not in r.without_method(block("P1.2")) and r.without_method(block("P2"))["method"] == META
    assert r.without_method(block("T1"))["method"] == META
    a, b = item("x1"), item("x2")
    r.block_id = lambda uid: "P1"
    r.merge_block(a, {"item": a["id"], "block": "P1", "words": {}}, {"P1": block("P1")})
    r.merge_block(b, {"item": b["id"], "block": "P1", "words": {"method": "Lib.Own"}}, {"P1": block("P1")})
    assert not a["s2"]["words"]["method"] and b["s2"]["words"]["method"] == "Lib.Own"
    off = arm(tmp_path, own_method=False)
    off.paragraph = r.paragraph
    assert off.without_method(block("P1"))["method"] == META


def test_the_defaults(tmp_path):
    r = reader(tmp_path)
    r.__class__ = staged_5b.Reader5b
    assert r.trim and not r.cut and r.fill and r.own_method and r.s2_model == staged_5b.SONNET
    assert staged_5b.ALTERNATIVES[0] not in r.head("IDX") and staged_4c.Reader4c.s2_model != staged_5b.SONNET
    assert staged_4b.VOTES == 3


def test_the_cut_index_is_in_both_prompts(tmp_path):
    r = arm(tmp_path, cut=True)
    r.index_for = lambda items, idx: f"NEAREST {r.index_n}"
    r.numbers_text = lambda b: "NUMBERS"
    for p in (r.block_prompt("", [], "WHOLE"), r.numbers_prompt("", [], "WHOLE", [])):
        assert "<index>\nNEAREST 40\n</index>" in p and "WHOLE" not in p
    whole = arm(tmp_path)
    whole.numbers_text = lambda b: "NUMBERS"
    assert "<index>\nWHOLE\n</index>" in whole.block_prompt("", [], "WHOLE")
