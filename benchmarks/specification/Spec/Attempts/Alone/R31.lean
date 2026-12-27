import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R31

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

/-- The coating is laid down wet (paste or slurry) and then fused with the torch. -/
def isWetRoute (a : Answer) : Bool :=
  (a.applicationMethod == .spreadAsAPaste) || (a.applicationMethod == .sprayedAsASlurry)

/-- Total of the listed shares, in percent. -/
def mixTotal (a : Answer) : Rat :=
  sumOf (a.powderMix.map (fun i => i.massShare))

/-- Total share of one material, in percent. -/
def shareOf (a : Answer) (m : PowderMixMaterial) : Rat :=
  sumOf ((a.powderMix.filter (fun i => i.material == m)).map (fun i => i.massShare))

/-- An almost pore-free or a very light insulating brick is not the ordinary fireclay brick asked about. -/
def brickIsFireclayLike (a : Answer) : Bool :=
  ifStated a.brickPorosity (fun p => within 3 55 p)

/-- Without a list of powders nobody can tell what the coating is. -/
def mixIsGiven (a : Answer) : Bool :=
  decide (a.powderMix.length ≥ 1)

/-- Shares far from 100 % leave the recipe unknown or impossible. -/
def mixAddsUp (a : Answer) : Bool :=
  within 80 120 (mixTotal a)

/-- If half or more of the mix is unnamed, the coating cannot be copied. -/
def mixIsMostlyNamed (a : Answer) : Bool :=
  decide (shareOf a .other < 50)

/-- Gravel, or a size range upside down, is not a usable coating powder. -/
def powderIsFineEnough (a : Answer) : Bool :=
  (ifStated a.particleSizeLow (fun l => within 0 500 l)) &&
  (ifStated a.particleSizeHigh (fun h => within 1 1500 h)) &&
  (ifStated a.particleSizeLow (fun l =>
    ifStated a.particleSizeHigh (fun h => decide (l ≤ h))))

/-- The largest grain that still fits the layer, in micrometers.
Grains sent through the jet melt and flatten, so they may be somewhat larger. -/
def largestFittingGrain (a : Answer) : Rat :=
  if isWetRoute a then a.appliedThickness * 1000 else a.appliedThickness * 2000

/-- Grains larger than the layer is thick cannot form an even coating. -/
def grainsFitLayer (a : Answer) : Bool :=
  (ifStated a.particleSizeHigh (fun h => decide (h ≤ largestFittingGrain a))) &&
  (ifStated a.particleSizeLow (fun l => decide (l < largestFittingGrain a)))

/-- Too thin vanishes in the pores of the brick; too thick is a lining that plasma cannot fuse. -/
def thicknessIsACoating (a : Answer) : Bool :=
  within (1/25 : Rat) 12 a.appliedThickness

/-- The person asks how to use plasma: with neither power nor speed that step is empty. -/
def plasmaStepIsDescribed (a : Answer) : Bool :=
  !((missing a.torchPower) && (missing a.torchSpeed))

/-- A torch far too weak or far too strong for this job. -/
def torchPowerIsRealistic (a : Answer) : Bool :=
  ifStated a.torchPower (fun p => within 2 300 p)

/-- Standing still melts the brick; racing over a laid layer does not fuse it. Spraying may be faster. -/
def torchSpeedIsRealistic (a : Answer) : Bool :=
  ifStated a.torchSpeed (fun s =>
    if isWetRoute a then within (1/5 : Rat) 350 s else within (1/5 : Rat) 2000 s)

/-- A weak torch moving fast over a thick laid layer plainly cannot fuse it. -/
def layerCanBeFused (a : Answer) : Bool :=
  (!(isWetRoute a)) ||
  (ifStated a.torchPower (fun p =>
    ifStated a.torchSpeed (fun s => decide (p * 50 ≥ s * a.appliedThickness))))

/-- A few cycles are not repeated heating and cooling; many thousands are not believable. -/
def cyclesAreRepeated (a : Answer) : Bool :=
  within 5 5000 a.cycleCount

/-- Far below furnace service, or so hot that the brick itself fails. -/
def peakIsFurnaceLike (a : Answer) : Bool :=
  within 550 1550 a.peakTemperature

/-- Few cycles that are also mild show nothing about durability in a furnace. -/
def cyclingIsATest (a : Answer) : Bool :=
  !((decide (a.cycleCount < 8)) && (decide (a.peakTemperature < 700)))

/-- There must be a bond to begin with, and values far above the strength of the brick are not credible.
A final bond of zero is a result and is accepted. -/
def bondIsMeasurable (a : Answer) : Bool :=
  (within (1/10 : Rat) 50 a.initialBondStrength) &&
  (within 0 50 a.finalBondStrength)

/-- Facts on recipe and procedure that are missing or left vague. -/
def missingFacts (a : Answer) : Nat :=
  howMany [
    missing a.brickPorosity,
    missing a.particleSizeLow,
    missing a.particleSizeHigh,
    missing a.torchPower,
    missing a.torchSpeed,
    a.binder == .other,
    a.applicationMethod == .other,
    decide (shareOf a .other > 20)
  ]

/-- Heat input that is doubtful for a laid layer: too little to fuse it, or enough to crack the brick. -/
def heatIsDoubtful (a : Answer) : Bool :=
  (isWetRoute a) &&
  (stated a.torchPower (fun p =>
    stated a.torchSpeed (fun s =>
      (decide (p * 10 < s * a.appliedThickness)) || (decide (p > s * 50)))))

/-- Weaknesses that are each forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a wet layer under the torch can blister
    ((isWetRoute a) && (!(a.driedBeforePlasma)), 1),
    -- nothing holds the laid powder before fusing
    ((isWetRoute a) && (a.binder == .none), 1),
    -- very thin or very thick for a coating
    (!(within (1/10 : Rat) 8 a.appliedThickness), 1),
    -- plasma settings that do not suit the layer
    (heatIsDoubtful a, 1),
    -- a short, mild or extreme cycling test
    ((decide (a.cycleCount < 8)) || (!(within 700 1500 a.peakTemperature)), 1),
    -- a mix that adds up badly or is mostly silica
    ((!(within 90 110 (mixTotal a))) || (decide (shareOf a .silica > 60)), 1)
  ]

def accepts (a : Answer) : Bool :=
  (brickIsFireclayLike a) &&
  (mixIsGiven a) &&
  (mixAddsUp a) &&
  (mixIsMostlyNamed a) &&
  (powderIsFineEnough a) &&
  (grainsFitLayer a) &&
  (thicknessIsACoating a) &&
  (plasmaStepIsDescribed a) &&
  (torchPowerIsRealistic a) &&
  (torchSpeedIsRealistic a) &&
  (layerCanBeFused a) &&
  (cyclesAreRepeated a) &&
  (peakIsFurnaceLike a) &&
  (cyclingIsATest a) &&
  (bondIsMeasurable a) &&
  (decide (missingFacts a < 4)) &&
  (decide (weaknesses a < 4))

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
  ⟨"How can I use plasma to put a protective coating on fireclay furnace bricks that stays bonded through repeated heating and cooling?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R31.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R31
