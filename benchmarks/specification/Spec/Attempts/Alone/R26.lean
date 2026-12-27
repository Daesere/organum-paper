import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R26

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


/-- type of cell or experimental system used -/
inductive «CellSystem» where
  /-- human cell line -/
  | «humanCellLine»
  /-- primary human cells -/
  | «primaryHumanCells»
  /-- yeast -/
  | «yeast»
  /-- animal tissue -/
  | «animalTissue»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- name of the ANT isoform tested -/
inductive «IsoformsTestedIsoformName» where
  /-- ANT1 -/
  | «ant1»
  /-- ANT2 -/
  | «ant2»
  /-- ANT3 -/
  | «ant3»
  /-- ANT4 -/
  | «ant4»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: individual ANT isoforms evaluated in the study -/
structure «IsoformsTestedItem» where
  /-- name of the ANT isoform tested -/
  «isoformName» : «IsoformsTestedIsoformName»
  /-- measured forward ADP-in/ATP-out transport rate in nmol/min/mg protein -/
  «forwardRate» : Option (Rat)
  /-- measured reverse ATP-in/ADP-out transport rate in nmol/min/mg protein -/
  «reverseRate» : Option (Rat)
  /-- measured expression level of the re-expressed isoform as a fold change relative to wild-type -/
  «expressionLevel» : Option (Rat)
  deriving DecidableEq, Repr

/-- method used to express each individual isoform -/
inductive «ReexpressionMethod» where
  /-- plasmid transfection -/
  | «plasmidTransfection»
  /-- viral transduction -/
  | «viralTransduction»
  /-- genome editing -/
  | «genomeEditing»
  /-- cell-free reconstitution -/
  | «cellFreeReconstitution»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- chemical inhibitor used to impair mitochondrial respiration -/
inductive «InhibitorUsed» where
  /-- oligomycin -/
  | «oligomycin»
  /-- rotenone -/
  | «rotenone»
  /-- antimycin A -/
  | «antimycinA»
  /-- CCCP or FCCP -/
  | «cccpOrFccp»
  /-- multiple inhibitors -/
  | «multipleInhibitors»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- A completed experimental study comparing the ADP/ATP transport kinetics and cellular bioenergetics of human cells expressing individual ANT isoforms. -/
structure Answer where
  /-- type of cell or experimental system used -/
  «cellSystem» : «CellSystem»
  /-- whether endogenous ANT isoforms were knocked out before testing individual isoforms -/
  «endogenousKnockout» : Bool
  /-- individual ANT isoforms evaluated in the study -/
  «isoformsTested» : List «IsoformsTestedItem»
  /-- whether forward ADP-in/ATP-out exchange kinetics were measured -/
  «forwardExchangeMeasured» : Bool
  /-- whether reverse ATP-in/ADP-out exchange kinetics were measured -/
  «reverseExchangeMeasured» : Bool
  /-- whether an unmodified wild-type or un-rescued knockout control was included -/
  «controlConditionIncluded» : Bool
  /-- method used to express each individual isoform -/
  «reexpressionMethod» : Option («ReexpressionMethod»)
  /-- whether cells were challenged with a respiratory inhibitor -/
  «respiratoryInhibitionTested» : Bool
  /-- chemical inhibitor used to impair mitochondrial respiration -/
  «inhibitorUsed» : Option («InhibitorUsed»)
  /-- whether baseline cellular oxygen consumption or respiration rate was measured -/
  «basalRespirationMeasured» : Option (Bool)
  /-- number of independent experimental replicates per condition (count) -/
  «numberOfReplicates» : Option (Rat)
  /-- whether different forward transport rates were observed between the tested isoforms -/
  «isoformDifferenceInForwardRate» : Bool
  /-- whether different reverse transport rates were observed between the tested isoforms -/
  «isoformDifferenceInReverseRate» : Bool
  /-- whether cells expressing different isoforms differed in resilience under respiratory inhibition -/
  «isoformDifferenceInInhibitionResilience» : Option (Bool)
  deriving DecidableEq, Repr

