import Organum.Core
import Organum.W2025910005

namespace Organum

/-- how this file came in. -/
def W7164815919_intake : Intake :=
  { source := "sha256:959d3e796fbc21b07f0cb836e34eb70f2d2e74157e065f8e27160487141e3610", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 5 and 6):

Claim 5: By providing an immediate visual cue at the point of care, the intervention may help address an important gap in recognition of limb restrictions during routine clinical workflow.
No theorem. The paper does not measure the mechanism ("by providing an immediate visual cue").
It does not measure recognition of limb restrictions apart from cuff placement attempts. It gives
no test for an "important gap", and the study was simulated, not routine clinical workflow.

Claim 6: Given its straightforward design and visibility at the point of care, the limb alert sleeve may represent a practical strategy to reduce preventable wrong-limb BP cuff placement attempts in patients with limb restrictions.
No theorem. The paper gives no test of practicality or of design simplicity. No patients were
studied: the patient was simulated.
-/

/-- Study condition of a simulated vital-signs encounter with a patient whose arm must not
    receive a BP cuff. `chartOnly`: the limb restriction is documented only in the patient
    chart. `sleevePresent`: a high-visibility limb alert sleeve is also placed on the
    restricted arm. No library word covers limb-restriction cue conditions. -/
inductive LimbRestrictionCueCondition where
  /-- restriction documented only in the chart. -/
  | chartOnly
  /-- chart documentation plus a high-visibility alert sleeve on the restricted arm. -/
  | sleevePresent
  deriving DecidableEq, Repr

/-- Under one condition of a study, the number of observed encounters in which an event
    occurred, out of all encounters observed, with the percentage as printed. It differs from
    `PairedBinaryOutcomeTable`, which cross-classifies the same participants across two
    conditions. -/
structure ConditionEventCount where
  /-- the event counted and how it is defined. -/
  event : String
  /-- the condition. -/
  condition : LimbRestrictionCueCondition
  /-- encounters in which the event occurred. -/
  events : Nat
  /-- encounters observed. -/
  encounters : Nat
  /-- the percentage as printed. -/
  percentAsPrinted : Rat
  /-- who took part. -/
  population : String
  /-- the setting of the observations. -/
  setting : String
  /-- how the event was scored. -/
  method : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A paired two-by-two table: each participant was observed once under each of two
    conditions and is counted in one cell by whether the event occurred under each. -/
structure PairedBinaryOutcomeTable where
  /-- the event. -/
  event : String
  /-- the first condition. -/
  firstCondition : LimbRestrictionCueCondition
  /-- the second condition. -/
  secondCondition : LimbRestrictionCueCondition
  /-- participants with the event under both conditions. -/
  both : Nat
  /-- participants with the event under the first condition only. -/
  firstOnly : Nat
  /-- participants with the event under the second condition only. -/
  secondOnly : Nat
  /-- participants with the event under neither condition. -/
  neither : Nat
  /-- who took part. -/
  population : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- The result of a significance test that compares paired binary outcomes between two
    conditions, with the P value as printed. -/
structure PairedTestOutcome where
  /-- the test. -/
  test : String
  /-- the outcome compared. -/
  outcome : String
  /-- the first condition. -/
  firstCondition : LimbRestrictionCueCondition
  /-- the second condition. -/
  secondCondition : LimbRestrictionCueCondition
  /-- the P value as printed. -/
  p : PValueAsReported
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A paired absolute reduction in the percentage of encounters with an event, from a
    reference condition to a compared condition, with its printed confidence interval.
    `ciMethod` is `none` when the paper does not state how the interval was computed. -/
structure PairedAbsoluteReductionEstimate where
  /-- the event. -/
  outcome : String
  /-- the reference condition. -/
  reference : LimbRestrictionCueCondition
  /-- the compared condition. -/
  compared : LimbRestrictionCueCondition
  /-- the absolute reduction, in percentage points as printed. -/
  reductionPercent : Rat
  /-- the confidence level, in percent. -/
  ciLevelPercent : Rat
  /-- lower limit of the interval, in percent. -/
  ciLowerPercent : Rat
  /-- upper limit of the interval, in percent. -/
  ciUpperPercent : Rat
  /-- how the interval was computed, when stated. -/
  ciMethod : Option String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- The significance criterion a study states for its tests: a result is significant when
    P < `alpha`. -/
