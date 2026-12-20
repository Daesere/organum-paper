import Organum.Core
import Organum.W2161813623

namespace Organum

/-- how this file came in. -/
def W3156691266_intake : Intake :=
  { source := "sha256:421986d23d9e243d418ac7e188469d53cade396ec4c7d7c456efca65323b5dd7", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+c6e56062954c", submitter := "organum-reader" }

/-- The unit in which a source prints a land area. -/
inductive LandAreaUnit where
  /-- hectares. -/
  | hectares
  /-- millions of hectares. -/
  | millionHectares
  deriving Repr, DecidableEq

/-- How many hectares one unit of land area is. -/
def LandAreaUnit.inHectares : LandAreaUnit → Rat
  | .hectares => 1
  | .millionHectares => 1000000

/-- A reported estimate of the area of some land. It differs from `ArmSummary`,
    which is a mean over replicate units of an experiment: this is one area of
    one territory, with no experiment and no arms. -/
structure LandAreaEstimate where
  /-- the paper's own estimate, or one taken from a cited work. -/
  origin : ReportOrigin
  /-- what land the area is said to be the area of. -/
  landMeasured : String
  /-- the territory the estimate covers. -/
  territory : String
  /-- how it was obtained; `none` if the source does not say. -/
  method : Option String
  /-- the number as printed, in `unit`. -/
  amount : Rat
  /-- the unit of `amount`. -/
  unit : LandAreaUnit
  /-- the standard error in `unit`; `none` if not given. -/
  standardError : Option Rat

/-- The estimated area converted to hectares. -/
def LandAreaEstimate.hectares (e : LandAreaEstimate) : Rat :=
  e.amount * e.unit.inHectares

/-- The number `x` is printed as `printed` when numbers are rounded to
    multiples of `place`: it lies within half a place of the printed number. -/
abbrev PrintsAsAtPlace (place x printed : Rat) : Prop :=
  printed - place / 2 ≤ x ∧ x ≤ printed + place / 2

/-- The total area of the territories in `parts` is estimated at `ha` hectares:
    `whole` gives that area, and it is a total of the parts as printed, meaning
    that some unrounded areas print as the parts and their sum prints as the
    whole. `place` is the last printed place, in hectares. No closeness is
    required beyond what rounding to the printed place allows. -/
def EstimatedTotalArea (place : Rat) (whole : LandAreaEstimate)
    (parts : List LandAreaEstimate) (ha : Rat) : Prop :=
  whole.hectares = ha ∧
  ∃ xs : List Rat,
    xs.length = parts.length ∧
    (∀ p ∈ xs.zip parts, PrintsAsAtPlace place p.1 p.2.hectares) ∧
    PrintsAsAtPlace place (xs.foldr (fun a s => a + s) 0) whole.hectares

/-- What the paper says of how its areas were obtained, and what it leaves open. -/
def W3156691266_areaMethod : String :=
  "calculated in ArcGIS from shapefiles of forest regions and forestries and from land category shares in the State Forest Inventory database; whether the printed area is the shapefile area of the regions or the sum of their biotope areas is not stated"

/-- One row of the area column of the paper's table of forest regions. The
    column is headed only as area, so the kind of land is left open. -/
def W3156691266_regionArea (region : String) (amount : Rat) : LandAreaEstimate :=
  { origin := ReportOrigin.thisPaper
    landMeasured := "area listed for the forest region; whether it counts only forest land is not stated in the table"
    territory := region
    method := some W3156691266_areaMethod
    amount := amount
    unit := LandAreaUnit.millionHectares
    standardError := none }

/-- The estimate as the abstract gives it: forest area for the forest regions. -/
def Rf3a0c8f2ff1b18f8 : Record LandAreaEstimate :=
  { value :=
      { origin := ReportOrigin.thisPaper
        landMeasured := "forest area"
        territory := "the studied forest regions in the European part of Russia"
        method := some W3156691266_areaMethod
        amount := 181.13
        unit := LandAreaUnit.millionHectares
        standardError := none }
    intake := W3156691266_intake }

/-- The estimate as the results give it: total area of forest lands. -/
def Rda6843e016c1a1d5 : Record LandAreaEstimate :=
  { value :=
      { origin := ReportOrigin.thisPaper
        landMeasured := "total area of forest lands"
        territory := "the studied forest cover lands in the European part of Russia"
        method := some W3156691266_areaMethod
        amount := 181.13
        unit := LandAreaUnit.millionHectares
        standardError := none }
    intake := W3156691266_intake }

/-- The same figure where the paper compares it with earlier work: there it is
    called the area of the forest regions, not the forest area within them. -/
def Redb9c497ddbdc0ff : Record LandAreaEstimate :=
  { value :=
      { origin := ReportOrigin.thisPaper
        landMeasured := "area of the forest regions"
        territory := "the European part of Russia"
        method := some W3156691266_areaMethod
        amount := 181.13
        unit := LandAreaUnit.millionHectares
        standardError := none }
    intake := W3156691266_intake }

/-- The total row of the area column of the table of forest regions. -/
def R44f0713de1fad52e : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "total of the listed forest regions" 181.13
    intake := W3156691266_intake }

