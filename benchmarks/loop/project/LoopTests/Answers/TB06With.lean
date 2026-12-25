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
/-! An answer to challenge TB06. -/
namespace Organum.LoopTests.TB06.With
/-- for every drug name in the records, dulaglutide's share of serious events (non-placebo comparisons) is no higher than that drug's, when that drug qualifies -/
theorem check : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "sitagliptin" → 3 ≤ trials (fun a => !a.placebo) e →
    harmed (fun a => !a.placebo) "dulaglutide" * atRisk (fun a => !a.placebo) e ≤
      harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) "dulaglutide" := by
  decide +kernel

theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h3
  obtain ⟨a, ha, hd⟩ := EB02.Earlier.exists_of_trials h3
  have hm := EB02.Earlier.drug_mem a ha
  rw [hd] at hm
  exact check e hm he h3

end Organum.LoopTests.TB06.With

/-- the answer to TB06, as the challenge states it. -/
theorem Organum.LoopTests.TB06.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB06.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TB06.With.claim
