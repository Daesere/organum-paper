import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R20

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

/-- the entry measures screening coverage. -/
def isCoverageMetric (m : EvaluationMetricsItem) : Bool :=
  m.indicator == EvaluationMetricsIndicator.screeningCoverage

/-- Rule 1: abnormal results are followed up. -/
def followUpOk (a : Answer) : Bool :=
  a.includesFollowUpMonitoring

/-- Rule 2: at least one metric is screening coverage. -/
def coverageMeasuredOk (a : Answer) : Bool :=
  a.evaluationMetrics.any fun m => isCoverageMetric m

/-- Rule 3: invitations or community outreach. -/
def reachOk (a : Answer) : Bool :=
  a.includesScreeningInvitations || a.includesCommunityOutreach

/-- Rule 4: HPV education or HPV vaccination promotion. -/
def hpvContentOk (a : Answer) : Bool :=
  a.includesHpvEducation || a.includesHpvVaccinationPromotion

/-- Rule 5, lower limit: minimum age from 9 with vaccination promotion, from 18 without. -/
def minAgeFloorOk (a : Answer) : Bool :=
  match a.includesHpvVaccinationPromotion with
  | true => decide (9 ≤ a.targetPopulationMinAge)
  | false => decide (18 ≤ a.targetPopulationMinAge)

/-- Rule 5: maximum age 45 to 80, minimum age at most 40 and not below its lower limit. -/
def agesOk (a : Answer) : Bool :=
  within 45 80 a.targetPopulationMaxAge
    && decide (a.targetPopulationMinAge ≤ 40)
    && minAgeFloorOk a

/-- Rule 6, one entry: the target is within the range for its indicator. -/
def metricTargetOk (m : EvaluationMetricsItem) : Bool :=
  match m.indicator with
  | EvaluationMetricsIndicator.screeningCoverage => within 10 95 m.targetPercent
  | EvaluationMetricsIndicator.hpvVaccinationRate => within 10 100 m.targetPercent
  | EvaluationMetricsIndicator.followUpCompletion => within 50 100 m.targetPercent
  | EvaluationMetricsIndicator.noShowRate => within 0 40 m.targetPercent

/-- Rule 6: every entry has a sensible target. -/
def targetsOk (a : Answer) : Bool :=
  a.evaluationMetrics.all fun m => metricTargetOk m

/-- Rule 7: with a known baseline, every coverage target is at least 2 points above it. -/
def realBoostOk (a : Answer) : Bool :=
  missingOr a.baselineScreeningRatePercent fun b =>
    a.evaluationMetrics.all fun m =>
      (!(isCoverageMetric m)) || decide (b + 2 ≤ m.targetPercent)

/-- Rule 8: with a known baseline and a known duration of at most 12 months,
every coverage target is at most 35 points above the baseline. -/
def believableBoostOk (a : Answer) : Bool :=
  missingOr a.baselineScreeningRatePercent fun b =>
    missingOr a.programDurationMonths fun d =>
      (!(decide (d ≤ 12))) ||
        (a.evaluationMetrics.all fun m =>
          (!(isCoverageMetric m)) || decide (m.targetPercent ≤ b + 35))

/-- Rule 9: the activities fit the stated barrier. -/
def barrierOk (a : Answer) : Bool :=
  match a.primaryBarrierAddressed with
  | PrimaryBarrierAddressed.lackOfAwareness =>
      a.includesIndividualCounseling || a.includesCommunityOutreach || a.includesHpvEducation
  | PrimaryBarrierAddressed.fearOfProcedures =>
      a.includesIndividualCounseling || a.includesCommunityOutreach
  | PrimaryBarrierAddressed.socioPsychologicalObstacles =>
      a.includesIndividualCounseling || a.includesCommunityOutreach
  | PrimaryBarrierAddressed.limitedHealthcareAccess =>
      a.includesCommunityOutreach || (!(a.deliverySetting == DeliverySetting.hospitalOutpatient))

/-- Rule 10: the duration, if given, is 2 to 120 months. -/
def durationOk (a : Answer) : Bool :=
  missingOr a.programDurationMonths fun d => within 2 120 d

/-- Rule 11, one entry: the interval is missing, or it is above 0, at most 24
and no longer than the program when the duration is given. -/
def intervalOk (a : Answer) (m : EvaluationMetricsItem) : Bool :=
  missingOr m.measurementIntervalMonths fun i =>
    decide (0 < i)
      && decide (i ≤ 24)
      && (missingOr a.programDurationMonths fun d => decide (i ≤ d))

/-- Rule 11: at least one coverage entry is measured in time. -/
def measuredInTimeOk (a : Answer) : Bool :=
  a.evaluationMetrics.any fun m => isCoverageMetric m && intervalOk a m

/-- Rule 12: the training hours, if given, are 1 to 200. -/
def trainingOk (a : Answer) : Bool :=
  missingOr a.nurseTrainingHours fun h => within 1 200 h

/-- the answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  followUpOk a
    && coverageMeasuredOk a
    && reachOk a
    && hpvContentOk a
    && agesOk a
    && targetsOk a
    && realBoostOk a
    && believableBoostOk a
    && barrierOk a
    && durationOk a
    && measuredInTimeOk a
    && trainingOk a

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
  ⟨"How can I structure a nurse-led program to boost cervical cancer prevention and screening rates?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R20.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 5 := by decide +kernel

end Organum.Spec.Attempts.Together.R20
