/- arXiv 2511.22050, Tables 1–4: values and stated averages in ten-thousandths. -/
structure Row where
  tab : Nat
  measure : String
  values : List Int
  stated : Int
def table : List Row := [
  ⟨1, "Pearson", [-5330, -5552, -6448, -6463, -5675], -5852⟩,
  ⟨1, "Spearman", [-3586, -3964, -5526, -5537, -4365], -4600⟩,
  ⟨2, "Pearson", [-5548, -5767, -6895, -6965, -5699, -7150, -7507], -6504⟩,
  ⟨2, "Spearman", [-5981, -6175, -7357, -6848, -5915, -7593, -7685], -6793⟩,
  ⟨3, "Pearson", [861, 994, 2053, 1994, 1166], 1414⟩,
  ⟨3, "Spearman", [219, 793, 2901, 2685, 1122], 1544⟩,
  ⟨4, "Pearson", [2983, 2708, 2694, 2370, 1612, 4097, 3894], 2909⟩,
  ⟨4, "Spearman", [4028, 4162, 4591, 3751, 3046, 5047, 4491], 4159⟩]
/-- The stated average is within one unit of the last digit of the average of the listed values, which is all that rounding can explain. -/
def Follows (r : Row) : Prop := (r.values.sum - r.stated * r.values.length).natAbs ≤ r.values.length
instance (r) : Decidable (Follows r) := by unfold Follows; infer_instance
/-- Exactly the rows of this table have a stated average that does not follow, and there are `n` of them. -/
def Misfits (tab n : Nat) : Prop :=
  (∀ r ∈ table, ¬ Follows r ↔ r.tab = tab) ∧ (table.filter fun r => r.tab = tab).length = n
instance (a b) : Decidable (Misfits a b) := by unfold Misfits; infer_instance
theorem claim : Misfits 1 2 := by decide
#print axioms claim