/-- the three isoform names the question actually names -/
def isRequiredIso (n : IsoformsTestedIsoformName) : Bool :=
  (n == IsoformsTestedIsoformName.ant1) ||
  (n == IsoformsTestedIsoformName.ant2) ||
  (n == IsoformsTestedIsoformName.ant3)

/-- the entries for the three isoforms the question is about -/
def reqItems (a : Answer) : List IsoformsTestedItem :=
  a.isoformsTested.filter (fun i => isRequiredIso i.isoformName)

/-- is a given isoform present in the list at all -/
def hasIso (a : Answer) (n : IsoformsTestedIsoformName) : Bool :=
  a.isoformsTested.any (fun i => i.isoformName == n)

/-- SPOILS: the asked comparison needs all of ANT1, ANT2 and ANT3; two of three, a single
    isoform, or an `other`-only list is not the comparison that was requested -/
def hasAllThree (a : Answer) : Bool :=
  (hasIso a IsoformsTestedIsoformName.ant1) &&
  (hasIso a IsoformsTestedIsoformName.ant2) &&
  (hasIso a IsoformsTestedIsoformName.ant3)

/-- SPOILS: a listed isoform stated at zero (or a nonsense negative) expression was never
    actually expressed, so that arm of the comparison is effectively absent -/
def notExpressed (a : Answer) : Bool :=
  (reqItems a).any (fun i => stated i.expressionLevel (fun e => decide (e ≤ 0)))

/-- purified protein in liposomes: there is no endogenous carrier background to remove -/
def isCellFree (a : Answer) : Bool :=
  a.reexpressionMethod == some ReexpressionMethod.cellFreeReconstitution

/-- SPOILS: in any cell or yeast host the endogenous ANT2/ANT3 (or yeast Aac) background swamps
    the single re-expressed isoform, so the measured exchange cannot be attributed to it -/
def knockoutOk (a : Answer) : Bool :=
  a.endogenousKnockout || (isCellFree a)

/-- SPOILS: native animal-tissue mitochondria measure rodent carriers, a stand-in for the human
    isoforms asked about, unless human isoforms were actually introduced -/
def animalTissueOk (a : Answer) : Bool :=
  (!(a.cellSystem == CellSystem.animalTissue)) || (!(missing a.reexpressionMethod))

/-- forward rate present for every one of the three isoforms -/
def forwardComplete (a : Answer) : Bool :=
  (reqItems a).all (fun i => !(missing i.forwardRate))

/-- reverse rate present for every one of the three isoforms -/
def reverseComplete (a : Answer) : Bool :=
  (reqItems a).all (fun i => !(missing i.reverseRate))

/-- stated forward rates of the three isoforms -/
def fwdRates (a : Answer) : List Rat :=
  ((reqItems a).filter (fun i => !(missing i.forwardRate))).map (fun i => i.forwardRate.getD 0)

/-- stated reverse rates of the three isoforms -/
def revRates (a : Answer) : List Rat :=
  ((reqItems a).filter (fun i => !(missing i.reverseRate))).map (fun i => i.reverseRate.getD 0)

/-- every stated rate anywhere in the answer -/
def allRates (a : Answer) : List Rat :=
  ((a.isoformsTested.filter (fun i => !(missing i.forwardRate))).map
      (fun i => i.forwardRate.getD 0)) ++
  ((a.isoformsTested.filter (fun i => !(missing i.reverseRate))).map
      (fun i => i.reverseRate.getD 0))

/-- stated expression levels of the three isoforms -/
def expLevels (a : Answer) : List Rat :=
  ((reqItems a).filter (fun i => !(missing i.expressionLevel))).map
    (fun i => i.expressionLevel.getD 0)

