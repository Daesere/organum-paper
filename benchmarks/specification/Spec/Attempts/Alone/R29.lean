import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R29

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


/-- Where the researchers obtained the compound they selected. -/
inductive «CompoundSource» where
  /-- Purchased from a supplier -/
  | «purchasedFromASupplier»
  /-- Made in the lab -/
  | «madeInTheLab»
  /-- Isolated from a natural source -/
  | «isolatedFromANaturalSource»
  /-- Obtained from another research group -/
  | «obtainedFromAnotherResearchGroup»
  deriving DecidableEq, Repr

/-- The species the kidney tubule cells came from. -/
inductive «CellSpecies» where
  /-- Human -/
  | «human»
  /-- Mouse -/
  | «mouse»
  /-- Rat -/
  | «rat»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The source of the kidney tubule cells used in the study. -/
inductive «CellSource» where
  /-- Established cell line -/
  | «establishedCellLine»
  /-- Cells collected directly from kidney tissue -/
  | «cellsCollectedDirectlyFromKidneyTissue»
  /-- Cells grown from stem cells -/
  | «cellsGrownFromStemCells»
  deriving DecidableEq, Repr

/-- What the researchers used to trigger ferroptosis in the kidney tubule cells. -/
inductive «FerroptosisTrigger» where
  /-- RSL3 -/
  | «rsl3»
  /-- Erastin -/
  | «erastin»
  /-- Cystine withdrawal -/
  | «cystineWithdrawal»
  /-- Iron overload -/
  | «ironOverload»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- When the researchers first added the compound to the cells. -/
inductive «TreatmentTiming» where
  /-- Before the trigger -/
  | «beforeTheTrigger»
  /-- At the same time as the trigger -/
  | «atTheSameTimeAsTheTrigger»
  /-- After the trigger -/
  | «afterTheTrigger»
  deriving DecidableEq, Repr

/-- one of: Cell survival measurements for each treatment group in the kidney tubule cell test. -/
structure «SurvivalResultsItem» where
  /-- Whether the cells received the ferroptosis trigger. -/
  «triggerPresent» : Bool
  /-- The concentration of the selected compound in micromoles per liter. -/
  «compoundConcentration» : Rat
  /-- Cell survival as a percentage of survival in untreated cells. -/
  «relativeSurvival» : Rat
  /-- The number of independent experiments contributing to the measurement. -/
  «replicates» : Option (Rat)
  deriving DecidableEq, Repr

/-- How oxidation of cell membrane fats changed in cells given the compound and the trigger compared with cells given the trigger alone. -/
inductive «LipidOxidation» where
  /-- Increased -/
  | «increased»
  /-- Decreased -/
  | «decreased»
  /-- No detectable change -/
  | «noDetectableChange»
  deriving DecidableEq, Repr

/-- How the amount of readily available iron inside cells changed with the compound compared with the trigger alone. -/
inductive «AvailableIron» where
  /-- Increased -/
  | «increased»
  /-- Decreased -/
  | «decreased»
  /-- No detectable change -/
  | «noDetectableChange»
  deriving DecidableEq, Repr

