/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum

/-!
# Unit conversions, proved

Run at build time. Each `example` is a proof; each `#guard_msgs` is an expected refusal.
-/

namespace Organum.Test

open Organum UnitOf

/-! ## eV to J -/

example : (⟨1⟩ : Quantity electronvolt).toUnit joule = ⟨1602176634 / 10 ^ 28⟩ := by
  ext; simp [electronvolt, joule]

/-- The same conversion, made automatically where a quantity in joules is expected. -/
example : ((⟨1⟩ : Quantity electronvolt) : Quantity joule) = ⟨1602176634 / 10 ^ 28⟩ := by
  ext; simp [electronvolt, joule]

/-! ## eV/atom to J/mol -/

/-- One electronvolt per atom is `96485.3321233100184` J/mol, exactly. -/
example : (⟨1⟩ : Quantity (electronvolt / atom)) =
    ((⟨964853321233100184 / 10 ^ 13⟩ : Quantity (joule / mole)) : Quantity (electronvolt / atom))
    := by
  ext; simp [electronvolt, atom, joule, mole]; norm_num

example : ((⟨1⟩ : Quantity (electronvolt / atom)) : Quantity (joule / mole)) =
    ⟨964853321233100184 / 10 ^ 13⟩ := by
  ext; simp [electronvolt, atom, joule, mole]; norm_num

/-- The conversion is exact: both units rest on no measured factor. -/
example : (electronvolt / atom).Exact := exact_div rfl rfl

/-! ## A percentage against a fraction -/

/-- Converted, 50 % is the fraction 1/2. -/
example : ((⟨50⟩ : Quantity percent) : Quantity one) = ⟨1 / 2⟩ := by
  ext; simp [percent, one]; norm_num

/-- Without the conversion the numbers differ: 50 is not 1/2. Lean never compares them raw. -/
example : (⟨50⟩ : Quantity percent).val ≠ (⟨1 / 2⟩ : Quantity one).val := by norm_num

-- The integer quantities of `Organum.Qty` have no conversion: a percentage against a fraction
-- is refused.
/--
error: Type mismatch
  { v := 1 }
has type
  Qty U.one
but is expected to have type
  Qty U.percent
-/
#guard_msgs in
example : (⟨50⟩ : Qty U.percent) = (⟨1⟩ : Qty U.one) := rfl

-- In the new quantities too, a percentage given where a fraction's number is expected is
-- refused unless it is converted.
/--
error: Type mismatch
  x
has type
  Quantity percent
but is expected to have type
  ℚ
-/
#guard_msgs in
example (x : Quantity percent) : ℚ := x

/-! ## Different dimensions never compare -/

/--
error: Type mismatch
  y
has type
  Quantity second
but is expected to have type
  Quantity metre
-/
#guard_msgs in
example (x : Quantity metre) (y : Quantity second) : Prop := x = y

/-! ## Prefixes, and the old units read as new ones -/

example : ((⟨3⟩ : Quantity (kilo metre)) : Quantity metre) = ⟨3000⟩ := by
  ext; simp [kilo, metre]; norm_num

/-- `Qty U.percent`, an integer number of hundredths, read as a quantity and converted. -/
example : ((⟨50⟩ : Qty U.percent).toQuantity.toUnit one) = ⟨1 / 2⟩ := by
  ext; simp [Qty.toQuantity, U.toUnitOf, U.percent, one]; norm_num

/-! ## A measured unit (test data, not a real source) -/

/-- A factor reported as `2 ± 1/100` SI units, by the made-up source 0. -/
def testFactor : MeasuredFactor :=
  { id := ⟨0⟩, source := ⟨0⟩, value := 2, uncertainty := 1 / 100 }

/-- A unit of length resting on `testFactor`. -/
def testUnit : UnitOf Dimension.L := .ofMeasured testFactor (by norm_num [testFactor])

/-- It is not exact. -/
example : ¬ testUnit.Exact := by simp [UnitOf.Exact, testUnit, UnitOf.ofMeasured]

/-- Three of it is `6` metres by the reported factor, and within `3/100` of the true value
whenever the true factor is in the reported interval: a premise, not an axiom. -/
example (t : ℚ) (ht : testFactor.Holds t) :
    ((⟨3⟩ : Quantity testUnit) : Quantity metre) = ⟨6⟩ ∧
    |3 * t - (⟨3⟩ : Quantity testUnit).si| ≤ 3 / 100 := by
  refine ⟨?_, ?_⟩
  · ext; simp [testUnit, UnitOf.ofMeasured, testFactor, metre]; norm_num
  · have := Quantity.si_measured (d := Dimension.L) testFactor (by norm_num [testFactor]) ⟨3⟩ t ht
    norm_num [testFactor] at this
    exact this

end Organum.Test
