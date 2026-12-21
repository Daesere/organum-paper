import Organum.Core
import Organum.W4323670390
import Organum.W2025910005
import Organum.W4390146061

namespace Organum

/-- how this file came in. -/
def W2945149433_intake : Intake :=
  { source := "sha256:4914bbb70795c85c3aa68b863d6219c4d3b75040d2ef12044d4b4393e9810aa8", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5a41bc10c68b", submitter := "organum-reader" }

/-- A chemical element (or ion) whose concentration is measured in a tissue sample.
    `fluoride` is the fluoride ion. No library word covers tissue element analytes. -/
inductive ElementAnalyte where
  /-- calcium (Ca). -/
  | calcium
  /-- magnesium (Mg). -/
  | magnesium
  /-- fluoride ion (F-). -/
  | fluoride
  /-- lead (Pb). -/
  | lead
  deriving DecidableEq, Repr

/-- A biological or environmental characteristic of patients by which a study splits them
    into two groups. It differs from the library's `PrimateSpeciesFactor`, which describes
    species, not individual patients. -/
inductive PatientBackgroundFactor where
  /-- sex of the patient. -/
  | sex
  /-- age group of the patient. -/
  | age
  /-- size of the place where the patient lives. -/
  | placeOfResidence
  /-- body mass index group. -/
  | bodyMassIndex
  /-- smoking status. -/
  | smoking
  deriving DecidableEq, Repr

/-- The summary of an element concentration in one group of patients, as a table prints it:
    arithmetic mean, standard deviation (kept as printed, since some are printed with a
    decimal comma), median, minimum and maximum. It differs from the library's
    `GroupMeanWithSpread`, whose groups are points of a shift period and whose spread kind is
    unknown, and from `ScientificLiteracyScoreSummary`, which holds test scores. -/
structure ConcentrationGroupSummary where
  /-- the group's label as printed. -/
  label : String
  /-- who is in the group. -/
  definition : String
  /-- number of patients in the group, as printed. -/
  sampleSize : Nat
  /-- the printed arithmetic mean. -/
  mean : Rat
  /-- the printed standard deviation. -/
  standardDeviation : PrintedValue
  /-- the printed median. -/
  median : Rat
  /-- the printed minimum. -/
  minimum : Rat
  /-- the printed maximum. -/
  maximum : Rat

/-- A comparison of one element's concentration between two groups of patients split by one
    background factor, with the group summaries and the printed P value of the test. -/
structure TwoGroupConcentrationComparison where
  /-- the element measured. -/
  analyte : ElementAnalyte
  /-- the tissue sampled. -/
  tissue : String
  /-- the patients. -/
  population : String
  /-- the factor that splits the patients. -/
  factor : PatientBackgroundFactor
  /-- the first group, as the table orders it. -/
  firstGroup : ConcentrationGroupSummary
  /-- the second group, as the table orders it. -/
  secondGroup : ConcentrationGroupSummary
  /-- the unit of the concentrations. -/
  unit : String
  /-- how the concentration was measured. -/
  measurement : String
  /-- the test the methods name for this comparison. -/
  test : String
  /-- the printed P value. -/
  p : PValueAsReported
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String

/-- A correlation coefficient between one element's concentration and one patient background
    factor, with its printed P value. `coefficientKind` and `factorCoding` are `none` when the
    paper does not say which coefficient it is or how the factor is coded (so the sign's
    meaning is not stated). It differs from the library's `ReportedSignificanceOutcome`,
    which holds a stated significance for a species-level blink measure with no coefficient. -/
structure ElementFactorCorrelation where
  /-- the element measured. -/
  analyte : ElementAnalyte
  /-- the factor. -/
  factor : PatientBackgroundFactor
  /-- the tissue sampled. -/
  tissue : String
  /-- the patients. -/
  population : String
  /-- the printed coefficient. -/
  coefficient : Rat
  /-- which coefficient it is, when stated. -/
  coefficientKind : Option String
  /-- how the factor is coded, when stated. -/
  factorCoding : Option String
  /-- the printed P value. -/
  p : PValueAsReported
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String

/-- The significance criterion a study states for its tests when it is inclusive: a result
    is significant when P ≤ `alpha`. It differs from the library's `StatedSignificanceLevel`,
    whose criterion is strict (P < `alpha`). -/
structure StatedInclusiveSignificanceLevel where
  /-- the tests the criterion applies to. -/
  test : String
  /-- the stated level. -/
  alpha : Rat
  /-- where it comes from. -/
  source : String

/-- the tissue. -/
private def fatPadTissue : String :=
  "infrapatellar fat pad (Hoffa's fat pad), one sample per patient collected during total knee replacement surgery, dried to constant weight and mineralized by microwave before analysis"

/-- the patients. -/
private def fatPadCohort : String :=
  "patients, residents of the Western Pomerania region of Poland, with a history of gonarthrosis who underwent total knee replacement at the orthopaedic clinic of the Pomeranian Medical University in Szczecin"

/-- how calcium, magnesium and lead were measured. -/
private def icpMethod : String :=
  "inductively coupled plasma atomic emission spectrometry (ICP-AES)"

/-- how fluoride was measured. -/
private def iseMethod : String :=
  "Thermo Orion ion-selective electrode"

/-- the unit. -/
private def dryMassUnit : String :=
  "milligrams per kilogram of dry mass"

/-- the test of the two-group table. -/
private def mwTest : String :=
  "Mann–Whitney U test"

/-- where the two-group figures sit. -/
private def groupTablePlacement : String :=
  "table of concentration levels in the infrapatellar fat pad and their relation to selected biological and environmental factors"

/-- where the correlation figures sit. -/
private def corrTablePlacement : String :=
  "table of the relationship between concentration levels in the infrapatellar fat pad and selected biological and environmental factors"

/-- the source. -/
private def fatPadSource : String :=
  "this paper, measured by the authors"

/-- The paper's significance criterion. -/
def R286030c64d7bc6b9 : Record StatedInclusiveSignificanceLevel :=
  { value := { test := "all statistical tests of the study", alpha := 0.05,
               source := "this paper, methods" },
    intake := W2945149433_intake }

/-- Calcium by age group. -/
def R6d881e552cf88086 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .calcium, tissue := fatPadTissue, population := fatPadCohort, factor := .age,
        firstGroup := { label := "HS1", definition := "subjects aged 56–74 years", sampleSize := 26,
                        mean := 1201.77, standardDeviation := .num 1501.48, median := 592.21,
                        minimum := 171, maximum := 6705.32 },
        secondGroup := { label := "HS2", definition := "subjects aged 75–87 years", sampleSize := 20,
                         mean := 1405.56, standardDeviation := .num 2003.94, median := 559.18,
                         minimum := 129.90, maximum := 8297.79 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.991,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Magnesium by age group. -/
def R7d07fc23e6516504 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .magnesium, tissue := fatPadTissue, population := fatPadCohort, factor := .age,
        firstGroup := { label := "HS1", definition := "subjects aged 56–74 years", sampleSize := 26,
                        mean := 37.06, standardDeviation := .num 27.69, median := 28.52,
                        minimum := 12.81, maximum := 136.69 },
        secondGroup := { label := "HS2", definition := "subjects aged 75–87 years", sampleSize := 20,
                         mean := 58.94, standardDeviation := .num 41.49, median := 50.49,
                         minimum := 17.39, maximum := 188.43 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.012,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Lead by age group. -/
def R5e46a4fecc66d93b : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .lead, tissue := fatPadTissue, population := fatPadCohort, factor := .age,
        firstGroup := { label := "HS1", definition := "subjects aged 56–74 years", sampleSize := 26,
                        mean := 0.54, standardDeviation := .asPrinted "0,21", median := 0.57,
                        minimum := 0.04, maximum := 0.84 },
        secondGroup := { label := "HS2", definition := "subjects aged 75–87 years", sampleSize := 20,
                         mean := 0.48, standardDeviation := .num 0.25, median := 0.51,
                         minimum := 0.001, maximum := 0.83 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.445,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Fluoride by age group. -/
def R085ce4b96fa2c241 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .fluoride, tissue := fatPadTissue, population := fatPadCohort, factor := .age,
        firstGroup := { label := "HS1", definition := "subjects aged 56–74 years", sampleSize := 26,
                        mean := 100.27, standardDeviation := .num 48.44, median := 105.56,
                        minimum := 24.12, maximum := 186.95 },
        secondGroup := { label := "HS2", definition := "subjects aged 75–87 years", sampleSize := 20,
                         mean := 72.52, standardDeviation := .num 47.66, median := 60.3,
                         minimum := 20.49, maximum := 182.35 },
        unit := dryMassUnit, measurement := iseMethod, test := mwTest, p := .equals 0.112,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Calcium by place of residence. -/
def R5af0e4b5501fb995 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .calcium, tissue := fatPadTissue, population := fatPadCohort,
        factor := .placeOfResidence,
        firstGroup := { label := "Under 100,000", definition := "residents of places with under 100,000 inhabitants",
                        sampleSize := 11, mean := 1523.87, standardDeviation := .num 2339.66,
                        median := 736.15, minimum := 186.75, maximum := 8297.79 },
        secondGroup := { label := "Over 100,000", definition := "residents of places with over 100,000 inhabitants",
                         sampleSize := 35, mean := 1216.99, standardDeviation := .num 1510.76,
                         median := 544.21, minimum := 129.90, maximum := 6705.32 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.817,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Magnesium by place of residence. -/
def Re622478aaba2c624 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .magnesium, tissue := fatPadTissue, population := fatPadCohort,
        factor := .placeOfResidence,
        firstGroup := { label := "Under 100,000", definition := "residents of places with under 100,000 inhabitants",
                        sampleSize := 11, mean := 70.61, standardDeviation := .num 53.94,
                        median := 58.49, minimum := 12.81, maximum := 188.43 },
        secondGroup := { label := "Over 100,000", definition := "residents of places with over 100,000 inhabitants",
                         sampleSize := 35, mean := 39.02, standardDeviation := .num 24.17,
                         median := 30.39, minimum := 16.89, maximum := 112.79 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.047,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Lead by place of residence. -/
def R46820d8365a46527 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .lead, tissue := fatPadTissue, population := fatPadCohort,
        factor := .placeOfResidence,
        firstGroup := { label := "Under 100,000", definition := "residents of places with under 100,000 inhabitants",
                        sampleSize := 11, mean := 0.48, standardDeviation := .num 0.28,
                        median := 0.61, minimum := 0.001, maximum := 0.83 },
        secondGroup := { label := "Over 100,000", definition := "residents of places with over 100,000 inhabitants",
                         sampleSize := 35, mean := 0.52, standardDeviation := .num 0.21,
                         median := 0.53, minimum := 0.09, maximum := 0.84 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.837,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Fluoride by place of residence. -/
def R24e5521c6b4d055b : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .fluoride, tissue := fatPadTissue, population := fatPadCohort,
        factor := .placeOfResidence,
        firstGroup := { label := "Under 100,000", definition := "residents of places with under 100,000 inhabitants",
                        sampleSize := 11, mean := 83.23, standardDeviation := .num 48.12,
                        median := 68.01, minimum := 37.64, maximum := 175.81 },
        secondGroup := { label := "Over 100,000", definition := "residents of places with over 100,000 inhabitants",
                         sampleSize := 35, mean := 91.33, standardDeviation := .num 50.63,
                         median := 94.67, minimum := 20.49, maximum := 186.95 },
        unit := dryMassUnit, measurement := iseMethod, test := mwTest, p := .equals 0.796,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Calcium by smoking status. -/
def R4eb65b729c37326c : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .calcium, tissue := fatPadTissue, population := fatPadCohort, factor := .smoking,
        firstGroup := { label := "NS", definition := "non-smoking subjects", sampleSize := 39,
                        mean := 1392.69, standardDeviation := .num 1835.57, median := 585.89,
                        minimum := 129.90, maximum := 8297.79 },
        secondGroup := { label := "S", definition := "smoking subjects", sampleSize := 7,
                         mean := 720.35, standardDeviation := .num 634.14, median := 326.94,
                         minimum := 171.05, maximum := 1779.05 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.392,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Magnesium by smoking status. -/
def R6d0b7ca263042355 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .magnesium, tissue := fatPadTissue, population := fatPadCohort, factor := .smoking,
        firstGroup := { label := "NS", definition := "non-smoking subjects", sampleSize := 39,
                        mean := 50.39, standardDeviation := .num 37.44, median := 40.62,
                        minimum := 12.81, maximum := 188.43 },
        secondGroup := { label := "S", definition := "smoking subjects", sampleSize := 7,
                         mean := 25.28, standardDeviation := .num 7.20, median := 23.38,
                         minimum := 17.63, maximum := 37.98 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.038,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Lead by smoking status. -/
def R382eaea24f849868 : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .lead, tissue := fatPadTissue, population := fatPadCohort, factor := .smoking,
        firstGroup := { label := "NS", definition := "non-smoking subjects", sampleSize := 39,
                        mean := 0.51, standardDeviation := .num 0.24, median := 0.54,
                        minimum := 0.001, maximum := 0.84 },
        secondGroup := { label := "S", definition := "smoking subjects", sampleSize := 7,
                         mean := 0.52, standardDeviation := .num 0.19, median := 0.45,
                         minimum := 0.29, maximum := 0.75 },
        unit := dryMassUnit, measurement := icpMethod, test := mwTest, p := .equals 0.807,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Fluoride by smoking status. -/
def Re4d01492904fc6da : Record TwoGroupConcentrationComparison :=
  { value :=
      { analyte := .fluoride, tissue := fatPadTissue, population := fatPadCohort, factor := .smoking,
        firstGroup := { label := "NS", definition := "non-smoking subjects", sampleSize := 39,
                        mean := 83.88, standardDeviation := .num 49.54, median := 69.81,
                        minimum := 20.49, maximum := 186.95 },
        secondGroup := { label := "S", definition := "smoking subjects", sampleSize := 7,
                         mean := 123.52, standardDeviation := .num 34.77, median := 131.29,
                         minimum := 75.58, maximum := 155.90 },
        unit := dryMassUnit, measurement := iseMethod, test := mwTest, p := .equals 0.093,
        placement := groupTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of calcium with age. -/
def Rf61490090103aae9 : Record ElementFactorCorrelation :=
  { value := { analyte := .calcium, factor := .age, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := 0.065, coefficientKind := none, factorCoding := none, p := .equals 0.668,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of magnesium with age. -/
def R016342eff70f3220 : Record ElementFactorCorrelation :=
  { value := { analyte := .magnesium, factor := .age, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := 0.378, coefficientKind := none, factorCoding := none, p := .equals 0.010,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of fluoride with age. -/
def R060136005752bf56 : Record ElementFactorCorrelation :=
  { value := { analyte := .fluoride, factor := .age, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := -0.342, coefficientKind := none, factorCoding := none, p := .equals 0.065,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of lead with age. -/
def R66101a49445cc76c : Record ElementFactorCorrelation :=
  { value := { analyte := .lead, factor := .age, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := -0.154, coefficientKind := none, factorCoding := none, p := .equals 0.306,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of calcium with place of residence. -/
def R1d0b3eb535f50e72 : Record ElementFactorCorrelation :=
  { value := { analyte := .calcium, factor := .placeOfResidence, tissue := fatPadTissue,
               population := fatPadCohort, coefficient := -0.036, coefficientKind := none,
               factorCoding := none, p := .equals 0.810,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of magnesium with place of residence. -/
def R149e8466d59d04f9 : Record ElementFactorCorrelation :=
  { value := { analyte := .magnesium, factor := .placeOfResidence, tissue := fatPadTissue,
               population := fatPadCohort, coefficient := -0.298, coefficientKind := none,
               factorCoding := none, p := .equals 0.045,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of fluoride with place of residence. -/
def R799ee86462fe266b : Record ElementFactorCorrelation :=
  { value := { analyte := .fluoride, factor := .placeOfResidence, tissue := fatPadTissue,
               population := fatPadCohort, coefficient := 0.052, coefficientKind := none,
               factorCoding := none, p := .equals 0.784,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of lead with place of residence. -/
def R29e0dfd1567f663d : Record ElementFactorCorrelation :=
  { value := { analyte := .lead, factor := .placeOfResidence, tissue := fatPadTissue,
               population := fatPadCohort, coefficient := 0.033, coefficientKind := none,
               factorCoding := none, p := .equals 0.830,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of calcium with smoking. -/
def R2f0a9afbbf345e1a : Record ElementFactorCorrelation :=
  { value := { analyte := .calcium, factor := .smoking, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := -0.130, coefficientKind := none, factorCoding := none, p := .equals 0.389,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of magnesium with smoking. -/
def Rf97e4a79ae91545b : Record ElementFactorCorrelation :=
  { value := { analyte := .magnesium, factor := .smoking, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := -0.312, coefficientKind := none, factorCoding := none, p := .equals 0.035,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of fluoride with smoking. -/
def R18877382a1f4531e : Record ElementFactorCorrelation :=
  { value := { analyte := .fluoride, factor := .smoking, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := 0.317, coefficientKind := none, factorCoding := none, p := .equals 0.088,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- Correlation of lead with smoking. -/
def Rd70647bbd26e6a74 : Record ElementFactorCorrelation :=
  { value := { analyte := .lead, factor := .smoking, tissue := fatPadTissue, population := fatPadCohort,
               coefficient := -0.039, coefficientKind := none, factorCoding := none, p := .equals 0.798,
               placement := corrTablePlacement, source := fatPadSource },
    intake := W2945149433_intake }

/-- the two-group comparisons of this paper for age, place of residence and smoking. -/
def W2945149433_groupComparisons : List TwoGroupConcentrationComparison :=
  [R6d881e552cf88086.value, R7d07fc23e6516504.value, R5e46a4fecc66d93b.value,
   R085ce4b96fa2c241.value, R5af0e4b5501fb995.value, Re622478aaba2c624.value,
   R46820d8365a46527.value, R24e5521c6b4d055b.value, R4eb65b729c37326c.value,
   R6d0b7ca263042355.value, R382eaea24f849868.value, Re4d01492904fc6da.value]

/-- the element-factor correlations of this paper for age, place of residence and smoking. -/
def W2945149433_correlations : List ElementFactorCorrelation :=
  [Rf61490090103aae9.value, R016342eff70f3220.value, R060136005752bf56.value,
   R66101a49445cc76c.value, R1d0b3eb535f50e72.value, R149e8466d59d04f9.value,
   R799ee86462fe266b.value, R29e0dfd1567f663d.value, R2f0a9afbbf345e1a.value,
   Rf97e4a79ae91545b.value, R18877382a1f4531e.value, Rd70647bbd26e6a74.value]

/-- Claim 1: Subjects aged 75-87 showed higher Mg concentration values than those aged 56-74.

    In the fat pad magnesium comparison by age group, the group aged 75–87 years (HS2) has
    both a higher printed mean and a higher printed median than the group aged 56–74 years
    (HS1). -/
theorem W2945149433_claim_1 :
    R7d07fc23e6516504.value.analyte = .magnesium ∧
    R7d07fc23e6516504.value.factor = .age ∧
    R7d07fc23e6516504.value.firstGroup.label = "HS1" ∧
    R7d07fc23e6516504.value.secondGroup.label = "HS2" ∧
    R7d07fc23e6516504.value.firstGroup.mean < R7d07fc23e6516504.value.secondGroup.mean ∧
    R7d07fc23e6516504.value.firstGroup.median < R7d07fc23e6516504.value.secondGroup.median := by
  decide +kernel

/-- Claim 2: Big city residents and smokers were found to have higher infrapatellar fat pad Mg concentration than their non-smoking counterparts and small town dwellers.

    Negation proved. Big city residents are read as the group living in places of over
    100,000 inhabitants. The printed mean and median magnesium of that group are both lower
    than those of the group living in places of under 100,000 inhabitants, and the printed
    mean and median of smokers are both lower than those of non-smokers. So neither part of
    the sentence holds under any of these summaries. -/
theorem W2945149433_claim_2 :
    Re622478aaba2c624.value.analyte = .magnesium ∧
    Re622478aaba2c624.value.factor = .placeOfResidence ∧
    Re622478aaba2c624.value.firstGroup.label = "Under 100,000" ∧
    Re622478aaba2c624.value.secondGroup.label = "Over 100,000" ∧
    Re622478aaba2c624.value.secondGroup.mean < Re622478aaba2c624.value.firstGroup.mean ∧
    Re622478aaba2c624.value.secondGroup.median < Re622478aaba2c624.value.firstGroup.median ∧
    R6d0b7ca263042355.value.analyte = .magnesium ∧
    R6d0b7ca263042355.value.factor = .smoking ∧
    R6d0b7ca263042355.value.firstGroup.label = "NS" ∧
    R6d0b7ca263042355.value.secondGroup.label = "S" ∧
    R6d0b7ca263042355.value.secondGroup.mean < R6d0b7ca263042355.value.firstGroup.mean ∧
    R6d0b7ca263042355.value.secondGroup.median < R6d0b7ca263042355.value.firstGroup.median := by
  decide +kernel

/-- Claim 3: Of all the elements whose concentrations we analyzed in our studies, only magnesium was found to correlate with smoking, place of residence, and age.

    "Correlate" is judged by the paper's criterion p ≤ 0.05. Two readings are proved, one for
    each table that tests these factors: the Mann–Whitney two-group comparisons (which the
    methods name as the test of correlation with factors) and the table of correlation
    coefficients. In each, for every one of the four analysed elements and each of smoking,
    place of residence and age, the printed P value meets the criterion exactly when the
    element is magnesium. -/
theorem W2945149433_claim_3 :
    (∀ e ∈ ([.calcium, .magnesium, .fluoride, .lead] : List ElementAnalyte),
      ∀ f ∈ ([.smoking, .placeOfResidence, .age] : List PatientBackgroundFactor),
        ∃ r ∈ W2945149433_groupComparisons,
          r.analyte = e ∧ r.factor = f ∧
          ReportedPValueAtMostBound r.p R286030c64d7bc6b9.value.alpha = decide (e = .magnesium)) ∧
    (∀ e ∈ ([.calcium, .magnesium, .fluoride, .lead] : List ElementAnalyte),
      ∀ f ∈ ([.smoking, .placeOfResidence, .age] : List PatientBackgroundFactor),
        ∃ r ∈ W2945149433_correlations,
          r.analyte = e ∧ r.factor = f ∧
          ReportedPValueAtMostBound r.p R286030c64d7bc6b9.value.alpha = decide (e = .magnesium)) := by
  decide +kernel

end Organum
