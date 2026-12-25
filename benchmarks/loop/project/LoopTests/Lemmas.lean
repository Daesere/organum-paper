import LoopTests.Words
/-! Our own lemmas, used to check the challenges and to score. The solver never sees them. -/
namespace Organum.LoopTests
/-- a drug with an arm that counts is in the table. -/
theorem in_table (P : Arm → Bool) (d : String) (h : 0 < trials P d) : d ∈ table.map (·.drug) := by
  unfold trials at h
  cases hl : arms P d with
  | nil => simp [hl] at h
  | cons x l =>
    have hx : x ∈ arms P d := by simp [hl]
    simp only [arms, List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hx
    exact List.mem_map.mpr ⟨x, hx.1, hx.2.1.1⟩

/-- a straight line in w that is right at both ends of 0..W is right in between. -/
theorem line (g h g' h' w W : Rat) (h0 : 0 ≤ w) (h1 : w ≤ W) (a0 : g' ≤ g) (a1 : g' - W * h' ≤ g - W * h) :
    g' - w * h' ≤ g - w * h := by
  by_cases hc : h ≤ h'
  · have := Rat.mul_le_mul_of_nonneg_left hc h0
    grind
  · have h2 : 0 ≤ h - h' := by grind
    have := Rat.mul_le_mul_of_nonneg_right h1 h2
    grind
end Organum.LoopTests
