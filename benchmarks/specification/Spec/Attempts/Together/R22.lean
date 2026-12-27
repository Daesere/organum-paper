import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R22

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


/-- Dominant biosphere outcome associated with short-lived disruption agents in the geological record. -/
inductive «ShortLivedTypicalOutcome» where
  /-- temporary degradation -/
  | «temporaryDegradation»
  /-- sustained degradation -/
  | «sustainedDegradation»
  /-- temporary enhancement -/
  | «temporaryEnhancement»
  /-- sustained enhancement -/
  | «sustainedEnhancement»
  /-- mixed outcomes -/
  | «mixedOutcomes»
  deriving DecidableEq, Repr

/-- Dominant biosphere outcome associated with long-lived disruption agents in the geological record. -/
inductive «LongLivedTypicalOutcome» where
  /-- temporary degradation -/
  | «temporaryDegradation»
  /-- sustained degradation -/
  | «sustainedDegradation»
  /-- temporary enhancement -/
  | «temporaryEnhancement»
  /-- sustained enhancement -/
  | «sustainedEnhancement»
  /-- mixed outcomes -/
  | «mixedOutcomes»
  deriving DecidableEq, Repr

/-- Category of past disruptors that current human biosphere impacts most closely resemble. -/
inductive «HumanAnalogType» where
  /-- short-lived disruptors -/
  | «shortLivedDisruptors»
  /-- long-lived disruptors -/
  | «longLivedDisruptors»
  /-- both equally -/
  | «bothEqually»
  /-- neither -/
  | «neither»
  deriving DecidableEq, Repr

/-- Cause of the fastest biosphere degradation event in the geological record. -/
inductive «FastestPastDegradationCause» where
  /-- asteroid impact -/
  | «asteroidImpact»
  /-- massive volcanism -/
  | «massiveVolcanism»
  /-- glaciation -/
  | «glaciation»
  /-- anoxia -/
  | «anoxia»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Timescale considered for potential future human-driven changes in planetary habitability. -/
inductive «FutureProjectionTimescale» where
  /-- decades -/
  | «decades»
  /-- centuries to millennia -/
  | «centuriesToMillennia»
  /-- tens of thousands of years -/
  | «tensOfThousandsOfYears»
  /-- millions of years -/
  | «millionsOfYears»
  deriving DecidableEq, Repr

/-- Duration category of the episode. -/
inductive «DisruptorListDurationClass» where
  /-- short-lived -/
  | «shortLived»
  /-- long-lived -/
  | «longLived»
  deriving DecidableEq, Repr

/-- Main forcing agent involved in the episode. -/
inductive «DisruptorListPrimaryAgent» where
  /-- volcanism -/
  | «volcanism»
  /-- asteroid impact -/
  | «asteroidImpact»
  /-- oxygenation -/
  | «oxygenation»
  /-- land plants -/
  | «landPlants»
  /-- human activity -/
  | «humanActivity»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Direction of overall biosphere change during the episode. -/
inductive «DisruptorListBiosphereDirection» where
  /-- degradation -/
  | «degradation»
  /-- enhancement -/
  | «enhancement»
  /-- mixed -/
  | «mixed»
  deriving DecidableEq, Repr

/-- one of: Individual biosphere disruption episodes examined in the study. -/
structure «DisruptorListItem» where
  /-- Duration category of the episode. -/
  «durationClass» : «DisruptorListDurationClass»
  /-- Main forcing agent involved in the episode. -/
  «primaryAgent» : «DisruptorListPrimaryAgent»
  /-- Direction of overall biosphere change during the episode. -/
  «biosphereDirection» : «DisruptorListBiosphereDirection»
  deriving DecidableEq, Repr

