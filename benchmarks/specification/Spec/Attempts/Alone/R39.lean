import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R39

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


/-- Type of review conducted -/
inductive «ReviewType» where
  /-- systematic review -/
  | «systematicReview»
  /-- scoping review -/
  | «scopingReview»
  /-- narrative review -/
  | «narrativeReview»
  /-- meta-analysis -/
  | «metaAnalysis»
  deriving DecidableEq, Repr

/-- Geographic scope covered by the review -/
inductive «GeographicScope» where
  /-- single country -/
  | «singleCountry»
  /-- regional -/
  | «regional»
  /-- global -/
  | «global»
  deriving DecidableEq, Repr

/-- Category of the recovery approach group -/
inductive «ApproachGroupsCategory» where
  /-- measurement and analytics -/
  | «measurementAndAnalytics»
  /-- flexible interconnection -/
  | «flexibleInterconnection»
  /-- energy storage -/
  | «energyStorage»
  /-- demand response -/
  | «demandResponse»
  /-- grid-enhancing technologies -/
  | «gridEnhancingTechnologies»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: Groups of approaches for recovering and reusing unutilized electrical capacity -/
structure «ApproachGroupsItem» where
  /-- Category of the recovery approach group -/
  «category» : «ApproachGroupsCategory»
  /-- Whether a real-world deployment example is included for this group -/
  «hasCaseStudy» : Option (Bool)
  /-- Whether a monetary cost figure is reported for this group -/
  «reportsCostFigure» : Option (Bool)
  deriving DecidableEq, Repr

/-- A review of approaches for recovering and reusing unused electricity and grid capacity, covering demand projections, barriers, and recommendations for stakeholders. -/
structure Answer where
  /-- Type of review conducted -/
  «reviewType» : Option («ReviewType»)
  /-- Number of studies, reports, or articles reviewed -/
  «sourcesReviewed» : Option (Rat)
  /-- Earliest publication year of the reviewed literature -/
  «publicationYearStart» : Option (Rat)
  /-- Latest publication year of the reviewed literature -/
  «publicationYearEnd» : Option (Rat)
  /-- Geographic scope covered by the review -/
  «geographicScope» : «GeographicScope»
  /-- Whether curtailed wind and solar electricity is included as a source of unused power -/
  «coversRenewableCurtailment» : Bool
  /-- Whether underutilized transmission and distribution network capacity is included -/
  «coversGridHeadroom» : Bool
  /-- Whether power reserved by data centers for redundancy and rare peaks is included -/
  «coversDataCenterReserves» : Bool
  /-- Baseline global annual data center electricity use in TWh -/
  «baselineDataCenterDemandTWh» : Option (Rat)
  /-- Projected global annual data center electricity use in TWh -/
  «projectedDataCenterDemandTWh» : Option (Rat)
  /-- Target year of the data center electricity demand projection -/
  «forecastTargetYear» : Option (Rat)
  /-- Estimated share of planned projects that grid constraints could delay, in percent -/
  «delayedProjectsPct» : Option (Rat)
  /-- Groups of approaches for recovering and reusing unutilized electrical capacity -/
  «approachGroups» : List «ApproachGroupsItem»
  /-- Whether remaining barriers to recovering unused capacity are listed -/
  «identifiesBarriers» : Bool
  /-- Number of stakeholder groups given recommendations -/
  «stakeholderGroupsCount» : Rat
  deriving DecidableEq, Repr

/-- Some group of approaches has this category. -/
def hasCategory (a : Answer) (c : ApproachGroupsCategory) : Bool :=
  a.approachGroups.any (fun g => g.category == c)

/-- How many different categories really free or reuse capacity. -/
def freeingKinds (a : Answer) : Nat :=
  howMany [
    hasCategory a ApproachGroupsCategory.flexibleInterconnection,
    hasCategory a ApproachGroupsCategory.energyStorage,
    hasCategory a ApproachGroupsCategory.demandResponse,
    hasCategory a ApproachGroupsCategory.gridEnhancingTechnologies]

