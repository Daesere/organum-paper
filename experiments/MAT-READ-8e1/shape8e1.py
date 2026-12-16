"""MAT-READ-8e1 step 1 (no model): append `shape` and `SameShape` to each 8e0 block file and compile.
`SameShape b real`: b and real are equal once every record's value is removed (value field, upper end of a range, plusMinus, sd value).
Writes ~/organum-data/mat-read-8e1/.../block.lean.
  python3 -u shape8e1.py"""
import re
import lib8e1 as L

FIXED = ("InputRecord", "SettingRecord", "CostOrderingReport", "ReportedComparison", "VerbalFinding", "InputReport")  # records with no value field
TAIL = "Organum.Source × Organum.Kind × List Organum.ObsId"

HEAD = """
namespace Shape
/-- A record without its value. -/
class Shp (α : Type) (β : outParam Type) where
  s : α → β
def extTag {u : Organum.U} : Organum.Extent u → Nat
  | .exact => 0 | .range _ => 1 | .below => 2 | .above => 3
instance {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ] [Organum.ObsMethod μ] {u : Organum.U} :
    Shp (Organum.Obs σ π γ μ u) (Organum.ObsId × σ × π × γ × μ × Organum.Source × Organum.Kind × List Organum.ObsId × Nat) :=
  ⟨fun o => (o.id, o.subject, o.property, o.conditions, o.method, o.source, o.kind, o.derivedFrom, extTag o.extent)⟩
instance {α β : Type} [Shp α β] : Shp (List α) (List β) := ⟨fun l => l.map Shp.s⟩
instance {α β : Type} [Shp α β] : Shp (Option α) (Option β) := ⟨fun l => l.map Shp.s⟩
"""
EXTRA = {
    "structure Numeric": """instance {σ π γ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ] {u : Organum.U} :
    Shp (Shared.Numeric σ π γ u) ((Organum.ObsId × σ × π × γ × Shared.Technique × Organum.Source × Organum.Kind × List Organum.ObsId × Nat) × Bool × Bool) :=
  ⟨fun n => (Shp.s n.obs, n.plusMinus.isSome, n.approximate)⟩
""",
    "structure Categorical": """instance {σ γ β : Type} [Organum.Subject σ] [Organum.Conditions γ] :
    Shp (Shared.Categorical σ γ β) (Organum.ObsId × σ × γ × Shared.Technique × Organum.Source × Organum.Kind × List Organum.ObsId) :=
  ⟨fun c => (c.id, c.subject, c.conditions, c.method, c.source, c.kind, c.derivedFrom)⟩
""",
    "structure Reported (": """instance {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ] [Organum.ObsMethod μ] :
    Shp (Shared.Reported σ π γ μ) (Organum.U × (Organum.ObsId × σ × π × γ × μ × Organum.Source × Organum.Kind × List Organum.ObsId × Nat) × Bool) :=
  ⟨fun r => (r.unit, Shp.s r.obs, r.approximate)⟩
""",
    "structure TaskScores": """abbrev ObsShape := Organum.ObsId × Shared.Model × Shared.ScoreProperty × Shared.EvalConditions × Shared.EvalMethod × Organum.Source × Organum.Kind × List Organum.ObsId × Nat
instance {u : Organum.U} : Shp (Shared.Score u) (ObsShape × Option ObsShape) := ⟨fun s => (Shp.s s.value, Shp.s s.sd)⟩
instance : Shp Shared.TaskScores (Shared.Dataset × Shared.Metric × Organum.U × List (ObsShape × Option ObsShape)) :=
  ⟨fun t => (t.dataset, t.metric, t.unit, Shp.s t.scores)⟩
""",
}


def fields(src, ns):
    body = re.search(r"(?ms)^namespace " + ns + r"\b.*?^structure Block[^\n]*where\n(.*?)^(?:def |abbrev |/-- The paper|/-! )", src).group(1)
    body = L.nocomments(body)
    return [(m.group(1), " ".join(m.group(2).split())) for m in re.finditer(r"(?ms)^  (\w+) :(.*?)(?=^  \w+ :|^\s*deriving|\Z)", body)]


def build(p):
    src = (L.d0(p) / "block.lean").read_text()
    code = HEAD + "".join(v for k, v in EXTRA.items() if k in src) + "end Shape\n"
    log = {}
    for ns, _ in L.claims(p):
        fs = fields(src, ns)
        parts = [f"b.{n}" if t == "SupportedLayer" or any(x in t for x in FIXED) else f"Shape.Shp.s b.{n}" for n, t in fs]
        log[ns] = {"fields": len(fs), "kept_whole": [n for (n, _), x in zip(fs, parts) if x.startswith("b.")]}
        first = next(n for (n, _), x in zip(fs, parts) if x.startswith("Shape"))
        code += (f"\nnamespace {ns}\ndef shape (b : Block) :=\n  ({', '.join(parts)})\n"
                 f"def SameShape (b real : Block) : Prop := shape b = shape real\n"
                 f"example : SameShape block block := rfl\nend {ns}\n")
    return src + "\n" + code, log


if __name__ == "__main__":
    for p in L.PAPERS:
        full, log = build(p)
        ok, out, to = L.compile_(full)
        print(p, "compiles", ok, log)
        if not ok: print(out[:3000])
        (L.d1(p) / "block.lean").write_text(full)
