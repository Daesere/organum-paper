import Results.Raw.JudgedArxiv

/-!
# Results.MeaningArxiv

The numbers of the arXiv run (Fig. 1b), from the judges' rulings.
Written by scripts/fig1.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- papers read. -/
theorem arxiv_papers : judgedArxiv.value.length = 100 := by decide +kernel

/-- frozen claims. -/
theorem arxiv_claims : (judgedArxiv.value.flatMap (·.claims)).length = 181 := by decide +kernel

/-- claims both judges passed. -/
theorem arxiv_both : (judgedArxiv.value.flatMap (·.claims)).countP (·.both) = 42 := by decide +kernel

/-- of those, claims with a theorem: the accepted claims. -/
theorem arxiv_with_theorem : (judgedArxiv.value.flatMap (·.claims)).countP (fun c => c.both && !c.notStated) = 36 := by decide +kernel

/-- their share of all frozen claims. -/
theorem arxiv_accepted_share : Prints (((judgedArxiv.value.flatMap (·.claims)).countP (fun c => c.both && !c.notStated) : Rat) / (judgedArxiv.value.flatMap (·.claims)).length) "0.199" := by decide +kernel

/-- of those, claims that the read answered "not stated". -/
theorem arxiv_not_stated_passed : (judgedArxiv.value.flatMap (·.claims)).countP (fun c => c.both && c.notStated) = 6 := by decide +kernel

/-- claims that did not pass both. -/
theorem arxiv_failed : (judgedArxiv.value.flatMap (·.claims)).countP (!·.both) = 139 := by decide +kernel

/-- claims answered "not stated". -/
theorem arxiv_not_stated : (judgedArxiv.value.flatMap (·.claims)).countP (·.notStated) = 17 := by decide +kernel

/-- files that compiled. -/
theorem arxiv_compiled : judgedArxiv.value.countP (·.compiled) = 99 := by decide +kernel

/-- the mean paper score. -/
theorem arxiv_mean_score : Prints (meanScore (·.both) judgedArxiv.value) "0.235" := by decide +kernel

/-- the mean score by the gate judge alone. -/
theorem arxiv_mean_gate : Prints (meanScore (·.byGate) judgedArxiv.value) "0.905" := by decide +kernel

/-- the mean score by the headline judge alone. -/
theorem arxiv_mean_headline : Prints (meanScore (·.byHeadline) judgedArxiv.value) "0.245" := by decide +kernel

/-- reading cost per paper, in dollars. -/
theorem arxiv_cost_paper : Prints (((judgedArxiv.value.map (·.readCost)).sum : Rat) / 100000000 / judgedArxiv.value.length) "2.62" := by decide +kernel

/-- the 95% interval of the mean paper score. -/
theorem arxiv_interval : AzumaPrints (meanScore (·.both) judgedArxiv.value) judgedArxiv.value.length "0.099" "0.371" := by
  refine ⟨135808 / 1000000, 135816 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the corrected bound, with the first run's planted errors. -/
theorem arxiv_corrected_bound : CorrectedPrints (meanScore (·.both) judgedArxiv.value) judgedArxiv.value.length 9 51 "-0.303" := by
  refine ⟨135808 / 1000000, 135816 / 1000000, 308725 / 1000000, 308727 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;>
    decide +kernel

end Organum.Results
