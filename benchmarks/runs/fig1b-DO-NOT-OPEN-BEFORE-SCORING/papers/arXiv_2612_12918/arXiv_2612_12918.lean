import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_12918_intake : Intake :=
  { source := "sha256:3cadbb059434965c934ea9a31ed2ac60ff4414190ca9ff00bb0b8a22baec3e32", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-! ## Words -/

/-- A reported mean with its standard error, both in the unit of the quantity.
    Unlike a bare number, it carries the statistical error the paper states,
    and the paper says that this error is a standard error. -/
structure MeanWithStdError where
  /-- the reported mean -/
  mean : Rat
  /-- the reported standard error of the mean -/
  stdError : Rat

/-- A value stated as `value ± plusMinus` where the paper does not say what kind
    of uncertainty the `±` is. Differs from `MeanWithStdError`, whose error is
    stated to be a standard error. -/
structure ValuePlusMinus where
  /-- the central value as stated -/
  value : Rat
  /-- the stated half-width; its kind is not given -/
  plusMinus : Rat

/-- A closed range `low`–`high` that a paper states for a quantity, with its unit,
    what the range runs over, the conditions and where it comes from. -/
structure StatedRange where
  /-- what quantity the range is of -/
  quantity : String
  /-- lower end as stated -/
  low : Rat
  /-- upper end as stated -/
  high : Rat
  /-- unit of `low` and `high` -/
  unit : String
  /-- the cases the range spans -/
  rangesOver : String
  /-- conditions the range holds for -/
  conditions : String
  /-- this paper or a cited source -/
  provenance : String

/-- A ratio between two quantities as stated by a paper, possibly approximate.
    It records the ratio, not a use of it. -/
structure StatedRatio where
  /-- the quantity in the numerator -/
  numerator : String
  /-- the quantity in the denominator -/
  denominator : String
  /-- the ratio as stated -/
  ratio : Rat
  /-- whether the paper states it as approximate -/
  approximate : Bool
  /-- how the paper obtained or chose it -/
  basis : String
  /-- this paper or a cited source -/
  provenance : String

/-- One of the two equilibrium ribbon widths at which the paper's depinning model
    of a dissociated dislocation was run with SRO states. `narrow` is the width
    40a, with a random-alloy stacking-fault energy of 78 mJ per square metre.
    `wide` is 100a, with 31 mJ per square metre. Here a = 0.82 Å. -/
inductive DissociationWidthSetting where
  /-- equilibrium width 40a -/
  | narrow
  /-- equilibrium width 100a -/
  | wide

/-- The paired difference between an SRO state and the random alloy on the same
    disorder realizations, at one equilibrium width. -/
structure PairedWidthResult where
  /-- CRSS increase of the free pair over the random alloy, MPa -/
  crssIncreaseMPa : MeanWithStdError
  /-- change of the spacing-derived SFE after unloading from the threshold, mJ per
      square metre; `none` where only one realization stays pinned -/
  spacingSFEChange : Option MeanWithStdError
  /-- percentage of dislocations gliding back at zero applied stress -/
  backGlidePercent : Nat

/-- One row of a table of paired simulation differences between an SRO state and
    the random alloy in a mesoscale depinning model of a dissociated dislocation.
    `passage` is 1 for the first dislocation on the plane and 2 for the second.
    `frictionMPa` is the Fisher friction γ_D/b. `meanFieldShiftGeff` is the
    mean-field shift of the effective SFE, in mJ per square metre. -/
structure SROPairedDifferenceRow where
  /-- the SRO state as labelled in the table -/
  state : String
  /-- which dislocation on the plane -/
  passage : Nat
  /-- Fisher friction γ_D/b, MPa -/
  frictionMPa : Rat
  /-- mean-field shift ΔGeff, mJ per square metre -/
  meanFieldShiftGeff : Rat
  /-- result at equilibrium width 40a -/
  atNarrowWidth : PairedWidthResult
  /-- result at equilibrium width 100a -/
  atWideWidth : PairedWidthResult
  /-- misfit strength Δ0, in (C_s/a)^2 -/
  misfitStrength : Rat
  /-- line length in units of a -/
  lineLengthInA : Nat
  /-- number of disorder realizations -/
  realizations : Nat
  /-- how the numbers were obtained -/
  method : String
  /-- this paper or a cited source -/
  provenance : String

/-- the source of a set of mean SRO glide-plane energies for CrCoNi. -/
inductive SROEnergySource where
  /-- first-principles energies tabulated by Zhang et al. (2020), for the states of Ding et al. (2018) -/
  | firstPrinciplesCited
  /-- this paper's bond counting with the paramagnetic pair interactions of Woodgate et al. -/
  | pairModelParamagnetic
  /-- this paper's bond counting with the magnetically ordered pair interactions of Woodgate et al. -/
  | pairModelMagnetic

/-- The rise of the second dislocation's ribbon energy over the random alloy,
    ē1⁽²⁾ − γ0. It is either assumed as a factor times the first-passage SFE
    rise, or computed. -/
inductive SecondRibbonRise where
  /-- assumed: this factor times Δγ -/
  | assumedFactorOfFirstRise (factor : Rat)
  /-- computed value, mJ per square metre -/
  | computed (value : Rat)

/-- The mean glide-plane energies of one SRO state of CrCoNi, as tabulated. All
    values are in mJ per square metre unless stated. They are the SFE rise Δγ,
    the DAPB energies of the first and second dislocation, the ratio
    r = Δγ/γ_D⁽¹⁾, the mean-field shift of the first dislocation's effective SFE,
    and its friction in MPa. -/
structure SROStateEnergies where
  /-- where the energies come from -/
  source : SROEnergySource
  /-- the state label -/
  state : String
  /-- Monte Carlo temperature in K, when stated -/
  monteCarloTemperatureK : Option Nat
  /-- first-shell Cr–Cr Warren–Cowley parameter, when stated -/
  warrenCowleyCrCrFirstShell : Option Rat
  /-- Δγ -/
  sfeRise : Rat
  /-- γ_D⁽¹⁾ -/
  dapbFirst : Rat
  /-- γ_D⁽²⁾ -/
  dapbSecond : Rat
  /-- ē1⁽²⁾ − γ0 -/
  secondRibbonRise : SecondRibbonRise
  /-- r -/
  riseToDapbRatio : Rat
  /-- ΔGeff⁽¹⁾ -/
  shiftGeffFirst : Rat
  /-- γ_D⁽¹⁾/b in MPa -/
  frictionFirstMPa : Rat
  /-- approximate standard error of the energies, when stated -/
  standardErrorAbout : Option Rat
  /-- this paper or a cited source -/
  provenance : String

/-- An observation that, after the friction is subtracted, simulated strengths
    collapse onto one curve against a variable. -/
structure StrengthCollapseObservation where
  /-- what is plotted against what -/
  plotted : String
  /-- which simulation points are included -/
  pointsIncluded : String
  /-- the largest distance of the points from the one curve, MPa -/
  maxDistanceFromOneCurveMPa : Rat
  /-- whether that distance is stated as approximate -/
  distanceIsApproximate : Bool
  /-- whether there is one curve per misfit strength -/
  perMisfitStrength : Bool
  /-- this paper or a cited source -/
  provenance : String

/-- how a simulated CRSS increase over the random alloy compares with the Fisher friction γ_D/b of the same state. -/
inductive GainVersusFriction where
  /-- the increase equals the friction exactly -/
  | exactlyFriction
  /-- the increase is below the friction -/
  | belowFriction
  deriving DecidableEq

/-- an observation of how the CRSS gain of one dislocation configuration compares with its friction. -/
structure FrictionGainObservation where
  /-- the dislocation configuration -/
  configuration : String
  /-- the comparison -/
  gain : GainVersusFriction
  /-- this paper or a cited source -/
  provenance : String

/-- A count of how many compared points agree within a tight tolerance, together
    with a tolerance that all of them meet. -/
structure ToleranceAgreement where
  /-- what is compared with what -/
  compared : String
  /-- smallest shift compared -/
  shiftLow : Rat
  /-- largest shift compared -/
  shiftHigh : Rat
  /-- unit of shifts and tolerances -/
  unit : String
  /-- the tight tolerance -/
  tightTolerance : Rat
  /-- the number of points within the tight tolerance -/
  pointsWithinTight : Nat
  /-- the number of points compared -/
  totalPoints : Nat
  /-- the tolerance that every point meets -/
  toleranceForAll : Rat
  /-- conditions -/
  conditions : String
  /-- this paper or a cited source -/
  provenance : String

/-- the ratio of the spacing-derived SFE to the random-alloy SFE, at the two equilibrium widths. -/
structure SpacingRatioPair where
  /-- at width 40a -/
  atNarrowWidth : Rat
  /-- at width 40a's counterpart 100a -/
  atWideWidth : Rat

/-- The ratio of the spacing-derived SFE to the random-alloy SFE γ0 for unloaded
    random-alloy dislocations, under several pinning strengths. -/
structure UnloadedSpacingBias where
  /-- the simulated state -/
  state : String
  /-- how the dislocations came to rest -/
  protocol : String
  /-- the weaker misfit strength Δ0 -/
  weakerMisfitStrength : Rat
  /-- the stronger misfit strength Δ0 -/
  strongerMisfitStrength : Rat
  /-- weaker misfit, fault fluctuations at the default (CrCoNi) strength of all runs -/
  weakerMisfitDefaultFaultFluctuations : SpacingRatioPair
  /-- weaker misfit, fault fluctuations switched off -/
  weakerMisfitNoFaultFluctuations : SpacingRatioPair
  /-- weaker misfit, fault fluctuations doubled -/
  weakerMisfitDoubledFaultFluctuations : SpacingRatioPair
  /-- stronger misfit; the passage does not restate the fault-fluctuation level -/
  strongerMisfit : SpacingRatioPair
  /-- this paper or a cited source -/
  provenance : String

/-- the outcome of releasing straight partials at zero applied stress from a given starting width. -/
structure ReleaseOutcome where
  /-- the starting width in units of the equilibrium width -/
  startWidthOverEquilibrium : Rat
  /-- the spacing-derived SFE at rest, mJ per square metre -/
  spacingSFEAtRest : Rat

/-- The spacing-derived SFE at rest after releasing straight partials at zero
    applied stress from two starting widths. -/
structure ReleaseAtZeroStress where
  /-- the simulated state -/
  state : String
  /-- misfit strength Δ0 -/
  misfitStrength : Rat
  /-- equilibrium width setting -/
  width : DissociationWidthSetting
  /-- random-alloy SFE γ0 at this width, mJ per square metre -/
  randomAlloySFE : Rat
  /-- started at the narrower width -/
  fromNarrowStart : ReleaseOutcome
  /-- started at the wider width -/
  fromWideStart : ReleaseOutcome
  /-- this paper or a cited source -/
  provenance : String

/-- reported effect of aging on CrCoNi: the rise of the spacing-derived SFE and of the strength. -/
structure AgedCrCoNiObservation where
  /-- the material -/
  material : String
  /-- the rise of the spacing-derived SFE in TEM, mJ per square metre -/
  spacingSFEIncrease : ValuePlusMinus
  /-- the approximate yield-strength increase, MPa -/
  yieldStrengthIncreaseAboutMPa : Rat
  /-- the approximate CRSS increase, MPa -/
  crssIncreaseAboutMPa : Rat
  /-- the Taylor factor used for the conversion -/
  taylorFactor : Rat
  /-- where each number comes from -/
  provenance : String

/-- a predicted drop of the misfit contribution to the CRSS caused by SRO. -/
structure PredictedMisfitStrengtheningLoss where
  /-- the alloy and its state -/
  system : String
  /-- the Monte Carlo temperature of the SRO state, K -/
  monteCarloTemperatureK : Nat
  /-- the predicted CRSS loss, MPa -/
  crssLossMPa : Rat
  /-- the temperature the CRSS refers to -/
  crssTemperature : String
  /-- this paper or a cited source -/
  provenance : String

/-- the length of the full Burgers vector used for a material. -/
structure BurgersVectorLength where
  /-- the material -/
  material : String
  /-- the length, Å -/
  lengthAngstrom : Rat
  /-- this paper or a cited source -/
  provenance : String

/-- how the paired-difference table was obtained. -/
private def pairedTableMethod : String :=
  "athermal CRSS of the free pair from binary search on the applied stress, minus that of the random alloy on the same realizations; change of the spacing-derived SFE after unloading the pinned critical configuration to zero applied stress, relative to the random alloy; mean and standard error over realizations"

/-! ## Records: paired differences from the random alloy -/

/-- Paired differences from the random alloy: pair model at 1500 K, first dislocation. -/
def R0e0f65c009e68038 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "pair 1500 K", passage := 1, frictionMPa := 22.2, meanFieldShiftGeff := 2.1,
        atNarrowWidth := ⟨⟨20.3, 1.0⟩, some ⟨2.2, 0.5⟩, 0⟩,
        atWideWidth := ⟨⟨19.4, 1.2⟩, some ⟨2.3, 0.3⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: pair model at 1500 K, second dislocation. -/
def Rb34e9b5ceb8f9b32 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "pair 1500 K", passage := 2, frictionMPa := 2.8, meanFieldShiftGeff := 2.1,
        atNarrowWidth := ⟨⟨0.0, 1.0⟩, some ⟨2.3, 0.6⟩, 0⟩,
        atWideWidth := ⟨⟨-0.8, 1.0⟩, some ⟨1.3, 0.4⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: pair model at 700 K, first dislocation. -/
def Rc0ba903ac947e68d : Record SROPairedDifferenceRow :=
  { value :=
      { state := "pair 700 K", passage := 1, frictionMPa := 46.7, meanFieldShiftGeff := 1.4,
        atNarrowWidth := ⟨⟨45.3, 0.8⟩, some ⟨1.8, 0.4⟩, 0⟩,
        atWideWidth := ⟨⟨45.0, 0.9⟩, some ⟨1.2, 0.3⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: pair model at 700 K, second dislocation. -/
def R03947216f1b58fe3 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "pair 700 K", passage := 2, frictionMPa := 10.3, meanFieldShiftGeff := 2.7,
        atNarrowWidth := ⟨⟨6.8, 1.2⟩, some ⟨2.2, 0.6⟩, 0⟩,
        atWideWidth := ⟨⟨5.7, 1.2⟩, some ⟨1.9, 0.4⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: first-principles state CH_1, first dislocation. -/
def R5daba27af98322c6 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "DFT CH_1", passage := 1, frictionMPa := 210.0, meanFieldShiftGeff := 2.0,
        atNarrowWidth := ⟨⟨208.1, 1.0⟩, some ⟨3.5, 0.6⟩, 0⟩,
        atWideWidth := ⟨⟨207.2, 1.2⟩, some ⟨2.6, 0.3⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: first-principles state CH_1, second dislocation. -/
def R9a02c5028a9eab68 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "DFT CH_1", passage := 2, frictionMPa := 47.5, meanFieldShiftGeff := 13.9,
        atNarrowWidth := ⟨⟨33.7, 1.8⟩, some ⟨14.8, 0.6⟩, 0⟩,
        atWideWidth := ⟨⟨33.9, 2.3⟩, some ⟨12.7, 0.5⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: first-principles state CH_F, first
    dislocation. At width 40a only one realization stays pinned, so there is no
    spacing value there. -/
def R6979f6730db0d0e6 : Record SROPairedDifferenceRow :=
  { value :=
      { state := "DFT CH_F", passage := 1, frictionMPa := 414.0, meanFieldShiftGeff := 20.2,
        atNarrowWidth := ⟨⟨400.2, 1.9⟩, none, 98⟩,
        atWideWidth := ⟨⟨393.6, 2.1⟩, some ⟨22.4, 0.6⟩, 6⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- Paired differences from the random alloy: first-principles state CH_F, second dislocation. -/
def Rbdbf8eef6e9632ff : Record SROPairedDifferenceRow :=
  { value :=
      { state := "DFT CH_F", passage := 2, frictionMPa := 91.5, meanFieldShiftGeff := 39.1,
        atNarrowWidth := ⟨⟨61.0, 2.0⟩, some ⟨40.3, 0.7⟩, 0⟩,
        atWideWidth := ⟨⟨50.5, 2.0⟩, some ⟨38.1, 0.6⟩, 0⟩,
        misfitStrength := 0.0025, lineLengthInA := 2048, realizations := 50,
        method := pairedTableMethod, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-! ## Records: SRO state energies of CrCoNi -/

/-- SRO state energies: first-principles state CH_1 (DAPB split of CH_F assumed). -/
def Rb8b512e6c6a81e78 : Record SROStateEnergies :=
  { value :=
      { source := .firstPrinciplesCited, state := "CH_1", monteCarloTemperatureK := none,
        warrenCowleyCrCrFirstShell := none, sfeRise := 28.5, dapbFirst := 53, dapbSecond := 12,
        secondRibbonRise := .assumedFactorOfFirstRise 0.7, riseToDapbRatio := 0.54,
        shiftGeffFirst := 2.0, frictionFirstMPa := 210, standardErrorAbout := none,
        provenance := "cited: SFE rise and DAPB energies from Zhang et al. for states of Ding et al.; the DAPB split of CH_F assumed for CH_1 and CH_2; r, shift and friction computed in this paper" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: first-principles state CH_2 (DAPB split of CH_F assumed). -/
def Rc07466cf95205bae : Record SROStateEnergies :=
  { value :=
      { source := .firstPrinciplesCited, state := "CH_2", monteCarloTemperatureK := none,
        warrenCowleyCrCrFirstShell := none, sfeRise := 55.7, dapbFirst := 92, dapbSecond := 21,
        secondRibbonRise := .assumedFactorOfFirstRise 0.7, riseToDapbRatio := 0.61,
        shiftGeffFirst := 9.7, frictionFirstMPa := 365, standardErrorAbout := none,
        provenance := "cited: SFE rise and DAPB energies from Zhang et al. for states of Ding et al.; the DAPB split of CH_F assumed for CH_1 and CH_2; r, shift and friction computed in this paper" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: first-principles state CH_F. -/
def R09328feee1538a88 : Record SROStateEnergies :=
  { value :=
      { source := .firstPrinciplesCited, state := "CH_F", monteCarloTemperatureK := none,
        warrenCowleyCrCrFirstShell := none, sfeRise := 72.4, dapbFirst := 104.5, dapbSecond := 23.1,
        secondRibbonRise := .assumedFactorOfFirstRise 0.7, riseToDapbRatio := 0.69,
        shiftGeffFirst := 20.2, frictionFirstMPa := 414, standardErrorAbout := none,
        provenance := "cited: SFE rise and DAPB energies from Zhang et al. for states of Ding et al.; r, shift and friction computed in this paper" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: pair model (paramagnetic interactions), Monte Carlo at 1500 K. -/
def R26ed1f573d46a047 : Record SROStateEnergies :=
  { value :=
      { source := .pairModelParamagnetic, state := "pair model, Monte Carlo at 1500 K",
        monteCarloTemperatureK := some 1500, warrenCowleyCrCrFirstShell := some 0.12,
        sfeRise := 4.9, dapbFirst := 5.6, dapbSecond := 0.7, secondRibbonRise := .computed 2.5,
        riseToDapbRatio := 0.88, shiftGeffFirst := 2.1, frictionFirstMPa := 22,
        standardErrorAbout := some 1,
        provenance := "this paper: bond counting with the pair interactions of Woodgate et al. on swap Monte Carlo configurations" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: pair model (paramagnetic interactions), Monte Carlo at 1000 K. -/
def Rca871f96932905ff : Record SROStateEnergies :=
  { value :=
      { source := .pairModelParamagnetic, state := "pair model, Monte Carlo at 1000 K",
        monteCarloTemperatureK := some 1000, warrenCowleyCrCrFirstShell := some 0.17,
        sfeRise := 4.2, dapbFirst := 8.7, dapbSecond := 2.8, secondRibbonRise := .computed 3.8,
        riseToDapbRatio := 0.48, shiftGeffFirst := -0.15, frictionFirstMPa := 34,
        standardErrorAbout := some 1,
        provenance := "this paper: bond counting with the pair interactions of Woodgate et al. on swap Monte Carlo configurations" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: pair model (paramagnetic interactions), Monte Carlo at 700 K. -/
def Rc6df5b8dbcfd8b11 : Record SROStateEnergies :=
  { value :=
      { source := .pairModelParamagnetic, state := "pair model, Monte Carlo at 700 K",
        monteCarloTemperatureK := some 700, warrenCowleyCrCrFirstShell := some 0.20,
        sfeRise := 7.3, dapbFirst := 11.8, dapbSecond := 2.6, secondRibbonRise := .computed 4.0,
        riseToDapbRatio := 0.62, shiftGeffFirst := 1.4, frictionFirstMPa := 47,
        standardErrorAbout := some 1,
        provenance := "this paper: bond counting with the pair interactions of Woodgate et al. on swap Monte Carlo configurations" },
    intake := arXiv_2612_12918_intake }

/-- SRO state energies: pair model (magnetically ordered interactions), Monte Carlo at 1000 K. -/
def R57b1e8427e4c8a63 : Record SROStateEnergies :=
  { value :=
      { source := .pairModelMagnetic, state := "pair model (magnetic set), Monte Carlo at 1000 K",
        monteCarloTemperatureK := some 1000, warrenCowleyCrCrFirstShell := some 0.11,
        sfeRise := 1.8, dapbFirst := 3.4, dapbSecond := 1.6, secondRibbonRise := .computed 1.0,
        riseToDapbRatio := 0.53, shiftGeffFirst := 0.1, frictionFirstMPa := 13,
        standardErrorAbout := some 1,
        provenance := "this paper: bond counting with the pair interactions of Woodgate et al. on swap Monte Carlo configurations" },
    intake := arXiv_2612_12918_intake }

/-! ## Records: other reported values -/

/-- The softening slope: how fast the simulated random-alloy CRSS falls as its SFE
    rises, over the range of effective SFE that the SRO states cover. -/
def R7a5cb75c6e097172 : Record StatedRange :=
  { value :=
      { quantity := "decrease of the athermal CRSS of the random alloy per unit rise of its stacking-fault energy (softening slope)",
        low := 0.6, high := 1.3, unit := "MPa per mJ per square metre",
        rangesOver := "the range of effective stacking-fault energy covered by the SRO states",
        conditions := "free-pair depinning model of this paper",
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The CRSS increase of the free pair for the first dislocation, as a percentage of the Fisher friction. -/
def R53112cc294496796 : Record StatedRange :=
  { value :=
      { quantity := "CRSS increase of the free pair over the random alloy, first dislocation on the plane",
        low := 81, high := 99, unit := "percent of the Fisher friction gamma_D/b",
        rangesOver := "all SRO states, both equilibrium widths and both misfit strengths",
        conditions := "free pair, first dislocation, athermal thresholds",
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The collapse of all simulated SRO strengths, minus their friction, onto one curve against the effective SFE. -/
def Ref56c0788a2b6a6f : Record StrengthCollapseObservation :=
  { value :=
      { plotted := "CRSS minus the Fisher friction against the effective stacking-fault energy",
        pointsIncluded := "all SRO states, first and second dislocations, both equilibrium widths and both misfit strengths",
        maxDistanceFromOneCurveMPa := 4, distanceIsApproximate := true, perMisfitStrength := true,
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The CRSS increase of the frozen pair over the random alloy, compared with the friction. -/
def R65102379b6735dc9 : Record FrictionGainObservation :=
  { value :=
      { configuration := "frozen pair (ribbon width held at its equilibrium value)",
        gain := .exactlyFriction, provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The agreement between the change of the spacing-derived SFE after unloading and the mean-field shift ΔGeff. -/
def R98acf85cd8cd28a8 : Record ToleranceAgreement :=
  { value :=
      { compared := "change of the spacing-derived SFE after unloading from the threshold, relative to the random alloy on the same realizations, against the mean-field shift of the effective SFE",
        shiftLow := 1.2, shiftHigh := 76, unit := "mJ per square metre",
        tightTolerance := 1.5, pointsWithinTight := 31, totalPoints := 35, toleranceForAll := 3.1,
        conditions := "dislocations unloaded from their depinning threshold to zero applied stress",
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The pinning bias of the spacing-derived SFE of unloaded random-alloy dislocations, as the ratio to γ0. -/
def R3f4f58c49e17c493 : Record UnloadedSpacingBias :=
  { value :=
      { state := "random alloy",
        protocol := "unloading from the depinning threshold to zero applied stress",
        weakerMisfitStrength := 0.0025, strongerMisfitStrength := 0.005,
        weakerMisfitDefaultFaultFluctuations := ⟨0.93, 0.90⟩,
        weakerMisfitNoFaultFluctuations := ⟨0.97, 0.96⟩,
        weakerMisfitDoubledFaultFluctuations := ⟨0.91, 0.85⟩,
        strongerMisfit := ⟨0.91, 0.87⟩,
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The spacing-derived SFE at rest after release of straight random-alloy partials at zero stress from two starting widths. -/
def R90a822e8be75a6a6 : Record ReleaseAtZeroStress :=
  { value :=
      { state := "random alloy", misfitStrength := 0.0025, width := .wide, randomAlloySFE := 31,
        fromNarrowStart := ⟨0.5, 54⟩, fromWideStart := ⟨2, 16⟩,
        provenance := "this paper, simulations" },
    intake := arXiv_2612_12918_intake }

/-- The range of r = Δγ/γ_D⁽¹⁾ over the SRO states of both sources. -/
def R50d0ca4bacefdfac : Record StatedRange :=
  { value :=
      { quantity := "ratio r of the rise of the ribbon energy to the first-passage DAPB energy",
        low := 0.5, high := 0.9, unit := "dimensionless",
        rangesOver := "all SRO states of the SRO-states table, first-principles and pair model",
        conditions := "mean glide-plane energies of CrCoNi",
        provenance := "this paper, from first-principles energies of Zhang et al. and its own pair model" },
    intake := arXiv_2612_12918_intake }

/-- The reported effect of aging on CrCoNi: the rise of the spacing-derived SFE and of the strength. -/
def R2fda57b8ce3eb4c6 : Record AgedCrCoNiObservation :=
  { value :=
      { material := "CrCoNi, aged against quenched",
        spacingSFEIncrease := ⟨15, 5⟩, yieldStrengthIncreaseAboutMPa := 50,
        crssIncreaseAboutMPa := 16, taylorFactor := 3.06,
        provenance := "cited: Zhang et al. (Nature) for the SFE and yield-strength rises; conversion to CRSS with the Taylor factor in this paper" },
    intake := arXiv_2612_12918_intake }

/-- The predicted SRO-induced loss of misfit strengthening in NiCoCr (Nag and Curtin). -/
def R6bd4bd2df0dc394a : Record PredictedMisfitStrengtheningLoss :=
  { value :=
      { system := "NiCoCr with SRO from Monte Carlo", monteCarloTemperatureK := 1000,
        crssLossMPa := 10, crssTemperature := "room temperature",
        provenance := "cited: Nag and Curtin (Acta Mater.)" },
    intake := arXiv_2612_12918_intake }

/-- The length of the full Burgers vector used for CrCoNi. -/
def Rb06639bd79b5f615 : Record BurgersVectorLength :=
  { value := { material := "CrCoNi", lengthAngstrom := 2.52, provenance := "this paper" },
    intake := arXiv_2612_12918_intake }

/-- The factor that this paper takes for the second dislocation's ribbon-energy rise relative to Δγ. -/
def Rfeff029839b57732 : Record StatedRatio :=
  { value :=
      { numerator := "ribbon-energy rise of the second dislocation over the random alloy",
        denominator := "SFE rise of the first dislocation",
        ratio := 0.7, approximate := false,
        basis := "taken as the mean ratio found in the pair model",
        provenance := "this paper" },
    intake := arXiv_2612_12918_intake }

/-- The approximate ratio of the second to the first dislocation's DAPB energy, as used in the aged-CrCoNi bound. -/
def R7889353568ccf010 : Record StatedRatio :=
  { value :=
      { numerator := "DAPB energy created by the second dislocation",
        denominator := "DAPB energy created by the first dislocation",
        ratio := 0.2, approximate := true,
        basis := "stated by this paper for the SRO energies considered",
        provenance := "this paper" },
    intake := arXiv_2612_12918_intake }

/-! ## Derived words -/

/-- the eight rows of the paired-difference table. -/
def pairedRowsSRO : List SROPairedDifferenceRow :=
  [R0e0f65c009e68038.value, Rb34e9b5ceb8f9b32.value, Rc0ba903ac947e68d.value,
   R03947216f1b58fe3.value, R5daba27af98322c6.value, R9a02c5028a9eab68.value,
   R6979f6730db0d0e6.value, Rbdbf8eef6e9632ff.value]

/-- the first-dislocation rows of the paired-difference table. -/
def pairedFirstRowsSRO : List SROPairedDifferenceRow :=
  [R0e0f65c009e68038.value, Rc0ba903ac947e68d.value,
   R5daba27af98322c6.value, R6979f6730db0d0e6.value]

/-- each state's first- and second-dislocation rows of the paired-difference table. -/
def pairedFirstSecondSRO : List (SROPairedDifferenceRow × SROPairedDifferenceRow) :=
  [(R0e0f65c009e68038.value, Rb34e9b5ceb8f9b32.value),
   (Rc0ba903ac947e68d.value, R03947216f1b58fe3.value),
   (R5daba27af98322c6.value, R9a02c5028a9eab68.value),
   (R6979f6730db0d0e6.value, Rbdbf8eef6e9632ff.value)]

/-- the seven SRO states of CrCoNi of the SRO-states table. -/
def sroStateRowsCrCoNi : List SROStateEnergies :=
  [Rb8b512e6c6a81e78.value, Rc07466cf95205bae.value, R09328feee1538a88.value,
   R26ed1f573d46a047.value, Rca871f96932905ff.value, Rc6df5b8dbcfd8b11.value,
   R57b1e8427e4c8a63.value]

/-- `gain`, as a whole percentage of `friction` rounded to the nearest percent, lies between `lo` and `hi` percent. -/
abbrev gainRoundsWithinPercent (gain friction lo hi : Rat) : Prop :=
  (lo - 1/2) * friction ≤ 100 * gain ∧ 100 * gain < (hi + 1/2) * friction

/-- the distance between two rational numbers. -/
def ratDistance (x y : Rat) : Rat := if x ≤ y then y - x else x - y

/-- An optional reported mean lies within `tol` of `target`. It holds vacuously
    when no value is reported. -/
def optionalMeanWithin (m : Option MeanWithStdError) (target tol : Rat) : Bool :=
  match m with
  | some v => decide (ratDistance v.mean target ≤ tol)
  | none => true

/-- both ratios of a pair are below one. -/
abbrev spacingRatiosBelowOne (p : SpacingRatioPair) : Prop :=
  p.atNarrowWidth < 1 ∧ p.atWideWidth < 1

/-- both ratios of `p` are below those of `q`, width by width. -/
abbrev spacingRatiosBelow (p q : SpacingRatioPair) : Prop :=
  p.atNarrowWidth < q.atNarrowWidth ∧ p.atWideWidth < q.atWideWidth

/-- The largest first-passage DAPB energy, in mJ per square metre, that a
    coupled-branch SRO state can have when its CRSS increase is at most
    `allowedMPa`. It follows from Δτc = γ_D/b − s·ΔGeff with ΔGeff = (r − 1/2)γ_D,
    taken at softening slope `slope` and ratio `rMax`. With b in Å, 10/b converts
    mJ per square metre to MPa. -/
def maxFirstDapbForAllowedGain (allowedMPa slope rMax bAngstrom : Rat) : Rat :=
  allowedMPa / (10 / bAngstrom - slope * (rMax - 1/2))

/-- The worst-case first-passage DAPB energy for aged CrCoNi, computed from the
    records. The allowed friction is the CRSS increase plus the predicted loss of
    misfit strengthening, the slope is the largest softening slope, r is at the
    top of its range, and b is the CrCoNi Burgers vector. -/
def agedCrCoNiMaxFirstDapb : Rat :=
  maxFirstDapbForAllowedGain
    (R2fda57b8ce3eb4c6.value.crssIncreaseAboutMPa + R6bd4bd2df0dc394a.value.crssLossMPa)
    R7a5cb75c6e097172.value.high R50d0ca4bacefdfac.value.high
    Rb06639bd79b5f615.value.lengthAngstrom

/-- the largest shift of the first dislocation's effective SFE, (r − 1/2)γ_D⁽¹⁾, for aged CrCoNi. -/
def agedCrCoNiFirstShiftBound : Rat :=
  (R50d0ca4bacefdfac.value.high - 1/2) * agedCrCoNiMaxFirstDapb

/-- The largest shift of the second dislocation's effective SFE for aged CrCoNi,
    (0.7r − 0.1)γ_D⁽¹⁾. It uses the recorded ribbon factor and DAPB ratio. -/
def agedCrCoNiSecondShiftBound : Rat :=
  (Rfeff029839b57732.value.ratio * R50d0ca4bacefdfac.value.high
    - R7889353568ccf010.value.ratio / 2) * agedCrCoNiMaxFirstDapb

/-! ## Claims -/

/-- Claim 2: The strength of any SRO state is then that of the random alloy at the effective stacking-fault energy plus the friction, as the simulations confirm.

    Proved part: the simulations' confirmation. After the friction is subtracted,
    all simulated points (every SRO state, both passages, both widths, both misfit
    strengths) lie within about 4 MPa of one curve at each misfit strength. The
    frozen pair gains exactly the friction. The identity itself (Eq. taumap) is a
    derivation from the model equations, not a recorded value.
    not stated: confirm: the paper gives no tolerance within which the collapse counts as confirming Eq. (taumap). -/
theorem arXiv_2612_12918_claim_2 :
    Ref56c0788a2b6a6f.value.maxDistanceFromOneCurveMPa ≤ 4 ∧
    Ref56c0788a2b6a6f.value.perMisfitStrength = true ∧
    R65102379b6735dc9.value.gain = GainVersusFriction.exactlyFriction := by
  decide +kernel

/-- Claim 4: Because a higher effective stacking-fault energy weakens pinning, the first dislocation on a plane gains only 81--99\% of the friction.

    The proof shows the following:
    - The softening slope is positive, so the random-alloy CRSS falls as its SFE rises.
    - The reported range of the first dislocation's gain is 81–99% of the friction.
    - Every tabulated first-dislocation row has a positive ΔGeff.
    - In every such row the gain is below the friction at both widths.
    - In every such row the gain, rounded to a whole percent of the friction, lies in 81–99%.

    The table covers only the weaker misfit strength. Read as exact bounds, CH_1
    at 40a gives 99.1%, so the table check uses the rounding reading. -/
theorem arXiv_2612_12918_claim_4 :
    0 < R7a5cb75c6e097172.value.low ∧
    R53112cc294496796.value.low = 81 ∧ R53112cc294496796.value.high = 99 ∧
    ∀ row ∈ pairedFirstRowsSRO,
      row.passage = 1 ∧ 0 < row.meanFieldShiftGeff ∧
      row.atNarrowWidth.crssIncreaseMPa.mean < row.frictionMPa ∧
      row.atWideWidth.crssIncreaseMPa.mean < row.frictionMPa ∧
      gainRoundsWithinPercent row.atNarrowWidth.crssIncreaseMPa.mean row.frictionMPa
        R53112cc294496796.value.low R53112cc294496796.value.high ∧
      gainRoundsWithinPercent row.atWideWidth.crssIncreaseMPa.mean row.frictionMPa
        R53112cc294496796.value.low R53112cc294496796.value.high := by
  decide +kernel

/-- Claim 5: The DAPB created by the second dislocation has a much lower energy, so the plane softens once it has been sheared.

    The proof shows two things. In every tabulated SRO state, the second
    dislocation's DAPB energy is lower than the first's. For every simulated
    state, at both widths, the second dislocation's CRSS increase over the random
    alloy is below the first's, so the sheared plane is softer.
    not stated: much: the paper describes the second DAPB as about a fifth of the first but gives no threshold for "much lower". -/
theorem arXiv_2612_12918_claim_5 :
    (∀ s ∈ sroStateRowsCrCoNi, s.dapbSecond < s.dapbFirst) ∧
    ∀ p ∈ pairedFirstSecondSRO,
      p.1.passage = 1 ∧ p.2.passage = 2 ∧
      p.2.atNarrowWidth.crssIncreaseMPa.mean < p.1.atNarrowWidth.crssIncreaseMPa.mean ∧
      p.2.atWideWidth.crssIncreaseMPa.mean < p.1.atWideWidth.crssIncreaseMPa.mean := by
  decide +kernel

/-- Claim 6: For dislocations unloaded from their depinning threshold, changes in the stacking-fault energy inferred from the partial spacing track changes in the effective stacking-fault energy.

    Proved part: the reported agreement. Over shifts of 1.2–76 mJ per square
    metre, 31 of 35 points agree within 1.5 and all within 3.1. Every tabulated
    spacing change (weaker misfit strength, both widths, both passages) lies
    within 3.1 mJ per square metre of its ΔGeff.
    not stated: track: the paper reports agreement figures against the equality line but no criterion for what counts as tracking. -/
theorem arXiv_2612_12918_claim_6 :
    R98acf85cd8cd28a8.value.pointsWithinTight = 31 ∧
    R98acf85cd8cd28a8.value.totalPoints = 35 ∧
    ∀ row ∈ pairedRowsSRO,
      optionalMeanWithin row.atNarrowWidth.spacingSFEChange row.meanFieldShiftGeff
        R98acf85cd8cd28a8.value.toleranceForAll = true ∧
      optionalMeanWithin row.atWideWidth.spacingSFEChange row.meanFieldShiftGeff
        R98acf85cd8cd28a8.value.toleranceForAll = true := by
  decide +kernel

/-- Claim 7: Absolute values, however, are biased by pinning and depend strongly on how the dislocation came to rest.

    The proof shows three things.
    - Bias: for unloaded random-alloy dislocations, the ratio of the
      spacing-derived SFE to γ0 is below one in every reported case.
    - The bias comes from pinning: it is larger at the stronger misfit strength,
      and larger with doubled than with default fault fluctuations, which in turn
      exceed the case without fluctuations.
    - History: partials released from two different starting widths come to rest
      at different spacing-derived SFEs, neither equal to γ0.
    not stated: strongly: the paper gives no measure of how large a history dependence counts as strong. -/
theorem arXiv_2612_12918_claim_7 :
    spacingRatiosBelowOne R3f4f58c49e17c493.value.weakerMisfitDefaultFaultFluctuations ∧
    spacingRatiosBelowOne R3f4f58c49e17c493.value.weakerMisfitNoFaultFluctuations ∧
    spacingRatiosBelowOne R3f4f58c49e17c493.value.weakerMisfitDoubledFaultFluctuations ∧
    spacingRatiosBelowOne R3f4f58c49e17c493.value.strongerMisfit ∧
    R3f4f58c49e17c493.value.weakerMisfitStrength < R3f4f58c49e17c493.value.strongerMisfitStrength ∧
    spacingRatiosBelow R3f4f58c49e17c493.value.strongerMisfit
      R3f4f58c49e17c493.value.weakerMisfitDefaultFaultFluctuations ∧
    spacingRatiosBelow R3f4f58c49e17c493.value.weakerMisfitDoubledFaultFluctuations
      R3f4f58c49e17c493.value.weakerMisfitDefaultFaultFluctuations ∧
    spacingRatiosBelow R3f4f58c49e17c493.value.weakerMisfitDefaultFaultFluctuations
      R3f4f58c49e17c493.value.weakerMisfitNoFaultFluctuations ∧
    R90a822e8be75a6a6.value.fromNarrowStart.spacingSFEAtRest ≠
      R90a822e8be75a6a6.value.fromWideStart.spacingSFEAtRest ∧
    R90a822e8be75a6a6.value.fromNarrowStart.spacingSFEAtRest ≠ R90a822e8be75a6a6.value.randomAlloySFE ∧
    R90a822e8be75a6a6.value.fromWideStart.spacingSFEAtRest ≠ R90a822e8be75a6a6.value.randomAlloySFE := by
  decide +kernel

/-- Claim 8: Within the present strengthening model, SRO states with the energetics considered here and with the measured strength increase of aged CrCoNi raise the spacing-derived stacking-fault energy by at most about 4~mJ/m$^2$, well below the reported 15~mJ/m$^2$.

    This holds on the coupled branch, taking the change of the spacing-derived SFE
    to equal ΔGeff (Eq. dtau). The proof shows four things.
    - Every tabulated SRO state has r at or below the top of the stated range.
    - The paper's worst-case bound uses the allowed friction (CRSS increase plus
      the predicted loss of misfit strengthening), the largest softening slope,
      the top of the r range and the CrCoNi Burgers vector. Under it, the first
      dislocation's shift is at most 4 mJ per square metre.
    - Under the same bound, the second dislocation's shift (0.7r − 0.1)γ_D⁽¹⁾ is
      at most 4 mJ per square metre.
    - Both shifts are below the reported 15 mJ per square metre.

    The worst case is at the largest r and the largest slope, since both raise the allowed γ_D⁽¹⁾ and the shift.
    not stated: well: the paper gives no margin for "well below". -/
theorem arXiv_2612_12918_claim_8 :
    (∀ s ∈ sroStateRowsCrCoNi, s.riseToDapbRatio ≤ R50d0ca4bacefdfac.value.high) ∧
    agedCrCoNiFirstShiftBound ≤ 4 ∧
    agedCrCoNiSecondShiftBound ≤ 4 ∧
    agedCrCoNiFirstShiftBound < R2fda57b8ce3eb4c6.value.spacingSFEIncrease.value ∧
    agedCrCoNiSecondShiftBound < R2fda57b8ce3eb4c6.value.spacingSFEIncrease.value := by
  decide +kernel

end Organum
