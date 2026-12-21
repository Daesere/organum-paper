import Organum.Core
import Organum.W4323670390

namespace Organum

/-- how this file came in. -/
def W2025910005_intake : Intake :=
  { source := "sha256:bad5a059284cd021138c335568d62aea151e6569be07533e62c43a0bf51d971a", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+e1eb80d5582b", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 7):

Claim 7: Our results suggest that spontaneous eye-blinks have acquired a role in social communication, similar to grooming, to adapt to complex social living during primate evolution.
No theorem. This is an evolutionary interpretation. The paper measures no communicative
function of blinking and no evolutionary change, and gives no test for "acquired a role".
It says itself that further studies are required to test this possibility.
-/

/-- A measure of spontaneous eye-blinking scored from video recordings of an animal.
    No library word covers blink behaviour. -/
inductive EyeBlinkMeasure where
  /-- blinks per minute. -/
  | blinkRate
  /-- time from the start to the completion of one blink, in milliseconds. -/
  | blinkDuration
  /-- percentage of blinks not associated with any body movement, such as head or eye movement. -/
  | isolatedBlinkRatio
  deriving DecidableEq, Repr

/-- A species-level descriptor used as a predictor of eye-blink measures in a comparison
    across primate species. -/
inductive PrimateSpeciesFactor where
  /-- mean body weight of the species, averaged across males and females. -/
  | bodyWeight
  /-- mean group size of the species, taken from cited compilations. -/
  | groupSize
  /-- diurnal or nocturnal activity rhythm. -/
  | activityRhythm
  /-- arboreal, semiarboreal or terrestrial habitat. -/
  | habitatType
  deriving DecidableEq, Repr

/-- Activity rhythm of a primate species. -/
inductive PrimateActivityRhythm where
  /-- active by day. -/
  | diurnal
  /-- active by night. -/
  | nocturnal
  deriving DecidableEq, Repr

/-- A P value as a paper reports it: an exact value, or only an upper bound
    (printed as "P < b"). -/
inductive PValueAsReported where
  /-- the paper prints the P value itself. -/
  | equals (p : Rat)
  /-- the paper prints only that P is below this bound. -/
  | below (bound : Rat)
  deriving DecidableEq, Repr

/-- The significance mark a results table prints next to a figure. Each mark has the
    meaning given in that table's own footnote. `unmarked`: the table prints no mark. -/
inductive TableSignificanceMark where
  /-- no mark printed. -/
  | unmarked
  /-- one asterisk printed. -/
  | oneStar
  /-- two asterisks printed. -/
  | twoStars
  /-- three asterisks printed. -/
  | threeStars
  deriving DecidableEq, Repr

/-- Direction of a trend of a measure against a predictor, as a paper states it in words. -/
inductive ReportedTrendDirection where
  /-- the measure rises as the predictor rises. -/
  | increasing
  /-- the measure falls as the predictor rises. -/
  | decreasing
  deriving DecidableEq, Repr

/-- The outcome of a significance test of the association between a blink measure and a
    species factor, as the paper states it in words, when the test statistic itself is not
    printed in the text. `controlledFor` lists the factors held as covariates (empty for a
    simple correlation). -/
structure ReportedSignificanceOutcome where
  /-- the blink measure. -/
  measure : EyeBlinkMeasure
  /-- the factor whose association with the measure is tested. -/
  factor : PrimateSpeciesFactor
  /-- the other factors in the analysis. -/
  controlledFor : List PrimateSpeciesFactor
  /-- the species analysed. -/
  population : String
  /-- the analysis. -/
  analysis : String
  /-- whether the paper states the association is significant. -/
  significant : Bool
  /-- where the underlying values are shown. -/
  basis : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- The direction of the trend of a blink measure against a species factor, as the paper
    states it in words. The slope itself is not printed in the text. -/
structure ReportedTrendOfBlinkMeasure where
  /-- the blink measure. -/
  measure : EyeBlinkMeasure
  /-- the factor. -/
  factor : PrimateSpeciesFactor
  /-- the species analysed. -/
  population : String
  /-- the stated direction. -/
  direction : ReportedTrendDirection
  /-- where the underlying values are shown. -/
  basis : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- Means of a blink measure in diurnal and nocturnal species, with the printed t test. -/
structure ActivityRhythmMeanComparison where
  /-- the blink measure. -/
  measure : EyeBlinkMeasure
  /-- the species compared. -/
  population : String
  /-- the first group. -/
  firstGroup : PrimateActivityRhythm
  /-- the printed mean of the first group. -/
  firstMean : Rat
  /-- the second group. -/
  secondGroup : PrimateActivityRhythm
  /-- the printed mean of the second group. -/
  secondMean : Rat
  /-- on what scale the means are given. -/
  meanScale : String
  /-- the unit, when printed with the means. -/
  unit : Option String
  /-- the printed t statistic. -/
  tStatistic : Rat
  /-- the printed degrees of freedom of the t test. -/
  tDegreesOfFreedom : Nat
  /-- the printed P value. -/
  p : PValueAsReported
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A multiple regression of a blink measure on body weight and one grouping factor
    entered as a dummy variable, with the printed fit and coefficients. -/
structure BodyWeightAdjustedGroupRegression where
  /-- the blink measure regressed. -/
  measure : EyeBlinkMeasure
  /-- the species analysed. -/
  population : String
  /-- how the regression was done. -/
  method : String
  /-- the grouping factor entered as a dummy variable. -/
  groupFactor : PrimateSpeciesFactor
  /-- how the dummy variable is coded; `none` when not stated. -/
  dummyCoding : Option String
  /-- the printed R squared. -/
  rSquared : Rat
  /-- numerator degrees of freedom of the printed F. -/
  fDfNumerator : Nat
  /-- denominator degrees of freedom of the printed F. -/
  fDfDenominator : Nat
  /-- the printed F statistic. -/
  fStatistic : Rat
  /-- the printed P of the model. -/
  modelP : PValueAsReported
  /-- the printed regression coefficient for body weight. -/
  bodyWeightCoefficient : Rat
  /-- its printed P. -/
  bodyWeightP : PValueAsReported
  /-- the printed regression coefficient for the grouping factor. -/
  groupFactorCoefficient : Rat
  /-- its printed P. -/
  groupFactorP : PValueAsReported
  /-- whether the paper states that the group difference remains significant in this model. -/
  groupDifferenceStatedStillSignificant : Bool
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- One row of a results table of a multiple regression of a blink measure on body weight
    and habitat type (dummy variables, arboreal as reference). Habitat coefficients are kept
    as the library's `PrintedValue`. Entries whose leading character looks like a rendered
    minus sign are kept as printed. -/
structure HabitatDummyRegressionRow where
  /-- the blink measure regressed. -/
  measure : EyeBlinkMeasure
  /-- the species analysed. -/
  population : String
  /-- how the regression was done. -/
  method : String
  /-- the printed R squared. -/
  rSquared : Rat
  /-- numerator degrees of freedom of the printed F. -/
  fDfNumerator : Nat
  /-- denominator degrees of freedom of the printed F. -/
  fDfDenominator : Nat
  /-- the printed F statistic. -/
  fStatistic : Rat
  /-- the mark printed on the F. -/
  fMark : TableSignificanceMark
  /-- the printed intercept. -/
  intercept : Rat
  /-- the printed body-weight coefficient. -/
  bodyWeightCoefficient : Rat
  /-- the mark printed on it. -/
  bodyWeightMark : TableSignificanceMark
  /-- the semiarboreal coefficient as printed. -/
  semiArborealCoefficient : PrintedValue
  /-- the mark printed on it. -/
  semiArborealMark : TableSignificanceMark
  /-- the terrestrial coefficient as printed. -/
  terrestrialCoefficient : PrintedValue
  /-- the mark printed on it. -/
  terrestrialMark : TableSignificanceMark
  /-- whether the coefficients are standardized; `none` when not stated. -/
  coefficientKind : Option String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- the diurnal species analysed after the activity-rhythm analysis. -/
private def blinkStudyDiurnalSpecies : String :=
  "diurnal primate species of the study, species-level values from individuals video-recorded at the Japan Monkey Centre, Yagiyama Zoological Park and Chiba Zoological Park"

/-- the source of the blink study's data. -/
private def blinkStudySource : String :=
  "this paper: blink measures scored by the authors from video recordings; species group sizes taken from cited compilations (Rowe; Smuts et al.; Campbell et al.; Rowe and Myers); the source of species body weights is not stated"

/-- the analysis behind the simple correlations. -/
private def blinkStudySimpleCorrelation : String :=
  "simple correlation across species on common-log values, significance as stated in the text"

/-- the analysis behind the group-size multiple regressions. -/
private def blinkStudyGroupSizeRegression : String :=
  "multiple regression across species on common-log values with body weight and group size as independent variables; significance of each coefficient as stated in the text"

/-- the habitat regression method. -/
private def blinkStudyHabitatMethod : String :=
  "multiple regression on common-log values with body weight and habitat type (dummy variables, arboreal as reference) as independent variables"

/-- Blink rate and body weight, simple correlation, diurnal species. -/
def Rd74a10d05f418cbd : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkRate, factor := .bodyWeight, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := true, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink duration and body weight, simple correlation, diurnal species. -/
def R7a6f7a25f7654eea : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkDuration, factor := .bodyWeight, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := true, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Isolated blink ratio and body weight, simple correlation, diurnal species. -/
def R9b85188a9801f01b : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .isolatedBlinkRatio, factor := .bodyWeight, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := true, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink rate and group size, simple correlation, diurnal species. -/
def Rf5eb0f5dd9fde5cb : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkRate, factor := .groupSize, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := true, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink duration and group size, simple correlation, diurnal species. -/
def Re8c9bc7811c1edc4 : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkDuration, factor := .groupSize, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := false, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Isolated blink ratio and group size, simple correlation, diurnal species. -/
def Rd0b8b7b2f7785d86 : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .isolatedBlinkRatio, factor := .groupSize, controlledFor := [],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudySimpleCorrelation,
        significant := false, basis := "coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink rate and group size with body weight controlled, diurnal species. -/
def Rd71fc3d35e0bf996 : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkRate, factor := .groupSize, controlledFor := [.bodyWeight],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudyGroupSizeRegression,
        significant := true, basis := "unstandardized coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink duration and group size with body weight controlled, diurnal species. -/
def R57a56e56163be893 : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .blinkDuration, factor := .groupSize, controlledFor := [.bodyWeight],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudyGroupSizeRegression,
        significant := false, basis := "unstandardized coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Isolated blink ratio and group size with body weight controlled, diurnal species. -/
def R2a63f20d234a154f : Record ReportedSignificanceOutcome :=
  { value :=
      { measure := .isolatedBlinkRatio, factor := .groupSize, controlledFor := [.bodyWeight],
        population := blinkStudyDiurnalSpecies, analysis := blinkStudyGroupSizeRegression,
        significant := false, basis := "unstandardized coefficients shown only in a figure",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Direction of blink rate against group size, as stated in the text. -/
def R89ac3dfa1f82086f : Record ReportedTrendOfBlinkMeasure :=
  { value :=
      { measure := .blinkRate, factor := .groupSize,
        population := blinkStudyDiurnalSpecies, direction := .increasing,
        basis := "stated in the discussion; slopes shown only in figures",
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink rate of diurnal and nocturnal species, with the t test. -/
def R398ed4bf468e6c44 : Record ActivityRhythmMeanComparison :=
  { value :=
      { measure := .blinkRate,
        population := "diurnal and nocturnal primate species of the study; the number of species entering the test is not stated",
        firstGroup := .diurnal, firstMean := 9.62,
        secondGroup := .nocturnal, secondMean := 0.47,
        meanScale := "values retransformed from the analysis of common-log values",
        unit := none, tStatistic := 7.74, tDegreesOfFreedom := 68, p := .below 0.001,
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Blink rate regressed on body weight and activity rhythm, all species. -/
def R0fa7edc380d05efd : Record BodyWeightAdjustedGroupRegression :=
  { value :=
      { measure := .blinkRate,
        population := "diurnal and nocturnal primate species of the study; the number of species entering the analysis is not stated",
        method := "multiple regression on common-log values with body weight and activity rhythm (as a dummy variable) as independent variables",
        groupFactor := .activityRhythm, dummyCoding := none,
        rSquared := 0.515, fDfNumerator := 2, fDfDenominator := 67, fStatistic := 35.59,
        modelP := .below 0.001,
        bodyWeightCoefficient := 0.169, bodyWeightP := .equals 0.013,
        groupFactorCoefficient := 1.167, groupFactorP := .below 0.001,
        groupDifferenceStatedStillSignificant := true,
        source := blinkStudySource },
    intake := W2025910005_intake }

/-- Habitat regression row for blink rate, diurnal species. -/
def R61f23c9f99fc20f1 : Record HabitatDummyRegressionRow :=
  { value :=
      { measure := .blinkRate, population := blinkStudyDiurnalSpecies,
        method := blinkStudyHabitatMethod,
        rSquared := 0.115, fDfNumerator := 3, fDfDenominator := 62, fStatistic := 2.69,
        fMark := .unmarked, intercept := 2.483,
        bodyWeightCoefficient := 0.128, bodyWeightMark := .unmarked,
        semiArborealCoefficient := .num 0.097, semiArborealMark := .unmarked,
        terrestrialCoefficient := .num 0.102, terrestrialMark := .unmarked,
        coefficientKind := none, source := blinkStudySource },
    intake := W2025910005_intake }

/-- Habitat regression row for blink duration, diurnal species. -/
def Rde009324cb2d2987 : Record HabitatDummyRegressionRow :=
  { value :=
      { measure := .blinkDuration, population := blinkStudyDiurnalSpecies,
        method := blinkStudyHabitatMethod,
        rSquared := 0.142, fDfNumerator := 3, fDfDenominator := 60, fStatistic := 3.32,
        fMark := .oneStar, intercept := 2.100,
        bodyWeightCoefficient := 0.063, bodyWeightMark := .oneStar,
        semiArborealCoefficient := .asPrinted "20.054", semiArborealMark := .unmarked,
        terrestrialCoefficient := .asPrinted "20.010", terrestrialMark := .unmarked,
        coefficientKind := none, source := blinkStudySource },
    intake := W2025910005_intake }

/-- Habitat regression row for isolated blink ratio, diurnal species. -/
def R02533cc850353e83 : Record HabitatDummyRegressionRow :=
  { value :=
      { measure := .isolatedBlinkRatio, population := blinkStudyDiurnalSpecies,
        method := blinkStudyHabitatMethod,
        rSquared := 0.234, fDfNumerator := 3, fDfDenominator := 60, fStatistic := 4.12,
        fMark := .threeStars, intercept := 0.596,
        bodyWeightCoefficient := 0.210, bodyWeightMark := .twoStars,
        semiArborealCoefficient := .asPrinted "20.015", semiArborealMark := .unmarked,
        terrestrialCoefficient := .num 0.114, terrestrialMark := .unmarked,
        coefficientKind := none, source := blinkStudySource },
    intake := W2025910005_intake }

/-- Claim 1: The results showed close relationships between three types of eye-blink measures and body size factors.

    Proved part: the paper states that each of the three measures (blink rate, blink
    duration, isolated blink ratio) is significantly correlated with body weight among
    the diurnal species.
    not stated: close: the paper gives no criterion for when a relationship counts as close, and its correlation coefficients are printed only in a figure. -/
theorem W2025910005_claim_1 :
    Rd74a10d05f418cbd.value.measure = .blinkRate ∧
    Rd74a10d05f418cbd.value.factor = .bodyWeight ∧
    Rd74a10d05f418cbd.value.significant = true ∧
    R7a6f7a25f7654eea.value.measure = .blinkDuration ∧
    R7a6f7a25f7654eea.value.factor = .bodyWeight ∧
    R7a6f7a25f7654eea.value.significant = true ∧
    R9b85188a9801f01b.value.measure = .isolatedBlinkRatio ∧
    R9b85188a9801f01b.value.factor = .bodyWeight ∧
    R9b85188a9801f01b.value.significant = true := by
  decide +kernel

/-- Claim 2: All of these measures increased as a function of body weight.

    Read against the only printed slopes on body weight for all three measures: the
    body-weight coefficients of the regressions on body weight and habitat type among the
    diurnal species (0.128, 0.063, 0.210). All three are positive. -/
theorem W2025910005_claim_2 :
    R61f23c9f99fc20f1.value.measure = .blinkRate ∧
    (0 : Rat) < R61f23c9f99fc20f1.value.bodyWeightCoefficient ∧
    Rde009324cb2d2987.value.measure = .blinkDuration ∧
    (0 : Rat) < Rde009324cb2d2987.value.bodyWeightCoefficient ∧
    R02533cc850353e83.value.measure = .isolatedBlinkRatio ∧
    (0 : Rat) < R02533cc850353e83.value.bodyWeightCoefficient := by
  decide +kernel

/-- Claim 3: In addition, diurnal primates showed more blinks than nocturnal species even after controlling for body size factors.

    The mean blink rate of diurnal species (9.62) exceeds that of nocturnal species (0.47).
    In the regression that controls for body weight, the paper states that this difference
    is still significant, and the activity-rhythm coefficient has P below 0.001. The paper
    does not state how the activity-rhythm dummy is coded. -/
theorem W2025910005_claim_3 :
    R398ed4bf468e6c44.value.measure = .blinkRate ∧
    R398ed4bf468e6c44.value.firstGroup = .diurnal ∧
    R398ed4bf468e6c44.value.secondGroup = .nocturnal ∧
    R398ed4bf468e6c44.value.secondMean < R398ed4bf468e6c44.value.firstMean ∧
    R0fa7edc380d05efd.value.measure = .blinkRate ∧
    R0fa7edc380d05efd.value.groupFactor = .activityRhythm ∧
    R0fa7edc380d05efd.value.groupDifferenceStatedStillSignificant = true ∧
    R0fa7edc380d05efd.value.groupFactorP = .below 0.001 := by
  decide +kernel

/-- Claim 4: The most important findings were the relationships between eye-blink behaviors and social factors, e.g., group size.

    Proved part: blink rate is significantly related to group size among the diurnal
    species. This holds both in the simple correlation and with body weight controlled.
    not stated: most important: the paper gives no criterion for ranking its findings by importance. -/
theorem W2025910005_claim_4 :
    Rf5eb0f5dd9fde5cb.value.measure = .blinkRate ∧
    Rf5eb0f5dd9fde5cb.value.factor = .groupSize ∧
    Rf5eb0f5dd9fde5cb.value.significant = true ∧
    Rd71fc3d35e0bf996.value.measure = .blinkRate ∧
    Rd71fc3d35e0bf996.value.factor = .groupSize ∧
    Rd71fc3d35e0bf996.value.significant = true := by
  decide +kernel

/-- Claim 5: Among diurnal primates, only the blink rate was significantly correlated even after controlling for body size factors.

    Read as association with group size, with body weight as covariate. Of the three
    measures, the paper states that the group-size effect is significant for blink rate and
    not for blink duration or isolated blink ratio. -/
theorem W2025910005_claim_5 :
    Rd71fc3d35e0bf996.value.measure = .blinkRate ∧
    Rd71fc3d35e0bf996.value.factor = .groupSize ∧
    Rd71fc3d35e0bf996.value.controlledFor = [.bodyWeight] ∧
    Rd71fc3d35e0bf996.value.significant = true ∧
    R57a56e56163be893.value.measure = .blinkDuration ∧
    R57a56e56163be893.value.factor = .groupSize ∧
    R57a56e56163be893.value.controlledFor = [.bodyWeight] ∧
    R57a56e56163be893.value.significant = false ∧
    R2a63f20d234a154f.value.measure = .isolatedBlinkRatio ∧
    R2a63f20d234a154f.value.factor = .groupSize ∧
    R2a63f20d234a154f.value.controlledFor = [.bodyWeight] ∧
    R2a63f20d234a154f.value.significant = false := by
  decide +kernel

/-- Claim 6: The blink rate increased as the group size increased.

    The paper states the direction of the blink-rate trend against group size as
    increasing. The slope itself is printed only in figures. -/
theorem W2025910005_claim_6 :
    R89ac3dfa1f82086f.value.measure = .blinkRate ∧
    R89ac3dfa1f82086f.value.factor = .groupSize ∧
    R89ac3dfa1f82086f.value.direction = .increasing := by
  decide +kernel

end Organum
