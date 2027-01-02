import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R03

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

/-- This entry describes the original process. -/
def isOriginal (r : ProcessResultsItem) : Bool :=
  r.processVersion == .original

/-- This entry describes the revised process. -/
def isRevised (r : ProcessResultsItem) : Bool :=
  r.processVersion == .revised

/-- Some pair of an original and a revised entry passes the test. -/
def somePair (a : Answer) (p : ProcessResultsItem → ProcessResultsItem → Bool) : Bool :=
  a.processResults.any (fun o =>
    (isOriginal o) && (a.processResults.any (fun r => (isRevised r) && (p o r))))

/-- A handful of castings gives no meaningful reject percentage.
    A count that is not given is tolerable. -/
def enoughCastings (r : ProcessResultsItem) : Bool :=
  ifStated r.castingsInspected (fun n => decide (n ≥ 12))

/-- The original process must have a scrap problem, without scrapping everything. -/
def usableBaseline (o : ProcessResultsItem) : Bool :=
  within (2/5 : Rat) (92 : Rat) o.rejectionRate

/-- With about one reject expected, the comparison shows nothing whatever the truth is.
    Count times percentage is one hundred times the number of rejects.
    Both groups are judged by the original rate, so the outcome plays no part. -/
def enoughRejects (o r : ProcessResultsItem) : Bool :=
  (ifStated o.castingsInspected (fun n => decide (n * o.rejectionRate ≥ 150))) &&
  (ifStated r.castingsInspected (fun n => decide (n * o.rejectionRate ≥ 100)))

/-- A before and after that can really be compared. -/
def usablePair (o r : ProcessResultsItem) : Bool :=
  (enoughCastings o) && (enoughCastings r) && (usableBaseline o) &&
  (within (0 : Rat) (100 : Rat) r.rejectionRate) && (enoughRejects o r)

/-- Spoils: no usable reject rate for both the old and the new process,
    so nobody can tell whether scrap was cut. -/
def noComparison (a : Answer) : Bool :=
  !(somePair a usablePair)

/-- Spoils: nothing in the process was changed, so there is nothing to adopt. -/
def nothingChanged (a : Answer) : Bool :=
  !(a.sandWashed || a.mixtureChanged || a.mixingTimeChanged || a.feedingChanged || a.aluminiumAdded)

/-- Spoils: the mass is not that of a full freight wagon side frame
    (a small sample or model, or another much heavier part). -/
def wrongMass (a : Answer) : Bool :=
  !(within (170 : Rat) (1100 : Rat) a.castingMass)

/-- Spoils: walls that no side frame has, so the defects are of another kind. -/
def wrongWalls (a : Answer) : Bool :=
  (!(ifStated a.minWallThickness (fun t => within (4 : Rat) (45 : Rat) t))) ||
  (!(ifStated a.maxWallThickness (fun t => within (8 : Rat) (180 : Rat) t)))

/-- Spoils: laboratory work alone does not show scrap under foundry conditions. -/
def laboratoryOnly (a : Answer) : Bool :=
  a.trialSetting == .laboratory

/-- The number inspected is not given for one of the two versions. -/
def countsMissing (a : Answer) : Bool :=
  !(somePair a (fun o r => (!(missing o.castingsInspected)) && (!(missing r.castingsInspected))))

/-- The gas permeability is not given for one of the two versions. -/
def permeabilityMissing (a : Answer) : Bool :=
  !(somePair a (fun o r => (!(missing o.gasPermeability)) && (!(missing r.gasPermeability))))

/-- How many descriptive facts are missing. Extras such as load tests are not counted. -/
def missingFacts (a : Answer) : Nat :=
  howMany [
    missing a.minWallThickness,
    missing a.maxWallThickness,
    countsMissing a,
    permeabilityMissing a
  ]

/-- Spoils: the person can't tell what was cast, in what mould and how many. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (missingFacts a ≥ 4)

/-- Weakness: no usable pair in which both groups have a fair size. -/
def smallGroups (a : Answer) : Bool :=
  !(somePair a (fun o r =>
    (usablePair o r) &&
    (ifStated o.castingsInspected (fun n => decide (n ≥ 30))) &&
    (ifStated r.castingsInspected (fun n => decide (n ≥ 30)))))

/-- Weakness: hardly any scrap to cut, or a process out of control. -/
def marginalBaseline (a : Answer) : Bool :=
  !(somePair a (fun o r =>
    (usablePair o r) && (within (4/5 : Rat) (60 : Rat) o.rejectionRate)))

/-- The thinnest wall is said to be thicker than the thickest one. -/
def wallsContradict (a : Answer) : Bool :=
  stated a.minWallThickness (fun lo =>
    stated a.maxWallThickness (fun hi => decide (lo > hi)))

/-- Weakness: side figures that are impossible or hard to believe and damage trust. -/
def doubtfulFigures (a : Answer) : Bool :=
  (wallsContradict a) ||
  (stated a.porosityReductionHigh (fun x => decide (x > 100))) ||
  (stated a.surfaceReductionHigh (fun x => decide (x > 100))) ||
  (stated a.staticLoad (fun x => (decide (x < 300)) || (decide (x > 20000)))) ||
  (a.processResults.any (fun r =>
    stated r.gasPermeability (fun g => (decide (g < 20)) || (decide (g > 2000)))))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (smallGroups a, 2),
    (a.trialSetting == .pilotFoundry, 1),
    (!(within (230 : Rat) (800 : Rat) a.castingMass), 1),
    (marginalBaseline a, 1),
    (decide (missingFacts a ≥ 3), 1),
    (doubtfulFigures a, 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(noComparison a)) &&
  (!(nothingChanged a)) &&
  (!(wrongMass a)) &&
  (!(wrongWalls a)) &&
  (!(laboratoryOnly a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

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
  ⟨"How can we cut the number of 20GL steel freight wagon side frames we have to scrap because of casting defects?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R03.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R03
