import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R36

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

/-- An entry counts if its number of sites is missing or at least 1. -/
def entryCounts (x : LayoutsItem) : Bool :=
  missingOr x.siteCount (fun (n : Rat) => decide (1 ≤ n))

/-- A named arrangement is everything except "other arrangement". -/
def isNamedArrangement (x : LayoutsItem) : Bool :=
  !(x.arrangement == LayoutsArrangement.otherArrangement)

/-- One of the three arrangements that show how spaces were fitted into the city. -/
def isFittedArrangement (x : LayoutsItem) : Bool :=
  (x.arrangement == LayoutsArrangement.severalRitualSpacesRelocatedTogether)
  || (x.arrangement == LayoutsArrangement.partOfAMultistoryBuilding)
  || (x.arrangement == LayoutsArrangement.tuckedIntoSurroundingDevelopment)

/-- The entry gives a number of sites, a direction or a spatial correlation, whatever the value. -/
def saysSomething (x : LayoutsItem) : Bool :=
  x.siteCount.isSome || x.distributionAxis.isSome || x.spatialCorrelation.isSome

/-- The entries of the list that count. -/
def countingLayouts (a : Answer) : List LayoutsItem :=
  a.layouts.filter (fun x => entryCounts x)

/-- The sum of the site counts over all entries with a named arrangement. -/
def namedSiteTotal (a : Answer) : Rat :=
  total ((a.layouts.filter (fun x => isNamedArrangement x)).map (fun x => x.siteCount.getD 0))

/-- Rule 1: expects at least two different arrangements among the entries that count,
at least one of them fitted into the city. -/
def waysOfRebuildingShown (a : Answer) : Bool :=
  decide (2 ≤ howManyDifferent ((countingLayouts a).map (fun x => x.arrangement)))
  && ((countingLayouts a).any (fun x => isFittedArrangement x))

/-- Rule 2: expects at least one named entry that counts to say something about its type. -/
def typesDescribed (a : Answer) : Bool :=
  (countingLayouts a).any (fun x => isNamedArrangement x && saysSomething x)

/-- Rule 3: if every entry gives its number of sites, expects the named entries
to add up to at least half of the sites studied. -/
def mostSitesDescribed (a : Answer) : Bool :=
  (!(a.layouts.all (fun x => x.siteCount.isSome)))
  || decide (a.sitesStudied ≤ 2 * namedSiteTotal a)

/-- Rule 4: expects the histories to start from 1900 to 1992. -/
def startsAtRightTime (a : Answer) : Bool :=
  within 1900 1992 a.historyStart

/-- Rule 5: expects the inventory year, if given, to be from 2000 to 2027
and at least 15 years after the start of the histories. -/
def reachesFarEnough (a : Answer) : Bool :=
  missingOr a.inventoryYear
    (fun (y : Rat) => within 2000 2027 y && decide (15 ≤ y - a.historyStart))

/-- Rule 6: expects at least 8 sites with analyzed histories. -/
def enoughHistories (a : Answer) : Bool :=
  decide (8 ≤ a.sitesStudied)

/-- Rule 7: expects an inventory of 15 to 2000 sites. -/
def inventoryFitsIsland (a : Answer) : Bool :=
  within 15 2000 a.inventorySize

/-- Rule 8: expects that field visits and historical maps are not both given as false. -/
def historiesHaveBasis (a : Answer) : Bool :=
  !((a.fieldVisits == some false) && (a.historicalMaps == some false))

/-- Rule 9: expects an inventory year, or else field visits or historical maps given as true. -/
def datedOrExplained (a : Answer) : Bool :=
  a.inventoryYear.isSome
  || (a.fieldVisits == some true)
  || (a.historicalMaps == some true)

/-- Rule 10: expects a recorded renewal measure, population data or combined factors. -/
def changingCityPresent (a : Answer) : Bool :=
  (knownAnd a.renewalMeasure (fun (m : RenewalMeasure) => !(m == RenewalMeasure.notRecorded)))
  || (a.populationData == some true)
  || (a.combinedFactors == some true)

/-- Accepts an answer exactly when all ten rules are met. -/
def accepts (a : Answer) : Bool :=
  waysOfRebuildingShown a
  && typesDescribed a
  && mostSitesDescribed a
  && startsAtRightTime a
  && reachesFarEnough a
  && enoughHistories a
  && inventoryFitsIsland a
  && historiesHaveBasis a
  && datedOrExplained a
  && changingCityPresent a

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
  ⟨"How have traditional ritual spaces on Xiamen Island been rebuilt to fit into the changing city since 1980?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R36.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R36
