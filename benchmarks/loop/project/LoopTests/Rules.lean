import LoopTests.Words
import LoopTests.Scored
/-! How the words of the tests treat the cases that a reader would ask about, one example each. -/
namespace Organum.LoopTests.Rules

/-- a made-up arm: 1 serious event in 3 patients, against 1 in 3. -/
def arm : Arm := { id := "X1", trial := "X", drug := "x", placebo := true, better := some true, gain := 1, events := some 1, patients := some 3, compEvents := some 1, compPatients := some 3 }

/-! Unknown values never help: each of these arms has one value that the source does not give. -/
example : arm.counts = true := by decide
example : { arm with events := none }.counts = false := by decide
example : { arm with patients := none }.counts = false := by decide
example : { arm with better := none }.counts = false := by decide
example : { arm with patients := none }.atLeast 0 = false := by decide
example : { arm with compEvents := none }.noMoreHarm = false := by decide
/-! Unknown is not zero: an arm with no serious event counts, an arm that does not say does not. -/
example : { arm with events := some 0 }.counts = true := by decide

/-! Nothing is rounded: 1 of 3 equals 1 of 3 and is less than 334 of 1,000. A tie is no more harm. -/
example : arm.noMoreHarm = true := by decide
example : { arm with compEvents := some 334, compPatients := some 1000 }.noMoreHarm = true := by decide
example : { arm with compEvents := some 333, compPatients := some 1000 }.noMoreHarm = false := by decide

/-! "No name" is an answer only with a proof that no name meets the question. -/
example : Solves (fun n => n = "a") (some "a") := rfl
example : ¬ Solves (fun n => n = "a") none := fun h => h "a" rfl
example : Solves (fun n => n ≠ n) none := fun _ h => h rfl
end Organum.LoopTests.Rules
