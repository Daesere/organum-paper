/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Mathlib.Init

/-!
# Units in the type

A quantity carries its unit in its type, so quantities in different units cannot be compared or
added by accident. A fraction and a percentage, for instance, are `Qty U.one` and
`Qty U.percent`: different types.

## Main definitions

* `Organum.Dimension`: the exponents of the seven SI base dimensions.
* `Organum.U`: a unit, given by its dimension and its exact scale.
* `Organum.Qty`: an integer number of a unit, with the unit in the type.

## Implementation notes

A unit's scale is `mantissa * 10 ^ exp10` times the coherent SI unit of its dimension. Units are
compared by their fields, so the same scale written two ways gives two different units; the
constants below write each scale with a mantissa not divisible by ten. A quantity holds an
integer: to hold thousandths of a unit, use the unit `u.pow10 (-3)`.

Units and quantities use only natural numbers, integers and lists, so statements about them
depend on no axioms.
-/

namespace Organum

/-- The exponents of the seven SI base dimensions. -/
structure Dimension where
  /-- length (metre) -/
  length : Int := 0
  /-- mass (kilogram) -/
  mass : Int := 0
  /-- time (second) -/
  time : Int := 0
  /-- electric current (ampere) -/
  current : Int := 0
  /-- thermodynamic temperature (kelvin) -/
  temperature : Int := 0
  /-- amount of substance (mole) -/
  amount : Int := 0
  /-- luminous intensity (candela) -/
  luminosity : Int := 0
  deriving DecidableEq, Repr

namespace Dimension

/-- The dimension of a pure number. -/
def one : Dimension := {}

end Dimension

/-- A unit: a dimension and a scale of `mantissa * 10 ^ exp10` coherent SI units. -/
structure U where
  /-- what the unit measures -/
  dim : Dimension
  /-- the scale's digits -/
  mantissa : Nat := 1
  /-- the scale's power of ten -/
  exp10 : Int := 0
  deriving DecidableEq, Repr

namespace U

/-- The unit of a pure number, such as a fraction or a count. -/
def one : U := ⟨Dimension.one, 1, 0⟩

/-- A hundredth of a pure number. -/
def percent : U := ⟨Dimension.one, 1, -2⟩

/-- The metre. -/
def metre : U := ⟨{ length := 1 }, 1, 0⟩

/-- The kilogram. -/
def kilogram : U := ⟨{ mass := 1 }, 1, 0⟩

/-- The second. -/
def second : U := ⟨{ time := 1 }, 1, 0⟩

/-- The ampere. -/
def ampere : U := ⟨{ current := 1 }, 1, 0⟩

/-- The kelvin. -/
def kelvin : U := ⟨{ temperature := 1 }, 1, 0⟩

/-- The mole. -/
def mole : U := ⟨{ amount := 1 }, 1, 0⟩

/-- The candela. -/
def candela : U := ⟨{ luminosity := 1 }, 1, 0⟩

/-- The unit `10 ^ k` times as large: `u.pow10 (-3)` is a thousandth of `u`. -/
def pow10 (u : U) (k : Int) : U := { u with exp10 := u.exp10 + k }

theorem pow10_zero (u : U) : u.pow10 0 = u := by simp [pow10]

theorem pow10_pow10 (u : U) (j k : Int) : (u.pow10 j).pow10 k = u.pow10 (j + k) := by
  simp [pow10, Int.add_assoc]

/-- A fraction and a percentage are different units. -/
theorem one_ne_percent : one ≠ percent := by decide

end U

/-- A quantity: an integer number of the unit `u`, with `u` in its type. -/
structure Qty (u : U) where
  /-- the number of units -/
  v : Int
  deriving DecidableEq, Repr

end Organum
