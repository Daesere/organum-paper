import Organum.Core
import Organum.W2161813623

/-!
# W4313895082

What a retrospective multicenter series of patients with hepatocellular
carcinoma treated with lenvatinib reports about adverse event rates in patients
with viral and with nonviral etiology.
-/

namespace Organum

/-- how this file came in. -/
def W4313895082_intake : Intake :=
  { source := "sha256:093fe257df0534e05c5d0991ffeb2582c000cae84cf2c98706dcb21cab1110be", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+43932e0ad565", submitter := "organum-reader" }

/-- A series of patients who all received one treatment, in which groups are
    compared as they occurred. Differs from `ArmedExperiment`, where treatment
    arms are allotted to experimental units: here nothing is allotted. -/
structure TreatedPatientCohort where
  /-- where the cohort is reported. -/
  origin : ReportOrigin
  /-- where the patients were treated. -/
  setting : String
  /-- the treatment all patients received. -/
  treatment : String
  /-- which patients the cohort holds. -/
  patients : String
  /-- how the patients were selected and the data gathered. -/
  selection : String
  deriving Repr, DecidableEq

/-- Etiology of the liver disease underlying a liver cancer, in two classes by
    hepatitis virus tests. The library's other group words do not concern the
    cause of a disease. -/
inductive ViralEtiologyStatus where
  /-- tested positive for hepatitis C virus or hepatitis B virus. -/
  | viral
  /-- negative viral tests, whatever other cause there is. -/
  | nonviral
  deriving Repr, DecidableEq

/-- Which adverse events are counted, by severity grade. Differs from
    `CannibalismFate` and similar outcome words, which name one fate of a
    subject and not a range of severity. -/
inductive AdverseEventSeverity where
  /-- adverse events of any grade. -/
  | anyGrade
  /-- adverse events of grade three or four. -/
  | gradeThreeOrFour
  deriving Repr, DecidableEq

/-- The whole of a cohort, or one of the groups it is divided into. -/
inductive CohortPart (A : Type) where
  /-- all patients of the cohort. -/
  | whole
  /-- the patients of one group. -/
  | group (a : A)
  deriving Repr, DecidableEq

/-- The period over which a cohort was treated and how many patients it holds. -/
structure PatientCohortAccrual where
  /-- the cohort. -/
  cohort : TreatedPatientCohort
  /-- the period of treatment, in words. -/
  period : String
  /-- the number of patients. -/
  patientCount : Nat

/-- The number of patients in one group of a cohort, with the share of the
    cohort as printed. Differs from `ArmOutcomeCount`, which counts units that
    had an outcome. -/
structure CohortGroupSize (A : Type) where
  /-- the cohort. -/
  cohort : TreatedPatientCohort
  /-- the group. -/
  group : A
  /-- the number of patients in the group. -/
  patientCount : Nat
  /-- the share of the cohort, in percent, as printed. -/
  percentOfCohort : Rat

/-- How many patients in a part of a cohort had an event, with the percentage as
    printed. Differs from `ArmOutcomeCount`, which belongs to an experiment with
    allotted arms and requires the number of units; here the percentage is kept
    as printed and no denominator is supplied. -/
structure CohortEventFrequency (A E : Type) where
  /-- the cohort. -/
  cohort : TreatedPatientCohort
  /-- the part of the cohort. -/
  part : CohortPart A
  /-- the event. -/
  event : E
  /-- the number of patients in whom the event was reported. -/
  patientsWithEvent : Nat
  /-- the percentage as printed. -/
  percent : Rat

/-- A reported comparison of the rate of an event between two groups of a
    cohort, with the P value. Differs from `ArmContrast`, which requires a test
    statistic with degrees of freedom and a named lower arm in an experiment:
    here only the two rates and the P value are reported. -/
structure CohortRateComparison (A E : Type) where
  /-- the cohort. -/
  cohort : TreatedPatientCohort
  /-- the event whose rate is compared. -/
  event : E
  /-- the group to which the first percentage belongs. -/
  firstGroup : A
  /-- the group to which the second percentage belongs. -/
  secondGroup : A
  /-- the rate in the first group, in percent. -/
  firstPercent : Rat
  /-- the rate in the second group, in percent. -/
  secondPercent : Rat
  /-- what the percentages count; `none` if the source does not say. -/
  percentOf : Option String
  /-- the statistical test; `none` if the source does not name it. -/
  testName : Option String
  /-- the P value. -/
  pValue : Rat

/-- The level at which a study says it judges statistical significance. Differs
    from the `calledSignificant` field of `ArmContrast`, which is a verdict on
    one test: this is the rule, stated for the analysis as a whole. -/
structure StudySignificanceRule (S : Type) where
  /-- the study or cohort whose analysis the rule is for. -/
  study : S
  /-- the significance level. -/
  level : Rat
  /-- whether the tests are two-sided. -/
  twoSided : Bool

/-- The published scheme by which a study graded the severity of something. -/
structure SeverityGradingScheme (S : Type) where
  /-- the study or cohort. -/
  study : S
  /-- what was graded. -/
  graded : String
  /-- the name of the scheme. -/
  scheme : String
  /-- the version of the scheme as printed. -/
  version : String

/-- In the cohort, the reported comparison between groups `a` and `b`, in either
    order, shows no statistically significant difference in rate by the study's
    own rule: its P value is above the stated level. It does not say that the
    rates are equal or equivalent. -/
def NoSignificantRateDifference {A E : Type} (cohort : TreatedPatientCohort)
    (rule : StudySignificanceRule TreatedPatientCohort) (a b : A)
    (c : CohortRateComparison A E) : Prop :=
  rule.study = cohort ∧
  c.cohort = cohort ∧
  ((c.firstGroup = a ∧ c.secondGroup = b) ∨
    (c.firstGroup = b ∧ c.secondGroup = a)) ∧
  rule.level < c.pValue

/-- The paper's cohort of patients treated with lenvatinib. -/
def lenvatinibHccCohort : TreatedPatientCohort :=
  { origin := ReportOrigin.thisPaper
    setting := "multiple centers in Italy"
    treatment := "oral lenvatinib once daily as first-line systemic therapy, dose set by baseline body weight, interrupted at tumor progression or unacceptable toxicity; interruptions and dose reductions were considered in managing adverse events"
    patients := "patients with hepatocellular carcinoma of Barcelona stage B or C, not deemed eligible for surgical or locoregional therapies and without previous systemic therapy"
    selection := "retrospective analysis of a prospectively collected multicenter database; inclusion limits on performance status, Child-Pugh class, platelets, hemoglobin, prothrombin time and renal function, with sporadic and minor deviations permitted by clinical judgment" }

/-- When the cohort was treated and how many patients it holds. -/
def R7bf8ddd5589367fe : Record PatientCohortAccrual :=
  { value :=
      { cohort := lenvatinibHccCohort
        period := "between May 2019 and Jan 2022"
        patientCount := 313 }
    intake := W4313895082_intake }

/-- Size of the group with nonviral etiology. -/
def Re78a35101e852822 : Record (CohortGroupSize ViralEtiologyStatus) :=
  { value :=
      { cohort := lenvatinibHccCohort
        group := ViralEtiologyStatus.nonviral
        patientCount := 98
        percentOfCohort := 31.3 }
    intake := W4313895082_intake }

/-- Size of the group with viral etiology. -/
def R8c062a027f327c31 : Record (CohortGroupSize ViralEtiologyStatus) :=
  { value :=
      { cohort := lenvatinibHccCohort
        group := ViralEtiologyStatus.viral
        patientCount := 215
        percentOfCohort := 68.7 }
    intake := W4313895082_intake }

/-- The scheme by which adverse events were graded. -/
def R4115386844f1ec1d : Record (SeverityGradingScheme TreatedPatientCohort) :=
  { value :=
      { study := lenvatinibHccCohort
        graded := "severity of adverse events"
        scheme := "common terminology criteria for adverse events (CTCAE)"
        version := "v4.013" }
    intake := W4313895082_intake }

/-- The significance level the paper states for its analysis. -/
def Rf01e11cd57ca052d : Record (StudySignificanceRule TreatedPatientCohort) :=
  { value :=
      { study := lenvatinibHccCohort
        level := 0.05
        twoSided := true }
    intake := W4313895082_intake }

/-- Patients of the whole cohort with adverse events of any grade. -/
def Rebf9dfde870b9ef0 : Record (CohortEventFrequency ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        part := CohortPart.whole
        event := AdverseEventSeverity.anyGrade
        patientsWithEvent := 292
        percent := 93.3 }
    intake := W4313895082_intake }

