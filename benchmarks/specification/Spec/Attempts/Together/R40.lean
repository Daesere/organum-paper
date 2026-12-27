import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R40

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


/-- Type of study design used -/
inductive «StudyDesign» where
  /-- randomized controlled trial -/
  | «randomizedControlledTrial»
  /-- quasi-experimental study -/
  | «quasiExperimentalStudy»
  /-- cohort study -/
  | «cohortStudy»
  /-- single-arm pilot study -/
  | «singleArmPilotStudy»
  deriving DecidableEq, Repr

/-- Method used to assign participants to study arms -/
inductive «AllocationMethod» where
  /-- computer randomization -/
  | «computerRandomization»
  /-- sealed envelopes -/
  | «sealedEnvelopes»
  /-- alternation -/
  | «alternation»
  /-- non-random assignment -/
  | «nonRandomAssignment»
  deriving DecidableEq, Repr

/-- Role of the person who delivered the session -/
inductive «DeliveryPerson» where
  /-- nurse -/
  | «nurse»
  /-- physician -/
  | «physician»
  /-- psychologist -/
  | «psychologist»
  /-- counselor or chaplain -/
  | «counselorOrChaplain»
  /-- peer survivor -/
  | «peerSurvivor»
  deriving DecidableEq, Repr

/-- Condition received by the comparison arm -/
inductive «ControlCondition» where
  /-- usual care -/
  | «usualCare»
  /-- attention control -/
  | «attentionControl»
  /-- waitlist -/
  | «waitlist»
  /-- no intervention -/
  | «noIntervention»
  deriving DecidableEq, Repr

/-- When post-intervention outcomes were measured -/
inductive «FollowUpTiming» where
  /-- immediately after session -/
  | «immediatelyAfterSession»
  /-- days after session -/
  | «daysAfterSession»
  /-- weeks after session -/
  | «weeksAfterSession»
  /-- months after session -/
  | «monthsAfterSession»
  deriving DecidableEq, Repr

/-- Outcome measured -/
inductive «MeasuredOutcomesOutcome» where
  /-- hope -/
  | «hope»
  /-- happiness -/
  | «happiness»
  /-- state anxiety -/
  | «stateAnxiety»
  /-- blood pressure -/
  | «bloodPressure»
  /-- pulse -/
  | «pulse»
  deriving DecidableEq, Repr

/-- one of: Each outcome measured and its between-group comparison result -/
structure «MeasuredOutcomesItem» where
  /-- Outcome measured -/
  «outcome» : «MeasuredOutcomesOutcome»
  /-- Adjusted difference between intervention and control arms in the outcome's measurement unit -/
  «adjustedDifference» : Option (Rat)
  /-- p-value for the between-group difference -/
  «pValue» : Option (Rat)
  deriving DecidableEq, Repr

/-- A report of a randomized controlled trial comparing a brief culturally tailored nurse-delivered support session against usual care in hospitalized women with gynecological cancer. -/
structure Answer where
  /-- Type of study design used -/
  «studyDesign» : «StudyDesign»
  /-- Method used to assign participants to study arms -/
  «allocationMethod» : Option («AllocationMethod»)
  /-- Number of participants in the intervention arm -/
  «interventionParticipants» : Rat
  /-- Number of participants in the control arm -/
  «controlParticipants» : Rat
  /-- Length of the support session in minutes -/
  «sessionDurationMinutes» : Rat
  /-- Role of the person who delivered the session -/
  «deliveryPerson» : «DeliveryPerson»
  /-- Whether the session included testimony from cancer survivors -/
  «survivorTestimonyIncluded» : Option (Bool)
  /-- Whether the session included local traditional or spiritual practices -/
  «traditionalPracticesIncluded» : Option (Bool)
  /-- Condition received by the comparison arm -/
  «controlCondition» : «ControlCondition»
  /-- Whether outcome assessors were blinded to arm assignment -/
  «blindedAssessment» : Option (Bool)
  /-- When post-intervention outcomes were measured -/
  «followUpTiming» : «FollowUpTiming»
  /-- Whether outcome analyses adjusted for baseline values -/
  «baselineAdjusted» : Option (Bool)
  /-- Whether p-values were adjusted for multiple outcomes -/
  «multipleOutcomeCorrection» : Option (Bool)
  /-- Each outcome measured and its between-group comparison result -/
  «measuredOutcomes» : List «MeasuredOutcomesItem»
  deriving DecidableEq, Repr

/-- the entry gives an adjusted difference (any value). -/
def entryHasDifference (o : MeasuredOutcomesItem) : Bool :=
  o.adjustedDifference.isSome

/-- the entry gives a p-value from 0 to 1. -/
def entryHasPValue (o : MeasuredOutcomesItem) : Bool :=
  knownAnd o.pValue (fun p => within 0 1 p)

