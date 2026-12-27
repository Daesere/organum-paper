import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R03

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


/-- Where the casting trials took place. -/
inductive «TrialSetting» where
  /-- Laboratory -/
  | «laboratory»
  /-- Pilot foundry -/
  | «pilotFoundry»
  /-- Production foundry -/
  | «productionFoundry»
  /-- Laboratory and production foundry -/
  | «laboratoryAndProductionFoundry»
  deriving DecidableEq, Repr

/-- Which version of the casting process was used. -/
inductive «ProcessResultsProcessVersion» where
  /-- Original -/
  | «original»
  /-- Revised -/
  | «revised»
  deriving DecidableEq, Repr

/-- one of: Measurements for each version of the casting process. -/
structure «ProcessResultsItem» where
  /-- Which version of the casting process was used. -/
  «processVersion» : «ProcessResultsProcessVersion»
  /-- Number of side-frame castings inspected. -/
  «castingsInspected» : Option (Rat)
  /-- Percentage of inspected castings rejected. -/
  «rejectionRate» : Rat
  /-- Gas permeability of the moulding mixture in conventional permeability units. -/
  «gasPermeability» : Option (Rat)
  deriving DecidableEq, Repr

/-- A foundry trial report describing changes to the casting process and the results measured before and after the changes. -/
structure Answer where
  /-- Approximate mass of one side-frame casting in kilograms. -/
  «castingMass» : Rat
  /-- Thickness of the thinnest casting wall in millimetres. -/
  «minWallThickness» : Option (Rat)
  /-- Thickness of the thickest casting wall in millimetres. -/
  «maxWallThickness» : Option (Rat)
  /-- Where the casting trials took place. -/
  «trialSetting» : «TrialSetting»
  /-- Whether recycled quartz sand was washed before reuse in the revised process. -/
  «sandWashed» : Bool
  /-- Whether the proportions of ingredients in the moulding mixture were changed. -/
  «mixtureChanged» : Bool
  /-- Whether the time spent preparing the moulding mixture was changed. -/
  «mixingTimeChanged» : Bool
  /-- Whether the arrangement for feeding molten steel into the casting as it solidified was changed. -/
  «feedingChanged» : Bool
  /-- Whether aluminium was added to the molten steel in the revised process. -/
  «aluminiumAdded» : Bool
  /-- Measurements for each version of the casting process. -/
  «processResults» : List «ProcessResultsItem»
  /-- Lower end of the measured range of reductions in internal porosity, in percent relative to the original process. -/
  «porosityReductionLow» : Option (Rat)
  /-- Upper end of the measured range of reductions in internal porosity, in percent relative to the original process. -/
  «porosityReductionHigh» : Option (Rat)
  /-- Lower end of the measured range of reductions in surface irregularities, in percent relative to the original process. -/
  «surfaceReductionLow» : Option (Rat)
  /-- Upper end of the measured range of reductions in surface irregularities, in percent relative to the original process. -/
  «surfaceReductionHigh» : Option (Rat)
  /-- Number of separate steel melts sampled for mechanical testing. -/
  «meltsTested» : Option (Rat)
  /-- Largest static load a finished side frame sustained during testing, in kilonewtons. -/
  «staticLoad» : Option (Rat)
  deriving DecidableEq, Repr

/-- The entries of `processResults` that belong to one version of the process. -/
def entriesOf (v : ProcessResultsProcessVersion) (a : Answer) : List ProcessResultsItem :=
  a.processResults.filter (fun x => x.processVersion == v)

/-- Expects that some entry of this version has no casting count,
or that the casting counts of this version add up to at least 20. -/
def enoughCastings (v : ProcessResultsProcessVersion) (a : Answer) : Bool :=
  ((entriesOf v a).any (fun x => x.castingsInspected.isNone)) ||
  decide ((20 : Rat) ≤ total ((entriesOf v a).map (fun x => x.castingsInspected.getD 0)))

