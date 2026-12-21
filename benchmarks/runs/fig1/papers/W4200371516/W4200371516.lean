import Organum.Core
import Organum.W2025910005
import Organum.W7164815919

namespace Organum

/-- how this file came in. -/
def W4200371516_intake : Intake :=
  { source := "sha256:8a453a5cf028bc6407ff1552391daeda8dc494493a3f76b1fe993668ba27cde6", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+238d89de3c16", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 9):

Claim 9: QHR-CT analysis can be useful in the post-acute setting to evaluate for interstitial changes in ARDS.
No theorem. This is a recommendation. The paper gives no test or criterion for when an
imaging analysis counts as useful. It does not compare QHR-CT with any other way of
evaluating interstitial changes, and it does no serial imaging.
not stated: useful: the paper gives no test or criterion of usefulness and compares QHR-CT with no other evaluation of interstitial changes.
-/

/-- A respiratory care status of a patient at a long-term acute care hospital (LTACH),
    as a cohort study counts it. No library word covers respiratory support or outcome
    states of ventilated patients. -/
inductive LtachRespiratoryCareStatus where
  /-- has a tracheostomy and requires invasive mechanical ventilation. -/
  | tracheostomyInvasiveVentilation
  /-- receives supplementary oxygen by high flow nasal cannula. -/
  | highFlowNasalCannulaOxygen
  /-- receives supplementary oxygen by low flow nasal cannula. -/
  | lowFlowNasalCannulaOxygen
  /-- had the tracheostomy cannula removed (decannulated). -/
  | tracheostomyDecannulated
  /-- still receives invasive mechanical ventilation when discharged. -/
  | invasiveVentilationAtDischarge
  /-- died during the hospital stay. -/
  | inpatientDeath
  deriving DecidableEq, Repr

/-- The point of an LTACH stay at which a status is counted. -/
inductive LtachStayPoint where
  /-- on arrival at the LTACH. -/
  | admission
  /-- by the end of the LTACH stay, at or before discharge or death. -/
  | endOfStay
  deriving DecidableEq, Repr

/-- The number of patients of a cohort in a respiratory care status at a point of the
    LTACH stay, out of the cohort size. It differs from `ConditionEventCount`, which counts
    encounters under an experimental cue condition. -/
structure LtachCohortStatusCount where
  /-- the status counted. -/
  status : LtachRespiratoryCareStatus
  /-- when in the stay it is counted. -/
  point : LtachStayPoint
  /-- patients in the status. -/
  count : Nat
  /-- patients in the cohort. -/
  cohortSize : Nat
  /-- who the patients are. -/
  population : String
  /-- how the data were collected. -/
  method : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A radiological pattern scored by quantitative high resolution CT (QHR-CT) of the lungs. -/
inductive QuantitativeCtPattern where
  /-- ground glass opacity (QGGO). -/
  | groundGlassOpacity
  /-- mixed disease (QMD). -/
  | mixedDisease
  /-- consolidation (QCON). -/
  | consolidation
  /-- the sum of the three abnormal patterns (QTLD). -/
  | totalLungDisease
  /-- normal lung (QNL). -/
  | normalLung
  deriving DecidableEq, Repr

/-- A cohort-level QHR-CT score of one lung pattern, with the interquartile range printed
    beside it. `summaryStatistic` is `none` when the paper does not say whether the score
    is a mean or a median. -/
structure QuantitativeCtPatternScore where
  /-- the pattern. -/
  pattern : QuantitativeCtPattern
  /-- the patients scanned. -/
  population : String
  /-- when the scans were done. -/
  timing : String
  /-- the printed score. -/
  score : Rat
  /-- the unit as printed. -/
  unit : String
  /-- whether the score is a mean or a median, when stated. -/
  summaryStatistic : Option String
  /-- the printed interquartile range. -/
  iqr : Rat
  /-- how the score was obtained. -/
  method : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A subgroup of patients with COVID-19 acute respiratory distress syndrome, by
    respiratory support on LTACH admission or by decannulation before discharge. -/
inductive CardsRespiratorySubgroup where
  /-- mandatory mode mechanical ventilation via tracheostomy on admission (MV). -/
  | mandatoryVentilationOnAdmission
  /-- spontaneous mode mechanical ventilation via tracheostomy on admission (SV). -/
  | spontaneousVentilationOnAdmission
  /-- no need for mechanical ventilation on admission (NV). -/
  | noVentilationOnAdmission
  /-- tracheostomy decannulated before discharge. -/
  | decannulatedBeforeDischarge
  /-- tracheostomy not decannulated before discharge. -/
  | notDecannulatedBeforeDischarge
  deriving DecidableEq, Repr

/-- A measure of the extent of mixed disease on QHR-CT. -/
inductive CardsMixedDiseaseMeasure where
  /-- the mixed disease score as percent of total lung capacity. -/
  | qmdPercentOfTlc
  /-- the ratio of the mixed disease score to the total lung disease score. -/
  | qmdToQtldRatio
  deriving DecidableEq, Repr

/-- One subgroup row of a table of mixed disease scores: the score as percent of total
    lung capacity and the ratio to total lung disease, each with its printed interquartile
    range and the significance mark printed on it. -/
structure SubgroupMixedDiseaseRow where
  /-- the subgroup. -/
  subgroup : CardsRespiratorySubgroup
  /-- patients in the subgroup, when printed. -/
  groupSize : Option Nat
  /-- the printed mixed disease score, percent of total lung capacity. -/
  qmdPercentOfTlc : Rat
  /-- its printed interquartile range. -/
  qmdPercentOfTlcIqr : Rat
  /-- the mark printed on it. -/
  qmdPercentOfTlcMark : TableSignificanceMark
  /-- the printed ratio of mixed disease to total lung disease. -/
  qmdToQtldRatio : Rat
  /-- its printed interquartile range. -/
  qmdToQtldRatioIqr : Rat
  /-- the mark printed on it. -/
  qmdToQtldRatioMark : TableSignificanceMark
  /-- what the printed figures are, as the column headings say. -/
  summaryStatistic : String
  /-- the patients. -/
  population : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A P value of a comparison of a mixed disease measure between two subgroups, as printed. -/
structure SubgroupComparisonPValue where
  /-- the measure compared. -/
  measure : CardsMixedDiseaseMeasure
  /-- the first subgroup. -/
  firstGroup : CardsRespiratorySubgroup
  /-- the second subgroup. -/
  secondGroup : CardsRespiratorySubgroup
  /-- the test, as named where the value is printed. -/
  test : String
  /-- the P value as printed. -/
  p : PValueAsReported
  /-- where in the paper the value is printed. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A correlation coefficient between a mixed disease measure and another patient variable,
    with its printed confidence interval. `coefficientKind` is `none` when the paper does
    not say which coefficient was computed. -/
structure ScoreCorrelationWithInterval where
  /-- the mixed disease measure. -/
  measure : CardsMixedDiseaseMeasure
  /-- the variable it is correlated with. -/
  correlate : String
  /-- the patients. -/
  population : String
  /-- the printed coefficient. -/
  coefficient : Rat
  /-- which coefficient, when stated. -/
  coefficientKind : Option String
  /-- the confidence level, in percent. -/
  ciLevelPercent : Rat
  /-- the printed lower limit. -/
  ciLower : Rat
  /-- the printed upper limit. -/
  ciUpper : Rat
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- the cohort. -/
private def cardsLtachCohort : String :=
  "patients with coronavirus disease acute respiratory distress syndrome (CARDS) admitted consecutively to a single long-term acute care hospital (Barlow Respiratory Hospital, Los Angeles) who completed the QHR-CT scans"

/-- how the clinical data were collected. -/
private def cardsChartReview : String :=
  "chart review of demographic and clinical data collected at LTACH admission and during the LTACH stay"

/-- where the figures come from. -/
private def cardsThisPaper : String :=
  "this paper, observed by the authors"

/-- when the scans were done. -/
private def cardsScanTiming : String :=
  "between two and three months after the diagnosis of CARDS, during the LTACH stay"

/-- how the CT scores were obtained. -/
private def cardsCtMethod : String :=
  "quantitative high resolution CT of the lungs scored by the UCLA Radiology department, domain adaptation of an algorithm developed for diffuse lung disease; scores expressed as percent of predicted total lung capacity calculated from HR-CT"

/-- Patients with tracheostomy requiring invasive mechanical ventilation on LTACH admission. -/
def Rb73d96d65ea32755 : Record LtachCohortStatusCount :=
  { value :=
      { status := .tracheostomyInvasiveVentilation, point := .admission,
        count := 16, cohortSize := 20,
        population := cardsLtachCohort, method := cardsChartReview, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Patients on high flow nasal cannula oxygen on LTACH admission. -/
def Ra9599bcdca7222ea : Record LtachCohortStatusCount :=
  { value :=
      { status := .highFlowNasalCannulaOxygen, point := .admission,
        count := 2, cohortSize := 20,
        population := cardsLtachCohort, method := cardsChartReview, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Patients on low flow nasal cannula oxygen on LTACH admission. -/
def Rbaae6914c126d519 : Record LtachCohortStatusCount :=
  { value :=
      { status := .lowFlowNasalCannulaOxygen, point := .admission,
        count := 2, cohortSize := 20,
        population := cardsLtachCohort, method := cardsChartReview, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Patients decannulated before LTACH discharge. -/
def R6b79e6e98c4de728 : Record LtachCohortStatusCount :=
  { value :=
      { status := .tracheostomyDecannulated, point := .endOfStay,
        count := 10, cohortSize := 20,
        population := cardsLtachCohort, method := cardsChartReview, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Patients needing continued mechanical ventilation (volume control) on discharge. -/
def Re8c24c32fc519319 : Record LtachCohortStatusCount :=
  { value :=
      { status := .invasiveVentilationAtDischarge, point := .endOfStay,
        count := 2, cohortSize := 20,
        population := cardsLtachCohort,
        method := "chart review; volume control ventilation row of the respiratory support on discharge block",
        source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Inpatient deaths during the LTACH stay. -/
def R834a962ba1ca6693 : Record LtachCohortStatusCount :=
  { value :=
      { status := .inpatientDeath, point := .endOfStay,
        count := 2, cohortSize := 20,
        population := cardsLtachCohort, method := cardsChartReview, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- QHR-CT ground glass opacity score. -/
def Rdeb47f5bdbc2d7a9 : Record QuantitativeCtPatternScore :=
  { value :=
      { pattern := .groundGlassOpacity, population := cardsLtachCohort, timing := cardsScanTiming,
        score := 28.1, unit := "% of TLC", summaryStatistic := none, iqr := 9.6,
        method := cardsCtMethod, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- QHR-CT mixed disease score. -/
def Rcc316b583475391d : Record QuantitativeCtPatternScore :=
  { value :=
      { pattern := .mixedDisease, population := cardsLtachCohort, timing := cardsScanTiming,
        score := 45.0, unit := "% of TLC", summaryStatistic := none, iqr := 24.7,
        method := cardsCtMethod, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- QHR-CT consolidation score. -/
def Red08f6eca1b43ff9 : Record QuantitativeCtPatternScore :=
  { value :=
      { pattern := .consolidation, population := cardsLtachCohort, timing := cardsScanTiming,
        score := 3.0, unit := "% of TLC", summaryStatistic := none, iqr := 4.5,
        method := cardsCtMethod, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- QHR-CT total lung disease score. -/
def Rebc60a51d1ba4c8b : Record QuantitativeCtPatternScore :=
  { value :=
      { pattern := .totalLungDisease, population := cardsLtachCohort, timing := cardsScanTiming,
        score := 76.1, unit := "% of TLC", summaryStatistic := none, iqr := 15.6,
        method := cardsCtMethod, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- QHR-CT normal lung score. -/
def R776e561b962a3759 : Record QuantitativeCtPatternScore :=
  { value :=
      { pattern := .normalLung, population := cardsLtachCohort, timing := cardsScanTiming,
        score := 23.9, unit := "% of TLC", summaryStatistic := none, iqr := 15.6,
        method := cardsCtMethod, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Mixed disease scores, mandatory mode ventilation on admission. -/
def R0c62d3f3db141ca9 : Record SubgroupMixedDiseaseRow :=
  { value :=
      { subgroup := .mandatoryVentilationOnAdmission, groupSize := some 13,
        qmdPercentOfTlc := 50.4, qmdPercentOfTlcIqr := 17.9, qmdPercentOfTlcMark := .unmarked,
        qmdToQtldRatio := 0.6, qmdToQtldRatioIqr := 0.1, qmdToQtldRatioMark := .unmarked,
        summaryStatistic := "mean with interquartile range, as the column headings print",
        population := cardsLtachCohort, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Mixed disease scores, spontaneous mode ventilation on admission. -/
def R7d449ac309541f4c : Record SubgroupMixedDiseaseRow :=
  { value :=
      { subgroup := .spontaneousVentilationOnAdmission, groupSize := some 3,
        qmdPercentOfTlc := 41.4, qmdPercentOfTlcIqr := 40.4, qmdPercentOfTlcMark := .unmarked,
        qmdToQtldRatio := 0.5, qmdToQtldRatioIqr := 0.3, qmdToQtldRatioMark := .unmarked,
        summaryStatistic := "mean with interquartile range, as the column headings print",
        population := cardsLtachCohort, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Mixed disease scores, no mechanical ventilation on admission. -/
def R7747dabea53bd9fb : Record SubgroupMixedDiseaseRow :=
  { value :=
      { subgroup := .noVentilationOnAdmission, groupSize := some 4,
        qmdPercentOfTlc := 30.3, qmdPercentOfTlcIqr := 10.5, qmdPercentOfTlcMark := .unmarked,
        qmdToQtldRatio := 0.4, qmdToQtldRatioIqr := 0.1, qmdToQtldRatioMark := .oneStar,
        summaryStatistic := "mean with interquartile range, as the column headings print",
        population := cardsLtachCohort, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Mixed disease scores, tracheostomy decannulated before discharge. -/
def Rbb2ca663ef91406b : Record SubgroupMixedDiseaseRow :=
  { value :=
      { subgroup := .decannulatedBeforeDischarge, groupSize := none,
        qmdPercentOfTlc := 48.4, qmdPercentOfTlcIqr := 17.9, qmdPercentOfTlcMark := .unmarked,
        qmdToQtldRatio := 0.6, qmdToQtldRatioIqr := 0.1, qmdToQtldRatioMark := .unmarked,
        summaryStatistic := "mean with interquartile range, as the column headings print",
        population := cardsLtachCohort, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Mixed disease scores, tracheostomy not decannulated before discharge. -/
def Rd59629a508999ae6 : Record SubgroupMixedDiseaseRow :=
  { value :=
      { subgroup := .notDecannulatedBeforeDischarge, groupSize := none,
        qmdPercentOfTlc := 49.2, qmdPercentOfTlcIqr := 24.4, qmdPercentOfTlcMark := .unmarked,
        qmdToQtldRatio := 0.6, qmdToQtldRatioIqr := 0.2, qmdToQtldRatioMark := .unmarked,
        summaryStatistic := "mean with interquartile range, as the column headings print",
        population := cardsLtachCohort, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Correlation of the mixed disease score with supplementary oxygen on discharge. -/
def R9198c1c2fabd7bc9 : Record ScoreCorrelationWithInterval :=
  { value :=
      { measure := .qmdPercentOfTlc,
        correlate := "fraction of inspired oxygen of supplementary oxygen on discharge",
        population := cardsLtachCohort, coefficient := 0.264, coefficientKind := none,
        ciLevelPercent := 95, ciLower := -0.231, ciUpper := 0.651, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- Correlation of the mixed disease to total lung disease ratio with supplementary oxygen
    on discharge. -/
def Rf4e36b06992e292d : Record ScoreCorrelationWithInterval :=
  { value :=
      { measure := .qmdToQtldRatio,
        correlate := "fraction of inspired oxygen of supplementary oxygen on discharge",
        population := cardsLtachCohort, coefficient := 0.327, coefficientKind := none,
        ciLevelPercent := 95, ciLower := -0.165, ciUpper := 0.689, source := cardsThisPaper },
    intake := W4200371516_intake }

/-- P value of the ratio comparison between MV and NV, as the table footnote prints it. -/
def Rd5895e9179c7500c : Record SubgroupComparisonPValue :=
  { value :=
      { measure := .qmdToQtldRatio, firstGroup := .mandatoryVentilationOnAdmission,
        secondGroup := .noVentilationOnAdmission, test := "Kruskal-Wallis test",
        p := .equals 0.0127,
        placement := "footnote of the table of mixed disease scores, explaining the asterisk",
        source := cardsThisPaper },
    intake := W4200371516_intake }

/-- P value of the ratio comparison between MV and NV, as the results text prints it. -/
def Rf60a999b3405dca5 : Record SubgroupComparisonPValue :=
  { value :=
      { measure := .qmdToQtldRatio, firstGroup := .mandatoryVentilationOnAdmission,
        secondGroup := .noVentilationOnAdmission,
        test := "not named in this passage; the methods name the Kruskal-Wallis equality-of-population rank test with Bonferroni correction",
        p := .below 0.0127, placement := "results text",
        source := cardsThisPaper },
    intake := W4200371516_intake }

/-- The study's stated significance criterion. -/
def Rede727ddb9ec25f1 : Record StatedSignificanceLevel :=
  { value :=
      { test := "Kruskal-Wallis equality-of-population rank test with Bonferroni correction for the multiple comparisons",
        alpha := 0.05, source := "this paper, methods" },
    intake := W4200371516_intake }

/-- Claim 1: Sixteen patients arrived with tracheostomy requiring invasive mechanical ventilation. -/
theorem W4200371516_claim_1 :
    Rb73d96d65ea32755.value.status = .tracheostomyInvasiveVentilation ∧
    Rb73d96d65ea32755.value.point = .admission ∧
    Rb73d96d65ea32755.value.count = 16 := by
  decide +kernel

/-- Claim 2: Four patients arrived on nasal oxygen support.

    The paper counts the nasal cannula patients on admission as two with high flow and two
    with low flow. Their sum is four. -/
theorem W4200371516_claim_2 :
    Ra9599bcdca7222ea.value.status = .highFlowNasalCannulaOxygen ∧
    Ra9599bcdca7222ea.value.point = .admission ∧
    Rbaae6914c126d519.value.status = .lowFlowNasalCannulaOxygen ∧
    Rbaae6914c126d519.value.point = .admission ∧
    Ra9599bcdca7222ea.value.count + Rbaae6914c126d519.value.count = 4 := by
  decide +kernel

/-- Claim 3: Of the patients included in this study 10 had the tracheostomy cannula removed, four remained on invasive ventilation, and two died.

    Negation proved, under the reading that "remained on invasive ventilation" means still on
    invasive mechanical ventilation at discharge. The paper's discharge count is two (volume
    control on discharge; "Two patients needed continued MV on discharge"), not four. The
    decannulation count (10) and the death count (2) match.
    Another reading is that the four are the patients not liberated from mechanical
    ventilation: sixteen ventilated on admission less the twelve the text says were
    liberated. The twelve is printed only as a word and is not recorded here, and the paper
    does not say whether the two deaths are among those four. -/
theorem W4200371516_claim_3 :
    R6b79e6e98c4de728.value.status = .tracheostomyDecannulated ∧
    Re8c24c32fc519319.value.status = .invasiveVentilationAtDischarge ∧
    R834a962ba1ca6693.value.status = .inpatientDeath ∧
    ¬ (R6b79e6e98c4de728.value.count = 10 ∧
       Re8c24c32fc519319.value.count = 4 ∧
       R834a962ba1ca6693.value.count = 2) := by
  decide +kernel

/-- Claim 4: QHR-CT showed 45% QMD, 28.1% QGGO, 3.0% QCON and QNL=23.9%.

    The scores are the printed QHR-CT scores, in percent of total lung capacity. -/
theorem W4200371516_claim_4 :
    Rcc316b583475391d.value.pattern = .mixedDisease ∧
    Rcc316b583475391d.value.score = (45 : Rat) ∧
    Rdeb47f5bdbc2d7a9.value.pattern = .groundGlassOpacity ∧
    Rdeb47f5bdbc2d7a9.value.score = (28.1 : Rat) ∧
    Red08f6eca1b43ff9.value.pattern = .consolidation ∧
    Red08f6eca1b43ff9.value.score = (3.0 : Rat) ∧
    R776e561b962a3759.value.pattern = .normalLung ∧
    R776e561b962a3759.value.score = (23.9 : Rat) := by
  decide +kernel

/-- Claim 5: Patients with mandatory mechanical ventilation had the highest proportion of QMD when compared to no mechanical ventilation.

    "Proportion of QMD" has two printed readings: the mixed disease score as percent of total
    lung capacity, and the ratio of mixed disease to total lung disease. Under both readings
    the mandatory ventilation subgroup has a higher printed mean than the spontaneous
    ventilation subgroup and the no-ventilation subgroup. -/
theorem W4200371516_claim_5 :
    R0c62d3f3db141ca9.value.subgroup = .mandatoryVentilationOnAdmission ∧
    R7d449ac309541f4c.value.subgroup = .spontaneousVentilationOnAdmission ∧
    R7747dabea53bd9fb.value.subgroup = .noVentilationOnAdmission ∧
    R7d449ac309541f4c.value.qmdPercentOfTlc < R0c62d3f3db141ca9.value.qmdPercentOfTlc ∧
    R7747dabea53bd9fb.value.qmdPercentOfTlc < R0c62d3f3db141ca9.value.qmdPercentOfTlc ∧
    R7d449ac309541f4c.value.qmdToQtldRatio < R0c62d3f3db141ca9.value.qmdToQtldRatio ∧
    R7747dabea53bd9fb.value.qmdToQtldRatio < R0c62d3f3db141ca9.value.qmdToQtldRatio := by
  decide +kernel

/-- Claim 6: There was no correlation between QMD and tracheostomy decannulation or need for supplementary oxygen at discharge.

    Read as no statistically significant association at the paper's stated level (P < 0.05).
    For supplementary oxygen on discharge: the 95% confidence intervals of both correlation
    coefficients (mixed disease score and its ratio to total lung disease) contain zero.
    For decannulation: the paper prints no test statistic. The decannulated and
    not-decannulated rows of the table carry no significance mark, and the table's only mark
    stands for the difference between the MV and NV subgroups. -/
theorem W4200371516_claim_6 :
    R9198c1c2fabd7bc9.value.measure = .qmdPercentOfTlc ∧
    R9198c1c2fabd7bc9.value.ciLevelPercent = (95 : Rat) ∧
    R9198c1c2fabd7bc9.value.ciLower < (0 : Rat) ∧
    (0 : Rat) < R9198c1c2fabd7bc9.value.ciUpper ∧
    Rf4e36b06992e292d.value.measure = .qmdToQtldRatio ∧
    Rf4e36b06992e292d.value.ciLevelPercent = (95 : Rat) ∧
    Rf4e36b06992e292d.value.ciLower < (0 : Rat) ∧
    (0 : Rat) < Rf4e36b06992e292d.value.ciUpper ∧
    Rbb2ca663ef91406b.value.subgroup = .decannulatedBeforeDischarge ∧
    Rbb2ca663ef91406b.value.qmdPercentOfTlcMark = .unmarked ∧
    Rbb2ca663ef91406b.value.qmdToQtldRatioMark = .unmarked ∧
    Rd59629a508999ae6.value.subgroup = .notDecannulatedBeforeDischarge ∧
    Rd59629a508999ae6.value.qmdPercentOfTlcMark = .unmarked ∧
    Rd59629a508999ae6.value.qmdToQtldRatioMark = .unmarked ∧
    Rd5895e9179c7500c.value.firstGroup = .mandatoryVentilationOnAdmission ∧
    Rd5895e9179c7500c.value.secondGroup = .noVentilationOnAdmission := by
  decide +kernel

/-- Claim 7: Our data shows severe ongoing lung injury in patients with CARDS, beyond what is usually expected in ARDS.

    Proved part: at two to three months after diagnosis, the QHR-CT total lung disease score
    of the cohort is positive (76.1% of total lung capacity).
    not stated: severe: the paper gives no criterion or threshold for when lung injury on QHR-CT counts as severe.
    not stated: beyond what is usually expected in ARDS: the paper prints no expected extent of lung disease in ARDS on the same measure; the cited figures (20% of survivors with abnormal imaging at one year, 25% with ILD at six months) are proportions of patients, not extents of lung, and the paper prints no patient-level prevalence to compare with them. -/
theorem W4200371516_claim_7 :
    Rebc60a51d1ba4c8b.value.pattern = .totalLungDisease ∧
    (0 : Rat) < Rebc60a51d1ba4c8b.value.score := by
  decide +kernel

/-- Claim 8: In this severely ill population, the extent of mixed disease correlates with mechanical ventilation, signaling formation of interstitial lung disease.

    Proved part: the ratio of mixed disease to total lung disease is higher in the mandatory
    ventilation subgroup than in the no-ventilation subgroup. The P value of that comparison
    meets the paper's stated criterion (P < 0.05), both as the footnote prints it
    (p = 0.0127) and as the text prints it (p < 0.0127).
    not stated: severely ill: the paper gives no test of illness severity for the cohort.
    not stated: signaling formation of interstitial lung disease: the paper does no serial imaging and measures no formation of interstitial lung disease; it only cites that mixed disease is commonly a radiological presentation of it. -/
theorem W4200371516_claim_8 :
    R0c62d3f3db141ca9.value.subgroup = .mandatoryVentilationOnAdmission ∧
    R7747dabea53bd9fb.value.subgroup = .noVentilationOnAdmission ∧
    R7747dabea53bd9fb.value.qmdToQtldRatio < R0c62d3f3db141ca9.value.qmdToQtldRatio ∧
    Rd5895e9179c7500c.value.measure = .qmdToQtldRatio ∧
    Rd5895e9179c7500c.value.firstGroup = .mandatoryVentilationOnAdmission ∧
    Rd5895e9179c7500c.value.secondGroup = .noVentilationOnAdmission ∧
    ReportedPValueBelowLevel Rd5895e9179c7500c.value.p Rede727ddb9ec25f1.value.alpha = true ∧
    Rf60a999b3405dca5.value.measure = .qmdToQtldRatio ∧
    Rf60a999b3405dca5.value.firstGroup = .mandatoryVentilationOnAdmission ∧
    Rf60a999b3405dca5.value.secondGroup = .noVentilationOnAdmission ∧
    ReportedPValueBelowLevel Rf60a999b3405dca5.value.p Rede727ddb9ec25f1.value.alpha = true := by
  decide +kernel

end Organum
