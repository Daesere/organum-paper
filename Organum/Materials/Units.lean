/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Quantity

/-!
# Units for materials data

The units the Materials Project's values are stored in, each tied by a proved equation to the
seed units of `Organum.Core.Quantity`.

* the electronvolt, the atom and the mole are the seed units;
* the Bohr magneton `μB` is a measured unit: its factor is the CODATA 2022 value with its
  standard uncertainty, as an observation with its source.

A challenge states its values as whole numbers of a decimal unit `Organum.U`. The functions
`Organum.Materials.U.eV`, `eVPerAtom` and `bohrPerFormulaUnit` give that unit at the scale
`10 ^ k`, and the theorems below prove each equals the corresponding unit of
`Organum.UnitOf` at that scale, so a stored integer converts to any other unit with
`Organum.Quantity.si_toUnit` holding.

## Implementation notes

A formula unit is counted as one entity, as the atom is: `formulaUnit` is `UnitOf.atom`.
A magnetic moment has the dimension of current times length squared (`J T⁻¹`).
-/

namespace Organum.Materials

open UnitOf

namespace Dimension

/-- Magnetic moment, `L² I` (joule per tesla). -/
abbrev magneticMoment : Organum.Dimension := { length := 2, current := 1 }

end Dimension

/-- The CODATA 2022 recommended values, where the Bohr magneton is given. -/
def codata2022 : SourceEntry :=
  ⟨⟨1⟩, "CODATA 2022 recommended values", "https://physics.nist.gov/cgi-bin/cuu/Value?mub"⟩

/-- The Bohr magneton: `9.2740100657e-24` J T⁻¹ with standard uncertainty `0.0000000029e-24`
(CODATA 2022), as coherent SI units per Bohr magneton. -/
def bohrMagnetonFactor : MeasuredFactor where
  id := ⟨1⟩
  source := codata2022.source
  value := 92740100657 / 10 ^ 34
  uncertainty := 29 / 10 ^ 34

/-- The Bohr magneton, a measured unit. -/
def bohrMagneton : UnitOf Dimension.magneticMoment :=
  UnitOf.ofMeasured bohrMagnetonFactor (by norm_num [bohrMagnetonFactor])

/-- A formula unit, counted as one entity as the atom is. -/
def formulaUnit : UnitOf Organum.Dimension.N := UnitOf.atom

/-- The electronvolt per atom. -/
def eVPerAtom : UnitOf (Organum.Dimension.energy / Organum.Dimension.N) := electronvolt / atom

/-- The Bohr magneton per formula unit. -/
def bohrPerFormulaUnit : UnitOf (Dimension.magneticMoment / Organum.Dimension.N) :=
  bohrMagneton / formulaUnit

/-- The Bohr magneton rests on exactly one measured factor, the CODATA one. -/
theorem bohrMagneton_measured : bohrMagneton.measured = [bohrMagnetonFactor] := rfl

/-- The Bohr magneton is not exact: it rests on a measured factor. -/
theorem not_exact_bohrMagneton : ¬ bohrMagneton.Exact := by
  simp [UnitOf.Exact, bohrMagneton_measured]

/-- The electronvolt per atom is exact. -/
theorem exact_eVPerAtom : eVPerAtom.Exact := exact_div rfl rfl

/-- The Bohr magneton per formula unit rests on the CODATA factor only. -/
theorem bohrPerFormulaUnit_measured : bohrPerFormulaUnit.measured = [bohrMagnetonFactor] := rfl

/-- **The error of a moment in Bohr magnetons.** For `x` Bohr magnetons, if the true factor lies
within the CODATA interval, the SI value is off by at most `|x|` times the standard
uncertainty. -/
theorem si_error_bohrMagneton (x : Quantity bohrMagneton) (t : ℚ)
    (ht : bohrMagnetonFactor.Holds t) :
    |x.val * t - x.si| ≤ |x.val| * (29 / 10 ^ 34) :=
  Quantity.si_measured bohrMagnetonFactor (by norm_num [bohrMagnetonFactor]) x t ht

namespace U

/-- The decimal unit `10 ^ k` electronvolts, for stating values as whole numbers. -/
def eV (k : Int) : Organum.U := ⟨Organum.Dimension.energy, 1602176634, -28 + k⟩

/-- The decimal unit `10 ^ k` electronvolts per atom. -/
def eVPerAtom (k : Int) : Organum.U :=
  ⟨Organum.Dimension.energy / Organum.Dimension.N, 964853321233100184, -13 + k⟩

/-- The decimal unit `10 ^ k` Bohr magnetons per formula unit, at the CODATA 2022 value. -/
def bohrPerFormulaUnit (k : Int) : Organum.U :=
  ⟨Dimension.magneticMoment / Organum.Dimension.N, 92740100657 * 602214076, -19 + k⟩

end U

/-- A decimal unit that is a power-of-ten multiple of a unit of the open set has that unit's
factor. -/
theorem toUnitOf_factor (u : Organum.U) (h : 0 < u.mantissa) :
    (u.toUnitOf h).factor = (u.mantissa : ℚ) * 10 ^ u.exp10 := rfl

private theorem zpow_shift (m : ℚ) (a k : ℤ) :
    (10 : ℚ) ^ (a + k) * m = 10 ^ k * (10 ^ a * m) := by
  rw [zpow_add₀ (by norm_num), mul_assoc]; ring

/-- The decimal electronvolt unit is `10 ^ k` electronvolts. -/
theorem eV_factor (k : Int) :
    ((U.eV k).toUnitOf (by simp [U.eV])).factor = ((electronvolt).pow10 k).factor := by
  simp only [toUnitOf_factor, U.eV, factor_pow10, electronvolt]
  rw [show (-28 + k : ℤ) = k + (-28) by ring, zpow_add₀ (by norm_num)]
  have : (10 : ℚ) ^ (-28 : ℤ) = 1 / 10 ^ 28 := by norm_num
  rw [this]; ring

/-- The decimal eV-per-atom unit is `10 ^ k` electronvolts per atom. -/
theorem eVPerAtom_factor (k : Int) :
    ((U.eVPerAtom k).toUnitOf (by simp [U.eVPerAtom])).factor = ((eVPerAtom).pow10 k).factor := by
  simp only [toUnitOf_factor, U.eVPerAtom, factor_pow10, Materials.eVPerAtom, factor_div,
    electronvolt, atom]
  rw [show (-13 + k : ℤ) = k + (-13) by ring, zpow_add₀ (by norm_num)]
  have : (10 : ℚ) ^ (-13 : ℤ) = 1 / 10 ^ 13 := by norm_num
  rw [this]; norm_num; ring

/-- The decimal Bohr-magneton-per-formula-unit unit is `10 ^ k` Bohr magnetons per formula unit,
at the reported CODATA value. -/
theorem bohrPerFormulaUnit_factor (k : Int) :
    ((U.bohrPerFormulaUnit k).toUnitOf (by simp [U.bohrPerFormulaUnit])).factor =
      ((Materials.bohrPerFormulaUnit).pow10 k).factor := by
  simp only [toUnitOf_factor, U.bohrPerFormulaUnit, factor_pow10, Materials.bohrPerFormulaUnit,
    factor_div, Materials.bohrMagneton, Materials.formulaUnit, UnitOf.ofMeasured,
    bohrMagnetonFactor, atom]
  rw [show (-19 + k : ℤ) = k + (-19) by ring, zpow_add₀ (by norm_num)]
  have : (10 : ℚ) ^ (-19 : ℤ) = 1 / 10 ^ 19 := by norm_num
  rw [this]; norm_num; ring

end Organum.Materials
