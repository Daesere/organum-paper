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
/-! An answer to challenge TA03. -/
namespace Organum.LoopTests.TA03.With
/-- every drug in the explicit list of drugs fails the question. -/
theorem listed_fail : ∀ e ∈
      ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    ¬ (2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) e ∧
      100 * harmed (fun a => a.noMoreHarm && !a.placebo) e < 4 * atRisk (fun a => a.noMoreHarm && !a.placebo) e ∧
      1/2 ≤ meanGain (fun a => a.noMoreHarm && !a.placebo) e) := by
  decide +kernel

theorem claim : Solves Q none := by
  intro d h
  have h' : 2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) d ∧
      100 * harmed (fun a => a.noMoreHarm && !a.placebo) d < 4 * atRisk (fun a => a.noMoreHarm && !a.placebo) d ∧
      1/2 ≤ meanGain (fun a => a.noMoreHarm && !a.placebo) d := h
  by_cases hd : d ∈ List.map (fun x => x.drug) table
  · exact listed_fail d (EB01.Earlier.drug_mem d hd) h'
  · have h0 := EB03.Earlier.trials_zero_of_not_mem (fun a => a.noMoreHarm && !a.placebo) d hd
    have h1 := h'.1
    rw [h0] at h1
    omega

end Organum.LoopTests.TA03.With

/-- the answer to TA03, as the challenge states it. -/
theorem Organum.LoopTests.TA03.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA03.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TA03.With.claim