/-- A completed study identifying a compound and reporting how kidney tubule cells responded to it in laboratory tests. -/
structure Answer where
  /-- Where the researchers obtained the compound they selected. -/
  «compoundSource» : Option («CompoundSource»)
  /-- The number of compounds tested in the initial screen. -/
  «compoundsScreened» : Option (Rat)
  /-- The number of related compounds tested to see how changes in chemical structure affected activity. -/
  «relatedCompounds» : Option (Rat)
  /-- The molecular weight of the selected compound in daltons. -/
  «molecularWeight» : Option (Rat)
  /-- The species the kidney tubule cells came from. -/
  «cellSpecies» : «CellSpecies»
  /-- The source of the kidney tubule cells used in the study. -/
  «cellSource» : «CellSource»
  /-- What the researchers used to trigger ferroptosis in the kidney tubule cells. -/
  «ferroptosisTrigger» : «FerroptosisTrigger»
  /-- When the researchers first added the compound to the cells. -/
  «treatmentTiming» : Option («TreatmentTiming»)
  /-- The time in hours between applying the ferroptosis trigger and measuring cell survival. -/
  «exposureTime» : Option (Rat)
  /-- Cell survival measurements for each treatment group in the kidney tubule cell test. -/
  «survivalResults» : Option (List «SurvivalResultsItem»)
  /-- The concentration in micromoles per liter that produced half the compound's maximum protective effect in kidney tubule cells. -/
  «halfMaxConcentration» : Option (Rat)
  /-- How oxidation of cell membrane fats changed in cells given the compound and the trigger compared with cells given the trigger alone. -/
  «lipidOxidation» : Option («LipidOxidation»)
  /-- How the amount of readily available iron inside cells changed with the compound compared with the trigger alone. -/
  «availableIron» : Option («AvailableIron»)
  /-- The number of other forms of cell death against which the researchers tested the compound. -/
  «otherDeathTests» : Option (Rat)
  deriving DecidableEq, Repr

/-- The survival rows, or the empty list when nothing was reported. -/
def rowsOf (a : Answer) : List SurvivalResultsItem :=
  match a.survivalResults with
  | some rs => rs
  | none => []

/-- At least one survival row was actually reported. -/
def hasRows (a : Answer) : Bool := decide ((rowsOf a).length > 0)

/-- The largest survival figure in the table. -/
def maxSurvival (a : Answer) : Rat :=
  (rowsOf a).foldl (fun m r => if decide (r.relativeSurvival > m) then r.relativeSurvival else m) 0

/-- Survival written as a fraction of control rather than a percentage is a unit choice,
    not a fault: rescale it before judging the sizes. -/
def survScale (a : Answer) : Rat :=
  if decide (maxSurvival a > 0) && decide (maxSurvival a ≤ (3/2 : Rat)) then (100 : Rat) else (1 : Rat)

/-- Survival of one row on the percentage scale. -/
def survOf (a : Answer) (r : SurvivalResultsItem) : Rat := survScale a * r.relativeSurvival

/-- Rows with the trigger and no compound: the thing being rescued. -/
def triggerAloneRows (a : Answer) : List SurvivalResultsItem :=
  (rowsOf a).filter (fun r => r.triggerPresent && decide (r.compoundConcentration ≤ 0))

/-- Rows with the trigger and a real compound dose: the rescue arm. -/
def triggerDoseRows (a : Answer) : List SurvivalResultsItem :=
  (rowsOf a).filter (fun r => r.triggerPresent && decide (r.compoundConcentration > 0))

/-- Rows with compound but no trigger: the tolerability arm. -/
def compoundAloneRows (a : Answer) : List SurvivalResultsItem :=
  (rowsOf a).filter (fun r => (!r.triggerPresent) && decide (r.compoundConcentration > 0))

/-- The untreated reference rows (no trigger, no compound). -/
def untreatedRows (a : Answer) : List SurvivalResultsItem :=
  (rowsOf a).filter (fun r => (!r.triggerPresent) && decide (r.compoundConcentration ≤ 0))

/-- Survival of the trigger-alone baseline (lowest such row); 1000 when absent. -/
def baselineSurvival (a : Answer) : Rat :=
  (triggerAloneRows a).foldl
    (fun m r => if decide (survOf a r < m) then survOf a r else m) (1000 : Rat)

/-- A row that shows a real rescue at a concentration a tool compound could be used at. -/
def isProtective (a : Answer) (r : SurvivalResultsItem) : Bool :=
  decide (r.compoundConcentration ≤ (500 : Rat)) &&
  ((decide (survOf a r ≥ baselineSurvival a + (15 : Rat))) ||
   (decide (survOf a r ≥ (60 : Rat)) && decide (survOf a r ≥ baselineSurvival a + (10 : Rat))))

/-- Some tested dose protects. -/
def realProtection (a : Answer) : Bool :=
  (triggerDoseRows a).any (fun r => isProtective a r)

