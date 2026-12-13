"""MAT-READ-4c: the rule is in the block prompt word for word, and an empty slot reads "none". No model call."""
from organum_harness import llm, staged_3d, staged_4b, staged_4c
from test_staged_4b import reader


def test_the_rule_is_in_the_constant_part_of_the_block_prompt(tmp_path):
    r = staged_4c.Reader4c.head(reader(tmp_path), "IDX")
    assert staged_4c.RULE in r and r.index(staged_4c.RULE) < r.index("<index>") and llm.CUT not in r
    assert staged_4c.RULE not in staged_4b.P2H and staged_4c.P2H.replace(staged_4c.RULE + "\n", "") == staged_4b.P2H


def test_an_empty_slot_is_none():
    assert staged_3d.shown("PUnit.unit", "PUnit") == staged_3d.shown("⟨⟩", "PUnit") == "none"
    assert staged_3d.shown("⟨⟩", "W3c.MGGACFunctional") == "W3c.MGGACFunctional"
