import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_05888_intake : Intake :=
  { source := "sha256:61af7b209ee4507143684ef29bc33028feec965224378b87189aaf1aa1462080", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- One row of a table of lattice free energies of a molecular crystal, as printed in the
lattice free-energy table of Kaur, Olehnovics, Kapil and Salvalaglio for the X23 set (this paper).
All energies are in kJ per mole of molecules: supercell values divided by the number of molecules
in the simulated cell.

The anharmonic lattice free energy is the solid free energy per molecule minus the gas-molecule
free energy. Both come from targeted free-energy calculations with a normalizing flow and
Bennett acceptance ratio (BAR) reweighting. These were trained on classical NVT molecular dynamics
with a Langevin thermostat and the solid's centre of mass held fixed. The cell volume is fixed and
nuclei are treated classically. The potential is MACE-MP-0b3 foundation models fine-tuned at the
vdW-DF2 level by Della Pia et al.

The harmonic lattice free energy is the classical harmonic approximation on the same potential:
phonopy for the solid, and rigid rotor with Eckart-projected normal modes for the gas molecule.

The correction is the anharmonic minus the harmonic lattice free energy. The uncertainties are
the values printed after the plus-minus sign; the table prints none for the harmonic value. -/
structure X23LatticeFreeEnergyRow where
  /-- the system's name as printed in the table -/
  system : String
  /-- the temperature of the molecular dynamics, in kelvin -/
  temperatureK : Nat
  /-- the number of molecules in the simulated unit cell -/
  nMol : Nat
  /-- anharmonic (normalizing flow with BAR) lattice free energy, kJ per mole of molecules -/
  anharmonic : Rat
  /-- printed uncertainty of the anharmonic lattice free energy, kJ per mole of molecules -/
  anharmonicUncertainty : Rat
  /-- harmonic lattice free energy, kJ per mole of molecules -/
  harmonic : Rat
  /-- anharmonic minus harmonic lattice free energy, kJ per mole of molecules -/
  correction : Rat
  /-- printed uncertainty of the correction, kJ per mole of molecules -/
  correctionUncertainty : Rat

/-- An average magnitude that a paper reports for a quantity over a set of systems, as printed,
whose per-system values the paper only plots and does not print. The flag records whether the
paper states the value as approximate. It differs from a mean recomputed from recorded values:
here the underlying values are not available, so the statistic itself is the observation. -/
structure ReportedMeanMagnitude where
  /-- the quantity whose magnitudes are averaged -/
  quantity : String
  /-- which statistic and over which systems -/
  statistic : String
  /-- the reported average magnitude, kJ per mole of molecules -/
  meanMagnitude : Rat
  /-- whether the paper states the value as approximate -/
  approximate : Bool

/-- An order of magnitude for a quantity that a paper takes from cited work and states only as
"on the order of" a value. It differs from `ReportedMeanMagnitude`: it is not a statistic over
named systems but a typical scale, and it is taken from another work, named in `citedSource`. -/
structure CitedOrderOfMagnitude where
  /-- the quantity whose typical scale is stated -/
  quantity : String
  /-- the stated order of magnitude, kJ per mole -/
  orderKJPerMol : Rat
  /-- the work the value is taken from, as cited -/
  citedSource : String

/-- Lattice free-energy table row for 1,4-cyclohexanedione. -/
def R157b0c8223bf7775 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "1,4-cyclohexanedione", temperatureK := 200, nMol := 2,
               anharmonic := -52.718, anharmonicUncertainty := 0.020,
               harmonic := -54.099, correction := 1.380, correctionUncertainty := 0.020 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for acetic acid. -/
def Ra5638e97566e3747 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "acetic acid", temperatureK := 200, nMol := 4,
               anharmonic := -31.678, anharmonicUncertainty := 0.010,
               harmonic := -31.548, correction := -0.130, correctionUncertainty := 0.010 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for adamantane. -/
def R4f0c2baf31ca6332 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "adamantane", temperatureK := 200, nMol := 2,
               anharmonic := -43.973, anharmonicUncertainty := 0.023,
               harmonic := -43.086, correction := -0.887, correctionUncertainty := 0.023 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for ammonia. -/
def R38aba479ab113a4c : Record X23LatticeFreeEnergyRow :=
  { value := { system := "ammonia", temperatureK := 190, nMol := 4,
               anharmonic := -8.776, anharmonicUncertainty := 0.008,
               harmonic := -7.030, correction := -1.746, correctionUncertainty := 0.008 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for anthracene. -/
def R4d50e456028835d6 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "anthracene", temperatureK := 200, nMol := 2,
               anharmonic := -60.171, anharmonicUncertainty := 0.023,
               harmonic := -60.163, correction := -0.008, correctionUncertainty := 0.023 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for benzene. -/
def R94c4528fb38d0730 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "benzene", temperatureK := 200, nMol := 4,
               anharmonic := -18.512, anharmonicUncertainty := 0.010,
               harmonic := -18.363, correction := -0.150, correctionUncertainty := 0.010 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for carbon dioxide. -/
def R942deaecaa10acd4 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "carbon dioxide", temperatureK := 190, nMol := 4,
               anharmonic := 2.248, anharmonicUncertainty := 0.007,
               harmonic := 3.124, correction := -0.876, correctionUncertainty := 0.007 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for cyanamide. -/
def R1032d0471bb82bd0 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "cyanamide", temperatureK := 200, nMol := 8,
               anharmonic := -46.764, anharmonicUncertainty := 0.007,
               harmonic := -47.968, correction := 1.204, correctionUncertainty := 0.007 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for cytosine. -/
def Ra62d6ad1df26a1d3 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "cytosine", temperatureK := 200, nMol := 4,
               anharmonic := -104.599, anharmonicUncertainty := 0.012,
               harmonic := -104.942, correction := 0.343, correctionUncertainty := 0.012 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for ethylcarbamate. -/
def R5fd358c7a56579c5 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "ethylcarbamate", temperatureK := 200, nMol := 2,
               anharmonic := -41.874, anharmonicUncertainty := 0.019,
               harmonic := -45.005, correction := 3.131, correctionUncertainty := 0.019 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for formamide. -/
def Rbeba7a7ee112c5f4 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "formamide", temperatureK := 100, nMol := 4,
               anharmonic := -59.384, anharmonicUncertainty := 0.003,
               harmonic := -59.161, correction := -0.223, correctionUncertainty := 0.003 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for imidazole. -/
def Rb4dbaaabda3795c2 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "imidazole", temperatureK := 200, nMol := 4,
               anharmonic := -46.399, anharmonicUncertainty := 0.008,
               harmonic := -46.439, correction := 0.040, correctionUncertainty := 0.008 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for naphthalene. -/
def R06bd454359ae6c50 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "naphthalene", temperatureK := 200, nMol := 2,
               anharmonic := -37.471, anharmonicUncertainty := 0.017,
               harmonic := -37.751, correction := 0.280, correctionUncertainty := 0.017 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for the alpha polymorph of oxalic acid. -/
def Rdcc932a0a404c6d2 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "oxalic acid (alpha)", temperatureK := 200, nMol := 4,
               anharmonic := -59.002, anharmonicUncertainty := 0.008,
               harmonic := -59.158, correction := 0.156, correctionUncertainty := 0.008 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for the beta polymorph of oxalic acid. -/
def Rab683bee8a1e5e7a : Record X23LatticeFreeEnergyRow :=
  { value := { system := "oxalic acid (beta)", temperatureK := 200, nMol := 2,
               anharmonic := -58.243, anharmonicUncertainty := 0.008,
               harmonic := -58.196, correction := -0.047, correctionUncertainty := 0.008 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for pyrazine. -/
def R66c66ec4f37bd719 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "pyrazine", temperatureK := 200, nMol := 2,
               anharmonic := -27.457, anharmonicUncertainty := 0.010,
               harmonic := -27.074, correction := -0.383, correctionUncertainty := 0.010 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for pyrazole. -/
def R43857ccdb16cc6d9 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "pyrazole", temperatureK := 200, nMol := 8,
               anharmonic := -35.512, anharmonicUncertainty := 0.009,
               harmonic := -36.307, correction := 0.795, correctionUncertainty := 0.009 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for triazine. -/
def R658c7b719eb05fd4 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "triazine", temperatureK := 200, nMol := 6,
               anharmonic := -27.416, anharmonicUncertainty := 0.010,
               harmonic := -26.278, correction := -1.138, correctionUncertainty := 0.010 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for trioxane. -/
def R08d895400bc22b13 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "trioxane", temperatureK := 200, nMol := 6,
               anharmonic := -33.084, anharmonicUncertainty := 0.011,
               harmonic := -31.843, correction := -1.241, correctionUncertainty := 0.011 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for uracil. -/
def Rc8b19d3573f9d1a7 : Record X23LatticeFreeEnergyRow :=
  { value := { system := "uracil", temperatureK := 200, nMol := 4,
               anharmonic := -89.076, anharmonicUncertainty := 0.011,
               harmonic := -88.952, correction := -0.124, correctionUncertainty := 0.011 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for urea. -/
def Rbfb6ddd25bca1e9b : Record X23LatticeFreeEnergyRow :=
  { value := { system := "urea", temperatureK := 200, nMol := 2,
               anharmonic := -60.433, anharmonicUncertainty := 0.009,
               harmonic := -62.916, correction := 2.484, correctionUncertainty := 0.009 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for hexamine. -/
def Ree2aa08511b6b0fb : Record X23LatticeFreeEnergyRow :=
  { value := { system := "hexamine", temperatureK := 200, nMol := 8,
               anharmonic := -54.209, anharmonicUncertainty := 0.017,
               harmonic := -52.822, correction := -1.387, correctionUncertainty := 0.017 },
    intake := arXiv_2612_05888_intake }

/-- Lattice free-energy table row for succinic acid. -/
def Raaeb5f563baae6fb : Record X23LatticeFreeEnergyRow :=
  { value := { system := "succinic acid", temperatureK := 200, nMol := 8,
               anharmonic := -77.185, anharmonicUncertainty := 0.019,
               harmonic := -78.491, correction := 1.306, correctionUncertainty := 0.019 },
    intake := arXiv_2612_05888_intake }

/-- The reported average magnitude of the entropic part of the anharmonic lattice free-energy
correction over the X23 crystals. The authors computed it from their per-system decomposition,
which they plot but do not print. -/
def R0a1d8b7db298afe5 : Record ReportedMeanMagnitude :=
  { value := { quantity := "entropic part (minus temperature times the anharmonic-minus-harmonic lattice entropy) of the anharmonic lattice free-energy correction",
               statistic := "average magnitude over all the molecular crystals in the X23",
               meanMagnitude := 1.00, approximate := true },
    intake := arXiv_2612_05888_intake }

/-- The reported average magnitude of the energetic part of the anharmonic lattice free-energy
correction over the X23 crystals. The authors computed it from their per-system decomposition,
which they plot but do not print. -/
def R4294ac02e89a7494 : Record ReportedMeanMagnitude :=
  { value := { quantity := "energetic part (anharmonic-minus-harmonic lattice internal energy) of the anharmonic lattice free-energy correction",
               statistic := "average magnitude over all the molecular crystals in the X23",
               meanMagnitude := 0.27, approximate := true },
    intake := arXiv_2612_05888_intake }

/-- The typical free-energy difference between polymorphs of a molecular crystal. The paper
takes it from cited work (Nyman and Day, cited as nyman_static_2015) and states it only as being
on the order of this value. -/
def R85c19a434450de20 : Record CitedOrderOfMagnitude :=
  { value := { quantity := "difference between polymorphs (crystal forms of one molecule)",
               orderKJPerMol := 1,
               citedSource := "nyman_static_2015, cited by this paper" },
    intake := arXiv_2612_05888_intake }

/-- the rows of the X23 lattice free-energy table, in printed order. -/
def x23LatticeRows : List X23LatticeFreeEnergyRow :=
  [R157b0c8223bf7775.value, Ra5638e97566e3747.value, R4f0c2baf31ca6332.value,
   R38aba479ab113a4c.value, R4d50e456028835d6.value, R94c4528fb38d0730.value,
   R942deaecaa10acd4.value, R1032d0471bb82bd0.value, Ra62d6ad1df26a1d3.value,
   R5fd358c7a56579c5.value, Rbeba7a7ee112c5f4.value, Rb4dbaaabda3795c2.value,
   R06bd454359ae6c50.value, Rdcc932a0a404c6d2.value, Rab683bee8a1e5e7a.value,
   R66c66ec4f37bd719.value, R43857ccdb16cc6d9.value, R658c7b719eb05fd4.value,
   R08d895400bc22b13.value, Rc8b19d3573f9d1a7.value, Rbfb6ddd25bca1e9b.value,
   Ree2aa08511b6b0fb.value, Raaeb5f563baae6fb.value]

/-- the absolute value of a rational number. -/
def ratMagnitude (x : Rat) : Rat := if x < 0 then -x else x

/-- the sum of a list of rational numbers. -/
def ratListSum (xs : List Rat) : Rat := xs.foldl (· + ·) 0

/-- the mean of the absolute values of a list of rational numbers (zero for the empty list). -/
def meanMagnitude (xs : List Rat) : Rat :=
  ratListSum (xs.map ratMagnitude) / (xs.length : Rat)

/-- how many entries of a list of rationals have absolute value strictly above `t`. -/
def countMagnitudeAbove (t : Rat) (xs : List Rat) : Nat :=
  (xs.filter (fun x => decide (t < ratMagnitude x))).length

/-- `x` is a number that, rounded to two decimal places, is printed as `v`. This is the
half-open interval of width one hundredth centred on `v`. -/
abbrev RoundsAtTwoDecimals (x v : Rat) : Prop := v - 0.005 ≤ x ∧ x < v + 0.005

/-- Claim 1: Across X23, anharmonic lattice free-energy corrections have a mean absolute magnitude of 0.85 kJ/mol, exceed 1 kJ/mol for approximately 40% of the systems, and are predominantly associated with configurational entropic contributions (approximately 1.00 kJ/mol of mean absolute magnitude), rather than energetic contributions (approximately 0.27 kJ/mol).

What is proved:
* The mean of the absolute corrections over the 23 table rows rounds to 0.85 at two decimals.
* Exactly 9 of the 23 rows have an absolute correction above 1 kJ/mol, a fraction of 9/23.
* The reported entropic average magnitude is 1.00, the energetic one is 0.27, and the entropic
  one is the larger.

not stated: approximately: the paper gives no tolerance for "approximately 40%"; it states only "Nine of the 23 systems", so the fraction 9/23 is proved without a closeness test.
not stated: predominantly: the paper gives no criterion for what share makes a contribution predominant; only that the entropic mean magnitude exceeds the energetic one is proved. -/
theorem arXiv_2612_05888_claim_1 :
    RoundsAtTwoDecimals (meanMagnitude (x23LatticeRows.map (·.correction))) 0.85 ∧
    countMagnitudeAbove 1 (x23LatticeRows.map (·.correction)) = 9 ∧
    x23LatticeRows.length = 23 ∧
    R0a1d8b7db298afe5.value.meanMagnitude = 1.00 ∧
    R4294ac02e89a7494.value.meanMagnitude = 0.27 ∧
    R4294ac02e89a7494.value.meanMagnitude < R0a1d8b7db298afe5.value.meanMagnitude := by
  decide +kernel

/-- Claim 2: These corrections are comparable to the free-energy differences separating competing molecular crystal polymorphs, highlighting the importance of accounting for anharmonicity when predicting their relative thermodynamic stability.

What is proved: the quantities the sentence compares, from the records.
* The mean absolute correction over the 23 table rows rounds to 0.85 kJ/mol.
* The lattice free-energy difference between the two oxalic acid polymorphs (beta minus alpha)
  is 0.759 kJ/mol anharmonic and 0.962 kJ/mol harmonic.
* The cited typical polymorph difference is on the order of 1 kJ/mol.

not stated: comparable: the paper only says the corrections are "the same order of magnitude separating polymorphs" and cites polymorph differences "on the order of" 1 kJ/mol; it gives no tolerance for being comparable or of the same order, so no closeness relation is proved.
not stated: importance: "highlighting the importance" is the authors' interpretation, not a relation between values, and the paper gives no test for it. -/
theorem arXiv_2612_05888_claim_2 :
    RoundsAtTwoDecimals (meanMagnitude (x23LatticeRows.map (·.correction))) 0.85 ∧
    Rab683bee8a1e5e7a.value.anharmonic - Rdcc932a0a404c6d2.value.anharmonic = 0.759 ∧
    Rab683bee8a1e5e7a.value.harmonic - Rdcc932a0a404c6d2.value.harmonic = 0.962 ∧
    R85c19a434450de20.value.orderKJPerMol = 1 := by
  decide +kernel

end Organum
