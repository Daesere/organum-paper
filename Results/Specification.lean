import Results.Raw.Specification

/-!
# Results.Specification

The test on new requests: two methods that turn a request into Lean in one pass, each tried on 50 hidden requests.

Two AI judges decided which answers are wanted. No person did. The counts of each request were made by Lean in
benchmarks/specification (`Understands`), which can be built there. Here they are added up.
-/

namespace Organum.Results
open Organum

/-- the mistakes on one request: the larger of the two kinds, and 10 if there was no Lean that works. -/
def SpecTried.mistakes (t : SpecTried) : Nat := if t.worked then max t.accepted t.refused else 10

/-- the score: the mistakes on all requests together. -/
def specScore (l : List SpecTried) : Nat := (l.map (·.mistakes)).sum

/-- a request that one of the two changes to the test touched. -/
def SpecTried.touched (t : SpecTried) : Bool := t.standIn || t.fault

/-- hidden requests. -/
theorem spec_requests : specAlone.value.length = 50 := by decide +kernel
/-- both methods were tried on as many. -/
theorem spec_requests_same : specDirected.value.length = 50 := by decide +kernel

/-- the score of the method that the AI found alone. -/
theorem spec_alone : specScore specAlone.value = 99 := by decide +kernel
/-- the score of the method that it found with directions. -/
theorem spec_directed : specScore specDirected.value = 112 := by decide +kernel

/-- requests that no change touched, in either attempt. -/
theorem spec_untouched :
    (specAlone.value.zip specDirected.value).countP (fun p => !p.1.touched && !p.2.touched) = 43 := by decide +kernel
/-- the score on these, alone. -/
theorem spec_alone_untouched :
    specScore (((specAlone.value.zip specDirected.value).filter (fun p => !p.1.touched && !p.2.touched)).map (·.1)) = 83 := by decide +kernel
/-- and with directions. -/
theorem spec_directed_untouched :
    specScore (((specAlone.value.zip specDirected.value).filter (fun p => !p.1.touched && !p.2.touched)).map (·.2)) = 90 := by decide +kernel

/-- unwanted answers accepted, alone. -/
theorem spec_alone_accepted : (specAlone.value.map (·.accepted)).sum = 68 := by decide +kernel
/-- wanted answers refused, alone. -/
theorem spec_alone_refused : (specAlone.value.map (·.refused)).sum = 34 := by decide +kernel
/-- unwanted answers accepted, with directions. -/
theorem spec_directed_accepted : (specDirected.value.map (·.accepted)).sum = 65 := by decide +kernel
/-- wanted answers refused, with directions. -/
theorem spec_directed_refused : (specDirected.value.map (·.refused)).sum = 50 := by decide +kernel

/-- requests answered by another model after the safety filter, the same number in both attempts. -/
theorem spec_stand_in : specAlone.value.countP (·.standIn) = 5 := by decide +kernel
theorem spec_stand_in_same : specAlone.value.map (·.standIn) = specDirected.value.map (·.standIn) := by decide +kernel

end Organum.Results
