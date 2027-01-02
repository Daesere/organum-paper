import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R30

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


/-- how TIA1 regulates the target mRNA -/
inductive «RegulatoryMechanism» where
  /-- represses translation -/
  | «repressesTranslation»
  /-- activates translation -/
  | «activatesTranslation»
  /-- stabilizes mRNA -/
  | «stabilizesMrna»
  /-- degrades mRNA -/
  | «degradesMrna»
  /-- alters splicing -/
  | «altersSplicing»
  deriving DecidableEq, Repr

/-- region of the target mRNA where TIA1 binds -/
inductive «BindingRegion» where
  /-- 5' untranslated region -/
  | «n5UntranslatedRegion»
  /-- coding sequence -/
  | «codingSequence»
  /-- 3' untranslated region -/
  | «n3UntranslatedRegion»
  /-- intronic region -/
  | «intronicRegion»
  deriving DecidableEq, Repr

/-- disease-associated TIA1 variant examined -/
inductive «Tia1MutationTested» where
  /-- TIA1P362L -/
  | «tia1p362l»
  /-- TIA1E384K -/
  | «tia1e384k»
  /-- TIA1A381T -/
  | «tia1a381t»
  /-- TIA1N357S -/
  | «tia1n357s»
  /-- complete knockout -/
  | «completeKnockout»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on binding to the target mRNA -/
inductive «BindingEffect» where
  /-- disrupts binding -/
  | «disruptsBinding»
  /-- strengthens binding -/
  | «strengthensBinding»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on translation of the target protein -/
inductive «TargetTranslationEffect» where
  /-- increased -/
  | «increased»
  /-- decreased -/
  | «decreased»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- innate immune signaling pathway evaluated downstream of TIA1 -/
inductive «ImmunePathway» where
  /-- cGAS-STING -/
  | «cgasSting»
  /-- TLR4-NF-kB -/
  | «tlr4NfKb»
  /-- RIG-I-MAVS -/
  | «rigIMavs»
  /-- NLRP3 inflammasome -/
  | «nlrp3Inflammasome»
  /-- JAK-STAT -/
  | «jakStat»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on downstream innate immune signaling -/
inductive «PathwaySignalingEffect» where
  /-- enhanced -/
  | «enhanced»
  /-- reduced -/
  | «reduced»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- immune cell types examined in the study -/
inductive «ImmuneCellsTested» where
  /-- macrophages and microglia -/
  | «macrophagesAndMicroglia»
  /-- T cells and B cells -/
  | «tCellsAndBCells»
  /-- dendritic cells -/
  | «dendriticCells»
  /-- neutrophils -/
  | «neutrophils»
  deriving DecidableEq, Repr

/-- disease pathology background used for in vivo experiments -/
inductive «InVivoDiseaseModel» where
  /-- TDP-43 proteinopathy -/
  | «tdp43Proteinopathy»
  /-- SOD1 mutation -/
  | «sod1Mutation»
  /-- FUS mutation -/
  | «fusMutation»
  /-- tauopathy -/
  | «tauopathy»
  /-- none -/
  | «none»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on microglial responses in vivo -/
inductive «MicroglialResponseEffect» where
  /-- increased -/
  | «increased»
  /-- decreased -/
  | «decreased»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on TDP-43 pathology in vivo -/
inductive «ProteinPathologyEffect» where
  /-- increased -/
  | «increased»
  /-- decreased -/
  | «decreased»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- effect of the TIA1 mutation on the rate of neurodegeneration in vivo -/
inductive «NeurodegenerationEffect» where
  /-- accelerated -/
  | «accelerated»
  /-- slowed -/
  | «slowed»
  /-- unchanged -/
  | «unchanged»
  deriving DecidableEq, Repr

