/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Mathlib.Init

/-!
# The finite coverage theorem for the split-conformal interval

Examples are pairs `(x, y)` with `y` an integer. A predictor is any `f : X → Int`. From `n`
calibration examples the interval at `x` is `[f x - r, f x + r]`, where `r` is the
`⌈0.9 (n + 1)⌉`-th smallest of the `n` absolute errors `|y - f x|` (the whole line when that rank
exceeds `n`).

## Main definitions

* `Organum.Conformal.interval`: the split-conformal interval.
* `Organum.Conformal.coveredCount`: how many hold-out choices are covered.
* `Organum.Conformal.Coverage`: the statement of the coverage theorem.

## Main statements

* `Organum.Conformal.coverage`: for any predictor and any list `d` of `n + 1` examples, when
  example `i` is held out and the interval is built from the other `n`, the held-out value is
  inside for at least 90% of the `n + 1` choices of `i`.

## Provenance

Ported from `strictverif/leanloop2/Conformal.lean` (statement, frozen at registration) and
`strictverif/leanloop2/Proof.lean` (proof), tag `leanloop2-results`. Definitions, statement and
proof are unchanged. As there, the theorem depends on `propext`, `Classical.choice` and
`Quot.sound`.
-/

namespace Organum.Conformal

/-- Insert into an ascending list. -/
def insertN (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertN x ys

/-- Insertion sort, ascending. -/
def sortN : List Nat → List Nat
  | [] => []
  | x :: xs => insertN x (sortN xs)

/-- The `k`-th smallest element (1-based); `none` when `k = 0` or `k` exceeds the length. -/
def kth (l : List Nat) (k : Nat) : Option Nat :=
  if 0 < k ∧ k ≤ l.length then (sortN l)[k - 1]? else none

/-- `⌈0.9 (n + 1)⌉` -/
def rank90 (n : Nat) : Nat := (9 * (n + 1) + 9) / 10

/-- The absolute error of the predictor on one example. -/
def err {X : Type} (f : X → Int) (p : X × Int) : Nat := (p.2 - f p.1).natAbs

/-- The radius from `n` calibration examples: the `⌈0.9 (n + 1)⌉`-th smallest of their absolute
errors (`none`: the whole line). -/
def radius {X : Type} (f : X → Int) (cal : List (X × Int)) : Option Nat :=
  kth (cal.map (err f)) (rank90 cal.length)

/-- The split-conformal interval at `x` (`none`: the whole line). -/
def interval {X : Type} (f : X → Int) (cal : List (X × Int)) (x : X) : Option (Int × Int) :=
  (radius f cal).map fun r ↦ (f x - r, f x + r)

/-- Whether an interval (`none`: the whole line) contains a value. -/
def contains : Option (Int × Int) → Int → Bool
  | none, _ => true
  | some (lo, hi), y => decide (lo ≤ y) && decide (y ≤ hi)

/-- Example `i` held out: the interval built from the other examples contains its value. -/
def coveredAt {X : Type} (f : X → Int) (d : List (X × Int)) (i : Nat) : Bool :=
  match d[i]? with
  | some p => contains (interval f (d.eraseIdx i) p.1) p.2
  | none => false

/-- How many of the hold-out choices `i < d.length` are covered. -/
def coveredCount {X : Type} (f : X → Int) (d : List (X × Int)) : Nat :=
  (List.range d.length).countP (coveredAt f d)

/-- The finite coverage theorem's statement: at least 90% of the `n + 1` hold-out choices are
covered. -/
def Coverage : Prop :=
  ∀ {X : Type} (f : X → Int) (d : List (X × Int)), 9 * d.length ≤ 10 * coveredCount f d

theorem insertN_perm (x : Nat) (l : List Nat) : (insertN x l).Perm (x :: l) := by
  induction l with
  | nil => simp [insertN]
  | cons y ys ih =>
    simp only [insertN]
    split
    · exact List.Perm.refl _
    · exact ((ih.cons y).trans (List.Perm.swap x y ys))

theorem sortN_perm (l : List Nat) : (sortN l).Perm l := by
  induction l with
  | nil => simp [sortN]
  | cons x xs ih =>
    simp only [sortN]
    exact (insertN_perm x _).trans (ih.cons x)

theorem insertN_sorted (x : Nat) (l : List Nat) (h : l.Pairwise (· ≤ ·)) :
    (insertN x l).Pairwise (· ≤ ·) := by
  induction l with
  | nil => simp [insertN]
  | cons y ys ih =>
    simp only [insertN]
    rw [List.pairwise_cons] at h
    split
    · rename_i hxy
      rw [List.pairwise_cons]
      refine ⟨?_, ?_⟩
      · intro a ha
        simp only [List.mem_cons] at ha
        rcases ha with ha | ha
        · omega
        · have := h.1 a ha; omega
      · exact List.pairwise_cons.mpr h
    · rename_i hxy
      rw [List.pairwise_cons]
      refine ⟨?_, ih h.2⟩
      intro a ha
      rw [(insertN_perm x ys).mem_iff, List.mem_cons] at ha
      rcases ha with ha | ha
      · omega
      · exact h.1 a ha

theorem sortN_sorted (l : List Nat) : (sortN l).Pairwise (· ≤ ·) := by
  induction l with
  | nil => simp [sortN]
  | cons x xs ih => simp only [sortN]; exact insertN_sorted x _ ih

theorem sorted_count (v r : Nat) : ∀ (s : List Nat) (m : Nat), s.Pairwise (· ≤ ·) →
    s[m]? = some r → r < v → m + 1 ≤ s.countP (fun x ↦ decide (x < v)) := by
  intro s
  induction s with
  | nil => intro m _ h; simp at h
  | cons a t ih =>
    intro m hs hm hrv
    rw [List.pairwise_cons] at hs
    cases m with
    | zero =>
      simp at hm
      rw [List.countP_cons]
      simp [hm, hrv]
    | succ m' =>
      simp only [List.getElem?_cons_succ] at hm
      have h1 := ih m' hs.2 hm hrv
      have har : a ≤ r := hs.1 r (List.mem_of_getElem? hm)
      rw [List.countP_cons]
      have : a < v := by omega
      simp [this]
      omega

theorem kth_ge (L : List Nat) (k r v : Nat) (h : kth L k = some r)
    (hc : L.countP (fun x ↦ decide (x < v)) < k) : v ≤ r := by
  unfold kth at h
  split at h
  · rename_i hk
    apply Classical.byContradiction
    intro hvr
    have h1 := sorted_count v r (sortN L) (k - 1) (sortN_sorted L) h (by omega)
    rw [(sortN_perm L).countP_eq] at h1
    omega
  · simp at h

theorem good_count (E : List Nat) (k : Nat) (hk : k ≤ E.length) :
    k ≤ E.countP (fun v ↦ decide (E.countP (fun x ↦ decide (x < v)) < k)) := by
  by_cases hall : ∀ a ∈ E, decide (E.countP (fun x ↦ decide (x < a)) < k) = true
  · rw [List.countP_eq_length.mpr hall]; exact hk
  · have hex : ∃ w, k ≤ E.countP (fun x ↦ decide (x < w)) := by
      apply Classical.byContradiction
      intro hn
      apply hall
      intro a _
      have : ¬ k ≤ E.countP (fun x ↦ decide (x < a)) := fun h ↦ hn ⟨a, h⟩
      simp; omega
    obtain ⟨w, hw⟩ := hex
    induction w using Nat.strongRecOn with
    | ind w ih =>
      by_cases hb : ∃ x ∈ E, x < w ∧ k ≤ E.countP (fun y ↦ decide (y < x))
      · obtain ⟨x, _, hxw, hx⟩ := hb
        exact ih x hxw hx
      · refine Nat.le_trans hw (List.countP_mono_left ?_)
        intro x hx hxw
        have : ¬ k ≤ E.countP (fun y ↦ decide (y < x)) :=
          fun h ↦ hb ⟨x, hx, by simpa using hxw, h⟩
        simp; omega

theorem range_count (p : Nat → Bool) : ∀ (l : List Nat),
    (List.range l.length).countP (fun i ↦ p (l.getD i 0)) = l.countP p := by
  intro l
  induction l generalizing p with
  | nil => simp
  | cons a t ih =>
    rw [List.length_cons, List.range_succ_eq_map, List.countP_cons, List.countP_map,
      List.countP_cons]
    have := ih p
    simp only [Function.comp_def, List.getD_cons_succ, List.getD_cons_zero]
    rw [this]

/-- **The finite coverage theorem.** -/
theorem coverage : Coverage := by
  intro X f d
  cases hN : d.length with
  | zero => simp
  | succ n =>
    let E := d.map (err f)
    let k := rank90 n
    have hkN : k ≤ E.length := by
      simp only [E, k, List.length_map, hN, rank90]; omega
    have h9 : 9 * (n + 1) ≤ 10 * k := by simp only [k, rank90]; omega
    have hg := good_count E k hkN
    rw [← range_count _ E] at hg
    have hmono : (List.range E.length).countP
        (fun i ↦ decide (E.countP (fun x ↦ decide (x < E.getD i 0)) < k))
        ≤ coveredCount f d := by
      unfold coveredCount
      have hlen : E.length = d.length := by simp [E]
      rw [hlen]
      apply List.countP_mono_left
      intro i hi hgi
      rw [List.mem_range] at hi
      simp only [decide_eq_true_eq] at hgi
      have hEi : E.getD i 0 = err f d[i] := by
        simp [E, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi]
      rw [hEi] at hgi
      unfold coveredAt
      rw [List.getElem?_eq_getElem hi]
      simp only [interval, radius]
      have hcl : (d.eraseIdx i).length = n := by
        rw [List.length_eraseIdx]; simp [hN]; omega
      rw [hcl]
      cases hr : kth ((d.eraseIdx i).map (err f)) (rank90 n) with
      | none => simp [contains]
      | some r =>
        have hsub : (((d.eraseIdx i).map (err f))).countP (fun x ↦ decide (x < err f d[i]))
            ≤ E.countP (fun x ↦ decide (x < err f d[i])) :=
          ((List.eraseIdx_sublist d i).map (err f)).countP_le
        have := kth_ge _ _ r (err f d[i]) hr (by simp only [k] at hgi; omega)
        simp only [err] at this
        simp [contains]
        omega
    omega

end Organum.Conformal
