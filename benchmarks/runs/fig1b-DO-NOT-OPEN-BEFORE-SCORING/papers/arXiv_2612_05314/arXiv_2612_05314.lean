import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_05314_intake : Intake :=
  { source := "sha256:136661a203f15ee0a1cbb090ef6f3119c880fb6a76bdc86dcc332e4a70e603c5", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- A hadronization prescription of the JETSCAPE framework: colored, colorless or hybrid. -/
inductive JetscapeHadronization where
  /-- Lund string fragmentation of strings built from the shower's own color
      connections, with remnant partons added when needed. -/
  | colored
  /-- Lund string fragmentation of strings rebuilt from the final partons,
      with the original color connections discarded. -/
  | colorless
  /-- quark recombination by phase-space proximity, then string
      fragmentation of the remaining partons. -/
  | hybrid
  deriving DecidableEq, Repr

/-- Whether the prescription builds its strings from the shower's own color
    connections, as the prescription is described (`none` = not stated). -/
def JetscapeHadronization.retainsShowerColorConnections : JetscapeHadronization → Option Bool
  | .colored => some true
  | .colorless => some false
  | .hybrid => none

/-- Whether the prescription fragments its strings with PYTHIA 8 Lund string
    fragmentation, as the prescription is described (`none` = not stated). -/
def JetscapeHadronization.lundStringFragmentation : JetscapeHadronization → Option Bool
  | .colored => some true
  | .colorless => some true
  | .hybrid => none

/-- The partonic shower or transport evolution of a JETSCAPE calculation. -/
inductive JetscapePartonicEvolution where
  /-- MATTER shower evolution in vacuum. -/
  | matterVacuum
  /-- MATTER at high virtuality and LBT below the switching virtuality, in a
      hydrodynamically evolving medium. -/
  | matterLbt
  deriving DecidableEq, Repr

/-- The colliding system of a calculation. -/
inductive JetscapeCollidingSystem where
  /-- proton–proton. -/
  | pp
  /-- lead–lead. -/
  | pbPb
  deriving DecidableEq, Repr

/-- The collision setting a calculated or measured value holds for. -/
structure JetscapeCollisionSetting where
  /-- colliding system. -/
  system : JetscapeCollidingSystem
  /-- centre-of-mass energy (per nucleon pair for Pb–Pb), in TeV. -/
  sqrtSTeV : Rat
  /-- centrality selection. -/
  centrality : String
  /-- the reference the value is taken relative to, if any. -/
  reference : String

/-- A prompt charm hadron species (not from beauty-hadron decays). -/
inductive PromptCharmHadron where
  /-- the D0 meson. -/
  | promptD0
  /-- the Lambda_c+ baryon. -/
  | promptLambdaC
  deriving DecidableEq, Repr

/-- The side of an azimuthal trigger–associated correlation. -/
inductive AzimuthalSide where
  /-- the near-side peak around zero relative angle. -/
  | nearSide
  /-- the away-side peak around pi. -/
  | awaySide
  deriving DecidableEq, Repr

/-- A trigger transverse-momentum interval, in GeV/c: whether it is the lowest
    trigger interval of its analysis, and its edges where given (`none` = not given). -/
structure TriggerMomentumInterval where
  /-- whether this is the lowest trigger interval of the analysis. -/
  isLowest : Bool
  /-- lower edge in GeV/c. -/
  lowerGeVc : Option Rat
  /-- upper edge in GeV/c. -/
  upperGeVc : Option Rat
  deriving DecidableEq

/-- A region of associated-particle transverse momentum as a paper names it. -/
inductive AssociatedMomentumRegion where
  /-- the lowest associated-momentum interval of the analysis. -/
  | lowestInterval
  /-- intermediate associated momentum, edges not given. -/
  | intermediate
  deriving DecidableEq, Repr

/-- A region of hadron transverse momentum as a paper names it. -/
inductive TransverseMomentumRegion where
  /-- low transverse momentum, edges not given. -/
  | lowPt
  /-- above the given transverse momentum, in GeV/c. -/
  | aboveGeVc (x : Rat)
  deriving DecidableEq, Repr

/-- the value one of a ratio, at which its two yields are equal ("unity"). -/
def unityRatio : Rat := 1

/-- the number the paper writes as the word "two". -/
def spelledTwo : Rat := 2

/-- the number the paper writes as the word "three". -/
def spelledThree : Rat := 3

/-- A magnitude as a paper states it in words, read from a calculated or
    measured curve: an approximate value, an approximate range, or a position
    relative to unity. Unlike a bare number, it keeps what the text commits to. -/
inductive StatedMagnitude where
  /-- "approximately x", "about x" or "≈ x". -/
  | approx (x : Rat)
  /-- "approximately lo to hi" or "approximately lo–hi". -/
  | approxRange (lo hi : Rat)
  /-- "below unity". -/
  | belowUnity
  /-- "exceeding unity" / "above unity". -/
  | aboveUnity
  /-- "close to unity", with no tolerance stated. -/
  | closeToUnity

/-- the lower bound the statement commits to (the printed value for an
    approximate value), if any. -/
def StatedMagnitude.lowerBound? : StatedMagnitude → Option Rat
  | .approx x => some x
  | .approxRange lo _ => some lo
  | .belowUnity => none
  | .aboveUnity => some unityRatio
  | .closeToUnity => none

/-- the upper bound the statement commits to (the printed value for an
    approximate value), if any. -/
def StatedMagnitude.upperBound? : StatedMagnitude → Option Rat
  | .approx x => some x
  | .approxRange _ hi => some hi
  | .belowUnity => some unityRatio
  | .aboveUnity => none
  | .closeToUnity => none

/-- the single printed value, if the statement gives one. -/
def StatedMagnitude.value? : StatedMagnitude → Option Rat
  | .approx x => some x
  | _ => none

/-- `a` is clearly above `b`: the upper bound stated for `b` is below the
    lower bound stated for `a` (false when either bound is not stated). -/
def StatedMagnitude.clearlyAbove (a b : StatedMagnitude) : Bool :=
  match a.lowerBound?, b.upperBound? with
  | some l, some u => decide (u < l)
  | _, _ => false

/-- the stated lower bound of `a` exceeds unity (false when not stated). -/
def StatedMagnitude.clearlyAboveUnity (a : StatedMagnitude) : Bool :=
  match a.lowerBound? with
  | some l => decide (unityRatio < l)
  | none => false

/-- the printed value of `a` is more than `k` times the printed value of `b`
    (false when either has no printed value). -/
def StatedMagnitude.exceedsMultiple (k : Rat) (a b : StatedMagnitude) : Bool :=
  match a.value?, b.value? with
  | some x, some y => decide (k * y < x)
  | _, _ => false

/-- A predicted per-trigger associated-yield modification factor I_AA of a
    charm-hadron–charged-hadron azimuthal correlation (Pb–Pb yield over pp
    yield, same selections and hadronization), as the paper states it. -/
structure CorrelationIAAPrediction where
  /-- the trigger hadron. -/
  trigger : PromptCharmHadron
  /-- the collision setting and reference. -/
  setting : JetscapeCollisionSetting
  /-- the trigger transverse-momentum interval. -/
  triggerPt : TriggerMomentumInterval
  /-- the associated-momentum region. -/
  associatedPt : AssociatedMomentumRegion
  /-- the correlation side. -/
  side : AzimuthalSide
  /-- the hadronization prescription. -/
  hadronization : JetscapeHadronization
  /-- the partonic evolution in Pb–Pb. -/
  partonicEvolution : JetscapePartonicEvolution
  /-- the stated magnitude of I_AA. -/
  level : StatedMagnitude
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A stated ordering of predicted I_AA between trigger intervals: larger for
    each interval in `largerFor` than for `smallerFor`. -/
structure IAATriggerOrdering where
  /-- the trigger hadron. -/
  trigger : PromptCharmHadron
  /-- the collision setting and reference. -/
  setting : JetscapeCollisionSetting
  /-- the correlation side. -/
  side : AzimuthalSide
  /-- the hadronization prescription. -/
  hadronization : JetscapeHadronization
  /-- the partonic evolution in Pb–Pb. -/
  partonicEvolution : JetscapePartonicEvolution
  /-- the associated-momentum region the ordering holds in. -/
  associatedPt : AssociatedMomentumRegion
  /-- trigger intervals with the larger I_AA. -/
  largerFor : List TriggerMomentumInterval
  /-- the trigger interval with the smaller I_AA. -/
  smallerFor : TriggerMomentumInterval
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A stated comparison of how strongly the two sides of a correlation depend
    on the hadronization prescription, among the listed prescriptions. -/
structure HadronizationSensitivityBySide where
  /-- the trigger hadron. -/
  trigger : PromptCharmHadron
  /-- the collision setting. -/
  setting : JetscapeCollisionSetting
  /-- what is compared. -/
  observable : String
  /-- the prescriptions compared. -/
  prescriptions : List JetscapeHadronization
  /-- the side stated to depend more on the prescription. -/
  moreSensitive : AzimuthalSide
  /-- the side stated to depend less on it. -/
  lessSensitive : AzimuthalSide
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A quantity extracted from a fitted azimuthal-correlation peak. -/
inductive CorrelationPeakObservable where
  /-- the baseline-subtracted associated yield of the peak. -/
  | associatedYield
  /-- the width of the peak. -/
  | peakWidth
  deriving DecidableEq, Repr

/-- A stated finding that one hadronization prescription describes a measured
    correlation-peak observable better than the others. -/
structure BetterDescribingPrescription where
  /-- the trigger hadron. -/
  trigger : PromptCharmHadron
  /-- the collision setting. -/
  setting : JetscapeCollisionSetting
  /-- the correlation side. -/
  side : AzimuthalSide
  /-- the observable. -/
  observable : CorrelationPeakObservable
  /-- the prescription stated to describe it better. -/
  prescription : JetscapeHadronization
  /-- qualifiers attached to the finding. -/
  qualifier : String
  /-- the measurement compared with. -/
  comparedWith : String
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A ratio of Lambda_c+-triggered to charm-meson-triggered near-side
    associated yields, measured or predicted, as stated. -/
structure BaryonToMesonNearSideYieldRatio where
  /-- the collision setting. -/
  setting : JetscapeCollisionSetting
  /-- the trigger transverse-momentum interval. -/
  triggerPt : TriggerMomentumInterval
  /-- the associated-particle selections. -/
  associatedSelection : String
  /-- the charm-meson reference of the ratio. -/
  mesonReference : String
  /-- whether this is the measurement (else a prediction). -/
  measured : Bool
  /-- for a prediction, the prescriptions it is stated for. -/
  prescriptions : List JetscapeHadronization
  /-- the stated magnitude of the ratio. -/
  level : StatedMagnitude
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- The direction in which calculations deviate from a measurement. -/
inductive ModelMeasurementOutcome where
  /-- the calculations lie below the measurement. -/
  | underestimates
  /-- the calculations lie above the measurement. -/
  | overestimates
  deriving DecidableEq, Repr

/-- A stated comparison of calculations with a measurement of one observable. -/
structure ModelMeasurementComparison where
  /-- the observable. -/
  observable : String
  /-- the collision setting. -/
  setting : JetscapeCollisionSetting
  /-- the prescriptions compared. -/
  prescriptions : List JetscapeHadronization
  /-- the stated outcome. -/
  outcome : ModelMeasurementOutcome
  /-- over which range the outcome is stated. -/
  coverage : String
  /-- the measurement. -/
  measurement : String
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A predicted nuclear modification factor of a prompt charm hadron, as stated. -/
structure CharmHadronRAAPrediction where
  /-- the hadron. -/
  hadron : PromptCharmHadron
  /-- the collision setting and reference. -/
  setting : JetscapeCollisionSetting
  /-- the transverse-momentum region. -/
  pt : TransverseMomentumRegion
  /-- the hadronization prescription. -/
  hadronization : JetscapeHadronization
  /-- the partonic evolution in Pb–Pb. -/
  partonicEvolution : JetscapePartonicEvolution
  /-- the stated magnitude. -/
  level : StatedMagnitude
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- central Pb–Pb at 5.02 TeV, relative to pp at the same energy. -/
private def pbPb502Setting : JetscapeCollisionSetting :=
  { system := .pbPb, sqrtSTeV := (5.02 : Rat),
    centrality := "0-10% most central, classified using TRENTo",
    reference := "pp collisions at the same energy with MATTER vacuum shower and the same hadronization" }

/-- pp at 5.02 TeV. -/
private def pp502Setting : JetscapeCollisionSetting :=
  { system := .pp, sqrtSTeV := (5.02 : Rat), centrality := "not applicable", reference := "none" }

/-- pp at 13 TeV. -/
private def pp13Setting : JetscapeCollisionSetting :=
  { system := .pp, sqrtSTeV := (13 : Rat), centrality := "not applicable", reference := "none" }

/-- how the I_AA predictions were obtained. -/
private def iaaMethod : String :=
  "JETSCAPE calculation (MATTER+LBT in a TRENTo+free-streaming+MUSIC medium, soft sector not hadronized); generator-level hadrons, hadron decays disabled; ratio of fitted baseline-subtracted per-trigger peak yields in Pb-Pb and pp with identical selections; magnitude as stated in the text from the calculated curve"

/-- how the R_AA predictions were obtained. -/
private def raaMethod : String :=
  "JETSCAPE calculation; cross-section-weighted ratio of Pb-Pb to pp prompt spectra per simulated hard scattering, no N_coll or T_AA factor; magnitude as stated in the text from the calculated curve"

/-- Hybrid near-side I_AA, lowest associated interval, highest D0 trigger interval. -/
def R9e5bd44db1485c18 : Record CorrelationIAAPrediction :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting,
        triggerPt := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        associatedPt := .lowestInterval, side := .nearSide, hadronization := .hybrid,
        partonicEvolution := .matterLbt, level := .approx 4.4,
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Colorless near-side I_AA, lowest associated interval, highest D0 trigger interval. -/
def R0f6f798f49e1ed93 : Record CorrelationIAAPrediction :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting,
        triggerPt := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        associatedPt := .lowestInterval, side := .nearSide, hadronization := .colorless,
        partonicEvolution := .matterLbt, level := .approx 1.8,
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Hybrid away-side I_AA, lowest associated interval, highest D0 trigger interval. -/
def R7b843d4e3cebebca : Record CorrelationIAAPrediction :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting,
        triggerPt := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        associatedPt := .lowestInterval, side := .awaySide, hadronization := .hybrid,
        partonicEvolution := .matterLbt, level := .approx 3.4,
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Colorless away-side I_AA, lowest associated interval, highest D0 trigger
    interval, stated in the summary as unity. -/
def R7c5e311dc2142c05 : Record CorrelationIAAPrediction :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting,
        triggerPt := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        associatedPt := .lowestInterval, side := .awaySide, hadronization := .colorless,
        partonicEvolution := .matterLbt, level := .approx unityRatio,
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Hybrid away-side I_AA at intermediate associated momentum, highest D0 trigger interval. -/
def R52e008350cd84b7b : Record CorrelationIAAPrediction :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting,
        triggerPt := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        associatedPt := .intermediate, side := .awaySide, hadronization := .hybrid,
        partonicEvolution := .matterLbt, level := .belowUnity,
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Colorless near-side I_AA in the lowest associated interval: larger for the
    two lower D0 trigger intervals than for the highest. -/
def R138d4d777cefd276 : Record IAATriggerOrdering :=
  { value :=
      { trigger := .promptD0, setting := pbPb502Setting, side := .nearSide,
        hadronization := .colorless, partonicEvolution := .matterLbt,
        associatedPt := .lowestInterval,
        largerFor := [{ isLowest := true, lowerGeVc := some 3, upperGeVc := some 5 },
                      { isLowest := false, lowerGeVc := some 5, upperGeVc := some 8 }],
        smallerFor := { isLowest := false, lowerGeVc := some 8, upperGeVc := some 50 },
        method := iaaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- D0–hadron correlation distributions in pp: the near side depends more on
    the hadronization prescription than the away side. -/
def Rec919ff8007fcc6c : Record HadronizationSensitivityBySide :=
  { value :=
      { trigger := .promptD0, setting := pp13Setting,
        observable := "baseline-subtracted per-trigger D0-hadron azimuthal-correlation distributions",
        prescriptions := [.colored, .colorless, .hybrid],
        moreSensitive := .nearSide, lessSensitive := .awaySide,
        method := "JETSCAPE calculations with MATTER vacuum shower, generator-level hadrons; comparison of prescriptions stated in the text",
        origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Lambda_c+–hadron correlation distributions in pp: differences among
    prescriptions more visible on the near side than on the away side. -/
def Rcf156d4f7177c957 : Record HadronizationSensitivityBySide :=
  { value :=
      { trigger := .promptLambdaC, setting := pp13Setting,
        observable := "three selected baseline-subtracted per-trigger Lambda_c+-hadron azimuthal-correlation distributions",
        prescriptions := [.colored, .colorless, .hybrid],
        moreSensitive := .nearSide, lessSensitive := .awaySide,
        method := "JETSCAPE calculations with MATTER vacuum shower, generator-level hadrons; comparison of prescriptions stated in the text",
        origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- D0–hadron near-side associated yields in pp: colorless describes the measured yields better. -/
def R5f8d1b2a9aa6727c : Record BetterDescribingPrescription :=
  { value :=
      { trigger := .promptD0, setting := pp13Setting, side := .nearSide,
        observable := .associatedYield, prescription := .colorless,
        qualifier := "generally; particularly for associated particles above 1 GeV/c",
        comparedWith := "ALICE D-meson-hadron correlation measurement (cited)",
        method := "JETSCAPE calculations fitted with the ALICE functional form; comparison stated in the text",
        origin := "this paper (JETSCAPE calculation compared with cited ALICE data)" },
    intake := arXiv_2612_05314_intake }

/-- D0–hadron near-side peak widths in pp: colored describes the measured widths better. -/
def Rd92eb27926289987 : Record BetterDescribingPrescription :=
  { value :=
      { trigger := .promptD0, setting := pp13Setting, side := .nearSide,
        observable := .peakWidth, prescription := .colored,
        qualifier := "generally",
        comparedWith := "ALICE D-meson-hadron correlation measurement (cited)",
        method := "JETSCAPE calculations fitted with the ALICE functional form; comparison stated in the text",
        origin := "this paper (JETSCAPE calculation compared with cited ALICE data)" },
    intake := arXiv_2612_05314_intake }

/-- Measured Lambda_c+-to-D-meson near-side yield ratio in the lowest trigger interval. -/
def R26abc0e995aafbe5 : Record BaryonToMesonNearSideYieldRatio :=
  { value :=
      { setting := pp13Setting, triggerPt := { isLowest := true, lowerGeVc := none, upperGeVc := none },
        associatedSelection := "inclusive and low associated-momentum selections",
        mesonReference := "average over D-meson species",
        measured := true, prescriptions := [],
        level := .approxRange spelledTwo spelledThree,
        method := "measured by ALICE; as stated in this paper's text",
        origin := "ALICE Lambda_c+-hadron correlation measurement cited by this paper" },
    intake := arXiv_2612_05314_intake }

/-- Predicted Lambda_c+-to-D0 near-side yield ratio in the lowest trigger interval, all three prescriptions. -/
def R40d634f082a2d3d7 : Record BaryonToMesonNearSideYieldRatio :=
  { value :=
      { setting := pp13Setting, triggerPt := { isLowest := true, lowerGeVc := none, upperGeVc := none },
        associatedSelection := "inclusive and low associated-momentum selections",
        mesonReference := "prompt D0 mesons alone",
        measured := false, prescriptions := [.colored, .colorless, .hybrid],
        level := .belowUnity,
        method := "JETSCAPE calculations; ratio of fitted near-side yields with matched selections; as stated in the text",
        origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Prompt Lambda_c+/D0 ratio in pp compared with ALICE. -/
def Rcb79617f6a81556d : Record ModelMeasurementComparison :=
  { value :=
      { observable := "prompt Lambda_c+/D0 production ratio versus pT",
        setting := pp502Setting, prescriptions := [.colorless, .hybrid],
        outcome := .underestimates, coverage := "not stated",
        measurement := "ALICE measurement (cited)",
        method := "JETSCAPE calculations compared with ALICE data; deficit and non-reproduced magnitude stated in the text",
        origin := "this paper (JETSCAPE calculation compared with cited ALICE data)" },
    intake := arXiv_2612_05314_intake }

/-- Prompt Lambda_c+/D0 ratio in central Pb–Pb compared with ALICE. -/
def R4ab5e8478c26a70b : Record ModelMeasurementComparison :=
  { value :=
      { observable := "prompt Lambda_c+/D0 production ratio versus pT",
        setting := pbPb502Setting, prescriptions := [.colorless, .hybrid],
        outcome := .underestimates, coverage := "over most of the available range",
        measurement := "ALICE measurement (cited)",
        method := "JETSCAPE calculations compared with ALICE data; outcome stated in the text",
        origin := "this paper (JETSCAPE calculation compared with cited ALICE data)" },
    intake := arXiv_2612_05314_intake }

/-- Hybrid prompt D0 R_AA at high pT. -/
def Re1deee445f0b0741 : Record CharmHadronRAAPrediction :=
  { value :=
      { hadron := .promptD0, setting := pbPb502Setting, pt := .aboveGeVc 10,
        hadronization := .hybrid, partonicEvolution := .matterLbt, level := .approx 0.13,
        method := raaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Colorless prompt D0 R_AA at high pT. -/
def R58061d572d0c6eb2 : Record CharmHadronRAAPrediction :=
  { value :=
      { hadron := .promptD0, setting := pbPb502Setting, pt := .aboveGeVc 10,
        hadronization := .colorless, partonicEvolution := .matterLbt, level := .approx 0.29,
        method := raaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Colorless prompt Lambda_c+ R_AA at low pT. -/
def R51b67f633de8b25a : Record CharmHadronRAAPrediction :=
  { value :=
      { hadron := .promptLambdaC, setting := pbPb502Setting, pt := .lowPt,
        hadronization := .colorless, partonicEvolution := .matterLbt, level := .approxRange 0.6 0.7,
        method := raaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Hybrid prompt Lambda_c+ R_AA at low pT. -/
def R28ad9451d5ceae78 : Record CharmHadronRAAPrediction :=
  { value :=
      { hadron := .promptLambdaC, setting := pbPb502Setting, pt := .lowPt,
        hadronization := .hybrid, partonicEvolution := .matterLbt, level := .aboveUnity,
        method := raaMethod, origin := "this paper (JETSCAPE calculation)" },
    intake := arXiv_2612_05314_intake }

/-- Claim 1: The predicted $I_{\mathrm{AA}}$ depends strongly on trigger momentum, associated-particle momentum, and hadronization.

    Read as three stated differences of the predicted D0–hadron I_AA:
    hadronization (highest trigger interval, near side, lowest associated
    interval: hybrid about 4.4 clearly above colorless about 1.8); associated
    momentum (hybrid away side, highest trigger interval: about 3.4 in the
    lowest interval, clearly above the "below unity" at intermediate momentum);
    trigger momentum (colorless near side, lowest associated interval: larger
    for the two lower trigger intervals than for the highest).
    not stated: strongly: the paper calls the dependence "substantial" but gives no threshold for a dependence to count as strong; only that the stated values differ is proved. -/
theorem arXiv_2612_05314_claim_1 :
    R9e5bd44db1485c18.value.triggerPt = R0f6f798f49e1ed93.value.triggerPt ∧
    R9e5bd44db1485c18.value.associatedPt = R0f6f798f49e1ed93.value.associatedPt ∧
    R9e5bd44db1485c18.value.side = R0f6f798f49e1ed93.value.side ∧
    R9e5bd44db1485c18.value.hadronization = .hybrid ∧
    R0f6f798f49e1ed93.value.hadronization = .colorless ∧
    R9e5bd44db1485c18.value.level.clearlyAbove R0f6f798f49e1ed93.value.level = true ∧
    R7b843d4e3cebebca.value.triggerPt = R52e008350cd84b7b.value.triggerPt ∧
    R7b843d4e3cebebca.value.side = R52e008350cd84b7b.value.side ∧
    R7b843d4e3cebebca.value.hadronization = R52e008350cd84b7b.value.hadronization ∧
    R7b843d4e3cebebca.value.associatedPt = .lowestInterval ∧
    R52e008350cd84b7b.value.associatedPt = .intermediate ∧
    R7b843d4e3cebebca.value.level.clearlyAbove R52e008350cd84b7b.value.level = true ∧
    R138d4d777cefd276.value.largerFor ≠ [] ∧
    (∀ t ∈ R138d4d777cefd276.value.largerFor, t ≠ R138d4d777cefd276.value.smallerFor) := by
  decide +kernel

/-- Claim 2: For $D^0$ triggers with $8<p_{\mathrm{T}}^{D^0}<50$ GeV/c, hybrid hadronization predicts more than twice the near-side and more than three times the away-side $I_{\mathrm{AA}}$ values obtained with colorless hadronization in the lowest associated-particle momentum interval.

    Over the printed approximate values: near side 4.4 > 2 × 1.8; away side
    3.4 > 3 × unity, taking the colorless away-side value as the "unity" the
    summary states for the lowest associated interval. -/
theorem arXiv_2612_05314_claim_2 :
    R9e5bd44db1485c18.value.trigger = .promptD0 ∧
    R9e5bd44db1485c18.value.triggerPt.lowerGeVc = some 8 ∧
    R9e5bd44db1485c18.value.triggerPt.upperGeVc = some 50 ∧
    R0f6f798f49e1ed93.value.triggerPt = R9e5bd44db1485c18.value.triggerPt ∧
    R7b843d4e3cebebca.value.triggerPt = R9e5bd44db1485c18.value.triggerPt ∧
    R7c5e311dc2142c05.value.triggerPt = R9e5bd44db1485c18.value.triggerPt ∧
    R9e5bd44db1485c18.value.associatedPt = .lowestInterval ∧
    R0f6f798f49e1ed93.value.associatedPt = .lowestInterval ∧
    R7b843d4e3cebebca.value.associatedPt = .lowestInterval ∧
    R7c5e311dc2142c05.value.associatedPt = .lowestInterval ∧
    R9e5bd44db1485c18.value.side = .nearSide ∧ R0f6f798f49e1ed93.value.side = .nearSide ∧
    R7b843d4e3cebebca.value.side = .awaySide ∧ R7c5e311dc2142c05.value.side = .awaySide ∧
    R9e5bd44db1485c18.value.hadronization = .hybrid ∧
    R0f6f798f49e1ed93.value.hadronization = .colorless ∧
    R7b843d4e3cebebca.value.hadronization = .hybrid ∧
    R7c5e311dc2142c05.value.hadronization = .colorless ∧
    StatedMagnitude.exceedsMultiple 2 R9e5bd44db1485c18.value.level R0f6f798f49e1ed93.value.level = true ∧
    StatedMagnitude.exceedsMultiple 3 R7b843d4e3cebebca.value.level R7c5e311dc2142c05.value.level = true := by
  decide +kernel

/-- Claim 3: In pp collisions, near-side correlations exhibit greater sensitivity to hadronization than away-side correlations, with yields and widths providing complementary constraints on string construction.

    Proved: for D0 and Lambda_c+ triggers in pp the near side is stated to
    depend more on the prescription than the away side; the near-side D0
    yields are better described by colorless and the near-side D0 widths by
    colored hadronization, two prescriptions that both use Lund string
    fragmentation and differ in whether strings keep the shower color
    connections.
    not stated: complementary constraints on string construction: the paper gives no test for constraints being complementary; only that yields and widths favor prescriptions differing in string construction is proved. -/
theorem arXiv_2612_05314_claim_3 :
    Rec919ff8007fcc6c.value.setting.system = .pp ∧
    Rec919ff8007fcc6c.value.trigger = .promptD0 ∧
    Rec919ff8007fcc6c.value.moreSensitive = .nearSide ∧
    Rec919ff8007fcc6c.value.lessSensitive = .awaySide ∧
    Rcf156d4f7177c957.value.setting.system = .pp ∧
    Rcf156d4f7177c957.value.trigger = .promptLambdaC ∧
    Rcf156d4f7177c957.value.moreSensitive = .nearSide ∧
    Rcf156d4f7177c957.value.lessSensitive = .awaySide ∧
    R5f8d1b2a9aa6727c.value.side = .nearSide ∧
    R5f8d1b2a9aa6727c.value.observable = .associatedYield ∧
    Rd92eb27926289987.value.side = .nearSide ∧
    Rd92eb27926289987.value.observable = .peakWidth ∧
    R5f8d1b2a9aa6727c.value.prescription ≠ Rd92eb27926289987.value.prescription ∧
    R5f8d1b2a9aa6727c.value.prescription.lundStringFragmentation = some true ∧
    Rd92eb27926289987.value.prescription.lundStringFragmentation = some true ∧
    R5f8d1b2a9aa6727c.value.prescription.retainsShowerColorConnections ≠
      Rd92eb27926289987.value.prescription.retainsShowerColorConnections := by
  decide +kernel

/-- Claim 4: None of the prescriptions reproduces the enhanced soft-particle yields measured for low-momentum charm-baryon triggers relative to charm-meson triggers.

    In the lowest trigger interval, for the inclusive and low associated-momentum
    selections, the measured baryon-to-meson near-side yield ratio (about two to
    three) is clearly above unity, while the ratio predicted by each of the
    three prescriptions is stated below unity, hence clearly below the
    measurement. The measured reference is an average over D-meson species, the
    predicted one D0 alone. -/
theorem arXiv_2612_05314_claim_4 :
    R26abc0e995aafbe5.value.measured = true ∧
    R40d634f082a2d3d7.value.measured = false ∧
    R40d634f082a2d3d7.value.prescriptions = [.colored, .colorless, .hybrid] ∧
    R26abc0e995aafbe5.value.triggerPt = R40d634f082a2d3d7.value.triggerPt ∧
    R26abc0e995aafbe5.value.triggerPt.isLowest = true ∧
    R26abc0e995aafbe5.value.level.clearlyAboveUnity = true ∧
    R26abc0e995aafbe5.value.level.clearlyAbove R40d634f082a2d3d7.value.level = true := by
  decide +kernel

/-- Claim 5: The calculated $Λ_c^+/D^0$ production ratios underestimate the measurements in both pp and Pb--Pb collisions at 5.02 TeV

    Both calculated ratios (colorless and hybrid) are stated to underestimate
    the ALICE ratio in pp and in central Pb–Pb at 5.02 TeV; in Pb–Pb the
    statement is made over most of the available range. -/
theorem arXiv_2612_05314_claim_5 :
    Rcb79617f6a81556d.value.setting.system = .pp ∧
    Rcb79617f6a81556d.value.setting.sqrtSTeV = 5.02 ∧
    Rcb79617f6a81556d.value.prescriptions = [.colorless, .hybrid] ∧
    Rcb79617f6a81556d.value.outcome = .underestimates ∧
    R4ab5e8478c26a70b.value.setting.system = .pbPb ∧
    R4ab5e8478c26a70b.value.setting.sqrtSTeV = 5.02 ∧
    R4ab5e8478c26a70b.value.prescriptions = [.colorless, .hybrid] ∧
    R4ab5e8478c26a70b.value.outcome = .underestimates := by
  decide +kernel

/-- Claim 6: the nuclear modification factors ($R_{\mathrm{AA}}$) differ substantially between hadronization prescriptions despite identical partonic energy-loss modeling

    With the same MATTER+LBT evolution: the D0 R_AA above 10 GeV/c is about
    0.13 for hybrid, clearly below about 0.29 for colorless; the Lambda_c+ R_AA
    at low pT exceeds unity for hybrid, clearly above about 0.6–0.7 for colorless.
    not stated: substantially: the paper gives no threshold for a difference to count as substantial; only that the stated values differ is proved. -/
theorem arXiv_2612_05314_claim_6 :
    Re1deee445f0b0741.value.hadron = .promptD0 ∧
    R58061d572d0c6eb2.value.hadron = .promptD0 ∧
    Re1deee445f0b0741.value.pt = R58061d572d0c6eb2.value.pt ∧
    Re1deee445f0b0741.value.hadronization = .hybrid ∧
    R58061d572d0c6eb2.value.hadronization = .colorless ∧
    Re1deee445f0b0741.value.partonicEvolution = R58061d572d0c6eb2.value.partonicEvolution ∧
    R58061d572d0c6eb2.value.level.clearlyAbove Re1deee445f0b0741.value.level = true ∧
    R51b67f633de8b25a.value.hadron = .promptLambdaC ∧
    R28ad9451d5ceae78.value.hadron = .promptLambdaC ∧
    R51b67f633de8b25a.value.pt = R28ad9451d5ceae78.value.pt ∧
    R51b67f633de8b25a.value.hadronization = .colorless ∧
    R28ad9451d5ceae78.value.hadronization = .hybrid ∧
    R51b67f633de8b25a.value.partonicEvolution = R28ad9451d5ceae78.value.partonicEvolution ∧
    R28ad9451d5ceae78.value.level.clearlyAbove R51b67f633de8b25a.value.level = true := by
  decide +kernel

/-!
Claim 7: The momentum dependence of $I_{\mathrm{AA}}$ highlights its potential to probe the medium-induced redistribution of particles accompanying charm hadrons.
No theorem: an assessment of the observable's potential, with no test in the paper.

Claim 8: Its sensitivity to hadronization, particularly on the away side, reveals an additional source of model dependence in interpreting medium-induced modifications of heavy-flavor correlations.
No theorem: an interpretive statement; the paper gives no criterion for "particularly on the away side" or for revealing a source of model dependence.
-/

end Organum
