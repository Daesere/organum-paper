import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R26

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

/-- the entry is one of the three isoforms named in the request: ANT1, ANT2 or ANT3. -/
def isNamedIsoform (x : IsoformsTestedItem) : Bool :=
  x.isoformName == IsoformsTestedIsoformName.ant1
    || x.isoformName == IsoformsTestedIsoformName.ant2
    || x.isoformName == IsoformsTestedIsoformName.ant3

/-- the ANT1, ANT2 and ANT3 entries of the answer. -/
def namedEntries (a : Answer) : List IsoformsTestedItem :=
  a.isoformsTested.filter fun x => isNamedIsoform x

/-- expression level is reported for at least two of the ANT1/ANT2/ANT3 entries. -/
def twoExpressionLevelsReported (a : Answer) : Bool :=
  decide (2 ≤ ((namedEntries a).filter fun x => x.expressionLevel.isSome).length)

/-- the study was done by cell-free reconstitution (a missing method does not count). -/
def isCellFreeStudy (a : Answer) : Bool :=
  a.reexpressionMethod == some ReexpressionMethod.cellFreeReconstitution

/-- Rule 1: expects at least one entry each for ANT1, ANT2 and ANT3. -/
def allThreeIsoformsPresent (a : Answer) : Bool :=
  (a.isoformsTested.any fun x => x.isoformName == IsoformsTestedIsoformName.ant1)
    && (a.isoformsTested.any fun x => x.isoformName == IsoformsTestedIsoformName.ant2)
    && (a.isoformsTested.any fun x => x.isoformName == IsoformsTestedIsoformName.ant3)

/-- Rule 2: expects the endogenous carriers knocked out, unless the study is cell-free. -/
def cleanBackground (a : Answer) : Bool :=
  a.endogenousKnockout || isCellFreeStudy a

/-- Rule 3: expects forward ADP-in/ATP-out exchange to have been measured. -/
def forwardWasMeasured (a : Answer) : Bool :=
  a.forwardExchangeMeasured

/-- Rule 4: expects a claimed reverse-rate difference to come with a reverse measurement. -/
def reverseClaimWasMeasured (a : Answer) : Bool :=
  !(a.isoformDifferenceInReverseRate) || a.reverseExchangeMeasured

/-- Rule 4: expects a claimed resilience difference to come with an inhibition test. -/
def resilienceClaimWasTested (a : Answer) : Bool :=
  !(knownAnd a.isoformDifferenceInInhibitionResilience (fun b => b))
    || a.respiratoryInhibitionTested

/-- Rule 5: expects a claimed forward difference to have at least two forward rates
among the ANT1/ANT2/ANT3 entries. -/
def forwardClaimHasNumbers (a : Answer) : Bool :=
  !(a.isoformDifferenceInForwardRate)
    || decide (2 ≤ ((namedEntries a).filter fun x => x.forwardRate.isSome).length)

/-- Rule 5: expects a claimed reverse difference to have at least two reverse rates
among the ANT1/ANT2/ANT3 entries. -/
def reverseClaimHasNumbers (a : Answer) : Bool :=
  !(a.isoformDifferenceInReverseRate)
    || decide (2 ≤ ((namedEntries a).filter fun x => x.reverseRate.isSome).length)

/-- Rule 6: expects every reported rate to be at most 10000 nmol/min/mg. -/
def ratesNotTooHigh (a : Answer) : Bool :=
  a.isoformsTested.all fun x =>
    missingOr x.forwardRate (fun r => decide (r ≤ (10000 : Rat)))
      && missingOr x.reverseRate (fun r => decide (r ≤ (10000 : Rat)))

/-- Rule 6: expects the largest forward rate, if any is reported, to be at least 0.1. -/
def someForwardFlux (a : Answer) : Bool :=
  !(a.isoformsTested.any fun x => x.forwardRate.isSome)
    || (a.isoformsTested.any fun x =>
          knownAnd x.forwardRate (fun r => decide ((1/10 : Rat) ≤ r)))

/-- Rule 7: expects every reported expression level to be at most 100-fold. -/
def expressionNotTooHigh (a : Answer) : Bool :=
  a.isoformsTested.all fun x =>
    missingOr x.expressionLevel (fun e => decide (e ≤ (100 : Rat)))

/-- Rule 7: expects the largest ANT1/ANT2/ANT3 expression level to be at least 0.1,
when at least two of them are reported. -/
def someRealExpression (a : Answer) : Bool :=
  !(twoExpressionLevelsReported a)
    || ((namedEntries a).any fun x =>
          knownAnd x.expressionLevel (fun e => decide ((1/10 : Rat) ≤ e)))

/-- Rule 8: expects, behind a claimed rate difference, that no reported ANT1/ANT2/ANT3
expression level is more than 10 times another, when at least two are reported. -/
def matchedDose (a : Answer) : Bool :=
  !(a.isoformDifferenceInForwardRate || a.isoformDifferenceInReverseRate)
    || !(twoExpressionLevelsReported a)
    || ((namedEntries a).all fun x =>
          (namedEntries a).all fun y =>
            missingOr x.expressionLevel (fun p =>
              missingOr y.expressionLevel (fun q => decide (p ≤ (10 : Rat) * q))))

/-- Rule 9: expects at least 2 replicates, if the number is stated. -/
def enoughReplicates (a : Answer) : Bool :=
  missingOr a.numberOfReplicates (fun n => decide ((2 : Rat) ≤ n))

/-- Rule 10: expects at least one rate, expression level or replicate number. -/
def notEmptyEverywhere (a : Answer) : Bool :=
  a.numberOfReplicates.isSome
    || (a.isoformsTested.any fun x =>
          x.forwardRate.isSome || x.reverseRate.isSome || x.expressionLevel.isSome)

/-- Rule 11: expects a cell-free study to report no inhibition test, no basal respiration
and no resilience difference. -/
def cellFreeIsCoherent (a : Answer) : Bool :=
  !(isCellFreeStudy a)
    || (!(a.respiratoryInhibitionTested)
          && missingOr a.basalRespirationMeasured (fun b => !b)
          && missingOr a.isoformDifferenceInInhibitionResilience (fun b => !b))

/-- the answer meets all eleven rules. -/
def accepts (a : Answer) : Bool :=
  allThreeIsoformsPresent a
    && cleanBackground a
    && forwardWasMeasured a
    && reverseClaimWasMeasured a
    && resilienceClaimWasTested a
    && forwardClaimHasNumbers a
    && reverseClaimHasNumbers a
    && ratesNotTooHigh a
    && someForwardFlux a
    && expressionNotTooHigh a
    && someRealExpression a
    && matchedDose a
    && enoughReplicates a
    && notEmptyEverywhere a
    && cellFreeIsCoherent a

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
  ⟨"Do the different human ANT isoforms (ANT1, ANT2, and ANT3) actually have different ADP/ATP transport rates, or do they do the same job in mitochondria?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R26.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R26
