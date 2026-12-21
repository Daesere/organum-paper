import Organum.Core

namespace Organum

/-- how this file came in. -/
def W172426875_intake : Intake :=
  { source := "sha256:5d8823a68405b17e1b9fd46fb959acabb1b40eee89e11043fef2bf91e72ba718", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+02f973c2ebad", submitter := "organum-reader" }

/-- a statistical procedure that a study names as used on its data. -/
inductive StatisticalProcedure where
  /-- descriptive statistics such as tables and percentages. -/
  | descriptiveStatistics
  /-- Pearson's chi-square test of association. -/
  | chiSquareTest
  /-- analysis of variance (ANOVA). -/
  | analysisOfVariance
  deriving DecidableEq, Repr

/-- a statistical software package that a study names as used for its computations. -/
inductive StatisticalSoftware where
  /-- the STATA package. -/
  | stata
  deriving DecidableEq, Repr

/-- what a study reports about how it analysed its data: the procedures it names,
    the software and software version it names, and the data the analysis was run on. -/
structure DataAnalysisReport where
  /-- the statistical procedures the study names. -/
  procedures : List StatisticalProcedure
  /-- the software the study names. -/
  software : StatisticalSoftware
  /-- the software version the study names, if any. -/
  softwareVersion : Option Nat
  /-- the data analysed and how they were collected. -/
  data : String

/-- what a study prints for a fitted analysis-of-variance model with a single factor:
    the dependent variable, the factor, the factor's degrees of freedom, the coefficient
    of determination (the model's share of the dependent variable's total sum of squares,
    as a fraction), the F statistic, and the F test's p-value as printed together with
    the number of decimals it is printed to. -/
structure OneFactorAnovaReport where
  /-- the dependent variable, as the study names it. -/
  dependent : String
  /-- the factor (model term), as the study names it. -/
  factor : String
  /-- the factor's degrees of freedom, as printed. -/
  factorDf : Option Nat
  /-- the coefficient of determination (R-squared), as printed. -/
  rSquared : Rat
  /-- the model F statistic, as printed. -/
  fStatistic : Rat
  /-- the F test's p-value, as printed (rounded). -/
  pValuePrinted : Rat
  /-- the number of decimals the p-value is printed to. -/
  pValueDecimals : Nat
  /-- the data the model was fitted to and how they were collected. -/
  data : String

/-- a percent response a study reports in its text: the percent change in one quantity
    that it states results from a given percent increase in another. Unlike a fitted
    coefficient, it carries no estimate of uncertainty and need not come with a derivation. -/
structure ReportedPercentResponse where
  /-- the quantity whose increase is stated. -/
  driver : String
  /-- the quantity whose change is stated to result. -/
  response : String
  /-- the stated percent increase in the driver. -/
  driverIncreasePct : Rat
  /-- the stated percent change in the response. -/
  responseChangePct : Rat
  /-- how the study obtained the figure, as far as it says. -/
  basis : String
  /-- the data the figure refers to. -/
  data : String

/-- the shares of a survey's respondents giving each answer on a five-point agreement
    scale (strongly agree, agree, not sure, disagree, strongly disagree) to one survey
    statement, in percent as printed (whole percents). -/
structure FivePointAgreementShares where
  /-- the survey statement, described. -/
  statement : String
  /-- percent answering strongly agree. -/
  stronglyAgreePct : Rat
  /-- percent answering agree. -/
  agreePct : Rat
  /-- percent answering not sure. -/
  notSurePct : Rat
  /-- percent answering disagree. -/
  disagreePct : Rat
  /-- percent answering strongly disagree. -/
  stronglyDisagreePct : Rat
  /-- the survey and respondents. -/
  data : String

/-- ten to the power `n`, as a rational number. -/
def pow10Rat : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * pow10Rat n

/-- the largest value a quantity printed as `printed`, rounded to `decimals` decimal
    places, can have: the printed value plus half a unit in the last printed place. -/
def printedUpperBound (printed : Rat) (decimals : Nat) : Rat :=
  printed + 1 / (2 * pow10Rat decimals)

/-- a coefficient of determination expressed in percent: the percent of the dependent
    variable's variation accounted for by the model. -/
def rSquaredPercent (r : Rat) : Rat := r * 100

/-- the significance level this paper states for its F test (the paper calls it a
    confidence level): five hundredths. -/
def W172426875_significanceLevel : Rat := 0.05

/-- the analysis procedures and software this paper reports using on its field survey data. -/
def Rf75e381531a59d81 : Record DataAnalysisReport :=
  { value :=
      { procedures := [StatisticalProcedure.descriptiveStatistics,
                       StatisticalProcedure.chiSquareTest,
                       StatisticalProcedure.analysisOfVariance]
        software := StatisticalSoftware.stata
        softwareVersion := some 10
        data := "primary data from the authors' field survey (questionnaire and personal interviews) of small scale business owners, stratified as wholesale shops, retail shops and small scale producers, with purposive and simple random sampling within strata" }
    intake := W172426875_intake }

/-- the analysis of variance of performance on the level of accounting records keeping,
    as printed in the paper's third table and restated in its summary; computed in STATA. -/
def R1a8645ad3761d99e : Record OneFactorAnovaReport :=
  { value :=
      { dependent := "performance of the small scale enterprises, as the paper labels the dependent variable of its third table (called financial performance in the abstract and summary); how it was scored from the survey is not stated"
        factor := "level of accounting records keeping, as the paper labels the model term; how it was scored from the survey is not stated"
        factorDf := some 4
        rSquared := (0.8974 : Rat)
        fStatistic := (236.14 : Rat)
        pValuePrinted := (0.0000 : Rat)
        pValueDecimals := 4
        data := "survey responses of small scale business owners from the authors' field survey" }
    intake := W172426875_intake }

/-- the percent response of performance to accounting records keeping that the paper states
    in its text when discussing its analysis of variance of performance. -/
def Rda57ca6b4a6c857a : Record ReportedPercentResponse :=
  { value :=
      { driver := "level of accounting records keeping"
        response := "level of performance of the small scale industry"
        driverIncreasePct := (1 : Rat)
        responseChangePct := (12 : Rat)
        basis := "stated in the text discussing the analysis of variance of performance; no coefficient, standard error or derivation is printed"
        data := "survey responses of small scale business owners from the authors' field survey" }
    intake := W172426875_intake }

/-- the answers to the survey statement that record keeping is essential for decision
    making and business adjustments, the first statement of the paper's first table.

    Claim 3 (Accounting records keeping is essential for decision making which invariably
    affects performance of small scale enterprises.) gets no theorem; these are the only
    observations it could rest on.
    not stated: essential: the paper gives no test for when survey agreement shows that something is essential; it only reports the agreement shares and says they indicate it.
    not stated: invariably: no analysis in the paper tests whether decision making affects performance, still less invariably. -/
def R4b304fb1cb864709 : Record FivePointAgreementShares :=
  { value :=
      { statement := "not stated"
        stronglyAgreePct := (19 : Rat)
        agreePct := (41 : Rat)
        notSurePct := (11 : Rat)
        disagreePct := (21 : Rat)
        stronglyDisagreePct := (8 : Rat)
        data := "respondents of the authors' field survey of small scale business owners" }
    intake := W172426875_intake }

/-- the paper's statement. -/
def paperStatement : String := "record keeping is essential for decision making and business adjustments"

/-- Claim 1: Chi-square and analysis of variance (ANOVA) were employed to analyze data through STATA 10 version with the coefficient of determination (R2) 0.8974 which implied that 89.7% of the variation in financial performance could be explained by the level of accounting records keeping.

    Stated as: chi-square and ANOVA are among the procedures the paper reports, run in
    STATA version 10; the printed R-squared of the ANOVA of performance on accounting
    records keeping is 0.8974, which in percent rounds to one decimal as 89.7. -/
theorem W172426875_claim_1 :
    (StatisticalProcedure.chiSquareTest ∈ Rf75e381531a59d81.value.procedures ∧
    StatisticalProcedure.analysisOfVariance ∈ Rf75e381531a59d81.value.procedures ∧
    Rf75e381531a59d81.value.software = StatisticalSoftware.stata ∧
    Rf75e381531a59d81.value.softwareVersion = some 10 ∧
    R1a8645ad3761d99e.value.rSquared = (0.8974 : Rat) ∧
    (89.65 : Rat) ≤ rSquaredPercent R1a8645ad3761d99e.value.rSquared ∧
    rSquaredPercent R1a8645ad3761d99e.value.rSquared < (89.75 : Rat)) ∧
    paperStatement = "record keeping is essential for decision making and business adjustments" :=
  ⟨(by
  decide +kernel), rfl⟩

/-- Claim 2: it is therefore concluded that that there is a strong positive relationship between accounting records keeping and performance of small scale enterprises.

    Stated as: the relationship is significant at the paper's stated level (the largest
    p-value consistent with the printed one is below it), and it is positive (the paper's
    stated response of performance to an increase in accounting records keeping is an increase).
    not stated: strong: the paper gives no criterion (no threshold on R-squared, F or effect size) for calling a relationship strong. -/
theorem W172426875_claim_2 :
    printedUpperBound R1a8645ad3761d99e.value.pValuePrinted
        R1a8645ad3761d99e.value.pValueDecimals < W172426875_significanceLevel ∧
    0 < Rda57ca6b4a6c857a.value.driverIncreasePct ∧
    0 < Rda57ca6b4a6c857a.value.responseChangePct := by
  decide +kernel

end Organum
