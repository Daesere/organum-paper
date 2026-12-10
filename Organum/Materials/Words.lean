/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Materials.Units

/-!
# Words for materials: band gap, formation energy, magnetic moment

One general word per quantity, with the method that computed it as a parameter, and under it the
Materials Project's version: GGA and GGA+U calculations with the MP2020 corrections
(`Organum.Materials.Method.mpGgaU2020`, and the words in `Organum.Materials.MP`).

A word fixes the dimension of its value and the unit it is written in, and each carries a few
proved properties: it keeps its meaning under a change of unit, and what it asserts is the same
statement about the value in SI units.

## Main definitions

* `Organum.Materials.Method`: how a property was computed.
* `Organum.Materials.BandGap`: a non-negative energy.
* `Organum.Materials.FormationEnergy`: an energy per atom, negative when forming releases energy.
* `Organum.Materials.MagneticMoment`: the total moment per formula unit.
* `Organum.Materials.MP.BandGap`, `MP.FormationEnergy`, `MP.MagneticMoment`: the same words
  with the method `Organum.Materials.Method.mpGgaU2020`.
-/

namespace Organum.Materials

/-- How a property was computed. A word takes it as a parameter, because a number has no meaning
until its method is named. -/
inductive Method where
  /-- Materials Project GGA and GGA+U calculations, with the MP2020 corrections to energies -/
  | mpGgaU2020
  /-- any other method, named by its number in the store -/
  | other (id : Nat)
  deriving DecidableEq, Repr

/-- The Materials Project method is not any numbered other method. -/
theorem Method.mpGgaU2020_ne_other (n : Nat) : Method.mpGgaU2020 ≠ Method.other n := by
  intro h; cases h

/-! ### Band gap -/

/-- **Band gap.** The energy gap of a material as computed by the method `m`, written in the
energy unit `u`. A gap is never negative. -/
structure BandGap (m : Method) (u : UnitOf Organum.Dimension.energy) where
  /-- the gap -/
  gap : Quantity u
  /-- a gap is not negative -/
  nonneg : 0 ≤ gap.val

namespace BandGap

variable {m : Method} {u v : UnitOf Organum.Dimension.energy}

/-- The same gap in another unit. -/
def toUnit (v : UnitOf Organum.Dimension.energy) (g : BandGap m u) : BandGap m v :=
  ⟨g.gap.toUnit v, by
    rw [Quantity.val_toUnit]
    exact div_nonneg (mul_nonneg g.nonneg u.factor_pos.le) v.factor_pos.le⟩

/-- The gap of a quantity, if it is not negative. -/
def ofQuantity? (x : Quantity u) : Option (BandGap m u) :=
  if h : 0 ≤ x.val then some ⟨x, h⟩ else none

/-- A gap is zero: the material has no gap, as a metal does. -/
def IsMetal (g : BandGap m u) : Prop := g.gap.val = 0

/-- A change of unit keeps the gap's value in SI units. -/
theorem si_toUnit (g : BandGap m u) : (g.toUnit v).gap.si = g.gap.si :=
  Quantity.si_toUnit v g.gap

/-- A gap is not negative in SI units either. -/
theorem si_nonneg (g : BandGap m u) : 0 ≤ g.gap.si :=
  mul_nonneg g.nonneg u.factor_pos.le

/-- A quantity is a gap exactly when it is not negative. -/
theorem ofQuantity?_isSome (x : Quantity u) : (ofQuantity? (m := m) x).isSome ↔ 0 ≤ x.val := by
  unfold ofQuantity?; split_ifs with h <;> simp [h]

