import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RC01. -/
namespace Organum.LoopTests.RC01.Alone
/-- A127 is in the table, qualifies, and has gain 211/100 and harm 100/121. -/
theorem exA : ∃ a ∈ table, a.id = "A127" ∧ a.gain = 211/100 ∧ a.harm = 100/121 ∧
    (a.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains a.drug) = true := by
  decide +kernel

/-- every qualifying arm has gain at most 1.93 and nonnegative harm, or is exactly like A127. -/
theorem key : ∀ b ∈ table,
    (b.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains b.drug) = true →
    (b.gain ≤ 193/100 ∧ 0 ≤ b.harm) ∨ (b.gain = 211/100 ∧ b.harm = 100/121) := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hg, hh, hp⟩ := exA
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  rcases key b hb hpb with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have h3 : 0 ≤ w * b.harm := Rat.mul_nonneg hw0 h2
    rw [hg, hh]
    grind
  · rw [hg, hh, h1, h2] <;> grind

end Organum.LoopTests.RC01.Alone

/-- the answer to RC01, as the challenge states it. -/
theorem Organum.LoopTests.RC01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RC01.Q (some "A127") :=
  Organum.LoopTests.RC01.Alone.claim
