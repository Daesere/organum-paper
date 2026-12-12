"""Exact-duplicate words (MAT-READ-3i, 3j): what counts as a duplicate, that the definition pass only logs it, and the REUSE answer (with Lean)."""
import tempfile
from pathlib import Path

from organum_harness import duplicates, libindex, staged_3c, staged_new

OLD = """import Organum

namespace Old

namespace Error
/-- which set -/
inductive Set where
  | a
  | b
  deriving DecidableEq, Repr
end Error

/-- an error over a set -/
structure Error where
  /-- the set -/
  set : Error.Set
  deriving DecidableEq, Repr

instance : Organum.Property Error := ⟨⟩

/-- a gap -/
structure Gap where
  deriving DecidableEq, Repr

instance : Organum.Property Gap := ⟨⟩

/-- a material -/
structure Material where
  formula : String
  deriving DecidableEq, Repr

instance : Organum.Subject Material := ⟨⟩

end Old
"""


def word(name, body, slot="Property", helper=""):
    return (f"import Organum\n\nnamespace New\n\n{helper}/-- another docstring -/\nstructure {name} where\n{body}"
            f"  deriving DecidableEq, Repr\n\ninstance : Organum.{slot} {name} := ⟨⟩\n\nend New\n")


def helper(name, ctors):
    return f"namespace {name}\ninductive Kind where\n{ctors}  deriving DecidableEq, Repr\nend {name}\n\n"


WORDS = {
    "Spaced": word("Spaced", "  set   :\n    Spaced.Kind -- reworded\n", helper=helper("Spaced", "  | a\n  | b\n")),
    "OtherSet": word("OtherSet", "  set : OtherSet.Kind\n", helper=helper("OtherSet", "  | a\n  | c\n")),
    "Lattice": word("Lattice", ""),
    "Compound": word("Compound", "  formula : String\n", slot="Subject"),
    "Condition": word("Condition", "  formula : String\n", slot="Conditions"),
}


def index(fieldless=False):
    return duplicates.Index([("Old", OLD)] + [(n, t) for n, t in WORDS.items()]).groups(fieldless)


def test_groups():
    g = index()
    assert ["Old.Error", "New.Spaced"] in g                        # whitespace, comments, own name, helper's own name
    assert ["Old.Material", "New.Compound"] in g
    flat = [q for x in g for q in x]
    assert "New.OtherSet" not in flat                              # the helpers differ in a constructor
    assert "New.Condition" not in flat                             # same text, another slot
    assert "Old.Gap" not in flat and "New.Lattice" not in flat     # fieldless words stay apart
    assert ["Old.Gap", "New.Lattice"] in index(fieldless=True)     # the rule as written


def layer_with(d, *files):
    frozen = Path(d) / "frozen"
    (frozen / "Reading").mkdir(parents=True)
    (frozen / "order.json").write_text("[]")
    L = libindex.Work(frozen, Path(d) / "work")
    for m, t in files:
        ok, out = L.build(m, t)
        assert ok, out
    return L


def test_recorded_not_replaced():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD), ("NewC1", WORDS["Spaced"]), ("NewC2", WORDS["Lattice"]))
        a = {"qname": "New.Spaced", "module": "NewC1"}
        duplicates.record_duplicate(L, a, {"NewC1", "NewC2"})
        assert a == {"qname": "New.Spaced", "module": "NewC1", "duplicate_of": "Old.Error"} and L.text("NewC1") == WORDS["Spaced"], a
        b = {"qname": "New.Lattice", "module": "NewC2"}
        duplicates.record_duplicate(L, b, {"NewC2"})
        assert b == {"qname": "New.Lattice", "module": "NewC2"}


def test_unit_duplicate():
    p = {"dim": {"length": 1}, "mant": 1, "exp": -10, "factor": "1e-10", "pint": "angstrom"}
    mods = [("U1", staged_3c.unit_lean("Angstrom", "A", "a length", ["Å"], p)),
            ("U2", staged_3c.unit_lean("Ang", "B", "another text", ["angstrom"], p))]
    assert duplicates.Index(mods).groups() == [["A.Angstrom", "B.Ang"]]


class Model:
    """A stub definer. `answers[name]`: the replies for the concept `name`, in order (the last repeats); `seen`: the prompts."""
    def __init__(self, answers):
        self.answers, self.seen = {k: list(v) for k, v in answers.items()}, {}

    def json(self, *a):
        return []

    def call(self, *a, msgs):
        name = next(n for n in self.answers if f"the word `{n}`" in msgs[0]["content"])
        self.seen.setdefault(name, []).append(msgs[-1]["content"])
        return self.answers[name].pop(0) if len(self.answers[name]) > 1 else self.answers[name][0]


def props(*names):
    return [{"pid": f"k|{n}", "paper": "k", "name": n, "slot": "property", "description": "an error over a set", "depends_on": [], "sites": []}
            for n in names]


def test_definition_pass_logs_duplicates():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD))
        answers = {n: [f"```lean\n{WORDS[n]}```"] for n in ("Spaced", "Lattice")}
        state = Path(d) / "state.json"
        for _ in range(2):                                          # the second run resumes from the checkpoint
            log = staged_new.group_and_define(props("Spaced", "Lattice"), lambda pid: [], Model(answers), L, "New", "", state=state)
            assert [c["qname"] for c in log["concepts"]] == ["New.Spaced", "New.Lattice"] and log["defined"] == 2, log
            assert log["duplicates"] == [{"new": "New.Spaced", "of": "Old.Error"}] and log["reuses"] == [], log
            L.own = ["Old"]


def test_definer_sees_nearest_words_and_reuses():
    with tempfile.TemporaryDirectory() as d:
        L = layer_with(d, ("Old", OLD))
        m = Model({"Spaced": ["REUSE Old.Material", "REUSE `Old.Error`"], "Lattice": [f"```lean\n{WORDS['Lattice']}```"]})
        state = Path(d) / "state.json"
        log = staged_new.group_and_define(props("Spaced", "Lattice"), lambda pid: [], m, L, "New", "", state=state)
        first = m.seen["Spaced"][0]
        assert "- Old.Error: an error over a set" in first and "- Old.Gap: a gap" in first and "REUSE <full name" in first
        assert "- Old.Material" not in first                                              # another slot
        assert "is not one of the listed nearest words" in m.seen["Spaced"][1]            # a word outside the list is refused
        a, b = log["concepts"]
        assert a["qname"] == "Old.Error" and a["reuse"] == "Old.Error" and a["module"] == "Old" and "structure Error" in a["src"], a
        assert b["qname"] == "New.Lattice" and log["defined"] == 1 and [r["word"] for r in log["reuses"]] == ["Old.Error"], log
        assert not (L.work / "Reading" / f"{'NewC1'}.lean").exists()
        L.own = ["Old"]
        again = staged_new.group_and_define(props("Spaced", "Lattice"), lambda pid: [], Model({"Spaced": ["?"], "Lattice": ["?"]}),
                                            L, "New", "", state=state)
        assert [c["qname"] for c in again["concepts"]] == ["Old.Error", "New.Lattice"], again


def test_reuse_answer():
    assert staged_new.reuse_answer("REUSE Old.Error") == "Old.Error"
    assert staged_new.reuse_answer("```\nREUSE Old.Error\n```") == "Old.Error"
    assert staged_new.reuse_answer("I would REUSE Old.Error here") is None
    assert staged_new.reuse_answer("```lean\n-- REUSE Old.Error\n```") is None
