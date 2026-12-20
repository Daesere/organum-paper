import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2898260170_intake : Intake :=
  { source := "sha256:12a3fc8ff5e3a6ed617d74037dd97659e65710439618df0dd86ae0a911909a2d", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0", submitter := "organum-reader" }

/-- where a reported value or object comes from: the paper being recorded, or a work it cites. -/
inductive ReportedOrigin where
  /-- first reported in the paper being recorded -/
  | thisPaper
  /-- taken from a cited work, given by its reference as printed -/
  | cited (reference : String)

/-- a group of patients as a paper describes it: who they are, how they were selected,
    where and when, and how many. -/
structure PatientCohort where
  /-- the condition all members share -/
  condition : String
  /-- how the data were generated -/
  design : String
  /-- the centre or centres the patients come from -/
  centre : String
  /-- the period of entry, as stated -/
  entryPeriod : String
  /-- the selection criteria, as stated -/
  criteria : List String
  /-- how long members were followed, as stated -/
  followUp : String
  /-- the number of patients -/
  size : Nat
  /-- where the description comes from -/
  origin : ReportedOrigin

/-- a model or scoring system that predicts a patient's outcome, identified by the name
    a paper uses for it and by where it was first reported. -/
structure PrognosticModel where
  /-- the name used in the paper -/
  name : String
  /-- the patients the model is meant for, as stated -/
  intendedFor : String
  /-- where the model was first reported -/
  origin : ReportedOrigin

/-- what one passage of a paper says about the factors a prognostic model uses. It differs
    from `PrognosticModel`, which only identifies the model: two passages may describe
    the same model differently. -/
structure ModelFactorsStatement where
  /-- the model described -/
  model : PrognosticModel
  /-- the number of factors stated; `none` if not stated -/
  count : Option Nat
  /-- the factors named; `none` if the passage names none individually -/
  named : Option (List String)
  /-- what kind of factors they are, if stated -/
  basis : Option String
  /-- the part of the paper that says so -/
  statedIn : String

/-- an outcome measured as the time from a start to an event. -/
structure TimedOutcome where
  /-- the name of the outcome -/
  name : String
  /-- where the time starts -/
  start : String
  /-- where the time stops -/
  stop : String

/-- a confidence interval as printed, with its level in percent. -/
structure PrintedInterval where
  /-- the confidence level, in percent -/
  percent : Rat
  /-- the lower limit -/
  lower : Rat
  /-- the upper limit -/
  upper : Rat

/-- a reported estimate of how accurately a prognostic model predicts an outcome. -/
structure AccuracyEstimate where
  /-- the model assessed -/
  model : PrognosticModel
  /-- the outcome predicted -/
  outcome : TimedOutcome
  /-- the measure of accuracy; a unitless number unless it says otherwise -/
  measure : String
  /-- the value as stated -/
  value : Rat
  /-- the interval as stated -/
  interval : PrintedInterval
  /-- the kind of patients it was assessed in, as stated -/
  population : String
  /-- the particular cohort it was computed on; `none` if the paper does not say -/
  cohort : Option PatientCohort
  /-- how it was obtained, as far as stated -/
  method : String
  /-- the part of the paper that gives the value -/
  statedIn : String

/-- a P value as printed: either a number or only an upper bound. -/
inductive PrintedP where
  /-- printed as a number -/
  | equals (p : Rat)
  /-- printed as "< bound" -/
  | lessThan (bound : Rat)

/-- the printed P value is known not to lie below `level`. A P value printed only as an
    upper bound never establishes this. -/
def PrintedP.NotBelow : PrintedP → Rat → Prop
  | .equals p, level => ¬ (p < level)
  | .lessThan _, _ => False

/-- a reported statistical comparison of the accuracy of two prognostic models. It differs
    from `AccuracyEstimate`, which concerns a single model. -/
structure AccuracyComparison where
  /-- the first model -/
  first : PrognosticModel
  /-- the second model -/
  second : PrognosticModel
  /-- the outcome predicted -/
  outcome : TimedOutcome
  /-- the measure of accuracy compared -/
  measure : String
  /-- the kind of patients the comparison was made in, as stated -/
  population : String
  /-- the P value of the difference -/
  pValue : PrintedP
  /-- the statistical test used; `none` if the paper does not name it -/
  test : Option String
  /-- the part of the paper that gives the P value -/
  statedIn : String

/-- a paper's rule for calling a difference statistically significant:
    the P value lies strictly below `level`. -/
structure SignificanceRule where
  /-- the level the P value must lie below -/
  level : Rat
  /-- what the rule is applied to, as stated -/
  appliesTo : String
  /-- where the rule is stated -/
  origin : ReportedOrigin

/-- the comparison `c` concerns the models of the estimates `a` and `b`, on the same measure,
    outcome and kind of patients, and under the rule `r` it finds no statistically
    significant difference in accuracy. This is the absence of a significant difference;
    it is not a test of equivalence, and sets no margin for the estimates. -/
def NoSignificantAccuracyDifference
    (a b : AccuracyEstimate) (c : AccuracyComparison) (r : SignificanceRule) : Prop :=
  c.first = a.model ∧ c.second = b.model ∧
  c.measure = a.measure ∧ c.measure = b.measure ∧
  c.outcome = a.outcome ∧ c.outcome = b.outcome ∧
  c.population = a.population ∧ c.population = b.population ∧
  c.pValue.NotBelow r.level

/-- the dynamic nomogram developed in this paper (the "current model"). -/
def currentHbvNsclcNomogram : PrognosticModel :=
  { name := "dynamic nomogram integrated with inflammation-based factors (current nomogram)"
    intendedFor := "NSCLC patients with HBV infection"
    origin := .thisPaper }

/-- the nomogram the same group had reported earlier (the "previous" or "reported" model). -/
def reportedHbvNsclcNomogram : PrognosticModel :=
  { name := "previously reported nomogram (reported nomogram)"
    intendedFor := "NSCLC patients with chronic hepatitis B viral infection"
    origin := .cited "[21] Chen S, Lai Y, He Z, et al. Establishment and validation of a predictive nomogram model for non-small cell lung cancer patients with chronic hepatitis B viral infection. Journal of Translational Medicine. 2018; 16: 116." }

/-- overall survival as this paper defines it. -/
def overallSurvivalFromDiagnosis : TimedOutcome :=
  { name := "overall survival (OS)"
    start := "initial diagnosis"
    stop := "death of cancer or the last follow-up" }

/-- the 203 NSCLC patients with chronic HBV infection seen at Sun Yat-sen University Cancer
    Center from 2008 to 2010, as this paper describes them. -/
def sysuccHbvNsclcCohort : PatientCohort :=
  { condition := "non-small cell lung cancer (NSCLC) with chronic hepatitis B viral (HBV) infection"
    design := "retrospective review; clinical information collected from medical records"
    centre := "Sun Yat-sen University Cancer Center, Guangzhou, China"
    entryPeriod := "first visit between January 2008 and December 2010"
    criteria :=
      [ "NSCLC diagnosis confirmed by histopathology, no malignancies besides NSCLC",
        "HBsAg (+), excluding acute hepatitis",
        "inflammation-based factors obtained prior to anticancer treatment",
        "no liver fibrosis, steatosis or cirrhosis detected by CT or ultrasonographic examination" ]
    followUp := "until death or January 2016, if still alive, via clinic visits and telephone interviews"
    size := 203
    origin := .thisPaper }

/-- the patients enrolled in the study. -/
def R0fbca78b3072bb3b : Record PatientCohort :=
  { value := sysuccHbvNsclcCohort
    intake := W2898260170_intake }

/-- the factors of the current nomogram according to the text. -/
def R09898773f21f95b0 : Record ModelFactorsStatement :=
  { value :=
      { model := currentHbvNsclcNomogram
        count := some 4
        named := some ["TNM stage", "CRP at diagnosis", "PLT at diagnosis", "treatment"]
        basis := some "independent predictors of OS in multivariate Cox proportional hazards regression analysis"
        statedIn := "Results, Construction and validation of dynamic prediction nomogram; number of factors in Discussion" }
    intake := W2898260170_intake }

/-- the factors of the current nomogram according to the footnote of Table 3, which gives
    the number eight, names five, and disagrees with the text. -/
def R00042c94f730431a : Record ModelFactorsStatement :=
  { value :=
      { model := currentHbvNsclcNomogram
        count := some 8
        named := some ["age", "TNM", "treatment", "CRP", "PLT"]
        basis := none
        statedIn := "Table 3, footnote" }
    intake := W2898260170_intake }

/-- what this paper says about the factors of the previously reported nomogram. -/
def R15d58612ce2d169e : Record ModelFactorsStatement :=
  { value :=
      { model := reportedHbvNsclcNomogram
        count := some 8
        named := none
        basis := some "prognostic factors of liver function indicators"
        statedIn := "Discussion" }
    intake := W2898260170_intake }

/-- the C-index of the current nomogram. -/
def Raea09814ecd44c2c : Record AccuracyEstimate :=
  { value :=
      { model := currentHbvNsclcNomogram
        outcome := overallSurvivalFromDiagnosis
        measure := "concordance index (C-index)"
        value := 0.76
        interval := { percent := 95, lower := 0.72, upper := 0.80 }
        population := "NSCLC patients with HBV infection"
        cohort := some sysuccHbvNsclcCohort
        method := "performance measured by the C-index and validated using 1000 bootstrap re-samplings; not stated whether the printed value is bootstrap-corrected"
        statedIn := "Table 3; also Abstract and Results" }
    intake := W2898260170_intake }

/-- the C-index of the previously reported nomogram, with the interval printed in Table 3. -/
def Re2b61bae66bdd6ff : Record AccuracyEstimate :=
  { value :=
      { model := reportedHbvNsclcNomogram
        outcome := overallSurvivalFromDiagnosis
        measure := "concordance index (C-index)"
        value := 0.77
        interval := { percent := 95, lower := 0.73, upper := 0.81 }
        population := "NSCLC patients with HBV infection"
        cohort := none
        method := "C-index; not stated how it was computed for this model"
        statedIn := "Table 3" }
    intake := W2898260170_intake }

/-- the C-index of the previously reported nomogram, with the interval printed in the
    Results text, whose lower limit differs from that in Table 3. -/
def R3f8174aa9a42aa1b : Record AccuracyEstimate :=
  { value :=
      { model := reportedHbvNsclcNomogram
        outcome := overallSurvivalFromDiagnosis
        measure := "concordance index (C-index)"
        value := 0.77
        interval := { percent := 95, lower := 0.63, upper := 0.81 }
        population := "NSCLC patients with HBV infection"
        cohort := none
        method := "C-index; not stated how it was computed for this model"
        statedIn := "Results, Comparison of the predictive accuracy" }
    intake := W2898260170_intake }

/-- the P value for the C-index of the current against the previously reported nomogram. -/
def R2b6b91a6659dbd8b : Record AccuracyComparison :=
  { value :=
      { first := currentHbvNsclcNomogram
        second := reportedHbvNsclcNomogram
        outcome := overallSurvivalFromDiagnosis
        measure := "concordance index (C-index)"
        population := "NSCLC patients with HBV infection"
        pValue := .equals 0.67
        test := none
        statedIn := "Table 3" }
    intake := W2898260170_intake }

/-- the paper's criterion for a statistically significant difference. -/
def R7d65238dddb11290 : Record SignificanceRule :=
  { value :=
      { level := 0.05
        appliesTo := "differences assessed in the paper's statistical analysis"
        origin := .thisPaper }
    intake := W2898260170_intake }

/-- The claim: the predictive accuracy of the current model is almost the same as that of the
    previous one. The paper gives no margin for "almost the same"; the criterion it reports
    is that the two models show no statistical difference, judged by its rule p < 0.05, and
    that is what is stated here, for the C-index. It is stated for both printed versions of
    the previous model's estimate (Table 3 and the Results text). -/
theorem W2898260170_claim :
    NoSignificantAccuracyDifference
      Raea09814ecd44c2c.value Re2b61bae66bdd6ff.value
      R2b6b91a6659dbd8b.value R7d65238dddb11290.value ∧
    NoSignificantAccuracyDifference
      Raea09814ecd44c2c.value R3f8174aa9a42aa1b.value
      R2b6b91a6659dbd8b.value R7d65238dddb11290.value := by
  have h : R2b6b91a6659dbd8b.value.pValue.NotBelow R7d65238dddb11290.value.level := by
    show ¬ ((0.67 : Rat) < (0.05 : Rat))
    decide +kernel
  unfold NoSignificantAccuracyDifference
  exact ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, h⟩,
         ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, h⟩⟩

end Organum