/-- Rule 1: expects at least one original entry and at least one revised entry. -/
def beforeAndAfterPresent (a : Answer) : Bool :=
  (a.processResults.any (fun x => x.processVersion == ProcessResultsProcessVersion.original)) &&
  (a.processResults.any (fun x => x.processVersion == ProcessResultsProcessVersion.revised))

/-- Rule 2: expects at least 20 original castings in total, or a missing original count. -/
def enoughOriginalCastings (a : Answer) : Bool :=
  enoughCastings ProcessResultsProcessVersion.original a

/-- Rule 3: expects at least 20 revised castings in total, or a missing revised count. -/
def enoughRevisedCastings (a : Answer) : Bool :=
  enoughCastings ProcessResultsProcessVersion.revised a

/-- Rule 4: expects at least one of the five process changes to have been made. -/
def someChangeMade (a : Answer) : Bool :=
  a.sandWashed || a.mixtureChanged || a.mixingTimeChanged || a.feedingChanged || a.aluminiumAdded

/-- Rule 5: expects a trial in a pilot or production foundry, not in a laboratory alone. -/
def foundryConditions (a : Answer) : Bool :=
  a.trialSetting == TrialSetting.pilotFoundry ||
  a.trialSetting == TrialSetting.productionFoundry ||
  a.trialSetting == TrialSetting.laboratoryAndProductionFoundry

/-- Rule 6: expects a casting mass from 250 to 800 kilograms, limits included. -/
def realSideFrameMass (a : Answer) : Bool :=
  within 250 800 a.castingMass

/-- Rule 7: expects the thinnest wall, if given, to be from 5 to 30 millimetres. -/
def plausibleThinnestWall (a : Answer) : Bool :=
  missingOr a.minWallThickness (fun t => within 5 30 t)

/-- Rule 8: expects the thickest wall, if given, to be from 15 to 120 millimetres. -/
def plausibleThickestWall (a : Answer) : Bool :=
  missingOr a.maxWallThickness (fun t => within 15 120 t)

