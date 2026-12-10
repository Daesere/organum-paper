/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Organum.Core.Observation

/-!
# Quantities in any unit, with proved conversions

A unit is declared once, anywhere, by its dimension and its factor to the coherent SI unit of
that dimension. The factor is either exact, a rational number fixed by definition, or measured,
a value reported by a source with an uncertainty. A quantity is an exact rational number of a
unit, with the unit, and so its dimension, in its type. Quantities of one dimension convert into
each other, automatically where a quantity of one unit is given and another is expected, and the
conversion keeps the value in SI units (`Organum.Quantity.si_toUnit`). Quantities of different
dimensions have no conversion, so they never compare.

## Main definitions

* `Organum.MeasuredFactor`: a conversion factor reported by a source, as an observation.
* `Organum.UnitOf`: a unit of a dimension, given by its factor.
* `Organum.Quantity`: an exact rational number of a unit, with the unit in the type.
* `Organum.Quantity.toUnit`: the conversion between units of one dimension.
* Seed units: the SI base units and named derived units, the SI prefixes, the electronvolt, the
  atom as an amount of substance, the pure number and the percentage.

## Main statements

* `Organum.Quantity.si_toUnit`: conversion keeps the value in SI units.
* `Organum.Quantity.toUnit_eq_iff`: two quantities of one dimension are equal after conversion
  exactly when their SI values are equal.
* `Organum.Quantity.si_measured`: for a measured unit, if the true factor lies in the interval
  the source reports, the SI value is off by at most the number of units times the
  uncertainty.

## Implementation notes

`Organum.U` and `Organum.Qty`, an integer number of a unit with a decimal scale, are left as
they were; `Organum.U.toUnitOf` and `Organum.Qty.toQuantity` read them as units and quantities
of this module.

A measured factor is data. That the true factor lies in the reported interval is the premise
`Organum.MeasuredFactor.Holds` of a theorem, never an axiom.

The automatic conversion is a coercion. It is found when the two units' dimensions are the same
term up to reducible unfolding, as they are when both are built from the named dimensions below;
otherwise write `x.toUnit v`, which checks the dimensions by unfolding them fully.
-/

namespace Organum

namespace Dimension

/-- Dimensions multiply by adding exponents. -/
instance : Mul Dimension :=
  ⟨fun a b ↦ ⟨a.length + b.length, a.mass + b.mass, a.time + b.time, a.current + b.current,
    a.temperature + b.temperature, a.amount + b.amount, a.luminosity + b.luminosity⟩⟩

/-- Dimensions divide by subtracting exponents. -/
instance : Div Dimension :=
  ⟨fun a b ↦ ⟨a.length - b.length, a.mass - b.mass, a.time - b.time, a.current - b.current,
    a.temperature - b.temperature, a.amount - b.amount, a.luminosity - b.luminosity⟩⟩

/-- Length, `L`. -/
abbrev L : Dimension := { length := 1 }

/-- Mass, `M`. -/
abbrev M : Dimension := { mass := 1 }

/-- Time, `T`. -/
abbrev T : Dimension := { time := 1 }

/-- Electric current, `I`. -/
abbrev I : Dimension := { current := 1 }

/-- Thermodynamic temperature, `Θ`. -/
abbrev Θ : Dimension := { temperature := 1 }

/-- Amount of substance, `N`. -/
abbrev N : Dimension := { amount := 1 }

/-- Luminous intensity, `J`. -/
abbrev J : Dimension := { luminosity := 1 }

/-- Frequency, `T⁻¹`. -/
abbrev frequency : Dimension := { time := -1 }

/-- Force, `M L T⁻²`. -/
abbrev force : Dimension := { length := 1, mass := 1, time := -2 }

/-- Pressure, `M L⁻¹ T⁻²`. -/
abbrev pressure : Dimension := { length := -1, mass := 1, time := -2 }

/-- Energy, `M L² T⁻²`. -/
abbrev energy : Dimension := { length := 2, mass := 1, time := -2 }

