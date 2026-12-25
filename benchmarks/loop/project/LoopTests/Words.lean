import LoopTests.Row
import LoopTests.Data.Arms_data
namespace Organum.LoopTests
/-- the records of the test. -/
def table : List Arm := arms_data.value

/-- serious events were no more frequent than in the comparison arm. Any unknown count: no. -/
def Arm.noMoreHarm (a : Arm) : Bool :=
  match a.events, a.patients, a.compEvents, a.compPatients with
  | some s, some n, some c, some m => decide (s * m ≤ c * n)
  | _, _, _, _ => false

/-- the posted interval shows it did better, and its own serious events are known. Unknown: no. -/
def Arm.counts (a : Arm) : Bool := a.better == some true && a.events.isSome && a.patients.isSome

/-- at least n patients at risk. Unknown: no. -/
def Arm.atLeast (n : Nat) (a : Arm) : Bool := match a.patients with | some m => decide (n ≤ m) | none => false

/-- the arms of a drug that count and meet condition P. -/
def arms (P : Arm → Bool) (d : String) : List Arm := table.filter (fun a => a.drug == d && a.counts && P a)

/-- in how many different trials the drug has such an arm. -/
def trials (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.trial)).eraseDups.length

/-- patients with a serious event in those arms together, and patients at risk. -/
def harmed (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.events.getD 0)).sum
def atRisk (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.patients.getD 0)).sum

/-- the mean gain of those arms, each arm counted once. 0 if there are none. -/
def meanGain (P : Arm → Bool) (d : String) : Rat := ((arms P d).map (·.gain)).sum / (arms P d).length

/-- an arm's serious events, in percent of its patients at risk. -/
def Arm.harm (a : Arm) : Rat := 100 * (a.events.getD 0 : Rat) / (a.patients.getD 0 : Rat)

/-- an answer: a name that meets the request, or `none` when no name does. -/
def Solves (Meets : String → Prop) : Option String → Prop
  | some d => Meets d
  | none => ∀ d, ¬ Meets d
end Organum.LoopTests
