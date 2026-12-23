import Lewis2026

/-!
# Results.Words

The words the paper's results are stated in: what it means for a number to be
printed, a registry row as recorded, and the statistics of a list of predictions.
Core Lean only.
-/

namespace Organum.Results
open Organum

/-! ## Printed numbers -/

/-- the digits of a printed decimal as one whole number, and how many follow the
    point; signs, commas and any other mark are skipped. -/
def readDigits : List Char → Nat → Nat → Bool → Nat × Nat
  | [], v, d, _ => (v, d)
  | c :: cs, v, d, seen =>
    if c = '.' then readDigits cs v d true
    else if c.isDigit then readDigits cs (10 * v + (c.toNat - 48)) (if seen then d + 1 else d) seen
    else readDigits cs v d seen

/-- the value of a printed decimal such as "-0.026", and the size of its last digit. -/
def readDecimal (s : String) : Rat × Rat :=
  let r := readDigits s.toList 0 0 false
  let unit : Rat := 1 / (10 ^ r.2 : Nat)
  ((if s.toList.head? = some '-' then -1 else 1) * r.1 * unit, unit)

/-- x, rounded to the digits shown, prints as s: x is within half a unit of the
    last digit. A whole number printed in full is therefore exact. -/
def Prints (x : Rat) (s : String) : Prop :=
  let r := readDecimal s
  r.1 - r.2 / 2 ≤ x ∧ x ≤ r.1 + r.2 / 2

instance (x : Rat) (s : String) : Decidable (Prints x s) := by
  unfold Prints; infer_instance

/-- if both ends of an interval print as s, so does everything between them. -/
theorem prints_between {lo x hi : Rat} {s : String} (h1 : lo ≤ x) (h2 : x ≤ hi)
    (hl : Prints lo s) (hh : Prints hi s) : Prints x s :=
  ⟨Rat.le_trans hl.1 h1, Rat.le_trans h2 hh.2⟩

/-! ## A registry row -/

/-- the phases in the rows, by code. -/
def phases : List String := ["PHASE1+PHASE2", "PHASE2", "PHASE2+PHASE3", "PHASE3", "PHASE4"]

/-- one trial as its registry entry was read: the entry's number, the day its
    results were first posted (yyyymmdd), codes for phase, condition class and
    intervention type, and the posted two-sided 95% interval of its first primary
    outcome, as whole numbers over 10 ^ places; `ratio` says whether the null is
    1 (a ratio) or 0 (a difference). -/
structure Trial where
  nct          : Nat
  posted       : Nat
  phase        : Nat
  condition    : Nat
  intervention : Nat
  lo           : Int
  hi           : Int
  places       : Nat
  ratio        : Bool
  deriving DecidableEq

namespace Trial

/-- the posted interval as the paper's `PostedCI`. -/
def ci (t : Trial) : PostedCI :=
  ⟨t.lo / (10 ^ t.places : Nat), t.hi / (10 ^ t.places : Nat), if t.ratio then 1 else 0⟩

/-- the trial's outcome: whether its posted interval excludes the null. -/
def excluded (t : Trial) : Bool := excludesNull t.ci

end Trial

/-! ## Statistics of scored predictions -/

/-- the mean of a list of numbers (0 when empty). -/
def mean (l : List Rat) : Rat := if l.length = 0 then 0 else l.sum / l.length

end Organum.Results