/-- Power, `M L² T⁻³`. -/
abbrev power : Dimension := { length := 2, mass := 1, time := -3 }

/-- Electric charge, `T I`. -/
abbrev charge : Dimension := { time := 1, current := 1 }

/-- Voltage, `M L² T⁻³ I⁻¹`. -/
abbrev voltage : Dimension := { length := 2, mass := 1, time := -3, current := -1 }

end Dimension

/-- A conversion factor reported by a source: how many coherent SI units one unit is, with an
uncertainty. It is an observation, recorded with its name, source and kind as `Organum.Obs` is. -/
structure MeasuredFactor where
  /-- this observation's name -/
  id : ObsId
  /-- who reports it -/
  source : Source
  /-- measurement, simulation, summary or copy -/
  kind : Kind := .measurement
  /-- the observations this one was derived from -/
  derivedFrom : List ObsId := []
  /-- the reported factor: coherent SI units per unit -/
  value : ℚ
  /-- the half-width of the interval the source gives for the factor -/
  uncertainty : ℚ
  deriving DecidableEq, Repr

/-- The premise that the true factor `t` lies in the interval the source reports. -/
def MeasuredFactor.Holds (m : MeasuredFactor) (t : ℚ) : Prop := |t - m.value| ≤ m.uncertainty

/-- A unit of the dimension `d`, declared once by how many coherent SI units one of it is. -/
structure UnitOf (d : Dimension) where
  /-- coherent SI units per one of this unit -/
  factor : ℚ
  /-- the factor is positive -/
  factor_pos : 0 < factor := by norm_num
  /-- the measured factors this one rests on; empty when the factor is exact by definition -/
  measured : List MeasuredFactor := []

namespace UnitOf

variable {d e : Dimension}

/-- The factor is exact by definition: it rests on no measured factor. -/
def Exact (u : UnitOf d) : Prop := u.measured = []

/-- A unit whose factor is the value a source reports. -/
def ofMeasured (m : MeasuredFactor) (h : 0 < m.value := by norm_num) : UnitOf d :=
  ⟨m.value, h, [m]⟩

/-- `q` of the unit `u`, as a unit. -/
def scale (u : UnitOf d) (q : ℚ) (hq : 0 < q := by norm_num) : UnitOf d :=
  ⟨q * u.factor, mul_pos hq u.factor_pos, u.measured⟩

/-- The unit `10 ^ k` times as large: `u.pow10 (-3)` is a thousandth of `u`. -/
def pow10 (u : UnitOf d) (k : ℤ) : UnitOf d :=
  ⟨10 ^ k * u.factor, mul_pos (zpow_pos (by norm_num) k) u.factor_pos, u.measured⟩

/-- The product of two units. -/
instance : HMul (UnitOf d) (UnitOf e) (UnitOf (d * e)) :=
  ⟨fun u v ↦ ⟨u.factor * v.factor, mul_pos u.factor_pos v.factor_pos, u.measured ++ v.measured⟩⟩

/-- The quotient of two units. -/
instance : HDiv (UnitOf d) (UnitOf e) (UnitOf (d / e)) :=
  ⟨fun u v ↦ ⟨u.factor / v.factor, div_pos u.factor_pos v.factor_pos, u.measured ++ v.measured⟩⟩

@[simp] theorem factor_scale (u : UnitOf d) (q : ℚ) (hq : 0 < q) :
    (u.scale q hq).factor = q * u.factor := rfl

@[simp] theorem factor_pow10 (u : UnitOf d) (k : ℤ) : (u.pow10 k).factor = 10 ^ k * u.factor :=
  rfl

@[simp] theorem factor_mul (u : UnitOf d) (v : UnitOf e) : (u * v).factor = u.factor * v.factor :=
  rfl

@[simp] theorem factor_div (u : UnitOf d) (v : UnitOf e) : (u / v).factor = u.factor / v.factor :=
  rfl

theorem exact_mul {u : UnitOf d} {v : UnitOf e} (hu : u.Exact) (hv : v.Exact) : (u * v).Exact :=
  by simp_all [Exact, HMul.hMul]

