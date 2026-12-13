"""MAT-READ-4d: a concept named like a library word is shown that word and reuses it unless its doc comment says how it differs;
a retired word leaves the index but stays in the library. A stub definer (with Lean)."""
import tempfile
from pathlib import Path

from organum_harness import libindex, staged_new
from test_duplicates import Model, layer_with, OLD, word


def props(*names):
    return [{"pid": f"k|{n}", "paper": "k", "name": n, "slot": "property", "description": "a gap", "depends_on": [], "sites": []} for n in names]


def gap(name, doc):
    return "```lean\n" + word(name, "").replace("another docstring", doc) + "```"


def test_a_collision_is_reused_or_states_its_difference():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD))
        m = Model({"Gap2": ["REUSE Old.Gap"],
                   "Error2": [gap("Error2", "an error"), gap("Error2", "unlike Old.Error it takes no set")]})
        log = staged_new.group_and_define(props("Gap", "Error"), lambda pid: [], m, L, "New", "")
        assert "<same_name>\n- Old.Gap: a gap\n</same_name>" in m.seen["Gap2"][0]
        assert "does not say how it differs from `Old.Error`" in m.seen["Error2"][1]
        out = {c["concept"]: (c["outcome"], c["answer"]) for c in log["collisions"]}
        assert out == {"Gap2": ("reuse", "Old.Gap"), "Error2": ("differs", "unlike Old.Error it takes no set")}, out
        assert log["defined"] == 1


def test_a_file_never_accepted_leaves_the_layer():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD))
        log = staged_new.group_and_define(props("Gap"), lambda pid: [], Model({"Gap2": [gap("Gap2", "a gap")]}), L, "New", "")
        assert log["collisions"][0]["outcome"] == "not defined" and L.own == ["Old"]
        assert not (L.work / "Reading" / "NewC1.lean").exists()


def test_a_retired_word_leaves_the_index_not_the_library():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD))
        libindex.RETIRED["Old.Gap"] = "Old.Error"
        try:
            assert "| Old.Gap |" not in L.index_lines() and "| Old.Error |" in L.index_lines() and "Old.Gap" in L.words()
            m = Model({"Gap2": [gap("Gap2", "a gap")]})
            log = staged_new.group_and_define(props("Gap"), lambda pid: [], m, L, "New", "")
            assert "- Old.Gap" not in m.seen["Gap2"][0] and log["collisions"] == [] and log["defined"] == 1
        finally:
            libindex.RETIRED.clear()


def test_stem():
    assert libindex.stem("W3c.ExperimentalConditions2") == "ExperimentalConditions" == libindex.stem("W3b.ExperimentalConditions")
