/- NCT02637037: 90% intervals of the ratio between the two factories' tablets, in percent. -/
structure Comparison where
  measure : String
  low : Nat
  high : Nat
def table : List Comparison := [
  ⟨"AUC", 93, 99⟩, ⟨"AUC", 96, 101⟩, ⟨"AUC", 94, 100⟩, ⟨"AUC", 95, 100⟩,
  ⟨"AUC", 96, 106⟩, ⟨"AUC", 93, 107⟩, ⟨"AUC", 99, 111⟩, ⟨"AUC", 96, 110⟩,
  ⟨"AUClast", 94, 99⟩, ⟨"AUClast", 97, 102⟩, ⟨"AUClast", 93, 98⟩, ⟨"AUClast", 95, 100⟩,
  ⟨"AUClast", 97, 108⟩, ⟨"AUClast", 95, 106⟩, ⟨"AUClast", 97, 109⟩, ⟨"AUClast", 95, 107⟩,
  ⟨"Cmax", 93, 103⟩, ⟨"Cmax", 90, 106⟩, ⟨"Cmax", 89, 105⟩, ⟨"Cmax", 87, 103⟩,
  ⟨"Cmax", 96, 107⟩, ⟨"Cmax", 92, 104⟩, ⟨"Cmax", 95, 106⟩, ⟨"Cmax", 94, 110⟩]
/-- The whole interval lies between 100 − p and 100 / (1 − p/100) percent. At p = 20 these are the usual limits, 80 and 125. -/
def Within (p : Nat) (c : Comparison) : Prop := 100 ≤ c.low + p ∧ c.high * (100 - p) ≤ 10000
instance (p c) : Decidable (Within p c) := by unfold Within; infer_instance
/-- Every comparison passes with limits `p`, and with any tighter whole limit some comparison fails. -/
def Tightest (p : Nat) : Prop := (∀ c ∈ table, Within p c) ∧ ∀ q < p, ∃ c ∈ table, ¬ Within q c
instance (p) : Decidable (Tightest p) := by unfold Tightest; infer_instance
theorem claim : Tightest 13 := by decide
#print axioms claim