theorem exact_div {u : UnitOf d} {v : UnitOf e} (hu : u.Exact) (hv : v.Exact) : (u / v).Exact :=
  by simp_all [Exact, HDiv.hDiv]

/-! ### Seed units -/

/-- The unit of a pure number, such as a fraction or a count. -/
def one : UnitOf Dimension.one := ⟨1, by norm_num, []⟩

/-- A hundredth of a pure number. -/
def percent : UnitOf Dimension.one := ⟨1 / 100, by norm_num, []⟩

/-- The metre. -/
def metre : UnitOf Dimension.L := ⟨1, by norm_num, []⟩

/-- The kilogram. -/
def kilogram : UnitOf Dimension.M := ⟨1, by norm_num, []⟩

/-- The gram. -/
def gram : UnitOf Dimension.M := ⟨1 / 1000, by norm_num, []⟩

/-- The second. -/
def second : UnitOf Dimension.T := ⟨1, by norm_num, []⟩

/-- The ampere. -/
def ampere : UnitOf Dimension.I := ⟨1, by norm_num, []⟩

/-- The kelvin. -/
def kelvin : UnitOf Dimension.Θ := ⟨1, by norm_num, []⟩

/-- The mole. -/
def mole : UnitOf Dimension.N := ⟨1, by norm_num, []⟩

/-- The candela. -/
def candela : UnitOf Dimension.J := ⟨1, by norm_num, []⟩

/-- The hertz. -/
def hertz : UnitOf Dimension.frequency := ⟨1, by norm_num, []⟩

/-- The newton. -/
def newton : UnitOf Dimension.force := ⟨1, by norm_num, []⟩

/-- The pascal. -/
def pascal : UnitOf Dimension.pressure := ⟨1, by norm_num, []⟩

/-- The joule. -/
def joule : UnitOf Dimension.energy := ⟨1, by norm_num, []⟩

/-- The watt. -/
def watt : UnitOf Dimension.power := ⟨1, by norm_num, []⟩

/-- The coulomb. -/
def coulomb : UnitOf Dimension.charge := ⟨1, by norm_num, []⟩

/-- The volt. -/
def volt : UnitOf Dimension.voltage := ⟨1, by norm_num, []⟩

/-- The electronvolt: `1.602176634e-19` J, exact since the SI of 2019 fixed the elementary
charge. -/
def electronvolt : UnitOf Dimension.energy := ⟨1602176634 / 10 ^ 28, by norm_num, []⟩

/-- One atom (or any one entity) as an amount of substance: `1 / 6.02214076e23` mol, exact since
the SI of 2019 fixed the Avogadro constant. -/
def atom : UnitOf Dimension.N := ⟨1 / (602214076 * 10 ^ 15), by norm_num, []⟩

/-! ### SI prefixes -/

