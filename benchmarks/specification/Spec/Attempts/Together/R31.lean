import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R31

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


/-- The material used as a powder ingredient. -/
inductive «PowderMixMaterial» where
  /-- fireclay -/
  | «fireclay»
  /-- bakor -/
  | «bakor»
  /-- corundum -/
  | «corundum»
  /-- zirconia -/
  | «zirconia»
  /-- silica -/
  | «silica»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: The powders used in the coating mixture. -/
structure «PowderMixItem» where
  /-- The material used as a powder ingredient. -/
  «material» : «PowderMixMaterial»
  /-- The ingredient's share of the dry mixture, as a percentage by weight. -/
  «massShare» : Rat
  deriving DecidableEq, Repr

/-- The binder used to prepare the coating mixture. -/
inductive «Binder» where
  /-- sodium silicate -/
  | «sodiumSilicate»
  /-- potassium silicate -/
  | «potassiumSilicate»
  /-- phosphate binder -/
  | «phosphateBinder»
  /-- other -/
  | «other»
  /-- none -/
  | «none»
  deriving DecidableEq, Repr

/-- How the coating material was put on the brick. -/
inductive «ApplicationMethod» where
  /-- spread as a paste -/
  | «spreadAsAPaste»
  /-- sprayed as a slurry -/
  | «sprayedAsASlurry»
  /-- deposited through the plasma jet -/
  | «depositedThroughThePlasmaJet»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- How the bricks were cooled during each cycle. -/
inductive «CoolingMethod» where
  /-- still air -/
  | «stillAir»
  /-- forced air -/
  | «forcedAir»
  /-- airflow unspecified -/
  | «airflowUnspecified»
  /-- water immersion -/
  | «waterImmersion»
  /-- furnace cooling -/
  | «furnaceCooling»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- A tested coating recipe and application procedure with measurements of how strongly the coating bonded to the bricks before and after repeated heating and cooling. -/
structure Answer where
  /-- The open porosity of the uncoated bricks, as a percentage of their volume. -/
  «brickPorosity» : Option (Rat)
  /-- The powders used in the coating mixture. -/
  «powderMix» : List «PowderMixItem»
  /-- The lower end of the target powder particle size range, in micrometers. -/
  «particleSizeLow» : Option (Rat)
  /-- The upper end of the target powder particle size range, in micrometers. -/
  «particleSizeHigh» : Option (Rat)
  /-- The binder used to prepare the coating mixture. -/
  «binder» : «Binder»
  /-- How the coating material was put on the brick. -/
  «applicationMethod» : «ApplicationMethod»
  /-- The thickness of the coating as applied, in millimeters. -/
  «appliedThickness» : Rat
  /-- Whether the coated bricks were dried before plasma treatment. -/
  «driedBeforePlasma» : Bool
  /-- The power setting of the plasma torch, in kilowatts. -/
  «torchPower» : Option (Rat)
  /-- The speed of the plasma torch across the brick surface, in millimeters per second. -/
  «torchSpeed» : Option (Rat)
  /-- The number of heating and cooling cycles completed before the final bond test, in cycles. -/
  «cycleCount» : Rat
  /-- The temperature reached during the heating part of each cycle, in degrees Celsius. -/
  «peakTemperature» : Rat
  /-- How the bricks were cooled during each cycle. -/
  «coolingMethod» : «CoolingMethod»
  /-- The measured bond strength between coating and brick before thermal cycling, in megapascals. -/
  «initialBondStrength» : Rat
  /-- The measured bond strength between coating and brick after thermal cycling, in megapascals. -/
  «finalBondStrength» : Rat
  /-- Whether X-ray diffraction was used to track changes in the coating's crystalline phases during thermal cycling. -/
  «xrayDiffraction» : Option (Bool)
  deriving DecidableEq, Repr

/-- Expects a layer that is put on the brick before the torch: paste, slurry or other. -/
def layerBeforeTorch (a : Answer) : Bool :=
  a.applicationMethod == ApplicationMethod.spreadAsAPaste
    || a.applicationMethod == ApplicationMethod.sprayedAsASlurry
    || a.applicationMethod == ApplicationMethod.other

