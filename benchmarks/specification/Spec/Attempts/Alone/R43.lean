import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R43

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


/-- The type of study or framework used to develop the recommendation -/
inductive «FrameworkType» where
  /-- integrative review -/
  | «integrativeReview»
  /-- systematic review -/
  | «systematicReview»
  /-- empirical study -/
  | «empiricalStudy»
  /-- conceptual model -/
  | «conceptualModel»
  /-- case study -/
  | «caseStudy»
  deriving DecidableEq, Repr

/-- The jurisdiction or region that the financing framework focuses on -/
inductive «TargetRegion» where
  /-- Saudi Arabia -/
  | «saudiArabia»
  /-- UAE -/
  | «uae»
  /-- GCC region -/
  | «gccRegion»
  /-- Malaysia -/
  | «malaysia»
  /-- global -/
  | «global»
  deriving DecidableEq, Repr

/-- Type of Sharia-compliant financing instrument -/
inductive «FinancingStructuresInstrumentType» where
  /-- cost-plus sale -/
  | «costPlusSale»
  /-- construction financing -/
  | «constructionFinancing»
  /-- leasing -/
  | «leasing»
  /-- partnership capital -/
  | «partnershipCapital»
  /-- sukuk -/
  | «sukuk»
  deriving DecidableEq, Repr

/-- one of: The Sharia-compliant financing instruments included in the framework -/
structure «FinancingStructuresItem» where
  /-- Type of Sharia-compliant financing instrument -/
  «instrumentType» : «FinancingStructuresInstrumentType»
  /-- Whether the instrument can be drawn during construction -/
  «allowsConstructionDrawdown» : Option (Bool)
  /-- Whether the instrument creates scheduled financing payment obligations -/
  «hasScheduledPayments» : Option (Bool)
  /-- Whether the instrument can be adapted or refinanced after commercial operation -/
  «allowsPostOperationAdaptation» : Option (Bool)
  deriving DecidableEq, Repr

/-- A structured framework and comparison method for selecting Sharia-compliant corporate financing for a large Saudi industrial project, illustrated with a hypothetical project. -/
structure Answer where
  /-- The type of study or framework used to develop the recommendation -/
  «frameworkType» : «FrameworkType»
  /-- The jurisdiction or region that the financing framework focuses on -/
  «targetRegion» : «TargetRegion»
  /-- Number of project lifecycle phases covered by the framework (count) -/
  «projectPhasesCount» : Rat
  /-- Whether capital structure theory is linked to the contractual features of the financing instruments -/
  «usesCapitalStructureTheory» : Bool
  /-- The Sharia-compliant financing instruments included in the framework -/
  «financingStructures» : List «FinancingStructuresItem»
  /-- Whether financing commitments are sized against downside cash flow -/
  «sizesAgainstDownsideCashFlow» : Bool
  /-- Whether feasible structures are compared using a common economic model -/
  «usesCommonEconomicModel» : Bool
  /-- Whether a hypothetical industrial project is used to illustrate the framework -/
  «includesHypotheticalProject» : Option (Bool)
  /-- Whether asset and transaction requirements are identified before selecting financing -/
  «checksAssetReadiness» : Bool
  /-- Whether refinancing risk is included as an evaluation factor -/
  «checksRefinancingRisk» : Option (Bool)
  /-- Whether sponsors' capacity to absorb adverse outcomes is evaluated -/
  «checksSponsorCapacity» : Option (Bool)
  /-- Whether evidence needed for regulatory, legal, and Sharia review is identified -/
  «listsReviewEvidence» : Bool
  /-- Whether a comparative validation strategy is proposed for the framework -/
  «proposesValidationStrategy» : Option (Bool)
  deriving DecidableEq, Repr

/-- the framework lists an instrument of this type. -/
def hasType (a : Answer) (t : FinancingStructuresInstrumentType) : Bool :=
  a.financingStructures.any (fun i => i.instrumentType == t)

/-- how many different types of instrument are on offer; duplicates add nothing. -/
def distinctTypes (a : Answer) : Nat :=
  howMany [
    hasType a .costPlusSale,
    hasType a .constructionFinancing,
    hasType a .leasing,
    hasType a .partnershipCapital,
    hasType a .sukuk ]

/-- Built for another jurisdiction, or for none in particular: Saudi law, approvals and
    funding sources are not addressed. -/
def wrongRegion (a : Answer) : Bool :=
  (a.targetRegion == .uae) || (a.targetRegion == .malaysia) || (a.targetRegion == .global)

/-- A Gulf-wide framework that does not say what reviewers need: nothing Saudi-specific is left. -/
def regionalWithoutEvidence (a : Answer) : Bool :=
  (a.targetRegion == .gccRegion) && (!a.listsReviewEvidence)