/-- `10 ^ 30` of a unit. -/
def quetta (u : UnitOf d) : UnitOf d := u.pow10 30
/-- `10 ^ 27` of a unit. -/
def ronna (u : UnitOf d) : UnitOf d := u.pow10 27
/-- `10 ^ 24` of a unit. -/
def yotta (u : UnitOf d) : UnitOf d := u.pow10 24
/-- `10 ^ 21` of a unit. -/
def zetta (u : UnitOf d) : UnitOf d := u.pow10 21
/-- `10 ^ 18` of a unit. -/
def exa (u : UnitOf d) : UnitOf d := u.pow10 18
/-- `10 ^ 15` of a unit. -/
def peta (u : UnitOf d) : UnitOf d := u.pow10 15
/-- `10 ^ 12` of a unit. -/
def tera (u : UnitOf d) : UnitOf d := u.pow10 12
/-- `10 ^ 9` of a unit. -/
def giga (u : UnitOf d) : UnitOf d := u.pow10 9
/-- `10 ^ 6` of a unit. -/
def mega (u : UnitOf d) : UnitOf d := u.pow10 6
/-- `10 ^ 3` of a unit. -/
def kilo (u : UnitOf d) : UnitOf d := u.pow10 3
/-- `10 ^ 2` of a unit. -/
def hecto (u : UnitOf d) : UnitOf d := u.pow10 2
/-- `10` of a unit. -/
def deca (u : UnitOf d) : UnitOf d := u.pow10 1
/-- `10 ^ -1` of a unit. -/
def deci (u : UnitOf d) : UnitOf d := u.pow10 (-1)
/-- `10 ^ -2` of a unit. -/
def centi (u : UnitOf d) : UnitOf d := u.pow10 (-2)
/-- `10 ^ -3` of a unit. -/
def milli (u : UnitOf d) : UnitOf d := u.pow10 (-3)
/-- `10 ^ -6` of a unit. -/
def micro (u : UnitOf d) : UnitOf d := u.pow10 (-6)
/-- `10 ^ -9` of a unit. -/
def nano (u : UnitOf d) : UnitOf d := u.pow10 (-9)
/-- `10 ^ -12` of a unit. -/
def pico (u : UnitOf d) : UnitOf d := u.pow10 (-12)
/-- `10 ^ -15` of a unit. -/
def femto (u : UnitOf d) : UnitOf d := u.pow10 (-15)
/-- `10 ^ -18` of a unit. -/
def atto (u : UnitOf d) : UnitOf d := u.pow10 (-18)
/-- `10 ^ -21` of a unit. -/
def zepto (u : UnitOf d) : UnitOf d := u.pow10 (-21)
/-- `10 ^ -24` of a unit. -/
def yocto (u : UnitOf d) : UnitOf d := u.pow10 (-24)
/-- `10 ^ -27` of a unit. -/
def ronto (u : UnitOf d) : UnitOf d := u.pow10 (-27)
/-- `10 ^ -30` of a unit. -/
def quecto (u : UnitOf d) : UnitOf d := u.pow10 (-30)

end UnitOf

/-- A quantity: an exact rational number of the unit `u`, with `u` and its dimension in its
type. -/
@[ext]
structure Quantity {d : Dimension} (u : UnitOf d) where
  /-- the number of units -/
  val : ℚ
  deriving DecidableEq, Repr

namespace Quantity

variable {d e : Dimension} {u v w : UnitOf d}

/-- The value in coherent SI units. -/
def si (x : Quantity u) : ℚ := x.val * u.factor

/-- The quantity `x` in the unit `v` of the same dimension. -/
def toUnit (v : UnitOf d) (x : Quantity u) : Quantity v := ⟨x.val * u.factor / v.factor⟩

/-- Quantities of one dimension convert automatically: where a quantity of the unit `v` is
expected, one of the unit `u` is converted by `Organum.Quantity.toUnit`. -/
instance (x : Quantity u) : CoeT (Quantity u) x (Quantity v) := ⟨x.toUnit v⟩

@[simp] theorem val_toUnit (x : Quantity u) :
    (x.toUnit v).val = x.val * u.factor / v.factor := rfl

