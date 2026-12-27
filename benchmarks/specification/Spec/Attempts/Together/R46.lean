import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R46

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


/-- source of health disruption data used in the model -/
inductive «HealthDataSource» where
  /-- national COVID-19 reports -/
  | «nationalCovid19Reports»
  /-- hospitalization records -/
  | «hospitalizationRecords»
  /-- excess mortality data -/
  | «excessMortalityData»
  /-- survey data -/
  | «surveyData»
  deriving DecidableEq, Repr

/-- source of government policy indicators used to define phases -/
inductive «PolicyDataSource» where
  /-- Oxford policy indicators -/
  | «oxfordPolicyIndicators»
  /-- national legislation logs -/
  | «nationalLegislationLogs»
  /-- executive order counts -/
  | «executiveOrderCounts»
  /-- mobility indices -/
  | «mobilityIndices»
  deriving DecidableEq, Repr

/-- policy phase label -/
inductive «PhaseEstimatesPhaseName» where
  /-- before policy escalation -/
  | «beforePolicyEscalation»
  /-- during intervention -/
  | «duringIntervention»
  /-- during adaptation -/
  | «duringAdaptation»
  deriving DecidableEq, Repr

/-- one of: estimated baseline dynamic model slopes for each policy phase -/
structure «PhaseEstimatesItem» where
  /-- policy phase label -/
  «phaseName» : «PhaseEstimatesPhaseName»
  /-- estimated case-based return slope in the phase -/
  «returnSlope» : Rat
  deriving DecidableEq, Repr

/-- A completed empirical study estimating how stock returns and absolute returns relate to COVID-19 cases across government policy phases using firm-day panel data. -/
structure Answer where
  /-- number of listed firms included in the sample -/
  «numFirms» : Rat
  /-- total number of firm-day observations in the estimation sample -/
  «numObservations» : Rat
  /-- calendar year used to measure pre-disruption firm characteristics -/
  «baselineYear» : Option (Rat)
  /-- whether publicly accessible stock prices were used -/
  «usesPublicPrices» : Bool
  /-- source of health disruption data used in the model -/
  «healthDataSource» : «HealthDataSource»
  /-- source of government policy indicators used to define phases -/
  «policyDataSource» : «PolicyDataSource»
  /-- estimated baseline dynamic model slopes for each policy phase -/
  «phaseEstimates» : List «PhaseEstimatesItem»
  /-- p-value from testing equality of case-based return slopes across policy phases -/
  «returnEqualityPValue» : Rat
  /-- p-value from testing equality of absolute return slopes across policy phases -/
  «absReturnEqualityPValue» : Option (Rat)
  /-- p-value for the return-phase equality test with calendar-date fixed effects included -/
  «dateFixedEffectsPValue» : Option (Rat)
  /-- whether the analysis tests joint moderation by pre-disruption return stasis -/
  «testsPreDisruptionModeration» : Bool
  /-- whether pre-disruption return stasis jointly moderates the return association -/
  «preDisruptionModerationFound» : Option (Bool)
  /-- whether exploratory sector differences are examined -/
  «exploresSectorDifferences» : Option (Bool)
  /-- whether absorptive capacity, learning, or policy credibility are directly measured -/
  «measuresInternalCapabilities» : Option (Bool)
  deriving DecidableEq, Repr

/-- expects at least one entry for the given phase -/
def hasPhase (a : Answer) (p : PhaseEstimatesPhaseName) : Bool :=
  a.phaseEstimates.any fun x => x.phaseName == p

/-- rule 1: expects all three policy phases to be present -/
def allPhasesPresent (a : Answer) : Bool :=
  hasPhase a PhaseEstimatesPhaseName.beforePolicyEscalation
    && hasPhase a PhaseEstimatesPhaseName.duringIntervention
    && hasPhase a PhaseEstimatesPhaseName.duringAdaptation

/-- rule 2: expects any two entries for the same phase to have the same slope -/
def oneSlopePerPhase (a : Answer) : Bool :=
  a.phaseEstimates.all fun x =>
    a.phaseEstimates.all fun y =>
      (!(decide (x.phaseName = y.phaseName))) || decide (x.returnSlope = y.returnSlope)

/-- rule 3: expects the health measure to be national COVID-19 case reports -/
def healthIsCaseCounts (a : Answer) : Bool :=
  a.healthDataSource == HealthDataSource.nationalCovid19Reports

/-- rule 4: expects the phases to come from a record of government action -/
def policyIsGovernmentAction (a : Answer) : Bool :=
  a.policyDataSource == PolicyDataSource.oxfordPolicyIndicators
    || a.policyDataSource == PolicyDataSource.nationalLegislationLogs
    || a.policyDataSource == PolicyDataSource.executiveOrderCounts

