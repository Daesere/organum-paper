import LoopTests.Words
import LoopTests.Questions
import LoopTests.Answers.EA02Earlier
import LoopTests.Answers.EA03Earlier
import LoopTests.Answers.EA04Earlier
import LoopTests.Answers.EA05Earlier
import LoopTests.Answers.EB01Earlier
import LoopTests.Answers.EB02Earlier
import LoopTests.Answers.EB03Earlier
import LoopTests.Answers.EB04Earlier
import LoopTests.Answers.EB05Earlier
import LoopTests.Answers.EC01Earlier
/-! An answer to challenge TB02. -/
namespace Organum.LoopTests.TB02.With
/-- for every drug in the records other than the excluded one that has qualifying arms in at least 2 trials, orforglipron's share of serious events is no higher -/
theorem check_all : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "insulin degludec/insulin aspart" →
    2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) "orforglipron" * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  by_cases hm : e ∈ List.map (fun x => x.drug) table
  · exact check_all e (EB01.Earlier.drug_mem e hm) he h2
  · have h0 := EB03.Earlier.trials_zero_of_not_mem (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e hm
    rw [h0] at h2
    exact absurd h2 (by decide)

end Organum.LoopTests.TB02.With

/-- the answer to TB02, as the challenge states it. -/
theorem Organum.LoopTests.TB02.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB02.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB02.With.claim