/-- Patients with nonviral etiology who had adverse events of any grade. The
    percentage is kept as printed; it is slightly above the count divided by the
    group size. -/
def R0fcc24ac4a249f59 : Record (CohortEventFrequency ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        part := CohortPart.group ViralEtiologyStatus.nonviral
        event := AdverseEventSeverity.anyGrade
        patientsWithEvent := 89
        percent := 91.0 }
    intake := W4313895082_intake }

/-- Patients with viral etiology who had adverse events of any grade. -/
def R75dbc2ee09584aac : Record (CohortEventFrequency ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        part := CohortPart.group ViralEtiologyStatus.viral
        event := AdverseEventSeverity.anyGrade
        patientsWithEvent := 203
        percent := 94.4 }
    intake := W4313895082_intake }

/-- Adverse events of any grade compared between the two groups. The paper does
    not name the test. -/
def Rd478606a9bb57db0 : Record (CohortRateComparison ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        event := AdverseEventSeverity.anyGrade
        firstGroup := ViralEtiologyStatus.nonviral
        secondGroup := ViralEtiologyStatus.viral
        firstPercent := 91.0
        secondPercent := 94.4
        percentOf := some "patients"
        testName := none
        pValue := 0.23 }
    intake := W4313895082_intake }

/-- Severe adverse events compared between the two groups, read with the
    nonviral group first, the order of the sentence on events of any grade. The
    paper does not say which percentage belongs to which group, what the
    percentages count, or which test was used. -/
