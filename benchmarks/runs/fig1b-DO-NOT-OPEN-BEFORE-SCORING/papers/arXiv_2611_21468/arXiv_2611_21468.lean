import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2611_21468_intake : Intake :=
  { source := "sha256:b4a17e1cb4467a07103b4a6fa42a9304d81f51dcd58ea692e8dbe840067138a8", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A nearby young stellar association or moving group, named by the group it
    is (not by any property of it). Differs from a free-text group name by
    making the group a checkable value. -/
inductive YoungStellarGroupName where
  /-- TW Hya association (TWA) -/
  | twHya
  /-- Beta Pictoris moving group (BPMG) -/
  | betaPictoris
  /-- Columba association (COL) -/
  | columba
  /-- Tucana-Horologium association (THA) -/
  | tucanaHorologium
  /-- AB Doradus moving group (ABDMG) -/
  | abDoradus
  /-- Ursa Major association (UMA) -/
  | ursaMajor
  deriving DecidableEq, Repr

/-- The chemistry scheme of an atmospheric model grid: chemical equilibrium,
    or disequilibrium driven by vertical mixing. -/
inductive AtmosphereChemistryScheme where
  /-- chemical equilibrium (CEQ) -/
  | equilibrium
  /-- disequilibrium chemistry from vertical mixing (NEQ) -/
  | disequilibrium
  deriving DecidableEq, Repr

/-- One model's row of a table of detection limits: for each young group, the
    minimum detectable companion mass (Jupiter masses) and effective
    temperature (kelvin) at one angular separation, under one atmospheric and
    evolutionary model with stated composition. Differs from
    `MixingSensitivityReach` (a single reach in an oscillation parameter) by
    giving per-group mass and temperature limits of a direct-imaging survey. -/
structure GroupMinimumDetectableLimits where
  /-- the model grid, as named in the table -/
  model : String
  /-- the chemistry scheme of the model -/
  chemistry : AtmosphereChemistryScheme
  /-- the C/O value as printed in the table's CO/FeH column -/
  carbonToOxygen : Rat
  /-- the Fe/H value as printed in the table's CO/FeH column -/
  metallicity : Rat
  /-- the angular separation of the limits, in arcsec -/
  separationArcsec : Rat
  /-- minimum detectable companion mass per group, in Jupiter masses -/
  minDetectableMassJupiter : YoungStellarGroupName → Rat
  /-- minimum detectable effective temperature per group, in kelvin -/
  minDetectableTeffKelvin : YoungStellarGroupName → Rat
  /-- how the group value is formed from the individual targets -/
  aggregation : String
  /-- which targets enter -/
  sample : String
  /-- how the limits were obtained -/
  method : String
  /-- where the values come from -/
  provenance : String

/-- A class of companion mass as a text names it. -/
inductive MassClassAsStated where
  /-- below the mass of Saturn, as the text says -/
  | subSaturn
  /-- above the mass of Jupiter, as the text says -/
  | superJupiter
  deriving DecidableEq, Repr

/-- A range of companion masses together with the mass class the text gives it.
    Differs from a bare pair of `StatedQuantity` bounds by keeping the text's
    own classification, so that the class can serve as the text's criterion. -/
structure MassRangeWithStatedClass where
  /-- the group the range refers to -/
  group : YoungStellarGroupName
  /-- the lower bound as stated -/
  lower : StatedQuantity
  /-- the upper bound as stated -/
  upper : StatedQuantity
  /-- the class the text gives to masses in this range -/
  label : MassClassAsStated
  /-- what the range is a range of -/
  scope : String
  /-- what the text says drives the spread of the range -/
  spreadSource : String
  /-- where the range comes from -/
  provenance : String

/-- Which side a comparison of two surveys' detection probabilities favours. -/
inductive DetectionComparisonFavours where
  /-- the first survey reaches higher detection probability -/
  | firstSurvey
  /-- the second survey reaches higher detection probability -/
  | secondSurvey
  /-- both reach similar detection probability -/
  | similar
  deriving DecidableEq, Repr

/-- A reported outcome of comparing the companion detection probabilities of
    two imaging surveys in one region of mass and separation, under stated
    model choices for converting brightness to mass. -/
structure SurveyDetectionProbabilityComparison where
  /-- the first survey compared -/
  firstSurvey : String
  /-- the second survey compared -/
  secondSurvey : String
  /-- the atmospheric model used for the first survey -/
  atmosphereModelFirst : String
  /-- the C/O of the first survey's model, when the text gives it -/
  carbonToOxygenFirst : Option Rat
  /-- the Fe/H of the first survey's model, when the text gives it -/
  metallicityFirst : Option Rat
  /-- the model used to derive masses for the second survey -/
  massModelSecond : String
  /-- which side the comparison favours -/
  favours : DetectionComparisonFavours
  /-- the mass region, in words -/
  massRegion : String
  /-- the lower separation bound, when stated -/
  separationLower : Option StatedQuantity
  /-- the upper separation bound, when stated -/
  separationUpper : Option StatedQuantity
  /-- the separation scope, in words -/
  separationScope : String
  /-- the size of the advantage, when stated -/
  advantage : Option StatedQuantity
  /-- how the compared samples were selected -/
  sampleSelection : String
  /-- how the comparison was made -/
  method : String
  /-- where the finding comes from -/
  provenance : String

/-- The size of the change in a detection probability between atmospheric
    models, in a stated region of separation and mass. -/
structure DetectionProbabilityModelVariation where
  /-- the quantity whose variation is reported -/
  quantity : String
  /-- the models compared -/
  modelsCompared : String
  /-- the lower separation bound as stated -/
  separationLower : StatedQuantity
  /-- the upper separation bound as stated -/
  separationUpper : StatedQuantity
  /-- the mass region, in words -/
  massRegion : String
  /-- the peak variation as stated -/
  peakVariation : StatedQuantity
  /-- where the value comes from -/
  provenance : String

/-- Detection limits at the table's separation under the BEX-ATMO
    chemical-equilibrium model. -/
def R513a953640df4c9e : Record GroupMinimumDetectableLimits :=
  { value :=
      { model := "bex-atmo2023-ceq"
        chemistry := AtmosphereChemistryScheme.equilibrium
        carbonToOxygen := (0.55 : Rat)
        metallicity := (0.0 : Rat)
        separationArcsec := (2.0 : Rat)
        minDetectableMassJupiter := (fun g => match g with
          | .twHya => (0.11 : Rat)
          | .betaPictoris => (0.14 : Rat)
          | .columba => (0.29 : Rat)
          | .tucanaHorologium => (0.28 : Rat)
          | .abDoradus => (0.46 : Rat)
          | .ursaMajor => (1.07 : Rat))
        minDetectableTeffKelvin := (fun g => match g with
          | .twHya => (263 : Rat)
          | .betaPictoris => (230 : Rat)
          | .columba => (268 : Rat)
          | .tucanaHorologium => (257 : Rat)
          | .abDoradus => (229 : Rat)
          | .ursaMajor => (233 : Rat))
        aggregation := "one value per group; the text calls the plotted group curves average sensitivity limits for each moving group and shows only groups with at least ten observed members"
        sample := "isolated targets and targets with disks of the three JWST NIRCam programs; binaries excluded"
        method := "calibrated contrast curves, corrected for the finite field of view, converted into minimum detectable companion mass and effective temperature with MADYS under the named model; the paper says its study is derived from the sensitivity in its long-wavelength NIRCam filter"
        provenance := "this paper, table of sensitivity limits at the stated separation" },
    intake := arXiv_2611_21468_intake }

/-- Detection limits at the table's separation under the Sonora Flame Skimmer
    equilibrium model with solar composition. -/
def R504964cdf494f3a7 : Record GroupMinimumDetectableLimits :=
  { value :=
      { model := "sonora-flame-skimmer-ceq"
        chemistry := AtmosphereChemistryScheme.equilibrium
        carbonToOxygen := (0.5 : Rat)
        metallicity := (0.0 : Rat)
        separationArcsec := (2.0 : Rat)
        minDetectableMassJupiter := (fun g => match g with
          | .twHya => (0.10 : Rat)
          | .betaPictoris => (0.13 : Rat)
          | .columba => (0.30 : Rat)
          | .tucanaHorologium => (0.29 : Rat)
          | .abDoradus => (0.47 : Rat)
          | .ursaMajor => (1.20 : Rat))
        minDetectableTeffKelvin := (fun g => match g with
          | .twHya => (272 : Rat)
          | .betaPictoris => (241 : Rat)
          | .columba => (272 : Rat)
          | .tucanaHorologium => (261 : Rat)
          | .abDoradus => (231 : Rat)
          | .ursaMajor => (232 : Rat))
        aggregation := "one value per group; the text calls the plotted group curves average sensitivity limits for each moving group and shows only groups with at least ten observed members"
        sample := "isolated targets and targets with disks of the three JWST NIRCam programs; binaries excluded"
        method := "calibrated contrast curves, corrected for the finite field of view, converted into minimum detectable companion mass and effective temperature with MADYS under the named model; C/O as printed in the table (the text gives Sonora C/O relative to solar); the paper says its study is derived from the sensitivity in its long-wavelength NIRCam filter"
        provenance := "this paper, table of sensitivity limits at the stated separation" },
    intake := arXiv_2611_21468_intake }

/-- Detection limits at the table's separation under the Sonora Flame Skimmer
    disequilibrium model with the most enhanced C/O and metallicity. -/
def R0925f12534ec177f : Record GroupMinimumDetectableLimits :=
  { value :=
      { model := "sonora-flame-skimmer-neq"
        chemistry := AtmosphereChemistryScheme.disequilibrium
        carbonToOxygen := (2.5 : Rat)
        metallicity := (2.0 : Rat)
        separationArcsec := (2.0 : Rat)
        minDetectableMassJupiter := (fun g => match g with
          | .twHya => (0.41 : Rat)
          | .betaPictoris => (0.71 : Rat)
          | .columba => (1.22 : Rat)
          | .tucanaHorologium => (1.22 : Rat)
          | .abDoradus => (1.99 : Rat)
          | .ursaMajor => (4.29 : Rat))
        minDetectableTeffKelvin := (fun g => match g with
          | .twHya => (510 : Rat)
          | .betaPictoris => (448 : Rat)
          | .columba => (512 : Rat)
          | .tucanaHorologium => (494 : Rat)
          | .abDoradus => (441 : Rat)
          | .ursaMajor => (462 : Rat))
        aggregation := "one value per group; the text calls the plotted group curves average sensitivity limits for each moving group and shows only groups with at least ten observed members"
        sample := "isolated targets and targets with disks of the three JWST NIRCam programs; binaries excluded"
        method := "calibrated contrast curves, corrected for the finite field of view, converted into minimum detectable companion mass and effective temperature with MADYS under the named model; the eddy diffusion strength used for this row is not stated; C/O as printed in the table (the text gives Sonora C/O relative to solar); the paper says its study is derived from the sensitivity in its long-wavelength NIRCam filter"
        provenance := "this paper, table of sensitivity limits at the stated separation" },
    intake := arXiv_2611_21468_intake }

/-- The mass range the paper itself calls sub-Saturn, for the TWA targets. -/
def R6b8aa9154f51a855 : Record MassRangeWithStatedClass :=
  { value :=
      { group := YoungStellarGroupName.twHya
        lower := { value := (0.09 : Rat), unit := "Jupiter masses", approximate := true }
        upper := { value := (0.41 : Rat), unit := "Jupiter masses", approximate := true }
        label := MassClassAsStated.subSaturn
        scope := "range of the minimum detectable mass for the TWA targets across the atmospheric and evolutionary models considered; the paragraph cites the mass panels of the sensitivity figure and the mass side of the table of limits at two arcsec, whose TWA column spans this range"
        spreadSource := "the paper says the spread is dictated by the selected CEQ/NEQ models and the Fe/H and C/O parameters"
        provenance := "this paper" },
    intake := arXiv_2611_21468_intake }

/-- The JWST-versus-SHINE comparison in the paper's best-case atmospheric model. -/
def R3650a8936383d182 : Record SurveyDetectionProbabilityComparison :=
  { value :=
      { firstSurvey := "the paper's JWST NIRCam programs, mass detection probability maps"
        secondSurvey := "VLT/SPHERE SHINE survey, mass detection probability maps"
        atmosphereModelFirst := "sonora-flame-skimmer-ceq (the paper's best case scenario, first row of the comparison figure)"
        carbonToOxygenFirst := none
        metallicityFirst := none
        massModelSecond := "BEX-COND"
        favours := DetectionComparisonFavours.firstSurvey
        massRegion := "between about one Jupiter mass and about one Saturn mass (the conclusion says between few Jupiter masses and about one Saturn mass)"
        separationLower := some { value := (50 : Rat), unit := "au", approximate := true }
        separationUpper := some { value := (500 : Rat), unit := "au", approximate := true }
        separationScope := "between the stated bounds"
        advantage := some { value := (50 : Rat), unit := "percent detection probability; the conclusion says up to this value", approximate := true }
        sampleSelection := "equal-size sub-samples matched in spectral type between the two surveys; the individual targets differ"
        method := "mean detection probability maps compared; different evolutionary models for the two surveys, so the paper says the comparison cannot be read as strictly one-to-one"
        provenance := "this paper; SHINE data from cited SHINE publications" },
    intake := arXiv_2611_21468_intake }

/-- The JWST-versus-SHINE comparison in the paper's extreme disequilibrium,
    high-metallicity model. -/
def R7e7de722f087d9b5 : Record SurveyDetectionProbabilityComparison :=
  { value :=
      { firstSurvey := "the paper's JWST NIRCam programs, mass detection probability maps"
        secondSurvey := "VLT/SPHERE SHINE survey, mass detection probability maps"
        atmosphereModelFirst := "sonora-flame-skimmer-neq (the paper's worst case scenario, second row of the comparison figure)"
        carbonToOxygenFirst := some (2.5 : Rat)
        metallicityFirst := some (2.0 : Rat)
        massModelSecond := "BEX-COND"
        favours := DetectionComparisonFavours.secondSurvey
        massRegion := "lower masses; described as an inversion of the trend found in the best case"
        separationLower := none
        separationUpper := none
        separationScope := "almost any separations"
        advantage := none
        sampleSelection := "equal-size sub-samples matched in spectral type between the two surveys; the individual targets differ"
        method := "mean detection probability maps compared; different evolutionary models for the two surveys, so the paper says the comparison cannot be read as strictly one-to-one"
        provenance := "this paper; SHINE data from cited SHINE publications" },
    intake := arXiv_2611_21468_intake }

/-- The peak model-to-model variation of the mass detection probability. -/
def Reac3378cb647e37f : Record DetectionProbabilityModelVariation :=
  { value :=
      { quantity := "model-to-model variation in F444W detection probability"
        modelsCompared := "the Sonora Flame Skimmer CEQ and NEQ models used for the detection probability maps of the filter comparison"
        separationLower := { value := (50 : Rat), unit := "au", approximate := true }
        separationUpper := { value := (500 : Rat), unit := "au", approximate := false }
        massRegion := "masses between about one Jupiter mass or below and about one Saturn mass"
        peakVariation := { value := (50 : Rat), unit := "percent detection probability", approximate := true }
        provenance := "this paper, detection probability maps computed with MADYS" },
    intake := arXiv_2611_21468_intake }

/-- Claim 1: We find that these programs are sensitive to sub-Saturn to Jupiter mass exoplanets with effective temperature (T$_\mathrm{eff}$) as low as $\lesssim 250$ K, already at $\sim 2$ arcsec.
    Read over the table of limits at the table's separation (the claim's
    "about two arcsec"): "as low as ≲ 250 K" as a minimum detectable
    temperature of at most 250 K; "Jupiter mass" as one Jupiter mass, the
    table's unit; "sub-Saturn" as lying in the mass range the paper itself
    calls sub-Saturn. Under the BEX-ATMO equilibrium model, the BPMG limits
    are a sub-Saturn mass with a temperature at most 250 K, and the ABDMG
    limits are a mass above that range but at most one Jupiter mass, again
    with a temperature at most 250 K. This proves the joint reading (mass and
    temperature in one configuration), which implies the separate reading. -/
