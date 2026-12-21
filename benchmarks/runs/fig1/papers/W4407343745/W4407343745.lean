import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4407343745_intake : Intake :=
  { source := "sha256:72cc4fac37ab9178b9d5b371fc4610187e50da8aa4530ae4d2bb44cbfecda117", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4db4e3623195", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 3 and 4):

Claim 3: nasal eosinophilia could act as an informative first tool of point of contact for the provisional diagnosis of allergic rhinitis
No theorem. The paper gives no criterion for when a test is "informative" or fit to be a
"first tool of point of contact". It reports no study of a first-contact or provisional
diagnostic pathway. The sentence is a possibility ("could act"), and the paper gives no test
for it.

Claim 4: Nasal smear eosinophil cytology is a simple, economical, and semi-invasive procedure that could be used as a diagnostic and prognostic test for patients suffering from allergic rhinitis.
No theorem. The paper measures no cost, invasiveness or simplicity of the procedure. It also
follows no patients over time, so it has no prognostic measurement. These properties are
asserted, partly with a citation, and are not observed.
-/

/-- The smear on which eosinophils are counted. `nasalSecretion` is a smear of nasal secretions.
    `peripheralBlood` is a peripheral blood smear or absolute eosinophil count. -/
inductive EosinophilSmearSource where
  /-- smear of nasal secretions. -/
  | nasalSecretion
  /-- peripheral blood smear / absolute eosinophil count. -/
  | peripheralBlood
  deriving DecidableEq, Repr

/-- A p value as a paper reports it: either a printed number, or only a bound ("below b").
    It differs from the library's `TwoGroupRankTestResult.pValue`, which is always an exact
    number. Here a paper that prints only an inequality keeps just that inequality. -/
inductive ReportedPValue where
  /-- the p value printed as a number. -/
  | exactly (p : Rat)
  /-- the p value printed only as lying below the bound. -/
  | below (bound : Rat)
  deriving DecidableEq, Repr

/-- Whether a reported p value meets a significance level `a` under the rule that p below `a`
    counts as significant. An exact p must be below `a`. A bound must not exceed `a`. Written
    with `<` only. -/
def ReportedPValue.meetsLevel : ReportedPValue → Rat → Bool
  | .exactly p, a => decide (p < a)
  | .below b, a => decide (¬ (a < b))

/-- A comparison of mean eosinophil counts between allergic rhinitis patients and non-allergic
    controls on one kind of smear. It holds both group means, the "±" figures when printed, and
    the reported p value with the significance criterion the paper uses. It differs from the
    library's `GroupMeanWithSpread`, which holds one group at one point of a shift period. This
    word holds two clinical groups side by side, together with their test result. -/
structure EosinophilCountGroupComparison where
  /-- the smear counted. -/
  smear : EosinophilSmearSource
  /-- the people measured and how they were selected. -/
  population : String
  /-- number of allergic rhinitis patients. -/
  patientsSampleSize : Nat
  /-- number of controls. -/
  controlsSampleSize : Nat
  /-- how the count was obtained. -/
  method : String
  /-- unit of the count. -/
  unit : String
  /-- mean count in allergic rhinitis patients. -/
  patientsMean : Rat
  /-- the printed "±" figure for the patients, when printed. -/
  patientsSpread : Option Rat
  /-- mean count in controls. -/
  controlsMean : Rat
  /-- the printed "±" figure for the controls, when printed. -/
  controlsSpread : Option Rat
  /-- what the "±" figure is, when the text states it. -/
  spreadKind : Option String
  /-- the statistical test, when named. -/
  test : Option String
  /-- the reported p value. -/
  pValue : ReportedPValue
  /-- the level below which the paper calls a p value significant. -/
  significanceLevel : Rat
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The diagnostic indices of a positive/negative test, in percent, as a paper prints them:
    sensitivity, specificity, positive and negative predictive values, and accuracy when
    printed. The reference against which they were computed is `none` when the paper does not
    state it. No library word covers diagnostic test indices. The closest is
    `CrossValidatedRecallFallout`, which holds classifier recall and fall-out from
    cross-validation rather than the indices of a clinical test. -/
structure DiagnosticTestIndices where
  /-- the smear the test counts eosinophils on. -/
  smear : EosinophilSmearSource
  /-- the people tested and how they were selected. -/
  population : String
  /-- number of allergic rhinitis patients tested. -/
  patientsSampleSize : Nat
  /-- number of controls tested. -/
  controlsSampleSize : Nat
  /-- how the test was performed. -/
  method : String
  /-- when the test counts as positive. -/
  positivityCriterion : String
  /-- the reference the indices were computed against; `none` when not stated. -/
  referenceStandard : Option String
  /-- unit of the indices. -/
  unit : String
  /-- sensitivity. -/
  sensitivity : Rat
  /-- specificity. -/
  specificity : Rat
  /-- positive predictive value. -/
  positivePredictiveValue : Rat
  /-- negative predictive value. -/
  negativePredictiveValue : Rat
  /-- accuracy, when printed. -/
  accuracy : Option Rat
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

private def rhinitisPopulation : String :=
  "adults of both genders with allergic rhinitis and a positive skin prick test attending the outpatient department of the Allergy and Pulmonary Medicine Clinic, SMS Hospital, Jaipur, and age- and sex-matched non-allergic rhinitis controls from hospital staff and patient relatives; excluded: upper respiratory tract infection, recent medical therapy for rhinitis, systemic or intranasal steroid therapy during the previous month"

private def nasalMethod : String :=
  "smear of nasal secretions from the middle third of the inferior turbinate of both nostrils taken with a sterile cotton swab, fixed with ethyl alcohol, stained with Wright-Giemsa solution, eosinophils counted under light microscopy at high power"

/-- Nasal smear test, patients and controls: the printed diagnostic indices. -/
def R77dbae8a2513396d : Record DiagnosticTestIndices :=
  { value :=
      { smear := .nasalSecretion, population := rhinitisPopulation,
        patientsSampleSize := 90, controlsSampleSize := 90,
        method := nasalMethod,
        positivityCriterion := "an average of 10 eosinophils per high-power field considered positive",
        referenceStandard := none,
        unit := "percent; the table prints no unit, and the text gives these figures with a percent sign",
        sensitivity := 76.66, specificity := 87.77,
        positivePredictiveValue := 86.25, negativePredictiveValue := 79.00,
        accuracy := some 82.29,
        placement := "nasal eosinophil column of the table comparing nasal and blood smear eosinophil counts for the patients and control population; the reference the indices were computed against is not stated",
        source := "this paper, computed by the authors" },
    intake := W4407343745_intake }

/-- Nasal smear eosinophil count, patients against controls. -/
def Rf6d0d0017f37a886 : Record EosinophilCountGroupComparison :=
  { value :=
      { smear := .nasalSecretion, population := rhinitisPopulation,
        patientsSampleSize := 90, controlsSampleSize := 90,
        method := nasalMethod,
        unit := "eosinophils per high-power field",
        patientsMean := 19.16, patientsSpread := some 1.2,
        controlsMean := 3.43, controlsSpread := some 0.75,
        spreadKind := none, test := none,
        pValue := .below 0.05, significanceLevel := 0.05,
        placement := "results text; the text does not say what the plus-minus figure is, while the legend of the figure showing these counts describes its columns as mean plus-minus standard error of the mean",
        source := "this paper, measured by the authors" },
    intake := W4407343745_intake }

/-- Peripheral blood eosinophil count, patients against controls. -/
def R3ad526a1479afed6 : Record EosinophilCountGroupComparison :=
  { value :=
      { smear := .peripheralBlood, population := rhinitisPopulation,
        patientsSampleSize := 90, controlsSampleSize := 90,
        method := "absolute eosinophil count by standard procedure; peripheral blood smears studied with Leishman's stain",
        unit := "cells per cubic millimetre",
        patientsMean := 460.43, patientsSpread := none,
        controlsMean := 185.23, controlsSpread := none,
        spreadKind := none, test := none,
        pValue := .below 0.05, significanceLevel := 0.05,
        placement := "results text, referring to the figure of absolute and nasal smear eosinophil counts",
        source := "this paper, measured by the authors" },
    intake := W4407343745_intake }

/-- Claim 1: In allergic and non-allergic rhinitis, the sensitivity, specificity, positive predictive value, and negative predictive value of nasal smear tests were 76.66%, 87.77%, 86.25%, and 79%, respectively.

    Read against the nasal eosinophil column of the paper's table of diagnostic indices for the
    patients and control population. The results text separately states that 68 patients and
    12 controls had positive nasal counts. Those counts would give other indices. The claim
    states the printed indices, and those are what the record holds. -/
theorem W4407343745_claim_1 :
    R77dbae8a2513396d.value.smear = .nasalSecretion ∧
    R77dbae8a2513396d.value.sensitivity = (76.66 : Rat) ∧
    R77dbae8a2513396d.value.specificity = (87.77 : Rat) ∧
    R77dbae8a2513396d.value.positivePredictiveValue = (86.25 : Rat) ∧
    R77dbae8a2513396d.value.negativePredictiveValue = (79 : Rat) := by
  decide +kernel

/-- Claim 2: a significant difference in nasal smear and peripheral blood smear eosinophil count exists in patients of allergic rhinitis as compared to the counts of normal health adults

    "Normal health adults" is read as the paper's non-allergic rhinitis control group, which the
    paper also calls its normal control population. "Significant" follows the paper's rule that
    p below 0.05 is statistically significant. For both the nasal smear count and the peripheral
    blood count, the patient and control means differ, and the reported p value meets that
    level. -/
theorem W4407343745_claim_2 :
    Rf6d0d0017f37a886.value.smear = .nasalSecretion ∧
    Rf6d0d0017f37a886.value.patientsMean ≠ Rf6d0d0017f37a886.value.controlsMean ∧
    Rf6d0d0017f37a886.value.pValue.meetsLevel Rf6d0d0017f37a886.value.significanceLevel = true ∧
    R3ad526a1479afed6.value.smear = .peripheralBlood ∧
    R3ad526a1479afed6.value.patientsMean ≠ R3ad526a1479afed6.value.controlsMean ∧
    R3ad526a1479afed6.value.pValue.meetsLevel R3ad526a1479afed6.value.significanceLevel = true := by
  decide +kernel

end Organum