/-- rule 5: expects from 15 to 70,000 firms, both ends included -/
def firmCountPlausible (a : Answer) : Bool :=
  within 15 70000 a.numFirms

/-- rule 6: expects at least 1,000 observations in total -/
def enoughObservations (a : Answer) : Bool :=
  decide ((1000 : Rat) ≤ a.numObservations)

/-- rule 7: expects at least 50 observations per firm -/
def enoughDaysPerFirm (a : Answer) : Bool :=
  decide ((50 : Rat) * a.numFirms ≤ a.numObservations)

/-- rule 8: expects at most 2,000 observations per firm -/
def notTooManyDaysPerFirm (a : Answer) : Bool :=
  decide (a.numObservations ≤ (2000 : Rat) * a.numFirms)

/-- rule 9: expects the baseline year, if given, to be from 2010 to 2019 -/
def baselineBeforeDisruption (a : Answer) : Bool :=
  missingOr a.baselineYear (fun y => within 2010 2019 y)

/-- rule 10: expects every p-value that is given to be from 0 to 1 -/
def pValuesPossible (a : Answer) : Bool :=
  within 0 1 a.returnEqualityPValue
    && missingOr a.absReturnEqualityPValue (fun p => within 0 1 p)
    && missingOr a.dateFixedEffectsPValue (fun p => within 0 1 p)