theorem arXiv_2611_21468_claim_1 :
    R513a953640df4c9e.value.separationArcsec = (2.0 : Rat) ∧
    R6b8aa9154f51a855.value.label = MassClassAsStated.subSaturn ∧
    R6b8aa9154f51a855.value.lower.value ≤
      R513a953640df4c9e.value.minDetectableMassJupiter YoungStellarGroupName.betaPictoris ∧
    R513a953640df4c9e.value.minDetectableMassJupiter YoungStellarGroupName.betaPictoris ≤
      R6b8aa9154f51a855.value.upper.value ∧
    R513a953640df4c9e.value.minDetectableTeffKelvin YoungStellarGroupName.betaPictoris ≤ (250 : Rat) ∧
    R6b8aa9154f51a855.value.upper.value <
      R513a953640df4c9e.value.minDetectableMassJupiter YoungStellarGroupName.abDoradus ∧
    R513a953640df4c9e.value.minDetectableMassJupiter YoungStellarGroupName.abDoradus ≤ (1 : Rat) ∧
    R513a953640df4c9e.value.minDetectableTeffKelvin YoungStellarGroupName.abDoradus ≤ (250 : Rat) := by
  decide +kernel

/-- Claim 2: A comparison with the SHINE survey confirms that the improvements in mass sensitivity provided by JWST high-contrast imaging surveys outpace current ground observation for masses $\lesssim 1$ M$_{\mathrm{J}}$ and separations between $\sim20-500$ au, opening up a novel parameter space to explore.
    The sentence states the JWST advantage over SHINE without restricting the
    atmospheric model. The paper's SHINE comparison is made under two models:
    in the best case (Sonora CEQ) JWST is favoured, between about fifty and
    five hundred au (not from twenty au); in the extreme case (Sonora NEQ with
    the most enhanced C/O and Fe/H) the paper reports an inversion, with SHINE
    outperforming JWST at lower masses at almost any separation. So the
    comparison as reported does not favour JWST in both of its model cases;
    the negation is proved. The paper argues elsewhere that the extreme case
    does not apply; the sentence carries no such qualification. -/
