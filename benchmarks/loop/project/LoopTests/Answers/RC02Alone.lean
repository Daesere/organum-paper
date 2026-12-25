import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RC02. -/
namespace Organum.LoopTests.RC02.Alone
/-- If the gain lead is at least 1/10 and the leader's harm is between 0 and 1, the leader wins for every weight in [0, 1/10]. -/
theorem key (g h g' h' w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/10) (hh' : 0 ≤ h')
    (hh0 : 0 ≤ h) (hh1 : h ≤ 1) (hg : g' + 1/10 ≤ g) : g' - w * h' ≤ g - w * h := by
  have p1 : 0 ≤ w * h' := by
    first
    | exact Rat.mul_nonneg hw0 hh'
    | exact Lean.Grind.OrderedRing.mul_nonneg hw0 hh'
    | grind
  have q : 0 ≤ 1 - h := by grind
  have p2 : 0 ≤ w * (1 - h) := by
    first
    | exact Rat.mul_nonneg hw0 q
    | exact Lean.Grind.OrderedRing.mul_nonneg hw0 q
    | grind
  grind

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  have h : ∃ a ∈ table, a.id = "A127" ∧
      (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains a.drug) a ∧
      0 ≤ a.harm ∧ a.harm ≤ 1 ∧
      ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains a.drug) b →
        (b.gain + 1/10 ≤ a.gain ∨ (b.gain = a.gain ∧ b.harm = a.harm)) ∧ 0 ≤ b.harm := by
    decide +kernel
  obtain ⟨a, ha, hid, hc, h0, h1, hall⟩ := h
  refine ⟨a, ha, hid, hc, ?_⟩
  intro b hb hcb w hw0 hw1
  obtain ⟨hor, hbh⟩ := hall b hb hcb
  rcases hor with hg | ⟨hg, hh⟩
  · exact key a.gain a.harm b.gain b.harm w hw0 hw1 hbh h0 h1 hg
  · rw [hg, hh] <;> first | exact Rat.le_refl | exact Rat.le_refl _ | simp | grind

end Organum.LoopTests.RC02.Alone

/-- the answer to RC02, as the challenge states it. -/
theorem Organum.LoopTests.RC02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RC02.Q (some "A127") :=
  Organum.LoopTests.RC02.Alone.claim