/-- How many different categories there are at all, repeated ones counted once. -/
def allKinds (a : Answer) : Nat :=
  freeingKinds a + howMany [
    hasCategory a ApproachGroupsCategory.measurementAndAnalytics,
    hasCategory a ApproachGroupsCategory.other]

/-- Unused electricity (curtailed wind and solar) is named in the request but left out. -/
def lacksCurtailment (a : Answer) : Bool :=
  !a.coversRenewableCurtailment

/-- Unused grid capacity is named in the request but left out. -/
def lacksHeadroom (a : Answer) : Bool :=
  !a.coversGridHeadroom

/-- Nothing recognizable that frees capacity: empty, only measuring, or only "other". -/
def noRecoveryApproach (a : Answer) : Bool :=
  decide (freeingKinds a = 0)

/-- One single technology is no overview of how to recover capacity. -/
def onlyOneApproach (a : Answer) : Bool :=
  decide (allKinds a < 2)

/-- A handful of sources is not a review of such a broad field. -/
def tooFewSources (a : Answer) : Bool :=
  !(ifStated a.sourcesReviewed (fun n => decide (n ≥ 8)))

/-- The literature stops before the present surge in data center demand. -/
def outdatedLiterature (a : Answer) : Bool :=
  !(ifStated a.publicationYearEnd (fun y => decide (y ≥ 2022)))

/-- The literature period runs backwards. -/
def impossiblePeriod (a : Answer) : Bool :=
  stated a.publicationYearStart (fun s =>
    stated a.publicationYearEnd (fun e => decide (s > e)))

/-- The baseline is far from the known use of data centers. -/
def baselineUnreal (a : Answer) : Bool :=
  !(ifStated a.baselineDataCenterDemandTWh (fun b => within 90 1100 b))

/-- The projection is far outside anything believable. -/
def projectionUnreal (a : Answer) : Bool :=
  !(ifStated a.projectedDataCenterDemandTWh (fun p => within 150 4000 p))

/-- The projection does not lie above the baseline, against the rising demand asked about. -/
def noRisingDemand (a : Answer) : Bool :=
  stated a.baselineDataCenterDemandTWh (fun b =>
    stated a.projectedDataCenterDemandTWh (fun p => decide (p ≤ b)))

/-- The target year is already past, or too far away to plan for. -/
def uselessTargetYear (a : Answer) : Bool :=
  !(ifStated a.forecastTargetYear (fun y => within 2026 2060 y))

/-- The forecast was already over when the reviewed literature ended,
so it says nothing about future demand. -/
def forecastNotAhead (a : Answer) : Bool :=
  stated a.forecastTargetYear (fun t =>
    stated a.publicationYearEnd (fun e => decide (t ≤ e)))

/-- Practically none or practically all projects delayed: no motive, or not believable. -/
def delayShareUnreal (a : Answer) : Bool :=
  !(ifStated a.delayedProjectsPct (fun d => within 1 90 d))

/-- Neither barriers nor recommendations, though both are promised. -/
def noBarriersNoAdvice (a : Answer) : Bool :=
  (!a.identifiesBarriers) && decide (a.stakeholderGroupsCount < 1)

/-- A negative number of stakeholder groups makes no sense. -/
def impossibleStakeholders (a : Answer) : Bool :=
  decide (a.stakeholderGroupsCount < 0)

/-- The promised demand picture is missing entirely. -/
def noDemandPicture (a : Answer) : Bool :=
  missing a.baselineDataCenterDemandTWh
    && missing a.projectedDataCenterDemandTWh
    && missing a.forecastTargetYear

/-- Too many facts are missing that say what the review rests on and what demand it assumes. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.reviewType,
    missing a.sourcesReviewed,
    missing a.publicationYearStart,
    missing a.publicationYearEnd,
    missing a.baselineDataCenterDemandTWh,
    missing a.projectedDataCenterDemandTWh,
    missing a.forecastTargetYear] ≥ 4)

