import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC07. -/
namespace Organum.LoopTests.TC07.Alone
/-- A127 is in the table, qualifies, and has gain 2.11 and harm 100/121. -/
theorem a127 : ∃ a ∈ table, a.id = "A127" ∧
    (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) a = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

/-- Every qualifying arm either has A127's gain and harm, or gain at most 2 with nonnegative harm. -/
theorem rest : ∀ b ∈ table,
    (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) b = true →
    (b.gain = 211/100 ∧ b.harm = 100/121) ∨ (b.gain ≤ 2 ∧ 0 ≤ b.harm) := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := a127
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  rcases rest b hb hpb with ⟨hbg, hbh⟩ | ⟨hbg, hbh⟩
  · first
      | grind
      | (rw [hg, hh, hbg, hbh]; done)
      | (rw [hg, hh, hbg, hbh]; exact Rat.le_refl _)
  · have hm : 0 ≤ w * b.harm := by
      first
        | exact Rat.mul_nonneg hw0 hbh
        | grind
    rw [hg, hh]
    grind

end Organum.LoopTests.TC07.Alone

/-- the answer to TC07, as the challenge states it. -/
theorem Organum.LoopTests.TC07.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC07.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.TC07.Alone.claim
