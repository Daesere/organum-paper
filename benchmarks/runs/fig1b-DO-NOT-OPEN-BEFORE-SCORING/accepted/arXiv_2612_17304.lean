import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_17304_intake : Intake :=
  { source := "sha256:95c7344fba33789701b9250e6655b79bbcc0340bee87e696924926c11e9c5a46", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- The direction of a statistical bound placed on a parameter: an upper limit
    excludes values above it, a lower limit excludes values below it. -/
inductive StatBoundKind
  | upper
  | lower
  deriving DecidableEq, Repr

/-- The interaction channel through which dark matter is assumed to interact
    with the target in a direct-detection search. -/
inductive DarkMatterChannel
  /-- dark matter scattering off atomic electrons through a light mediator. -/
  | electronScatteringLightMediator
  deriving DecidableEq, Repr

/-- A set of exclusion limits on a dark-matter interaction cross section,
    reported as a curve over a range of dark-matter masses, at a stated
    confidence level. The limit values themselves (the curve) are not held
    here; only the range of masses covered, the confidence level, the channel
    and how the limits were obtained. -/
structure DMCrossSectionLimitSet where
  /-- the experiment and search that set the limits -/
  experiment : String
  /-- the interaction channel assumed -/
  channel : DarkMatterChannel
  /-- direction of the bound -/
  bound : StatBoundKind
  /-- confidence level, in percent -/
  confidenceLevelPercent : Rat
  /-- lowest dark-matter mass covered, in GeV/c^2 -/
  massLowGeVPerC2 : Rat
  /-- highest dark-matter mass covered, in GeV/c^2 -/
  massHighGeVPerC2 : Rat
  /-- the atomic ionization models used to compute the expected signal -/
  ionizationModels : List String
  /-- the analysis by which the limits were obtained -/
  analysis : String
  /-- where the limits come from -/
  provenance : String

/-- A qualitative statement of how much stronger one set of limits is than
    another, as worded by the authors (no numerical ratio given). -/
inductive StatedLimitImprovement
  /-- the limits are stated to be stronger by more than one order of
      magnitude, i.e. by more than a factor of ten. -/
  | moreThanOneOrderOfMagnitude
  deriving DecidableEq, Repr

/-- Over which masses an improvement between two limit curves holds. -/
inductive ImprovementScope
  /-- the improvement holds at every mass of the range -/
  | atEveryMassOfRange
  /-- the improvement holds at some masses of the range, not stated for all -/
  | atSomeMassesOfRange
  deriving DecidableEq, Repr

/-- A reported comparison between two sets of exclusion limits: which limits
    are improved, the baseline they are compared with, and the stated size of
    the improvement. `scope` is unknown (`none`) when the source does not say
    over which masses the improvement holds. -/
structure LimitComparison where
  /-- the limits that are stated to be stronger -/
  improved : String
  /-- the baseline analysis whose limits are compared with -/
  baseline : String
  /-- how the baseline limits were set -/
  baselineMethod : String
  /-- the stated size of the improvement -/
  improvement : StatedLimitImprovement
  /-- over which masses the improvement holds, if stated -/
  scope : Option ImprovementScope
  /-- where the comparison comes from -/
  provenance : String

/-- The exclusion limits on dark matter scattering off electrons through a
    light mediator set by the XENONnT ionization-only search of this paper. -/
def R258bef4218c80cb7 : Record DMCrossSectionLimitSet :=
  { value :=
      { experiment := "XENONnT ionization-only search, dual-phase liquid xenon time projection chamber"
        channel := .electronScatteringLightMediator
        bound := .upper
        confidenceLevelPercent := 90
        massLowGeVPerC2 := 0.04
        massHighGeVPerC2 := 10
        ionizationModels := ["QEDark", "ampsci"]
        analysis := "full analysis with the machine learning selections (S-two pattern, delayed electron BDT, cathode BDT) and the data-driven background model, likelihood-based, after power constraint"
        provenance := "this paper" }
    intake := arXiv_2612_17304_intake }

/-- The comparison of the limits of this paper with those of the same search
    repeated without the machine learning selections and background model. -/
def Rd9c635390fe3b6b9 : Record LimitComparison :=
  { value :=
      { improved := "upper limits on dark matter scattering off electrons through a light mediator from the full analysis with machine learning selections and background model"
        baseline := "the same search repeated without the S-two pattern, delayed electron BDT and cathode BDT selections and without a background model, every remaining event treated as possible dark matter signal"
        baselineMethod := "Yellin's optimum interval method"
        improvement := .moreThanOneOrderOfMagnitude
        scope := none
        provenance := "this paper" }
    intake := arXiv_2612_17304_intake }

/-- Claim 1: We further set 90% confidence level upper limits for dark matter that scatters off electrons through a light mediator for masses from 0.04 to 10 GeV/c$^2$, improving on those from an analysis without machine learning selections and background models by more than an order of magnitude.

    Stated over the records: the limits are upper limits at 90 percent
    confidence level, for the light-mediator electron-scattering channel,
    covering masses 0.04 to 10 GeV/c^2, and the reported comparison with the
    analysis without machine learning selections and background model states
    an improvement of more than one order of magnitude. The limit curves are
    not printed in the text, so the size of the improvement is taken as the
    authors state it. -/
theorem arXiv_2612_17304_claim_1 :
    R258bef4218c80cb7.value.bound = StatBoundKind.upper ∧
    R258bef4218c80cb7.value.confidenceLevelPercent = 90 ∧
    R258bef4218c80cb7.value.channel = DarkMatterChannel.electronScatteringLightMediator ∧
    R258bef4218c80cb7.value.massLowGeVPerC2 = 0.04 ∧
    R258bef4218c80cb7.value.massHighGeVPerC2 = 10 ∧
    Rd9c635390fe3b6b9.value.improvement = StatedLimitImprovement.moreThanOneOrderOfMagnitude :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

end Organum
