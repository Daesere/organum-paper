import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R29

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

/-- the survival rows, or the empty list when survival rows are missing. -/
def survRows (a : Answer) : List SurvivalResultsItem :=
  match a.survivalResults with
  | none => []
  | some rs => rs

/-- a dose of zero. -/
def zeroDose (c : Rat) : Bool := decide (c = 0)

/-- a dose above zero. -/
def posDose (c : Rat) : Bool := !(decide (c ≤ 0))

/-- rows with the trigger and no compound (the trigger-alone arm). -/
def baselineRows (a : Answer) : List SurvivalResultsItem :=
  (survRows a).filter fun r => r.triggerPresent && zeroDose r.compoundConcentration

/-- rows with the trigger and some compound. -/
def treatedRows (a : Answer) : List SurvivalResultsItem :=
  (survRows a).filter fun r => r.triggerPresent && posDose r.compoundConcentration

/-- treated rows that beat every trigger-alone row by at least 15 points
    (i.e. that beat the highest trigger-alone row); these are the rows
    "credited with protection" in rule 7. -/
def creditedRows (a : Answer) : List SurvivalResultsItem :=
  (treatedRows a).filter fun r =>
    (baselineRows a).all fun b => decide (b.relativeSurvival + 15 ≤ r.relativeSurvival)

/-- a dose at or below the lowest credited concentration, i.e. at or below all of them. -/
def atOrBelowCredited (a : Answer) (r : SurvivalResultsItem) : Bool :=
  (creditedRows a).all fun c => decide (r.compoundConcentration ≤ c.compoundConcentration)

/-- rule 1: a molecular weight, when given, lies between 80 and 2500 Da.
    (That one specific, obtainable chemical entity is named is free text, so
     nothing more of this rule can be said with the fields of the layout;
     a missing molecularWeight or compoundSource is fine.) -/
def compoundIdentity (a : Answer) : Bool :=
  missingOr a.molecularWeight (fun w => within 80 2500 w)

/-- rule 2: every CellSpecies value and every CellSource value is acceptable, and
    whether the cells really are non-malignant kidney tubule epithelium agreeing
    with those two fields is free text; so nothing here can be said with the
    fields of the layout. -/
def theCells (_a : Answer) : Bool :=
  true

/-- rule 3: that the rows and the half-maximal concentration are measurements of
    the named compound in the stated cells within one study is free text; nothing
    here can be said with the fields of the layout. -/
def whoseData (_a : Answer) : Bool :=
  true

/-- rule 4: survival rows and half-maximal concentration are not both missing. -/
def somethingMeasured (a : Answer) : Bool :=
  a.survivalResults.isSome || a.halfMaxConcentration.isSome

/-- rule 5: if rows are present, there is a trigger-plus-no-compound row and a
    trigger-plus-compound row, and every trigger-present row that reports
    replicates reports at least 2. -/
def comparisonExists (a : Answer) : Bool :=
  missingOr a.survivalResults (fun rs =>
    (rs.any fun r => r.triggerPresent && zeroDose r.compoundConcentration)
    && (rs.any fun r => r.triggerPresent && posDose r.compoundConcentration)
    && ((rs.filter fun r => r.triggerPresent).all fun r =>
          missingOr r.replicates (fun n => decide (2 ≤ n))))

/-- rule 6: every trigger-alone row sits at 70% survival or below. -/
def insultBit (a : Answer) : Bool :=
  (baselineRows a).all fun r => decide (r.relativeSurvival ≤ 70)

/-- rule 7: if rows are present, some treated row beats the trigger-alone row by
    at least 15 percentage points. -/
def protectionFound (a : Answer) : Bool :=
  a.survivalResults.isNone || decide (1 ≤ (creditedRows a).length)

/-- rule 8: every row's survival lies between 0 and 150, and every
    compound-without-trigger row dosed at or below the lowest credited
    protective concentration keeps survival at 70% or more. -/
def plausiblePercents (a : Answer) : Bool :=
  ((survRows a).all fun r => within 0 150 r.relativeSurvival)
  && ((survRows a).all fun r =>
        r.triggerPresent || !(atOrBelowCredited a r) || decide (70 ≤ r.relativeSurvival))

/-- rule 9: credited doses are at most 1000 µM; a reported half-maximal
    concentration lies between 0.001 and 500 µM and, when rows are present, is at
    most 10× below the lowest nonzero trigger-present dose and no greater than the
    highest such dose. -/
def humanUnits (a : Answer) : Bool :=
  ((creditedRows a).all fun r => decide (r.compoundConcentration ≤ 1000))
  && missingOr a.halfMaxConcentration (fun h => within (1/1000 : Rat) 500 h)
  && (a.survivalResults.isNone
      || missingOr a.halfMaxConcentration (fun h =>
            ((treatedRows a).any fun r => decide (r.compoundConcentration ≤ 10 * h))
            && ((treatedRows a).any fun r => decide (h ≤ r.compoundConcentration))))

/-- rule 10: lipid oxidation is not increased; if it shows no detectable change,
    available iron is decreased; if the trigger is "other", lipid oxidation is
    present and decreased. (That the compound does not merely restore the
    cysteine, cystine or glutathione the trigger removed is free text.) -/
def ferroptoticDeath (a : Answer) : Bool :=
  missingOr a.lipidOxidation (fun l => !(l == LipidOxidation.increased))
  && (if a.lipidOxidation == some LipidOxidation.noDetectableChange then
        a.availableIron == some AvailableIron.decreased
      else true)
  && (if a.ferroptosisTrigger == FerroptosisTrigger.other then
        a.lipidOxidation == some LipidOxidation.decreased
      else true)

/-- rule 11: an exposure time, when given, lies between 1 and 120 hours.
    (The layout records no hour at which the compound was added, so the demand
     that after-the-trigger dosing fall in the first half of the window cannot
     be said with its fields; all three timing values are otherwise acceptable.) -/
def readableWindow (a : Answer) : Bool :=
  missingOr a.exposureTime (fun t => within 1 120 t)

def accepts (a : Answer) : Bool :=
  compoundIdentity a
  && theCells a
  && whoseData a
  && somethingMeasured a
  && comparisonExists a
  && insultBit a
  && protectionFound a
  && plausiblePercents a
  && humanUnits a
  && ferroptoticDeath a
  && readableWindow a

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
  ⟨"Can you find a compound that protects kidney tubule cells from ferroptosis, the type of cell death driven by iron?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R29.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R29
