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
/-! An answer to challenge TB09. -/
namespace Organum.LoopTests.TB09.With
/-- for every drug of the records: orforglipron's share of serious events is no higher than that of any other qualifying drug (insulin degludec excluded). -/
theorem check : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "insulin degludec" → 3 ≤ trials (fun a => a.atLeast 100) e →
      harmed (fun a => a.atLeast 100) "orforglipron" * atRisk (fun a => a.atLeast 100) e ≤
        harmed (fun a => a.atLeast 100) e * atRisk (fun a => a.atLeast 100) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h
  obtain ⟨a, ha, hd⟩ := EB02.Earlier.exists_of_trials h
  have hm := EB02.Earlier.drug_mem a ha
  rw [hd] at hm
  exact check e hm hne h

end Organum.LoopTests.TB09.With

/-- the answer to TB09, as the challenge states it. -/
theorem Organum.LoopTests.TB09.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB09.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB09.With.claim