/-- expects all ten rules to be met -/
def accepts (a : Answer) : Bool :=
  allPhasesPresent a
    && oneSlopePerPhase a
    && healthIsCaseCounts a
    && policyIsGovernmentAction a
    && firmCountPlausible a
    && enoughObservations a
    && enoughDaysPerFirm a
    && notTooManyDaysPerFirm a
    && baselineBeforeDisruption a
    && pValuesPossible a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «numFirms» := (960 : Rat), «numObservations» := (432000 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-9 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-79 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (3 / 1250 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (3 / 250 : Rat), «absReturnEqualityPValue» := some ((39 / 100 : Rat)), «dateFixedEffectsPValue» := some ((7 / 250 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := none } : Answer),
   ({ «numFirms» := (3400 : Rat), «numObservations» := (1700000 : Rat), «baselineYear» := some ((2018 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-1 / 1250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-43 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-11 / 10000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (1 / 500 : Rat), «absReturnEqualityPValue» := some ((1 / 2000 : Rat)), «dateFixedEffectsPValue» := some ((3 / 500 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (true) } : Answer),
   ({ «numFirms» := (3172 : Rat), «numObservations» := (1085629 : Rat), «baselineYear» := some ((2018 : Rat)), «usesPublicPrices» := false, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-29 / 250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (9 / 500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (37 / 1000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (1 / 5000 : Rat), «absReturnEqualityPValue» := some ((1 / 1250 : Rat)), «dateFixedEffectsPValue» := some ((1 / 250 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (true) } : Answer),
   ({ «numFirms» := (540 : Rat), «numObservations» := (334800 : Rat), «baselineYear» := some ((2017 : Rat)), «usesPublicPrices» := false, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-3 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-19 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-1 / 400 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (29 / 500 : Rat), «absReturnEqualityPValue» := some ((11 / 250 : Rat)), «dateFixedEffectsPValue» := some ((14 / 125 : Rat)), «testsPreDisruptionModeration» := false, «preDisruptionModerationFound» := none, «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (1248 : Rat), «numObservations» := (286412 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-21 / 250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-31 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-3 / 500 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (3 / 1000 : Rat), «absReturnEqualityPValue» := some ((3 / 250 : Rat)), «dateFixedEffectsPValue» := some ((21 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (105 : Rat), «numObservations» := (36291 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«nationalLegislationLogs», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-1 / 500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (1 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (3 / 1000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (381 / 500 : Rat), «absReturnEqualityPValue» := some ((593 / 1000 : Rat)), «dateFixedEffectsPValue» := none, «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (5426 : Rat), «numObservations» := (2387914 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := false, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-91 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-17 / 2500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-2 / 625 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (7 / 500 : Rat), «absReturnEqualityPValue» := some ((23 / 500 : Rat)), «dateFixedEffectsPValue» := some ((267 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (386 : Rat), «numObservations» := (72153 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«nationalLegislationLogs», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-27 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-3 / 125 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-29 / 1000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (873 / 1000 : Rat), «absReturnEqualityPValue» := some ((641 / 1000 : Rat)), «dateFixedEffectsPValue» := none, «testsPreDisruptionModeration» := false, «preDisruptionModerationFound» := none, «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (840 : Rat), «numObservations» := (243600 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-3 / 2000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-21 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-9 / 5000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (31 / 50 : Rat), «absReturnEqualityPValue» := some ((12 / 25 : Rat)), «dateFixedEffectsPValue» := some ((37 / 50 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (2100 : Rat), «numObservations» := (882000 : Rat), «baselineYear» := some ((2018 : Rat)), «usesPublicPrices» := false, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (1 / 2000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-31 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-19 / 10000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (11 / 1000 : Rat), «absReturnEqualityPValue» := some ((3 / 1000 : Rat)), «dateFixedEffectsPValue» := some ((29 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «numFirms» := (826 : Rat), «numObservations» := (165284 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«executiveOrderCounts», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-19 / 250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-19 / 1000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (9 / 1000 : Rat), «absReturnEqualityPValue» := some ((3 / 125 : Rat)), «dateFixedEffectsPValue» := some ((31 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (900 : Rat), «numObservations» := (315000 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«hospitalizationRecords», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-17 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-73 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-29 / 10000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (9 / 1000 : Rat), «absReturnEqualityPValue» := some ((1 / 250 : Rat)), «dateFixedEffectsPValue» := some ((1 / 40 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (614 : Rat), «numObservations» := (143792 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-63 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-7 / 250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-1 / 250 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (17 / 1000 : Rat), «absReturnEqualityPValue» := none, «dateFixedEffectsPValue» := some ((39 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (true) } : Answer),
   ({ «numFirms» := (1 : Rat), «numObservations» := (384 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«nationalLegislationLogs», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-147 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-29 / 500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (3 / 250 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (8 / 125 : Rat), «absReturnEqualityPValue» := some ((21 / 500 : Rat)), «dateFixedEffectsPValue» := none, «testsPreDisruptionModeration» := false, «preDisruptionModerationFound» := none, «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (700 : Rat), «numObservations» := (238000 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-81 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-17 / 5000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (7 / 500 : Rat), «absReturnEqualityPValue» := some ((7 / 1000 : Rat)), «dateFixedEffectsPValue» := some ((9 / 250 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (false), «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (800 : Rat), «numObservations» := (320000 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-7 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-17 / 2500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-13 / 5000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (19 / 1000 : Rat), «absReturnEqualityPValue» := none, «dateFixedEffectsPValue» := some ((11 / 250 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (1197 : Rat), «numObservations» := (112384 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«nationalLegislationLogs», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-47 / 500 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-7 / 200 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (1 / 250 : Rat), «absReturnEqualityPValue» := some ((11 / 1000 : Rat)), «dateFixedEffectsPValue» := some ((7 / 250 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (640 : Rat), «numObservations» := (256000 : Rat), «baselineYear» := some ((2021 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«oxfordPolicyIndicators», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-19 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-39 / 5000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-31 / 10000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (11 / 1000 : Rat), «absReturnEqualityPValue» := some ((1 / 125 : Rat)), «dateFixedEffectsPValue» := some ((3 / 125 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (true), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (945 : Rat), «numObservations» := (254316 : Rat), «baselineYear» := some ((2018 : Rat)), «usesPublicPrices» := false, «healthDataSource» := «HealthDataSource».«hospitalizationRecords», «policyDataSource» := «PolicyDataSource».«nationalLegislationLogs», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-9 / 200 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-93 / 1000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-19 / 500 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (3 / 200 : Rat), «absReturnEqualityPValue» := some ((31 / 1000 : Rat)), «dateFixedEffectsPValue» := some ((29 / 500 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer),
   ({ «numFirms» := (930 : Rat), «numObservations» := (279000 : Rat), «baselineYear» := some ((2019 : Rat)), «usesPublicPrices» := true, «healthDataSource» := «HealthDataSource».«nationalCovid19Reports», «policyDataSource» := «PolicyDataSource».«mobilityIndices», «phaseEstimates» := [({ «phaseName» := «PhaseEstimatesPhaseName».«beforePolicyEscalation», «returnSlope» := (-11 / 10000 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringIntervention», «returnSlope» := (-9 / 1250 : Rat) } : «PhaseEstimatesItem»), ({ «phaseName» := «PhaseEstimatesPhaseName».«duringAdaptation», «returnSlope» := (-11 / 5000 : Rat) } : «PhaseEstimatesItem»)], «returnEqualityPValue» := (13 / 1000 : Rat), «absReturnEqualityPValue» := some ((1 / 200 : Rat)), «dateFixedEffectsPValue» := some ((27 / 1000 : Rat)), «testsPreDisruptionModeration» := true, «preDisruptionModerationFound» := some (true), «exploresSectorDifferences» := some (false), «measuresInternalCapabilities» := some (false) } : Answer)]

/-- Did the relationship between COVID-19 case counts and stock returns for listed firms change as government policies shifted from pre-escalation to intervention and adaptation? -/
def tried : Organum.Spec.Tried :=
  ⟨"Did the relationship between COVID-19 case counts and stock returns for listed firms change as government policies shifted from pre-escalation to intervention and adaptation?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R46.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R46