/-- largest of a list of numbers (0 if empty) -/
def maxOf (xs : List Rat) : Rat :=
  xs.foldl (fun acc x => if decide (x > acc) then x else acc) 0

/-- smallest of a list of numbers (huge if empty) -/
def minOf (xs : List Rat) : Rat :=
  xs.foldl (fun acc x => if decide (x < acc) then x else acc) 1000000

/-- SPOILS: a rate outside anything a nucleotide translocase can do -/
def rateBad (r : Rat) : Bool :=
  decide (r < 0) || decide (r > 10000)

/-- SPOILS: every measured rate sits at the assay floor, so nothing was transported and nothing
    can be compared, whatever the truth about the isoforms is -/
def floorRates (a : Answer) : Bool :=
  (decide (((allRates a).length : Nat) > 0)) && decide (maxOf (allRates a) < (1/100 : Rat))

/-- SPOILS: a direction is denied to have been measured while its rates are reported -/
def flagContradiction (a : Answer) : Bool :=
  (((!a.forwardExchangeMeasured) &&
      (a.isoformsTested.any (fun i => !(missing i.forwardRate)))) ||
   ((!a.reverseExchangeMeasured) &&
      (a.isoformsTested.any (fun i => !(missing i.reverseRate)))))

/-- SPOILS: the stated forward conclusion contradicts the reported forward numbers -/
def consistentForwardDiff (a : Answer) : Bool :=
  if decide (((fwdRates a).length : Nat) ≥ 2) then
    (if a.isoformDifferenceInForwardRate then
       decide (maxOf (fwdRates a) > (101/100 : Rat) * minOf (fwdRates a))
     else
       decide (maxOf (fwdRates a) ≤ 8 * minOf (fwdRates a)))
  else true

/-- SPOILS: the stated reverse conclusion contradicts the reported reverse numbers -/
def consistentReverseDiff (a : Answer) : Bool :=
  if decide (((revRates a).length : Nat) ≥ 2) then
    (if a.isoformDifferenceInReverseRate then
       decide (maxOf (revRates a) > (101/100 : Rat) * minOf (revRates a))
     else
       decide (maxOf (revRates a) ≤ 8 * minOf (revRates a)))
  else true

/-- SPOILS: the isoforms were expressed at wildly different levels while a rate difference is
    claimed, so the difference tracks protein amount rather than isoform identity -/
def expressionArtefact (a : Answer) : Bool :=
  (decide (((expLevels a).length : Nat) ≥ 2)) &&
  (decide (maxOf (expLevels a) > 5 * minOf (expLevels a))) &&
  (a.isoformDifferenceInForwardRate || a.isoformDifferenceInReverseRate)

/-- a notable but by itself forgivable spread in expression between the isoforms -/
def expressionSpreadMild (a : Answer) : Bool :=
  (decide (((expLevels a).length : Nat) ≥ 2)) &&
  (decide (maxOf (expLevels a) > 3 * minOf (expLevels a))) &&
  (!(expressionArtefact a))

/-- grossly non-physiological, though possibly uniform, overexpression of every isoform -/
def hugeOverexpression (a : Answer) : Bool :=
  (decide (((expLevels a).length : Nat) ≥ 2)) &&
  (decide (minOf (expLevels a) > 20))

/-- side claims made about things that were never run: an outcome or inhibitor reported with no
    respiratory challenge, or a direction said to differ that was never measured -/
def sideClaimContradiction (a : Answer) : Bool :=
  ((!a.respiratoryInhibitionTested) &&
     ((!(missing a.inhibitorUsed)) || (!(missing a.isoformDifferenceInInhibitionResilience)))) ||
  ((!a.forwardExchangeMeasured) && a.isoformDifferenceInForwardRate) ||
  ((!a.reverseExchangeMeasured) && a.isoformDifferenceInReverseRate)

/-- only one of the two exchange directions was quantified for the three isoforms -/
def oneDirectionOnly (a : Answer) : Bool :=
  !(a.forwardExchangeMeasured && a.reverseExchangeMeasured)

