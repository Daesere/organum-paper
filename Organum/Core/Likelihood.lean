/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.CoverageAt

/-!
# Likelihood, and the statement an accepted band must have

A group's withheld cases form a list `d`. The environment hides one of them and gives the others
to a band method as calibration cases. If the hidden case is equally likely to be at any
position of `d`, the likelihood that the band covers it is the fraction of positions `i` at
which the band built from the others covers the case at `i`. That fraction is the definition
here; no probability theory is used.

## Main definitions

* `Organum.Method`: a band method, from calibration cases to a band at given conditions.
* `Organum.Likelihood.likelihood`: covered positions out of all positions.
* `Organum.DrawHypothesis`: how the environment says it drew the hidden case.
* `Organum.Valid`: the statement an accepted band must have. It names a draw hypothesis, a
  level and a method, and nothing about how the method works, so any method with a proof of it
  can be accepted.
-/

namespace Organum

/-- A band method: from the calibration cases, the band at the conditions `x` (`none`: the whole
line). -/
abbrev Method (X : Type) : Type := List (X × Int) → X → Option (Int × Int)

namespace Likelihood

/-- Hold out position `i` of `d`: the band the method builds from the others covers its value. -/
def coveredAt {X : Type} (M : Method X) (d : List (X × Int)) (i : Nat) : Bool :=
  match d[i]? with
  | some p => Conformal.contains (M (d.eraseIdx i) p.1) p.2
  | none => false

/-- A likelihood as a fraction: `covered` of `total` equally likely positions. -/
structure Fraction where
  /-- the positions at which the band covers -/
  covered : Nat
  /-- all positions -/
  total : Nat
  deriving DecidableEq, Repr

/-- The likelihood that the band covers the hidden case, when the hidden case is equally likely
to be at any position of `d`: covered positions out of all. -/
def likelihood {X : Type} (M : Method X) (d : List (X × Int)) : Fraction :=
  ⟨(List.range d.length).countP (coveredAt M d), d.length⟩

/-- The fraction is at least the level: `covered / total ≥ k / n`. -/
def Fraction.AtLeast (p : Fraction) (l : Level) : Prop := l.k * p.total ≤ l.n * p.covered

end Likelihood

/-- How the environment says it drew the hidden case. Declared by the environment in the
challenge file; an answer may not state one. -/
inductive DrawHypothesis where
  /-- In each group, the hidden case is equally likely to be any one of the group's withheld
  cases; the other withheld cases are the calibration cases. -/
  | uniformAmongWithheld
  deriving DecidableEq, Repr

/-- The likelihood that a method's band covers the hidden case, under the draw hypothesis, given
the group's withheld cases `d`. -/
def DrawHypothesis.likelihood {X : Type} :
    DrawHypothesis → Method X → List (X × Int) → Likelihood.Fraction
  | .uniformAmongWithheld, M, d => Likelihood.likelihood M d

/-- **The likelihood statement.** Under the draw hypothesis `h`, the band from method `M` covers
the hidden case with likelihood at least `l`, whatever the group's withheld cases are. -/
def Valid {X : Type} (h : DrawHypothesis) (l : Level) (M : Method X) : Prop :=
  ∀ d : List (X × Int), (h.likelihood M d).AtLeast l

end Organum
