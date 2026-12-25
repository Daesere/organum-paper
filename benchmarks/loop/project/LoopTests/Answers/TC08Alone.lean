import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC08. -/
namespace Organum.LoopTests.TC08.Alone
/-- A127 is in the table, qualifies, and has gain 211/100 and harm 100/121. -/
theorem witness : ∃ a ∈ table, a.id = "A127" ∧
    (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) a = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

/-- every qualifying arm either has A127's gain and harm, or has gain at most 2 and nonnegative harm. -/
theorem bound : ∀ b ∈ table,
    (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) b = true →
    (b.gain = 211/100 ∧ b.harm = 100/121) ∨ (b.gain ≤ 2 ∧ 0 ≤ b.harm) := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hP, hg, hh⟩ := witness
  refine ⟨a, ha, hid, hP, ?_⟩
  intro b hb hPb w hw0 hw1
  rcases bound b hb hPb with ⟨hbg, hbh⟩ | ⟨hbg, hbh⟩
  · have e : b.gain - w * b.harm = a.gain - w * a.harm := by
      rw [hbg, hbh, hg, hh]
    first
      | (rw [e]; exact Rat.le_refl)
      | (rw [e]; exact Rat.le_refl _)
      | grind
  · have h1 : 0 ≤ w * b.harm := by
      first
        | exact Rat.mul_nonneg hw0 hbh
        | grind
    rw [hg, hh]
    grind

end Organum.LoopTests.TC08.Alone

/-- the answer to TC08, as the challenge states it. -/
theorem Organum.LoopTests.TC08.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC08.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.TC08.Alone.claim