structure StatedSignificanceLevel where
  /-- the test the criterion applies to. -/
  test : String
  /-- the stated level. -/
  alpha : Rat
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- Under one condition, the number of incorrect initial attempts that were observed and
    how many of them the participant recognized and corrected before a stated point. -/
structure AttemptCorrectionCount where
  /-- the condition. -/
  condition : LimbRestrictionCueCondition
  /-- incorrect initial attempts observed. -/
  attempts : Nat
  /-- of these, attempts recognized and corrected before cuff inflation. -/
  correctedBeforeCuffInflation : Nat
  /-- how it was scored. -/
  method : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A reported P value shows P < `alpha`: either the printed value is below `alpha`, or the
    printed upper bound is at most `alpha`. -/
def ReportedPValueBelowLevel (p : PValueAsReported) (alpha : Rat) : Bool :=
  match p with
  | .equals v => decide (v < alpha)
  | .below b => decide (¬ (alpha < b))

/-- the event scored in the study. -/
private def wrongLimbAttemptEvent : String :=
  "wrong-limb BP cuff placement attempt: any initial placement or attempted placement of the BP cuff on the restricted limb, recorded when the cuff was first applied or application initiated, before any self-correction; cuff inflation or completed measurement not required"

/-- the participants. -/
private def limbSleeveStudyPopulation : String :=
  "clinical staff (nurses, medical assistants, technicians) recruited from inpatient, intensive care unit, surgical and emergency department settings of a single hospital; each completed both conditions in randomized order"

/-- the setting. -/
private def limbSleeveStudySetting : String :=
  "simulated encounter: printed mock chart documenting an upper extremity arteriovenous fistula with no BP cuff permitted on that arm, passive simulated patient, no time limit, no feedback between conditions"

/-- how outcomes were scored. -/
private def limbSleeveStudyMethod : String :=
  "recorded on paper forms by a single unblinded observer; no video recording, no second observer"

/-- the source. -/
private def limbSleeveStudySource : String :=
  "this paper, observed by the authors"

