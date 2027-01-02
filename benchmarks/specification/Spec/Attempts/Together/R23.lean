import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R23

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


/-- How the metal samples were made. -/
inductive «FabricationMethod» where
  /-- Spark plasma sintering -/
  | «sparkPlasmaSintering»
  /-- Hot pressing -/
  | «hotPressing»
  /-- Conventional sintering -/
  | «conventionalSintering»
  /-- Casting -/
  | «casting»
  /-- Additive manufacturing -/
  | «additiveManufacturing»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- How the proportion of each alloy in a mixture was expressed. -/
inductive «CompositionBasis» where
  /-- By mass -/
  | «byMass»
  /-- By volume -/
  | «byVolume»
  /-- By mole -/
  | «byMole»
  deriving DecidableEq, Repr

/-- How hydrogen was introduced into the samples. -/
inductive «ChargingMethod» where
  /-- Electrochemical charging -/
  | «electrochemicalCharging»
  /-- Exposure to hydrogen gas -/
  | «exposureToHydrogenGas»
  /-- Hydrogen plasma treatment -/
  | «hydrogenPlasmaTreatment»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The test used to measure hardness before and after hydrogen charging. -/
inductive «HardnessTest» where
  /-- Vickers indentation -/
  | «vickersIndentation»
  /-- Nanoindentation -/
  | «nanoindentation»
  /-- Knoop indentation -/
  | «knoopIndentation»
  /-- Brinell indentation -/
  | «brinellIndentation»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: The composition and hardness measurements for each mixture tested. -/
structure «MixtureResultsItem» where
  /-- The proportion of Co212 in the mixture, in percent. -/
  «co212Content» : Rat
  /-- Mean hardness before hydrogen charging, in megapascals. -/
  «initialHardness» : Rat
  /-- Mean hardness after hydrogen charging, in megapascals. -/
  «chargedHardness» : Rat
  /-- Hydrogen content after charging, in parts per million by mass. -/
  «hydrogenContent» : Option (Rat)
  /-- Number of separate specimens tested for this mixture. -/
  «specimenCount» : Option (Rat)
  deriving DecidableEq, Repr

/-- A completed experiment comparing hardness before and after hydrogen charging across a range of IN718 and Co212 mixtures. -/
structure Answer where
  /-- How the metal samples were made. -/
  «fabricationMethod» : «FabricationMethod»
  /-- How the proportion of each alloy in a mixture was expressed. -/
  «compositionBasis» : «CompositionBasis»
  /-- The peak temperature used to make the samples, in degrees Celsius. -/
  «fabricationTemperature» : Option (Rat)
  /-- Whether X-ray diffraction was used to identify the phases present in the samples. -/
  «phaseAnalysis» : Option (Bool)
  /-- How hydrogen was introduced into the samples. -/
  «chargingMethod» : «ChargingMethod»
  /-- How long the samples were exposed to hydrogen, in hours. -/
  «chargingTime» : Rat
  /-- The temperature during hydrogen charging, in degrees Celsius. -/
  «chargingTemperature» : Option (Rat)
  /-- The test used to measure hardness before and after hydrogen charging. -/
  «hardnessTest» : «HardnessTest»
  /-- The peak force applied during each hardness test, in millinewtons. -/
  «testLoad» : Option (Rat)
  /-- The time between the end of hydrogen charging and the start of hardness testing, in minutes. -/
  «testingDelay» : Option (Rat)
  /-- Whether the same physical samples were tested before and after charging. -/
  «sameSpecimens» : Option (Bool)
  /-- The composition and hardness measurements for each mixture tested. -/
  «mixtureResults» : List «MixtureResultsItem»
  deriving DecidableEq, Repr

/-- Near-room charging: temperature stated and below 40, or missing with electrochemical charging. -/
def nearRoomCharging (a : Answer) : Bool :=
  (knownAnd a.chargingTemperature fun (t : Rat) => decide (t < 40)) ||
  ((a.chargingTemperature.isNone) && (a.chargingMethod == ChargingMethod.electrochemicalCharging))

