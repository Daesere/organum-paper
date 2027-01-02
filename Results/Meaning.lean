import Results.Raw.Judged

/-!
# Results.Meaning

The numbers of Fig. 1, from the judges' rulings.
Written by scripts/fig1.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- papers scored. -/
theorem papers_scored : judged.value.length = 59 := by decide +kernel

/-- frozen claims. -/
theorem claims_frozen : (judged.value.flatMap (·.claims)).length = 114 := by decide +kernel

/-- claims both judges passed. -/
theorem claims_both : (judged.value.flatMap (·.claims)).countP (·.both) = 28 := by decide +kernel

/-- of those, claims with a theorem. -/
theorem passed_with_theorem : (judged.value.flatMap (·.claims)).countP (fun c => c.both && !c.notStated) = 12 := by decide +kernel

/-- of those, claims that the read answered "not stated". -/
theorem passed_not_stated : (judged.value.flatMap (·.claims)).countP (fun c => c.both && c.notStated) = 16 := by decide +kernel

/-- claims answered "not stated". -/
theorem claims_not_stated : (judged.value.flatMap (·.claims)).countP (·.notStated) = 29 := by decide +kernel

/-- their share, in percent. -/
theorem not_stated_share : Prints (100 * ((judged.value.flatMap (·.claims)).countP (·.notStated) : Rat) / (judged.value.flatMap (·.claims)).length) "25" := by decide +kernel

/-- files that compiled. -/
theorem files_compiled : judged.value.countP (·.compiled) = 57 := by decide +kernel

/-- files that joined the library. -/
theorem files_joined : judged.value.countP (·.joined) = 21 := by decide +kernel

/-- the primary result: the mean paper score. -/
theorem mean_score : Prints (meanScore (·.both) judged.value) "0.246" := by decide +kernel

/-- the mean score by the gate judge alone. -/
theorem mean_score_gate : Prints (meanScore (·.byGate) judged.value) "0.483" := by decide +kernel

/-- the mean score by the headline judge alone. -/
theorem mean_score_headline : Prints (meanScore (·.byHeadline) judged.value) "0.271" := by decide +kernel

/-- reading cost per paper, in dollars. -/
theorem read_cost_paper : Prints (((judged.value.map (·.readCost)).sum : Rat) / 100000000 / judged.value.length) "1.50" := by decide +kernel

/-- reading cost per frozen claim, in dollars. -/
theorem read_cost_claim : Prints (((judged.value.map (·.readCost)).sum : Rat) / 100000000 / (judged.value.flatMap (·.claims)).length) "0.78" := by decide +kernel

/-- the same with the headline judge. -/
theorem full_cost_claim : Prints ((((judged.value.map (fun p => p.readCost + p.judgeCost)).sum : Nat) : Rat) / 100000000 / (judged.value.flatMap (·.claims)).length) "1.05" := by decide +kernel

/-- the 95% interval of the mean paper score. -/
theorem mean_score_interval : AzumaPrints (meanScore (·.both) judged.value) judged.value.length "0.069" "0.423" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the corrected bound. -/
theorem corrected_bound : CorrectedPrints (meanScore (·.both) judged.value) judged.value.length 9 51 "-0.347" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, 308725 / 1000000, 308727 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;>
    decide +kernel

end Organum.Results
