import LoopTests.RowAll
import LoopTests.Data.All_data
/-! The words of the Haiku comparison. They work on a list of rows, so one question can be asked of a short or a long table. -/
namespace Organum.LoopTests.All

/-- every row, in a shuffled order. -/
def everyRow : List Result := all_data.value

/-- the group did better than its comparison group, as its source shows. Unknown: no. -/
def _root_.Organum.LoopTests.Result.didBetter (r : Result) : Bool := r.better == some true
/-- at least 100 patients at risk. Unknown: no. -/
def _root_.Organum.LoopTests.Result.large (r : Result) : Bool := match r.patients with | some n => decide (100 ≤ n) | none => false
/-- serious events were no more frequent than in the comparison group. Any unknown count: no. -/
def _root_.Organum.LoopTests.Result.noMoreHarm (r : Result) : Bool :=
  match r.events, r.patients, r.compEvents, r.compPatients with
  | some s, some n, some c, some m => decide (s * m ≤ c * n)
  | _, _, _, _ => false

/-- the rows that meet P and whose serious events and patients are known. -/
def kept (t : List Result) (P : Result → Bool) : List Result := t.filter (fun r => P r && r.events.isSome && r.patients.isSome)
/-- those rows of one medicine. -/
def rowsOf (t : List Result) (P : Result → Bool) (d : String) : List Result := (kept t P).filter (·.drug == d)
/-- in how many different trials the medicine has such a row. -/
def trials (t : List Result) (P : Result → Bool) (d : String) : Nat := ((rowsOf t P d).map (·.trial)).eraseDups.length
/-- patients with a serious event in those rows together. -/
def harmed (t : List Result) (P : Result → Bool) (d : String) : Nat := ((rowsOf t P d).map (·.events.getD 0)).sum
/-- patients at risk in those rows together. -/
def atRisk (t : List Result) (P : Result → Bool) (d : String) : Nat := ((rowsOf t P d).map (·.patients.getD 0)).sum
/-- the medicines with such a row, once each. -/
def names (t : List Result) (P : Result → Bool) : List String := ((kept t P).map (·.drug)).eraseDups
end Organum.LoopTests.All
