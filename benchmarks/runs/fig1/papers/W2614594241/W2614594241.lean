import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2614594241_intake : Intake :=
  { source := "sha256:eb40287b5c959950ee39d5ff98db61ac14649028042804218e916054160682ce", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4787d4f2795f", submitter := "organum-reader" }

/-- How visible chronological gaps are in a set of ages, as a paper states it in words
    (no numerical gap statistic is implied). -/
inductive GapVisibility where
  /-- gaps stated to be clear -/
  | clear
  /-- gaps stated to be visible or most apparent -/
  | visible
  /-- gaps stated to be almost absent, or less apparent than in a compared set -/
  | almostAbsent
  /-- gaps stated to be effectively absent -/
  | effectivelyAbsent
  deriving DecidableEq, Repr

/-- whether a stated gap visibility counts as gaps being marked (clear or visible). -/
def GapVisibility.marked : GapVisibility → Bool
  | .clear => true
  | .visible => true
  | .almostAbsent => false
  | .effectivelyAbsent => false

/-- Where a set of ages comes from: a simulation under stated settings, or a field record
    at a stated place. -/
inductive ChronologyOrigin where
  /-- ages sampled from a simulation, with its settings in words -/
  | simulation (model : String) (settings : String)
  /-- ages obtained in the field, with the place and the material dated -/
  | field (place : String) (material : String)

/-- A stated contrast in gap visibility between radiocarbon ages and optically stimulated
    luminescence (OSL) ages of the same set of features. -/
structure GapContrast where
  /-- where the ages come from -/
  origin : ChronologyOrigin
  /-- what the dated features are -/
  features : String
  /-- gap visibility stated for the radiocarbon ages -/
  radiocarbonGaps : GapVisibility
  /-- gap visibility stated for the OSL ages -/
  oslGaps : GapVisibility

/-- A stated skew of a set of feature ages toward the present: whether recent ages are
    stated to outnumber older ones, with an upper-quartile bound in years when one is given. -/
structure RecencySkew where
  /-- where the ages come from -/
  origin : ChronologyOrigin
  /-- the dating methods the statement covers -/
  methods : String
  /-- whether the ages are stated to be weighted toward the present -/
  weightedTowardPresent : Bool
  /-- upper bound, in years before the present, on the upper-quartile age, if stated -/
  upperQuartileWithinLastYears : Option Nat
  /-- whether the statement is said to hold in all simulated settings, if it is a simulation -/
  holdsInAllSettings : Option Bool

/-- A resemblance between a field record and a model outcome that the authors report
    as observed by comparing the two (a qualitative comparison, no test statistic). -/
structure ReportedResemblance where
  /-- the field data compared -/
  fieldData : String
  /-- the model outcome compared -/
  modelOutcome : String
  /-- the feature in which they are compared -/
  feature : String
  /-- whether the authors report the two as similar -/
  reportedSimilar : Bool

/-- Simulated chronologies: radiocarbon gaps clear, OSL gaps effectively absent,
    with no surface stability. -/
def Rc5046da5c183895c : Record GapContrast :=
  { value :=
      { origin := .simulation "neutral agent-based model of hearth construction and geomorphic events (NetLogo)"
                    "settings with no surface stability"
        features := "simulated surface hearths"
        radiocarbonGaps := .clear
        oslGaps := .effectivelyAbsent },
    intake := W2614594241_intake }

/-- Rutherfords Creek: chronological gaps visible in the radiocarbon ages of hearths,
    almost absent in the OSL ages of hearth stones. -/
def R26285a79cbfe52fc : Record GapContrast :=
  { value :=
      { origin := .field "Rutherfords Creek, western New South Wales"
                    "radiocarbon on hearth charcoal; OSL on hearth stones"
        features := "excavated heat-retainer hearths"
        radiocarbonGaps := .visible
        oslGaps := .almostAbsent },
    intake := W2614594241_intake }

/-- Simulation: in all settings, the upper quartile age of surface hearths falls within the
    last 400 years, biased toward the present. -/
def R8b0c4ca3c7d9d5c2 : Record RecencySkew :=
  { value :=
      { origin := .simulation "neutral agent-based model of hearth construction and geomorphic events (NetLogo)"
                    "all explored event intervals and erosion to deposition probabilities"
        methods := "sampled ages of surface hearths"
        weightedTowardPresent := true
        upperQuartileWithinLastYears := some 400
        holdsInAllSettings := some true },
    intake := W2614594241_intake }

/-- Rutherfords Creek: more hearths with recent ages than older ones, using both dating systems. -/
def R5ed47b64e06cad7f : Record RecencySkew :=
  { value :=
      { origin := .field "Rutherfords Creek, western New South Wales"
                    "radiocarbon on hearth charcoal; OSL on hearth stones"
        methods := "radiocarbon and OSL"
        weightedTowardPresent := true
        upperQuartileWithinLastYears := none
        holdsInAllSettings := none },
    intake := W2614594241_intake }

/-- Reported resemblance: fluctuating radiocarbon hearth frequencies over the last 2,000 years
    resemble the simulation with low surface stability and infrequent sedimentary events. -/
def Rdc70cffe5814f21e : Record ReportedResemblance :=
  { value :=
      { fieldData := "radiocarbon ages of hearths dated to the last 2,000 years from all observed clusters"
        modelOutcome := "simulation with low surface stability and infrequent sedimentary events"
        feature := "fluctuating hearth frequencies"
        reportedSimilar := true },
    intake := W2614594241_intake }

/-- Reported resemblance: field radiocarbon and OSL ages plotted together show variation in
    steepness like that predicted by the simulation. -/
def R864bb3ae2b4bd96e : Record ReportedResemblance :=
  { value :=
      { fieldData := "radiocarbon and OSL ages of Rutherfords Creek hearths plotted together"
        modelOutcome := "simulated radiocarbon and OSL age curves"
        feature := "variation in steepness"
        reportedSimilar := true },
    intake := W2614594241_intake }

/-- Claim 1: Parallels between model outcomes and the distribution of hearths in space and time suggest that processes of sediment erosion and deposition are having complex effects on hearth survivorship and therefore on patterns of hearth frequency.

    Proved part: the parallels the paper reports between the neutral model and the
    Rutherfords Creek record. (1) In both, radiocarbon gaps are marked and OSL gaps are not.
    (2) In both, ages are weighted toward the present. (3) The authors report the field
    radiocarbon frequency fluctuations and the radiocarbon/OSL steepness variation as similar
    to the simulation.
    not stated: complex: the paper gives no criterion for when effects of erosion and deposition count as complex.
    not stated: suggest: the paper gives no test by which the parallels establish the causal effect on survivorship; it is the authors' inference. -/
theorem W2614594241_claim_1 :
    (Rc5046da5c183895c.value.radiocarbonGaps.marked = true ∧
       Rc5046da5c183895c.value.oslGaps.marked = false) ∧
    (R26285a79cbfe52fc.value.radiocarbonGaps.marked = true ∧
       R26285a79cbfe52fc.value.oslGaps.marked = false) ∧
    (R8b0c4ca3c7d9d5c2.value.weightedTowardPresent = true ∧
       R5ed47b64e06cad7f.value.weightedTowardPresent = true) ∧
    Rdc70cffe5814f21e.value.reportedSimilar = true ∧
    R864bb3ae2b4bd96e.value.reportedSimilar = true :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl, rfl⟩

end Organum
