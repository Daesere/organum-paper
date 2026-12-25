import LoopTests.RowRun
/-! The words and the requirement of the full run. Written by `run.py draw`; certified by a person before the run. -/
namespace Organum.LoopTests.Run

/-- the groups of a medicine that did better and whose serious events are known. -/
def good (t : List Group) (d : String) : List Group :=
  t.filter (fun a => a.drug == d && a.better == some true && a.events.isSome && a.patients.isSome)
/-- in how many different trials it has such a group. -/
def trialsIn (t : List Group) (d : String) : Nat := ((good t d).map (·.trial)).eraseDups.length
/-- patients with a serious adverse event in those groups together, and patients at risk. -/
def ev (t : List Group) (d : String) : Nat := ((good t d).map (·.events.getD 0)).sum
def pa (t : List Group) (d : String) : Nat := ((good t d).map (·.patients.getD 0)).sum
/-- the medicines compared. -/
def options : List String := ["dulaglutide", "linagliptin", "tirzepatide"]

/-- THE REQUIREMENT on a list of records t: d is one of the options, each option did better in at least 2 trials,
    and d has a lower share of patients with a serious adverse event than each of the others. -/
def Req (t : List Group) (d : String) : Prop :=
  d ∈ options ∧ (∀ e ∈ options, 2 ≤ trialsIn t e) ∧ ∀ e ∈ options, e ≠ d → ev t d * pa t e < ev t e * pa t d
instance (t : List Group) (d : String) : Decidable (Req t d) := by unfold Req; infer_instance

/-- THE RULE for new records: any group on one of the options, posted by the closing date. -/
def allowed (a : Group) : Bool := options.contains a.drug && decide (a.posted ≤ 20220112)
end Organum.LoopTests.Run