/-- Warm charging: temperature stated, at least 40 and below 100. -/
def warmCharging (a : Answer) : Bool :=
  knownAnd a.chargingTemperature fun (t : Rat) => decide (40 ≤ t) && decide (t < 100)

/-- Both hardness values of an entry are above zero. -/
def hardnessPositive (m : MixtureResultsItem) : Bool :=
  decide (0 < m.initialHardness) && decide (0 < m.chargedHardness)

/-- Three entries x, y, z form a real range of mixtures, with y a true blend between x and z. -/
def goodTriple (x y z : MixtureResultsItem) : Bool :=
  decide (0 ≤ x.co212Content) &&
  decide (z.co212Content ≤ 100) &&
  within 5 95 y.co212Content &&
  decide (3 ≤ y.co212Content - x.co212Content) &&
  decide (3 ≤ z.co212Content - y.co212Content) &&
  decide (15 ≤ z.co212Content - x.co212Content) &&
  hardnessPositive x &&
  hardnessPositive y &&
  hardnessPositive z

/-- Rule 1: expects three entries that together form a real range of mixtures. -/
def realMixtureRange (a : Answer) : Bool :=
  a.mixtureResults.any fun x =>
    a.mixtureResults.any fun y =>
      a.mixtureResults.any fun z => goodTriple x y z

/-- Rule 2: expects at least half an hour of charging. -/
def chargedLongEnough (a : Answer) : Bool :=
  decide ((1/2 : Rat) ≤ a.chargingTime)

/-- Rule 3: expects a charging temperature of at most 600, if stated. -/
def chargingNotTooHot (a : Answer) : Bool :=
  missingOr a.chargingTemperature fun (t : Rat) => decide (t ≤ 600)

/-- Rule 4: expects gas charging below 50 to last at least 100 hours,
and from 50 to below 100 at least 24 hours. -/
def coolGasHasTime (a : Answer) : Bool :=
  (!(a.chargingMethod == ChargingMethod.exposureToHydrogenGas)) ||
  (missingOr a.chargingTemperature fun (t : Rat) =>
    decide (100 ≤ t) ||
    (decide (50 ≤ t) && decide (24 ≤ a.chargingTime)) ||
    decide (100 ≤ a.chargingTime))

/-- Rule 5: expects a stated load to suit the charged depth, for near-room and warm charging. -/
def loadSuitsDepth (a : Answer) : Bool :=
  missingOr a.testLoad fun (l : Rat) =>
    ((!(nearRoomCharging a)) || decide (l ≤ 2500 * a.chargingTime)) &&
    ((!(warmCharging a)) || decide (l ≤ 25000 * a.chargingTime))

/-- Rule 6: expects Brinell only after 100 hours of near-room or 10 hours of warm charging. -/
def brinellOnlyWhenDeep (a : Answer) : Bool :=
  (!(a.hardnessTest == HardnessTest.brinellIndentation)) ||
  (((!(nearRoomCharging a)) || decide (100 ≤ a.chargingTime)) &&
   ((!(warmCharging a)) || decide (10 ≤ a.chargingTime)))

/-- Rule 7: expects a load of at least 0.2 millinewtons, if stated. -/
def loadNotTiny (a : Answer) : Bool :=
  missingOr a.testLoad fun (l : Rat) => decide ((1/5 : Rat) ≤ l)

/-- Rule 8: expects a stated delay of at most 10080 minutes, and with near-room charging
also at most the larger of 1440 and 60 times the charging time. -/
def testedInTime (a : Answer) : Bool :=
  missingOr a.testingDelay fun (d : Rat) =>
    decide (d ≤ 10080) &&
    ((!(nearRoomCharging a)) || decide (d ≤ 1440) || decide (d ≤ 60 * a.chargingTime))

