import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R39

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

/-- Rule 1: expects unused grid capacity to be covered. -/
def okGridHeadroom (a : Answer) : Bool :=
  a.coversGridHeadroom

/-- Rule 2: expects curtailed wind and solar electricity to be covered. -/
def okCurtailment (a : Answer) : Bool :=
  a.coversRenewableCurtailment

/-- The categories of all approach groups other than measurement and analytics. -/
def leverCategories (a : Answer) : List ApproachGroupsCategory :=
  (a.approachGroups.filter fun g =>
    !(g.category == ApproachGroupsCategory.measurementAndAnalytics)).map fun g => g.category

/-- Rule 3: expects at least two different categories besides measurement and analytics. -/
def okSeveralLevers (a : Answer) : Bool :=
  decide (2 ≤ howManyDifferent (leverCategories a))

/-- Rule 4: expects storage, demand response or flexible interconnection among the approaches. -/
def okTimingLever (a : Answer) : Bool :=
  (a.approachGroups.any fun g =>
    (g.category == ApproachGroupsCategory.energyStorage) ||
    (g.category == ApproachGroupsCategory.demandResponse) ||
    (g.category == ApproachGroupsCategory.flexibleInterconnection))

/-- Rule 5: expects the remaining barriers to be named. -/
def okBarriers (a : Answer) : Bool :=
  a.identifiesBarriers

/-- Rule 6: expects recommendations for at least one stakeholder group. -/
def okStakeholders (a : Answer) : Bool :=
  decide (1 ≤ a.stakeholderGroupsCount)

/-- Rule 7: expects the latest publication year, if given, to be 2023 or later. -/
def okRecent (a : Answer) : Bool :=
  missingOr a.publicationYearEnd (fun y => decide (2023 ≤ y))

/-- Rule 8: expects the number of sources, if given, to be at least 10. -/
def okSources (a : Answer) : Bool :=
  missingOr a.sourcesReviewed (fun n => decide (10 ≤ n))

/-- Rule 9: expects a review type, a source count or a latest publication year to be given. -/
def okVisibleBasis (a : Answer) : Bool :=
  a.reviewType.isSome || a.sourcesReviewed.isSome || a.publicationYearEnd.isSome

/-- Rule 10: expects at least one approach whose case study is present or unreported. -/
def okNotHypothetical (a : Answer) : Bool :=
  (a.approachGroups.any fun g => missingOr g.hasCaseStudy (fun b => b))

/-- Rule 11: expects the forecast year, if given, to be from 2025 to 2060. -/
def okForecastYear (a : Answer) : Bool :=
  missingOr a.forecastTargetYear (fun y => within 2025 2060 y)

/-- Accepts an answer exactly when it meets all eleven rules. -/
def accepts (a : Answer) : Bool :=
  okGridHeadroom a &&
  okCurtailment a &&
  okSeveralLevers a &&
  okTimingLever a &&
  okBarriers a &&
  okStakeholders a &&
  okRecent a &&
  okSources a &&
  okVisibleBasis a &&
  okNotHypothetical a &&
  okForecastYear a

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
  ⟨"How can we recover and reuse unused electricity and grid capacity to meet rising demand from data centers?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R39.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R39
