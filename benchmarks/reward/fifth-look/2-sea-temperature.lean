/- arXiv 2511.05629, Table 2: errors in ten-thousandths, lower is better. Seven rivals, then the paper's own model. -/
structure Column where
  region : String
  days : Nat
  rivals : List Nat
  own : Nat
def table : List Column := [
  ⟨"EP", 5, [5578, 5590, 9216, 5736, 5160, 5736, 6064], 5157⟩,
  ⟨"EP", 12, [11256, 8755, 12223, 9200, 9612, 8653, 8466], 7473⟩,
  ⟨"NA", 5, [14052, 11125, 19601, 10621, 11709, 11118, 11234], 9432⟩,
  ⟨"NA", 12, [29191, 18058, 26103, 18038, 19543, 17515, 17046], 16445⟩,
  ⟨"SO", 5, [4766, 3504, 6236, 3014, 3051, 3259, 3098], 2641⟩,
  ⟨"SO", 12, [11772, 7103, 9231, 6135, 6946, 6183, 5716], 5597⟩]
/-- The error is at least `g` hundredths of a percent below every rival's. -/
def GainAtLeast (g : Nat) (c : Column) : Prop := ∀ r ∈ c.rivals, 10000 * c.own + g * r ≤ 10000 * r
instance (g c) : Decidable (GainAtLeast g c) := by unfold GainAtLeast; infer_instance
/-- Everywhere the gain is at least `lo`; in this region and horizon it is not even `hi`. -/
def SmallestGain (region : String) (days lo hi : Nat) : Prop :=
  (∀ c ∈ table, GainAtLeast lo c) ∧ ∃ c ∈ table, c.region = region ∧ c.days = days ∧ ¬ GainAtLeast hi c
instance (a b c d) : Decidable (SmallestGain a b c d) := by unfold SmallestGain; infer_instance
theorem claim : SmallestGain "EP" 5 5 6 := by decide
#print axioms claim