/-- The samples were made by one of the three powder sintering methods. -/
def madeFromSinteredPowder (a : Answer) : Bool :=
  (a.fabricationMethod == FabricationMethod.sparkPlasmaSintering) ||
  (a.fabricationMethod == FabricationMethod.hotPressing) ||
  (a.fabricationMethod == FabricationMethod.conventionalSintering)

/-- Rule 9: expects sintered powder to have reached at least 750, if the temperature is stated. -/
def powderConsolidated (a : Answer) : Bool :=
  (!(madeFromSinteredPowder a)) ||
  (missingOr a.fabricationTemperature fun (t : Rat) => decide (750 ≤ t))

/-- Rule 10: expects at least one of charging temperature, load, delay or a hydrogen content. -/
def someClueStated (a : Answer) : Bool :=
  (a.chargingTemperature.isSome) ||
  (a.testLoad.isSome) ||
  (a.testingDelay.isSome) ||
  (a.mixtureResults.any fun m => m.hydrogenContent.isSome)

/-- Rule 11: expects a charging temperature or a load when both charging method
and hardness test are "other". -/
def chargingOrTestIdentifiable (a : Answer) : Bool :=
  (!((a.chargingMethod == ChargingMethod.other) && (a.hardnessTest == HardnessTest.other))) ||
  (a.chargingTemperature.isSome) ||
  (a.testLoad.isSome)

