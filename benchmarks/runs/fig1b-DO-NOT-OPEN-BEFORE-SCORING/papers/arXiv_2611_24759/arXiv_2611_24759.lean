import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_24759_intake : Intake :=
  { source := "sha256:1c7d4dcc1e1c061d33466442818a792aa0c8519dc6b934bf2458326bea94f443", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- The shape class of a computed CO₂ adsorption isotherm of a porous framework, judged from the
    slope d ln n / d ln P of the room-temperature isotherm. No library word classifies isotherm
    shapes. This word is the four-class scheme of slope tests followed by a dual-site Langmuir
    fit, not the IUPAC types I–VI. -/
inductive CO2IsothermShapeClass where
  /-- the slope drops and then rises again (strong sites fill, then the pore fills). -/
  | twoStep
  /-- the slope clearly exceeds one at some pressure of one bar or above (cooperative filling). -/
  | sShaped
  /-- Langmuir-like, and the dual-site fit needs a steep, well-separated strong component. -/
  | steepLangmuir
  /-- Langmuir-like, and not steep Langmuir. -/
  | gradualLangmuir
  deriving DecidableEq, Repr

/-- A swing adsorption process, in which CO₂ adsorbed at one condition is released at another.
    No library word names swing processes. -/
inductive SwingAdsorptionProcess where
  /-- vacuum swing adsorption: release by lowering the pressure below ambient. -/
  | vsa
  /-- temperature swing adsorption: release by heating at fixed partial pressure. -/
  | tsa
  /-- pressure swing adsorption: adsorption at high pressure, release by lowering it. -/
  | psa
  /-- pressure–temperature swing adsorption: release by heating and lowering the pressure together. -/
  | ptsa
  deriving DecidableEq, Repr

/-- `10 ^ n` as a rational number, used to read values printed in decimal scientific notation. -/
def tenPowRat : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPowRat n

/-- A number printed in decimal scientific notation, mantissa × 10^exponent, kept in that form so
    that the printed digits are preserved. A plain `Rat` would lose the printed form. -/
structure DecimalScientific where
  /-- the printed mantissa. -/
  mantissa : Rat
  /-- the printed power of ten (non-negative). -/
  exponent : Nat

/-- The rational value of a decimal-scientific number. -/
def DecimalScientific.toRat (x : DecimalScientific) : Rat :=
  x.mantissa * tenPowRat x.exponent

/-- A scheme that sorts computed CO₂ isotherms into shape classes. The tests are applied in the
    order of `classes`, and the last class is the remainder. The thresholds are on the smoothed
    slope d ln n / d ln P of the 298 K isotherm and on a dual-site Langmuir fit
    n = q₁b₁P/(1+b₁P) + q₂b₂P/(1+b₂P) with b₁ > b₂. No library word describes such a scheme. -/
structure IsothermShapeClassificationScheme where
  /-- the classes, in the order their tests are applied. -/
  classes : List CO2IsothermShapeClass
  /-- two-step: the slope dips below this value (dimensionless). -/
  twoStepSlopeDipBelow : Rat
  /-- two-step: the slope then rises again by at least this much to a later peak (dimensionless). -/
  twoStepSlopeRiseAtLeast : Rat
  /-- S-shaped: the slope exceeds this value (dimensionless). -/
  sShapedSlopeAbove : Rat
  /-- S-shaped: at some pressure at or above this value, in bar. -/
  sShapedMinPressureBar : Rat
  /-- steep Langmuir: affinity ratio b₁/b₂ above this value (dimensionless). -/
  steepAffinityRatioAbove : Rat
  /-- steep Langmuir: strong-site capacity share q₁/(q₁+q₂) above this value (fraction). -/
  steepCapacityShareAbove : Rat
  /-- steep Langmuir: the dual-site fit must halve the root-mean-square residual in ln n of the
      single-site fit. -/
  steepDualSiteHalvesResidual : Bool

/-- A row of a top-candidate table from a computational CO₂ swing-adsorption screen of MOFs.
    In arXiv 2611.24759 (Tables S2 and S3) the conditions are: UMA-m external potential, PBE-D3
    CO₂ functional, K_H and Q⁰_st at 298 K, and names as in the CoRE MOF 2025 database. TSA adsorbs
    at 0.1 bar and 298 K and desorbs at 373 K. PTSA adsorbs at 10 bar and 298 K and desorbs at
    0.1 bar and 373 K. The rows are selected from the MOFs in the best 10 % of the swing by Δn that
    regenerate below the 3.6 GJ t⁻¹ amine benchmark, and ranked by Δn. No library word covers
    such rows. -/
structure MOFSwingCandidateRow where
  /-- the swing the table ranks for. -/
  swing : SwingAdsorptionProcess
  /-- CSD refcode. -/
  refcode : String
  /-- name or analog name; `none` where the table prints a dash. -/
  name : Option String
  /-- metal. -/
  metal : String
  /-- whether the framework has open metal sites. -/
  openMetalSites : Bool
  /-- RCSR topology; `none` where the table prints a dash. -/
  topology : Option String
  /-- computed CO₂ Henry constant K_H, in mmol g⁻¹ bar⁻¹. -/
  henryConstant : DecimalScientific
  /-- computed zero-loading isosteric heat Q⁰_st, in kJ mol⁻¹. -/
  zeroLoadingHeat : Rat
  /-- computed isotherm shape class. -/
  shapeClass : CO2IsothermShapeClass
  /-- computed working capacity Δn, in mmol g⁻¹. -/
  workingCapacity : Rat
  /-- computed regeneration energy E_regen, in GJ per tonne of CO₂. -/
  regenerationEnergy : Rat

/-- For one isotherm shape class, over the screened MOFs of that class, these values are reported:
    - the median depth of the deepest point of the CO₂ external potential U_ext, in kJ mol⁻¹;
    - the median diameter of the pore that holds that point, in Å, measured as the largest empty
      sphere (van der Waals radii) that contains it;
    - where reported, the median largest cavity diameter, in Å;
    - the paper's qualitative comparisons of site strength and pore size with other classes.

    In arXiv 2611.24759 these come from 298 K, the UMA-m external potential and the CoRE MOF 2025
    database. No library word covers per-class binding-site and pore statistics. -/
structure IsothermClassSiteAndPore where
  /-- the class described. -/
  shapeClass : CO2IsothermShapeClass
  /-- median depth of the strongest binding site, in kJ mol⁻¹. -/
  medianSiteDepth : Rat
  /-- median diameter of the pore holding the strongest site, in Å. -/
  medianPoreDiameter : Rat
  /-- median largest cavity diameter, in Å, if reported. -/
  medianLargestCavity : Option Rat
  /-- classes whose sites this class's sites are reported to be as strong as. -/
  siteStrengthAsStrongAs : List CO2IsothermShapeClass
  /-- classes whose sites this class's sites are reported to be weaker than. -/
  siteStrengthWeakerThan : List CO2IsothermShapeClass
  /-- classes whose pores this class's pores are reported to be similar to. -/
  poreSizeSimilarTo : List CO2IsothermShapeClass
  /-- classes whose largest cavities this class's are reported to be as wide as. -/
  largestCavityAsWideAs : List CO2IsothermShapeClass

/-- A reported comparison of isotherm shape classes by CO₂ working capacity Δn (uptake at
    adsorption minus uptake at desorption) across the MOFs of a screen, for a group of swings.
    Adsorption is at room temperature, and the heated swings desorb at the stated temperature.
    No library word covers it. -/
structure SwingWorkingCapacityClassReport where
  /-- the swings the statement covers. -/
  swings : List SwingAdsorptionProcess
  /-- classes reported as having the highest working capacities, or performing best. -/
  bestClasses : List CO2IsothermShapeClass
  /-- classes reported as performing poorly or falling behind. -/
  poorClasses : List CO2IsothermShapeClass
  /-- desorption temperature of the heated swings, in K. -/
  heatedSwingDesorptionTemperature : Rat

/-- `true` when no two entries of the list are equal. -/
private def ratsAllDistinct : List Rat → Bool
  | [] => true
  | x :: xs => xs.all (fun y => decide (x ≠ y)) && ratsAllDistinct xs

/-- The isotherm shape classification scheme of this paper's screen: four classes, assigned by
    slope tests in turn, then a dual-site Langmuir fit. -/
def R415a47120cdf5c7d : Record IsothermShapeClassificationScheme :=
  { value :=
      { classes := [CO2IsothermShapeClass.twoStep, CO2IsothermShapeClass.sShaped,
                    CO2IsothermShapeClass.steepLangmuir, CO2IsothermShapeClass.gradualLangmuir]
        twoStepSlopeDipBelow := (0.6 : Rat)
        twoStepSlopeRiseAtLeast := (0.2 : Rat)
        sShapedSlopeAbove := (1.15 : Rat)
        sShapedMinPressureBar := (1 : Rat)
        steepAffinityRatioAbove := (50 : Rat)
        steepCapacityShareAbove := (0.2 : Rat)
        steepDualSiteHalvesResidual := true }
    intake := arXiv_2611_24759_intake }

/-- TSA top-candidate table row APAZOI (supporting information), computed in this paper. -/
def Rffdd06c567997a38 : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.tsa, refcode := "APAZOI", name := none, metal := "La",
        openMetalSites := true, topology := none,
        henryConstant := { mantissa := (1.4 : Rat), exponent := 2 },
        zeroLoadingHeat := (36.0 : Rat), shapeClass := CO2IsothermShapeClass.gradualLangmuir,
        workingCapacity := (5.79 : Rat), regenerationEnergy := (1.03 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- TSA top-candidate table row DIWNAA (supporting information), computed in this paper. -/
def Red1e2c0e92dcadb5 : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.tsa, refcode := "DIWNAA", name := none, metal := "Mg",
        openMetalSites := true, topology := some "twt",
        henryConstant := { mantissa := (3.9 : Rat), exponent := 2 },
        zeroLoadingHeat := (39.8 : Rat), shapeClass := CO2IsothermShapeClass.steepLangmuir,
        workingCapacity := (6.89 : Rat), regenerationEnergy := (1.05 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- TSA top-candidate table row DUHSIL (supporting information), computed in this paper. -/
def R855efa0e802f8d64 : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.tsa, refcode := "DUHSIL", name := some "HPU-20 analog",
        metal := "Ni", openMetalSites := true, topology := none,
        henryConstant := { mantissa := (6.3 : Rat), exponent := 2 },
        zeroLoadingHeat := (42.8 : Rat), shapeClass := CO2IsothermShapeClass.gradualLangmuir,
        workingCapacity := (6.92 : Rat), regenerationEnergy := (0.99 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- TSA top-candidate table row EQUYOH (supporting information), computed in this paper. -/
def Rf4c9e6c314cc505a : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.tsa, refcode := "EQUYOH", name := none, metal := "Zn",
        openMetalSites := true, topology := none,
        henryConstant := { mantissa := (8.0 : Rat), exponent := 2 },
        zeroLoadingHeat := (43.5 : Rat), shapeClass := CO2IsothermShapeClass.steepLangmuir,
        workingCapacity := (6.33 : Rat), regenerationEnergy := (1.10 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- PTSA top-candidate table row VAGMEX (supporting information), computed in this paper. -/
def R3a54f15ce3d76110 : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.ptsa, refcode := "VAGMEX", name := some "SNU-30SC",
        metal := "Zn", openMetalSites := true, topology := some "lvt",
        henryConstant := { mantissa := (1.1 : Rat), exponent := 2 },
        zeroLoadingHeat := (38.7 : Rat), shapeClass := CO2IsothermShapeClass.twoStep,
        workingCapacity := (42.76 : Rat), regenerationEnergy := (0.50 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- PTSA top-candidate table row FEBXIV (supporting information), computed in this paper. -/
def Rb8aa6a99a602cb96 : Record MOFSwingCandidateRow :=
  { value :=
      { swing := SwingAdsorptionProcess.ptsa, refcode := "FEBXIV", name := some "CMOF-2",
        metal := "Cu", openMetalSites := true, topology := some "wbl",
        henryConstant := { mantissa := (2.3 : Rat), exponent := 0 },
        zeroLoadingHeat := (15.9 : Rat), shapeClass := CO2IsothermShapeClass.sShaped,
        workingCapacity := (47.89 : Rat), regenerationEnergy := (0.41 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- Median strongest-site depth and pore diameter of steep Langmuir MOFs in the screen. -/
def R4c7b48b08a613fca : Record IsothermClassSiteAndPore :=
  { value :=
      { shapeClass := CO2IsothermShapeClass.steepLangmuir
        medianSiteDepth := (40 : Rat), medianPoreDiameter := (4.2 : Rat)
        medianLargestCavity := none
        siteStrengthAsStrongAs := [], siteStrengthWeakerThan := []
        poreSizeSimilarTo := [], largestCavityAsWideAs := [] }
    intake := arXiv_2611_24759_intake }

/-- Median strongest-site depth and pore diameter of gradual Langmuir MOFs in the screen. The
    pores are reported as similarly narrow to, and the sites as weaker than, those of steep
    Langmuir MOFs. -/
def Rd1e7667df9e352e2 : Record IsothermClassSiteAndPore :=
  { value :=
      { shapeClass := CO2IsothermShapeClass.gradualLangmuir
        medianSiteDepth := (28 : Rat), medianPoreDiameter := (4.6 : Rat)
        medianLargestCavity := none
        siteStrengthAsStrongAs := []
        siteStrengthWeakerThan := [CO2IsothermShapeClass.steepLangmuir]
        poreSizeSimilarTo := [CO2IsothermShapeClass.steepLangmuir]
        largestCavityAsWideAs := [] }
    intake := arXiv_2611_24759_intake }

/-- Median strongest-site depth and pore diameter of S-shaped MOFs in the screen. These are
    reported as the weakest sites of the classes. -/
def Ree577d593dd538c6 : Record IsothermClassSiteAndPore :=
  { value :=
      { shapeClass := CO2IsothermShapeClass.sShaped
        medianSiteDepth := (20 : Rat), medianPoreDiameter := (6.6 : Rat)
        medianLargestCavity := none
        siteStrengthAsStrongAs := []
        siteStrengthWeakerThan := [CO2IsothermShapeClass.steepLangmuir,
          CO2IsothermShapeClass.gradualLangmuir, CO2IsothermShapeClass.twoStep]
        poreSizeSimilarTo := [], largestCavityAsWideAs := [] }
    intake := arXiv_2611_24759_intake }

/-- Median strongest-site depth, pore diameter and largest cavity of two-step MOFs in the screen.
    The sites are reported as strong as those of steep Langmuir MOFs, and the largest cavities as
    wide as those of S-shaped MOFs. -/
def R5415f7b05ec0ceed : Record IsothermClassSiteAndPore :=
  { value :=
      { shapeClass := CO2IsothermShapeClass.twoStep
        medianSiteDepth := (38 : Rat), medianPoreDiameter := (6.0 : Rat)
        medianLargestCavity := some (9.6 : Rat)
        siteStrengthAsStrongAs := [CO2IsothermShapeClass.steepLangmuir]
        siteStrengthWeakerThan := []
        poreSizeSimilarTo := []
        largestCavityAsWideAs := [CO2IsothermShapeClass.sShaped] }
    intake := arXiv_2611_24759_intake }

/-- Classes with the highest and the poor working capacities for VSA and TSA, over every MOF
    of the screen, computed in this paper. -/
def Rcef46eee5b8f5669 : Record SwingWorkingCapacityClassReport :=
  { value :=
      { swings := [SwingAdsorptionProcess.vsa, SwingAdsorptionProcess.tsa]
        bestClasses := [CO2IsothermShapeClass.steepLangmuir]
        poorClasses := [CO2IsothermShapeClass.sShaped]
        heatedSwingDesorptionTemperature := (373 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- Classes that perform best and that fall behind by working capacity for PSA and PTSA, over
    every MOF of the screen, computed in this paper. -/
def Rf5ddb4194006165b : Record SwingWorkingCapacityClassReport :=
  { value :=
      { swings := [SwingAdsorptionProcess.psa, SwingAdsorptionProcess.ptsa]
        bestClasses := [CO2IsothermShapeClass.sShaped, CO2IsothermShapeClass.twoStep]
        poorClasses := [CO2IsothermShapeClass.steepLangmuir]
        heatedSwingDesorptionTemperature := (373 : Rat) }
    intake := arXiv_2611_24759_intake }

/-- Claim 1: From our screening, we show how these materials can be characterized using four isotherm shapes, arising from their pore size and binding sites, which the Henry constant cannot distinguish.

    Formal reading, in four parts:
    - The screen's classification scheme has exactly four classes, and these cover every shape
      class.
    - Each class is assigned to a screened MOF.
    - The per-class median strongest-site depth and median pore diameter take a different value
      for each of the four classes.
    - The Henry constants of gradual and steep Langmuir MOFs interleave
      (gradual < steep < gradual < steep), so no range of K_H holds all MOFs of one of these
      shapes without one of the other.

    not stated: arising: the paper reports per-class median pore diameters and site depths, but
    gives no test that the shapes are caused by them; the theorem proves only that these medians
    differ between all four classes. -/
theorem arXiv_2611_24759_claim_1 :
    R415a47120cdf5c7d.value.classes.length = 4 ∧
    (∀ c : CO2IsothermShapeClass, c ∈ R415a47120cdf5c7d.value.classes) ∧
    (Rb8aa6a99a602cb96.value.shapeClass = CO2IsothermShapeClass.sShaped ∧
     R3a54f15ce3d76110.value.shapeClass = CO2IsothermShapeClass.twoStep ∧
     Red1e2c0e92dcadb5.value.shapeClass = CO2IsothermShapeClass.steepLangmuir ∧
     Rffdd06c567997a38.value.shapeClass = CO2IsothermShapeClass.gradualLangmuir ∧
     R4c7b48b08a613fca.value.shapeClass = CO2IsothermShapeClass.steepLangmuir ∧
     Rd1e7667df9e352e2.value.shapeClass = CO2IsothermShapeClass.gradualLangmuir ∧
     Ree577d593dd538c6.value.shapeClass = CO2IsothermShapeClass.sShaped ∧
     R5415f7b05ec0ceed.value.shapeClass = CO2IsothermShapeClass.twoStep ∧
     ratsAllDistinct [R4c7b48b08a613fca.value.medianSiteDepth, Rd1e7667df9e352e2.value.medianSiteDepth,
       Ree577d593dd538c6.value.medianSiteDepth, R5415f7b05ec0ceed.value.medianSiteDepth] = true ∧
     ratsAllDistinct [R4c7b48b08a613fca.value.medianPoreDiameter, Rd1e7667df9e352e2.value.medianPoreDiameter,
       Ree577d593dd538c6.value.medianPoreDiameter, R5415f7b05ec0ceed.value.medianPoreDiameter] = true ∧
     R855efa0e802f8d64.value.shapeClass = CO2IsothermShapeClass.gradualLangmuir ∧
     Rf4c9e6c314cc505a.value.shapeClass = CO2IsothermShapeClass.steepLangmuir ∧
     Rffdd06c567997a38.value.henryConstant.toRat < Red1e2c0e92dcadb5.value.henryConstant.toRat ∧
     Red1e2c0e92dcadb5.value.henryConstant.toRat < R855efa0e802f8d64.value.henryConstant.toRat ∧
     R855efa0e802f8d64.value.henryConstant.toRat < Rf4c9e6c314cc505a.value.henryConstant.toRat) := by
  refine ⟨by decide +kernel, fun c => by cases c <;> decide +kernel, by decide +kernel⟩

/-- Claim 2: We show that these shapes, rather than the binding strength alone, decide which MOFs suit which process: small pores with strong binding sites for vacuum and temperature swings at low pressure, large pores with weakly binding walls for pressure swings.

    Formal reading, in three parts:
    - For VSA and TSA, steep Langmuir MOFs have the highest working capacities. Compared with
      S-shaped MOFs, their median pore is smaller and their median site is deeper.
    - For PSA and PTSA, S-shaped MOFs are among those that perform best.
    - Rather than binding strength alone: two-step MOFs, whose sites are reported as strong as
      those of steep Langmuir MOFs, perform best for PSA and PTSA, while steep Langmuir MOFs fall
      behind there.

    "Small" and "large" pores, and "strong" and "weak" sites, are read as the paper's own
    comparison between these classes.

    not stated: decide: the paper reports which classes reach the highest working capacities in
    each swing, but gives no test that the shape causes this; the theorem proves only the
    reported association. -/
theorem arXiv_2611_24759_claim_2 :
    Rcef46eee5b8f5669.value.swings = [SwingAdsorptionProcess.vsa, SwingAdsorptionProcess.tsa] ∧
    CO2IsothermShapeClass.steepLangmuir ∈ Rcef46eee5b8f5669.value.bestClasses ∧
    R4c7b48b08a613fca.value.shapeClass = CO2IsothermShapeClass.steepLangmuir ∧
    Ree577d593dd538c6.value.shapeClass = CO2IsothermShapeClass.sShaped ∧
    R4c7b48b08a613fca.value.medianPoreDiameter < Ree577d593dd538c6.value.medianPoreDiameter ∧
    Ree577d593dd538c6.value.medianSiteDepth < R4c7b48b08a613fca.value.medianSiteDepth ∧
    Rf5ddb4194006165b.value.swings = [SwingAdsorptionProcess.psa, SwingAdsorptionProcess.ptsa] ∧
    CO2IsothermShapeClass.sShaped ∈ Rf5ddb4194006165b.value.bestClasses ∧
    R5415f7b05ec0ceed.value.shapeClass = CO2IsothermShapeClass.twoStep ∧
    CO2IsothermShapeClass.steepLangmuir ∈ R5415f7b05ec0ceed.value.siteStrengthAsStrongAs ∧
    CO2IsothermShapeClass.twoStep ∈ Rf5ddb4194006165b.value.bestClasses ∧
    CO2IsothermShapeClass.steepLangmuir ∈ Rf5ddb4194006165b.value.poorClasses := by
  decide +kernel

end Organum
