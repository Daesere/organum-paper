import Organum.Core
import Organum.W3214805603
import Organum.W7139025975

/-!
# W4413181269

Anemia among 439 children aged 6 to 59 months in the Busoga Region of Uganda,
August to September 2024: prevalence ratios of anemia by history of malaria and
by age of the caretaker, unadjusted and adjusted, with the counts of anemia,
malaria and caretaker age in the sample. The Results text gives 210 children
with a history of malaria where the abstract and Table 2 give 229; both are
recorded.
-/

namespace Organum

/-- how this file came in. -/
def W4413181269_intake : Intake :=
  { source := "sha256:c467b20d98a9f673816e8e6d44e4f260369a5a4e7b447ad0f843301efcb02e45", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+0a46e5aae5ac", submitter := "organum-reader" }

/-- a confidence interval as printed: its level in percent and its two ends.
    Unlike a pair of `PrintedNumber`, it keeps the level of confidence. -/
structure PrintedConfidenceInterval where
  levelPercent : PrintedNumber
  lower        : PrintedNumber
  upper        : PrintedNumber

/-- a condition that each person in a study either has or does not have: the
    condition, the criterion for having it, and how it was measured. Unlike
    `AnalyteDetermination`, it is the yes-or-no outcome and not the measured
    concentration it may be derived from. -/
structure DichotomousOutcome where
  condition   : String
  criterion   : String
  measurement : String

/-- two categories of one characteristic that are compared in a study: the
    characteristic, how it was obtained, the category of interest, and the
    reference category it is compared with. Unlike `TaughtGroup` or
    `DosingArm`, the categories are observed and not assigned. -/
structure ExposureContrast where
  characteristic : String
  obtained       : String
  category       : String
  reference      : String

/-- a regression model from which ratios between categories are estimated: the
    method, the software, the covariates the ratios are said to be adjusted for
    (empty: unadjusted), and how the variables in it were selected (`none`: no
    selection). It describes the model, not any estimate from it. -/
structure RatioRegressionModel where
  method      : String
  software    : String
  adjustedFor : List String
  selection   : Option String

/-- a prevalence ratio reported by a study: the sample, the condition whose
    prevalence is compared, the two categories compared, the model, the number
    of people in the model (`none`: not stated), the ratio of the category of
    interest to the reference category, its confidence interval, the p value,
    the level below which the paper calls a result significant, and the place.
    Unlike `ApproximateFoldDifference`, it compares two categories of people
    and has an interval and an exact p value. -/
structure PrevalenceRatioReport where
  sample   : StudyParticipantGroup
  outcome  : DichotomousOutcome
  contrast : ExposureContrast
  model    : RatioRegressionModel
  analysed : Option Nat
  ratio    : PrintedNumber
  interval : PrintedConfidenceInterval
  p        : PrintedNumber
  level    : PrintedNumber
  origin   : ValueOrigin

/-- the report `r` is about the condition `o` in the sample `s`, for the
    contrast `c` in the model `m`, and gives the ratio `x`, the interval from
    `lo` to `hi` and the p value `p`. -/
def PrevalenceRatioReport.Gives (r : PrevalenceRatioReport)
    (s : StudyParticipantGroup) (o : DichotomousOutcome)
    (c : ExposureContrast) (m : RatioRegressionModel)
    (x lo hi p : Rat) : Prop :=
  r.sample = s ∧ r.outcome = o ∧ r.contrast = c ∧ r.model = m ∧
    r.ratio.value = x ∧ r.interval.lower.value = lo ∧
    r.interval.upper.value = hi ∧ r.p.value = p

/-- the reported ratio is above 1: the condition is estimated to be more
    frequent in the category of interest than in the reference category. It
    says nothing about significance or cause. -/
def PrevalenceRatioReport.HigherThanReference
    (r : PrevalenceRatioReport) : Prop :=
  1 < r.ratio.value

/-- how many people of a sample fall into one category of a characteristic,
    with the percentage printed and its confidence interval (`none`: none
    printed). Unlike `ConcentrationClassCount`, the category need not be a
    class of concentrations. -/
structure CharacteristicCategoryCount where
  category : String
  count    : Nat
  percent  : Option PrintedNumber
  interval : Option PrintedConfidenceInterval

/-- one report of how many people of a sample fall into categories of a
    characteristic: the sample, the characteristic, how it was obtained, the
    counts printed there, and the place. Unlike `ConcentrationDistribution`,
    the characteristic may be of any kind. -/
structure CharacteristicDistribution where
  sample         : StudyParticipantGroup
  characteristic : String
  obtained       : String
  rows           : List CharacteristicCategoryCount
  origin         : ValueOrigin

/-- the 439 pairs of a child and its caretaker studied in this paper. The
    numbers left out are not given, so that list is empty. -/
def busogaChildDyads2024 : StudyParticipantGroup :=
  { people := "community-based cross-sectional study"
    setting := "households in Iganga and Buyende districts, Busoga Region, eastern Uganda"
    design := "children aged 6 to 59 months, each paired with its caretaker, who was the respondent"
    population := some "children aged 6 to 59 months living in households within the Busoga Region"
    populationSize := none
    howSelected := some "multistage random sampling: two of 12 districts, two sub-counties per district, two parishes per sub-county, four villages per parish; number of households per village by probability proportionate to size; households, and one eligible child in households with several, selected at random; response rate reported as 97.5 %, without the numbers left out"
    inclusion := ["household in Iganga or Buyende district with at least one child aged 6 to 59 months"]
    exclusion :=
      [ "caretaker unavailable for consent after two follow-up visits",
        "reported being ill" ]
    leftOut := []
    period := some "August to September 2024"
    size := 439 }

/-- anemia in a child as this paper defines and measures it. -/
def busogaChildAnemia : DichotomousOutcome :=
  { condition := "anemia"
    criterion := "hemoglobin concentration below 11.0 g/dl after adjustment for altitude"
    measurement := "capillary blood from a finger or heel prick, read with a portable digital hemoglobinometer (HemoCue Hb 301 System); the size of the altitude adjustment applied is not stated" }

/-- how the answers on child and caretaker were obtained in this paper. -/
def busogaQuestionnaire : String :=
  "pre-tested semi-structured electronic questionnaire administered face to face by an interviewer to the caretaker"

/-- children with against children without a history of malaria. -/
def busogaMalariaContrast : ExposureContrast :=
  { characteristic := "history of a malaria diagnosis in the 2 weeks preceding the study"
    obtained := busogaQuestionnaire
    category := "yes"
    reference := "no" }

/-- children with a caretaker aged 45 to 59 against children with a caretaker
    aged 15 to 25. -/
def busogaCaretaker45To59Contrast : ExposureContrast :=
  { characteristic := "age of the child's caretaker in years"
    obtained := busogaQuestionnaire
    category := "45 to 59"
    reference := "15 to 25" }

/-- the bivariate model of this paper. -/
def busogaUnadjustedModel : RatioRegressionModel :=
  { method := "modified Poisson regression, bivariate"
    software := "STATA version 14"
    adjustedFor := []
    selection := none }

/-- the multivariable model of this paper, with the covariates named in the
    note to Table 4. -/
def busogaAdjustedModel : RatioRegressionModel :=
  { method := "modified Poisson regression, multivariable"
    software := "STATA version 14"
    adjustedFor :=
      [ "sub-county of residence",
        "maternal parity",
        "marital status of caretaker",
        "type of caretaker",
        "household size",
        "child breastfeeding or breast milk consumption history",
        "child feeding frequency",
        "child age-specific vaccination status",
        "diarrhea history",
        "measles history",
        "household food insecurity access scale score (HFIAS)",
        "household water insecurity experience (HWISE)",
        "micronutrient supplementation" ]
    selection := some "variables with p ≤ 0.2 at bivariate analysis, backward stepwise method; the adjusted column of Table 4 shows caretaker age, malaria and child age, which the note on adjustment does not name" }

/-- a 95 % confidence interval with ends printed to one decimal. -/
def interval95OneDecimal (lower upper : Rat) : PrintedConfidenceInterval :=
  { levelPercent := ⟨95, 0⟩
    lower := ⟨lower, 1⟩
    upper := ⟨upper, 1⟩ }

/-- a prevalence ratio of anemia reported in this paper, with ratio and
    interval printed to one decimal and the p value to three. -/
def busogaAnemiaRatio (contrast : ExposureContrast)
    (model : RatioRegressionModel) (ratio lower upper p : Rat)
    (place : String) : PrevalenceRatioReport :=
  { sample := busogaChildDyads2024
    outcome := busogaChildAnemia
    contrast := contrast
    model := model
    analysed := none
    ratio := ⟨ratio, 1⟩
    interval := interval95OneDecimal lower upper
    p := ⟨p, 3⟩
    level := ⟨0.05, 2⟩
    origin := ValueOrigin.thisPaper place }

/-- a count with its percentage printed to one decimal, without interval. -/
def countOneDecimalPercent (category : String) (count : Nat)
    (percent : Rat) : CharacteristicCategoryCount :=
  { category := category
    count := count
    percent := some ⟨percent, 1⟩
    interval := none }

/-- adjusted prevalence ratio of anemia, history of malaria against none:
    1.2 (1.1 to 1.4), p = 0.023. -/
def Re659029e296a81ac : Record PrevalenceRatioReport :=
  { value := busogaAnemiaRatio busogaMalariaContrast busogaAdjustedModel
      1.2 1.1 1.4 0.023 "abstract, Results text and Table 4"
    intake := W4413181269_intake }

/-- adjusted prevalence ratio of anemia, caretaker aged 45 to 59 against 15 to
    25: 1.5 (1.1 to 2.1), p = 0.025. -/
def R4cc3d09b3396860c : Record PrevalenceRatioReport :=
  { value := busogaAnemiaRatio busogaCaretaker45To59Contrast busogaAdjustedModel
      1.5 1.1 2.1 0.025 "abstract, Results text and Table 4"
    intake := W4413181269_intake }

/-- unadjusted prevalence ratio of anemia, history of malaria against none:
    1.2 (1.1 to 1.4), p = 0.012. -/
def R2ef938052844de08 : Record PrevalenceRatioReport :=
  { value := busogaAnemiaRatio busogaMalariaContrast busogaUnadjustedModel
      1.2 1.1 1.4 0.012 "Table 4"
    intake := W4413181269_intake }

/-- unadjusted prevalence ratio of anemia, caretaker aged 45 to 59 against 15
    to 25: 1.0 (0.8 to 1.3), p = 0.973. -/
def R949599fdd859ea1e : Record PrevalenceRatioReport :=
  { value := busogaAnemiaRatio busogaCaretaker45To59Contrast busogaUnadjustedModel
      1.0 0.8 1.3 0.973 "Table 4"
    intake := W4413181269_intake }

/-- anemia in the sample: 296 children anemic, 143 not. -/
def Rab5f165be4d33a95 : Record CharacteristicDistribution :=
  { value :=
      { sample := busogaChildDyads2024
        characteristic := "anemia, defined as hemoglobin concentration below 11.0 g/dl after adjustment for altitude"
        obtained := busogaChildAnemia.measurement
        rows :=
          [ { category := "normal (11.0 g/dl or more)"
              count := 143
              percent := some ⟨32.6, 1⟩
              interval := some (interval95OneDecimal 28.2 37.2) },
            { category := "anemic (below 11.0 g/dl)"
              count := 296
              percent := some ⟨67.4, 1⟩
              interval := some (interval95OneDecimal 62.8 71.8) } ]
        origin := .thisPaper "Table 3; the anemic children also in the abstract and Results text" }
    intake := W4413181269_intake }

/-- history of malaria in the sample by Table 2: 229 yes, 210 no. -/
def R8b3107995c1b2a39 : Record CharacteristicDistribution :=
  { value :=
      { sample := busogaChildDyads2024
        characteristic := busogaMalariaContrast.characteristic
        obtained := busogaQuestionnaire
        rows :=
          [ countOneDecimalPercent "no" 210 47.8,
            countOneDecimalPercent "yes" 229 52.2 ]
        origin := .thisPaper "Table 2; the count for yes also in the abstract" }
    intake := W4413181269_intake }

/-- history of malaria in the sample by the Results text: 210 yes, which is the
    count Table 2 gives for no. -/
def R313fb572f7b1c0f7 : Record CharacteristicDistribution :=
  { value :=
      { sample := busogaChildDyads2024
        characteristic := busogaMalariaContrast.characteristic
        obtained := busogaQuestionnaire
        rows := [countOneDecimalPercent "yes" 210 47.8]
        origin := .thisPaper "Results text on health-related characteristics, which points to Table 2" }
    intake := W4413181269_intake }

/-- age of the caretakers in the sample: 156, 236, 33 and 14 by age group. -/
def R4decdb6fa977bebb : Record CharacteristicDistribution :=
  { value :=
      { sample := busogaChildDyads2024
        characteristic := busogaCaretaker45To59Contrast.characteristic
        obtained := busogaQuestionnaire
        rows :=
          [ countOneDecimalPercent "15 to 25" 156 35.5,
            countOneDecimalPercent "26 to 44" 236 53.8,
            countOneDecimalPercent "45 to 59" 33 7.5,
            countOneDecimalPercent "60 or over" 14 3.2 ]
        origin := .thisPaper "Table 1" }
    intake := W4413181269_intake }

/-- 1.2 is above 1. -/
private theorem busoga_one_lt_malaria : (1 : Rat) < 1.2 := by
  decide +kernel

/-- 1.5 is above 1. -/
private theorem busoga_one_lt_caretaker : (1 : Rat) < 1.5 := by
  decide +kernel

/-- the claim: anemia was more frequent among children with a history of
    malaria (adjusted prevalence ratio 1.2, interval 1.1 to 1.4, p = 0.023) and
    among children with a caretaker aged 45 to 59 (1.5, 1.1 to 2.1, p = 0.025).
    These are two separate factors, each against its own reference category.
    What the paper calls risk is measured by its adjusted prevalence ratio, and
    higher means a ratio above 1. -/
theorem W4413181269_claim :
    (Re659029e296a81ac.value.Gives busogaChildDyads2024 busogaChildAnemia
        busogaMalariaContrast busogaAdjustedModel 1.2 1.1 1.4 0.023 ∧
      Re659029e296a81ac.value.HigherThanReference) ∧
    (R4cc3d09b3396860c.value.Gives busogaChildDyads2024 busogaChildAnemia
        busogaCaretaker45To59Contrast busogaAdjustedModel 1.5 1.1 2.1 0.025 ∧
      R4cc3d09b3396860c.value.HigherThanReference) :=
  ⟨⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, busoga_one_lt_malaria⟩,
   ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, busoga_one_lt_caretaker⟩⟩

end Organum
