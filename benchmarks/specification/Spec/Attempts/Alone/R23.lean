import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R23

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

/-- Rows whose numbers can be real: hardness of a metal of this kind, at least one specimen. -/
def usableRows (a : Answer) : List MixtureResultsItem :=
  a.mixtureResults.filter (fun r =>
    (within 0 100 r.co212Content)
    && (within 700 15000 r.initialHardness)
    && (within 700 15000 r.chargedHardness)
    && (ifStated r.specimenCount (fun n => decide (n ≥ 1))))

/-- At least three clearly different compositions over a useful span.
    The middle one is then always a real blend. -/
def showsMixEffect (a : Answer) : Bool :=
  let rows : List MixtureResultsItem := usableRows a
  rows.any (fun x =>
    rows.any (fun y =>
      rows.any (fun z =>
        (decide (y.co212Content ≥ x.co212Content + 3))
        && (decide (z.co212Content ≥ y.co212Content + 3))
        && (decide (z.co212Content ≥ x.co212Content + 10)))))

/-- A share of an alloy cannot lie outside 0 to 100 percent. -/
def impossibleShare (a : Answer) : Bool :=
  a.mixtureResults.any (fun r => !(within 0 100 r.co212Content))

/-- Powder routes that need heat to become dense metal. -/
def isPowderRoute (a : Answer) : Bool :=
  (a.fabricationMethod == .sparkPlasmaSintering)
  || (a.fabricationMethod == .hotPressing)
  || (a.fabricationMethod == .conventionalSintering)

/-- Too cold to sinter, or so hot that everything melts; or casting far below melting. -/
def badFabricationTemperature (a : Answer) : Bool :=
  ((isPowderRoute a)
    && (!(ifStated a.fabricationTemperature (fun t => within 750 1450 t))))
  || ((a.fabricationMethod == .casting)
    && (!(ifStated a.fabricationTemperature (fun t => within 1250 3500 t))))

/-- Charging with real heat, where hydrogen moves much faster. -/
def hotCharging (a : Answer) : Bool :=
  stated a.chargingTemperature (fun t => decide (t ≥ 150))

/-- Hydrogen went deep: heavy indents and a longer wait are then acceptable. -/
def deepCharging (a : Answer) : Bool :=
  ((stated a.chargingTemperature (fun t => decide (t ≥ 250))) && (decide (a.chargingTime ≥ 6)))
  || ((stated a.chargingTemperature (fun t => decide (t ≥ 200))) && (decide (a.chargingTime ≥ 24)))
  || ((stated a.chargingTemperature (fun t => decide (t ≥ 150))) && (decide (a.chargingTime ≥ 100)))
  || ((stated a.chargingTemperature (fun t => decide (t ≥ 60))) && (decide (a.chargingTime ≥ 300)))
  || ((a.chargingMethod == .exposureToHydrogenGas)
      && (missing a.chargingTemperature)
      && (decide (a.chargingTime ≥ 24)))

/-- Indents that feel only the outermost micrometres. -/
def shallowIndent (a : Answer) : Bool :=
  (a.hardnessTest == .nanoindentation)
  || (stated a.testLoad (fun f => decide (f ≤ 500)))

/-- Minutes of charging put no meaningful hydrogen in, unless hot and probed
    very shallowly; many months are absurd. -/
def pointlessChargingTime (a : Answer) : Bool :=
  (decide (a.chargingTime < (1/10 : Rat)))
  || ((decide (a.chargingTime < (1/2 : Rat)))
      && (!((hotCharging a) && (shallowIndent a))))
  || (decide (a.chargingTime > 6000))

/-- Heat that ages IN718 by itself, so hardening cannot be credited to hydrogen. -/
def chargingAgesAlloy (a : Answer) : Bool :=
  ((stated a.chargingTemperature (fun t => decide (t > 600))) && (decide (a.chargingTime ≥ 1)))
  || (stated a.chargingTemperature (fun t => decide (t > 750)))

/-- Unheated hydrogen gas for hours or a few days hardly enters these alloys,
    and below freezing nothing moves in by any method. -/
