import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R36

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


/-- How the ritual space was arranged in relation to nearby buildings or other ritual spaces. -/
inductive «LayoutsArrangement» where
  /-- Freestanding temple -/
  | «freestandingTemple»
  /-- Several ritual spaces relocated together -/
  | «severalRitualSpacesRelocatedTogether»
  /-- Part of a multistory building -/
  | «partOfAMultistoryBuilding»
  /-- Tucked into surrounding development -/
  | «tuckedIntoSurroundingDevelopment»
  /-- Other arrangement -/
  | «otherArrangement»
  deriving DecidableEq, Repr

/-- The direction along which sites with this arrangement were most spread out. -/
inductive «LayoutsDistributionAxis» where
  /-- North–south -/
  | «northSouth»
  /-- East–west -/
  | «eastWest»
  /-- Southwest–northeast -/
  | «southwestNortheast»
  /-- Northwest–southeast -/
  | «northwestSoutheast»
  /-- No clear direction -/
  | «noClearDirection»
  deriving DecidableEq, Repr

/-- one of: The physical arrangements recorded for rebuilt ritual spaces. -/
structure «LayoutsItem» where
  /-- How the ritual space was arranged in relation to nearby buildings or other ritual spaces. -/
  «arrangement» : «LayoutsArrangement»
  /-- The number of sites recorded with this arrangement, in sites. -/
  «siteCount» : Option (Rat)
  /-- The direction along which sites with this arrangement were most spread out. -/
  «distributionAxis» : Option («LayoutsDistributionAxis»)
  /-- The measured spatial correlation for sites with this arrangement, in Moran’s I units. -/
  «spatialCorrelation» : Option (Rat)
  deriving DecidableEq, Repr

/-- The direction along which ritual spaces across the island were most spread out. -/
inductive «OverallAxis» where
  /-- North–south -/
  | «northSouth»
  /-- East–west -/
  | «eastWest»
  /-- Southwest–northeast -/
  | «southwestNortheast»
  /-- Northwest–southeast -/
  | «northwestSoutheast»
  /-- No clear direction -/
  | «noClearDirection»
  deriving DecidableEq, Repr

/-- The geographic unit used to compare site patterns with local development. -/
inductive «ComparisonUnit» where
  /-- Grid cell -/
  | «gridCell»
  /-- Neighborhood -/
  | «neighborhood»
  /-- Subdistrict -/
  | «subdistrict»
  /-- Land parcel -/
  | «landParcel»
  /-- Area around each site -/
  | «areaAroundEachSite»
  /-- Other unit -/
  | «otherUnit»
  deriving DecidableEq, Repr

/-- How the study recorded urban renewal in each area. -/
inductive «RenewalMeasure» where
  /-- Presence of a renewal project -/
  | «presenceOfARenewalProject»
  /-- Number of renewal projects -/
  | «numberOfRenewalProjects»
  /-- Share of land under renewal -/
  | «shareOfLandUnderRenewal»
  /-- Distance to a renewal project -/
  | «distanceToARenewalProject»
  /-- Other measure -/
  | «otherMeasure»
  /-- Not recorded -/
  | «notRecorded»
  deriving DecidableEq, Repr