/-- Expects the powder to be deposited through the plasma jet. -/
def throughJet (a : Answer) : Bool :=
  a.applicationMethod == ApplicationMethod.depositedThroughThePlasmaJet

/-- Rule 1: expects 3 to 5000 cycles. -/
def repeatedCycling (a : Answer) : Bool :=
  within 3 5000 a.cycleCount

/-- Rule 2: expects a peak temperature of 600 to 1600 degrees Celsius. -/
def furnaceHeat (a : Answer) : Bool :=
  within 600 1600 a.peakTemperature

/-- Rule 3: expects that few cycles, low heat and furnace cooling do not all hold at once. -/
def notMildThroughout (a : Answer) : Bool :=
  !(decide (a.cycleCount ≤ 5)
    && decide (a.peakTemperature < 800)
    && a.coolingMethod == CoolingMethod.furnaceCooling)

/-- Rule 4: expects at least one powder, no negative share, and a total of 80 to 110. -/
def realRecipe (a : Answer) : Bool :=
  decide (1 ≤ a.powderMix.length)
    && (a.powderMix.all fun x => decide (0 ≤ x.massShare))
    && within 80 110 (total (a.powderMix.map fun x => x.massShare))

/-- Rule 5: expects the shares of unnamed materials to total at most 50. -/
def mainIngredientsNamed (a : Answer) : Bool :=
  decide (total ((a.powderMix.filter fun x => x.material == PowderMixMaterial.other).map
    fun x => x.massShare) ≤ 50)

/-- Expects a fireclay or other entry with a share above 0, which can hold the layer. -/
def hasHoldingPowder (a : Answer) : Bool :=
  a.powderMix.any fun x =>
    (x.material == PowderMixMaterial.fireclay || x.material == PowderMixMaterial.other)
      && decide (0 < x.massShare)

/-- Expects one of the three named binders. -/
def hasNamedBinder (a : Answer) : Bool :=
  a.binder == Binder.sodiumSilicate
    || a.binder == Binder.potassiumSilicate
    || a.binder == Binder.phosphateBinder

/-- Rule 6: expects it to be clear how the layer is held or put on, by application method. -/
def layerIsHeld (a : Answer) : Bool :=
  match a.applicationMethod with
  | ApplicationMethod.depositedThroughThePlasmaJet => true
  | ApplicationMethod.spreadAsAPaste => !(a.binder == Binder.none) || hasHoldingPowder a
  | ApplicationMethod.sprayedAsASlurry => !(a.binder == Binder.none) || hasHoldingPowder a
  | ApplicationMethod.other => hasNamedBinder a

/-- Rule 7: expects drying before the torch, unless deposited through the jet. -/
def driedInTime (a : Answer) : Bool :=
  throughJet a || a.driedBeforePlasma

/-- Rule 8: expects torch power or speed to be given, and each given one to be in range. -/
def usablePlasma (a : Answer) : Bool :=
  (a.torchPower.isSome || a.torchSpeed.isSome)
    && missingOr a.torchPower (fun p => within 2 300 p)
    && missingOr a.torchSpeed (fun s => within (1/2 : Rat) 2000 s)

/-- Expects a given speed to be at most 500, and at most 20 times the power if that is given. -/
def slowEnoughToFuse (a : Answer) : Bool :=
  missingOr a.torchSpeed (fun s =>
    decide (s ≤ 500) && missingOr a.torchPower (fun p => decide (s ≤ 20 * p)))

/-- Rule 9: expects enough heat to fuse a layer that is already on the brick. -/
def enoughHeatToFuse (a : Answer) : Bool :=
  !(layerBeforeTorch a) || slowEnoughToFuse a

/-- Rule 10: expects an applied thickness of 0.05 to 10 millimeters. -/
def coatingThickness (a : Answer) : Bool :=
  within (1/20 : Rat) 10 a.appliedThickness

