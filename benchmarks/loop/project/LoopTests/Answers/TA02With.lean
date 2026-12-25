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
/-! An answer to challenge TA02. -/
namespace Organum.LoopTests.TA02.With
/-- No drug among the fifteen in the table meets the question. -/
theorem all_drugs : ∀ e ∈
      ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
        "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
        "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    ¬ (2 ≤ trials (fun a => a.noMoreHarm) e ∧
        100 * harmed (fun a => a.noMoreHarm) e < 3 * atRisk (fun a => a.noMoreHarm) e ∧
        3/4 ≤ meanGain (fun a => a.noMoreHarm) e) := by
  decide +kernel

theorem claim : Solves Q none := by
  intro d hd
  by_cases hm : d ∈ List.map (fun x => x.drug) table
  · exact all_drugs d (EB01.Earlier.drug_mem d hm) hd
  · have h0 := EB05.Earlier.trials_zero (fun a => a.noMoreHarm) d hm
    have h1 : 2 ≤ trials (fun a => a.noMoreHarm) d := hd.1
    omega

end Organum.LoopTests.TA02.With

/-- the answer to TA02, as the challenge states it. -/
theorem Organum.LoopTests.TA02.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA02.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TA02.With.claim
