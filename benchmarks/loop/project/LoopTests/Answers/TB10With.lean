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
/-! An answer to challenge TB10. -/
namespace Organum.LoopTests.TB10.With
/-- every drug name occurring in the table, other than dulaglutide, with at least 3 trials, has a share no lower than tirzepatide. -/
theorem check_all : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "dulaglutide" → 3 ≤ trials (fun a => !a.placebo) e →
      harmed (fun a => !a.placebo) "tirzepatide" * atRisk (fun a => !a.placebo) e ≤
        harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) "tirzepatide" := by
  decide +kernel

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h3
  obtain ⟨a, ha, hd⟩ := EB02.Earlier.exists_of_trials h3
  have hm := EB02.Earlier.drug_mem a ha
  rw [hd] at hm
  exact check_all e hm he h3

end Organum.LoopTests.TB10.With

/-- the answer to TB10, as the challenge states it. -/
theorem Organum.LoopTests.TB10.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB10.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.TB10.With.claim