theorem arXiv_2611_21468_claim_2 :
    R3650a8936383d182.value.favours = DetectionComparisonFavours.firstSurvey ∧
    R7e7de722f087d9b5.value.favours = DetectionComparisonFavours.secondSurvey ∧
    R7e7de722f087d9b5.value.carbonToOxygenFirst = some (2.5 : Rat) ∧
    R7e7de722f087d9b5.value.metallicityFirst = some (2.0 : Rat) ∧
    ¬ (R3650a8936383d182.value.favours = DetectionComparisonFavours.firstSurvey ∧
       R7e7de722f087d9b5.value.favours = DetectionComparisonFavours.firstSurvey) := by
  decide +kernel

/-- Claim 3: we show how the access to potentially low detectable masses (sub-Saturn to Jupiter) strongly depends on the expected atmospheric chemistry of the exoplanet population.
    Proved part: at the table's separation, going from the Sonora equilibrium
    model with solar composition to the Sonora disequilibrium model with the
    most enhanced C/O and Fe/H raises the minimum detectable mass in every one
    of the six groups; for TWA and COL the equilibrium limit lies in the range
    the paper calls sub-Saturn, while the COL limit under the disequilibrium
    model exceeds one Jupiter mass; and the reported peak model-to-model
    variation of the detection probability for masses up to about one Jupiter
    mass is above zero.
    not stated: strongly: the paper gives no threshold on the size of a change in detectable mass or detection probability that counts as a strong dependence. -/