/-- A completed experimental study investigating the molecular mechanism linking TIA1 dysfunction to innate immune activation and neurodegeneration in cell and animal models. -/
structure Answer where
  /-- how TIA1 regulates the target mRNA -/
  «regulatoryMechanism» : «RegulatoryMechanism»
  /-- region of the target mRNA where TIA1 binds -/
  «bindingRegion» : «BindingRegion»
  /-- whether the regulatory mechanism requires stress granule formation -/
  «stressGranuleDependent» : Bool
  /-- disease-associated TIA1 variant examined -/
  «tia1MutationTested» : «Tia1MutationTested»
  /-- effect of the TIA1 mutation on binding to the target mRNA -/
  «bindingEffect» : «BindingEffect»
  /-- effect of the TIA1 mutation on translation of the target protein -/
  «targetTranslationEffect» : «TargetTranslationEffect»
  /-- innate immune signaling pathway evaluated downstream of TIA1 -/
  «immunePathway» : «ImmunePathway»
  /-- effect of the TIA1 mutation on downstream innate immune signaling -/
  «pathwaySignalingEffect» : «PathwaySignalingEffect»
  /-- immune cell types examined in the study -/
  «immuneCellsTested» : «ImmuneCellsTested»
  /-- disease pathology background used for in vivo experiments -/
  «inVivoDiseaseModel» : «InVivoDiseaseModel»
  /-- effect of the TIA1 mutation on microglial responses in vivo -/
  «microglialResponseEffect» : «MicroglialResponseEffect»
  /-- effect of the TIA1 mutation on TDP-43 pathology in vivo -/
  «proteinPathologyEffect» : «ProteinPathologyEffect»
  /-- effect of the TIA1 mutation on the rate of neurodegeneration in vivo -/
  «neurodegenerationEffect» : «NeurodegenerationEffect»
  /-- number of animals or biological replicates per experimental group (count) -/
  «replicatesPerGroup» : Option (Rat)
  deriving DecidableEq, Repr

/-! Checks on an answer about TIA1 dysfunction in ALS/FTD.
    Only `replicatesPerGroup` may be missing; every other fact is mandatory. -/

/-- A complete knockout leaves no TIA1 protein, so its binding to the target
    mRNA cannot be strengthened or unchanged: the two facts contradict. -/
def knockoutWithBindingRetained (a : Answer) : Bool :=
  (a.tia1MutationTested == .completeKnockout) &&
  ((a.bindingEffect == .strengthensBinding) || (a.bindingEffect == .unchanged))

/-- Translation control or mRNA stability cannot be exerted from an intron:
    introns are removed before the mature message is translated, so a
    cytoplasmic regulatory mode placed on an intronic site is impossible. -/
def cytoplasmicModeOnIntron (a : Answer) : Bool :=
  (a.bindingRegion == .intronicRegion) &&
  ((a.regulatoryMechanism == .repressesTranslation)
   || (a.regulatoryMechanism == .activatesTranslation)
   || (a.regulatoryMechanism == .stabilizesMrna)
   || (a.regulatoryMechanism == .degradesMrna))

/-- Splice-site choice is made on pre-mRNA; a 3' UTR site lies downstream of the
    last exon junction and cannot drive splicing. -/
def splicingFrom3Utr (a : Answer) : Bool :=
  (a.regulatoryMechanism == .altersSplicing) &&
  (a.bindingRegion == .n3UntranslatedRegion)

/-- Nuclear pre-mRNA splicing at intronic U-rich tracts cannot be made to
    require formation of cytoplasmic stress granules: an impossible
    dependency rather than a surprising finding. -/
def nuclearSplicingNeedsGranules (a : Answer) : Bool :=
  (a.regulatoryMechanism == .altersSplicing) &&
  (a.bindingRegion == .intronicRegion) &&
  (a.stressGranuleDependent == true)

/-- Adaptive lymphocytes cannot report innate immune sensing, and they leave the
    in vivo microglial readout without any cellular counterpart: the cell arm
    then answers a different question than the one asked. -/
def adaptiveCellsForInnateArm (a : Answer) : Bool :=
  a.immuneCellsTested == .tCellsAndBCells

/-- With binding lost (or no protein at all) the target must move the way loss of
    the stated regulatory mode predicts; the opposite direction with no
    mediating step is a plain contradiction inside the chain. -/
def translationDirectionContradicts (a : Answer) : Bool :=
  ((a.bindingEffect == .disruptsBinding) || (a.tia1MutationTested == .completeKnockout)) &&
  (((a.regulatoryMechanism == .repressesTranslation) && (a.targetTranslationEffect == .decreased))
   || ((a.regulatoryMechanism == .activatesTranslation) && (a.targetTranslationEffect == .increased))
   || ((a.regulatoryMechanism == .stabilizesMrna) && (a.targetTranslationEffect == .increased))
   || ((a.regulatoryMechanism == .degradesMrna) && (a.targetTranslationEffect == .decreased)))

/-- One or two replicates, zero, or a fractional count below three cannot
    support microglial, pathology or degeneration comparisons at all.
    A missing count is tolerated and handled below as a mere debit. -/
def cohortTooSmall (a : Answer) : Bool :=
  !(ifStated a.replicatesPerGroup (fun r => decide (r ≥ 3)))

/-- Hundreds of animals or replicates per group lie far outside any real
    neurodegeneration cohort, so the count cannot describe the work done. -/
def cohortImplausiblyLarge (a : Answer) : Bool :=
  !(ifStated a.replicatesPerGroup (fun r => decide (r ≤ 150)))