/-- **Conversion keeps the value in SI units.** -/
@[simp] theorem si_toUnit (v : UnitOf d) (x : Quantity u) : (x.toUnit v).si = x.si := by
  simp only [si, val_toUnit]
  field_simp [v.factor_pos.ne']

theorem si_injective : Function.Injective (si (u := u)) := by
  intro x y h
  ext
  exact mul_right_cancel₀ u.factor_pos.ne' h

theorem eq_iff_si {x y : Quantity u} : x = y ↔ x.si = y.si :=
  ⟨congrArg si, fun h ↦ si_injective h⟩

/-- Two quantities of one dimension are equal after conversion exactly when their SI values
are. -/
theorem toUnit_eq_iff {x : Quantity u} {y : Quantity v} : x.toUnit v = y ↔ x.si = y.si := by
  rw [eq_iff_si, si_toUnit]

@[simp] theorem toUnit_self (x : Quantity u) : x.toUnit u = x := by
  rw [toUnit_eq_iff]

@[simp] theorem toUnit_toUnit (x : Quantity u) : (x.toUnit v).toUnit w = x.toUnit w := by
  rw [toUnit_eq_iff, si_toUnit, si_toUnit]

/-- Quantities of one unit are ordered by their numbers of units. -/
instance : LE (Quantity u) := ⟨fun x y ↦ x.val ≤ y.val⟩

/-- Quantities of one unit are ordered by their numbers of units. -/
instance : LT (Quantity u) := ⟨fun x y ↦ x.val < y.val⟩

instance (x y : Quantity u) : Decidable (x ≤ y) := inferInstanceAs (Decidable (x.val ≤ y.val))

instance (x y : Quantity u) : Decidable (x < y) := inferInstanceAs (Decidable (x.val < y.val))

theorem le_iff_si {x y : Quantity u} : x ≤ y ↔ x.si ≤ y.si :=
  (mul_le_mul_iff_left₀ u.factor_pos).symm

/-- Quantities of one unit add. -/
instance : Add (Quantity u) := ⟨fun x y ↦ ⟨x.val + y.val⟩⟩

/-- Quantities of one unit subtract. -/
instance : Sub (Quantity u) := ⟨fun x y ↦ ⟨x.val - y.val⟩⟩

/-- No units. -/
instance : Zero (Quantity u) := ⟨⟨0⟩⟩

/-- A quantity times a pure rational number. -/
instance : SMul ℚ (Quantity u) := ⟨fun q x ↦ ⟨q * x.val⟩⟩

/-- The product of two quantities, in the product of their units. -/
instance {u : UnitOf d} {v : UnitOf e} : HMul (Quantity u) (Quantity v) (Quantity (u * v)) :=
  ⟨fun x y ↦ ⟨x.val * y.val⟩⟩

/-- The quotient of two quantities, in the quotient of their units. -/
instance {u : UnitOf d} {v : UnitOf e} : HDiv (Quantity u) (Quantity v) (Quantity (u / v)) :=
  ⟨fun x y ↦ ⟨x.val / y.val⟩⟩

@[simp] theorem si_add (x y : Quantity u) : (x + y).si = x.si + y.si := add_mul _ _ _

@[simp] theorem si_mul {u : UnitOf d} {v : UnitOf e} (x : Quantity u) (y : Quantity v) :
    (x * y).si = x.si * y.si := by
  change x.val * y.val * (u.factor * v.factor) = x.val * u.factor * (y.val * v.factor)
  ring

@[simp] theorem si_div {u : UnitOf d} {v : UnitOf e} (x : Quantity u) (y : Quantity v) :
    (x / y).si = x.si / y.si := by
  change x.val / y.val * (u.factor / v.factor) = x.val * u.factor / (y.val * v.factor)
  rw [div_mul_div_comm]

/-- **A measured unit's error.** If the true factor `t` lies in the interval its source reports,
the value in SI units computed from the reported factor is off by at most the number of units
times the uncertainty. -/
theorem si_measured (m : MeasuredFactor) (h : 0 < m.value)
    (x : Quantity (UnitOf.ofMeasured (d := d) m h)) (t : ℚ) (ht : m.Holds t) :
    |x.val * t - x.si| ≤ |x.val| * m.uncertainty := by
  simp only [si, UnitOf.ofMeasured]
  rw [← mul_sub, abs_mul]
  exact mul_le_mul_of_nonneg_left ht (abs_nonneg _)

end Quantity

/-- The fixed unit `u`, `mantissa * 10 ^ exp10` coherent SI units, as a unit of the open set. -/
def U.toUnitOf (u : U) (h : 0 < u.mantissa := by decide) : UnitOf u.dim :=
  ⟨u.mantissa * 10 ^ u.exp10, mul_pos (Nat.cast_pos.mpr h) (zpow_pos (by norm_num) _), []⟩

/-- An integer number of the fixed unit `u`, as a quantity. -/
def Qty.toQuantity {u : U} (x : Qty u) (h : 0 < u.mantissa := by decide) :
    Quantity (u.toUnitOf h) :=
  ⟨x.v⟩

end Organum
