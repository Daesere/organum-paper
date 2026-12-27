import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R43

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

/-- Rule 1: the region is Saudi Arabia or the GCC region. -/
def regionFits (a : Answer) : Bool :=
  a.targetRegion == TargetRegion.saudiArabia || a.targetRegion == TargetRegion.gccRegion

/-- Rule 2: between 3 and 8 project phases, both ends accepted. -/
def phasesFit (a : Answer) : Bool :=
  within 3 8 a.projectPhasesCount

/-- An entry is described when at least one of its three behaviour facts is given. -/
def isDescribedItem (s : FinancingStructuresItem) : Bool :=
  s.allowsConstructionDrawdown.isSome
    || s.hasScheduledPayments.isSome
    || s.allowsPostOperationAdaptation.isSome

/-- Rule 3: the described entries show at least two different instrument types. -/
def offersRealChoice (a : Answer) : Bool :=
  decide (2 ≤ howManyDifferent
    ((a.financingStructures.filter fun s => isDescribedItem s).map fun s => s.instrumentType))

/-- An instrument that can serve construction by its nature. -/
def servesConstructionByNature (s : FinancingStructuresItem) : Bool :=
  s.instrumentType == FinancingStructuresInstrumentType.constructionFinancing
    || s.instrumentType == FinancingStructuresInstrumentType.partnershipCapital

/-- An entry funds construction when drawdown is stated as true, or when drawdown is
missing and the instrument serves construction by its nature. -/
def itemFundsConstruction (s : FinancingStructuresItem) : Bool :=
  (knownAnd s.allowsConstructionDrawdown fun v => v)
    || (s.allowsConstructionDrawdown.isNone && servesConstructionByNature s)

/-- Rule 4: at least one entry can fund construction. -/
def constructionIsFunded (a : Answer) : Bool :=
  a.financingStructures.any fun s => itemFundsConstruction s

/-- Rule 5: commitments are sized against downside cash flow. -/
def downsideIsSized (a : Answer) : Bool :=
  a.sizesAgainstDownsideCashFlow

/-- Rule 6: asset and transaction readiness is checked. -/
def assetsAreChecked (a : Answer) : Bool :=
  a.checksAssetReadiness

/-- Rule 7: structures are compared with a common economic model. -/
def comparisonIsCommon (a : Answer) : Bool :=
  a.usesCommonEconomicModel

/-- Rule 8: the evidence for regulatory, legal and Sharia review is listed. -/
def evidenceIsListed (a : Answer) : Bool :=
  a.listsReviewEvidence

/-- Rule 9, first part: refinancing risk is not stated as left out; missing is fine. -/
def refinancingNotLeftOut (a : Answer) : Bool :=
  missingOr a.checksRefinancingRisk fun v => v

/-- Rule 9, second part: sponsor capacity is not stated as left out; missing is fine. -/
def sponsorsNotLeftOut (a : Answer) : Bool :=
  missingOr a.checksSponsorCapacity fun v => v

/-- An answer is accepted when it meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  regionFits a
    && phasesFit a
    && offersRealChoice a
    && constructionIsFunded a
    && downsideIsSized a
    && assetsAreChecked a
    && comparisonIsCommon a
    && evidenceIsListed a
    && refinancingNotLeftOut a
    && sponsorsNotLeftOut a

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
  ⟨"How should I choose the right Sharia-compliant financing structure for a large industrial project in Saudi Arabia that has construction, ramp-up, and operating phases?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R43.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R43
