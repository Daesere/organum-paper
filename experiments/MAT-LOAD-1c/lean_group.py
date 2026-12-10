"""MAT-LOAD-1c, step 6: write one group's observations as Lean, with the coverage theorem on them.

Usage: python -I lean_group.py ROWS_JSON GROUP_KEY PROPERTY UNIT_TERM OUT.lean

The file holds the group's observations as `Organum.Obs` records (the unit in their type), the
source table, and a theorem that the conformal band built from any predictor and width on these
conditions is valid at the level 9 of 10, with `Organum.Conformal.band_valid`. The level is only
for the type-check: the experiment's own level is not fixed here.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "harness"))
from organum_harness import core  # noqa: E402


DERIVED = {
    "band_gap": "band gap from the MP electronic-structure calculation",
    "formation_energy": "formation energy per atom from the GGA/GGA+U total energy with MP2020 "
                        "corrections and the elemental references",
    "magnetic_moment": "total magnetisation normalised to a formula unit, from the MP magnetism "
                       "calculation",
}


def source_name(num, release, derived):
    """The source entry's name: the MP ID, the release, and that the value is derived."""
    return f"mp-{num}, Materials Project release {release}; derived: {derived}"


def source_locator(num):
    return f"https://next-gen.materialsproject.org/materials/mp-{num}"


def main(rows_path, key, prop, unit, out, sources_path):
    rows = [core.Row.from_dict(d) for d in json.loads(Path(rows_path).read_text())]
    g = core.fix_groups(rows, ["system"])
    ids = set(g.members[key])
    sub = sorted((r for r in rows if r.id in ids), key=lambda r: r.id)
    names = ["system"]
    conds = core._conditions(rows, names)
    labels = conds["system"][1]
    summ = json.loads(Path(sources_path).read_text())
    derived = DERIVED[prop]
    table = ",\n  ".join(f"{{ source := ⟨{r.source}⟩, name := {core._lean_str(source_name(r.source, summ['release'], derived))}, "
                         f"locator := {core._lean_str(source_locator(r.source))} }}" for r in sub)
    lines = ["import Organum", "", "/-!", f"# {prop}: the chemical system {key}", "",
             f"{len(sub)} observations, kind simulation, each attributed to its Materials Project ID",
             "and release in the source table.", "-/", "", f"namespace Group{prop.title().replace('_', '')}", "",
             "/-- The elements of the chemical system. -/", "inductive Label.system where",
             *[f"  | «{x}»" for x in labels], "  deriving DecidableEq, Repr", "",
             "/-- The conditions: the chemical system, as a finite set of elements. -/",
             "structure Feat where", "  system : Finset Label.system", "  deriving DecidableEq", "",
             "/-- The conditions fill the conditions slot of an observation. -/",
             "instance : Organum.Conditions Feat := ⟨⟩", "",
             "/-- The unit of every value. -/", f"def unit : Organum.U := {unit}", "",
             "/-- The named sources. -/", f"def sources : List Organum.SourceEntry := [\n  {table}\n]", "",
             core._lean_list("obs", sub, names).replace("Feat unit", "Feat unit").replace(
                 "Challenge.Label", "Label").replace("Finset Label", "Finset Label"),
             "/-- The group's cases as the coverage theorem takes them: conditions and value. -/",
             "def cases : List (Feat × Int) := obs.map fun o ↦ (o.conditions, o.value.v)", "",
             "/-- The level used for this type-check only. -/",
             "def level : Organum.Level := ⟨9, 10, by decide, by decide⟩", "",
             "/-- **The coverage theorem on this group.** For any predictor and width on these",
             "conditions fixed before the withheld cases are seen, the conformal band has likelihood",
             "at least the level, whatever the withheld cases of the group are, and in particular for",
             "the group's own cases. -/",
             "theorem covers (f : Feat → Int) (w : Feat → Nat) :",
             "    (Organum.DrawHypothesis.uniformAmongWithheld.likelihood",
             "      (Organum.Conformal.band level f w) cases).AtLeast level :=",
             "  Organum.Conformal.band_valid level f w cases", "",
             "/-- All observations are simulations. -/",
             "theorem all_simulation : ∀ o ∈ obs, o.kind = .simulation := by decide +kernel", "",
             f"end Group{prop.title().replace('_', '')}", "",
             f"#print axioms Group{prop.title().replace('_', '')}.covers",
             f"#print axioms Group{prop.title().replace('_', '')}.all_simulation", ""]
    Path(out).write_text("\n".join(lines).replace("Challenge.Label.system", "Label.system"))
    print(out, len(sub), "observations")


if __name__ == "__main__":
    main(*sys.argv[1:7])
