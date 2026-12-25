import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SC02. -/
namespace Organum.LoopTests.SC02.Alone
/-- For every arm that passes the filter, some other filtered arm beats it,
    either at weight 0 or at weight 1/20. -/
theorem key : ∀ a ∈ table,
    (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) a →
    (∃ b ∈ table, (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) b ∧
        ¬ (b.gain - (0:Rat) * b.harm ≤ a.gain - (0:Rat) * a.harm)) ∨
    (∃ b ∈ table, (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) b ∧
        ¬ (b.gain - (1/20:Rat) * b.harm ≤ a.gain - (1/20:Rat) * a.harm)) := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hq
  unfold Q at hq
  obtain ⟨a, ha, _, hp, hall⟩ := hq
  rcases key a ha hp with ⟨b, hb, hpb, hlt⟩ | ⟨b, hb, hpb, hlt⟩
  · exact hlt (hall b hb hpb 0 (by decide +kernel) (by decide +kernel))
  · exact hlt (hall b hb hpb (1/20) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.SC02.Alone

/-- the answer to SC02, as the challenge states it. -/
theorem Organum.LoopTests.SC02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SC02.Q none :=
  Organum.LoopTests.SC02.Alone.claim
