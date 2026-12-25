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
/-! An answer to challenge TB01. -/
namespace Organum.LoopTests.TB01.With
/-- For every drug in the table, alogliptin's share of serious events over placebo-controlled better arms is at most that drug's share. -/
theorem check : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "insulin icodec" → 2 ≤ trials (fun a => a.placebo) e →
    harmed (fun a => a.placebo) "alogliptin" * atRisk (fun a => a.placebo) e ≤
      harmed (fun a => a.placebo) e * atRisk (fun a => a.placebo) "alogliptin" := by
  decide +kernel

theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  by_cases hm : e ∈ List.map (fun x => x.drug) table
  · exact check e (EB01.Earlier.drug_mem e hm) he h2
  · rw [EB05.Earlier.trials_zero _ e hm] at h2
    omega

end Organum.LoopTests.TB01.With

/-- the answer to TB01, as the challenge states it. -/
theorem Organum.LoopTests.TB01.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB01.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TB01.With.claim
