"""Exact-duplicate words (MAT-READ-3i): what counts as a duplicate, and the alias written at definition time (compiled with Lean)."""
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


def test_alias_compiles():
    with tempfile.TemporaryDirectory() as d:
        frozen = Path(d) / "frozen"
        (frozen / "Reading").mkdir(parents=True)
        (frozen / "order.json").write_text("[]")
        L = libindex.Work(frozen, Path(d) / "work")
        for m, t in (("Old", OLD), ("NewC1", WORDS["Spaced"]), ("NewC2", WORDS["Lattice"])):
            ok, out = L.build(m, t)
            assert ok, out
        a = {"qname": "New.Spaced", "module": "NewC1"}
        duplicates.alias_duplicate(L, a, "New", {"NewC1", "NewC2"})
        assert a["qname"] == "Old.Error" and a["alias"] == "New.Spaced" and "abbrev Spaced := _root_.Old.Error" in a["src"], a
        assert "New.Spaced" not in L.index_lines() and "Old.Error" in L.index_lines()
        b = {"qname": "New.Lattice", "module": "NewC2"}
        duplicates.alias_duplicate(L, b, "New", {"NewC2"})
        assert b == {"qname": "New.Lattice", "module": "NewC2"}
        ok, out = L.check("import Reading.NewC1\nexample : New.Spaced = Old.Error := rfl\nexample : Organum.Property New.Spaced := inferInstance\n")
        assert ok, out
        assert duplicates.Index([(m, L.text(m)) for m in L.modules()]).groups() == [["Old.Error", "New.Spaced"]]


def test_unit_alias():
    p = {"dim": {"length": 1}, "mant": 1, "exp": -10, "factor": "1e-10", "pint": "angstrom"}
    mods = [("U1", staged_3c.unit_lean("Angstrom", "A", "a length", ["Å"], p)),
            ("U2", staged_3c.unit_lean("Ang", "B", "another text", ["angstrom"], p))]
    assert duplicates.Index(mods).groups() == [["A.Angstrom", "B.Ang"]]
    known = staged_3c.known_units([{"concepts": [{"ok": True, "qname": "A.Angstrom", "symbols": s, "dim": p["dim"], "mant": 1, "exp": -10}]}
                                   for s in (["Å"], ["angstrom"])])
    assert known["A.Angstrom"]["symbols"] == ["Å", "angstrom"]


class Model:
    """Two concepts: the first duplicates Old.Error, the second is its own word."""
    def json(self, *a):
        return []

    def call(self, *a, msgs):
        name = "Spaced" if "`New.Spaced`" in msgs[0]["content"] or "New.Spaced" in msgs[0]["content"] else "Lattice"
        return f"```lean\n{WORDS[name]}```"


def test_definition_pass_aliases():
    with tempfile.TemporaryDirectory() as d:
        frozen = Path(d) / "frozen"
        (frozen / "Reading").mkdir(parents=True)
        (frozen / "order.json").write_text("[]")
        L = libindex.Work(frozen, Path(d) / "work")
        ok, out = L.build("Old", OLD)
        assert ok, out
        props = [{"pid": f"k|{n}", "paper": "k", "name": n, "slot": "property", "description": "x", "depends_on": [], "sites": []}
                 for n in ("Spaced", "Lattice")]
        state = Path(d) / "state.json"
        for _ in range(2):                                          # the second run resumes from the checkpoint
            log = staged_new.group_and_define(props, lambda pid: [], Model(), L, "New", "", state=state)
            assert [c["qname"] for c in log["concepts"]] == ["Old.Error", "New.Lattice"], log
            assert log["aliases"] == [{"new": "New.Spaced", "of": "Old.Error"}], log
            L.own = ["Old"]