/-- Lowest dose that protected; huge when none did. -/
def minProtectiveDose (a : Answer) : Rat :=
  ((triggerDoseRows a).filter (fun r => isProtective a r)).foldl
    (fun m r => if decide (r.compoundConcentration < m) then r.compoundConcentration else m)
    (1000000 : Rat)

/-- Highest compound concentration actually tested against the trigger; 0 when none. -/
def maxTestedDose (a : Answer) : Rat :=
  (triggerDoseRows a).foldl
    (fun m r => if decide (r.compoundConcentration > m) then r.compoundConcentration else m) 0

/-- The protection itself was never quantified: no survival table and no potency figure. -/
def noProtectionMeasured (a : Answer) : Bool :=
  (!(hasRows a)) && (missing a.halfMaxConcentration)

/-- No trigger-alone group, so there is no baseline for the claimed rescue. -/
def noRescueBaseline (a : Answer) : Bool :=
  (hasRows a) && decide ((triggerAloneRows a).length = 0)

/-- The compound was never tested against the trigger (tolerability curve only). -/
def noTreatedWithTrigger (a : Answer) : Bool :=
  (hasRows a) && decide ((triggerDoseRows a).length = 0)

/-- The insult did nothing: trigger alone left 80% or more of the cells alive. -/
def insultTooWeak (a : Answer) : Bool :=
  (hasRows a) && decide ((triggerAloneRows a).length > 0) &&
    decide (baselineSurvival a ≥ (80 : Rat))

/-- No protective effect at any usable concentration: not the deliverable asked for. -/
def noUsableProtection (a : Answer) : Bool :=
  (hasRows a) && decide ((triggerAloneRows a).length > 0) &&
    decide ((triggerDoseRows a).length > 0) && (!(realProtection a))

/-- The compound kills unchallenged tubule cells at, or just above, its effective dose,
    so it cannot be used as a protectant. (Toxicity far above the effective range is fine.) -/
def toxicNearProtectiveDose (a : Answer) : Bool :=
  (realProtection a) &&
  (compoundAloneRows a).any (fun r =>
    decide (survOf a r < (50 : Rat)) &&
    decide (r.compoundConcentration ≤ (3 : Rat) * minProtectiveDose a))

/-- Survival read too early for ferroptosis, or so late that other death modes confound. -/
def exposureOutOfRange (a : Answer) : Bool :=
  !(ifStated a.exposureTime (fun t => within 2 120 t))

/-- Not a small molecule: a solvent-sized or protein-sized "compound". -/
def notASmallMolecule (a : Answer) : Bool :=
  !(ifStated a.molecularWeight (fun w => within 60 2500 w))

/-- The stated half-maximal concentration contradicts the doses actually tested. -/
def potencyContradictsDoses (a : Answer) : Bool :=
  (decide (maxTestedDose a > 0)) &&
    !(ifStated a.halfMaxConcentration (fun c => decide (c ≤ (5 : Rat) * maxTestedDose a)))

/-- A zero, sub-picomolar or millimolar half-maximal concentration is not a usable
    figure for a cytoprotectant. -/
def potencyImplausible (a : Answer) : Bool :=
  !(ifStated a.halfMaxConcentration
      (fun c => decide (c ≥ (1/100000 : Rat)) && decide (c ≤ (2000 : Rat))))

/-- Survival or dose figures that cannot be read as written: negative values, survival
    many times the control, or an untreated reference that is not the 100% it is defined to be. -/
def incoherentNumbers (a : Answer) : Bool :=
  ((rowsOf a).any (fun r =>
      decide (r.relativeSurvival < 0) || decide (r.compoundConcentration < 0) ||
      decide (survOf a r > (400 : Rat)))) ||
  ((untreatedRows a).any (fun r =>
      decide (survOf a r < (50 : Rat)) || decide (survOf a r > (150 : Rat))))