/-- Fewer than three phases loses one of the named ones; far too many cannot be used. -/
def phasesNotCovered (a : Answer) : Bool :=
  !(within 3 10 a.projectPhasesCount)

/-- One or two kinds of instrument leave no real choice for a project of this size. -/
def tooFewInstruments (a : Answer) : Bool :=
  decide (distinctTypes a < 3)

/-- No instrument is said to be drawable during construction: the first phase has no funding. -/
def noConstructionFunding (a : Answer) : Bool :=
  !(a.financingStructures.any (fun i => i.allowsConstructionDrawdown == some true))

/-- Construction financing that cannot be drawn during construction contradicts its purpose. -/
def constructionToolUnusable (a : Answer) : Bool :=
  (a.financingStructures.any (fun i =>
    (i.instrumentType == .constructionFinancing) && (i.allowsConstructionDrawdown == some false)))
  && !(a.financingStructures.any (fun i =>
    (i.instrumentType == .constructionFinancing) && (i.allowsConstructionDrawdown == some true)))

/-- none of the three features of this instrument is stated. -/
def undescribed (i : FinancingStructuresItem) : Bool :=
  (missing i.allowsConstructionDrawdown)
  && (missing i.hasScheduledPayments)
  && (missing i.allowsPostOperationAdaptation)

/-- Construction financing is listed, but only as a name: the key tool of the first phase
    is not explained at all. -/
def constructionToolUndescribed (a : Answer) : Bool :=
  (hasType a .constructionFinancing)
  && !(a.financingStructures.any (fun i =>
    (i.instrumentType == .constructionFinancing) && !(undescribed i)))

/-- no instrument is said to be adaptable after the start of operation. -/
def noneAdaptable (a : Answer) : Bool :=
  !(a.financingStructures.any (fun i => i.allowsPostOperationAdaptation == some true))

/-- The move into long operation is unsolved: nothing can be adapted, and either there is no
    long-term operating instrument or the refinancing risk is ignored. -/
def operationUnsolved (a : Answer) : Bool :=
  (noneAdaptable a) &&
  ((a.checksRefinancingRisk == some false)
    || (!(hasType a .leasing) && !(hasType a .sukuk)))

/-- the payment duties of this type are stated against its nature, and no entry of the
    same type states them in the usual way. -/
def paymentsMisstated (a : Answer) (t : FinancingStructuresInstrumentType) (usual : Bool) : Bool :=
  (a.financingStructures.any (fun i =>
    (i.instrumentType == t) && (i.hasScheduledPayments == some (!usual))))
  && !(a.financingStructures.any (fun i =>
    (i.instrumentType == t) && (i.hasScheduledPayments == some usual)))

/-- Payment duties are described the wrong way round for at least two kinds of contract,
    so the choice would be misled. -/
def contractsReversed (a : Answer) : Bool :=
  decide (howMany [
    paymentsMisstated a .costPlusSale true,
    paymentsMisstated a .leasing true,
    paymentsMisstated a .partnershipCapital false ] ≥ 2)

/-- Commitments are not tested against weak cash flow, the central danger in ramp-up. -/
def ignoresDownside (a : Answer) : Bool :=
  !a.sizesAgainstDownsideCashFlow

/-- Structures are described but never compared on the same basis, so the choice stays open. -/
def noCommonComparison (a : Answer) : Bool :=
  !a.usesCommonEconomicModel

/-- Without a qualifying asset or transaction the chosen contract may be impossible. -/
def ignoresAssets (a : Answer) : Bool :=
  !a.checksAssetReadiness

/-- at least two of the three features of this instrument are not stated. -/
def poorlyDescribed (i : FinancingStructuresItem) : Bool :=
  decide (howMany [
    missing i.allowsConstructionDrawdown,
    missing i.hasScheduledPayments,
    missing i.allowsPostOperationAdaptation ] ≥ 2)

/-- Most instruments are little more than a name, so the person cannot tell what is offered. -/
def instrumentsUnclear (a : Answer) : Bool :=
  decide (2 * (a.financingStructures.filter poorlyDescribed).length > a.financingStructures.length)

/-- Too many core facts are not stated. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    a.financingStructures.any (fun i => missing i.allowsConstructionDrawdown),
    a.financingStructures.all (fun i => missing i.hasScheduledPayments),
    a.financingStructures.all (fun i => missing i.allowsPostOperationAdaptation),
    missing a.checksRefinancingRisk,
    missing a.checksSponsorCapacity ] ≥ 4)

