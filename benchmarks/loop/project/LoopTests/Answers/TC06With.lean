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
/-! An answer to challenge TC06. -/
namespace Organum.LoopTests.TC06.With
/-- every eligible arm is beaten by some eligible arm, either at weight 0 or at weight 1/10 -/
theorem helper : ∀ a ∈ table,
    (a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) = true →
    (∃ b ∈ table, (b.counts && !b.placebo && decide (1/2 ≤ b.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains b.drug) = true ∧
        ¬ (b.gain - 0 * b.harm ≤ a.gain - 0 * a.harm)) ∨
    (∃ b ∈ table, (b.counts && !b.placebo && decide (1/2 ≤ b.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains b.drug) = true ∧
        ¬ (b.gain - 1/10 * b.harm ≤ a.gain - 1/10 * a.harm)) := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hd
  unfold Q at hd
  obtain ⟨a, ha, _, hel, hall⟩ := hd
  rcases helper a ha hel with ⟨b, hb, hbel, hlt⟩ | ⟨b, hb, hbel, hlt⟩
  · exact hlt (hall b hb hbel 0 (by decide +kernel) (by decide +kernel))
  · exact hlt (hall b hb hbel (1/10) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.TC06.With

/-- the answer to TC06, as the challenge states it. -/
theorem Organum.LoopTests.TC06.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC06.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TC06.With.claim
