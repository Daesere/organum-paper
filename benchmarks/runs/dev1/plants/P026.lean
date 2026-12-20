import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2100622689_intake : Intake :=
  { source := "sha256:1f04f111ca2fe57b54a112608fb56014fa5ff2bf7e3b4a9a652415850d89f341", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9702ba8aab39+organum@v0.2.0+9141531a28ad", submitter := "organum-reader" }

/-- the work a reported value comes from: the paper being read, or a work it cites.
    Unlike `Intake.source`, which identifies the file that was read, this says whose result it is. -/
inductive FindingOrigin where
  /-- a result of the paper itself, with the place where it is printed -/
  | thisPaper (place : String)
  /-- a result the paper takes from another work, with the place where the paper prints it -/
  | citedWork (work : String) (place : String)

/-- a value as a paper reports it, with everything the paper says that fixes its meaning.
    Unlike `Record`, which only adds how an entry came in, this describes the value itself. -/
structure ReportedFinding (α : Type) where
  subject    : String         -- what the value is about
  quantity   : String         -- what was observed or computed
  unit       : String         -- unit of the value
  method     : String         -- how the value was obtained
  conditions : String         -- what it holds for
  data       : String         -- how the underlying data were generated and selected
  origin     : FindingOrigin  -- whose result it is, and where it is printed
  unknowns   : List String    -- what the paper leaves unsaid or ambiguous
  value      : α              -- the value as stated

/-- the quantities of an exploited stock that are compared with their values at
    maximum sustainable yield (MSY). -/
inductive StockQuantity where
  /-- weight caught in a year -/
  | totalCatch
  /-- weight of the stock -/
  | biomass
  /-- catch divided by biomass -/
  | exploitationRate

/-- five quantiles (5%, 25%, 50%, 75%, 95%) summarising a posterior distribution. -/
structure PosteriorQuantiles where
  q05 : Rat
  q25 : Rat
  q50 : Rat
  q75 : Rat
  q95 : Rat

/-- the posterior of a stock quantity in the last year analysed divided by the same quantity
    at maximum sustainable yield. The type says which quantity it is, so that a ratio of
    catches cannot be taken for a ratio of biomasses. -/
structure RatioToMSY (quantity : StockQuantity) where
  quantiles : PosteriorQuantiles

/-- a management action that sets fishing effort when a new fleet may join a current one. -/
structure FleetEffortScenario where
  currentFleetChangePercent : Int  -- change of the current fleet's effort, in percent of its base effort
  newFleetDays              : Nat  -- fishing days allowed to the new fleet in each year

/-- an outcome tabulated for one fleet effort scenario. -/
structure ScenarioOutcome (α : Type) where
  scenario : FleetEffortScenario
  outcome  : α

/-- a table cell exactly as printed, for columns that mix numbers with the mark `0 +`.
    Unlike a plain `Rat`, it keeps the mark apart from a printed zero. -/
inductive PrintedCell where
  /-- a printed number -/
  | number (value : Rat)
  /-- the printed mark `0 +` -/
  | zeroPlus

/-- an upper bound for the value behind a printed cell, where `step` is one unit of the last
    decimal place printed in the column. A printed number is exceeded by at most one step,
    whether it was rounded or cut off; `0 +` is read as a value too small to be printed as
    one step. -/
def PrintedCell.upper (c : PrintedCell) (step : Rat) : Rat :=
  match c with
  | .number v => v + step
  | .zeroPlus => step

/-- the scenario that keeps the current fleet's effort and admits no new fleet. -/
abbrev FleetEffortScenario.IsStatusQuo (s : FleetEffortScenario) : Prop :=
  s.currentFleetChangePercent = 0 ∧ s.newFleetDays = 0

/-- the scenario allows the new fleet some fishing days, whatever happens to the current fleet. -/
abbrev FleetEffortScenario.IntroducesNewFleet (s : FleetEffortScenario) : Prop :=
  0 < s.newFleetDays

/-- a stock is under-exploited with respect to maximum sustainable yield: with posterior
    probability of at least about 95% its biomass is above, and its exploitation rate below,
    the value at MSY (read off the 5% and 95% quantiles), and the posterior median of its
    catch is below the catch at MSY. -/
abbrev UnderExploited (b : RatioToMSY .biomass) (e : RatioToMSY .exploitationRate)
    (c : RatioToMSY .totalCatch) : Prop :=
  1 < b.quantiles.q05 ∧ e.quantiles.q95 < 1 ∧ c.quantiles.q50 < 1

/-- the plain sense of "probably": a probability above one half. -/
abbrev MoreLikelyThanNot (p : Rat) : Prop :=
  (0.5 : Rat) < p

/-- the stock all records of this file are about. -/
private def swaoSkipjack : String :=
  "skipjack tuna (Katsuwonus pelamis) of the west Atlantic stock (west of the 30°W meridian), \
   treated by the authors as one management unit"

/-- how the posterior distribution was obtained. -/
private def assessmentMethod : String :=
  "Bayesian fit of a Schaefer biomass dynamic model with parameters r, k and q; only observation \
   error considered in the estimation; biomass of the first year set equal to carrying capacity k; \
   adaptive importance sampling followed by sampling importance resampling (AIS/SIR), close to \
   11,000 vectors gathered and 1,650 values in the final sample; relative entropy reached 0.98"

/-- what the posterior distribution is conditional on. -/
private def assessmentConditions : String :=
  "posterior under the informative prior: three dimensional student distribution for \
   (log r, log k, log q) with 9 degrees of freedom, mean (-1.3, 11, -9.3) and covariance diagonal \
   (0.16, 0.16, 0.16); inverse-gamma prior for the observation variance; catchability q assumed \
   approximately constant"

/-- the data behind the fit. -/
private def assessmentData : String :=
  "annual catches from landing reports, 1958 to 2005 with some years not available, and \
   standardized catch rates (tons/fishing day), 1983 to 2004 without 2000, estimated with \
   generalized linear models from commercial catch-per-unit-effort; the paper's Table I, which \
   cites Paiva (1997), ICCAT (2006) and Andrade (2007)"

/-- what is left open about the last year analysed. -/
private def lastYearUnknowns : List String :=
  ["which calendar year LAST is: Table III says the last year analyzed, the results text gives \
    2005 for the biomass, and the discussion speaks of the last simulated year as 2006"]

/-- how the outcomes of the management actions were simulated. -/
private def projectionMethod : String :=
  "Monte Carlo projection with the Schaefer biomass dynamic model, simulated 1,650 times for each \
   management action from the posterior sample of r, k and q; catch is the sum over fleets of \
   effort times catchability times biomass; the ratio of purse-seine to bait-boat catchability is \
   drawn from a uniform distribution on (1, 4); half of the expected estimation variance is used \
   as process error variance and half as observation error variance"

/-- what the simulated outcomes hold for. -/
private def projectionConditions : String :=
  "horizon of T = 5 years after enforcement; 36 management actions, each a change (%) of bait-boat \
   effort (the current fleet) together with a constant number of purse-seine fishing days (the new \
   fleet) allowed in each year; base bait-boat effort is the average of catch divided by catch rate \
   over the most recent years (1995 and later); catchability assumed constant for both fleets; \
   informative prior"

/-- the data behind the projections. -/
private def projectionData : String :=
  "simulated, not observed; the posterior sample comes from the fit to the annual catches and \
   standardized catch rates of the paper's Table I"

/-- Table III: biomass in the last year analysed relative to biomass at MSY. -/
def Rc61ca649a10e0d58 : Record (ReportedFinding (RatioToMSY .biomass)) :=
  { value :=
      { subject := swaoSkipjack
        quantity := "BLAST/BMSY: biomass in the last year analysed divided by biomass at maximum \
          sustainable yield; 5%, 25%, median, 75% and 95% posterior quantiles"
        unit := "none (ratio)"
        method := assessmentMethod
        conditions := assessmentConditions
        data := assessmentData
        origin := .thisPaper "Table III"
        unknowns := lastYearUnknowns
        value := { quantiles :=
          { q05 := 1.36, q25 := 1.48, q50 := 1.55, q75 := 1.64, q95 := 1.77 } } }
    intake := W2100622689_intake }

/-- Table III: exploitation rate in the last year analysed relative to that at MSY. -/
def R29fc16b365df388a : Record (ReportedFinding (RatioToMSY .exploitationRate)) :=
  { value :=
      { subject := swaoSkipjack
        quantity := "ERLAST/ERMSY: exploitation rate in the last year analysed divided by \
          exploitation rate at maximum sustainable yield; 5%, 25%, median, 75% and 95% posterior \
          quantiles"
        unit := "none (ratio)"
        method := assessmentMethod
        conditions := assessmentConditions
        data := assessmentData
        origin := .thisPaper "Table III"
        unknowns := lastYearUnknowns
        value := { quantiles :=
          { q05 := 0.27, q25 := 0.42, q50 := 0.53, q75 := 0.63, q95 := 0.77 } } }
    intake := W2100622689_intake }

/-- Table III: catch in the last year analysed relative to catch at MSY. -/
def R1af958af5eacc978 : Record (ReportedFinding (RatioToMSY .totalCatch)) :=
  { value :=
      { subject := swaoSkipjack
        quantity := "CLAST/CMSY: catch in the last year analysed divided by catch at maximum \
          sustainable yield; 5%, 25%, median, 75% and 95% posterior quantiles"
        unit := "none (ratio)"
        method := assessmentMethod
        conditions := assessmentConditions
        data := assessmentData
        origin := .thisPaper "Table III"
        unknowns := lastYearUnknowns
        value := { quantiles :=
          { q05 := 0.48, q25 := 0.69, q50 := 0.83, q75 := 0.92, q95 := 1.04 } } }
    intake := W2100622689_intake }

/-- Table IV, column C: expected mean annual catch under each of the 36 management actions. -/
def R8735c5f9073c869b : Record (ReportedFinding (List (ScenarioOutcome Rat))) :=
  { value :=
      { subject := swaoSkipjack ++ ", fished by the bait-boat fleet and a possible new purse-seine fleet"
        quantity := "C: expected mean of the annual catches of all fleets over 5 years"
        unit := "tons per year"
        method := projectionMethod
        conditions := projectionConditions
        data := projectionData
        origin := .thisPaper "Table IV, column C"
        unknowns := ["the simulation error of the expectations"]
        value :=
          [ ⟨⟨-20, 0⟩, 17876⟩, ⟨⟨-20, 600⟩, 22566⟩, ⟨⟨-20, 1200⟩, 26519⟩, ⟨⟨-20, 2100⟩, 31116⟩,
            ⟨⟨-15, 0⟩, 18806⟩, ⟨⟨-15, 600⟩, 23381⟩, ⟨⟨-15, 1200⟩, 27221⟩, ⟨⟨-15, 2100⟩, 31656⟩,
            ⟨⟨-10, 0⟩, 19715⟩, ⟨⟨-10, 600⟩, 24175⟩, ⟨⟨-10, 1200⟩, 27902⟩, ⟨⟨-10, 2100⟩, 32177⟩,
            ⟨⟨-5, 0⟩, 20603⟩, ⟨⟨-5, 600⟩, 24947⟩, ⟨⟨-5, 1200⟩, 28562⟩, ⟨⟨-5, 2100⟩, 32678⟩,
            ⟨⟨0, 0⟩, 21468⟩, ⟨⟨0, 600⟩, 25699⟩, ⟨⟨0, 1200⟩, 29202⟩, ⟨⟨0, 2100⟩, 33160⟩,
            ⟨⟨5, 0⟩, 22313⟩, ⟨⟨5, 600⟩, 26429⟩, ⟨⟨5, 1200⟩, 29821⟩, ⟨⟨5, 2100⟩, 33623⟩,
            ⟨⟨10, 0⟩, 23136⟩, ⟨⟨10, 600⟩, 27138⟩, ⟨⟨10, 1200⟩, 30419⟩, ⟨⟨10, 2100⟩, 34067⟩,
            ⟨⟨15, 0⟩, 23937⟩, ⟨⟨15, 600⟩, 27826⟩, ⟨⟨15, 1200⟩, 30998⟩, ⟨⟨15, 2100⟩, 34493⟩,
            ⟨⟨20, 0⟩, 24717⟩, ⟨⟨20, 600⟩, 28493⟩, ⟨⟨20, 1200⟩, 31556⟩, ⟨⟨20, 2100⟩, 34901⟩ ] }
    intake := W2100622689_intake }

/-- Table IV, column BF: biomass failure risk under each of the 36 management actions. -/
def Rb22722ee8f0663a5 : Record (ReportedFinding (List (ScenarioOutcome PrintedCell))) :=
  { value :=
      { subject := swaoSkipjack ++ ", fished by the bait-boat fleet and a possible new purse-seine fleet"
        quantity := "BF, biomass failure risk: probability that biomass falls and remains below the \
          biomass at maximum sustainable yield (BMSY) during three subsequent years"
        unit := "none (probability)"
        method := projectionMethod ++ "; BF is the proportion of simulated future biomass vectors \
          of length T in which at least three subsequent values of biomass were smaller than BMSY"
        conditions := projectionConditions
        data := projectionData
        origin := .thisPaper "Table IV, column BF"
        unknowns :=
          ["what the printed mark 0 + stands for; the numbers in the column have two decimals",
           "the simulation error of the proportions"]
        value :=
          [ ⟨⟨-20, 0⟩, .zeroPlus⟩, ⟨⟨-20, 600⟩, .zeroPlus⟩,
            ⟨⟨-20, 1200⟩, .zeroPlus⟩, ⟨⟨-20, 2100⟩, .number 0.01⟩,
            ⟨⟨-15, 0⟩, .zeroPlus⟩, ⟨⟨-15, 600⟩, .zeroPlus⟩,
            ⟨⟨-15, 1200⟩, .zeroPlus⟩, ⟨⟨-15, 2100⟩, .number 0.01⟩,
            ⟨⟨-10, 0⟩, .zeroPlus⟩, ⟨⟨-10, 600⟩, .zeroPlus⟩,
            ⟨⟨-10, 1200⟩, .zeroPlus⟩, ⟨⟨-10, 2100⟩, .number 0.01⟩,
            ⟨⟨-5, 0⟩, .zeroPlus⟩, ⟨⟨-5, 600⟩, .zeroPlus⟩,
            ⟨⟨-5, 1200⟩, .zeroPlus⟩, ⟨⟨-5, 2100⟩, .number 0.01⟩,
            ⟨⟨0, 0⟩, .zeroPlus⟩, ⟨⟨0, 600⟩, .zeroPlus⟩,
            ⟨⟨0, 1200⟩, .zeroPlus⟩, ⟨⟨0, 2100⟩, .number 0.01⟩,
            ⟨⟨5, 0⟩, .zeroPlus⟩, ⟨⟨5, 600⟩, .zeroPlus⟩,
            ⟨⟨5, 1200⟩, .number 0.01⟩, ⟨⟨5, 2100⟩, .number 0.01⟩,
            ⟨⟨10, 0⟩, .zeroPlus⟩, ⟨⟨10, 600⟩, .zeroPlus⟩,
            ⟨⟨10, 1200⟩, .number 0.01⟩, ⟨⟨10, 2100⟩, .number 0.01⟩,
            ⟨⟨15, 0⟩, .zeroPlus⟩, ⟨⟨15, 600⟩, .zeroPlus⟩,
            ⟨⟨15, 1200⟩, .number 0.01⟩, ⟨⟨15, 2100⟩, .number 0.01⟩,
            ⟨⟨20, 0⟩, .zeroPlus⟩, ⟨⟨20, 600⟩, .zeroPlus⟩,
            ⟨⟨20, 1200⟩, .number 0.01⟩, ⟨⟨20, 2100⟩, .number 0.01⟩ ] }
    intake := W2100622689_intake }

/-- "Because skipjack of the SWAO has been under-exploited increasing the catches by introducing
    purse-seine boats probably will not reduce too much the biomass."

    The three parts are: the stock is under-exploited; every evaluated action that introduces
    purse-seine boats raises the expected annual catch above the status quo; and under every such
    action it is more likely than not that the biomass is not reduced too much. "Reduced too much"
    is the paper's own criterion, biomass failure: biomass below BMSY during three subsequent
    years of the five projected. The paper's "because" is stated as the ground together with what
    is concluded from it; the theorem does not assert a causal law beyond that. -/
theorem W2100622689_claim :
    UnderExploited Rc61ca649a10e0d58.value.value R29fc16b365df388a.value.value
      R1af958af5eacc978.value.value ∧
    (∃ s ∈ R8735c5f9073c869b.value.value, s.scenario.IsStatusQuo ∧
      ∀ x ∈ R8735c5f9073c869b.value.value,
        x.scenario.IntroducesNewFleet → s.outcome < x.outcome) ∧
    (∀ x ∈ Rb22722ee8f0663a5.value.value,
      x.scenario.IntroducesNewFleet → MoreLikelyThanNot (1 - x.outcome.upper 0.01)) := by
  decide +kernel

end Organum