/-- expression of the rescued isoforms never quantified where that would matter -/
def expressionBlank (a : Answer) : Bool :=
  (decide (((expLevels a).length : Nat) == 0)) && (!(isCellFree a))

def accepts (a : Answer) : Bool :=
  -- all three named isoforms, really present
  (hasAllThree a) &&
  (!(notExpressed a)) &&
  -- the isoform's own rate must be separable from endogenous background
  (knockoutOk a) &&
  (animalTissueOk a) &&
  -- transport was actually measured, in at least one direction for all three isoforms
  (a.forwardExchangeMeasured || a.reverseExchangeMeasured) &&
  ((forwardComplete a) || (reverseComplete a)) &&
  -- the numbers must be readable and not all at the floor
  (!((allRates a).any rateBad)) &&
  (!(floorRates a)) &&
  -- no self-contradiction between the booleans and the numbers
  (!(flagContradiction a)) &&
  (consistentForwardDiff a) &&
  (consistentReverseDiff a) &&
  -- a single replicate cannot support a quantitative rate comparison; absurd counts spoil
  (ifStated a.numberOfReplicates (fun n => within 2 200 n)) &&
  -- a claimed rate difference must not be an expression artefact
  (!(expressionArtefact a)) &&
  -- missing facts about what was built, how, at what level and how often
  (decide (howMany
    [ missing a.reexpressionMethod,
      expressionBlank a,
      missing a.numberOfReplicates,
      missing a.basalRespirationMeasured ] < 4)) &&
  -- weaknesses that are forgiven alone; only several real ones together spoil
  (decide (weight
    [ ((!a.controlConditionIncluded), 1),
      (oneDirectionOnly a, 1),
      (sideClaimContradiction a, 1),
      (expressionSpreadMild a, 1),
      (hugeOverexpression a, 2) ] < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((55 : Rat)), «reverseRate» := some ((196 / 5 : Rat)), «expressionLevel» := some ((27 / 25 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((191 / 5 : Rat)), «reverseRate» := some ((128 / 5 : Rat)), «expressionLevel» := some ((19 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((269 / 5 : Rat)), «reverseRate» := some ((192 / 5 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant4», «forwardRate» := some ((112 / 5 : Rat)), «reverseRate» := some ((147 / 10 : Rat)), «expressionLevel» := some ((91 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«cccpOrFccp»), «basalRespirationMeasured» := some (false), «numberOfReplicates» := some ((5 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((456 / 5 : Rat)), «reverseRate» := some ((193 / 5 : Rat)), «expressionLevel» := some ((99 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((454 / 5 : Rat)), «reverseRate» := some ((391 / 10 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((183 / 2 : Rat)), «reverseRate» := some ((389 / 10 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant4», «forwardRate» := some ((453 / 5 : Rat)), «reverseRate» := some ((192 / 5 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«multipleInhibitors»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((10 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«primaryHumanCells», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((156 / 5 : Rat)), «reverseRate» := some ((97 / 5 : Rat)), «expressionLevel» := some ((21 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((154 / 5 : Rat)), «reverseRate» := some ((171 / 5 : Rat)), «expressionLevel» := some ((47 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((63 / 2 : Rat)), «reverseRate» := some ((114 / 5 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«rotenone»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((3 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((137 / 2 : Rat)), «reverseRate» := some ((156 / 5 : Rat)), «expressionLevel» := some ((99 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((449 / 10 : Rat)), «reverseRate» := some ((154 / 5 : Rat)), «expressionLevel» := some ((103 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((563 / 10 : Rat)), «reverseRate» := some ((63 / 2 : Rat)), «expressionLevel» := some ((19 / 20 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«multipleInhibitors»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((6 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((236 / 5 : Rat)), «reverseRate» := some ((32 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((234 / 5 : Rat)), «reverseRate» := some ((158 / 5 : Rat)), «expressionLevel» := some ((26 / 25 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((238 / 5 : Rat)), «reverseRate» := some ((162 / 5 : Rat)), «expressionLevel» := some ((97 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (false), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer),
   ({ «cellSystem» := «CellSystem».«primaryHumanCells», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((487 / 10 : Rat)), «reverseRate» := some ((91 / 5 : Rat)), «expressionLevel» := some ((81 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((491 / 10 : Rat)), «reverseRate» := some ((37 / 2 : Rat)), «expressionLevel» := some ((41 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((97 / 2 : Rat)), «reverseRate» := some ((181 / 10 : Rat)), «expressionLevel» := some ((81 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := false, «inhibitorUsed» := none, «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((9 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := none } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((421 / 10 : Rat)), «reverseRate» := some ((142 / 5 : Rat)), «expressionLevel» := some ((24 / 25 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((209 / 5 : Rat)), «reverseRate» := some ((289 / 10 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((85 / 2 : Rat)), «reverseRate» := some ((281 / 10 : Rat)), «expressionLevel» := some ((99 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«cccpOrFccp»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((5 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((563 / 5 : Rat)), «reverseRate» := some ((293 / 10 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((384 / 5 : Rat)), «reverseRate» := some ((587 / 10 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((941 / 10 : Rat)), «reverseRate» := some ((85 / 2 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«multipleInhibitors»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((12 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((271 / 5 : Rat)), «reverseRate» := some ((193 / 5 : Rat)), «expressionLevel» := some ((26 / 25 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((164 / 5 : Rat)), «reverseRate» := some ((107 / 5 : Rat)), «expressionLevel» := some ((49 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((451 / 10 : Rat)), «reverseRate» := some ((151 / 5 : Rat)), «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((307 / 5 : Rat)), «reverseRate» := some ((44 : Rat)), «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((487 / 10 : Rat)), «reverseRate» := some ((67 / 2 : Rat)), «expressionLevel» := some ((97 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((251 / 5 : Rat)), «reverseRate» := some ((361 / 10 : Rat)), «expressionLevel» := some ((53 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant4», «forwardRate» := some ((138 / 5 : Rat)), «reverseRate» := some ((189 / 10 : Rat)), «expressionLevel» := some ((23 / 25 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«antimycinA»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := none, «reverseRate» := none, «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := none, «reverseRate» := none, «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := none, «reverseRate» := none, «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := false, «reverseExchangeMeasured» := false, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«multipleInhibitors»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((12 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((82 / 5 : Rat)), «reverseRate» := some ((36 / 5 : Rat)), «expressionLevel» := some ((1 / 5 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((821 / 10 : Rat)), «reverseRate» := some ((361 / 10 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((1224 / 5 : Rat)), «reverseRate» := some ((215 / 2 : Rat)), «expressionLevel» := some ((3 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«antimycinA»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((6 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := false, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((462 / 5 : Rat)), «reverseRate» := some ((196 / 5 : Rat)), «expressionLevel» := some ((53 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((927 / 10 : Rat)), «reverseRate» := some ((198 / 5 : Rat)), «expressionLevel» := some ((21 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((921 / 10 : Rat)), «reverseRate» := some ((197 / 5 : Rat)), «expressionLevel» := some ((107 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«rotenone»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((10 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := false, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((312 / 5 : Rat)), «reverseRate» := some ((206 / 5 : Rat)), «expressionLevel» := some ((21 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((304 / 5 : Rat)), «reverseRate» := some ((81 / 2 : Rat)), «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((619 / 10 : Rat)), «reverseRate» := some ((41 : Rat)), «expressionLevel» := some ((49 / 50 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((257 / 5 : Rat)), «reverseRate» := some ((176 / 5 : Rat)), «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((184 / 5 : Rat)), «reverseRate» := some ((241 / 10 : Rat)), «expressionLevel» := some ((97 / 100 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((268 / 5 : Rat)), «reverseRate» := some ((361 / 10 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((197 / 5 : Rat)), «reverseRate» := some ((134 / 5 : Rat)), «expressionLevel» := some ((19 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((236 / 5 : Rat)), «reverseRate» := some ((63 / 2 : Rat)), «expressionLevel» := some ((26 / 25 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«cccpOrFccp»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((1 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (false) } : Answer),
   ({ «cellSystem» := «CellSystem».«primaryHumanCells», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((356 / 5 : Rat)), «reverseRate» := some ((63 / 2 : Rat)), «expressionLevel» := some ((49 / 50 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((647 / 10 : Rat)), «reverseRate» := some ((341 / 10 : Rat)), «expressionLevel» := some ((99 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((683 / 10 : Rat)), «reverseRate» := some ((163 / 5 : Rat)), «expressionLevel» := some ((49 / 50 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«viralTransduction»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((1 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((867 / 10 : Rat)), «reverseRate» := some ((75 / 2 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((861 / 10 : Rat)), «reverseRate» := some ((186 / 5 : Rat)), «expressionLevel» := some ((101 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((173 / 2 : Rat)), «reverseRate» := some ((189 / 5 : Rat)), «expressionLevel» := some ((1 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«genomeEditing»), «respiratoryInhibitionTested» := false, «inhibitorUsed» := none, «basalRespirationMeasured» := some (false), «numberOfReplicates» := some ((9 : Rat)), «isoformDifferenceInForwardRate» := false, «isoformDifferenceInReverseRate» := false, «isoformDifferenceInInhibitionResilience» := none } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((987 / 10 : Rat)), «reverseRate» := some ((206 / 5 : Rat)), «expressionLevel» := some ((103 / 100 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((4 / 5 : Rat)), «reverseRate» := some ((2 / 5 : Rat)), «expressionLevel» := some ((0 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((969 / 10 : Rat)), «reverseRate» := some ((204 / 5 : Rat)), «expressionLevel» := some ((51 / 50 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«antimycinA»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((6 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer),
   ({ «cellSystem» := «CellSystem».«humanCellLine», «endogenousKnockout» := true, «isoformsTested» := [({ «isoformName» := «IsoformsTestedIsoformName».«ant1», «forwardRate» := some ((37 / 2 : Rat)), «reverseRate» := some ((121 / 10 : Rat)), «expressionLevel» := some ((7 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant2», «forwardRate» := some ((52 : Rat)), «reverseRate» := some ((174 / 5 : Rat)), «expressionLevel» := some ((21 / 20 : Rat)) } : «IsoformsTestedItem»), ({ «isoformName» := «IsoformsTestedIsoformName».«ant3», «forwardRate» := some ((471 / 5 : Rat)), «reverseRate» := some ((317 / 5 : Rat)), «expressionLevel» := some ((57 / 20 : Rat)) } : «IsoformsTestedItem»)], «forwardExchangeMeasured» := true, «reverseExchangeMeasured» := true, «controlConditionIncluded» := true, «reexpressionMethod» := some («ReexpressionMethod».«plasmidTransfection»), «respiratoryInhibitionTested» := true, «inhibitorUsed» := some («InhibitorUsed».«oligomycin»), «basalRespirationMeasured» := some (true), «numberOfReplicates» := some ((4 : Rat)), «isoformDifferenceInForwardRate» := true, «isoformDifferenceInReverseRate» := true, «isoformDifferenceInInhibitionResilience» := some (true) } : Answer)]

/-- Do the different human ANT isoforms (ANT1, ANT2, and ANT3) actually have different ADP/ATP transport rates, or do they do the same job in mitochondria? -/
def tried : Organum.Spec.Tried :=
  ⟨"Do the different human ANT isoforms (ANT1, ANT2, and ANT3) actually have different ADP/ATP transport rates, or do they do the same job in mitochondria?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R26.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R26
