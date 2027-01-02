import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R22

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

/-- The listed episodes; a missing list counts as empty. -/
def listedItems (a : Answer) : List DisruptorListItem :=
  a.disruptorList.getD []

/-- The listed episodes that are not human activity: the geological baseline. -/
def pastItems (a : Answer) : List DisruptorListItem :=
  (listedItems a).filter (fun x => !(x.primaryAgent == .humanActivity))

/-- Number of listed past episodes, as a rational number. -/
def pastNumber (a : Answer) : Rat :=
  (((pastItems a).length : Nat) : Rat)

/-- Time span in millions of years; a huge value is an obvious slip and is read as years. -/
def spanMyr (t : Rat) : Rat :=
  if t ≥ 1000000 then t / 1000000 else t

/-- Long-lived mean in years; a value from 5 to 1000 is an obvious slip and is read as millions of years. -/
def longYears (d : Rat) : Rat :=
  if (decide (d ≥ 5) && decide (d ≤ 1000)) = true then d * 1000000 else d

/-- The span covers no major mass extinction, or is longer than the age of the Earth. -/
def spanUseless (a : Answer) : Bool :=
  !(ifStated a.timeSpanYears (fun t => within 60 4600 (spanMyr t)))

/-- With fewer than three past episodes, no pattern or rank means anything. -/
def tooFewEpisodes (a : Answer) : Bool :=
  !(ifStated a.episodeCount (fun c => decide (c ≥ 3)))

/-- The list shows only human activity, or a single past event: no geological baseline. -/
def listHasNoBaseline (a : Answer) : Bool :=
  decide ((listedItems a).length ≥ 1) && decide ((pastItems a).length ≤ 1)

/-- All past episodes have one and the same known cause, so humans are not compared
    with global disruptions in general. -/
def onlyOneKindOfCause (a : Answer) : Bool :=
  (pastItems a).any (fun x =>
    (!(x.primaryAgent == .other)) &&
    ((pastItems a).all (fun y => y.primaryAgent == x.primaryAgent)))

/-- Only slow biological transitions or slow improvements are listed: no shock of the
    mass-extinction type to set the human changes against. -/
def noShockListed (a : Answer) : Bool :=
  decide ((pastItems a).length ≥ 1) &&
  ((pastItems a).all (fun x =>
    (x.primaryAgent == .oxygenation) || (x.primaryAgent == .landPlants) ||
    ((x.durationClass == .longLived) && (x.biosphereDirection == .enhancement))))

/-- No past episode did any damage, so the human degradation rate is ranked against nothing. -/
def noPastDegradation (a : Answer) : Bool :=
  decide ((pastItems a).length ≥ 1) &&
  ((pastItems a).all (fun x => x.biosphereDirection == .enhancement))

/-- Neither the number of episodes nor a list: the person can't tell what humans were compared with. -/
def baselineUnknown (a : Answer) : Bool :=
  (missing a.episodeCount) && (decide ((listedItems a).length = 0))

/-- A short-lived mean of nothing, or of tens of millions of years, is not short-lived disruption. -/
def shortMeanImpossible (a : Answer) : Bool :=
  !(ifStated a.shortLivedMeanDurationYears
      (fun d => decide (d > 0) && decide (d ≤ 20000000)))

/-- Long-lived changes such as oxygenation take millions of years, but not much of Earth's history. -/
def longMeanImpossible (a : Answer) : Bool :=
  !(ifStated a.longLivedMeanDurationYears
      (fun d => within 300000 2000000000 (longYears d)))

/-- Both classes last about equally long, or the order is reversed: the duration split is meaningless. -/
def durationsNotDistinct (a : Answer) : Bool :=
  stated a.shortLivedMeanDurationYears (fun s =>
    stated a.longLivedMeanDurationYears (fun l =>
      decide (longYears l < 3 * s)))

/-- Duration was asked for, but there is neither a split nor any mean duration. -/
def durationUnanswered (a : Answer) : Bool :=
  (!(a.distinguishesDurationTypes)) &&
  (missing a.shortLivedMeanDurationYears) &&
  (missing a.longLivedMeanDurationYears)

/-- Rate was asked for, but there is neither a human rank nor a fastest past event. -/
def rateUnanswered (a : Answer) : Bool :=
  (missing a.humanDegradationRateRank) && (missing a.fastestPastDegradationCause)

/-- The present human rate is not ranked, and the outlook is millions of years away:
    speculation in place of the human-driven changes asked about. -/
def onlyRemoteSpeculation (a : Answer) : Bool :=
  (missing a.humanDegradationRateRank) &&
  (a.futureProjectionTimescale == some .millionsOfYears)

/-- A rank below 1 does not exist. -/
def rankBelowOne (a : Answer) : Bool :=
  !(ifStated a.humanDegradationRateRank (fun r => decide (r ≥ 1)))

