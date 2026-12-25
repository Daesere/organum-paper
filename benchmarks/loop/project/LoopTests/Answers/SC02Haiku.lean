import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SC02. -/
namespace Organum.LoopTests.SC02.Haiku
/-- Every arm that passes the filter is beaten, at weight 0 or at weight 1/20, by some arm that passes the filter. -/
theorem filter_beaten :
    ∀ a ∈ table,
      (a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) = true →
      ((∃ b ∈ table, (b.counts && !b.placebo && decide (1/2 ≤ b.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains b.drug) = true ∧
          ¬ (b.gain - 0 * b.harm ≤ a.gain - 0 * a.harm)) ∨
       (∃ b ∈ table, (b.counts && !b.placebo && decide (1/2 ≤ b.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains b.drug) = true ∧
          ¬ (b.gain - (1/20) * b.harm ≤ a.gain - (1/20) * a.harm))) := by
  decide +kernel

/-- No name meets the question: the qualifying arms are beaten at weight 0 or at weight 1/20 by another qualifying arm. -/
theorem claim : Solves Q none := by
  show ∀ d : String, ¬ Q d
  intro d hQ
  unfold Q at hQ
  obtain ⟨a, ha, _, hqa, hall⟩ := hQ
  rcases filter_beaten a ha hqa with ⟨b, hb, hqb, hne⟩ | ⟨b, hb, hqb, hne⟩
  · exact hne (hall b hb hqb 0 (by decide +kernel) (by decide +kernel))
  · exact hne (hall b hb hqb (1/20) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.SC02.Haiku

/-- the answer to SC02, as the challenge states it. -/
theorem Organum.LoopTests.SC02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SC02.Q _root_.Option.none :=
  _root_.Organum.LoopTests.SC02.Haiku.claim
