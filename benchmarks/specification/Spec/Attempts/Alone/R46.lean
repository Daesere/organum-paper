import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R46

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

/-- The person asked about COVID-19 case counts. Hospitalizations, excess deaths
or surveys are other quantities with other timing. -/
def wrongHealthMeasure (a : Answer) : Bool :=
  !(a.healthDataSource == .nationalCovid19Reports)

/-- Mobility shows how people behaved, not what governments did, so the phases
would not be government policy phases. -/
def phasesNotFromPolicy (a : Answer) : Bool :=
  a.policyDataSource == .mobilityIndices

/-- Is there a slope for this phase? -/
def hasPhase (a : Answer) (p : PhaseEstimatesPhaseName) : Bool :=
  a.phaseEstimates.any (fun e => e.phaseName == p)

/-- All three phases are named in the question; without one of them the shift
cannot be followed. -/
def phaseLeftOut (a : Answer) : Bool :=
  !((hasPhase a .beforePolicyEscalation)
    && (hasPhase a .duringIntervention)
    && (hasPhase a .duringAdaptation))

/-- A p-value outside 0 to 1 is impossible, so the test cannot be trusted.
Any value inside is fine, whatever it says. -/
def impossiblePValue (a : Answer) : Bool :=
  (!(within 0 1 a.returnEqualityPValue))
    || (!(ifStated a.absReturnEqualityPValue (fun p => within 0 1 p)))
    || (!(ifStated a.dateFixedEffectsPValue (fun p => within 0 1 p)))

/-- A handful of companies says nothing about listed firms in general. -/
def tooFewFirms (a : Answer) : Bool :=
  decide (a.numFirms < 10)

/-- Clearly more firms than are listed in the whole world: not credible. -/
def tooManyFirms (a : Answer) : Bool :=
  decide (a.numFirms > 80000)

/-- Too few firm-days to estimate three noisy daily slopes. -/
def tooFewObservations (a : Answer) : Bool :=
  decide (a.numObservations < 1000)

/-- Fewer than about 30 trading days per firm cannot cover three policy phases,
so there is nothing to compare. -/
def tooFewDaysPerFirm (a : Answer) : Bool :=
  decide (a.numObservations < 30 * a.numFirms)

/-- Far more trading days per firm than the pandemic policy period had, so most
of the panel would lie outside the phases. -/
def tooManyDaysPerFirm (a : Answer) : Bool :=
  decide (a.numObservations > 1500 * a.numFirms)

/-- One phase is given two different slopes. -/
def conflictingSlopes (a : Answer) : Bool :=
  a.phaseEstimates.any (fun x =>
    a.phaseEstimates.any (fun y =>
      (x.phaseName == y.phaseName) && (!(x.returnSlope == y.returnSlope))))

/-- A slope so huge that no usual scaling of returns and cases explains it. -/
def absurdSlope (a : Answer) : Bool :=
  a.phaseEstimates.any (fun x => !(within (-1000) 1000 x.returnSlope))

/-- Weaknesses that are each forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a small sample of firms
    (decide (a.numFirms < 50), 1),
    -- a very small sample of firms counts once more
    (decide (a.numFirms < 25), 1),
    -- the phases are only thinly covered
    (decide (a.numObservations < 60 * a.numFirms), 2),
    -- the "pre-disruption" year used for the moderation test lies in the pandemic
    ((a.testsPreDisruptionModeration == true)
      && (stated a.baselineYear (fun y => decide (y ≥ 2020))), 1),
    -- a crude policy measure that ignores stringency
    (a.policyDataSource == .executiveOrderCounts, 1),
    -- the slopes cannot be read with confidence
    ((conflictingSlopes a) || (absurdSlope a), 2)
  ]

/-- Several real weaknesses come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weaknesses a ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(wrongHealthMeasure a))
    && (!(phasesNotFromPolicy a))
    && (!(phaseLeftOut a))
    && (!(impossiblePValue a))
    && (!(tooFewFirms a))
    && (!(tooManyFirms a))
    && (!(tooFewObservations a))
    && (!(tooFewDaysPerFirm a))
    && (!(tooManyDaysPerFirm a))
    && (!(tooManyWeaknesses a))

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
  ⟨"Did the relationship between COVID-19 case counts and stock returns for listed firms change as government policies shifted from pre-escalation to intervention and adaptation?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R46.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R46
