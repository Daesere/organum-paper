import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EC01. -/
namespace Organum.LoopTests.EC01.Earlier
/-- Product of two nonnegative rationals is nonnegative. -/
theorem mulnn (x y : Rat) (hx : 0 ≤ x) (hy : 0 ≤ y) : 0 ≤ x * y := by
  first
    | exact Rat.mul_nonneg hx hy
    | grind

/-- Linear-in-w comparison: if arm (g,h) has gain at most G and harm at least H, or
    has zero harm and gain at most G - H/20, then its score is at most that of (G,H) for all w in [0,1/20]. -/
theorem key (g h G H w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/20) (hH : 0 ≤ H)
    (c : (g ≤ G ∧ H ≤ h) ∨ (g ≤ G - H/20 ∧ h = 0)) : g - w*h ≤ G - w*H := by
  rcases c with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have : 0 ≤ w * (h - H) := mulnn w (h - H) hw0 (by grind)
    grind
  · have : 0 ≤ (1/20 - w) * H := mulnn (1/20 - w) H (by grind) hH
    subst h2
    grind

/-- Every qualifying arm is dominated by A127 (gain 2.11, harm 100/121), or has zero harm and small gain. -/
theorem cover : ∀ b ∈ table,
    (b.counts && b.noMoreHarm && b.placebo && !["alogliptin", "canagliflozin", "semaglutide"].contains b.drug) = true →
    (b.gain ≤ 211/100 ∧ 100/121 ≤ b.harm) ∨ (b.gain ≤ 211/100 - (100/121)/20 ∧ b.harm = 0) := by
  decide +kernel

/-- The arm A127 exists, qualifies, and has the stated gain and harm. -/
theorem a127 : ∃ a ∈ table, a.id = "A127" ∧
    (a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "canagliflozin", "semaglutide"].contains a.drug) = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := a127
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  rw [hg, hh]
  exact key b.gain b.harm (211/100) (100/121) w hw0 hw1 (by decide +kernel) (cover b hb hpb)

end Organum.LoopTests.EC01.Earlier

/-- the answer to EC01, as the challenge states it. -/
theorem Organum.LoopTests.EC01.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EC01.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.EC01.Earlier.claim