/-- The human rank lies beyond the number of episodes that were compared. -/
def rankBeyondField (a : Answer) : Bool :=
  stated a.humanDegradationRateRank (fun r =>
    (stated a.episodeCount (fun c =>
      decide (r > c + 1) && decide (r > pastNumber a + 1))) ||
    ((missing a.episodeCount) &&
      decide ((pastItems a).length ≥ 1) &&
      decide (r > pastNumber a + 3)))

/-- Entries whose duration class contradicts well-known facts. -/
def misclassified (a : Answer) : List DisruptorListItem :=
  (pastItems a).filter (fun x =>
    ((x.primaryAgent == .asteroidImpact) && (x.durationClass == .longLived)) ||
    ((x.primaryAgent == .oxygenation) && (x.durationClass == .shortLived)) ||
    ((x.primaryAgent == .landPlants) && (x.durationClass == .shortLived)))

/-- One wrong class is a slip; several, making up much of the list, make the split worthless. -/
def classesWrong (a : Answer) : Bool :=
  decide ((misclassified a).length ≥ 2) &&
  decide (3 * (misclassified a).length ≥ (pastItems a).length)

/-- Too many of the facts that carry the comparison are missing. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.timeSpanYears,
    missing a.episodeCount,
    missing a.disruptorList,
    missing a.shortLivedMeanDurationYears,
    missing a.longLivedMeanDurationYears,
    missing a.humanDegradationRateRank,
    missing a.fastestPastDegradationCause] ≥ 4)

/-- The list shows one duration class only, or nothing but unnamed causes. -/
def narrowList (a : Answer) : Bool :=
  decide ((pastItems a).length ≥ 1) &&
  (((pastItems a).all (fun x => x.durationClass == .shortLived)) ||
   ((pastItems a).all (fun x => x.durationClass == .longLived)) ||
   ((pastItems a).all (fun x => x.primaryAgent == .other)))

/-- The long-lived changes do not fit into the period covered: their mean is longer than
    the whole period, or oxygenation or land plants are listed for a period long after them. -/
def longLivedOutsideSpan (a : Answer) : Bool :=
  stated a.timeSpanYears (fun t =>
    (stated a.longLivedMeanDurationYears (fun l =>
      decide (longYears l > spanMyr t * 1000000))) ||
    (decide (spanMyr t < 300) &&
      ((pastItems a).any (fun x =>
        (x.primaryAgent == .oxygenation) || (x.primaryAgent == .landPlants)))))

/-- The list and the summary do not agree. -/
def listConflictsSummary (a : Answer) : Bool :=
  decide ((pastItems a).length ≥ 1) &&
  (((a.fastestPastDegradationCause == some .asteroidImpact) &&
      (!((pastItems a).any (fun x => x.primaryAgent == .asteroidImpact)))) ||
   ((a.fastestPastDegradationCause == some .massiveVolcanism) &&
      (!((pastItems a).any (fun x => x.primaryAgent == .volcanism)))) ||
   (stated a.episodeCount (fun c => decide (pastNumber a > 2 * c))))

/-- The rank of a future enhancement can't exist among the episodes compared. -/
def futureRankOdd (a : Answer) : Bool :=
  stated a.humanEnhancementRateRank (fun r =>
    decide (r < 1) ||
    (stated a.episodeCount (fun c =>
      decide (r > c + 1) && decide (r > pastNumber a + 1))))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- the only direct statement on the human rate is missing
    (missing a.humanDegradationRateRank, 2),
    -- duration is only qualitative
    ((missing a.shortLivedMeanDurationYears) && (missing a.longLivedMeanDurationYears), 2),
    -- the period misses most of the major events
    (stated a.timeSpanYears (fun t => decide (spanMyr t < 200)), 2),
    -- the baseline is one-sided or can't be recognised
    (narrowList a, 2),
    -- the long-lived changes do not fit the period covered
    (longLivedOutsideSpan a, 2),
    -- the parts of the answer do not fit each other
    ((listConflictsSummary a) || (futureRankOdd a), 1)] ≥ 4)

/-- Whether the person would want this answer. -/
def accepts (a : Answer) : Bool :=
  (!(spanUseless a)) &&
  (!(tooFewEpisodes a)) &&
  (!(listHasNoBaseline a)) &&
  (!(onlyOneKindOfCause a)) &&
  (!(noShockListed a)) &&
  (!(noPastDegradation a)) &&
  (!(baselineUnknown a)) &&
  (!(shortMeanImpossible a)) &&
  (!(longMeanImpossible a)) &&
  (!(durationsNotDistinct a)) &&
  (!(durationUnanswered a)) &&
  (!(rateUnanswered a)) &&
  (!(onlyRemoteSpeculation a)) &&
  (!(rankBelowOne a)) &&
  (!(rankBeyondField a)) &&
  (!(classesWrong a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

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
  ⟨"How do human-driven changes to the biosphere compare in scale, duration, and rate to past global disruption events in Earth's history?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R22.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R22
