
Two finished examples, about another table:

```lean4
def table : List Arm := [⟨"R01", 30, 2⟩, ⟨"R02", 25, 3⟩]
abbrev From (k : Nat) : Prop := ∀ b ∈ table, ∀ w ≥ k, harm w ⟨"R01", 30, 2⟩ ≤ harm w b
```
```lean4
theorem claim : From 5 := by
  intro b hb w hw
  simp only [table, List.mem_cons, List.not_mem_nil, or_false] at hb
  rcases hb with rfl | rfl <;> simp only [harm] <;> omega
```

```lean4
abbrev From (k : Nat) : Prop := ∀ w ≥ k, harm w ⟨"R01", 20, 4⟩ ≤ harm w ⟨"R02", 40, 1⟩
abbrev Never : Prop := ∀ k, ¬ From k
```
```lean4
theorem claim : Never := by
  intro k h
  have := h (k + 100) (by omega)
  simp only [harm] at this
  omega
```