/-- Wrong-limb attempts in the chart-only condition. -/
def R75e4d003f9e0476e : Record ConditionEventCount :=
  { value :=
      { event := wrongLimbAttemptEvent, condition := .chartOnly,
        events := 30, encounters := 50, percentAsPrinted := (60 : Rat),
        population := limbSleeveStudyPopulation, setting := limbSleeveStudySetting,
        method := limbSleeveStudyMethod, source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- Wrong-limb attempts in the sleeve-present condition. -/
def R864dd2d561340e8b : Record ConditionEventCount :=
  { value :=
      { event := wrongLimbAttemptEvent, condition := .sleevePresent,
        events := 1, encounters := 50, percentAsPrinted := (2 : Rat),
        population := limbSleeveStudyPopulation, setting := limbSleeveStudySetting,
        method := limbSleeveStudyMethod, source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- Paired within-subject table of wrong-limb attempts, chart-only against sleeve-present. -/
def R89302fa1cd270bef : Record PairedBinaryOutcomeTable :=
  { value :=
      { event := wrongLimbAttemptEvent,
        firstCondition := .chartOnly, secondCondition := .sleevePresent,
        both := 1, firstOnly := 29, secondOnly := 0, neither := 20,
        population := limbSleeveStudyPopulation, source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- Exact McNemar test of wrong-limb attempts between the two conditions. -/
def R9c3ffd883e5e2b3e : Record PairedTestOutcome :=
  { value :=
      { test := "exact McNemar's test", outcome := wrongLimbAttemptEvent,
        firstCondition := .chartOnly, secondCondition := .sleevePresent,
        p := .below (0.0001 : Rat), source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- Paired absolute reduction in wrong-limb attempts with the sleeve, with its interval. -/
def R1b456ebbbecc6610 : Record PairedAbsoluteReductionEstimate :=
  { value :=
      { outcome := wrongLimbAttemptEvent, reference := .chartOnly, compared := .sleevePresent,
        reductionPercent := (58.0 : Rat), ciLevelPercent := (95 : Rat),
        ciLowerPercent := (44.3 : Rat), ciUpperPercent := (71.7 : Rat),
        ciMethod := none, source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- The study's stated significance criterion. -/
def Rc5d82588c2b9cd86 : Record StatedSignificanceLevel :=
  { value :=
      { test := "McNemar's test comparing paired categorical outcomes between conditions",
        alpha := (0.05 : Rat), source := "this paper, methods" },
    intake := W7164815919_intake }

/-- Recognition and correction of the incorrect attempts in the sleeve-present condition. -/
def R39f5561c53439c9b : Record AttemptCorrectionCount :=
  { value :=
      { condition := .sleevePresent, attempts := 1, correctedBeforeCuffInflation := 1,
        method := limbSleeveStudyMethod, source := limbSleeveStudySource },
    intake := W7164815919_intake }

/-- Claim 1: Wrong-limb BP cuff placement attempts occurred in 30 of 50 encounters (60%) in the chart-only condition compared with one of 50 encounters (2%) in the sleeve-present condition (p < 0.0001).

    The counts and percentages are the ones recorded for each condition. The P value is the
    exact McNemar test that compares the two conditions. -/
theorem W7164815919_claim_1 :
    R75e4d003f9e0476e.value.condition = .chartOnly ∧
    R75e4d003f9e0476e.value.events = 30 ∧
    R75e4d003f9e0476e.value.encounters = 50 ∧
    R75e4d003f9e0476e.value.percentAsPrinted = (60 : Rat) ∧
    R864dd2d561340e8b.value.condition = .sleevePresent ∧
    R864dd2d561340e8b.value.events = 1 ∧
    R864dd2d561340e8b.value.encounters = 50 ∧
    R864dd2d561340e8b.value.percentAsPrinted = (2 : Rat) ∧
    R9c3ffd883e5e2b3e.value.firstCondition = .chartOnly ∧
    R9c3ffd883e5e2b3e.value.secondCondition = .sleevePresent ∧
    R9c3ffd883e5e2b3e.value.p = .below (0.0001 : Rat) := by
  decide +kernel

/-- Claim 2: The paired absolute reduction in wrong-limb BP cuff placement attempts associated with the sleeve-present condition was 58.0% (95% CI: 44.3%-71.7%). -/
theorem W7164815919_claim_2 :
    R1b456ebbbecc6610.value.reference = .chartOnly ∧
    R1b456ebbbecc6610.value.compared = .sleevePresent ∧
    R1b456ebbbecc6610.value.reductionPercent = (58.0 : Rat) ∧
    R1b456ebbbecc6610.value.ciLevelPercent = (95 : Rat) ∧
    R1b456ebbbecc6610.value.ciLowerPercent = (44.3 : Rat) ∧
    R1b456ebbbecc6610.value.ciUpperPercent = (71.7 : Rat) := by
  decide +kernel

/-- Claim 3: The single incorrect attempt observed in the sleeve-present condition was recognized and corrected prior to cuff inflation.

    The sleeve-present condition has exactly one wrong-limb attempt, which matches its
    event count. Every attempt in that condition was recognized and corrected before cuff
    inflation. -/
theorem W7164815919_claim_3 :
    R39f5561c53439c9b.value.condition = .sleevePresent ∧
    R864dd2d561340e8b.value.condition = .sleevePresent ∧
    R39f5561c53439c9b.value.attempts = 1 ∧
    R39f5561c53439c9b.value.attempts = R864dd2d561340e8b.value.events ∧
    R39f5561c53439c9b.value.correctedBeforeCuffInflation = R39f5561c53439c9b.value.attempts := by
  decide +kernel

/-- Claim 4: In this simulated clinical study, high-visibility limb alert sleeves significantly reduced wrong-limb BP cuff placement attempts compared with chart-based documentation alone.

    The sleeve-present condition has fewer wrong-limb attempts than the chart-only condition,
    out of the same number of encounters. The paired McNemar test of the two conditions gives
    P < 0.0001, which meets the paper's stated criterion for significance (P < 0.05). -/
theorem W7164815919_claim_4 :
    R75e4d003f9e0476e.value.condition = .chartOnly ∧
    R864dd2d561340e8b.value.condition = .sleevePresent ∧
    R864dd2d561340e8b.value.encounters = R75e4d003f9e0476e.value.encounters ∧
    R864dd2d561340e8b.value.events < R75e4d003f9e0476e.value.events ∧
    R9c3ffd883e5e2b3e.value.firstCondition = .chartOnly ∧
    R9c3ffd883e5e2b3e.value.secondCondition = .sleevePresent ∧
    ReportedPValueBelowLevel R9c3ffd883e5e2b3e.value.p Rc5d82588c2b9cd86.value.alpha = true := by
  decide +kernel

end Organum
