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
/-! An answer to challenge TB08. -/
namespace Organum.LoopTests.TB08.With
/-- for every drug in the finite list of drug names, the comparison with orforglipron holds whenever that drug has qualifying arms in at least 3 trials -/
theorem orf_key : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) "orforglipron" * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  refine ⟨by decide +kernel, ?_⟩
  intro e he
  by_cases hm : e ∈ List.map (fun x => x.drug) table
  · exact orf_key e (EB01.Earlier.drug_mem e hm) he
  · have h0 := EB05.Earlier.trials_zero (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e hm
    rw [h0] at he
    omega

end Organum.LoopTests.TB08.With

/-- the answer to TB08, as the challenge states it. -/
theorem Organum.LoopTests.TB08.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB08.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB08.With.claim
