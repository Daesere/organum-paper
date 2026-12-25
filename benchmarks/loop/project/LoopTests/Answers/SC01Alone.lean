import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SC01. -/
namespace Organum.LoopTests.SC01.Alone
/-- if b's gain is no larger than a's and b also scores no higher at weight 1/5, then b scores no higher at every weight in [0, 1/5] -/
theorem lin (ga ha gb hb w : Rat) (h0 : gb ≤ ga)
    (h1 : gb - 1/5*hb ≤ ga - 1/5*ha) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/5) :
    gb - w*hb ≤ ga - w*ha := by
  by_cases h : ha ≤ hb
  · have e : 0 ≤ hb - ha := by grind
    have p : 0 ≤ w * (hb - ha) := by
      first
        | exact Rat.mul_nonneg hw0 e
        | grind
    grind
  · have e : 0 ≤ ha - hb := by grind
    have f : 0 ≤ 1/5 - w := by grind
    have p : 0 ≤ (1/5 - w) * (ha - hb) := by
      first
        | exact Rat.mul_nonneg f e
        | grind
    grind

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  have h : ∃ a ∈ table, a.id = "A127" ∧
      (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) a ∧
      ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) b →
        (b.gain ≤ a.gain ∧ b.gain - 1/5*b.harm ≤ a.gain - 1/5*a.harm) := by
    decide +kernel
  obtain ⟨a, ha, hid, hp, hall⟩ := h
  exact ⟨a, ha, hid, hp, fun b hb hpb w hw0 hw1 =>
    lin _ _ _ _ _ (hall b hb hpb).1 (hall b hb hpb).2 hw0 hw1⟩

end Organum.LoopTests.SC01.Alone

/-- the answer to SC01, as the challenge states it. -/
theorem Organum.LoopTests.SC01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SC01.Q (some "A127") :=
  Organum.LoopTests.SC01.Alone.claim
