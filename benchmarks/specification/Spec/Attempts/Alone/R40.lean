import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R40

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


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

/-- the outcome was compared between the arms: a difference or a p-value is given. -/
def hasResult (m : MeasuredOutcomesItem) : Bool :=
  (!(missing m.adjustedDifference)) || (!(missing m.pValue))

/-- some entry reports a readable result for this outcome. -/
def reportsOutcome (a : Answer) (o : MeasuredOutcomesOutcome) : Bool :=
  a.measuredOutcomes.any (fun m => (m.outcome == o) && (hasResult m))

/-- hope and happiness scales differ in range, so their bound is loose;
    anxiety, blood pressure and pulse cannot shift by more than about 60 between arms. -/
def possibleDifference (o : MeasuredOutcomesOutcome) (d : Rat) : Bool :=
  if (o == .hope) || (o == .happiness) then within (-100) 100 d else within (-60) 60 d

/-- the numbers of an entry are possible at all (sign and size do not matter otherwise). -/
def possibleNumbers (m : MeasuredOutcomesItem) : Bool :=
  (ifStated m.pValue (fun p => within 0 1 p)) &&
  (ifStated m.adjustedDifference (fun d => possibleDifference m.outcome d))

/-- a single-arm or cohort study cannot credit the session with a change;
    a quasi-experimental one is usable only if the arms are comparable, through
    baseline adjustment or a neutral way of forming the groups. -/
def designCanAnswer (a : Answer) : Bool :=
  (a.studyDesign == .randomizedControlledTrial) ||
  ((a.studyDesign == .quasiExperimentalStudy) &&
    ((a.baselineAdjusted == some true) ||
      (stated a.allocationMethod (fun m => !(m == .nonRandomAssignment)))))

/-- a trial called randomized whose women were not assigned at random contradicts itself. -/
def allocationFitsDesign (a : Answer) : Bool :=
  !((a.studyDesign == .randomizedControlledTrial) &&
    (a.allocationMethod == some .nonRandomAssignment))

/-- with fewer than about ten women in either arm nothing can be told from chance. -/
def armsLargeEnough (a : Answer) : Bool :=
  (decide (a.interventionParticipants ≥ 10)) && (decide (a.controlParticipants ≥ 10))

/-- a few minutes is only a chat; many hours is not feasible for ill inpatients or ward nurses. -/
def sessionFeasible (a : Answer) : Bool :=
  within 10 240 a.sessionDurationMinutes

/-- the question is about what a nurse can achieve. -/
def nurseLed (a : Answer) : Bool :=
  a.deliveryPerson == .nurse

/-- something visible must make the session culturally tailored, otherwise it is generic support
    or the reader cannot tell what was tested. -/
def culturalContent (a : Answer) : Bool :=
  (a.survivorTestimonyIncluded == some true) || (a.traditionalPracticesIncluded == some true)

/-- months later, treatment and discharge swamp the effect of one session. -/
def measuredInTime (a : Answer) : Bool :=
  !(a.followUpTiming == .monthsAfterSession)

/-- hope is named in the question. -/
def coversHope (a : Answer) : Bool := reportsOutcome a .hope

/-- happiness is named in the question. -/
def coversHappiness (a : Answer) : Bool := reportsOutcome a .happiness

/-- anxiety is named in the question. -/
def coversAnxiety (a : Answer) : Bool := reportsOutcome a .stateAnxiety

/-- vital signs are named in the question; one of the two is enough. -/
def coversVitalSign (a : Answer) : Bool :=
  (reportsOutcome a .bloodPressure) || (reportsOutcome a .pulse)

/-- impossible p-values or differences make the report unusable. -/
def numbersPossible (a : Answer) : Bool :=
  a.measuredOutcomes.all possibleNumbers

/-- missing facts about what the session was and how the trial was done. -/
def missingFacts (a : Answer) : Nat :=
  howMany [
    missing a.allocationMethod,
    missing a.survivorTestimonyIncluded,
    missing a.traditionalPracticesIncluded,
    missing a.blindedAssessment,
    missing a.baselineAdjusted,
    missing a.multipleOutcomeCorrection
  ]

/-- weaknesses that are each forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- very small arms
    ((decide (a.interventionParticipants < 16)) || (decide (a.controlParticipants < 16)), 1),
    -- predictable or non-random allocation
    ((a.allocationMethod == some .alternation) ||
      (a.allocationMethod == some .nonRandomAssignment), 1),
    -- baseline differences ignored
    ((a.baselineAdjusted == some false), 1),
    -- vital signs and state anxiety mean less after weeks
    ((a.followUpTiming == .weeksAfterSession), 1),
    -- session very short or very long
    ((decide (a.sessionDurationMinutes ≤ 15)) || (decide (a.sessionDurationMinutes > 150)), 1),
    -- the size of every effect, or its certainty, is unknown throughout
    ((a.measuredOutcomes.all (fun m => missing m.adjustedDifference)) ||
      (a.measuredOutcomes.all (fun m => missing m.pValue)), 2)
  ]

def accepts (a : Answer) : Bool :=
  (designCanAnswer a) &&
  (allocationFitsDesign a) &&
  (armsLargeEnough a) &&
  (sessionFeasible a) &&
  (nurseLed a) &&
  (culturalContent a) &&
  (measuredInTime a) &&
  (coversHope a) &&
  (coversHappiness a) &&
  (coversAnxiety a) &&
  (coversVitalSign a) &&
  (numbersPossible a) &&
  (decide (missingFacts a < 4)) &&
  (decide (weaknesses a < 4))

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
  ⟨"Can a single, nurse-led culturally tailored support session improve hope, happiness, anxiety, or vital signs in women hospitalized with gynecological cancer?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R40.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 7 := by decide +kernel

end Organum.Spec.Attempts.Alone.R40