/-- Accepts an answer exactly when it meets all eight rules. -/
def accepts (a : Answer) : Bool :=
  beforeAndAfterPresent a &&
  enoughOriginalCastings a &&
  enoughRevisedCastings a &&
  someChangeMade a &&
  foundryConditions a &&
  realSideFrameMass a &&
  plausibleThinnestWall a &&
  plausibleThickestWall a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «castingMass» := (405 : Rat), «minWallThickness» := none, «maxWallThickness» := none, «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := false, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((3000 : Rat)), «rejectionRate» := (34 / 5 : Rat), «gasPermeability» := none } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((3500 : Rat)), «rejectionRate» := (26 / 5 : Rat), «gasPermeability» := none } : «ProcessResultsItem»)], «porosityReductionLow» := some ((16 : Rat)), «porosityReductionHigh» := some ((29 : Rat)), «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := some ((48 : Rat)), «staticLoad» := some ((2400 : Rat)) } : Answer),
   ({ «castingMass» := (415 : Rat), «minWallThickness» := some ((14 : Rat)), «maxWallThickness» := some ((65 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := false, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((1200 : Rat)), «rejectionRate» := (19 / 2 : Rat), «gasPermeability» := some ((110 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((1000 : Rat)), «rejectionRate» := (26 / 5 : Rat), «gasPermeability» := some ((111 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((36 : Rat)), «porosityReductionHigh» := some ((52 : Rat)), «surfaceReductionLow» := some ((0 : Rat)), «surfaceReductionHigh» := some ((4 : Rat)), «meltsTested» := some ((18 : Rat)), «staticLoad» := some ((2320 : Rat)) } : Answer),
   ({ «castingMass» := (470 : Rat), «minWallThickness» := none, «maxWallThickness» := none, «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((200 : Rat)), «rejectionRate» := (25 / 2 : Rat), «gasPermeability» := some ((68 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((200 : Rat)), «rejectionRate» := (13 / 2 : Rat), «gasPermeability» := some ((124 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := some ((25 : Rat)), «surfaceReductionHigh» := some ((40 : Rat)), «meltsTested» := none, «staticLoad» := none } : Answer),
   ({ «castingMass» := (390 : Rat), «minWallThickness» := some ((12 : Rat)), «maxWallThickness» := some ((55 : Rat)), «trialSetting» := «TrialSetting».«laboratoryAndProductionFoundry», «sandWashed» := true, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((800 : Rat)), «rejectionRate» := (45 / 4 : Rat), «gasPermeability» := some ((75 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((800 : Rat)), «rejectionRate» := (15 / 2 : Rat), «gasPermeability» := some ((118 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((19 : Rat)), «porosityReductionHigh» := some ((32 : Rat)), «surfaceReductionLow» := some ((27 : Rat)), «surfaceReductionHigh» := some ((41 : Rat)), «meltsTested» := some ((12 : Rat)), «staticLoad» := none } : Answer),
   ({ «castingMass» := (445 : Rat), «minWallThickness» := some ((16 : Rat)), «maxWallThickness» := some ((75 : Rat)), «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := false, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := true, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((160 : Rat)), «rejectionRate» := (75 / 4 : Rat), «gasPermeability» := none } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((160 : Rat)), «rejectionRate» := (15 / 4 : Rat), «gasPermeability» := none } : «ProcessResultsItem»)], «porosityReductionLow» := some ((58 : Rat)), «porosityReductionHigh» := some ((76 : Rat)), «surfaceReductionLow» := some ((5 : Rat)), «surfaceReductionHigh» := some ((14 : Rat)), «meltsTested» := some ((14 : Rat)), «staticLoad» := some ((2600 : Rat)) } : Answer),
   ({ «castingMass» := (400 : Rat), «minWallThickness» := some ((12 : Rat)), «maxWallThickness» := some ((60 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := true, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((2500 : Rat)), «rejectionRate» := (64 / 5 : Rat), «gasPermeability» := some ((82 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2500 : Rat)), «rejectionRate» := (22 / 5 : Rat), «gasPermeability» := some ((135 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((45 : Rat)), «porosityReductionHigh» := some ((63 : Rat)), «surfaceReductionLow» := some ((38 : Rat)), «surfaceReductionHigh» := some ((55 : Rat)), «meltsTested» := some ((32 : Rat)), «staticLoad» := some ((2450 : Rat)) } : Answer),
   ({ «castingMass» := (460 : Rat), «minWallThickness» := some ((17 : Rat)), «maxWallThickness» := some ((50 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((200 : Rat)), «rejectionRate» := (13 : Rat), «gasPermeability» := some ((74 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((250 : Rat)), «rejectionRate» := (58 / 5 : Rat), «gasPermeability» := some ((79 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((200 : Rat)), «rejectionRate» := (11 / 2 : Rat), «gasPermeability» := some ((132 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((250 : Rat)), «rejectionRate» := (24 / 5 : Rat), «gasPermeability» := some ((141 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((40 : Rat)), «porosityReductionHigh» := some ((55 : Rat)), «surfaceReductionLow» := some ((25 : Rat)), «surfaceReductionHigh» := some ((38 : Rat)), «meltsTested» := some ((14 : Rat)), «staticLoad» := some ((2210 : Rat)) } : Answer),
   ({ «castingMass» := (430 : Rat), «minWallThickness» := some ((14 : Rat)), «maxWallThickness» := some ((72 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := false, «mixtureChanged» := false, «mixingTimeChanged» := true, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((2000 : Rat)), «rejectionRate» := (11 / 2 : Rat), «gasPermeability» := some ((124 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2000 : Rat)), «rejectionRate» := (41 / 5 : Rat), «gasPermeability» := some ((92 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((-38 : Rat)), «porosityReductionHigh» := some ((-20 : Rat)), «surfaceReductionLow» := some ((-25 : Rat)), «surfaceReductionHigh» := some ((-12 : Rat)), «meltsTested» := some ((24 : Rat)), «staticLoad» := some ((2370 : Rat)) } : Answer),
   ({ «castingMass» := (425 : Rat), «minWallThickness» := some ((15 : Rat)), «maxWallThickness» := some ((42 : Rat)), «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := true, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((100 : Rat)), «rejectionRate» := (15 : Rat), «gasPermeability» := some ((62 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((100 : Rat)), «rejectionRate» := (9 : Rat), «gasPermeability» := some ((104 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((15 : Rat)), «porosityReductionHigh» := some ((25 : Rat)), «surfaceReductionLow» := some ((30 : Rat)), «surfaceReductionHigh» := some ((42 : Rat)), «meltsTested» := none, «staticLoad» := none } : Answer),
   ({ «castingMass» := (410 : Rat), «minWallThickness» := some ((12 : Rat)), «maxWallThickness» := some ((62 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((10000 : Rat)), «rejectionRate» := (93 / 20 : Rat), «gasPermeability» := some ((101 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((12000 : Rat)), «rejectionRate» := (13 / 4 : Rat), «gasPermeability» := some ((132 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := none, «staticLoad» := none } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «castingMass» := (450 : Rat), «minWallThickness» := some ((16 : Rat)), «maxWallThickness» := some ((47 : Rat)), «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := false, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((1 : Rat)), «rejectionRate» := (100 : Rat), «gasPermeability» := some ((65 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((1 : Rat)), «rejectionRate» := (0 : Rat), «gasPermeability» := some ((130 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((40 : Rat)), «porosityReductionHigh» := some ((50 : Rat)), «surfaceReductionLow» := some ((30 : Rat)), «surfaceReductionHigh» := some ((40 : Rat)), «meltsTested» := some ((2 : Rat)), «staticLoad» := some ((1980 : Rat)) } : Answer),
   ({ «castingMass» := (455 : Rat), «minWallThickness» := some ((16 : Rat)), «maxWallThickness» := some ((48 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := true, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((400 : Rat)), «rejectionRate» := (19 / 2 : Rat), «gasPermeability» := some ((84 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2 : Rat)), «rejectionRate» := (0 : Rat), «gasPermeability» := some ((129 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((25 : Rat)), «porosityReductionHigh» := some ((35 : Rat)), «surfaceReductionLow» := some ((15 : Rat)), «surfaceReductionHigh» := some ((25 : Rat)), «meltsTested» := some ((2 : Rat)), «staticLoad» := some ((2050 : Rat)) } : Answer),
   ({ «castingMass» := (450 : Rat), «minWallThickness» := some ((17 : Rat)), «maxWallThickness» := some ((50 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((300 : Rat)), «rejectionRate» := (12 : Rat), «gasPermeability» := some ((78 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := some ((8 : Rat)), «staticLoad» := some ((2010 : Rat)) } : Answer),
   ({ «castingMass» := (405 : Rat), «minWallThickness» := some ((12 : Rat)), «maxWallThickness» := some ((60 : Rat)), «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((1 : Rat)), «rejectionRate» := (100 : Rat), «gasPermeability» := some ((81 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((1 : Rat)), «rejectionRate» := (0 : Rat), «gasPermeability» := some ((139 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((24 : Rat)), «porosityReductionHigh» := some ((51 : Rat)), «surfaceReductionLow» := some ((18 : Rat)), «surfaceReductionHigh» := some ((34 : Rat)), «meltsTested» := some ((1 : Rat)), «staticLoad» := some ((2200 : Rat)) } : Answer),
   ({ «castingMass» := (465 : Rat), «minWallThickness» := some ((18 : Rat)), «maxWallThickness» := some ((51 : Rat)), «trialSetting» := «TrialSetting».«pilotFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((2 : Rat)), «rejectionRate» := (50 : Rat), «gasPermeability» := some ((66 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2 : Rat)), «rejectionRate» := (0 : Rat), «gasPermeability» := some ((119 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := some ((1 : Rat)), «staticLoad» := none } : Answer),
   ({ «castingMass» := (462 : Rat), «minWallThickness» := some ((18 : Rat)), «maxWallThickness» := some ((52 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := false, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((300 : Rat)), «rejectionRate» := (5 : Rat), «gasPermeability» := some ((135 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := some ((10 : Rat)), «staticLoad» := some ((2180 : Rat)) } : Answer),
   ({ «castingMass» := (412 : Rat), «minWallThickness» := some ((13 : Rat)), «maxWallThickness» := some ((64 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := false, «mixingTimeChanged» := true, «feedingChanged» := true, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((3200 : Rat)), «rejectionRate» := (45 / 4 : Rat), «gasPermeability» := some ((88 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := none, «porosityReductionHigh» := none, «surfaceReductionLow» := none, «surfaceReductionHigh» := none, «meltsTested» := some ((30 : Rat)), «staticLoad» := some ((2280 : Rat)) } : Answer),
   ({ «castingMass» := (50 : Rat), «minWallThickness» := some ((6 : Rat)), «maxWallThickness» := some ((30 : Rat)), «trialSetting» := «TrialSetting».«laboratory», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := true, «feedingChanged» := true, «aluminiumAdded» := true, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((300 : Rat)), «rejectionRate» := (14 : Rat), «gasPermeability» := some ((85 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((300 : Rat)), «rejectionRate» := (5 : Rat), «gasPermeability» := some ((136 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((40 : Rat)), «porosityReductionHigh» := some ((57 : Rat)), «surfaceReductionLow» := some ((31 : Rat)), «surfaceReductionHigh» := some ((49 : Rat)), «meltsTested» := some ((12 : Rat)), «staticLoad» := some ((560 : Rat)) } : Answer),
   ({ «castingMass» := (408 : Rat), «minWallThickness» := some ((13 : Rat)), «maxWallThickness» := some ((62 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := false, «mixtureChanged» := false, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((2000 : Rat)), «rejectionRate» := (49 / 5 : Rat), «gasPermeability» := some ((105 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2000 : Rat)), «rejectionRate» := (32 / 5 : Rat), «gasPermeability» := some ((106 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((15 : Rat)), «porosityReductionHigh» := some ((28 : Rat)), «surfaceReductionLow» := some ((12 : Rat)), «surfaceReductionHigh» := some ((23 : Rat)), «meltsTested» := some ((22 : Rat)), «staticLoad» := some ((2340 : Rat)) } : Answer),
   ({ «castingMass» := (395 : Rat), «minWallThickness» := some ((12 : Rat)), «maxWallThickness» := some ((56 : Rat)), «trialSetting» := «TrialSetting».«productionFoundry», «sandWashed» := true, «mixtureChanged» := true, «mixingTimeChanged» := false, «feedingChanged» := false, «aluminiumAdded» := false, «processResults» := [({ «processVersion» := «ProcessResultsProcessVersion».«original», «castingsInspected» := some ((1 : Rat)), «rejectionRate» := (100 : Rat), «gasPermeability» := some ((73 : Rat)) } : «ProcessResultsItem»), ({ «processVersion» := «ProcessResultsProcessVersion».«revised», «castingsInspected» := some ((2000 : Rat)), «rejectionRate» := (13 / 2 : Rat), «gasPermeability» := some ((122 : Rat)) } : «ProcessResultsItem»)], «porosityReductionLow» := some ((30 : Rat)), «porosityReductionHigh» := some ((55 : Rat)), «surfaceReductionLow» := some ((42 : Rat)), «surfaceReductionHigh» := some ((68 : Rat)), «meltsTested» := some ((25 : Rat)), «staticLoad» := some ((2300 : Rat)) } : Answer)]

/-- How can we cut the number of 20GL steel freight wagon side frames we have to scrap because of casting defects? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can we cut the number of 20GL steel freight wagon side frames we have to scrap because of casting defects?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R03.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R03