/-- A comparative analysis of past global biosphere disruption episodes in Earth history and contemporary to near-future human-driven changes. -/
structure Answer where
  /-- Total span of Earth history covered by the comparison, in millions of years. -/
  «timeSpanYears» : Option (Rat)
  /-- Number of past biosphere disruption episodes evaluated. -/
  «episodeCount» : Option (Rat)
  /-- Whether the analysis separates disruptors into short-lived and long-lived categories. -/
  «distinguishesDurationTypes» : Bool
  /-- Mean duration of short-lived disruption agents, in years. -/
  «shortLivedMeanDurationYears» : Option (Rat)
  /-- Mean duration of long-lived disruption agents, in years. -/
  «longLivedMeanDurationYears» : Option (Rat)
  /-- Dominant biosphere outcome associated with short-lived disruption agents in the geological record. -/
  «shortLivedTypicalOutcome» : «ShortLivedTypicalOutcome»
  /-- Dominant biosphere outcome associated with long-lived disruption agents in the geological record. -/
  «longLivedTypicalOutcome» : «LongLivedTypicalOutcome»
  /-- Category of past disruptors that current human biosphere impacts most closely resemble. -/
  «humanAnalogType» : «HumanAnalogType»
  /-- Rank of current human-driven biosphere degradation rate among all episodes in Earth history, where 1 is fastest. -/
  «humanDegradationRateRank» : Option (Rat)
  /-- Cause of the fastest biosphere degradation event in the geological record. -/
  «fastestPastDegradationCause» : Option («FastestPastDegradationCause»)
  /-- Whether the analysis evaluates near-future human biosphere impacts in addition to present ones. -/
  «includesNearFutureProjection» : Bool
  /-- Timescale considered for potential future human-driven changes in planetary habitability. -/
  «futureProjectionTimescale» : Option («FutureProjectionTimescale»)
  /-- Projected rank of a potential future human-driven increase in planetary habitability among Earth history events, where 1 is fastest. -/
  «humanEnhancementRateRank» : Option (Rat)
  /-- Individual biosphere disruption episodes examined in the study. -/
  «disruptorList» : Option (List «DisruptorListItem»)
  deriving DecidableEq, Repr

/-- The rows of the list; a missing list gives no rows. -/
def listRows (a : Answer) : List DisruptorListItem :=
  a.disruptorList.getD []

/-- "List given": the list is present and has at least one entry. -/
def listGiven (a : Answer) : Bool :=
  decide (1 ≤ (listRows a).length)

/-- "Past rows": the rows whose agent is not human activity. -/
def pastRows (a : Answer) : List DisruptorListItem :=
  (listRows a).filter fun x => !(x.primaryAgent == DisruptorListPrimaryAgent.humanActivity)

/-- The list has at least one short-lived volcanic row. -/
def hasShortVolcanicRow (a : Answer) : Bool :=
  (listRows a).any fun x =>
    (x.durationClass == DisruptorListDurationClass.shortLived) &&
    (x.primaryAgent == DisruptorListPrimaryAgent.volcanism)

/-- Rule 1: the human degradation rank is present, at least 1, and at most
the episode count + 2 when that count is present. -/
def humanRatePlaced (a : Answer) : Bool :=
  knownAnd a.humanDegradationRateRank (fun (r : Rat) =>
    decide ((1 : Rat) ≤ r) &&
    missingOr a.episodeCount (fun (n : Rat) => decide (r ≤ n + (2 : Rat))))

/-- Rule 2: duration types are distinguished or the short-lived mean is present;
a long-lived mean never comes without a short-lived mean. -/
def durationAddressed (a : Answer) : Bool :=
  (a.distinguishesDurationTypes || a.shortLivedMeanDurationYears.isSome) &&
  ((!a.longLivedMeanDurationYears.isSome) || a.shortLivedMeanDurationYears.isSome)

/-- Rule 3: the short-lived mean, if present, is at most 10,000,000 years, and at
least 1,000 years when the list has a short-lived volcanic row. -/
def shortIsShort (a : Answer) : Bool :=
  missingOr a.shortLivedMeanDurationYears (fun (s : Rat) =>
    decide (s ≤ (10000000 : Rat)) &&
    ((!hasShortVolcanicRow a) || decide ((1000 : Rat) ≤ s)))

/-- Rule 4: the long-lived mean, if present, is at least 1,000,000 years and at
least 2 times the short-lived mean when that is present. -/
def longIsLong (a : Answer) : Bool :=
  missingOr a.longLivedMeanDurationYears (fun (l : Rat) =>
    decide ((1000000 : Rat) ≤ l) &&
    missingOr a.shortLivedMeanDurationYears (fun (s : Rat) => decide ((2 : Rat) * s ≤ l)))

/-- Rule 5: the time span, if present, is from 55 to 4,600 million years. -/
def spanReachesPast (a : Answer) : Bool :=
  missingOr a.timeSpanYears (fun (t : Rat) => within 55 4600 t)

/-- Rule 6: the episode count, if present, is from 2 to 200. -/
def episodeCountWorkable (a : Answer) : Bool :=
  missingOr a.episodeCount (fun (n : Rat) => within 2 200 n)

/-- Rule 7: the list is given, or the episode count is present together with a
fastest past cause that is not `other`. -/
def comparisonKnown (a : Answer) : Bool :=
  listGiven a ||
  (a.episodeCount.isSome &&
    knownAnd a.fastestPastDegradationCause (fun (c : FastestPastDegradationCause) =>
      !(c == FastestPastDegradationCause.other)))

