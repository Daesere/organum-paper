import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EC05. -/
namespace Organum.LoopTests.EC05.Earlier
/-- For a score that is linear in w, if arm 2 scores at least arm 1 at w = 0 and at w = 1/5, it does so for every w between. -/
theorem lin (g1 h1 g2 h2 : Rat) (h0 : g1 ≤ g2)
    (h5 : g1 - 1/5*h1 ≤ g2 - 1/5*h2) (w : Rat) (hw : 0 ≤ w) (hw5 : w ≤ 1/5) :
    g1 - w*h1 ≤ g2 - w*h2 := by
  by_cases h : h1 ≤ h2
  · have a : 0 ≤ (1/5 - w) * (h2 - h1) := Rat.mul_nonneg (by grind) (by grind)
    grind
  · have h' : h2 ≤ h1 := by grind
    have a : 0 ≤ w * (h1 - h2) := Rat.mul_nonneg hw (by grind)
    grind

/-- A028 exists in the table and meets the filter. -/
theorem hex_A028 : ∃ a ∈ table, a.id = "A028" ∧ (a.counts && a.placebo && a.atLeast 100 && !["canagliflozin", "sotagliflozin", "tirzepatide"].contains a.drug) = true := by
  decide +kernel

/-- At both endpoints w = 0 and w = 1/5, every qualifying arm scores no more than A028. -/
theorem key_A028 : ∀ a ∈ table, a.id = "A028" → ∀ b ∈ table,
    (b.counts && b.placebo && b.atLeast 100 && !["canagliflozin", "sotagliflozin", "tirzepatide"].contains b.drug) = true →
    b.gain ≤ a.gain ∧ b.gain - 1/5 * b.harm ≤ a.gain - 1/5 * a.harm := by
  decide +kernel

theorem claim : Solves Q (some "A028") := by
  show Q "A028"
  obtain ⟨a, ha, hid, hc⟩ := hex_A028
  refine ⟨a, ha, hid, hc, ?_⟩
  intro b hb hcb w hw0 hw5
  obtain ⟨h0, h5⟩ := key_A028 a ha hid b hb hcb
  exact lin _ _ _ _ h0 h5 w hw0 hw5

end Organum.LoopTests.EC05.Earlier

/-- the answer to EC05, as the challenge states it. -/
theorem Organum.LoopTests.EC05.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EC05.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.EC05.Earlier.claim