/-- Rule 11: expects a porosity of 5 to 45 percent, if given. -/
def ordinaryBrick (a : Answer) : Bool :=
  missingOr a.brickPorosity (fun p => within 5 45 p)

/-- Expects the lower size not to exceed the upper size, if both are given. -/
def sizesInOrder (a : Answer) : Bool :=
  missingOr a.particleSizeLow (fun l =>
    missingOr a.particleSizeHigh (fun h => decide (l ≤ h)))

/-- Expects each given size to be at most 250 for the jet, else at most 500 (low) and 2000 (high). -/
def sizesFitRoute (a : Answer) : Bool :=
  if throughJet a then
    missingOr a.particleSizeLow (fun l => decide (l ≤ 250))
      && missingOr a.particleSizeHigh (fun h => decide (h ≤ 250))
  else
    missingOr a.particleSizeLow (fun l => decide (l ≤ 500))
      && missingOr a.particleSizeHigh (fun h => decide (h ≤ 2000))

/-- Rule 12: expects given powder sizes to be sensible, in order and suited to the route. -/
def powderSizeSuits (a : Answer) : Bool :=
  missingOr a.particleSizeLow (fun l => decide (0 ≤ l))
    && missingOr a.particleSizeHigh (fun h => decide (1 ≤ h))
    && sizesInOrder a
    && sizesFitRoute a