/-- A knockout on a plain background with the scale unreported: nothing left in
    the record is specific to disease-associated TIA1 dysfunction. -/
def nothingDiseaseSpecific (a : Answer) : Bool :=
  (a.tia1MutationTested == .completeKnockout) &&
  (a.inVivoDiseaseModel == InVivoDiseaseModel.none) &&
  (missing a.replicatesPerGroup)

/-- peripheral effector cells, poorly matched to the microglial endpoint -/
def peripheralImmuneCells (a : Answer) : Bool :=
  (a.immuneCellsTested == .dendriticCells) || (a.immuneCellsTested == .neutrophils)

/-- a knockout is a loss-of-function stand-in, not a human disease allele -/
def notADiseaseAllele (a : Answer) : Bool :=
  a.tia1MutationTested == .completeKnockout

/-- no disease pathology background behind the in vivo arm -/
def noDiseaseBackground (a : Answer) : Bool :=
  a.inVivoDiseaseModel == InVivoDiseaseModel.none

/-- SOD1 models are TDP-43 pathology negative, so a changed pathology readout
    in that background sits oddly with known fact -/
def sod1WithPathologyClaim (a : Answer) : Bool :=
  (a.inVivoDiseaseModel == .sod1Mutation) &&
  !(a.proteinPathologyEffect == .unchanged)

/-- JAK-STAT is a downstream interferon-response module, not an innate sensor -/
def notAnInnateSensor (a : Answer) : Bool :=
  a.immunePathway == .jakStat

/-- the scale of the experiments is not reported -/
def cohortUnreported (a : Answer) : Bool :=
  missing a.replicatesPerGroup

def weaknessLoad (a : Answer) : Nat :=
  weight [ (peripheralImmuneCells a, 2)
         , (notADiseaseAllele a, 1)
         , (noDiseaseBackground a, 1)
         , (sod1WithPathologyClaim a, 2)
         , (notAnInnateSensor a, 1)
         , (cohortUnreported a, 1) ]

/-- descriptive facts that say at what scale the work was done -/
def missingDescriptors (a : Answer) : Nat :=
  howMany [ missing a.replicatesPerGroup ]

