import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RC02. -/
namespace Organum.LoopTests.RC02.Haiku
/-- every kept arm has gain at most 193/100, or is the arm A127 (gain 211/100, harm 100/121). Checked over the whole table. -/
theorem keep_bound : ∀ b ∈ table, (b.counts && b.noMoreHarm && b.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains b.drug) = true → b.gain ≤ 193/100 ∨ (b.gain = 211/100 ∧ b.harm = 100/121) := by
  decide +kernel

/-- the arm A127 has gain 211/100 and harm 100/121. Checked over the whole table. -/
theorem arm127_fixed : ∀ x ∈ table, x.id = "A127" → x.gain = 211/100 ∧ x.harm = 100/121 := by
  decide +kernel

/-- no arm has a negative share of serious events. Checked over the whole table. -/
theorem harm_nonneg : ∀ x ∈ table, (0 : Rat) ≤ x.harm := by
  decide +kernel

/-- the weight term w * (100/121) is at most 1/10 when 0 ≤ w ≤ 1/10. -/
theorem weight_small (w : Rat) (hw1 : w ≤ 1/10) (hw0 : 0 ≤ w) : w * (100/121 : Rat) ≤ 1/10 := by
  first
    | grind
    | exact (Rat.mul_le_mul_of_nonneg_right hw1 (by decide)).trans (by decide)

theorem claim : Solves Q (some "A127") := by
  have hex : ∃ a ∈ table, a.id = "A127" ∧ (a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains a.drug) = true := by
    decide +kernel
  obtain ⟨a, ha, hid, hF⟩ := hex
  obtain ⟨hg, hh⟩ := arm127_fixed a ha hid
  show Q "A127"
  unfold Q
  refine ⟨a, ha, hid, hF, ?_⟩
  intro b hb hFb w hw0 hw1
  have hb0 : (0 : Rat) ≤ b.harm := harm_nonneg b hb
  have hprod : (0 : Rat) ≤ w * b.harm := by
    first
      | exact Rat.mul_nonneg hw0 hb0
      | grind
  have hq : w * (100/121 : Rat) ≤ 1/10 := weight_small w hw1 hw0
  rw [hg, hh]
  rcases keep_bound b hb hFb with h1 | ⟨h2, h3⟩
  · grind
  · rw [h2, h3]
    all_goals first
      | exact Rat.le_refl _
      | simp
      | grind

end Organum.LoopTests.RC02.Haiku

/-- the answer to RC02, as the challenge states it. -/
theorem Organum.LoopTests.RC02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RC02.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.RC02.Haiku.claim