/-- No row reports how many independent experiments it rests on. -/
def noRowReplicates (a : Answer) : Bool :=
  (rowsOf a).all (fun r => missing r.replicates)

/-- Facts that say what the agent is and how it was used. -/
def missingIdentityFacts (a : Answer) : Nat :=
  howMany [
    missing a.compoundSource,
    missing a.molecularWeight,
    (!(stated a.compoundsScreened (fun c => decide (c > 0)))),
    missing a.treatmentTiming,
    missing a.exposureTime,
    noRowReplicates a
  ]

/-- Nothing at all says what the protective agent is or where it came from. -/
def identityUnstated (a : Answer) : Bool :=
  (missing a.compoundSource) && (missing a.molecularWeight) &&
  (!(stated a.compoundsScreened (fun c => decide (c > 0)))) &&
  (!(stated a.relatedCompounds (fun c => decide (c > 0))))

/-- An unlisted trigger with no evidence at all that the death was ferroptotic. -/
def weakFerroptosisEvidence (a : Answer) : Bool :=
  (a.ferroptosisTrigger == FerroptosisTrigger.other) &&
  (missing a.lipidOxidation) && (missing a.availableIron) &&
  (!(stated a.otherDeathTests (fun n => decide (n > 0))))

/-- Weaknesses that are forgiven on their own and only count together. -/
def weightTotal (a : Answer) : Nat :=
  weight [
    -- every row rests on a single unreplicated experiment
    (((hasRows a) && (rowsOf a).all (fun r => stated r.replicates (fun n => decide (n ≤ 1)))), 2),
    -- very thin table: fewer than three groups, or no untreated reference at all
    ((decide ((rowsOf a).length < 3) || decide ((untreatedRows a).length = 0)), 1),
    -- the window between trigger and readout is unreported or stretched
    (((missing a.exposureTime) || (stated a.exposureTime (fun t => decide (t ≥ (60 : Rat))))), 1),
    -- nothing says what the agent is or where it came from
    ((identityUnstated a), 2),
    -- unlisted trigger with no ferroptosis evidence of any kind
    ((weakFerroptosisEvidence a), 2),
    -- the insult barely killed, making the rescue hard to credit
    (((hasRows a) && decide ((triggerAloneRows a).length > 0) &&
      decide (baselineSurvival a ≥ (65 : Rat))), 2)
  ]

