import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R20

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


/-- primary setting where the program operates -/
inductive «DeliverySetting» where
  /-- primary care clinic -/
  | «primaryCareClinic»
  /-- community health center -/
  | «communityHealthCenter»
  /-- mobile unit -/
  | «mobileUnit»
  /-- hospital outpatient -/
  | «hospitalOutpatient»
  /-- mixed settings -/
  | «mixedSettings»
  deriving DecidableEq, Repr

/-- main barrier to timely screening targeted by the plan -/
inductive «PrimaryBarrierAddressed» where
  /-- lack of awareness -/
  | «lackOfAwareness»
  /-- fear of procedures -/
  | «fearOfProcedures»
  /-- socio-psychological obstacles -/
  | «socioPsychologicalObstacles»
  /-- limited healthcare access -/
  | «limitedHealthcareAccess»
  deriving DecidableEq, Repr

/-- main channel used to send screening invitations -/
inductive «InvitationChannel» where
  /-- phone call -/
  | «phoneCall»
  /-- text message -/
  | «textMessage»
  /-- mail -/
  | «mail»
  /-- email -/
  | «email»
  /-- in-person -/
  | «inPerson»
  deriving DecidableEq, Repr

/-- performance indicator being tracked -/
inductive «EvaluationMetricsIndicator» where
  /-- screening coverage -/
  | «screeningCoverage»
  /-- HPV vaccination rate -/
  | «hpvVaccinationRate»
  /-- follow-up completion -/
  | «followUpCompletion»
  /-- no-show rate -/
  | «noShowRate»
  deriving DecidableEq, Repr

/-- one of: performance indicators tracked to assess the program -/
structure «EvaluationMetricsItem» where
  /-- performance indicator being tracked -/
  «indicator» : «EvaluationMetricsIndicator»
  /-- interval between measurements in months -/
  «measurementIntervalMonths» : Option (Rat)
  /-- target value for the indicator in percent -/
  «targetPercent» : Rat
  deriving DecidableEq, Repr

/-- A concrete plan for a nursing-led cervical cancer prevention program, detailing its target group, core nursing activities, addressed barriers, and performance indicators. -/
structure Answer where
  /-- minimum age of the eligible target population in years -/
  «targetPopulationMinAge» : Rat
  /-- maximum age of the eligible target population in years -/
  «targetPopulationMaxAge» : Rat
  /-- primary setting where the program operates -/
  «deliverySetting» : «DeliverySetting»
  /-- whether nurses conduct one-on-one counseling sessions -/
  «includesIndividualCounseling» : Bool
  /-- whether nurses run community outreach activities -/
  «includesCommunityOutreach» : Bool
  /-- whether the program sends scheduled invitations for screening -/
  «includesScreeningInvitations» : Bool
  /-- whether nurses track patients through follow-up care after screening -/
  «includesFollowUpMonitoring» : Bool
  /-- whether nurses provide education specifically about human papillomavirus (HPV) -/
  «includesHpvEducation» : Bool
  /-- whether nurses actively promote HPV vaccination -/
  «includesHpvVaccinationPromotion» : Bool
  /-- main barrier to timely screening targeted by the plan -/
  «primaryBarrierAddressed» : «PrimaryBarrierAddressed»
  /-- main channel used to send screening invitations -/
  «invitationChannel» : Option («InvitationChannel»)
  /-- hours of specialized training provided to participating nurses -/
  «nurseTrainingHours» : Option (Rat)
  /-- planned duration of the program in months -/
  «programDurationMonths» : Option (Rat)
  /-- starting screening coverage rate before the program begins in percent -/
  «baselineScreeningRatePercent» : Option (Rat)
  /-- performance indicators tracked to assess the program -/
  «evaluationMetrics» : List «EvaluationMetricsItem»
  deriving DecidableEq, Repr

/-- the entries that track screening coverage -/
def coverageItems (a : Answer) : List EvaluationMetricsItem :=
  a.evaluationMetrics.filter (fun e => e.indicator == .screeningCoverage)

/-- how many of the six nursing activities are part of the plan -/
def activityCount (a : Answer) : Nat :=
  howMany [
    a.includesIndividualCounseling,
    a.includesCommunityOutreach,
    a.includesScreeningInvitations,
    a.includesFollowUpMonitoring,
    a.includesHpvEducation,
    a.includesHpvVaccinationPromotion]