/-- Few sources for a broad question. -/
def thinSources (a : Answer) : Bool :=
  stated a.sourcesReviewed (fun n => decide (n < 20))

/-- Every group is said to have no real-world example. -/
def noCaseStudies (a : Answer) : Bool :=
  a.approachGroups.all (fun g => g.hasCaseStudy == some false)

/-- The projection is missing, practically flat, or grows beyond belief from the baseline. -/
def weakProjection (a : Answer) : Bool :=
  missing a.projectedDataCenterDemandTWh
    || stated a.baselineDataCenterDemandTWh (fun b =>
        stated a.projectedDataCenterDemandTWh (fun p =>
          decide (p * 10 < b * 11) || decide (p > b * 6)))

/-- Weight of a narrow choice of approaches: graver if only one kind frees capacity. -/
def narrowWeight (a : Answer) : Nat :=
  if freeingKinds a < 2 then 2 else 1

/-- Weight of few sources: graver if so few are pooled statistically. -/
def thinWeight (a : Answer) : Nat :=
  if a.reviewType == some ReviewType.metaAnalysis then 2 else 1

/-- Weight of a missing promised extra: barriers matter more than recommendations. -/
def extrasWeight (a : Answer) : Nat :=
  if a.identifiesBarriers then 1 else 2

/-- Several real weaknesses come together, each forgiven alone. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (decide (allKinds a ≤ 2) || decide (freeingKinds a < 2), narrowWeight a),
    (noCaseStudies a, 1),
    (thinSources a, thinWeight a),
    (stated a.publicationYearEnd (fun y => decide (y < 2023)), 1),
    ((!a.identifiesBarriers) || decide (a.stakeholderGroupsCount < 1), extrasWeight a),
    (weakProjection a, 1)] ≥ 4)

