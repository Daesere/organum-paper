import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W3156691266_intake : Intake :=
  { source := "sha256:421986d23d9e243d418ac7e188469d53cade396ec4c7d7c456efca65323b5dd7", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+e0a4052b0711", submitter := "organum-reader" }

/-- units in which an area of land is reported. -/
inductive LandAreaUnit where
  | hectare
  | millionHectares
  deriving DecidableEq, Repr

/-- the size of a land area unit in hectares. -/
def LandAreaUnit.inHectares : LandAreaUnit → Rat
  | .hectare         => 1
  | .millionHectares => 1000000

/-- an area of land as estimated by a source: which land, in which territory, the
    amount with its unit, and the standard error if one is given. Unlike
    `LandAreaBreakdown`, it is a single figure and lists no parts. -/
structure LandAreaEstimate where
  land          : String
  territory     : String
  amount        : Rat
  unit          : LandAreaUnit
  standardError : Option Rat
  source        : StatedSource

/-- a table of land areas by named part of a territory, with the total the table
    itself prints. The printed total is kept as stated and need not equal the sum
    of the printed parts. Unlike `BatteryComparison`, the entries are parts of one
    whole, so adding them up has a meaning. -/
structure LandAreaBreakdown where
  land        : String
  territory   : String
  parts       : List (String × Rat)
  statedTotal : Rat
  unit        : LandAreaUnit
  selection   : String
  source      : StatedSource

/-- areas of the forest regions of the European-Ural part of Russia, with the
    total printed in the same column. The region names are the table's labels. -/
def R7d1b2062ee3645c9 : Record LandAreaBreakdown :=
  { value :=
      { land := "area of each forest region, in the column headed area"
        territory := "European-Ural part of Russia"
        parts :=
          [ ("Tundra", 0.24),
            ("Area of tundra forests and sparse taiga", 23.38),
            ("North taiga area", 35.09),
            ("Middle taiga area", 31.91),
            ("South taiga area", 17.79),
            ("Coniferous-deciduous forest area", 23.01),
            ("Forest-steppe area", 4.98),
            ("Steppe area", 2.51),
            ("North Caucasian mountain area", 2.23),
            ("North Ural area", 12.46),
            ("Central Ural area", 19.69),
            ("South Ural area", 7.83) ]
        statedTotal := 181.13
        unit := .millionHectares
        selection := "forest regions with boundaries set by a ministry order; the paper says the territory is represented by 13 forest regions, and that data for the desert region are absent from its database; the table has no row for a desert region"
        source :=
          { place := "table of carbon stocks in the soil layers of forest regions"
            cited := []
            obtained := "this paper, using ArcGIS, shapefiles of forest regions and forestries, and the 2008 database of the State Forest Inventory; the paper describes both region areas from shapefiles and region areas summed over biotopes, and does not state which of them the column prints" } }
    intake := W3156691266_intake }

/-- the total area the paper states in its abstract for the forest regions studied. -/
def R3c69eb3c7a51287e : Record LandAreaEstimate :=
  { value :=
      { land := "forest area for the forest regions studied; elsewhere the paper calls the same figure the total area of forest lands, and the area of forest regions"
        territory := "European part of Russia"
        amount := 181.13
        unit := .millionHectares
        standardError := none
        source :=
          { place := "abstract, repeated in the results and discussion"
            cited := []
            obtained := "estimate of this paper; how it was obtained is not stated with the figure" } }
    intake := W3156691266_intake }

/-- the printed parts add up to the printed total as far as rounding allows: when
    every printed figure, the total included, may be off by half of `step`, the sum
    of the parts and the total differ by no more than those half steps together. -/
def LandAreaBreakdown.AddsUpWithinRounding (b : LandAreaBreakdown) (step : Rat) : Prop :=
  b.parts.foldr (fun p t => p.2 + t) (0 : Rat) - b.statedTotal
      ≤ b.parts.foldr (fun _ t => step / 2 + t) (step / 2) ∧
    b.statedTotal - b.parts.foldr (fun p t => p.2 + t) (0 : Rat)
      ≤ b.parts.foldr (fun _ t => step / 2 + t) (step / 2)

/-- the area of the listed regions taken together is estimated at `hectares`: the
    source's estimate is that amount, and it is the estimate for these regions, in
    that their table prints the same total and their areas add up to it within the
    rounding `step` of the printed figures. It says what the source estimates, not
    that the true area is exactly this. -/
def RegionsAreaEstimatedAt (b : LandAreaBreakdown) (e : LandAreaEstimate)
    (step hectares : Rat) : Prop :=
  e.amount * e.unit.inHectares = hectares ∧
    b.statedTotal * b.unit.inHectares = hectares ∧
    b.AddsUpWithinRounding step

/-- Forest area in the European part of Russia for these forest regions is
    estimated at 181.13 million hectares. The areas are printed to hundredths of a
    million hectares, which is the rounding step used. -/
theorem W3156691266_claim :
    RegionsAreaEstimatedAt R7d1b2062ee3645c9.value R3c69eb3c7a51287e.value
      (0.01 : Rat) ((181.13 : Rat) * 1000000) := by
  unfold RegionsAreaEstimatedAt LandAreaBreakdown.AddsUpWithinRounding
  decide +kernel

end Organum