/-- The age range must cover women who are due for screening. A range that ends in youth,
starts after most of the relevant ages, or is only a few years wide is another program. -/
def agesFitScreening (a : Answer) : Bool :=
  (within 9 45 a.targetPopulationMinAge) &&
  (within 35 90 a.targetPopulationMaxAge) &&
  (decide (a.targetPopulationMaxAge - a.targetPopulationMinAge ≥ 10))

/-- Without invitations and without outreach only women who already attend are reached,
so rates cannot rise. -/
def bringsWomenIn (a : Answer) : Bool :=
  a.includesScreeningInvitations || a.includesCommunityOutreach

/-- The request names prevention as well as screening: some HPV work is needed. -/
def coversPrevention (a : Answer) : Bool :=
  a.includesHpvEducation || a.includesHpvVaccinationPromotion

/-- Somebody has to look after women once they are screened, either as an activity
or at least as a tracked indicator. Otherwise screening prevents little. -/
def looksAfterResults (a : Answer) : Bool :=
  a.includesFollowUpMonitoring ||
  (a.evaluationMetrics.any (fun e => e.indicator == .followUpCompletion))

/-- One or two activities are not a program. -/
def enoughActivities (a : Answer) : Bool :=
  decide (activityCount a ≥ 3)

/-- Raising the screening rate is the stated aim, so it must be tracked. -/
def tracksCoverage (a : Answer) : Bool :=
  decide ((coverageItems a).length ≥ 1)

/-- The coverage target must be a real aim: possible, not trivial, above the starting rate,
and not a leap that no program achieves. -/
def coverageTargetUsable (a : Answer) : Bool :=
  (coverageItems a).any (fun e =>
    (within 10 100 e.targetPercent) &&
    (ifStated a.baselineScreeningRatePercent (fun b =>
      (decide (e.targetPercent - b ≥ 1)) && (decide (e.targetPercent - b ≤ 60)))))

/-- Coverage must be measured while the program runs, and not only after many years. -/
def coverageMeasuredInTime (a : Answer) : Bool :=
  (coverageItems a).any (fun e =>
    ifStated e.measurementIntervalMonths (fun m =>
      (decide (m > 0)) && (decide (m ≤ 36)) &&
      (ifStated a.programDurationMonths (fun d => decide (m ≤ d)))))

/-- A side target that aims for failure destroys trust in the whole plan. -/
def sideTargetsNotAbsurd (a : Answer) : Bool :=
  a.evaluationMetrics.all (fun e =>
    ((!(e.indicator == .noShowRate)) || (decide (e.targetPercent ≤ 40))) &&
    ((!(e.indicator == .hpvVaccinationRate)) || (decide (e.targetPercent ≥ 5))) &&
    ((!(e.indicator == .followUpCompletion)) || (decide (e.targetPercent ≥ 40))))

/-- Less than an hour prepares nobody; more than about ten full-time weeks
cannot be released by a clinic. -/
def trainingFeasible (a : Answer) : Bool :=
  ifStated a.nurseTrainingHours (fun h => within 1 400 h)

/-- Too short to invite, screen and follow up, or so long that it is no plan any more. -/
def durationFeasible (a : Answer) : Bool :=
  ifStated a.programDurationMonths (fun d => within (5/2 : Rat) 120 d)

/-- A starting rate of zero is no measured rate; above 90 percent there is nothing to boost. -/
def baselineLeavesRoom (a : Answer) : Bool :=
  ifStated a.baselineScreeningRatePercent (fun b =>
    (decide (b > 0)) && (decide (b ≤ 90)))

/-- The practical details that make the plan more than a generic list:
one to three gaps are forgiven, four are not. -/
def enoughDetail (a : Answer) : Bool :=
  decide (howMany [
    a.includesScreeningInvitations && (missing a.invitationChannel),
    missing a.nurseTrainingHours,
    missing a.programDurationMonths,
    missing a.baselineScreeningRatePercent,
    (coverageItems a).all (fun e => missing e.measurementIntervalMonths)] ≤ 3)

/-- some activity or setting answers the barrier that the plan names -/
def barrierIsMet (a : Answer) : Bool :=
  if a.primaryBarrierAddressed == .limitedHealthcareAccess then
    a.includesCommunityOutreach ||
    (a.deliverySetting == .mobileUnit) ||
    (a.deliverySetting == .communityHealthCenter) ||
    (a.deliverySetting == .mixedSettings)
  else
    a.includesIndividualCounseling || a.includesHpvEducation || a.includesCommunityOutreach

/-- the gain in coverage is hardly worth it or hard to believe -/
def gainDoubtful (a : Answer) : Bool :=
  stated a.baselineScreeningRatePercent (fun b =>
    !((coverageItems a).any (fun e => within 3 50 (e.targetPercent - b))))