/-- A study of rebuilt ritual spaces on Xiamen Island that describes their physical layouts, maps where each type occurs and reports how those patterns relate to local development. -/
structure Answer where
  /-- The calendar year the inventory of existing ritual spaces was completed. -/
  «inventoryYear» : Option (Rat)
  /-- The number of existing ritual spaces identified on the island, in sites. -/
  «inventorySize» : Rat
  /-- The first calendar year covered by the reconstruction histories. -/
  «historyStart» : Rat
  /-- The number of sites whose reconstruction histories were analyzed, in sites. -/
  «sitesStudied» : Rat
  /-- Whether researchers visited ritual spaces in person. -/
  «fieldVisits» : Option (Bool)
  /-- Whether researchers used historical maps to trace changes at the sites. -/
  «historicalMaps» : Option (Bool)
  /-- The physical arrangements recorded for rebuilt ritual spaces. -/
  «layouts» : List «LayoutsItem»
  /-- The direction along which ritual spaces across the island were most spread out. -/
  «overallAxis» : Option («OverallAxis»)
  /-- The search radius used to map concentrations of ritual spaces, in meters. -/
  «densityRadius» : Option (Rat)
  /-- The geographic unit used to compare site patterns with local development. -/
  «comparisonUnit» : Option («ComparisonUnit»)
  /-- How the study recorded urban renewal in each area. -/
  «renewalMeasure» : Option («RenewalMeasure»)
  /-- Whether the study compared the distribution of ritual spaces with local population figures. -/
  «populationData» : Option (Bool)
  /-- Whether the study measured how pairs of local development factors jointly related to the distribution of ritual spaces. -/
  «combinedFactors» : Option (Bool)
  deriving DecidableEq, Repr

/-- this arrangement is really among the recorded ones (not listed with zero sites). -/
def hasKind (a : Answer) (k : LayoutsArrangement) : Bool :=
  a.layouts.any (fun l => (l.arrangement == k) && (ifStated l.siteCount (fun n => decide (n ≥ 1))))

/-- how many of the four named arrangements are recorded. -/
def namedKinds (a : Answer) : Nat :=
  howMany [
    hasKind a .freestandingTemple,
    hasKind a .severalRitualSpacesRelocatedTogether,
    hasKind a .partOfAMultistoryBuilding,
    hasKind a .tuckedIntoSurroundingDevelopment]

/-- every arrangement has its number of sites. -/
def allCountsStated (a : Answer) : Bool :=
  a.layouts.all (fun l => !(missing l.siteCount))

/-- no arrangement has its number of sites. -/
def noCountStated (a : Answer) : Bool :=
  a.layouts.all (fun l => missing l.siteCount)

/-- the sites of all arrangements together. -/
def countTotal (a : Answer) : Rat :=
  sumOf (a.layouts.map (fun l => l.siteCount.getD 0))

/-- the sites under "other arrangement". -/
def otherTotal (a : Answer) : Rat :=
  sumOf ((a.layouts.filter (fun l => l.arrangement == .otherArrangement)).map
    (fun l => l.siteCount.getD 0))

/-- two different arrangements that share a fact by which they can be compared. -/
def comparablePair (x y : LayoutsItem) : Bool :=
  (!(x.arrangement == y.arrangement)) &&
  (((!(missing x.siteCount)) && (!(missing y.siteCount))) ||
   ((!(missing x.distributionAxis)) && (!(missing y.distributionAxis))) ||
   ((!(missing x.spatialCorrelation)) && (!(missing y.spatialCorrelation))))

