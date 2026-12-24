import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_26770_intake : Intake :=
  { source := "sha256:fab9d627cf30efd873fdd53aa52b261553a4b0e719d2cb533241ec41f5186619", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- A Monte Carlo generator configuration whose particle-level predictions for charm-jet
    fragmentation observables in W+c events are compared with unfolded data. It differs from a
    bare generator name: it fixes matrix element, merging and shower/hadronisation together. -/
inductive WcCharmGenerator where
  /-- MadGraph5_aMC@NLO with FxFx merging, showered and hadronised by Pythia 8 with the A14 tune. -/
  | pythiaFxFx
  /-- MadGraph5_aMC@NLO W+c-jet at NLO, showered and hadronised by Pythia 8 with the A14 tune. -/
  | pythiaNLO
  /-- Sherpa 2.2.11 with its default cluster hadronisation (AHADIC++). -/
  | sherpa
  /-- MadGraph5_aMC@NLO W+c-jet at NLO, showered and hadronised by Herwig 7 (cluster model). -/
  | herwigNLO
  deriving DecidableEq, Repr

/-- The production process in which the charm quark is produced. -/
inductive CharmProcess where
  /-- a charm quark produced in association with a leptonically decaying W boson. -/
  | wPlusC
  /-- top-quark pair production with one W boson decaying to charm. -/
  | ttbarWToCS
  deriving DecidableEq, Repr

/-- The reconstructed charmed meson species. -/
inductive CharmMeson where
  /-- D+ reconstructed in K- pi+ pi+ (and charge conjugate). -/
  | dPlus
  /-- D*+ reconstructed in D0 pi+ with D0 to K- pi+ (and charge conjugate). -/
  | dStarPlus
  deriving DecidableEq, Repr

/-- A fragmentation observable of a charmed meson inside a jet. -/
inductive FragObservable where
  /-- ratio of the meson transverse momentum to the jet transverse momentum. -/
  | zT
  /-- projection of the meson momentum on the jet axis divided by the jet momentum. -/
  | zL
  /-- momentum of the meson transverse to the jet axis. -/
  | pTrel
  deriving DecidableEq, Repr

/-- A moment of a distribution. -/
inductive DistMoment where
  /-- first moment (mean). -/
  | mean
  /-- root mean square about the mean. -/
  | rms
  /-- skewness. -/
  | skewness
  deriving DecidableEq, Repr

/-- Which jet collections a reported finding refers to. -/
inductive JetScope where
  /-- all jet collections measured (particle jets and charged-particle jets). -/
  | allCollections
  /-- the anti-kt charged-particle jets (built from charged particles only). -/
  | chargedParticleJets
  /-- the anti-kt particle jets (built from charged and neutral particles). -/
  | particleJets
  deriving DecidableEq, Repr

/-- Which generators a reported finding covers: a listed set, or every generator the paper
    compares for that process (the paper's "all generators"). -/
inductive GeneratorScope where
  /-- exactly the listed generators. -/
  | only (gs : List WcCharmGenerator)
  /-- every generator compared by the paper for the process. -/
  | allCompared
  deriving DecidableEq, Repr

/-- whether a scope covers a given generator. -/
def GeneratorScope.covers : GeneratorScope → WcCharmGenerator → Bool
  | .only gs, g => gs.contains g
  | .allCompared, _ => true

/-- How a predicted moment relates to the measured moment, as reported. -/
inductive MomentRelation where
  /-- the prediction is larger than the measured value. -/
  | predictedLarger
  /-- the prediction is smaller than the measured value. -/
  | predictedSmaller
  /-- the paper states the prediction describes the data within the stated bound. -/
  | describedWithin (bound : String)
  deriving DecidableEq, Repr

/-- whether a relation is a stated agreement. -/
def MomentRelation.isAgreement : MomentRelation → Bool
  | .describedWithin _ => true
  | _ => false

/-- A reported comparison of a moment of unfolded particle-level fragmentation distributions
    with the same moment of MC predictions. Unlike a numeric measurement, it records the
    direction of the data/prediction comparison as the paper states it. -/
structure MomentFinding where
  /-- production process. -/
  process : CharmProcess
  /-- meson species. -/
  meson : CharmMeson
  /-- jet collections the finding refers to. -/
  jets : JetScope
  /-- observables whose moment is compared. -/
  observables : List FragObservable
  /-- which moment. -/
  moment : DistMoment
  /-- generators covered. -/
  generators : GeneratorScope
  /-- reported relation of prediction to data. -/
  relation : MomentRelation
  /-- conditions under which the finding holds, in words. -/
  conditions : String
  /-- how the moments were obtained. -/
  method : String
  /-- where the finding comes from. -/
  source : String

/-- The paper's statement on Pythia (A14) means of zT and zL in W+c events for D+ mesons.
    Reading: "Pythia" covers both A14 configurations compared (FxFx and NLO). -/
def R83eaa876539f5e1c : Record MomentFinding :=
  { value :=
      { process := .wPlusC, meson := .dPlus, jets := .allCollections,
        observables := [.zT, .zL], moment := .mean,
        generators := .only [.pythiaFxFx, .pythiaNLO],
        relation := .describedWithin "two standard deviations of the data",
        conditions := "all jet collections and all jet transverse-momentum intervals for which moments are given",
        method := "mean of the unfolded particle-level distribution from bin centres and unfolded bin contents over the bins with z above z_unbiased, compared with the MC mean computed with the same bins; data uncertainty propagated from the unfolding covariance matrix",
        source := "this paper" },
    intake := arXiv_2612_26770_intake }

/-- The paper's statement that the Sherpa and Herwig configurations overestimate the mean zT
    and zL for charged-particle jets in W+c events (stated in the paragraph on D+ mesons). -/
def Re6d6e974de24d93f : Record MomentFinding :=
  { value :=
      { process := .wPlusC, meson := .dPlus, jets := .chargedParticleJets,
        observables := [.zT, .zL], moment := .mean,
        generators := .only [.sherpa, .herwigNLO],
        relation := .predictedLarger,
        conditions := "systematically; mainly for jet transverse momentum below 50 GeV",
        method := "mean of the unfolded particle-level distribution from bin centres and unfolded bin contents over the bins with z above z_unbiased, compared with the MC mean computed with the same bins; data uncertainty propagated from the unfolding covariance matrix",
        source := "this paper" },
    intake := arXiv_2612_26770_intake }

/-- The paper's statement that all generators underestimate the mean pTrel for D+ mesons in
    charged-particle jets in W+c events. -/
def R314bb79c1eaf4ebb : Record MomentFinding :=
  { value :=
      { process := .wPlusC, meson := .dPlus, jets := .chargedParticleJets,
        observables := [.pTrel], moment := .mean,
        generators := .allCompared,
        relation := .predictedSmaller,
        conditions := "jet transverse-momentum intervals for which moments are given; not further restricted in the statement",
        method := "mean of the unfolded particle-level distribution from bin centres and unfolded bin contents over all measured bins, compared with the MC mean computed with the same bins; data uncertainty propagated from the unfolding covariance matrix",
        source := "this paper" },
    intake := arXiv_2612_26770_intake }

/-- A finding states that generator `g` describes the mean of both zT and zL in W+c events
    (the paper's test of description: agreement of the means within a stated bound). -/
def DescribesMeanLongitudinal (f : MomentFinding) (g : WcCharmGenerator) : Prop :=
  f.process = .wPlusC ∧ f.generators.covers g = true ∧ f.moment = .mean ∧
  FragObservable.zT ∈ f.observables ∧ FragObservable.zL ∈ f.observables ∧
  f.relation.isAgreement = true

/-- A finding states that generator `g` corresponds to a harder fragmentation than observed:
    following the paper, a predicted mean zT and zL larger than measured. -/
def PredictsHarderFragmentation (f : MomentFinding) (g : WcCharmGenerator) : Prop :=
  f.process = .wPlusC ∧ f.generators.covers g = true ∧ f.moment = .mean ∧
  FragObservable.zT ∈ f.observables ∧ FragObservable.zL ∈ f.observables ∧
  f.relation = .predictedLarger

/-- A finding states that generator `g` predicts a smaller mean pTrel of the D+ meson relative
    to the axis of charged-particle jets than measured in W+c events. -/
def PredictsSmallerMeanPtRel (f : MomentFinding) (g : WcCharmGenerator) : Prop :=
  f.process = .wPlusC ∧ f.meson = .dPlus ∧ f.jets = .chargedParticleJets ∧
  f.generators.covers g = true ∧ f.moment = .mean ∧
  FragObservable.pTrel ∈ f.observables ∧ f.relation = .predictedSmaller

/-- Claim 1: In $W$+$c$ events, the predictions of Pythia 8 with the A14 tune describe the longitudinal observables best, while those of Sherpa 2.2.11 and Herwig 7 correspond to a harder fragmentation than observed for charged-particle jets.
    Proved: both Pythia A14 configurations describe the mean zT and zL within the stated bound,
    and Sherpa and Herwig predict larger mean zT and zL than measured for charged-particle jets.
    not stated: best: the paper gives no aggregate criterion ranking the generators over all observables, jet collections and intervals. -/
theorem arXiv_2612_26770_claim_1 :
    (DescribesMeanLongitudinal R83eaa876539f5e1c.value .pythiaFxFx ∧
      DescribesMeanLongitudinal R83eaa876539f5e1c.value .pythiaNLO) ∧
    (PredictsHarderFragmentation Re6d6e974de24d93f.value .sherpa ∧
      PredictsHarderFragmentation Re6d6e974de24d93f.value .herwigNLO ∧
      Re6d6e974de24d93f.value.jets = .chargedParticleJets) := by
  unfold DescribesMeanLongitudinal PredictsHarderFragmentation
  decide

/-- Claim 2: In these events, all generators predict a smaller mean transverse momentum of the $D^{+}$ meson relative to the axis of charged-particle jets than measured. -/
theorem arXiv_2612_26770_claim_2 :
    ∀ g : WcCharmGenerator, PredictsSmallerMeanPtRel R314bb79c1eaf4ebb.value g := by
  intro g
  unfold PredictsSmallerMeanPtRel
  cases g <;> decide

end Organum