/-- the entry gives at least one usable number. -/
def entryHasResult (o : MeasuredOutcomesItem) : Bool :=
  entryHasDifference o || entryHasPValue o

/-- some entry for outcome `k` gives a usable number. -/
def outcomeAnswered (a : Answer) (k : MeasuredOutcomesOutcome) : Bool :=
  (a.measuredOutcomes.any fun o => (o.outcome == k) && entryHasResult o)

/-- some entry for outcome `k` gives an adjusted difference. -/
def outcomeHasDifference (a : Answer) (k : MeasuredOutcomesOutcome) : Bool :=
  (a.measuredOutcomes.any fun o => (o.outcome == k) && entryHasDifference o)

/-- some entry for outcome `k` gives a p-value from 0 to 1. -/
def outcomeHasPValue (a : Answer) (k : MeasuredOutcomesOutcome) : Bool :=
  (a.measuredOutcomes.any fun o => (o.outcome == k) && entryHasPValue o)

/-- Rule 1: expects the session to be delivered by a nurse. -/
def nurseLedOk (a : Answer) : Bool :=
  a.deliveryPerson == DeliveryPerson.nurse

/-- Rule 2: expects a randomized controlled trial or a quasi-experimental study. -/
def designOk (a : Answer) : Bool :=
  (a.studyDesign == StudyDesign.randomizedControlledTrial) ||
  (a.studyDesign == StudyDesign.quasiExperimentalStudy)

/-- Rule 3: expects that a randomized trial does not report non-random assignment;
a missing allocation method is fine. -/
def randomizationConsistentOk (a : Answer) : Bool :=
  !((a.studyDesign == StudyDesign.randomizedControlledTrial) &&
    (a.allocationMethod == some AllocationMethod.nonRandomAssignment))

/-- the groups count as non-random: stated so, or quasi-experimental with no method given. -/
def groupsNonRandom (a : Answer) : Bool :=
  (a.allocationMethod == some AllocationMethod.nonRandomAssignment) ||
  ((a.studyDesign == StudyDesign.quasiExperimentalStudy) && a.allocationMethod.isNone)

/-- Rule 4: expects a stated baseline adjustment whenever the groups are non-random. -/
def nonRandomAdjustedOk (a : Answer) : Bool :=
  !(groupsNonRandom a) || (a.baselineAdjusted == some true)

/-- Rule 5: expects that alternation does not come with both baseline adjustment
and blinding known to be absent. -/
def alternationSafeguardOk (a : Answer) : Bool :=
  !((a.allocationMethod == some AllocationMethod.alternation) &&
    (a.baselineAdjusted == some false) &&
    (a.blindedAssessment == some false))

/-- Rule 6: expects 10 to 5000 women in each arm, checked separately. -/
def armSizesOk (a : Answer) : Bool :=
  within 10 5000 a.interventionParticipants &&
  within 10 5000 a.controlParticipants

/-- Rule 7: expects a session of 8 to 150 minutes. -/
def sessionLengthOk (a : Answer) : Bool :=
  within 8 150 a.sessionDurationMinutes

/-- Rule 8: expects survivor testimony or traditional practices to be known as included. -/
def culturalContentOk (a : Answer) : Bool :=
  (a.survivorTestimonyIncluded == some true) ||
  (a.traditionalPracticesIncluded == some true)

/-- Rule 9: expects hope, happiness and state anxiety each to have a usable number. -/
def mainOutcomesOk (a : Answer) : Bool :=
  outcomeAnswered a MeasuredOutcomesOutcome.hope &&
  outcomeAnswered a MeasuredOutcomesOutcome.happiness &&
  outcomeAnswered a MeasuredOutcomesOutcome.stateAnxiety

/-- Rule 10: expects blood pressure or pulse to have a usable number. -/
def vitalSignsOk (a : Answer) : Bool :=
  outcomeAnswered a MeasuredOutcomesOutcome.bloodPressure ||
  outcomeAnswered a MeasuredOutcomesOutcome.pulse

/-- Rule 11: expects an adjusted difference for at least two of the three main outcomes. -/
def differencesOk (a : Answer) : Bool :=
  decide (2 ≤ howMany [
    outcomeHasDifference a MeasuredOutcomesOutcome.hope,
    outcomeHasDifference a MeasuredOutcomesOutcome.happiness,
    outcomeHasDifference a MeasuredOutcomesOutcome.stateAnxiety])

/-- Rule 12: expects a p-value from 0 to 1 for at least two of the three main outcomes. -/
def pValuesOk (a : Answer) : Bool :=
  decide (2 ≤ howMany [
    outcomeHasPValue a MeasuredOutcomesOutcome.hope,
    outcomeHasPValue a MeasuredOutcomesOutcome.happiness,
    outcomeHasPValue a MeasuredOutcomesOutcome.stateAnxiety])