def Ra2797854f5023c2b : Record (CohortRateComparison ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        event := AdverseEventSeverity.gradeThreeOrFour
        firstGroup := ViralEtiologyStatus.nonviral
        secondGroup := ViralEtiologyStatus.viral
        firstPercent := 14.9
        secondPercent := 15.1
        percentOf := none
        testName := none
        pValue := 0.65 }
    intake := W4313895082_intake }

/-- The same comparison of severe adverse events in the other reading, with the
    viral group first. -/
def Ra2224e95208c54a7 : Record (CohortRateComparison ViralEtiologyStatus AdverseEventSeverity) :=
  { value :=
      { cohort := lenvatinibHccCohort
        event := AdverseEventSeverity.gradeThreeOrFour
        firstGroup := ViralEtiologyStatus.viral
        secondGroup := ViralEtiologyStatus.nonviral
        firstPercent := 14.9
        secondPercent := 15.1
        percentOf := none
        testName := none
        pValue := 0.65 }
    intake := W4313895082_intake }

/-- The claim: no difference in adverse event rate was observed between the
    groups with nonviral and viral etiology. The printed rates are not
    identical, so "no difference" is read by the paper's own criterion,
    significance at its stated two-sided level. The paper compares the adverse
    event rate twice, for events of any grade and for severe events, and neither
    comparison is significant; the second is given in both readings of which
    percentage belongs to which group. Equivalence of the rates is not
    asserted. -/
theorem W4313895082_claim :
    NoSignificantRateDifference lenvatinibHccCohort Rf01e11cd57ca052d.value
      ViralEtiologyStatus.nonviral ViralEtiologyStatus.viral
      Rd478606a9bb57db0.value ∧
    NoSignificantRateDifference lenvatinibHccCohort Rf01e11cd57ca052d.value
      ViralEtiologyStatus.nonviral ViralEtiologyStatus.viral
      Ra2797854f5023c2b.value ∧
    NoSignificantRateDifference lenvatinibHccCohort Rf01e11cd57ca052d.value
      ViralEtiologyStatus.nonviral ViralEtiologyStatus.viral
      Ra2224e95208c54a7.value := by
  unfold NoSignificantRateDifference
  refine ⟨⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩, ?_⟩, ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩, ?_⟩,
    ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩, ?_⟩⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel

end Organum