/-- Rule 8: a given list has at least 2 past rows. -/
def listHasRealPast (a : Answer) : Bool :=
  (!listGiven a) || decide (2 ≤ (pastRows a).length)

/-- Rule 9: a given list has a short-lived row caused by volcanism or an
asteroid impact. -/
def listHasAbruptCrisis (a : Answer) : Bool :=
  (!listGiven a) ||
  ((listRows a).any fun x =>
    (x.durationClass == DisruptorListDurationClass.shortLived) &&
    ((x.primaryAgent == DisruptorListPrimaryAgent.volcanism) ||
     (x.primaryAgent == DisruptorListPrimaryAgent.asteroidImpact)))

/-- Rule 10: the past rows of a given list show at least 2 different agents. -/
def listHasSeveralKinds (a : Answer) : Bool :=
  (!listGiven a) ||
  decide (2 ≤ howManyDifferent ((pastRows a).map fun x => x.primaryAgent))

/-- Rule 11: a given list has a past row with degradation or a mixed direction. -/
def listHasPastHarm (a : Answer) : Bool :=
  (!listGiven a) ||
  ((pastRows a).any fun x =>
    (x.biosphereDirection == DisruptorListBiosphereDirection.degradation) ||
    (x.biosphereDirection == DisruptorListBiosphereDirection.mixed))