/-- Weaknesses that are forgiven alone and refused only when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- only half of the usual nursing activities, or follow-up is counted but nobody does it
    ((decide (activityCount a ≤ 3)) || (!(a.includesFollowUpMonitoring)), 2),
    -- a very short run
    (stated a.programDurationMonths (fun d => decide (d < 6)), 1),
    -- thin or very heavy training
    (stated a.nurseTrainingHours (fun h => (decide (h < 4)) || (decide (h > 200))), 1),
    -- the named barrier has no matching activity
    (!(barrierIsMet a), 1),
    -- the gain is tiny or hard to believe
    (gainDoubtful a, 1),
    -- girls included without vaccination, or a good part of the screening ages left out
    (((decide (a.targetPopulationMinAge < 18)) && (!(a.includesHpvVaccinationPromotion))) ||
      (decide (a.targetPopulationMinAge > 40)) ||
      (decide (a.targetPopulationMaxAge < 40)), 1)] ≥ 4)

def accepts (a : Answer) : Bool :=
  (agesFitScreening a) &&
  (bringsWomenIn a) &&
  (coversPrevention a) &&
  (looksAfterResults a) &&
  (enoughActivities a) &&
  (tracksCoverage a) &&
  (coverageTargetUsable a) &&
  (coverageMeasuredInTime a) &&
  (sideTargetsNotAbsurd a) &&
  (trainingFeasible a) &&
  (durationFeasible a) &&
  (baselineLeavesRoom a) &&
  (enoughDetail a) &&
  (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «targetPopulationMinAge» := (25 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«socioPsychologicalObstacles», «invitationChannel» := some («InvitationChannel».«textMessage»), «nurseTrainingHours» := some ((24 : Rat)), «programDurationMonths» := some ((18 : Rat)), «baselineScreeningRatePercent» := some ((48 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (70 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (85 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«hospitalOutpatient», «includesIndividualCounseling» := true, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«limitedHealthcareAccess», «invitationChannel» := some («InvitationChannel».«phoneCall»), «nurseTrainingHours» := some ((14 : Rat)), «programDurationMonths» := some ((24 : Rat)), «baselineScreeningRatePercent» := some ((51 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (75 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«noShowRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (10 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := none, «targetPercent» := (88 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (50 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := true, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := some («InvitationChannel».«mail»), «nurseTrainingHours» := some ((6 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((73 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (82 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (94 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (25 : Rat), «targetPopulationMaxAge» := (45 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«fearOfProcedures», «invitationChannel» := none, «nurseTrainingHours» := some ((18 : Rat)), «programDurationMonths» := some ((6 : Rat)), «baselineScreeningRatePercent» := some ((41 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((2 : Rat)), «targetPercent» := (52 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((2 : Rat)), «targetPercent» := (88 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (30 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«mobileUnit», «includesIndividualCounseling» := false, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«limitedHealthcareAccess», «invitationChannel» := some («InvitationChannel».«mail»), «nurseTrainingHours» := some ((12 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((35 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((4 : Rat)), «targetPercent» := (58 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((4 : Rat)), «targetPercent» := (80 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (35 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«hospitalOutpatient», «includesIndividualCounseling» := true, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«fearOfProcedures», «invitationChannel» := some («InvitationChannel».«phoneCall»), «nurseTrainingHours» := some ((12 : Rat)), «programDurationMonths» := some ((9 : Rat)), «baselineScreeningRatePercent» := some ((57 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (72 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«noShowRate», «measurementIntervalMonths» := some ((1 : Rat)), «targetPercent» := (8 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (95 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (29 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«socioPsychologicalObstacles», «invitationChannel» := some («InvitationChannel».«textMessage»), «nurseTrainingHours» := some ((20 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((36 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (60 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (75 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (90 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (50 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := false, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := some («InvitationChannel».«inPerson»), «nurseTrainingHours» := some ((10 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((42 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (65 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (60 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (30 : Rat), «targetPopulationMaxAge» := (60 : Rat), «deliverySetting» := «DeliverySetting».«mixedSettings», «includesIndividualCounseling» := false, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := some («InvitationChannel».«email»), «nurseTrainingHours» := some ((8 : Rat)), «programDurationMonths» := none, «baselineScreeningRatePercent» := some ((67 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((12 : Rat)), «targetPercent» := (80 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((12 : Rat)), «targetPercent» := (70 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (88 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«hospitalOutpatient», «includesIndividualCounseling» := true, «includesCommunityOutreach» := false, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«fearOfProcedures», «invitationChannel» := none, «nurseTrainingHours» := some ((20 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((55 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (72 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (92 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«noShowRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (12 : Rat) } : «EvaluationMetricsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «targetPopulationMinAge» := (55 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := some («InvitationChannel».«mail»), «nurseTrainingHours» := some ((14 : Rat)), «programDurationMonths» := some ((24 : Rat)), «baselineScreeningRatePercent» := some ((49 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (70 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (90 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := false, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := false, «includesHpvEducation» := false, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«limitedHealthcareAccess», «invitationChannel» := some («InvitationChannel».«mail»), «nurseTrainingHours» := some ((2 : Rat)), «programDurationMonths» := some ((24 : Rat)), «baselineScreeningRatePercent» := some ((59 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((12 : Rat)), «targetPercent» := (70 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (18 : Rat), «targetPopulationMaxAge» := (26 : Rat), «deliverySetting» := «DeliverySetting».«mixedSettings», «includesIndividualCounseling» := false, «includesCommunityOutreach» := false, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := false, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«socioPsychologicalObstacles», «invitationChannel» := none, «nurseTrainingHours» := some ((10 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := none, «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (70 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«hospitalOutpatient», «includesIndividualCounseling» := false, «includesCommunityOutreach» := false, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := false, «includesHpvEducation» := false, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := none, «nurseTrainingHours» := some ((4 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((58 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (65 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (21 : Rat), «targetPopulationMaxAge» := (26 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := false, «includesCommunityOutreach» := true, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := false, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := none, «nurseTrainingHours» := some ((8 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := none, «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (85 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (9 : Rat), «targetPopulationMaxAge» := (14 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := some («InvitationChannel».«mail»), «nurseTrainingHours» := some ((16 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((0 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (60 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (85 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«followUpCompletion», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (90 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (9 : Rat), «targetPopulationMaxAge» := (14 : Rat), «deliverySetting» := «DeliverySetting».«communityHealthCenter», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := false, «includesFollowUpMonitoring» := false, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«lackOfAwareness», «invitationChannel» := none, «nurseTrainingHours» := some ((8 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((0 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«hpvVaccinationRate», «measurementIntervalMonths» := some ((6 : Rat)), «targetPercent» := (75 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (25 : Rat), «targetPopulationMaxAge» := (60 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := false, «includesCommunityOutreach» := false, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := false, «includesHpvEducation» := false, «includesHpvVaccinationPromotion» := false, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«fearOfProcedures», «invitationChannel» := some («InvitationChannel».«email»), «nurseTrainingHours» := some ((0 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((42 : Rat)), «evaluationMetrics» := [({ «indicator» := «EvaluationMetricsIndicator».«screeningCoverage», «measurementIntervalMonths» := some ((3 : Rat)), «targetPercent» := (65 : Rat) } : «EvaluationMetricsItem»), ({ «indicator» := «EvaluationMetricsIndicator».«noShowRate», «measurementIntervalMonths» := some ((1 : Rat)), «targetPercent» := (10 : Rat) } : «EvaluationMetricsItem»)] } : Answer),
   ({ «targetPopulationMinAge» := (25 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«limitedHealthcareAccess», «invitationChannel» := some («InvitationChannel».«phoneCall»), «nurseTrainingHours» := some ((16 : Rat)), «programDurationMonths» := some ((12 : Rat)), «baselineScreeningRatePercent» := some ((44 : Rat)), «evaluationMetrics» := [] } : Answer),
   ({ «targetPopulationMinAge» := (25 : Rat), «targetPopulationMaxAge» := (65 : Rat), «deliverySetting» := «DeliverySetting».«primaryCareClinic», «includesIndividualCounseling» := true, «includesCommunityOutreach» := true, «includesScreeningInvitations» := true, «includesFollowUpMonitoring» := true, «includesHpvEducation» := true, «includesHpvVaccinationPromotion» := true, «primaryBarrierAddressed» := «PrimaryBarrierAddressed».«fearOfProcedures», «invitationChannel» := some («InvitationChannel».«textMessage»), «nurseTrainingHours» := some ((16 : Rat)), «programDurationMonths» := some ((18 : Rat)), «baselineScreeningRatePercent» := some ((54 : Rat)), «evaluationMetrics» := [] } : Answer)]

/-- How can I structure a nurse-led program to boost cervical cancer prevention and screening rates? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I structure a nurse-led program to boost cervical cancer prevention and screening rates?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R20.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Alone.R20