/-- Accepts an answer exactly when it meets all eleven rules. -/
def accepts (a : Answer) : Bool :=
  realMixtureRange a &&
  chargedLongEnough a &&
  chargingNotTooHot a &&
  coolGasHasTime a &&
  loadSuitsDepth a &&
  brinellOnlyWhenDeep a &&
  loadNotTiny a &&
  testedInTime a &&
  powderConsolidated a &&
  someClueStated a &&
  chargingOrTestIdentifiable a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byVolume», «fabricationTemperature» := some ((1150 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (168 : Rat), «chargingTemperature» := some ((200 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((9807 / 10 : Rat)), «testingDelay» := some ((30 : Rat)), «sameSpecimens» := some (false), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3250 : Rat), «chargedHardness» := (3370 : Rat), «hydrogenContent» := some ((118 / 5 : Rat)), «specimenCount» := some ((10 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (3580 : Rat), «chargedHardness» := (3800 : Rat), «hydrogenContent» := some ((251 / 10 : Rat)), «specimenCount» := some ((10 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3910 : Rat), «chargedHardness» := (4250 : Rat), «hydrogenContent» := some ((149 / 5 : Rat)), «specimenCount» := some ((10 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (75 : Rat), «initialHardness» := (4270 : Rat), «chargedHardness» := (4500 : Rat), «hydrogenContent» := some ((49 / 2 : Rat)), «specimenCount» := some ((10 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4650 : Rat), «chargedHardness» := (4790 : Rat), «hydrogenContent» := some ((101 / 5 : Rat)), «specimenCount» := some ((10 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«conventionalSintering», «compositionBasis» := «CompositionBasis».«byVolume», «fabricationTemperature» := some ((1180 : Rat)), «phaseAnalysis» := none, «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (36 : Rat), «chargingTemperature» := some ((23 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((20 : Rat)), «testingDelay» := some ((7 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3870 : Rat), «chargedHardness» := (4260 : Rat), «hydrogenContent» := none, «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (4260 : Rat), «chargedHardness» := (4610 : Rat), «hydrogenContent» := none, «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (4620 : Rat), «chargedHardness» := (4870 : Rat), «hydrogenContent» := none, «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (75 : Rat), «initialHardness» := (4980 : Rat), «chargedHardness» := (5130 : Rat), «hydrogenContent» := none, «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (5370 : Rat), «chargedHardness» := (5450 : Rat), «hydrogenContent» := none, «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«casting», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1530 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (336 : Rat), «chargingTemperature» := some ((250 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((49033 / 10 : Rat)), «testingDelay» := some ((60 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (2890 : Rat), «chargedHardness» := (2880 : Rat), «hydrogenContent» := some ((156 / 5 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (33 : Rat), «initialHardness» := (3360 : Rat), «chargedHardness» := (3370 : Rat), «hydrogenContent» := some ((57 / 2 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (67 : Rat), «initialHardness» := (3810 : Rat), «chargedHardness» := (3810 : Rat), «hydrogenContent» := some ((247 / 10 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4250 : Rat), «chargedHardness» := (4240 : Rat), «hydrogenContent» := some ((213 / 10 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1200 : Rat)), «phaseAnalysis» := some (false), «chargingMethod» := «ChargingMethod».«other», «chargingTime» := (20 : Rat), «chargingTemperature» := some ((200 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((2942 : Rat)), «testingDelay» := some ((45 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3380 : Rat), «chargedHardness» := (3620 : Rat), «hydrogenContent» := some ((41 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (3610 : Rat), «chargedHardness» := (3950 : Rat), «hydrogenContent» := some ((49 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3890 : Rat), «chargedHardness» := (4310 : Rat), «hydrogenContent» := some ((56 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4350 : Rat), «chargedHardness» := (4720 : Rat), «hydrogenContent» := some ((58 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«sparkPlasmaSintering», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1050 : Rat)), «phaseAnalysis» := none, «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (18 : Rat), «chargingTemperature» := none, «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((981 : Rat)), «testingDelay» := none, «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3510 : Rat), «chargedHardness» := (3740 : Rat), «hydrogenContent» := none, «specimenCount» := none } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3940 : Rat), «chargedHardness» := (4310 : Rat), «hydrogenContent» := none, «specimenCount» := none } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4380 : Rat), «chargedHardness» := (4890 : Rat), «hydrogenContent» := none, «specimenCount» := none } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«additiveManufacturing», «compositionBasis» := «CompositionBasis».«byVolume», «fabricationTemperature» := some ((1650 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (720 : Rat), «chargingTemperature» := some ((150 : Rat)), «hardnessTest» := «HardnessTest».«knoopIndentation», «testLoad» := some ((4903 / 10 : Rat)), «testingDelay» := some ((20 : Rat)), «sameSpecimens» := some (false), «mixtureResults» := [({ «co212Content» := (5 : Rat), «initialHardness» := (4130 : Rat), «chargedHardness» := (4310 : Rat), «hydrogenContent» := some ((67 / 2 : Rat)), «specimenCount» := some ((16 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (10 : Rat), «initialHardness» := (4250 : Rat), «chargedHardness» := (4490 : Rat), «hydrogenContent» := some ((174 / 5 : Rat)), «specimenCount» := some ((16 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (15 : Rat), «initialHardness» := (4390 : Rat), «chargedHardness» := (4700 : Rat), «hydrogenContent» := some ((181 / 5 : Rat)), «specimenCount» := some ((16 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (20 : Rat), «initialHardness» := (4520 : Rat), «chargedHardness» := (4890 : Rat), «hydrogenContent» := some ((371 / 10 : Rat)), «specimenCount» := some ((16 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (4660 : Rat), «chargedHardness» := (5080 : Rat), «hydrogenContent» := some ((389 / 10 : Rat)), «specimenCount» := some ((16 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«sparkPlasmaSintering», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1100 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (24 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((50 : Rat)), «testingDelay» := some ((15 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3650 : Rat), «chargedHardness» := (3920 : Rat), «hydrogenContent» := some ((38 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (3810 : Rat), «chargedHardness» := (4210 : Rat), «hydrogenContent» := some ((44 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (4020 : Rat), «chargedHardness» := (4560 : Rat), «hydrogenContent» := some ((52 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (75 : Rat), «initialHardness» := (4240 : Rat), «chargedHardness» := (4910 : Rat), «hydrogenContent» := some ((59 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4490 : Rat), «chargedHardness» := (5280 : Rat), «hydrogenContent» := some ((64 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«additiveManufacturing», «compositionBasis» := «CompositionBasis».«byMole», «fabricationTemperature» := none, «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (2 : Rat), «chargingTemperature» := some ((250 : Rat)), «hardnessTest» := «HardnessTest».«other», «testLoad» := some ((50 : Rat)), «testingDelay» := some ((18 : Rat)), «sameSpecimens» := some (false), «mixtureResults» := [({ «co212Content» := (5 : Rat), «initialHardness» := (3480 : Rat), «chargedHardness» := (3610 : Rat), «hydrogenContent» := some ((14 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (20 : Rat), «initialHardness» := (3650 : Rat), «chargedHardness» := (3840 : Rat), «hydrogenContent» := some ((18 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (45 : Rat), «initialHardness» := (3920 : Rat), «chargedHardness» := (4180 : Rat), «hydrogenContent» := some ((22 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (70 : Rat), «initialHardness» := (4160 : Rat), «chargedHardness» := (4450 : Rat), «hydrogenContent» := some ((25 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (95 : Rat), «initialHardness» := (4410 : Rat), «chargedHardness» := (4680 : Rat), «hydrogenContent» := some ((27 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«additiveManufacturing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := none, «phaseAnalysis» := none, «chargingMethod» := «ChargingMethod».«hydrogenPlasmaTreatment», «chargingTime» := (6 : Rat), «chargingTemperature» := some ((120 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((20 : Rat)), «testingDelay» := some ((30 : Rat)), «sameSpecimens» := some (false), «mixtureResults» := [({ «co212Content» := (10 : Rat), «initialHardness» := (3560 : Rat), «chargedHardness» := (3890 : Rat), «hydrogenContent» := some ((31 : Rat)), «specimenCount» := some ((2 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (30 : Rat), «initialHardness» := (3780 : Rat), «chargedHardness» := (4190 : Rat), «hydrogenContent» := some ((37 : Rat)), «specimenCount» := some ((2 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (4010 : Rat), «chargedHardness» := (4450 : Rat), «hydrogenContent» := some ((42 : Rat)), «specimenCount» := some ((2 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (70 : Rat), «initialHardness» := (4230 : Rat), «chargedHardness» := (4620 : Rat), «hydrogenContent» := some ((45 : Rat)), «specimenCount» := some ((2 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«conventionalSintering», «compositionBasis» := «CompositionBasis».«byMole», «fabricationTemperature» := some ((1280 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (72 : Rat), «chargingTemperature» := some ((300 : Rat)), «hardnessTest» := «HardnessTest».«brinellIndentation», «testLoad» := some ((1839000 : Rat)), «testingDelay» := some ((25 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (2950 : Rat), «chargedHardness» := (2840 : Rat), «hydrogenContent» := some ((48 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (20 : Rat), «initialHardness» := (3120 : Rat), «chargedHardness» := (2990 : Rat), «hydrogenContent» := some ((53 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (40 : Rat), «initialHardness» := (3340 : Rat), «chargedHardness» := (3180 : Rat), «hydrogenContent» := some ((59 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (60 : Rat), «initialHardness» := (3580 : Rat), «chargedHardness» := (3390 : Rat), «hydrogenContent» := some ((62 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (80 : Rat), «initialHardness» := (3820 : Rat), «chargedHardness» := (3600 : Rat), «hydrogenContent» := some ((67 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4090 : Rat), «chargedHardness» := (3840 : Rat), «hydrogenContent» := some ((71 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «fabricationMethod» := «FabricationMethod».«casting», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1580 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (1 / 2 : Rat), «chargingTemperature» := some ((1550 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((49033 / 10 : Rat)), «testingDelay» := some ((180 : Rat)), «sameSpecimens» := some (false), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3120 : Rat), «chargedHardness» := (2870 : Rat), «hydrogenContent» := some ((23 / 5 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (3450 : Rat), «chargedHardness» := (3270 : Rat), «hydrogenContent» := some ((21 / 5 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3780 : Rat), «chargedHardness» := (3690 : Rat), «hydrogenContent» := some ((39 / 10 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (75 : Rat), «initialHardness» := (4090 : Rat), «chargedHardness» := (4110 : Rat), «hydrogenContent» := some ((7 / 2 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4420 : Rat), «chargedHardness» := (4530 : Rat), «hydrogenContent» := some ((31 / 10 : Rat)), «specimenCount» := some ((8 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1150 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (24 : Rat), «chargingTemperature» := some ((-196 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((4903 : Rat)), «testingDelay» := some ((20 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3440 : Rat), «chargedHardness» := (3445 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (33 : Rat), «initialHardness» := (3710 : Rat), «chargedHardness» := (3712 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (67 : Rat), «initialHardness» := (3990 : Rat), «chargedHardness» := (3994 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4320 : Rat), «chargedHardness» := (4322 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«sparkPlasmaSintering», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1120 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (24 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((50 : Rat)), «testingDelay» := some ((10 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (99 / 2 : Rat), «initialHardness» := (3980 : Rat), «chargedHardness» := (4410 : Rat), «hydrogenContent» := some ((49 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3990 : Rat), «chargedHardness» := (4425 : Rat), «hydrogenContent» := some ((50 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (101 / 2 : Rat), «initialHardness» := (3995 : Rat), «chargedHardness» := (4430 : Rat), «hydrogenContent» := some ((50 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«casting», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1460 : Rat)), «phaseAnalysis» := some (false), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (1 / 20 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«knoopIndentation», «testLoad» := some ((1961 : Rat)), «testingDelay» := some ((10 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3210 : Rat), «chargedHardness» := (3215 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (25 : Rat), «initialHardness» := (3390 : Rat), «chargedHardness» := (3392 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (3610 : Rat), «chargedHardness» := (3612 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (75 : Rat), «initialHardness» := (3840 : Rat), «chargedHardness» := (3838 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4080 : Rat), «chargedHardness» := (4084 : Rat), «hydrogenContent» := none, «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byVolume», «fabricationTemperature» := some ((1180 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (1 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((4903 : Rat)), «testingDelay» := some ((15 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3420 : Rat), «chargedHardness» := (3422 : Rat), «hydrogenContent» := some ((0 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (33 : Rat), «initialHardness» := (3680 : Rat), «chargedHardness» := (3678 : Rat), «hydrogenContent» := some ((0 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (67 : Rat), «initialHardness» := (3950 : Rat), «chargedHardness» := (3952 : Rat), «hydrogenContent» := some ((0 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4290 : Rat), «chargedHardness» := (4289 : Rat), «hydrogenContent» := some ((0 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1150 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (24 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((50 : Rat)), «testingDelay» := some ((15 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3510 : Rat), «chargedHardness» := (3790 : Rat), «hydrogenContent» := some ((34 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (0 : Rat), «initialHardness» := (3480 : Rat), «chargedHardness» := (3750 : Rat), «hydrogenContent» := some ((32 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (0 : Rat), «initialHardness» := (3530 : Rat), «chargedHardness» := (3820 : Rat), «hydrogenContent» := some ((36 : Rat)), «specimenCount» := some ((3 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«additiveManufacturing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1610 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (8 : Rat), «chargingTemperature» := some ((720 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((49033 / 10 : Rat)), «testingDelay» := some ((45 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3180 : Rat), «chargedHardness» := (4510 : Rat), «hydrogenContent» := some ((29 / 2 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (20 : Rat), «initialHardness» := (3480 : Rat), «chargedHardness» := (4560 : Rat), «hydrogenContent» := some ((131 / 10 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (40 : Rat), «initialHardness» := (3760 : Rat), «chargedHardness» := (4480 : Rat), «hydrogenContent» := some ((127 / 10 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (60 : Rat), «initialHardness» := (4080 : Rat), «chargedHardness» := (4520 : Rat), «hydrogenContent» := some ((57 / 5 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (80 : Rat), «initialHardness» := (4360 : Rat), «chargedHardness» := (4560 : Rat), «hydrogenContent» := some ((54 / 5 : Rat)), «specimenCount» := some ((5 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«hotPressing», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1130 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«exposureToHydrogenGas», «chargingTime» := (240 : Rat), «chargingTemperature» := some ((200 : Rat)), «hardnessTest» := «HardnessTest».«vickersIndentation», «testLoad» := some ((9807 / 10 : Rat)), «testingDelay» := some ((15 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (3320 : Rat), «chargedHardness» := (3610 : Rat), «hydrogenContent» := some ((257 / 10 : Rat)), «specimenCount» := some ((12 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (100 : Rat), «initialHardness» := (4580 : Rat), «chargedHardness» := (4710 : Rat), «hydrogenContent» := some ((93 / 5 : Rat)), «specimenCount» := some ((12 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«casting», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1540 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«electrochemicalCharging», «chargingTime» := (12 : Rat), «chargingTemperature» := some ((25 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((2 : Rat)), «testingDelay» := some ((2628000 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (10 : Rat), «initialHardness» := (3820 : Rat), «chargedHardness» := (3850 : Rat), «hydrogenContent» := none, «specimenCount» := some ((4 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (30 : Rat), «initialHardness» := (4160 : Rat), «chargedHardness» := (4190 : Rat), «hydrogenContent» := none, «specimenCount» := some ((4 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (50 : Rat), «initialHardness» := (4530 : Rat), «chargedHardness» := (4510 : Rat), «hydrogenContent» := none, «specimenCount» := some ((4 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (70 : Rat), «initialHardness» := (4870 : Rat), «chargedHardness» := (4900 : Rat), «hydrogenContent» := none, «specimenCount» := some ((4 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (90 : Rat), «initialHardness» := (5210 : Rat), «chargedHardness» := (5220 : Rat), «hydrogenContent» := none, «specimenCount» := some ((4 : Rat)) } : «MixtureResultsItem»)] } : Answer),
   ({ «fabricationMethod» := «FabricationMethod».«conventionalSintering», «compositionBasis» := «CompositionBasis».«byMass», «fabricationTemperature» := some ((1170 : Rat)), «phaseAnalysis» := some (true), «chargingMethod» := «ChargingMethod».«hydrogenPlasmaTreatment», «chargingTime» := (1 : Rat), «chargingTemperature» := some ((60 : Rat)), «hardnessTest» := «HardnessTest».«nanoindentation», «testLoad» := some ((1 / 10000 : Rat)), «testingDelay» := some ((3 : Rat)), «sameSpecimens» := some (true), «mixtureResults» := [({ «co212Content» := (0 : Rat), «initialHardness» := (8250 : Rat), «chargedHardness» := (7480 : Rat), «hydrogenContent» := some ((21 / 10 : Rat)), «specimenCount» := some ((6 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (20 : Rat), «initialHardness» := (8570 : Rat), «chargedHardness» := (7830 : Rat), «hydrogenContent» := some ((23 / 10 : Rat)), «specimenCount» := some ((6 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (40 : Rat), «initialHardness» := (8810 : Rat), «chargedHardness» := (8160 : Rat), «hydrogenContent» := some ((13 / 5 : Rat)), «specimenCount» := some ((6 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (60 : Rat), «initialHardness» := (9140 : Rat), «chargedHardness» := (8560 : Rat), «hydrogenContent» := some ((14 / 5 : Rat)), «specimenCount» := some ((6 : Rat)) } : «MixtureResultsItem»), ({ «co212Content» := (80 : Rat), «initialHardness» := (9460 : Rat), «chargedHardness» := (8950 : Rat), «hydrogenContent» := some ((31 / 10 : Rat)), «specimenCount» := some ((6 : Rat)) } : «MixtureResultsItem»)] } : Answer)]

/-- How does the mix of IN718 and Co212 affect how much the material hardens when it absorbs hydrogen? -/
def tried : Organum.Spec.Tried :=
  ⟨"How does the mix of IN718 and Co212 affect how much the material hardens when it absorbs hydrogen?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R23.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R23