def tooColdCharging (a : Answer) : Bool :=
  ((a.chargingMethod == .exposureToHydrogenGas)
    && (stated a.chargingTemperature (fun t => decide (t < 60)))
    && (decide (a.chargingTime < 120)))
  || (stated a.chargingTemperature (fun t => decide (t < 0)))

/-- Hydrogen was measured and practically none was found in any mixture: the charging failed. -/
def noHydrogenAnywhere (a : Answer) : Bool :=
  (a.mixtureResults.any (fun r => !(missing r.hydrogenContent)))
  && (a.mixtureResults.all (fun r =>
    ifStated r.hydrogenContent (fun h => decide (h ≤ (1/2 : Rat)))))

/-- Brinell or very heavy indents press far below a thin charged layer. -/
def indentBelowHydrogen (a : Answer) : Bool :=
  (!(deepCharging a))
  && ((a.hardnessTest == .brinellIndentation)
      || (stated a.testLoad (fun f => decide (f ≥ 80000))))

/-- Force so tiny that only oxide film and roughness are felt, or no imprint can be read. -/
def loadTooSmall (a : Answer) : Bool :=
  (stated a.testLoad (fun f => decide (f < (3/10 : Rat))))
  || (((a.hardnessTest == .vickersIndentation)
        || (a.hardnessTest == .knoopIndentation)
        || (a.hardnessTest == .brinellIndentation))
      && (stated a.testLoad (fun f => decide (f < 5))))

/-- Tested when the hydrogen had largely escaped again. -/
def testedTooLate (a : Answer) : Bool :=
  (stated a.testingDelay (fun d => decide (d > 30000)))
  || ((!(deepCharging a)) && (stated a.testingDelay (fun d => decide (d > 3600))))

/-- Nobody can tell how hydrogen got in: method unnamed and temperature missing. -/
def chargingUnexplained (a : Answer) : Bool :=
  (a.chargingMethod == .other) && (missing a.chargingTemperature)

/-- Too many facts missing about what was made, charged and tested. -/
def tooManyGaps (a : Answer) : Bool :=
  decide (howMany [
    missing a.fabricationTemperature,
    missing a.chargingTemperature,
    missing a.testLoad,
    missing a.testingDelay,
    a.mixtureResults.all (fun r => missing r.hydrogenContent),
    a.mixtureResults.all (fun r => missing r.specimenCount),
    a.fabricationMethod == .other,
    a.chargingMethod == .other,
    a.hardnessTest == .other
  ] ≥ 4)

/-- Weaknesses forgiven alone, but not when several come together:
    1. brief charging without heat
    2. many hours of waiting after shallow charging
    3. a single specimen for every mixture
    4. rather heavy indents on a shallow charged layer
    5. only the bare minimum of compositions
    6. a doubtful charging temperature -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    ((!(hotCharging a)) && (decide (a.chargingTime < 3)), 1),
    ((!(deepCharging a)) && (stated a.testingDelay (fun d => decide (d ≥ 480))), 1),
    (a.mixtureResults.all (fun r => stated r.specimenCount (fun n => decide (n ≤ 1))), 1),
    ((!(deepCharging a)) && (stated a.testLoad (fun f => decide (f ≥ 10000))), 1),
    (decide (a.mixtureResults.length ≤ 3), 1),
    ((stated a.chargingTemperature (fun t => decide (t > 520)))
      || ((a.chargingMethod == .exposureToHydrogenGas)
          && (!(stated a.chargingTemperature (fun t => decide (t ≥ 150))))), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (showsMixEffect a)
  && (!(impossibleShare a))
  && (!(badFabricationTemperature a))
  && (!(pointlessChargingTime a))
  && (!(chargingAgesAlloy a))
  && (!(tooColdCharging a))
  && (!(noHydrogenAnywhere a))
  && (!(indentBelowHydrogen a))
  && (!(loadTooSmall a))
  && (!(testedTooLate a))
  && (!(chargingUnexplained a))
  && (!(tooManyGaps a))
  && (!(tooManyWeaknesses a))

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
  ⟨"How does the mix of IN718 and Co212 affect how much the material hardens when it absorbs hydrogen?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R23.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R23
