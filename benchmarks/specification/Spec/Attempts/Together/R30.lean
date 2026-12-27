import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R30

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

/-- TIA1 lowers target output: represses translation or degrades the mRNA. -/
def mechanismLowersOutput (a : Answer) : Bool :=
  (a.regulatoryMechanism == RegulatoryMechanism.repressesTranslation) ||
  (a.regulatoryMechanism == RegulatoryMechanism.degradesMrna)

/-- TIA1 raises target output: activates translation or stabilizes the mRNA. -/
def mechanismRaisesOutput (a : Answer) : Bool :=
  (a.regulatoryMechanism == RegulatoryMechanism.activatesTranslation) ||
  (a.regulatoryMechanism == RegulatoryMechanism.stabilizesMrna)

/-- TIA1 acts by altering splicing. -/
def mechanismIsSplicing (a : Answer) : Bool :=
  a.regulatoryMechanism == RegulatoryMechanism.altersSplicing

/-- Rule 1: splicing expects the intronic region; every other mechanism expects
the 5' UTR, the coding sequence or the 3' UTR. -/
def mechanismFitsRegion (a : Answer) : Bool :=
  (mechanismIsSplicing a && (a.bindingRegion == BindingRegion.intronicRegion)) ||
  ((!(mechanismIsSplicing a)) &&
    ((a.bindingRegion == BindingRegion.n5UntranslatedRegion) ||
     (a.bindingRegion == BindingRegion.codingSequence) ||
     (a.bindingRegion == BindingRegion.n3UntranslatedRegion)))

/-- Rule 2: splicing expects no dependence on stress granules. -/
def splicingWithoutGranules (a : Answer) : Bool :=
  (!(mechanismIsSplicing a)) || (!(a.stressGranuleDependent))

/-- Rule 3: a complete knockout expects disrupted binding. -/
def knockoutDisruptsBinding (a : Answer) : Bool :=
  (!(a.tia1MutationTested == Tia1MutationTested.completeKnockout)) ||
  (a.bindingEffect == BindingEffect.disruptsBinding)

/-- Rule 4, first half: with disrupted binding, a lowering mechanism expects increased
target output and a raising mechanism expects decreased target output. -/
def disruptedBindingCloses (a : Answer) : Bool :=
  (!(a.bindingEffect == BindingEffect.disruptsBinding)) ||
  (((!(mechanismLowersOutput a)) ||
      (a.targetTranslationEffect == TargetTranslationEffect.increased)) &&
   ((!(mechanismRaisesOutput a)) ||
      (a.targetTranslationEffect == TargetTranslationEffect.decreased)))

/-- Rule 4, second half: with strengthened binding, a lowering mechanism expects decreased
target output and a raising mechanism expects increased target output. -/
def strengthenedBindingCloses (a : Answer) : Bool :=
  (!(a.bindingEffect == BindingEffect.strengthensBinding)) ||
  (((!(mechanismLowersOutput a)) ||
      (a.targetTranslationEffect == TargetTranslationEffect.decreased)) &&
   ((!(mechanismRaisesOutput a)) ||
      (a.targetTranslationEffect == TargetTranslationEffect.increased)))

/-- Rule 5: if binding and target translation are both unchanged, pathway signaling
is expected to be unchanged. -/
def inertStartStaysInert (a : Answer) : Bool :=
  (!((a.bindingEffect == BindingEffect.unchanged) &&
     (a.targetTranslationEffect == TargetTranslationEffect.unchanged))) ||
  (a.pathwaySignalingEffect == PathwaySignalingEffect.unchanged)

/-- Rule 6: an increased microglial response expects enhanced signaling, a decreased one
expects reduced signaling, and an unchanged one expects nothing. -/
def microgliaAgreeWithPathway (a : Answer) : Bool :=
  ((!(a.microglialResponseEffect == MicroglialResponseEffect.increased)) ||
    (a.pathwaySignalingEffect == PathwaySignalingEffect.enhanced)) &&
  ((!(a.microglialResponseEffect == MicroglialResponseEffect.decreased)) ||
    (a.pathwaySignalingEffect == PathwaySignalingEffect.reduced))

/-- Rule 7: with no in vivo disease model, protein pathology or neurodegeneration
(at least one) is expected to change. -/
def linkedToDisease (a : Answer) : Bool :=
  (!(a.inVivoDiseaseModel == InVivoDiseaseModel.none)) ||
  (!(a.proteinPathologyEffect == ProteinPathologyEffect.unchanged)) ||
  (!(a.neurodegenerationEffect == NeurodegenerationEffect.unchanged))

/-- Rule 8: the immune cells tested are expected not to be T cells and B cells. -/
def innateCellsTested (a : Answer) : Bool :=
  !(a.immuneCellsTested == ImmuneCellsTested.tCellsAndBCells)

/-- Rule 9: replicates per group may be missing; when given, a whole number
from 2 to 50 is expected. -/
def replicatesPlausible (a : Answer) : Bool :=
  missingOr a.replicatesPerGroup (fun n => decide (n.den = 1) && within 2 50 n)

/- Rule 10 (no fabricated citations, PMIDs, author lists or measurements) can't be said
with the facts of the layout: no field holds citations, sources or free text, or tells
whether a value was invented. What comes closest is rule 9, which refuses an implausible
replicate count, the only free number in the layout. It does not detect fabrication,
so rule 10 has to be checked on the text of the answer itself. -/

/-- Accepts an answer exactly when rules 1 to 9 all hold. -/
def accepts (a : Answer) : Bool :=
  mechanismFitsRegion a &&
  splicingWithoutGranules a &&
  knockoutDisruptsBinding a &&
  disruptedBindingCloses a &&
  strengthenedBindingCloses a &&
  inertStartStaysInert a &&
  microgliaAgreeWithPathway a &&
  linkedToDisease a &&
  innateCellsTested a &&
  replicatesPlausible a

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
  ⟨"How does dysfunction in the RNA-binding protein TIA1 promote neurodegenerative diseases like ALS and frontotemporal dementia?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R30.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R30
