import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EC04. -/
namespace Organum.LoopTests.EC04.Earlier
/-- Every eligible arm (counts, placebo, drug not excluded) either has gain ≤ 1.57 and harm ≥ 100*9/280, or has gain ≤ 7/5 and nonnegative harm. -/
theorem case_split : ∀ b ∈ table,
    (fun a : Arm => a.counts && a.placebo && !["orforglipron", "sitagliptin", "tirzepatide"].contains a.drug) b = true →
    (b.gain ≤ 157/100 ∧ 100*9/280 ≤ b.harm) ∨ (b.gain ≤ 7/5 ∧ 0 ≤ b.harm) := by
  decide +kernel

/-- The arm A028 is in the table, is eligible, and has gain 1.57 and harm 100*9/280. -/
theorem a028_facts : ∃ a ∈ table, a.id = "A028" ∧
    (fun a : Arm => a.counts && a.placebo && !["orforglipron", "sitagliptin", "tirzepatide"].contains a.drug) a = true ∧
    a.gain = 157/100 ∧ a.harm = 100*9/280 := by
  decide +kernel

theorem claim : Solves Q (some "A028") := by
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := a028_facts
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w w0 w1
  rw [hg, hh]
  rcases case_split b hb hpb with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have h3 : w * (100*9/280) ≤ w * b.harm := by
      first
        | exact Rat.mul_le_mul_of_nonneg_left h2 w0
        | grind
    grind
  · have h3 : 0 ≤ w * b.harm := by
      first
        | exact Rat.mul_nonneg w0 h2
        | grind
    grind

end Organum.LoopTests.EC04.Earlier

/-- the answer to EC04, as the challenge states it. -/
theorem Organum.LoopTests.EC04.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EC04.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.EC04.Earlier.claim
