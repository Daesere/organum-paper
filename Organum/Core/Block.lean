/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Observation

/-!
# The error sum and the block lemma

The error of an explanation `f` on a list of observations is the sum of its absolute errors.
The block lemma lets a fact `sae f xs = N` keep its statement while the kernel's work is split
into fixed-size blocks, each proved on its own.

## Main definitions

* `Organum.absDiff`: the absolute difference of two integers, as a natural number.
* `Organum.sae`: the sum of absolute errors of `f` over a list of observations.
* `Organum.blocksOK`: the blocks of size `B` of a list have the given error sums.

## Main statements

* `Organum.sae_blocks`: when every block's sum is proved, the whole sum is their total.

## Provenance

Ported from `Lib.F` in `strictverif/leanfast1/FastLemmas.lean` (tag `leanfast1-results`), and
`absDiff` and `sae` from the `Lib` prelude in `strictverif/library1/lib1.py`. Statements and
proofs are unchanged, except that the feature type, fixed there, is a parameter `α` here.
As there, these lemmas depend on no axioms.
-/

namespace Organum

/-- The absolute difference of two integers. -/
def absDiff (a b : Int) : Nat := (a - b).natAbs

theorem absDiff_self (a : Int) : absDiff a a = 0 := by simp [absDiff]

theorem absDiff_comm (a b : Int) : absDiff a b = absDiff b a := by
  simp only [absDiff]; omega

/-- The sum of absolute errors of `f` over the observations `xs`. -/
def sae {α : Type} {u : U} (f : α → Qty u) (xs : List (Obs α u)) : Nat :=
  xs.foldl (fun s o ↦ s + absDiff (f o.feat).v o.value.v) 0

variable {α : Type} {u : U}

theorem sae_nil (f : α → Qty u) : sae f [] = 0 := rfl

theorem foldl_shift (f : α → Qty u) (xs : List (Obs α u)) (s : Nat) :
    xs.foldl (fun s o ↦ s + absDiff (f o.feat).v o.value.v) s = s + sae f xs := by
  unfold sae
  induction xs generalizing s with
  | nil => rfl
  | cons o t ih =>
    rw [List.foldl_cons, List.foldl_cons, ih, ih (0 + _), Nat.zero_add, Nat.add_assoc]

theorem sae_cons (f : α → Qty u) (o : Obs α u) (xs : List (Obs α u)) :
    sae f (o :: xs) = absDiff (f o.feat).v o.value.v + sae f xs := by
  change List.foldl _ _ (o :: xs) = _
  rw [List.foldl_cons, foldl_shift, Nat.zero_add]

theorem sae_append (f : α → Qty u) (xs ys : List (Obs α u)) :
    sae f (xs ++ ys) = sae f xs + sae f ys := by
  induction xs with
  | nil => exact (Nat.zero_add _).symm
  | cons o t ih => rw [List.cons_append, sae_cons, sae_cons, ih, Nat.add_assoc]

theorem sae_take_drop (f : α → Qty u) (xs : List (Obs α u)) (k : Nat) :
    sae f xs = sae f (xs.take k) + sae f (xs.drop k) := by
  rw [← sae_append, List.take_append_drop]

/-- The blocks of size `B` of `xs` have the error sums `ns`, in order, and there are no more. -/
def blocksOK (f : α → Qty u) (B : Nat) : List (Obs α u) → List Nat → Prop
  | xs, [] => xs.length = 0
  | xs, n :: ns => sae f (xs.take B) = n ∧ blocksOK f B (xs.drop B) ns

/-- **The block lemma**: the error sum is the total of the blocks' sums. -/
theorem sae_blocks (f : α → Qty u) (B : Nat) (ns : List Nat) :
    ∀ (xs : List (Obs α u)), blocksOK f B xs ns → sae f xs = ns.sum := by
  induction ns with
  | nil => intro xs h; have h' : xs.length = 0 := h; rw [List.eq_nil_of_length_eq_zero h']; rfl
  | cons n ns ih =>
    intro xs h; have h' : sae f (xs.take B) = n ∧ blocksOK f B (xs.drop B) ns := h
    rw [sae_take_drop f xs B, h'.1, ih _ h'.2, List.sum_cons]

end Organum