/-- the answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  nurseLedOk a &&
  designOk a &&
  randomizationConsistentOk a &&
  nonRandomAdjustedOk a &&
  alternationSafeguardOk a &&
  armSizesOk a &&
  sessionLengthOk a &&
  culturalContentOk a &&
  mainOutcomesOk a &&
  vitalSignsOk a &&
  differencesOk a &&
  pValuesOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (40 : Rat), «controlParticipants» := (40 : Rat), «sessionDurationMinutes» := (20 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (false), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (false), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((4 / 5 : Rat)), «pValue» := some ((23 / 50 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((11 / 10 : Rat)), «pValue» := some ((51 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-7 / 5 : Rat)), «pValue» := some ((12 / 25 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (55 : Rat), «controlParticipants» := (54 : Rat), «sessionDurationMinutes» := (10 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (false), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (false), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := none, «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-39 / 10 : Rat)), «pValue» := some ((17 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-13 / 5 : Rat)), «pValue» := some ((3 / 25 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (38 : Rat), «controlParticipants» := (38 : Rat), «sessionDurationMinutes» := (30 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((3 / 5 : Rat)), «pValue» := some ((29 / 50 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((3 / 10 : Rat)), «pValue» := some ((37 / 50 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-7 / 5 : Rat)), «pValue» := some ((41 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-4 / 5 : Rat)), «pValue» := some ((69 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((2 / 5 : Rat)), «pValue» := some ((41 / 50 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (45 : Rat), «controlParticipants» := (45 : Rat), «sessionDurationMinutes» := (45 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((21 / 5 : Rat)), «pValue» := some ((1 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((7 / 2 : Rat)), «pValue» := some ((7 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-61 / 10 : Rat)), «pValue» := some ((1 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-27 / 5 : Rat)), «pValue» := some ((4 / 125 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-19 / 5 : Rat)), «pValue» := some ((1 / 40 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (95 : Rat), «controlParticipants» := (97 : Rat), «sessionDurationMinutes» := (45 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«weeksAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-47 / 10 : Rat)), «pValue» := some ((3 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (35 : Rat), «controlParticipants» := (35 : Rat), «sessionDurationMinutes» := (25 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (false), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (false), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-53 / 10 : Rat)), «pValue» := some ((11 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-21 / 5 : Rat)), «pValue» := some ((6 / 125 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-23 / 5 : Rat)), «pValue» := some ((3 / 200 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (70 : Rat), «controlParticipants» := (68 : Rat), «sessionDurationMinutes» := (45 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«weeksAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((3 / 2 : Rat)), «pValue» := some ((3 / 25 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((13 / 5 : Rat)), «pValue» := some ((27 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-19 / 10 : Rat)), «pValue» := some ((9 / 50 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := none, «interventionParticipants» := (72 : Rat), «controlParticipants» := (71 : Rat), «sessionDurationMinutes» := (50 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := none, «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«weeksAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((14 / 5 : Rat)), «pValue» := some ((17 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((31 / 10 : Rat)), «pValue» := some ((41 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-26 / 5 : Rat)), «pValue» := some ((9 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((2 / 5 : Rat)), «pValue» := some ((99 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-9 / 5 : Rat)), «pValue» := some ((27 / 50 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (40 : Rat), «controlParticipants» := (40 : Rat), «sessionDurationMinutes» := (35 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := none, «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (false), «multipleOutcomeCorrection» := none, «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((37 / 10 : Rat)), «pValue» := some ((7 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-49 / 10 : Rat)), «pValue» := some ((1 / 250 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-21 / 10 : Rat)), «pValue» := some ((19 / 100 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (125 : Rat), «controlParticipants» := (124 : Rat), «sessionDurationMinutes» := (35 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«monthsAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((19 / 10 : Rat)), «pValue» := some ((4 / 125 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((3 / 5 : Rat)), «pValue» := some ((21 / 25 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-9 / 10 : Rat)), «pValue» := some ((39 / 50 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (46 : Rat), «controlParticipants» := (46 : Rat), «sessionDurationMinutes» := (40 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (58 : Rat), «controlParticipants» := (58 : Rat), «sessionDurationMinutes» := (30 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (false), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := none, «pValue» := none } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (40 : Rat), «controlParticipants» := (40 : Rat), «sessionDurationMinutes» := (240 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((24 / 5 : Rat)), «pValue» := some ((1 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((39 / 10 : Rat)), «pValue» := some ((1 / 250 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-13 / 2 : Rat)), «pValue» := some ((1 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«quasiExperimentalStudy», «allocationMethod» := some («AllocationMethod».«nonRandomAssignment»), «interventionParticipants» := (40 : Rat), «controlParticipants» := (40 : Rat), «sessionDurationMinutes» := (45 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (false), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((39 / 10 : Rat)), «pValue» := some ((3 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((14 / 5 : Rat)), «pValue» := some ((31 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-5 : Rat)), «pValue» := some ((3 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (64 : Rat), «controlParticipants» := (64 : Rat), «sessionDurationMinutes» := (30 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«attentionControl», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((17 / 10 : Rat)), «pValue» := some ((19 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((23 / 10 : Rat)), «pValue» := some ((7 / 25 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-24 / 5 : Rat)), «pValue» := some ((31 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«cohortStudy», «allocationMethod» := some («AllocationMethod».«nonRandomAssignment»), «interventionParticipants» := (86 : Rat), «controlParticipants» := (113 : Rat), «sessionDurationMinutes» := (25 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (false), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«weeksAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((21 / 10 : Rat)), «pValue» := some ((17 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-19 / 5 : Rat)), «pValue» := some ((11 / 500 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«quasiExperimentalStudy», «allocationMethod» := some («AllocationMethod».«alternation»), «interventionParticipants» := (50 : Rat), «controlParticipants» := (50 : Rat), «sessionDurationMinutes» := (30 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((16 / 5 : Rat)), «pValue» := some ((3 / 250 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((23 / 5 : Rat)), «pValue» := some ((3 / 125 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-59 / 10 : Rat)), «pValue» := some ((1 / 125 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-21 / 10 : Rat)), «pValue» := some ((63 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-37 / 10 : Rat)), «pValue» := some ((89 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«sealedEnvelopes»), «interventionParticipants» := (43 : Rat), «controlParticipants» := (39 : Rat), «sessionDurationMinutes» := (35 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (false), «controlCondition» := «ControlCondition».«waitlist», «blindedAssessment» := some (false), «followUpTiming» := «FollowUpTiming».«immediatelyAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (false), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((9 / 5 : Rat)), «pValue» := some ((9 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((-2 / 5 : Rat)), «pValue» := some ((71 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-16 / 5 : Rat)), «pValue» := some ((41 / 1000 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (38 : Rat), «controlParticipants» := (38 : Rat), «sessionDurationMinutes» := (360 : Rat), «deliveryPerson» := «DeliveryPerson».«nurse», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((24 / 5 : Rat)), «pValue» := some ((3 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((31 / 5 : Rat)), «pValue» := some ((9 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-83 / 10 : Rat)), «pValue» := some ((3 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-7 / 2 : Rat)), «pValue» := some ((41 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-21 / 5 : Rat)), «pValue» := some ((7 / 50 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer),
   ({ «studyDesign» := «StudyDesign».«randomizedControlledTrial», «allocationMethod» := some («AllocationMethod».«computerRandomization»), «interventionParticipants» := (75 : Rat), «controlParticipants» := (75 : Rat), «sessionDurationMinutes» := (40 : Rat), «deliveryPerson» := «DeliveryPerson».«psychologist», «survivorTestimonyIncluded» := some (true), «traditionalPracticesIncluded» := some (true), «controlCondition» := «ControlCondition».«usualCare», «blindedAssessment» := some (true), «followUpTiming» := «FollowUpTiming».«daysAfterSession», «baselineAdjusted» := some (true), «multipleOutcomeCorrection» := some (true), «measuredOutcomes» := [({ «outcome» := «MeasuredOutcomesOutcome».«hope», «adjustedDifference» := some ((17 / 5 : Rat)), «pValue» := some ((7 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«happiness», «adjustedDifference» := some ((19 / 5 : Rat)), «pValue» := some ((13 / 500 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«stateAnxiety», «adjustedDifference» := some ((-36 / 5 : Rat)), «pValue» := some ((1 / 1000 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«bloodPressure», «adjustedDifference» := some ((-17 / 10 : Rat)), «pValue» := some ((67 / 100 : Rat)) } : «MeasuredOutcomesItem»), ({ «outcome» := «MeasuredOutcomesOutcome».«pulse», «adjustedDifference» := some ((-12 / 5 : Rat)), «pValue» := some ((29 / 100 : Rat)) } : «MeasuredOutcomesItem»)] } : Answer)]

/-- Can a single, nurse-led culturally tailored support session improve hope, happiness, anxiety, or vital signs in women hospitalized with gynecological cancer? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can a single, nurse-led culturally tailored support session improve hope, happiness, anxiety, or vital signs in women hospitalized with gynecological cancer?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R40.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 7 := by decide +kernel

end Organum.Spec.Attempts.Together.R40