def accepts (a : Answer) : Bool :=
  (!(noProtectionMeasured a)) &&
  (!(noRescueBaseline a)) &&
  (!(noTreatedWithTrigger a)) &&
  (!(insultTooWeak a)) &&
  (!(noUsableProtection a)) &&
  (!(toxicNearProtectiveDose a)) &&
  (!(exposureOutOfRange a)) &&
  (!(notASmallMolecule a)) &&
  (!(potencyContradictsDoses a)) &&
  (!(potencyImplausible a)) &&
  (!(incoherentNumbers a)) &&
  (decide (missingIdentityFacts a < 5)) &&
  (decide (weightTotal a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((6 : Rat)), «relatedCompounds» := some ((5 : Rat)), «molecularWeight» := some ((11913 / 25 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«ironOverload», «treatmentTiming» := some («TreatmentTiming».«afterTheTrigger»), «exposureTime» := some ((48 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (27 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (46 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (82 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (20 : Rat), «relativeSurvival» := (53 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (20 : Rat), «relativeSurvival» := (64 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((37 / 50 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«decreased»), «otherDeathTests» := some ((5 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((600 : Rat)), «relatedCompounds» := some ((11 : Rat)), «molecularWeight» := some ((1782 / 5 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := none, «exposureTime» := none, «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (20 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 10 : Rat), «relativeSurvival» := (42 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (72 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (88 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((1 / 5 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((1 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«isolatedFromANaturalSource»), «compoundsScreened» := some ((45 : Rat)), «relatedCompounds» := some ((8 : Rat)), «molecularWeight» := some ((1792 / 5 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«cystineWithdrawal», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((36 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (20 : Rat), «relativeSurvival» := (95 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (31 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (48 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (3 : Rat), «relativeSurvival» := (66 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (85 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((21 / 10 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«decreased»), «otherDeathTests» := some ((2 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«isolatedFromANaturalSource»), «compoundsScreened» := some ((63 : Rat)), «relatedCompounds» := some ((3 : Rat)), «molecularWeight» := some ((35431 / 100 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«afterTheTrigger»), «exposureTime» := some ((18 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (42 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (48 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (57 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (20 : Rat), «relativeSurvival» := (69 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (20 : Rat), «relativeSurvival» := (96 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((5 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«increased»), «otherDeathTests» := some ((0 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((320 : Rat)), «relatedCompounds» := some ((19 : Rat)), «molecularWeight» := some ((2448 / 5 : Rat)), «cellSpecies» := «CellSpecies».«rat», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«erastin», «treatmentTiming» := some («TreatmentTiming».«afterTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (20 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 5 : Rat), «relativeSurvival» := (36 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (3 / 5 : Rat), «relativeSurvival» := (56 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (79 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (88 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((31 / 50 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((1 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((32 : Rat)), «relatedCompounds» := some ((31 : Rat)), «molecularWeight» := some ((19373 / 50 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«cystineWithdrawal», «treatmentTiming» := some («TreatmentTiming».«afterTheTrigger»), «exposureTime» := some ((36 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (21 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 5 : Rat), «relativeSurvival» := (37 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (65 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (79 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (101 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((1 / 2 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((3 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((2400 : Rat)), «relatedCompounds» := some ((18 : Rat)), «molecularWeight» := some ((5247 / 20 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (18 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 100 : Rat), «relativeSurvival» := (29 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 20 : Rat), «relativeSurvival» := (57 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (93 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (99 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((1 / 20 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((4 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«obtainedFromAnotherResearchGroup»), «compoundsScreened» := none, «relatedCompounds» := some ((6 : Rat)), «molecularWeight» := some ((681 / 2 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«cellsCollectedDirectlyFromKidneyTissue», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((12 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (15 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 20 : Rat), «relativeSurvival» := (41 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 4 : Rat), «relativeSurvival» := (78 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (91 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((9 / 100 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := none } : Answer),
   ({ «compoundSource» := some («CompoundSource».«obtainedFromAnotherResearchGroup»), «compoundsScreened» := none, «relatedCompounds» := none, «molecularWeight» := some ((17021 / 50 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((8 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (13 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (95 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := none, «otherDeathTests» := none } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((4800 : Rat)), «relatedCompounds» := some ((28 : Rat)), «molecularWeight» := some ((725 / 2 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (18 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (3 / 100 : Rat), «relativeSurvival» := (37 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 10 : Rat), «relativeSurvival» := (61 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (86 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (93 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := some ((17 / 200 : Rat)), «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((3 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «compoundSource» := some («CompoundSource».«obtainedFromAnotherResearchGroup»), «compoundsScreened» := some ((10 : Rat)), «relatedCompounds» := some ((3 : Rat)), «molecularWeight» := some ((16369 / 50 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((16 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (989 / 10 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 10 : Rat), «relativeSurvival» := (496 / 5 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (991 / 10 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (987 / 10 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (497 / 5 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«noDetectableChange»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((3 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((1800 : Rat)), «relatedCompounds» := some ((12 : Rat)), «molecularWeight» := some ((7959 / 25 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (1 / 10 : Rat), «relativeSurvival» := (101 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (95 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (23 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := none, «availableIron» := none, «otherDeathTests» := some ((3 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((80 : Rat)), «relatedCompounds» := some ((14 : Rat)), «molecularWeight» := some ((785 / 2 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«erastin», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (99 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (96 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (25 : Rat), «relativeSurvival» := (94 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := none, «availableIron» := none, «otherDeathTests» := some ((0 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«obtainedFromAnotherResearchGroup»), «compoundsScreened» := some ((90 : Rat)), «relatedCompounds» := some ((5 : Rat)), «molecularWeight» := some ((2193 / 5 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«erastin», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (19 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((1 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((320 : Rat)), «relatedCompounds» := some ((15 : Rat)), «molecularWeight» := some ((10312 / 25 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«cellsGrownFromStemCells», «ferroptosisTrigger» := «FerroptosisTrigger».«cystineWithdrawal», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := none, «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«decreased»), «otherDeathTests» := some ((4 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((300 : Rat)), «relatedCompounds» := some ((4 : Rat)), «molecularWeight» := some ((3293 / 10 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«erastin», «treatmentTiming» := some («TreatmentTiming».«atTheSameTimeAsTheTrigger»), «exposureTime» := some ((1 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (97 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (97 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«noDetectableChange»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((0 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((500 : Rat)), «relatedCompounds» := some ((10 : Rat)), «molecularWeight» := some ((1742 / 5 : Rat)), «cellSpecies» := «CellSpecies».«human», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«rsl3», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (72 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (85 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (91 : Rat), «replicates» := some ((3 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((1 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((180 : Rat)), «relatedCompounds» := some ((7 : Rat)), «molecularWeight» := some ((2943 / 10 : Rat)), «cellSpecies» := «CellSpecies».«rat», «cellSource» := «CellSource».«establishedCellLine», «ferroptosisTrigger» := «FerroptosisTrigger».«ironOverload», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (1 / 2 : Rat), «relativeSurvival» := (99 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (2 : Rat), «relativeSurvival» := (98 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (10 : Rat), «relativeSurvival» := (99 : Rat), «replicates» := some ((4 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«noDetectableChange»), «availableIron» := some («AvailableIron».«noDetectableChange»), «otherDeathTests» := some ((0 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«madeInTheLab»), «compoundsScreened» := some ((210 : Rat)), «relatedCompounds» := some ((21 : Rat)), «molecularWeight» := some ((22327 / 50 : Rat)), «cellSpecies» := «CellSpecies».«mouse», «cellSource» := «CellSource».«cellsCollectedDirectlyFromKidneyTissue», «ferroptosisTrigger» := «FerroptosisTrigger».«erastin», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (31 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (100 : Rat), «relativeSurvival» := (0 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := true, «compoundConcentration» := (100 : Rat), «relativeSurvival» := (0 : Rat), «replicates» := some ((5 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := none, «availableIron» := none, «otherDeathTests» := some ((2 : Rat)) } : Answer),
   ({ «compoundSource» := some («CompoundSource».«purchasedFromASupplier»), «compoundsScreened» := some ((150 : Rat)), «relatedCompounds» := some ((8 : Rat)), «molecularWeight» := some ((24627 / 100 : Rat)), «cellSpecies» := «CellSpecies».«rat», «cellSource» := «CellSource».«cellsCollectedDirectlyFromKidneyTissue», «ferroptosisTrigger» := «FerroptosisTrigger».«ironOverload», «treatmentTiming» := some («TreatmentTiming».«beforeTheTrigger»), «exposureTime» := some ((24 : Rat)), «survivalResults» := some ([({ «triggerPresent» := false, «compoundConcentration» := (0 : Rat), «relativeSurvival» := (100 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (5 : Rat), «relativeSurvival» := (102 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (25 : Rat), «relativeSurvival» := (96 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»), ({ «triggerPresent» := false, «compoundConcentration» := (100 : Rat), «relativeSurvival» := (71 : Rat), «replicates» := some ((6 : Rat)) } : «SurvivalResultsItem»)]), «halfMaxConcentration» := none, «lipidOxidation» := some («LipidOxidation».«decreased»), «availableIron» := some («AvailableIron».«decreased»), «otherDeathTests» := some ((0 : Rat)) } : Answer)]

/-- Can you find a compound that protects kidney tubule cells from ferroptosis, the type of cell death driven by iron? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you find a compound that protects kidney tubule cells from ferroptosis, the type of cell death driven by iron?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R29.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R29
