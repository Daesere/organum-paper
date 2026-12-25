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
/-! An answer to challenge TB07. -/
namespace Organum.LoopTests.TB07.With
/-- For every drug in the records, other than the excluded one, that has qualifying arms in at least 3 trials, dulaglutide's share of serious events is no higher. -/
theorem check : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "insulin degludec/insulin aspart" → 3 ≤ trials (fun a => !a.placebo && a.atLeast 100) e →
    harmed (fun a => !a.placebo && a.atLeast 100) "dulaglutide" * atRisk (fun a => !a.placebo && a.atLeast 100) e ≤ harmed (fun a => !a.placebo && a.atLeast 100) e * atRisk (fun a => !a.placebo && a.atLeast 100) "dulaglutide" := by
  decide +kernel

theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h
  obtain ⟨a, ha, hd⟩ := EB02.Earlier.exists_of_trials h
  have hm := EB02.Earlier.drug_mem a ha
  rw [hd] at hm
  exact check e hm hne h

end Organum.LoopTests.TB07.With

/-- the answer to TB07, as the challenge states it. -/
theorem Organum.LoopTests.TB07.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB07.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TB07.With.claim