/-- All instruments have the same features, so the list gives little basis for choosing. -/
def allAlike (a : Answer) : Bool :=
  a.financingStructures.all (fun x =>
    a.financingStructures.all (fun y =>
      (x.allowsConstructionDrawdown == y.allowsConstructionDrawdown)
      && (x.hasScheduledPayments == y.hasScheduledPayments)
      && (x.allowsPostOperationAdaptation == y.allowsPostOperationAdaptation)))

/-- An important kind of instrument is left out: the usual construction tool, or both
    sukuk and partnership capital. -/
def gapInInstruments (a : Answer) : Bool :=
  !(hasType a .constructionFinancing)
  || (!(hasType a .sukuk) && !(hasType a .partnershipCapital))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (a.targetRegion == .gccRegion, 1),
    (!a.listsReviewEvidence, 2),
    (a.checksRefinancingRisk == some false, 1),
    (a.checksSponsorCapacity == some false, 1),
    (gapInInstruments a, 2),
    (allAlike a, 2) ] ≥ 4)

def accepts (a : Answer) : Bool :=
  !(wrongRegion a)
  && !(regionalWithoutEvidence a)
  && !(phasesNotCovered a)
  && !(tooFewInstruments a)
  && !(noConstructionFunding a)
  && !(constructionToolUnusable a)
  && !(constructionToolUndescribed a)
  && !(operationUnsolved a)
  && !(contractsReversed a)
  && !(ignoresDownside a)
  && !(noCommonComparison a)
  && !(ignoresAssets a)
  && !(instrumentsUnclear a)
  && !(tooMuchMissing a)
  && !(tooManyWeaknesses a)

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «frameworkType» := «FrameworkType».«systematicReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (4 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (false) } : Answer),
   ({ «frameworkType» := «FrameworkType».«systematicReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (5 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«conceptualModel», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := false, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«empiricalStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := false, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := none } : Answer),
   ({ «frameworkType» := «FrameworkType».«caseStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := false, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«conceptualModel», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := false, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (false) } : Answer),
   ({ «frameworkType» := «FrameworkType».«caseStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (4 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (false) } : Answer),
   ({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (4 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (false) } : Answer),
   ({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := none, «hasScheduledPayments» := none, «allowsPostOperationAdaptation» := none } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := none, «hasScheduledPayments» := none, «allowsPostOperationAdaptation» := none } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := none, «hasScheduledPayments» := none, «allowsPostOperationAdaptation» := none } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := none, «hasScheduledPayments» := none, «allowsPostOperationAdaptation» := none } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := none, «hasScheduledPayments» := none, «allowsPostOperationAdaptation» := none } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := false, «usesCommonEconomicModel» := false, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«conceptualModel», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«empiricalStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (1 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«uae», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«caseStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (5 : Rat), «usesCapitalStructureTheory» := false, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (false), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (false) } : Answer),
   ({ «frameworkType» := «FrameworkType».«caseStudy», «targetRegion» := «TargetRegion».«malaysia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«conceptualModel», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := false, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := false, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«integrativeReview», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (false), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«empiricalStudy», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (3 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«costPlusSale», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (false) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«sukuk», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := false, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (false), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer),
   ({ «frameworkType» := «FrameworkType».«conceptualModel», «targetRegion» := «TargetRegion».«saudiArabia», «projectPhasesCount» := (2 : Rat), «usesCapitalStructureTheory» := true, «financingStructures» := [({ «instrumentType» := «FinancingStructuresInstrumentType».«constructionFinancing», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«leasing», «allowsConstructionDrawdown» := some (false), «hasScheduledPayments» := some (true), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»), ({ «instrumentType» := «FinancingStructuresInstrumentType».«partnershipCapital», «allowsConstructionDrawdown» := some (true), «hasScheduledPayments» := some (false), «allowsPostOperationAdaptation» := some (true) } : «FinancingStructuresItem»)], «sizesAgainstDownsideCashFlow» := true, «usesCommonEconomicModel» := true, «includesHypotheticalProject» := some (true), «checksAssetReadiness» := true, «checksRefinancingRisk» := some (true), «checksSponsorCapacity» := some (true), «listsReviewEvidence» := true, «proposesValidationStrategy» := some (true) } : Answer)]

/-- How should I choose the right Sharia-compliant financing structure for a large industrial project in Saudi Arabia that has construction, ramp-up, and operating phases? -/
def tried : Organum.Spec.Tried :=
  ⟨"How should I choose the right Sharia-compliant financing structure for a large industrial project in Saudi Arabia that has construction, ramp-up, and operating phases?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R43.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R43
