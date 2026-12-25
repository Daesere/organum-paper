import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC06. -/
namespace Organum.LoopTests.TC06.Alone
/-- every qualifying arm is strictly beaten by some qualifying arm, either at weight 0 or at weight 1/10 -/
theorem beaten : ∀ a ∈ table,
    (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) a = true →
    ∃ b ∈ table,
      (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) b = true ∧
      (¬ (b.gain - 0 * b.harm ≤ a.gain - 0 * a.harm) ∨
       ¬ (b.gain - 1/10 * b.harm ≤ a.gain - 1/10 * a.harm)) := by
  decide +kernel

theorem claim : Solves Q none := by
  intro d h
  obtain ⟨a, ha, _, hp, hall⟩ := h
  obtain ⟨b, hb, hpb, h0 | h1⟩ := beaten a ha hp
  · exact h0 (hall b hb hpb 0 (by decide +kernel) (by decide +kernel))
  · exact h1 (hall b hb hpb (1/10) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.TC06.Alone

/-- the answer to TC06, as the challenge states it. -/
theorem Organum.LoopTests.TC06.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC06.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TC06.Alone.claim