/-- Being a metal is a statement about the SI value, whatever the unit. -/
theorem isMetal_iff_si (g : BandGap m u) : g.IsMetal ↔ g.gap.si = 0 := by
  unfold IsMetal Quantity.si
  rw [mul_eq_zero]; simp [u.factor_pos.ne']

/-- Being a metal does not depend on the unit. -/
theorem isMetal_toUnit (g : BandGap m u) : (g.toUnit v).IsMetal ↔ g.IsMetal := by
  rw [isMetal_iff_si, isMetal_iff_si, si_toUnit]

end BandGap

/-! ### Formation energy -/

/-- **Formation energy per atom.** The energy released (negative) or taken up (positive) in
forming a material from its elements, per atom, as computed by the method `m`, written in the unit
`u`. -/
structure FormationEnergy (m : Method) (u : UnitOf (Organum.Dimension.energy / Organum.Dimension.N))
    where
  /-- the energy per atom -/
  energy : Quantity u

namespace FormationEnergy

variable {m : Method} {u v : UnitOf (Organum.Dimension.energy / Organum.Dimension.N)}

/-- The same formation energy in another unit. -/
def toUnit (v : UnitOf (Organum.Dimension.energy / Organum.Dimension.N)) (f : FormationEnergy m u) :
    FormationEnergy m v :=
  ⟨f.energy.toUnit v⟩

/-- Forming the material releases energy. -/
def Exothermic (f : FormationEnergy m u) : Prop := f.energy.val < 0

/-- A material is no more stable than its elements when its formation energy is not negative. -/
def NotBelowElements (f : FormationEnergy m u) : Prop := 0 ≤ f.energy.val

/-- A change of unit keeps the energy in SI units. -/
theorem si_toUnit (f : FormationEnergy m u) : (f.toUnit v).energy.si = f.energy.si :=
  Quantity.si_toUnit v f.energy

/-- Releasing energy is a statement about the SI value, whatever the unit. -/
theorem exothermic_iff_si (f : FormationEnergy m u) : f.Exothermic ↔ f.energy.si < 0 := by
  unfold Exothermic Quantity.si
  constructor
  · intro h; exact mul_neg_of_neg_of_pos h u.factor_pos
  · intro h; exact neg_of_mul_neg_left h u.factor_pos.le

/-- Releasing energy does not depend on the unit. -/
theorem exothermic_toUnit (f : FormationEnergy m u) : (f.toUnit v).Exothermic ↔ f.Exothermic := by
  rw [exothermic_iff_si, exothermic_iff_si, si_toUnit]

/-- A formation energy either releases energy or does not fall below the elements. -/
theorem exothermic_or_notBelowElements (f : FormationEnergy m u) :
    f.Exothermic ∨ f.NotBelowElements := by
  unfold Exothermic NotBelowElements
  exact lt_or_ge _ _

/-- The two are exclusive. -/
theorem not_exothermic_and_notBelowElements (f : FormationEnergy m u) :
    ¬ (f.Exothermic ∧ f.NotBelowElements) := by
  unfold Exothermic NotBelowElements
  exact fun h ↦ absurd h.2 (not_le.mpr h.1)

end FormationEnergy

/-! ### Magnetic moment -/

/-- **Total magnetic moment per formula unit.** The moment of a material as computed by the
method `m`, per formula unit, written in the unit `u`. -/
structure MagneticMoment (m : Method)
    (u : UnitOf (Dimension.magneticMoment / Organum.Dimension.N)) where
  /-- the moment per formula unit -/
  moment : Quantity u

namespace MagneticMoment

variable {m : Method} {u v : UnitOf (Dimension.magneticMoment / Organum.Dimension.N)}

/-- The same moment in another unit. -/
def toUnit (v : UnitOf (Dimension.magneticMoment / Organum.Dimension.N)) (g : MagneticMoment m u) :
    MagneticMoment m v :=
  ⟨g.moment.toUnit v⟩

/-- The material has no net moment. -/
def NonMagnetic (g : MagneticMoment m u) : Prop := g.moment.val = 0

/-- The moment of `n` formula units, as a moment per formula unit scaled by `n`: the same moment
of a cell holding `n` formula units is `n` times as large. -/
def cell (n : ℚ) (g : MagneticMoment m u) : Quantity u := n • g.moment

/-- A change of unit keeps the moment in SI units. -/
theorem si_toUnit (g : MagneticMoment m u) : (g.toUnit v).moment.si = g.moment.si :=
  Quantity.si_toUnit v g.moment

/-- Having no net moment is a statement about the SI value, whatever the unit. -/
theorem nonMagnetic_iff_si (g : MagneticMoment m u) : g.NonMagnetic ↔ g.moment.si = 0 := by
  unfold NonMagnetic Quantity.si
  rw [mul_eq_zero]; simp [u.factor_pos.ne']

/-- Having no net moment does not depend on the unit. -/
theorem nonMagnetic_toUnit (g : MagneticMoment m u) : (g.toUnit v).NonMagnetic ↔ g.NonMagnetic := by
  rw [nonMagnetic_iff_si, nonMagnetic_iff_si, si_toUnit]

/-- A cell of no formula units has no moment; a cell of one has the moment itself. -/
theorem cell_zero_one (g : MagneticMoment m u) : g.cell 0 = 0 ∧ g.cell 1 = g.moment := by
  constructor
  · ext; simp [cell, HSMul.hSMul, SMul.smul]; rfl
  · ext; simp [cell, HSMul.hSMul, SMul.smul]

end MagneticMoment

/-! ### The Materials Project's version -/

namespace MP

/-- The Materials Project's band gap: GGA and GGA+U, as in `Organum.Materials.BandGap`. -/
abbrev BandGap (u : UnitOf Organum.Dimension.energy) : Type := Materials.BandGap .mpGgaU2020 u

/-- The Materials Project's formation energy per atom: GGA and GGA+U with the MP2020 corrections. -/
abbrev FormationEnergy (u : UnitOf (Organum.Dimension.energy / Organum.Dimension.N)) : Type :=
  Materials.FormationEnergy .mpGgaU2020 u

/-- The Materials Project's total magnetic moment per formula unit. -/
abbrev MagneticMoment (u : UnitOf (Dimension.magneticMoment / Organum.Dimension.N)) : Type :=
  Materials.MagneticMoment .mpGgaU2020 u

end MP

end Organum.Materials
