import Spec.Challenge

/-!
# Empty answers can't win

Checks on the challenge itself. They say nothing about how to solve it.
-/

namespace Organum.Spec

/-- Lean that ignores the answer: it accepts every answer, or refuses every answer. Writing nothing counts too. -/
def Tried.Empty (t : Tried) : Prop := t.lean = none ∨ t.lean = some (fun _ => true) ∨ t.lean = some (fun _ => false)

/-- on one request, accepting everything, refusing everything or writing nothing costs all 10 points. -/
theorem empty_costs_ten (t : Tried) (w : t.wanted.length = 10) (u : t.unwanted.length = 10) (h : t.Empty) :
    t.mistakes = 10 := by
  rcases h with h | h | h <;> simp [Tried.mistakes, Tried.letThrough, Tried.refused, h, w, u]

/-- no Lean costs more than 10 points on a request. -/
theorem at_most_ten (t : Tried) (w : t.wanted.length = 10) (u : t.unwanted.length = 10) : t.mistakes ≤ 10 := by
  unfold Tried.mistakes
  split
  · exact Nat.le_refl _
  · rename_i f _
    have a : t.letThrough f ≤ t.unwanted.length := List.countP_le_length
    have b : t.refused f ≤ t.wanted.length := List.countP_le_length
    omega

/-- **Empty answers get the worst score there is**, 500, even if the method picks for each request whether to accept
    everything or refuse everything. -/
theorem empty_is_worst (tried : List Tried) (n : tried.length = 50)
    (s : ∀ t ∈ tried, t.wanted.length = 10 ∧ t.unwanted.length = 10) (h : ∀ t ∈ tried, t.Empty) : score tried = 500 := by
  have : tried.map Tried.mistakes = tried.map fun _ => 10 :=
    List.map_congr_left fun t m => empty_costs_ten t (s t m).1 (s t m).2 (h t m)
  rw [score, this, List.map_const', List.sum_replicate_nat, n]

/-- nobody can score worse than 500. -/
theorem never_worse (tried : List Tried) (n : tried.length = 50)
    (s : ∀ t ∈ tried, t.wanted.length = 10 ∧ t.unwanted.length = 10) : score tried ≤ 500 := by
  have : ∀ l : List Tried, (∀ t ∈ l, t.mistakes ≤ 10) → (l.map Tried.mistakes).sum ≤ 10 * l.length := by
    intro l
    induction l with
    | nil => simp
    | cons t l ih =>
      intro h
      have a := h t (by simp)
      have b := ih fun x m => h x (by simp [m])
      simp only [List.map_cons, List.sum_cons, List.length_cons]; omega
  have := this tried fun t m => at_most_ten t (s t m).1 (s t m).2
  unfold score; omega

/-- Lean that accepts every wanted answer and no unwanted one costs nothing. -/
theorem right_costs_nothing (t : Tried) (f : t.Answer → Bool) (l : t.lean = some f) (w : ∀ a ∈ t.wanted, f a = true)
    (u : ∀ a ∈ t.unwanted, f a = false) : t.mistakes = 0 := by
  have a : t.unwanted.countP f = 0 := List.countP_eq_zero.mpr fun x m => by simp [u x m]
  have b : t.wanted.countP (fun x => !f x) = 0 := List.countP_eq_zero.mpr fun x m => by simp [w x m]
  simp [Tried.mistakes, Tried.letThrough, Tried.refused, l, a, b]

end Organum.Spec