def accepts (a : Answer) : Bool :=
  -- the inventory is too old to show today's ritual spaces, or lies in the future
  let inventoryWrongTime : Bool :=
    !(ifStated a.inventoryYear (fun y => within 2003 2027 y))
  -- so few sites that most of the island's temples and shrines are plainly missing
  let inventoryTooSmall : Bool := decide (a.inventorySize < 22)
  -- more ritual spaces than the island can believably hold
  let inventoryImpossible : Bool := decide (a.inventorySize > 1500)
  -- the first decade or more after 1980 is left out
  let startsTooLate : Bool := decide (a.historyStart ≥ 1990)
  -- too few histories to show types and patterns over the island
  let tooFewHistories : Bool := decide (a.sitesStudied < 12)
  -- only a sliver of the known sites was traced: it says nothing about the island
  let sliverOfInventory : Bool :=
    decide (a.sitesStudied < (1/20 : Rat) * a.inventorySize)
  -- neither visits nor old maps: nothing supports the rebuilding histories
  let noEvidence : Bool :=
    (a.fieldVisits == some false) && (a.historicalMaps == some false)
  -- fewer than two named forms: the reader does not learn how the spaces were adapted
  let noVarietyOfForms : Bool := decide (namedKinds a < 2)
  -- nearly all sites are lumped under an unexplained "other"
  let mostlyUnexplained : Bool :=
    (allCountsStated a) && (decide (otherTotal a > (3/4 : Rat) * countTotal a))
  -- the types are only named: nothing says how common each is or where it occurs
  let typesNotComparable : Bool :=
    !(a.layouts.any (fun x => a.layouts.any (fun y => comparablePair x y)))
  -- only a handful of sites was put into types at all
  let hardlyAnyClassified : Bool :=
    (allCountsStated a) && (decide (countTotal a < 12))
  -- Moran's I far outside its possible range
  let impossibleCorrelation : Bool :=
    a.layouts.any (fun l =>
      !(ifStated l.spatialCorrelation (fun r => within (-(3/2 : Rat)) (3/2 : Rat) r)))
  -- each site is its own dot, or the whole island is one blob
  let uselessRadius : Bool :=
    !(ifStated a.densityRadius (fun r => within 120 5000 r))
  -- nothing about the changing city: no renewal, no population, no development factors
  let noLinkToCity : Bool :=
    ((a.renewalMeasure == some .notRecorded) || (missing a.renewalMeasure)) &&
    (!(a.populationData == some true)) &&
    (!(a.combinedFactors == some true))
  -- too much is left unsaid about how the study was made
  let tooMuchMissing : Bool :=
    decide (howMany [
      missing a.inventoryYear,
      missing a.fieldVisits,
      missing a.historicalMaps,
      missing a.densityRadius,
      missing a.comparisonUnit,
      missing a.renewalMeasure,
      noCountStated a] ≥ 4)
  -- weaknesses that are forgiven alone
  let tooManyWeaknesses : Bool :=
    decide (weight [
      -- a thin sample of the island's sites
      ((decide (a.sitesStudied < 25)) ||
        (decide (a.sitesStudied < (1/10 : Rat) * a.inventorySize)), 2),
      -- histories with doubtful sources: neither visits nor old maps are confirmed
      ((!(a.fieldVisits == some true)) && (!(a.historicalMaps == some true)), 2),
      -- renewal, the most obvious part of the changing city, was not recorded
      (a.renewalMeasure == some .notRecorded, 1),
      -- only two named forms
      (decide (namedKinds a ≤ 2), 1),
      -- a good part of the period is missing at one of its ends
      ((decide (a.historyStart ≥ 1986)) ||
        (!(ifStated a.inventoryYear (fun y => decide (y ≥ 2009)))), 1),
      -- the numbers of sites do not fit together
      ((decide (a.sitesStudied > (3/2 : Rat) * a.inventorySize)) ||
        (decide (countTotal a > (3/2 : Rat) * a.inventorySize)) ||
        ((allCountsStated a) && (decide (countTotal a < (1/3 : Rat) * a.sitesStudied))), 1)
      ] ≥ 4)
  !(inventoryWrongTime || inventoryTooSmall || inventoryImpossible || startsTooLate ||
    tooFewHistories || sliverOfInventory || noEvidence || noVarietyOfForms ||
    mostlyUnexplained || typesNotComparable || hardlyAnyClassified ||
    impossibleCorrelation || uselessRadius || noLinkToCity || tooMuchMissing ||
    tooManyWeaknesses)

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «inventoryYear» := some ((2022 : Rat)), «inventorySize» := (380 : Rat), «historyStart» := (1978 : Rat), «sitesStudied» := (150 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((42 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((8 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((21 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((49 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((18 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((17 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((54 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((7 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«otherArrangement», «siteCount» := some ((15 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«noClearDirection»), «spatialCorrelation» := some ((1 / 25 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«eastWest»), «densityRadius» := some ((800 : Rat)), «comparisonUnit» := some («ComparisonUnit».«gridCell»), «renewalMeasure» := some («RenewalMeasure».«numberOfRenewalProjects»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2019 : Rat)), «inventorySize» := (183 : Rat), «historyStart» := (1978 : Rat), «sitesStudied» := (126 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((58 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((7 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((33 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((17 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((9 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((27 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((23 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1500 : Rat)), «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«otherMeasure»), «populationData» := some (true), «combinedFactors» := some (true) } : Answer),
   ({ «inventoryYear» := some ((2024 : Rat)), «inventorySize» := (224 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (224 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (false), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((51 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((31 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((33 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((27 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((28 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((9 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((112 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((21 / 50 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«northwestSoutheast»), «densityRadius» := some ((750 : Rat)), «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«shareOfLandUnderRenewal»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2024 : Rat)), «inventorySize» := (268 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (96 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((4 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((13 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((7 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((11 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((600 : Rat)), «comparisonUnit» := some («ComparisonUnit».«areaAroundEachSite»), «renewalMeasure» := some («RenewalMeasure».«presenceOfARenewalProject»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := none, «inventorySize» := (268 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (64 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((14 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((21 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((11 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((51 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((9 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((3 / 20 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((30 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((13 / 50 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := none, «comparisonUnit» := some («ComparisonUnit».«neighborhood»), «renewalMeasure» := some («RenewalMeasure».«numberOfRenewalProjects»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := none, «inventorySize» := (345 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (125 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((17 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((9 / 20 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((1 / 5 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((7 / 25 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«numberOfRenewalProjects»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2022 : Rat)), «inventorySize» := (295 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (218 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((103 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((19 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((44 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((31 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((31 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((7 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((40 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«noClearDirection»), «spatialCorrelation» := some ((1 / 20 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1100 : Rat)), «comparisonUnit» := some («ComparisonUnit».«gridCell»), «renewalMeasure» := some («RenewalMeasure».«presenceOfARenewalProject»), «populationData» := some (false), «combinedFactors» := some (true) } : Answer),
   ({ «inventoryYear» := some ((2020 : Rat)), «inventorySize» := (458 : Rat), «historyStart» := (1979 : Rat), «sitesStudied» := (210 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((62 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((39 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((31 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((53 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((27 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((11 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((74 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((3 / 10 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«otherArrangement», «siteCount» := some ((16 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«noClearDirection»), «spatialCorrelation» := some ((2 / 25 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«eastWest»), «densityRadius» := some ((2000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«gridCell»), «renewalMeasure» := some («RenewalMeasure».«otherMeasure»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2021 : Rat)), «inventorySize» := (198 : Rat), «historyStart» := (1975 : Rat), «sitesStudied» := (198 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((84 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((21 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((42 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((7 / 20 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((33 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((3 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((31 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((4 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«otherArrangement», «siteCount» := some ((8 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«noClearDirection»), «spatialCorrelation» := some ((3 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«northSouth»), «densityRadius» := some ((800 : Rat)), «comparisonUnit» := some («ComparisonUnit».«neighborhood»), «renewalMeasure» := some («RenewalMeasure».«numberOfRenewalProjects»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2023 : Rat)), «inventorySize» := (286 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (224 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((112 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((8 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((36 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((41 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((29 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((9 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((47 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((27 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«gridCell»), «renewalMeasure» := some («RenewalMeasure».«shareOfLandUnderRenewal»), «populationData» := some (true), «combinedFactors» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «inventoryYear» := some ((2023 : Rat)), «inventorySize» := (360 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (145 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((40 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((33 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((25 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((12 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((28 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((19 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((52 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((31 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := none, «renewalMeasure» := some («RenewalMeasure».«notRecorded»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2023 : Rat)), «inventorySize» := (320 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (5 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((3 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((2 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»)], «overallAxis» := none, «densityRadius» := none, «comparisonUnit» := some («ComparisonUnit».«neighborhood»), «renewalMeasure» := some («RenewalMeasure».«presenceOfARenewalProject»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2024 : Rat)), «inventorySize» := (301 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (227 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((94 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((49 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((37 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((47 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := none } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((25000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«otherUnit»), «renewalMeasure» := some («RenewalMeasure».«presenceOfARenewalProject»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2022 : Rat)), «inventorySize» := (315 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (115 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«otherArrangement», «siteCount» := some ((115 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((6 / 25 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«eastWest»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«shareOfLandUnderRenewal»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := none, «inventorySize» := (243 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (158 : Rat), «fieldVisits» := none, «historicalMaps» := none, «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := none, «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := none } : «LayoutsItem»)], «overallAxis» := none, «densityRadius» := none, «comparisonUnit» := none, «renewalMeasure» := none, «populationData» := none, «combinedFactors» := none } : Answer),
   ({ «inventoryYear» := some ((2021 : Rat)), «inventorySize» := (236 : Rat), «historyStart» := (1978 : Rat), «sitesStudied» := (172 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((75 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((36 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((27 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((34 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := none, «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«numberOfRenewalProjects»), «populationData» := some (true), «combinedFactors» := some (true) } : Answer),
   ({ «inventoryYear» := some ((2023 : Rat)), «inventorySize» := (340 : Rat), «historyStart» := (2012 : Rat), «sitesStudied» := (120 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((32 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((7 / 20 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((20 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((13 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((24 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((21 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((44 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((29 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«subdistrict»), «renewalMeasure» := some («RenewalMeasure».«shareOfLandUnderRenewal»), «populationData» := some (true), «combinedFactors» := some (true) } : Answer),
   ({ «inventoryYear» := some ((2023 : Rat)), «inventorySize» := (248 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (1 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((1 : Rat)), «distributionAxis» := none, «spatialCorrelation» := none } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((850 : Rat)), «comparisonUnit» := some («ComparisonUnit».«landParcel»), «renewalMeasure» := some («RenewalMeasure».«presenceOfARenewalProject»), «populationData» := some (true), «combinedFactors» := some (false) } : Answer),
   ({ «inventoryYear» := some ((2024 : Rat)), «inventorySize» := (276 : Rat), «historyStart» := (2015 : Rat), «sitesStudied» := (148 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((56 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((23 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((32 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((37 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((28 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((4 / 25 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((32 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((21 / 100 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := some («ComparisonUnit».«gridCell»), «renewalMeasure» := some («RenewalMeasure».«shareOfLandUnderRenewal»), «populationData» := some (true), «combinedFactors» := some (true) } : Answer),
   ({ «inventoryYear» := some ((2024 : Rat)), «inventorySize» := (282 : Rat), «historyStart» := (1980 : Rat), «sitesStudied» := (216 : Rat), «fieldVisits» := some (true), «historicalMaps» := some (true), «layouts» := [({ «arrangement» := «LayoutsArrangement».«freestandingTemple», «siteCount» := some ((99 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«southwestNortheast»), «spatialCorrelation» := some ((17 / 50 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«severalRitualSpacesRelocatedTogether», «siteCount» := some ((41 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«eastWest»), «spatialCorrelation» := some ((39 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«partOfAMultistoryBuilding», «siteCount» := some ((30 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northSouth»), «spatialCorrelation» := some ((13 / 100 : Rat)) } : «LayoutsItem»), ({ «arrangement» := «LayoutsArrangement».«tuckedIntoSurroundingDevelopment», «siteCount» := some ((46 : Rat)), «distributionAxis» := some («LayoutsDistributionAxis».«northwestSoutheast»), «spatialCorrelation» := some ((6 / 25 : Rat)) } : «LayoutsItem»)], «overallAxis» := some («OverallAxis».«southwestNortheast»), «densityRadius» := some ((1000 : Rat)), «comparisonUnit» := none, «renewalMeasure» := some («RenewalMeasure».«notRecorded»), «populationData» := some (false), «combinedFactors» := some (false) } : Answer)]

/-- How have traditional ritual spaces on Xiamen Island been rebuilt to fit into the changing city since 1980? -/
def tried : Organum.Spec.Tried :=
  ⟨"How have traditional ritual spaces on Xiamen Island been rebuilt to fit into the changing city since 1980?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R36.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R36