/-- Area listed for the tundra. -/
def R4c4230fad15419a8 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "tundra" 0.24
    intake := W3156691266_intake }

/-- Area listed for the tundra forests and sparse taiga. -/
def R7c06ca5d73228291 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "tundra forests and sparse taiga" 23.38
    intake := W3156691266_intake }

/-- Area listed for the north taiga. -/
def R0712fc733170f28c : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "north taiga" 35.09
    intake := W3156691266_intake }

/-- Area listed for the middle taiga. -/
def R642376170a870508 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "middle taiga" 31.91
    intake := W3156691266_intake }

/-- Area listed for the south taiga. -/
def R4ac6bb3d7fbf64af : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "south taiga" 17.79
    intake := W3156691266_intake }

/-- Area listed for the coniferous-deciduous forests. -/
def R17c7d45636bd5668 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "coniferous-deciduous forest" 23.01
    intake := W3156691266_intake }

/-- Area listed for the forest-steppe. -/
def Rb2e0da6c17f0fbf4 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "forest-steppe" 4.98
    intake := W3156691266_intake }

/-- Area listed for the steppe. -/
def R0394c2c3a38058ff : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "steppe" 2.51
    intake := W3156691266_intake }

/-- Area listed for the North Caucasian mountain region. -/
def R5bace22884171d0f : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "North Caucasian mountain region" 2.23
    intake := W3156691266_intake }

/-- Area listed for the North Ural. -/
def Rcc1296af4a456f4c : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "North Ural" 12.46
    intake := W3156691266_intake }

/-- Area listed for the Central Ural. -/
def R824691ceb61ab831 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "Central Ural" 19.69
    intake := W3156691266_intake }

/-- Area listed for the South Ural. -/
def R1ad62c0d1c325fe7 : Record LandAreaEstimate :=
  { value := W3156691266_regionArea "South Ural" 7.83
    intake := W3156691266_intake }

/-- The forest regions the claim speaks of, as the paper's table lists them. -/
def W3156691266_regions : List LandAreaEstimate :=
  [ R4c4230fad15419a8.value, R7c06ca5d73228291.value, R0712fc733170f28c.value,
    R642376170a870508.value, R4ac6bb3d7fbf64af.value, R17c7d45636bd5668.value,
    Rb2e0da6c17f0fbf4.value, R0394c2c3a38058ff.value, R5bace22884171d0f.value,
    Rcc1296af4a456f4c.value, R824691ceb61ab831.value, R1ad62c0d1c325fe7.value ]

/-- The claim: the forest area in the European part of Russia for these forest
    regions is estimated at 181.13 million hectares. The estimate is the one
    the paper states, taken as the total over the regions its table lists. The
    printed regional areas add up to 181.12 million hectares, so the total is
    read at the printed precision of 0.01 million (10000) hectares. -/
theorem W3156691266_claim :
    EstimatedTotalArea 10000 Rf3a0c8f2ff1b18f8.value W3156691266_regions
      (181.13 * 1000000) := by
  unfold EstimatedTotalArea
  refine ⟨?_, [244000, 23384000, 35090000, 31910000, 17790000, 23010000,
    4980000, 2510000, 2230000, 12460000, 19690000, 7830000], ?_⟩
  · decide +kernel
  · decide +kernel

end Organum