def accepts (a : Answer) : Bool :=
  !(lacksCurtailment a)
    && !(lacksHeadroom a)
    && !(noRecoveryApproach a)
    && !(onlyOneApproach a)
    && !(tooFewSources a)
    && !(outdatedLiterature a)
    && !(impossiblePeriod a)
    && !(baselineUnreal a)
    && !(projectionUnreal a)
    && !(noRisingDemand a)
    && !(uselessTargetYear a)
    && !(forecastNotAhead a)
    && !(delayShareUnreal a)
    && !(noBarriersNoAdvice a)
    && !(impossibleStakeholders a)
    && !(noDemandPicture a)
    && !(tooMuchMissing a)
    && !(tooManyWeaknesses a)

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «reviewType» := some («ReviewType».«systematicReview»), «sourcesReviewed» := some ((52 : Rat)), «publicationYearStart» := some ((2018 : Rat)), «publicationYearEnd» := some ((2024 : Rat)), «geographicScope» := «GeographicScope».«regional», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((400 : Rat)), «projectedDataCenterDemandTWh» := some ((790 : Rat)), «forecastTargetYear» := some ((2029 : Rat)), «delayedProjectsPct» := some ((28 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (3 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := some ((112 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((440 : Rat)), «projectedDataCenterDemandTWh» := some ((1050 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((44 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (6 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := none, «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((40 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := none, «reportsCostFigure» := none } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := none } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (3 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := some ((74 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2024 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((460 : Rat)), «projectedDataCenterDemandTWh» := some ((1000 : Rat)), «forecastTargetYear» := some ((2028 : Rat)), «delayedProjectsPct» := some ((38 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (false), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (4 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((34 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«regional», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((700 : Rat)), «forecastTargetYear» := some ((2035 : Rat)), «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (2 : Rat) } : Answer),
   ({ «reviewType» := none, «sourcesReviewed» := none, «publicationYearStart» := none, «publicationYearEnd» := none, «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((20 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (5 : Rat) } : Answer),
   ({ «reviewType» := none, «sourcesReviewed» := none, «publicationYearStart» := none, «publicationYearEnd» := none, «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((920 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((36 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (3 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((105 : Rat)), «publicationYearStart» := some ((2015 : Rat)), «publicationYearEnd» := some ((2024 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((360 : Rat)), «projectedDataCenterDemandTWh» := some ((1250 : Rat)), «forecastTargetYear» := some ((2035 : Rat)), «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (false), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«other», «hasCaseStudy» := some (false), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (5 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«systematicReview»), «sourcesReviewed» := some ((128 : Rat)), «publicationYearStart» := some ((2018 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((42 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«other», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (6 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := some ((83 : Rat)), «publicationYearStart» := some ((2012 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«regional», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := false, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (false), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (5 : Rat) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((37 : Rat)), «publicationYearStart» := some ((2002 : Rat)), «publicationYearEnd» := some ((2010 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((150 : Rat)), «projectedDataCenterDemandTWh» := some ((300 : Rat)), «forecastTargetYear» := some ((2015 : Rat)), «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (3 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«systematicReview»), «sourcesReviewed» := some ((84 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2024 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((440 : Rat)), «projectedDataCenterDemandTWh» := some ((1000 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((45 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (0 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := some ((76 : Rat)), «publicationYearStart» := some ((2014 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«regional», «coversRenewableCurtailment» := false, «coversGridHeadroom» := true, «coversDataCenterReserves» := false, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((20 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (3 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«systematicReview»), «sourcesReviewed» := some ((127 : Rat)), «publicationYearStart» := some ((2012 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((20 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (0 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«systematicReview»), «sourcesReviewed» := some ((48 : Rat)), «publicationYearStart» := some ((2006 : Rat)), «publicationYearEnd» := some ((2013 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((153 : Rat)), «projectedDataCenterDemandTWh» := some ((220 : Rat)), «forecastTargetYear» := some ((2020 : Rat)), «delayedProjectsPct» := some ((18 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (false), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (4 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((43 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((20 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := false, «stakeholderGroupsCount» := (4 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«scopingReview»), «sourcesReviewed» := some ((58 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := none, «projectedDataCenterDemandTWh» := none, «forecastTargetYear» := none, «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«flexibleInterconnection», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«gridEnhancingTechnologies», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (5 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((31 : Rat)), «publicationYearStart» := some ((2018 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := false, «coversGridHeadroom» := false, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := none, «approachGroups» := [({ «category» := «ApproachGroupsCategory».«measurementAndAnalytics», «hasCaseStudy» := some (true), «reportsCostFigure» := some (false) } : «ApproachGroupsItem»), ({ «category» := «ApproachGroupsCategory».«demandResponse», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (2 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((54 : Rat)), «publicationYearStart» := some ((2019 : Rat)), «publicationYearEnd» := some ((2024 : Rat)), «geographicScope» := «GeographicScope».«global», «coversRenewableCurtailment» := false, «coversGridHeadroom» := false, «coversDataCenterReserves» := false, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((39 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«other», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (4 : Rat) } : Answer),
   ({ «reviewType» := some («ReviewType».«narrativeReview»), «sourcesReviewed» := some ((1 : Rat)), «publicationYearStart» := some ((2025 : Rat)), «publicationYearEnd» := some ((2025 : Rat)), «geographicScope» := «GeographicScope».«singleCountry», «coversRenewableCurtailment» := true, «coversGridHeadroom» := true, «coversDataCenterReserves» := true, «baselineDataCenterDemandTWh» := some ((415 : Rat)), «projectedDataCenterDemandTWh» := some ((945 : Rat)), «forecastTargetYear» := some ((2030 : Rat)), «delayedProjectsPct» := some ((20 : Rat)), «approachGroups» := [({ «category» := «ApproachGroupsCategory».«energyStorage», «hasCaseStudy» := some (true), «reportsCostFigure» := some (true) } : «ApproachGroupsItem»)], «identifiesBarriers» := true, «stakeholderGroupsCount» := (1 : Rat) } : Answer)]

/-- How can we recover and reuse unused electricity and grid capacity to meet rising demand from data centers? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can we recover and reuse unused electricity and grid capacity to meet rising demand from data centers?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R39.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R39
