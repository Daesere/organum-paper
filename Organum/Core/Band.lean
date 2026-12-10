/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Likelihood

/-!
# The split-conformal band from a predictor and a width, and its interval score

The first proved route to `Organum.Valid`. An answer gives a predictor `f` and, optionally, a
width `w`. A case's score is `⌈|y - f x| / w x⌉` (a width of `0` counts as `1`); the band at
`x` is `f x ± r · w x`, with `r` the radius of `Organum.Conformal.radiusAt`.

## Main definitions

* `Organum.Conformal.band`: the band method.
* `Organum.intervalScore`: the interval score of a band on a value, times `n - k`.

## Main statements

* `Organum.Conformal.band_valid`: the band is valid at every level under
  `DrawHypothesis.uniformAmongWithheld`.
-/

namespace Organum

namespace Conformal

variable {X : Type}

/-- The width at `x`, at least `1`. -/
def scale (w : X → Nat) (x : X) : Nat := max 1 (w x)

theorem scale_pos (w : X → Nat) (x : X) : 0 < scale w x :=
  Nat.lt_of_lt_of_le Nat.one_pos (Nat.le_max_left _ _)

/-- `⌈|y - f x| / w x⌉`. -/
def score (f : X → Int) (w : X → Nat) (p : X × Int) : Nat :=
  ((p.2 - f p.1).natAbs + scale w p.1 - 1) / scale w p.1

/-- The band method from a predictor and a width, at level `l`. -/
def band (l : Level) (f : X → Int) (w : X → Nat) : Method X := fun cal x ↦
  (radiusAt (score f w) l cal).map fun r ↦ (f x - r * scale w x, f x + r * scale w x)

theorem score_le_iff (f : X → Int) (w : X → Nat) (p : X × Int) (r : Nat) :
    score f w p ≤ r ↔ f p.1 - r * scale w p.1 ≤ p.2 ∧ p.2 ≤ f p.1 + r * scale w p.1 := by
  have hs := scale_pos w p.1
  have hiff : score f w p ≤ r ↔ (p.2 - f p.1).natAbs ≤ r * scale w p.1 := by
    unfold score
    rw [← Nat.lt_succ_iff, Nat.div_lt_iff_lt_mul hs, Nat.succ_mul]
    omega
  rw [hiff]
  omega

theorem band_coveredAt (l : Level) (f : X → Int) (w : X → Nat) (d : List (X × Int)) (i : Nat) :
    Likelihood.coveredAt (band l f w) d i = coveredAtLevel (score f w) l d i := by
  unfold Likelihood.coveredAt coveredAtLevel insideAt band
  cases d[i]? with
  | none => rfl
  | some p =>
    simp only
    cases radiusAt (score f w) l (d.eraseIdx i) with
    | none => rfl
    | some r =>
      simp only [contains, ← Bool.decide_and]
      exact decide_eq_decide.mpr (score_le_iff f w p r).symm

/-- **The conformal route.** At every level, the band from any predictor and width is valid
under the hypothesis that the hidden case is equally likely to be any of the withheld cases. -/
theorem band_valid (l : Level) (f : X → Int) (w : X → Nat) :
    Valid .uniformAmongWithheld l (band l f w) := by
  intro d
  have h := coverageAt (score f w) l d
  unfold coveredCountAt at h
  simp only [DrawHypothesis.likelihood, Likelihood.likelihood, Likelihood.Fraction.AtLeast]
  have e : Likelihood.coveredAt (band l f w) d = coveredAtLevel (score f w) l d :=
    funext (band_coveredAt l f w d)
  rw [e]
  exact h

end Conformal

/-- The interval score of a band at level `l` on the value `y`, multiplied by `n - k`:
`(n - k) · (hi - lo) + 2n · (lo - y)⁺ + 2n · (y - hi)⁺`. Divided by `n - k` it is the usual
interval score at miss rate `(n - k) / n`. `none`: the band is the whole line. -/
def intervalScore (l : Level) : Option (Int × Int) → Int → Option Nat
  | none, _ => none
  | some (lo, hi), y =>
    some ((l.n - l.k) * (hi - lo).toNat + 2 * l.n * ((lo - y).toNat + (y - hi).toNat))

end Organum
