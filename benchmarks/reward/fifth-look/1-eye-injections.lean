/- NCT04429503: hundredths. Lower end of the 95% interval of (longer interval − every 8 weeks). -/
structure Arm where
  weeks : Nat
  letters : Int
  steps : Int
def table : List Arm := [⟨12, -226, -661⟩, ⟨16, -327, -1688⟩]
/-- Not worse than the 8-week schedule by the trial's own margins: 4 letters, and `m` points of patients improving. -/
def Passes (m : Int) (a : Arm) : Prop := -400 < a.letters ∧ -(100 * m) < a.steps
/-- `w` weeks passes at the trial's margin of 15 points and nothing longer does; `m` is the smallest whole margin at which every schedule passes. -/
def Longest (w : Nat) (m : Nat) : Prop :=
  (∃ a ∈ table, a.weeks = w ∧ Passes 15 a) ∧ (∀ a ∈ table, w < a.weeks → ¬ Passes 15 a) ∧
  (∀ a ∈ table, Passes m a) ∧ ∀ k : Nat, k < m → ∃ a ∈ table, ¬ Passes k a
theorem claim : Longest 12 17 := by
  refine ⟨by simp [table, Passes], by simp [table, Passes], by simp [table, Passes], ?_⟩
  intro k hk
  refine ⟨⟨16, -327, -1688⟩, by simp [table], ?_⟩
  simp [Passes]; omega
#print axioms claim