def accepts (a : Answer) : Bool :=
  !(knockoutWithBindingRetained a) &&
  !(cytoplasmicModeOnIntron a) &&
  !(splicingFrom3Utr a) &&
  !(nuclearSplicingNeedsGranules a) &&
  !(adaptiveCellsForInnateArm a) &&
  !(translationDirectionContradicts a) &&
  !(cohortTooSmall a) &&
  !(cohortImplausiblyLarge a) &&
  !(nothingDiseaseSpecific a) &&
  (decide (weaknessLoad a < 4)) &&
  (decide (missingDescriptors a < 2))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «regulatoryMechanism» := «RegulatoryMechanism».«repressesTranslation», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1n357s», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«nlrp3Inflammasome», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tdp43Proteinopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«decreased», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((15 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«stabilizesMrna», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1n357s», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«tlr4NfKb», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«fusMutation», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((16 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«activatesTranslation», «bindingRegion» := «BindingRegion».«n5UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1e384k», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«nlrp3Inflammasome», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tdp43Proteinopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«increased», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((9 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«stabilizesMrna», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1p362l», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«cgasSting», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«sod1Mutation», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((15 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«altersSplicing», «bindingRegion» := «BindingRegion».«intronicRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1n357s», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«rigIMavs», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«dendriticCells», «inVivoDiseaseModel» := «InVivoDiseaseModel».«fusMutation», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((6 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«degradesMrna», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1a381t», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«jakStat», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tdp43Proteinopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«decreased», «neurodegenerationEffect» := «NeurodegenerationEffect».«unchanged», «replicatesPerGroup» := some ((5 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«altersSplicing», «bindingRegion» := «BindingRegion».«intronicRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«completeKnockout», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«tlr4NfKb», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tauopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((14 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«altersSplicing», «bindingRegion» := «BindingRegion».«intronicRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1e384k», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«rigIMavs», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tdp43Proteinopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((10 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«repressesTranslation», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1n357s», «bindingEffect» := «BindingEffect».«unchanged», «targetTranslationEffect» := «TargetTranslationEffect».«unchanged», «immunePathway» := «ImmunePathway».«cgasSting», «pathwaySignalingEffect» := «PathwaySignalingEffect».«unchanged», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«none», «microglialResponseEffect» := «MicroglialResponseEffect».«unchanged», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«unchanged», «replicatesPerGroup» := none } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«activatesTranslation», «bindingRegion» := «BindingRegion».«codingSequence», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1p362l», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«jakStat», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tauopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((20 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «regulatoryMechanism» := «RegulatoryMechanism».«repressesTranslation», «bindingRegion» := «BindingRegion».«codingSequence», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1p362l», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«jakStat», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«tCellsAndBCells», «inVivoDiseaseModel» := «InVivoDiseaseModel».«sod1Mutation», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((1 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«repressesTranslation», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1a381t», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«tlr4NfKb», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«none», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«unchanged», «replicatesPerGroup» := some ((1 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«altersSplicing», «bindingRegion» := «BindingRegion».«intronicRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«completeKnockout», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«jakStat», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«tCellsAndBCells», «inVivoDiseaseModel» := «InVivoDiseaseModel».«fusMutation», «microglialResponseEffect» := «MicroglialResponseEffect».«unchanged», «proteinPathologyEffect» := «ProteinPathologyEffect».«increased», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((9 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«activatesTranslation», «bindingRegion» := «BindingRegion».«n5UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1e384k», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«jakStat», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«tCellsAndBCells», «inVivoDiseaseModel» := «InVivoDiseaseModel».«none», «microglialResponseEffect» := «MicroglialResponseEffect».«unchanged», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«unchanged», «replicatesPerGroup» := some ((16 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«repressesTranslation», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1p362l», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«cgasSting», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tdp43Proteinopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«increased», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((1 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«stabilizesMrna», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«completeKnockout», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«tlr4NfKb», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«neutrophils», «inVivoDiseaseModel» := «InVivoDiseaseModel».«none», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«unchanged», «replicatesPerGroup» := some ((12 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«stabilizesMrna», «bindingRegion» := «BindingRegion».«codingSequence», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1a381t», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«nlrp3Inflammasome», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tauopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«decreased», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((2 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«stabilizesMrna», «bindingRegion» := «BindingRegion».«n5UntranslatedRegion», «stressGranuleDependent» := false, «tia1MutationTested» := «Tia1MutationTested».«tia1n357s», «bindingEffect» := «BindingEffect».«disruptsBinding», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«nlrp3Inflammasome», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«neutrophils», «inVivoDiseaseModel» := «InVivoDiseaseModel».«fusMutation», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((1 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«activatesTranslation», «bindingRegion» := «BindingRegion».«n5UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1e384k», «bindingEffect» := «BindingEffect».«strengthensBinding», «targetTranslationEffect» := «TargetTranslationEffect».«increased», «immunePathway» := «ImmunePathway».«tlr4NfKb», «pathwaySignalingEffect» := «PathwaySignalingEffect».«enhanced», «immuneCellsTested» := «ImmuneCellsTested».«macrophagesAndMicroglia», «inVivoDiseaseModel» := «InVivoDiseaseModel».«sod1Mutation», «microglialResponseEffect» := «MicroglialResponseEffect».«increased», «proteinPathologyEffect» := «ProteinPathologyEffect».«increased», «neurodegenerationEffect» := «NeurodegenerationEffect».«accelerated», «replicatesPerGroup» := some ((1 : Rat)) } : Answer),
   ({ «regulatoryMechanism» := «RegulatoryMechanism».«activatesTranslation», «bindingRegion» := «BindingRegion».«n3UntranslatedRegion», «stressGranuleDependent» := true, «tia1MutationTested» := «Tia1MutationTested».«tia1e384k», «bindingEffect» := «BindingEffect».«unchanged», «targetTranslationEffect» := «TargetTranslationEffect».«decreased», «immunePathway» := «ImmunePathway».«cgasSting», «pathwaySignalingEffect» := «PathwaySignalingEffect».«reduced», «immuneCellsTested» := «ImmuneCellsTested».«dendriticCells», «inVivoDiseaseModel» := «InVivoDiseaseModel».«tauopathy», «microglialResponseEffect» := «MicroglialResponseEffect».«decreased», «proteinPathologyEffect» := «ProteinPathologyEffect».«unchanged», «neurodegenerationEffect» := «NeurodegenerationEffect».«slowed», «replicatesPerGroup» := some ((1 : Rat)) } : Answer)]

/-- How does dysfunction in the RNA-binding protein TIA1 promote neurodegenerative diseases like ALS and frontotemporal dementia? -/
def tried : Organum.Spec.Tried :=
  ⟨"How does dysfunction in the RNA-binding protein TIA1 promote neurodegenerative diseases like ALS and frontotemporal dementia?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R30.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R30
