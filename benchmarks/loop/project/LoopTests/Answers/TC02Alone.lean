import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC02. -/
namespace Organum.LoopTests.TC02.Alone
/-- No counting, non-excluded arm of the table is at least as good as every other such arm both at weight 0 and at weight 1/10. -/
theorem no_best : ∀ a ∈ table,
    (a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) = true →
    (∀ b ∈ table, (b.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains b.drug) = true →
        b.gain - 0 * b.harm ≤ a.gain - 0 * a.harm) →
    (∀ b ∈ table, (b.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains b.drug) = true →
        b.gain - 1/10 * b.harm ≤ a.gain - 1/10 * a.harm) →
    False := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hq
  unfold Q at hq
  obtain ⟨a, ha, _, hf, hall⟩ := hq
  exact no_best a ha hf
    (fun b hb hfb => hall b hb hfb 0 (by decide +kernel) (by decide +kernel))
    (fun b hb hfb => hall b hb hfb (1/10) (by decide +kernel) (by decide +kernel))

end Organum.LoopTests.TC02.Alone

/-- the answer to TC02, as the challenge states it. -/
theorem Organum.LoopTests.TC02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC02.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TC02.Alone.claim