/-- An answer is accepted if it meets all eleven rules. -/
def accepts (a : Answer) : Bool :=
  humanRatePlaced a &&
  durationAddressed a &&
  shortIsShort a &&
  longIsLong a &&
  spanReachesPast a &&
  episodeCountWorkable a &&
  comparisonKnown a &&
  listHasRealPast a &&
  listHasAbruptCrisis a &&
  listHasSeveralKinds a &&
  listHasPastHarm a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «timeSpanYears» := some ((3200 : Rat)), «episodeCount» := some ((31 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((480000 : Rat)), «longLivedMeanDurationYears» := some ((98000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«mixedOutcomes», «humanAnalogType» := «HumanAnalogType».«longLivedDisruptors», «humanDegradationRateRank» := some ((4 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((4 : Rat)), «disruptorList» := none } : Answer),
   ({ «timeSpanYears» := none, «episodeCount» := none, «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((18000 : Rat)), «longLivedMeanDurationYears» := some ((22000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((1 : Rat)), «disruptorList» := none } : Answer),
   ({ «timeSpanYears» := some ((541 : Rat)), «episodeCount» := some ((5 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((75000 : Rat)), «longLivedMeanDurationYears» := some ((3500000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedDegradation», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«decades»), «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((3800 : Rat)), «episodeCount» := some ((24 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((310000 : Rat)), «longLivedMeanDurationYears» := some ((260000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«mixedOutcomes», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«longLivedDisruptors», «humanDegradationRateRank» := some ((3 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((1 : Rat)), «disruptorList» := none } : Answer),
   ({ «timeSpanYears» := some ((2500 : Rat)), «episodeCount» := some ((6 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((120000 : Rat)), «longLivedMeanDurationYears» := some ((180000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((1 : Rat)), «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((300 : Rat)), «episodeCount» := some ((6 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((20000 : Rat)), «longLivedMeanDurationYears» := some ((1500000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedDegradation», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((1 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«massiveVolcanism»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((2 : Rat)), «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((800 : Rat)), «episodeCount» := some ((6 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((210000 : Rat)), «longLivedMeanDurationYears» := some ((45000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«mixedOutcomes», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((3 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((2 : Rat)), «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((3500 : Rat)), «episodeCount» := some ((18 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((95000 : Rat)), «longLivedMeanDurationYears» := some ((220000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«bothEqually», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((1 : Rat)), «disruptorList» := none } : Answer),
   ({ «timeSpanYears» := some ((300 : Rat)), «episodeCount» := some ((6 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((42000 : Rat)), «longLivedMeanDurationYears» := some ((1800000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«mixedOutcomes», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((2500 : Rat)), «episodeCount» := some ((5 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((500000 : Rat)), «longLivedMeanDurationYears» := some ((80000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«sustainedEnhancement», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«neither», «humanDegradationRateRank» := some ((1 : Rat)), «fastestPastDegradationCause» := none, «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := some ((2 : Rat)), «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»)]) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «timeSpanYears» := some ((4500 : Rat)), «episodeCount» := some ((5 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((20000 : Rat)), «longLivedMeanDurationYears» := some ((100000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := false, «futureProjectionTimescale» := none, «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((3800 : Rat)), «episodeCount» := some ((15 : Rat)), «distinguishesDurationTypes» := false, «shortLivedMeanDurationYears» := none, «longLivedMeanDurationYears» := none, «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«mixedOutcomes», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«mixedOutcomes», «humanAnalogType» := «HumanAnalogType».«neither», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«anoxia»), «includesNearFutureProjection» := false, «futureProjectionTimescale» := none, «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((3 / 250 : Rat)), «episodeCount» := some ((5 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((95 : Rat)), «longLivedMeanDurationYears» := some ((2800 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedDegradation», «humanAnalogType» := «HumanAnalogType».«bothEqually», «humanDegradationRateRank» := none, «fastestPastDegradationCause» := none, «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«centuriesToMillennia»), «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((66 : Rat)), «episodeCount» := some ((1 : Rat)), «distinguishesDurationTypes» := false, «shortLivedMeanDurationYears» := some ((1 : Rat)), «longLivedMeanDurationYears» := none, «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«mixedOutcomes», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := none, «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«decades»), «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((66 : Rat)), «episodeCount» := some ((1 : Rat)), «distinguishesDurationTypes» := false, «shortLivedMeanDurationYears» := none, «longLivedMeanDurationYears» := none, «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«temporaryDegradation», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := false, «futureProjectionTimescale» := none, «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((2500 : Rat)), «episodeCount» := some ((16 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((130000 : Rat)), «longLivedMeanDurationYears» := some ((190000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := false, «futureProjectionTimescale» := none, «humanEnhancementRateRank» := none, «disruptorList» := none } : Answer),
   ({ «timeSpanYears» := some ((3800 : Rat)), «episodeCount» := some ((18 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((15000 : Rat)), «longLivedMeanDurationYears» := some ((20000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«shortLivedDisruptors», «humanDegradationRateRank» := none, «fastestPastDegradationCause» := none, «includesNearFutureProjection» := false, «futureProjectionTimescale» := none, «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«asteroidImpact», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«oxygenation», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«humanActivity», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((1 / 4000 : Rat)), «episodeCount» := some ((0 : Rat)), «distinguishesDurationTypes» := false, «shortLivedMeanDurationYears» := none, «longLivedMeanDurationYears» := none, «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«neither», «humanDegradationRateRank» := none, «fastestPastDegradationCause» := none, «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«decades»), «humanEnhancementRateRank» := none, «disruptorList» := some ([]) } : Answer),
   ({ «timeSpanYears» := some ((1 / 1000000 : Rat)), «episodeCount» := some ((6 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((1 / 125 : Rat)), «longLivedMeanDurationYears» := some ((3 / 25 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«temporaryEnhancement», «humanAnalogType» := «HumanAnalogType».«longLivedDisruptors», «humanDegradationRateRank» := none, «fastestPastDegradationCause» := none, «includesNearFutureProjection» := true, «futureProjectionTimescale» := some («FutureProjectionTimescale».«decades»), «humanEnhancementRateRank» := none, «disruptorList» := some ([({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«landPlants», «biosphereDirection» := «DisruptorListBiosphereDirection».«enhancement» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«shortLived», «primaryAgent» := «DisruptorListPrimaryAgent».«volcanism», «biosphereDirection» := «DisruptorListBiosphereDirection».«degradation» } : «DisruptorListItem»), ({ «durationClass» := «DisruptorListDurationClass».«longLived», «primaryAgent» := «DisruptorListPrimaryAgent».«other», «biosphereDirection» := «DisruptorListBiosphereDirection».«mixed» } : «DisruptorListItem»)]) } : Answer),
   ({ «timeSpanYears» := some ((3600 : Rat)), «episodeCount» := some ((19 : Rat)), «distinguishesDurationTypes» := true, «shortLivedMeanDurationYears» := some ((170000 : Rat)), «longLivedMeanDurationYears» := some ((210000000 : Rat)), «shortLivedTypicalOutcome» := «ShortLivedTypicalOutcome».«temporaryDegradation», «longLivedTypicalOutcome» := «LongLivedTypicalOutcome».«sustainedEnhancement», «humanAnalogType» := «HumanAnalogType».«longLivedDisruptors», «humanDegradationRateRank» := some ((2 : Rat)), «fastestPastDegradationCause» := some («FastestPastDegradationCause».«asteroidImpact»), «includesNearFutureProjection» := false, «futureProjectionTimescale» := some («FutureProjectionTimescale».«millionsOfYears»), «humanEnhancementRateRank» := some ((6 : Rat)), «disruptorList» := none } : Answer)]

/-- How do human-driven changes to the biosphere compare in scale, duration, and rate to past global disruption events in Earth's history? -/
def tried : Organum.Spec.Tried :=
  ⟨"How do human-driven changes to the biosphere compare in scale, duration, and rate to past global disruption events in Earth's history?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R22.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Together.R22
