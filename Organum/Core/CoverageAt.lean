/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Coverage

/-!
# The finite coverage theorem at a level `k` of `n`

The theorem of `Organum.Core.Coverage`, with two things made parameters: the level, `k` of `n`
in place of 9 of 10, and the score, any `s : X × Int → Nat` in place of the absolute error of one
predictor. From `c` calibration examples the radius is the `⌈k (c + 1) / n⌉`-th smallest of
their scores (the whole line when that rank exceeds `c`), and an example is inside when its score
is at most the radius.

## Main definitions

* `Organum.Level`: a level, `k` of `n`.
* `Organum.Conformal.rankAt`: `⌈k (c + 1) / n⌉`.
* `Organum.Conformal.CoverageAt`: the statement.

## Main statements

* `Organum.Conformal.coverageAt`: for any score, any level and any list `d` of `n + 1` examples,
  when example `i` is held out and the radius is taken from the other `n`, the held-out example
  is inside for at least `k` of every `n` choices of `i`.

## Implementation notes

The ported theorem `Organum.Conformal.coverage` is left as it was. This proof reuses its lemmas
(`kth_ge`, `good_count`, `range_count`), which never mention the level or the score.
-/

namespace Organum

/-- A level: `k` of `n`. -/
structure Level where
  /-- how many -/
  k : Nat
  /-- of how many -/
  n : Nat
  /-- `n` is positive -/
  pos : 0 < n
  /-- `k` is at most `n` -/
  le : k ≤ n
  deriving Repr

namespace Conformal

/-- `⌈k (c + 1) / n⌉`: the rank of the calibration score that sets the radius from `c` cases. -/
def rankAt (l : Level) (c : Nat) : Nat := (l.k * (c + 1) + l.n - 1) / l.n

/-- The radius from the calibration examples: the `rankAt`-th smallest of their scores (`none`:
the whole line). -/
def radiusAt {X : Type} (s : X × Int → Nat) (l : Level) (cal : List (X × Int)) : Option Nat :=
  kth (cal.map s) (rankAt l cal.length)

/-- Example `p` is inside the band built from `cal`: its score is at most the radius. -/
def insideAt {X : Type} (s : X × Int → Nat) (l : Level) (cal : List (X × Int)) (p : X × Int) :
    Bool :=
  match radiusAt s l cal with
  | none => true
  | some r => decide (s p ≤ r)

/-- Example `i` held out: it is inside the band built from the other examples. -/
def coveredAtLevel {X : Type} (s : X × Int → Nat) (l : Level) (d : List (X × Int)) (i : Nat) :
    Bool :=
  match d[i]? with
  | some p => insideAt s l (d.eraseIdx i) p
  | none => false

/-- How many of the hold-out choices `i < d.length` are inside. -/
def coveredCountAt {X : Type} (s : X × Int → Nat) (l : Level) (d : List (X × Int)) : Nat :=
  (List.range d.length).countP (coveredAtLevel s l d)

/-- The statement: at least `k` of every `n` hold-out choices are inside. -/
def CoverageAt : Prop :=
  ∀ {X : Type} (s : X × Int → Nat) (l : Level) (d : List (X × Int)),
    l.k * d.length ≤ l.n * coveredCountAt s l d

theorem rankAt_le (l : Level) (c : Nat) : rankAt l c ≤ c + 1 := by
  have hm : l.k * (c + 1) ≤ l.n * (c + 1) := Nat.mul_le_mul_right _ l.le
  have h : (l.k * (c + 1) + l.n - 1) / l.n < c + 2 := by
    rw [Nat.div_lt_iff_lt_mul l.pos, Nat.add_mul]
    have : l.n * (c + 1) = c * l.n + l.n := by rw [Nat.mul_comm, Nat.add_mul, Nat.one_mul]
    have := l.pos
    omega
  unfold rankAt
  omega

theorem le_rankAt (l : Level) (c : Nat) : l.k * (c + 1) ≤ l.n * rankAt l c := by
  have h1 := Nat.div_add_mod (l.k * (c + 1) + l.n - 1) l.n
  have h2 := Nat.mod_lt (l.k * (c + 1) + l.n - 1) l.pos
  unfold rankAt
  omega

/-- **The finite coverage theorem at a level.** -/
theorem coverageAt : CoverageAt := by
  intro X s l d
  cases hN : d.length with
  | zero => simp
  | succ n =>
    let E := d.map s
    let k := rankAt l n
    have hkN : k ≤ E.length := by
      simp only [E, k, List.length_map, hN]; exact rankAt_le l n
    have hg := good_count E k hkN
    rw [← range_count _ E] at hg
    have hmono : (List.range E.length).countP
        (fun i ↦ decide (E.countP (fun x ↦ decide (x < E.getD i 0)) < k))
        ≤ coveredCountAt s l d := by
      unfold coveredCountAt
      have hlen : E.length = d.length := by simp [E]
      rw [hlen]
      apply List.countP_mono_left
      intro i hi hgi
      rw [List.mem_range] at hi
      simp only [decide_eq_true_eq] at hgi
      have hEi : E.getD i 0 = s d[i] := by
        simp [E, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi]
      rw [hEi] at hgi
      unfold coveredAtLevel
      rw [List.getElem?_eq_getElem hi]
      simp only [insideAt, radiusAt]
      have hcl : (d.eraseIdx i).length = n := by
        rw [List.length_eraseIdx]; simp [hN]; omega
      rw [hcl]
      cases hr : kth ((d.eraseIdx i).map s) (rankAt l n) with
      | none => rfl
      | some r =>
        have hsub : (((d.eraseIdx i).map s)).countP (fun x ↦ decide (x < s d[i]))
            ≤ E.countP (fun x ↦ decide (x < s d[i])) :=
          ((List.eraseIdx_sublist d i).map s).countP_le
        have := kth_ge _ _ r (s d[i]) hr (by simp only [k] at hgi; omega)
        simpa using this
    have hk := le_rankAt l n
    have := Nat.mul_le_mul_left l.n (Nat.le_trans hg hmono)
    simp only [k] at this
    omega

end Conformal

end Organum
