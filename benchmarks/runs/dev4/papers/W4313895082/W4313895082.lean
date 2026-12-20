import Organum.Core
import Organum.W7117981572
import Organum.W7155008355

namespace Organum

/-- how this file came in. -/
def W4313895082_intake : Intake :=
  { source := "sha256:093fe257df0534e05c5d0991ffeb2582c000cae84cf2c98706dcb21cab1110be", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+71d2a0fe90bf", submitter := "organum-reader" }

/-- whether a liver disease is attributed to a hepatitis virus. The test that decides
    it is given by a source (see `DefinedPatientGroup`), not by this word. -/
inductive LiverDiseaseEtiology where
  | nonviral
  | viral
  deriving DecidableEq, Repr

/-- a group of patients in a study: its label, the rule that puts a patient in it, and
    how many patients it has. Unlike the `group` of a `ShareStatement`, which is only
    named in words, it has a rule and a size. -/
structure DefinedPatientGroup (γ : Type) where
  label : γ
  rule  : String
  size  : Nat

/-- a study population divided into two groups, with how its data were generated and
    how its patients were selected. -/
structure TwoGroupCohort (γ : Type) where
  population : String
  total      : Nat
  first      : DefinedPatientGroup γ
  second     : DefinedPatientGroup γ
  dataOrigin : String
  selection  : String
  source     : StatedSource

/-- which adverse events a rate counts: those of any grade, or those of the listed
    grades of the grading scale in use. -/
inductive AdverseEventSeverity where
  | anyGrade
  | grades (l : List Nat)
  deriving DecidableEq, Repr

/-- the share of one group of patients that had an event. `group` is `none` when the
    source does not say beside the number which group it belongs to, and `patients` is
    `none` when no count is given. Unlike `ShareStatement`, the share is a number. -/
structure GroupEventRate (γ : Type) where
  group    : Option γ
  patients : Option Nat
  rate     : StatedAmount

/-- a comparison of adverse event rates between two groups. `groups` says which two
    groups are compared, `rates` keeps the rates in the order printed, and `test` is
    `none` when the source does not name the test behind the p-value. -/
structure AdverseEventRateComparison (γ : Type) where
  severity   : AdverseEventSeverity
  groups     : γ × γ
  rates      : List (GroupEventRate γ)
  pValue     : StatedAmount
  test       : Option String
  conditions : String
  source     : StatedSource

/-- the level at which a source says it establishes statistical significance. -/
structure SignificanceRule where
  level    : Rat
  twoSided : Bool
  scope    : String
  source   : StatedSource

/-- the two groups of patients treated with lenvatinib, divided by etiology. -/
def R0ff9cc2308803a49 : Record (TwoGroupCohort LiverDiseaseEtiology) :=
  { value :=
      { population := "patients with hepatocellular carcinoma treated with lenvatinib as first-line systemic therapy"
        total := 313
        first :=
          { label := .nonviral
            rule := "negative viral tests"
            size := 98 }
        second :=
          { label := .viral
            rule := "positive test for hepatitis C virus or hepatitis B virus, according to the practice of the treating center"
            size := 215 }
        dataOrigin := "retrospective analysis of a prospectively collected Italian multicenter database"
        selection := "treated between May 2019 and Jan 2022 for Barcelona Clinic stage B or C disease; inclusion criteria were set, with sporadic and minor deviations permitted by each center"
        source :=
          { place := "Patients and Methods, and Results on baseline characteristics"
            cited := []
            obtained := "counted by the authors in their own series" } }
    intake := W4313895082_intake }

/-- adverse events of any grade in the two etiology groups, percentages as printed. -/
def Rf12fc6ff89bed35a : Record (AdverseEventRateComparison LiverDiseaseEtiology) :=
  { value :=
      { severity := .anyGrade
        groups := (.nonviral, .viral)
        rates :=
          [ { group := some .nonviral
              patients := some 89
              rate := { bound := .equal, amount := 91.0, unit := "percent of patients" } },
            { group := some .viral
              patients := some 203
              rate := { bound := .equal, amount := 94.4, unit := "percent of patients" } } ]
        pValue := { bound := .equal, amount := 0.23, unit := "p-value, dimensionless" }
        test := none
        conditions := "during treatment with lenvatinib; severity graded by the common terminology criteria for adverse events v4.013"
        source :=
          { place := "Results, other secondary outcomes"
            cited := []
            obtained := "observed by the authors in their own series" } }
    intake := W4313895082_intake }

/-- severe adverse events in the two etiology groups. The sentence gives the two rates
    without saying beside them which group each belongs to. -/
def Rb4dfa41d827b3833 : Record (AdverseEventRateComparison LiverDiseaseEtiology) :=
  { value :=
      { severity := .grades [3, 4]
        groups := (.nonviral, .viral)
        rates :=
          [ { group := none
              patients := none
              rate := { bound := .equal, amount := 14.9, unit := "percent, taken over a base the sentence does not name" } },
            { group := none
              patients := none
              rate := { bound := .equal, amount := 15.1, unit := "percent, taken over a base the sentence does not name" } } ]
        pValue := { bound := .equal, amount := 0.65, unit := "p-value, dimensionless" }
        test := none
        conditions := "during treatment with lenvatinib; severity graded by the common terminology criteria for adverse events v4.013"
        source :=
          { place := "Results, other secondary outcomes"
            cited := []
            obtained := "observed by the authors in their own series" } }
    intake := W4313895082_intake }

/-- the significance level the study set for its analysis. -/
def R253722433dacfec3 : Record SignificanceRule :=
  { value :=
      { level := 0.05
        twoSided := true
        scope := "the statistical analysis of the study"
        source :=
          { place := "Patients and Methods, statistical analysis"
            cited := []
            obtained := "set by the authors" } }
    intake := W4313895082_intake }

/-- a stated amount lies above a number, whatever exact value the statement allows.
    An amount stated only as less than something is never shown to lie above. -/
def StatedAmount.surelyAbove (a : StatedAmount) (x : Rat) : Bool :=
  match a.bound with
  | .equal    => decide (x < a.amount)
  | .moreThan => decide (x ≤ a.amount)
  | .lessThan => false

/-- no difference in adverse event rate is observed between the two groups of a cohort,
    in the sense of a source's own significance rule: the comparison is between those
    two groups and its p-value lies above the level. A p-value equal to the level does
    not pass, so the word holds whether or not the source counts that case as
    significant. It does not say that the two rates are equal. -/
def NoAdverseEventRateDifference {γ : Type} (rule : SignificanceRule)
    (cohort : TwoGroupCohort γ) (c : AdverseEventRateComparison γ) : Prop :=
  c.groups = (cohort.first.label, cohort.second.label) ∧
    c.pValue.surelyAbove rule.level = true

/-- No difference in terms of adverse event rate was observed between the two groups,
    for either of the adverse event rates the paper compares: events of any grade and
    severe events. -/
theorem W4313895082_claim :
    NoAdverseEventRateDifference R253722433dacfec3.value R0ff9cc2308803a49.value
      Rf12fc6ff89bed35a.value ∧
    NoAdverseEventRateDifference R253722433dacfec3.value R0ff9cc2308803a49.value
      Rb4dfa41d827b3833.value := by
  unfold NoAdverseEventRateDifference
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩⟩
  · decide +kernel
  · decide +kernel

end Organum