theorem arXiv_2611_21468_claim_3 :
    R504964cdf494f3a7.value.separationArcsec = (2.0 : Rat) ∧
    R0925f12534ec177f.value.separationArcsec = (2.0 : Rat) ∧
    R504964cdf494f3a7.value.chemistry = AtmosphereChemistryScheme.equilibrium ∧
    R0925f12534ec177f.value.chemistry = AtmosphereChemistryScheme.disequilibrium ∧
    R504964cdf494f3a7.value.carbonToOxygen < R0925f12534ec177f.value.carbonToOxygen ∧
    R504964cdf494f3a7.value.metallicity < R0925f12534ec177f.value.metallicity ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.twHya <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.twHya ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.betaPictoris <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.betaPictoris ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.columba <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.columba ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.tucanaHorologium <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.tucanaHorologium ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.abDoradus <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.abDoradus ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.ursaMajor <
      R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.ursaMajor ∧
    R6b8aa9154f51a855.value.lower.value ≤
      R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.twHya ∧
    R504964cdf494f3a7.value.minDetectableMassJupiter YoungStellarGroupName.columba ≤
      R6b8aa9154f51a855.value.upper.value ∧
    (1 : Rat) < R0925f12534ec177f.value.minDetectableMassJupiter YoungStellarGroupName.columba ∧
    (0 : Rat) < Reac3378cb647e37f.value.peakVariation.value := by
  decide +kernel

end Organum