/-- Expects all twelve rules to be met. -/
def accepts (a : Answer) : Bool :=
  repeatedCycling a
    && furnaceHeat a
    && notMildThroughout a
    && realRecipe a
    && mainIngredientsNamed a
    && layerIsHeld a
    && driedInTime a
    && usablePlasma a
    && enoughHeatToFuse a
    && coatingThickness a
    && ordinaryBrick a
    && powderSizeSuits a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «brickPorosity» := some ((20 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«corundum», «massShare» := (40 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«zirconia», «massShare» := (30 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«silica», «massShare» := (15 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (15 : Rat) } : «PowderMixItem»)], «particleSizeLow» := none, «particleSizeHigh» := none, «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (6 / 5 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((50 : Rat)), «torchSpeed» := some ((150 : Rat)), «cycleCount» := (12 : Rat), «peakTemperature» := (1250 : Rat), «coolingMethod» := «CoolingMethod».«furnaceCooling», «initialBondStrength» := (17 / 5 : Rat), «finalBondStrength» := (31 / 10 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((32 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (70 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«silica», «massShare» := (30 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((25 : Rat)), «particleSizeHigh» := some ((90 : Rat)), «binder» := «Binder».«potassiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (1 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((25 : Rat)), «torchSpeed» := some ((100 : Rat)), «cycleCount» := (15 : Rat), «peakTemperature» := (950 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (9 / 5 : Rat), «finalBondStrength» := (3 / 2 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((18 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (65 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«corundum», «massShare» := (25 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«zirconia», «massShare» := (10 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((90 : Rat)), «binder» := «Binder».«potassiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (9 / 5 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((32 : Rat)), «torchSpeed» := some ((28 : Rat)), «cycleCount» := (200 : Rat), «peakTemperature» := (900 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (23 / 5 : Rat), «finalBondStrength» := (39 / 10 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((18 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«zirconia», «massShare» := (92 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«silica», «massShare» := (8 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((15 : Rat)), «particleSizeHigh» := some ((53 : Rat)), «binder» := «Binder».«none», «applicationMethod» := «ApplicationMethod».«depositedThroughThePlasmaJet», «appliedThickness» := (3 / 10 : Rat), «driedBeforePlasma» := false, «torchPower» := some ((45 : Rat)), «torchSpeed» := some ((250 : Rat)), «cycleCount» := (20 : Rat), «peakTemperature» := (1200 : Rat), «coolingMethod» := «CoolingMethod».«forcedAir», «initialBondStrength» := (21 / 5 : Rat), «finalBondStrength» := (7 / 2 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((22 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«bakor», «massShare» := (60 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (40 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((80 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (3 / 2 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((35 : Rat)), «torchSpeed» := some ((80 : Rat)), «cycleCount» := (15 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (19 / 5 : Rat), «finalBondStrength» := (16 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((22 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (60 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«bakor», «massShare» := (40 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((40 : Rat)), «particleSizeHigh» := some ((100 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (2 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((30 : Rat)), «torchSpeed» := some ((25 : Rat)), «cycleCount» := (25 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (19 / 5 : Rat), «finalBondStrength» := (33 / 10 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((39 / 2 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (50 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«corundum», «massShare» := (35 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«silica», «massShare» := (15 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((10 : Rat)), «particleSizeHigh» := some ((63 : Rat)), «binder» := «Binder».«potassiumSilicate», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (4 / 5 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((24 : Rat)), «torchSpeed» := some ((40 : Rat)), «cycleCount» := (50 : Rat), «peakTemperature» := (1000 : Rat), «coolingMethod» := «CoolingMethod».«forcedAir», «initialBondStrength» := (41 / 10 : Rat), «finalBondStrength» := (29 / 10 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((19 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«corundum», «massShare» := (100 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((10 : Rat)), «particleSizeHigh» := some ((45 : Rat)), «binder» := «Binder».«none», «applicationMethod» := «ApplicationMethod».«depositedThroughThePlasmaJet», «appliedThickness» := (1 / 2 : Rat), «driedBeforePlasma» := false, «torchPower» := some ((48 : Rat)), «torchSpeed» := some ((200 : Rat)), «cycleCount» := (30 : Rat), «peakTemperature» := (1300 : Rat), «coolingMethod» := «CoolingMethod».«airflowUnspecified», «initialBondStrength» := (31 / 10 : Rat), «finalBondStrength» := (0 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((75 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«silica», «massShare» := (70 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (30 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((63 : Rat)), «binder» := «Binder».«potassiumSilicate», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (1 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((28 : Rat)), «torchSpeed» := some ((120 : Rat)), «cycleCount» := (10 : Rat), «peakTemperature» := (1000 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (4 / 5 : Rat), «finalBondStrength» := (1 / 2 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((21 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«bakor», «massShare» := (70 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (30 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((25 : Rat)), «particleSizeHigh» := some ((125 : Rat)), «binder» := «Binder».«phosphateBinder», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (3 / 2 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((35 : Rat)), «torchSpeed» := some ((30 : Rat)), «cycleCount» := (15 : Rat), «peakTemperature» := (950 : Rat), «coolingMethod» := «CoolingMethod».«waterImmersion», «initialBondStrength» := (9 / 2 : Rat), «finalBondStrength» := (6 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «brickPorosity» := some ((14 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«bakor», «massShare» := (55 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (35 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«other», «massShare» := (10 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((63 : Rat)), «binder» := «Binder».«phosphateBinder», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (7 / 5 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((42 : Rat)), «torchSpeed» := some ((90 : Rat)), «cycleCount» := (18 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«waterImmersion», «initialBondStrength» := (4 : Rat), «finalBondStrength» := (13 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((21 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (45 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«bakor», «massShare» := (55 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((30 : Rat)), «particleSizeHigh» := some ((100 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (2 : Rat), «driedBeforePlasma» := true, «torchPower» := none, «torchSpeed» := none, «cycleCount» := (30 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (39 / 10 : Rat), «finalBondStrength» := (16 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((23 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«other», «massShare» := (100 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((30 : Rat)), «particleSizeHigh» := some ((90 : Rat)), «binder» := «Binder».«other», «applicationMethod» := «ApplicationMethod».«other», «appliedThickness» := (1 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((35 : Rat)), «torchSpeed» := some ((100 : Rat)), «cycleCount» := (15 : Rat), «peakTemperature» := (1050 : Rat), «coolingMethod» := «CoolingMethod».«forcedAir», «initialBondStrength» := (29 / 10 : Rat), «finalBondStrength» := (12 / 5 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((22 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«corundum», «massShare» := (65 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (35 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((63 : Rat)), «binder» := «Binder».«phosphateBinder», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (3 / 2 : Rat), «driedBeforePlasma» := false, «torchPower» := some ((0 : Rat)), «torchSpeed» := some ((0 : Rat)), «cycleCount» := (12 : Rat), «peakTemperature» := (1000 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (21 / 10 : Rat), «finalBondStrength» := (8 / 5 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((21 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«bakor», «massShare» := (70 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (30 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((80 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (6 / 5 : Rat), «driedBeforePlasma» := true, «torchPower» := none, «torchSpeed» := none, «cycleCount» := (15 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (33 / 10 : Rat), «finalBondStrength» := (14 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((19 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (55 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«corundum», «massShare» := (45 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((20 : Rat)), «particleSizeHigh» := some ((80 : Rat)), «binder» := «Binder».«phosphateBinder», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (3 / 2 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((32 : Rat)), «torchSpeed» := some ((30 : Rat)), «cycleCount» := (1 : Rat), «peakTemperature» := (1200 : Rat), «coolingMethod» := «CoolingMethod».«forcedAir», «initialBondStrength» := (21 / 5 : Rat), «finalBondStrength» := (37 / 10 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((22 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (60 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«bakor», «massShare» := (40 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((40 : Rat)), «particleSizeHigh» := some ((100 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«spreadAsAPaste», «appliedThickness» := (2 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((0 : Rat)), «torchSpeed» := some ((25 : Rat)), «cycleCount» := (25 : Rat), «peakTemperature» := (1100 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (9 / 5 : Rat), «finalBondStrength» := (21 / 10 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((19 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«zirconia», «massShare» := (50 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«silica», «massShare» := (50 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((15 : Rat)), «particleSizeHigh» := some ((60 : Rat)), «binder» := «Binder».«sodiumSilicate», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (1 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((32 : Rat)), «torchSpeed» := some ((95 : Rat)), «cycleCount» := (20 : Rat), «peakTemperature» := (200 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (16 / 5 : Rat), «finalBondStrength» := (3 : Rat), «xrayDiffraction» := some (false) } : Answer),
   ({ «brickPorosity» := some ((20 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«other», «massShare» := (100 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((25 : Rat)), «particleSizeHigh» := some ((55 : Rat)), «binder» := «Binder».«none», «applicationMethod» := «ApplicationMethod».«depositedThroughThePlasmaJet», «appliedThickness» := (2 / 5 : Rat), «driedBeforePlasma» := false, «torchPower» := some ((40 : Rat)), «torchSpeed» := some ((300 : Rat)), «cycleCount» := (50 : Rat), «peakTemperature» := (1150 : Rat), «coolingMethod» := «CoolingMethod».«forcedAir», «initialBondStrength» := (9 / 2 : Rat), «finalBondStrength» := (19 / 5 : Rat), «xrayDiffraction» := some (true) } : Answer),
   ({ «brickPorosity» := some ((23 : Rat)), «powderMix» := [({ «material» := «PowderMixMaterial».«fireclay», «massShare» := (70 : Rat) } : «PowderMixItem»), ({ «material» := «PowderMixMaterial».«bakor», «massShare» := (30 : Rat) } : «PowderMixItem»)], «particleSizeLow» := some ((15 : Rat)), «particleSizeHigh» := some ((63 : Rat)), «binder» := «Binder».«potassiumSilicate», «applicationMethod» := «ApplicationMethod».«sprayedAsASlurry», «appliedThickness» := (9 / 10 : Rat), «driedBeforePlasma» := true, «torchPower» := some ((26 : Rat)), «torchSpeed» := some ((40 : Rat)), «cycleCount» := (100 : Rat), «peakTemperature» := (40 : Rat), «coolingMethod» := «CoolingMethod».«stillAir», «initialBondStrength» := (17 / 5 : Rat), «finalBondStrength» := (17 / 5 : Rat), «xrayDiffraction» := some (false) } : Answer)]

/-- How can I use plasma to put a protective coating on fireclay furnace bricks that stays bonded through repeated heating and cooling? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I use plasma to put a protective coating on fireclay furnace bricks that stays bonded through repeated heating and cooling?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R31.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R31
