import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC05. -/
namespace Organum.LoopTests.TC05.Alone
/-- linear interpolation: if an inequality between two affine functions of w holds at w = 0 and w = 1/5, it holds on [0, 1/5]. -/
theorem lin (g h x y w : Rat) (hG : g ≤ h) (hH : g - 1/5 * x ≤ h - 1/5 * y)
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1/5) : g - w * x ≤ h - w * y := by
  by_cases hxy : y ≤ x
  · have h1 : 0 ≤ x - y := by grind
    have h2 := Rat.mul_nonneg hw0 h1
    grind
  · have h1 : 0 ≤ y - x := by grind
    have h3 : 0 ≤ 1/5 - w := by grind
    have h2 := Rat.mul_nonneg h3 h1
    grind

/-- A028 qualifies and beats every qualifying arm at w = 0 and w = 1/5. -/
theorem table_check : ∃ a ∈ table, a.id = "A028" ∧
    (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
    ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) b →
      (b.gain ≤ a.gain ∧ b.gain - 1/5 * b.harm ≤ a.gain - 1/5 * a.harm) := by
  decide +kernel

theorem claim : Solves Q (some "A028") := by
  show Q "A028"
  unfold Q
  obtain ⟨a, ha, hid, hp, hall⟩ := table_check
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  obtain ⟨hG, hH⟩ := hall b hb hpb
  exact lin b.gain a.gain b.harm a.harm w hG hH hw0 hw1

end Organum.LoopTests.TC05.Alone

/-- the answer to TC05, as the challenge states it. -/
theorem Organum.LoopTests.TC05.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC05.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.TC05.Alone.claim
