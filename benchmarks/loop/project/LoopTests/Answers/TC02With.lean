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
/-! An answer to challenge TC02. -/
namespace Organum.LoopTests.TC02.With
/-- Every allowed counting arm is beaten strictly at weight 0, or at weight 1/10, by some allowed counting arm. A028 beats the others at weight 0. A067 beats A028 at weight 1/10. -/
theorem key : ∀ a ∈ table,
    (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) a = true →
    (∃ b ∈ table, (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) b = true ∧
        ¬ (b.gain - 0 * b.harm ≤ a.gain - 0 * a.harm)) ∨
    (∃ b ∈ table, (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) b = true ∧
        ¬ (b.gain - 1/10 * b.harm ≤ a.gain - 1/10 * a.harm)) := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hd
  have hd' : Q d := hd
  unfold Q at hd'
  obtain ⟨a, ha, _, hPa, hall⟩ := hd'
  rcases key a ha hPa with ⟨b, hb, hPb, hlt⟩ | ⟨b, hb, hPb, hlt⟩
  · exact hlt (hall b hb hPb 0 (by decide +kernel) (by decide +kernel))
  · exact hlt (hall b hb hPb (1/10) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.TC02.With

/-- the answer to TC02, as the challenge states it. -/
theorem Organum.LoopTests.TC02.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC02.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TC02.With.claim
