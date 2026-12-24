import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_39641_intake : Intake :=
  { source := "sha256:cfe5fd3416f960d076745f366700befb769255e1197776da05c569e654b98fa5", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-! ## Words -/

/-- what a stated `± w` around a value is, as the source says it. -/
inductive PlusMinusKind where
  /-- half-width of a 95% Student-t confidence interval across independent replicas or arrangements. -/
  | ci95StudentT
  /-- half-width of a 95% interval across replicas, its construction not further specified. -/
  | ci95
  /-- a jackknife standard error over runs. -/
  | jackknifeStdError
  /-- the source gives `±` without saying what it is. -/
  | unstated
  deriving DecidableEq

/-- a value stated as `center ± halfWidth`, in the unit named by the type that holds it. -/
structure SymmetricEstimate where
  /-- the stated central value. -/
  center : Rat
  /-- the stated half-width. -/
  halfWidth : Rat
  /-- what the half-width is. -/
  kind : PlusMinusKind

/-- the interval `center ± halfWidth` contains zero: the paper's reading of "consistent with zero". -/
abbrev SymmetricEstimate.containsZero (e : SymmetricEstimate) : Prop :=
  e.center - e.halfWidth ≤ 0 ∧ 0 ≤ e.center + e.halfWidth

/-- the significance level that matches the paper's 95% intervals ("at the 95% level"):
    a p-value below it is significant. -/
def significanceLevel95 : Rat := 1 - 95 / 100

/-- `x` rounds to `target` at resolution `step`: it lies in `[target - step/2, target + step/2)`. -/
abbrev RoundsTo (x target step : Rat) : Prop :=
  target - step / 2 ≤ x ∧ x < target + step / 2

/-- `x` is "tens" of its unit: at least ten and below one hundred. -/
abbrev InTheTens (x : Rat) : Prop := 10 ≤ x ∧ x < 100

/-- the fraction of a pristine wall's slip length that is lost on a wall whose slip length is `reduced`. -/
abbrev slipLossFraction (pristine reduced : Rat) : Rat := 1 - reduced / pristine

/-- the number of independent nonequilibrium molecular-dynamics runs in a simulation campaign. -/
structure CampaignRuns where
  /-- number of independent runs. -/
  runs : Nat

/-- total production time of a simulation campaign, in nanoseconds of simulated time. -/
structure CampaignProduction where
  /-- production time, ns. -/
  nanoseconds : Nat

/-- a permutation test of whether loop velocities measured at the phase offsets of a sweep are
    sinusoidally ordered: the measured values are reassigned to offsets at random and the fitted
    sinusoid amplitude, phase left free, is compared with the observed one. Devised after the data. -/
structure PhaseOrderingPermutationTest where
  /-- p-value over random shuffles. -/
  shuffledP : Rat
  /-- p-value enumerating every ordering. -/
  exhaustiveP : Rat
  /-- the number of orderings enumerated. -/
  orderings : Nat

/-- a null control of a phase-offset thermo-osmosis campaign in a patterned periodic channel. -/
inductive PhaseOffsetNullControl where
  /-- chemical and thermal patterns in phase (offset zero). -/
  | inPhase
  /-- patterns in antiphase (offset half a period). -/
  | antiphase
  /-- uniform hydroxyl coverage with the thermal pattern kept. -/
  | uniformCoverage
  /-- a single hot/cold pair (two-leg drive) against the multi-period chemical pattern. -/
  | singleHotColdPair
  /-- no wall-temperature modulation. -/
  | isothermal
  deriving DecidableEq

/-- loop velocity of the water at a null control: mean over replicas of the raw water
    centre-of-mass axial velocity, m/s, with its interval across replicas. -/
structure NullControlLoopVelocity where
  /-- which control. -/
  control : PhaseOffsetNullControl
  /-- number of independent replicas. -/
  replicas : Nat
  /-- production time per replica, ns. -/
  nsPerReplica : Nat
  /-- the loop velocity, m/s. -/
  velocity : SymmetricEstimate

/-- the structure-level reversal of one hydroxyl arrangement, identified by its build seed:
    raw centre-of-mass loop velocities (m/s) at offsets of a quarter and three quarters of a
    period, and the amplitude, half their difference (m/s); positive is flow in +x at the
    quarter-period offset. -/
structure ArrangementReversal where
  /-- the build seed recorded in the run manifest. -/
  buildSeed : Nat
  /-- maximum hydroxyl coverage of the cosine pattern (minimum is zero). -/
  coverageMax : Rat
  /-- loop velocity at the quarter-period offset, m/s. -/
  vQuarter : Rat
  /-- loop velocity at the three-quarter-period offset, m/s. -/
  vThreeQuarter : Rat
  /-- half the difference of the two, m/s. -/
  amplitude : Rat

/-- a summary of structure-level reversal amplitudes over hydroxyl arrangements: the mean
    amplitude (m/s) with its interval, and the p-value of the two-sided one-sample t-test. -/
structure ReversalSummary where
  /-- mean reversal amplitude, m/s. -/
  meanAmplitude : SymmetricEstimate
  /-- p-value of the two-sided one-sample t-test. -/
  tTestP : Rat

/-- the temperature field driving a linear-response loop-velocity model. -/
inductive ModelDrivingField where
  /-- the measured wall (thermostat zone) temperatures. -/
  | wallTemperature
  /-- the channel-averaged water temperature profile. -/
  | waterTemperature
  deriving DecidableEq

/-- how a loop-velocity model treats Navier slip at the patterned wall. -/
inductive ModelSlipTreatment where
  /-- the patterned wall's measured slip taken as uniform along the channel. -/
  | uniformMeasured
  /-- slip varying locally with coverage. -/
  | localByCoverage
  deriving DecidableEq

/-- a fit `v = k * v_model + c` of measured loop velocities at thermally driven state points to
    a linear-response model, with χ² from the per-run noise pooled over runs. Devised after the data. -/
structure RescalingFit where
  /-- the field driving the model. -/
  drivingField : ModelDrivingField
  /-- the model's slip treatment. -/
  slip : ModelSlipTreatment
  /-- number of state points fitted. -/
  statePoints : Nat
  /-- the scale factor `k` (dimensionless). -/
  scale : SymmetricEstimate
  /-- the offset `c`, m/s. -/
  offset : SymmetricEstimate
  /-- χ² of the fit. -/
  chiSq : Rat
  /-- degrees of freedom. -/
  dof : Nat
  /-- χ² probability. -/
  chiSqP : Rat

/-- the factor by which a fitted rescaling makes a channel's thermo-osmotic-coefficient
    modulation smaller than that of a model's linear coverage mapping. -/
structure ThermoOsmoticReduction where
  /-- the reduction factor. -/
  factor : SymmetricEstimate

/-- the variable a sweep of state points varies. -/
inductive SweepVariable where
  /-- the chemical-thermal phase offset. -/
  | phaseOffset
  /-- the number of chemical periods at fixed box length. -/
  | periodNumber
  /-- the imposed wall-temperature amplitude. -/
  | driveAmplitude
  /-- the maximum hydroxyl coverage. -/
  | coverage
  deriving DecidableEq

/-- the sweeps whose state points one fit reproduces. -/
structure FittedSweeps where
  /-- the sweeps. -/
  sweeps : List SweepVariable

/-- Navier slip length of water on a uniform wall from a parabola fit to the pooled,
    wall-relative velocity profiles of isothermal body-force runs, wall at the edge of the water
    density, nm. -/
structure ProfileSlipLength where
  /-- uniform hydroxyl coverage. -/
  coverage : Rat
  /-- slip length, nm. -/
  slipNm : SymmetricEstimate

/-- slip length of water on a uniform wall from its conductance relative to the 0.20-coverage
    wall by `K ∝ 1 + 3b/H` with that wall's slip taken as zero, nm. -/
structure ConductanceSlipLength where
  /-- realised uniform hydroxyl coverage. -/
  realisedCoverage : Rat
  /-- conductance relative to the 0.20-coverage wall. -/
  conductanceRatio : Rat
  /-- slip length, nm. -/
  slipNm : Rat

/-- the approximate range of hydroxyl coverage along the least-covered strip of a pattern,
    outside its strictly hydroxyl-free core, by counting hydroxyls per slice. -/
structure StripCoverageRange where
  /-- approximate lower end. -/
  lowApprox : Rat
  /-- approximate upper end. -/
  highApprox : Rat

/-- how a local slip map along a patterned wall is built from slips measured on uniform walls. -/
inductive LocalSlipMap where
  /-- a step at the realised per-slice coverage. -/
  | realisedPerSliceStep
  /-- linear between slices. -/
  | linearBetweenSlices
  /-- the smooth design profile. -/
  | smoothDesignProfile
  deriving DecidableEq

/-- the ratio V_K/V_M of the loop flow driven by the slip modulation to the thermo-osmotic flow,
    from the exact two-dimensional Stokes flow of the periodic patterned slit with measured local
    slip, pooled over arrangements, with its 95% bootstrap interval. Below -1 the pre-registered
    direction results, opposite to the observed one. -/
structure SlipToThermoOsmoticFlowRatio where
  /-- the local slip map used. -/
  slipMap : LocalSlipMap
  /-- the ratio. -/
  ratio : Rat
  /-- lower end of the 95% interval. -/
  intervalLow : Rat
  /-- upper end of the 95% interval. -/
  intervalHigh : Rat

/-- the depth ℓ of the interfacial enthalpy excess below which slip amplification `(1 + b/ℓ)` of
    the thermo-osmotic drive gives the observed direction in the exact patterned-channel flow with
    the measured intrinsic contrast, as a range in nm over that contrast's interval and the slip fall-off. -/
structure AmplificationThreshold where
  /-- lowest threshold, nm. -/
  lowNm : Rat
  /-- highest threshold, nm. -/
  highNm : Rat

/-- distance from the hydrodynamic wall to the centroid of the potential-energy excess over the
    near-pristine strips, nm: a central value and the range as the integration range is varied. -/
structure ExcessCentroidDepth where
  /-- central value, nm. -/
  centralNm : Rat
  /-- lower end of the range, nm. -/
  lowNm : Rat
  /-- upper end of the range, nm. -/
  highNm : Rat

/-- rise in χ² of the global rescaling test above its uniform-slip value when the proportional
    period law is replaced by the slip-amplified flow shapes at a depth ℓ, as a range over
    contrasts and slip fall-offs. Made after the data. -/
structure AmplifiedChiSqRise where
  /-- the depth ℓ, nm. -/
  ellNm : Rat
  /-- the uniform-slip χ². -/
  uniformChiSq : Rat
  /-- lowest rise. -/
  riseLow : Rat
  /-- highest rise. -/
  riseHigh : Rat
  /-- whether the compared fits have the same number of parameters. -/
  sameParameterCount : Bool

/-- a part of the chemistry-locked fourth-harmonic coefficient of the depth-weighted
    potential-energy excess of interfacial water. -/
inductive ExcessPart where
  /-- `∫ z ρ(z) [e(z) - e_b] dz`. -/
  | binding
  /-- `e_b ∫ z [ρ(z) - ρ_b] dz`. -/
  | density
  /-- their sum, the complete excess. -/
  | complete
  deriving DecidableEq

/-- chemistry-locked n = 4 coefficient of the depth-weighted potential-energy excess of water
    within 1.5 nm of the wall, z from the inner carbon plane, at an interaction cutoff, kcal/mol/Å. -/
structure ExcessCoefficient where
  /-- which part. -/
  part : ExcessPart
  /-- group interaction cutoff, Å. -/
  cutoffAngstrom : Rat
  /-- the coefficient, kcal/mol/Å. -/
  coefficient : SymmetricEstimate

/-- a window of the wall over which first-layer water is averaged. -/
inductive HydroxylWindow where
  /-- centred on the coverage maximum. -/
  | hydroxylRich
  /-- centred on the coverage minimum. -/
  | hydroxylPoor
  deriving DecidableEq

/-- how much more strongly a first-layer water molecule is bound than core water, kcal/mol. -/
structure FirstLayerExtraBinding where
  /-- the window. -/
  window : HydroxylWindow
  /-- extra binding, kcal/mol. -/
  extra : SymmetricEstimate

/-- chemistry-locked modulation of first-layer water density at the chemical period, percent of the mean. -/
structure FirstLayerDensityModulation where
  /-- the modulation, percent. -/
  percent : SymmetricEstimate

/-! ## Records -/

/-- the complete campaign of this paper, as independent runs. -/
def R1173b2e7f02c6711 : Record CampaignRuns :=
  { value := { runs := 172 }, intake := arXiv_2611_39641_intake }

/-- the complete campaign of this paper, as production time. -/
def R4187eecd8f39b574 : Record CampaignProduction :=
  { value := { nanoseconds := 3825 }, intake := arXiv_2611_39641_intake }

/-- the permutation test of the phase sweep's ordering. -/
def R354096d2d5c022c0 : Record PhaseOrderingPermutationTest :=
  { value := { shuffledP := 0.012, exhaustiveP := 0.011, orderings := 40320 },
    intake := arXiv_2611_39641_intake }

/-- the reversal over all fifteen arrangements. -/
def Rbb2048c23d62e876 : Record ReversalSummary :=
  { value := { meanAmplitude := { center := 0.028, halfWidth := 0.014, kind := .ci95StudentT },
               tTestP := 0.0010 },
    intake := arXiv_2611_39641_intake }

/-- null control at offset zero (in phase). -/
def R24e5ce52d1e01916 : Record NullControlLoopVelocity :=
  { value := { control := .inPhase, replicas := 5, nsPerReplica := 25,
               velocity := { center := -0.0097, halfWidth := 0.0243, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- null control at offset half a period (antiphase). -/
def Re20581b25e9d8d3c : Record NullControlLoopVelocity :=
  { value := { control := .antiphase, replicas := 5, nsPerReplica := 25,
               velocity := { center := 0.0015, halfWidth := 0.0362, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- null control with uniform coverage. -/
def R65e374598ca8fe98 : Record NullControlLoopVelocity :=
  { value := { control := .uniformCoverage, replicas := 5, nsPerReplica := 25,
               velocity := { center := 0.0115, halfWidth := 0.0339, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- null control with a single hot/cold pair (two-leg drive). -/
def Rd01b4098b3b4b558 : Record NullControlLoopVelocity :=
  { value := { control := .singleHotColdPair, replicas := 5, nsPerReplica := 25,
               velocity := { center := -0.0014, halfWidth := 0.0437, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- isothermal null control. -/
def R92885d306f54419b : Record NullControlLoopVelocity :=
  { value := { control := .isothermal, replicas := 5, nsPerReplica := 25,
               velocity := { center := 0.0116, halfWidth := 0.0490, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- reversal of the phase-sweep arrangement with the first build seed. -/
def Rd37005eda50b4b60 : Record ArrangementReversal :=
  { value := { buildSeed := 974000, coverageMax := 0.20, vQuarter := 0.0845, vThreeQuarter := -0.0810, amplitude := 0.0827 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a phase-sweep arrangement. -/
def Ra244761b252890bc : Record ArrangementReversal :=
  { value := { buildSeed := 974001, coverageMax := 0.20, vQuarter := -0.0183, vThreeQuarter := -0.0291, amplitude := 0.0054 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a phase-sweep arrangement. -/
def Ra63f3939765dd73e : Record ArrangementReversal :=
  { value := { buildSeed := 974002, coverageMax := 0.20, vQuarter := 0.0011, vThreeQuarter := -0.0204, amplitude := 0.0107 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a phase-sweep arrangement. -/
def Re46237941482f819 : Record ArrangementReversal :=
  { value := { buildSeed := 974003, coverageMax := 0.20, vQuarter := 0.0092, vThreeQuarter := -0.0254, amplitude := 0.0173 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a phase-sweep arrangement. -/
def R4971d6b579305c6a : Record ArrangementReversal :=
  { value := { buildSeed := 974004, coverageMax := 0.20, vQuarter := 0.0252, vThreeQuarter := -0.0385, amplitude := 0.0318 },
    intake := arXiv_2611_39641_intake }

/-- reversal of an added arrangement at the same coverage. -/
def R865c3ae75fc5012f : Record ArrangementReversal :=
  { value := { buildSeed := 974005, coverageMax := 0.20, vQuarter := 0.0357, vThreeQuarter := -0.0037, amplitude := 0.0197 },
    intake := arXiv_2611_39641_intake }

/-- reversal of an added arrangement at the same coverage. -/
def Raba0f07da254aabc : Record ArrangementReversal :=
  { value := { buildSeed := 974006, coverageMax := 0.20, vQuarter := 0.0238, vThreeQuarter := -0.0160, amplitude := 0.0199 },
    intake := arXiv_2611_39641_intake }

/-- reversal of an added arrangement at the same coverage. -/
def Rcf3d724091293f69 : Record ArrangementReversal :=
  { value := { buildSeed := 974007, coverageMax := 0.20, vQuarter := 0.0450, vThreeQuarter := -0.0473, amplitude := 0.0462 },
    intake := arXiv_2611_39641_intake }

/-- reversal of an added arrangement at the same coverage. -/
def R55a220a05790b292 : Record ArrangementReversal :=
  { value := { buildSeed := 974008, coverageMax := 0.20, vQuarter := -0.0352, vThreeQuarter := -0.0162, amplitude := -0.0095 },
    intake := arXiv_2611_39641_intake }

/-- reversal of an added arrangement at the same coverage. -/
def R1b7a9c8585fe26bf : Record ArrangementReversal :=
  { value := { buildSeed := 974009, coverageMax := 0.20, vQuarter := 0.0151, vThreeQuarter := 0.0352, amplitude := -0.0101 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a higher-coverage arrangement. -/
def Rfe31b25a92aa203e : Record ArrangementReversal :=
  { value := { buildSeed := 104000, coverageMax := 0.30, vQuarter := -0.0091, vThreeQuarter := -0.0608, amplitude := 0.0258 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a higher-coverage arrangement. -/
def R1a118f99e9e25e2a : Record ArrangementReversal :=
  { value := { buildSeed := 104001, coverageMax := 0.30, vQuarter := 0.0951, vThreeQuarter := -0.0420, amplitude := 0.0685 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a higher-coverage arrangement. -/
def R3ac0417195594526 : Record ArrangementReversal :=
  { value := { buildSeed := 104002, coverageMax := 0.30, vQuarter := 0.0239, vThreeQuarter := -0.0362, amplitude := 0.0301 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a higher-coverage arrangement. -/
def R4a253e0a6aa6a46b : Record ArrangementReversal :=
  { value := { buildSeed := 104003, coverageMax := 0.30, vQuarter := 0.0216, vThreeQuarter := -0.0317, amplitude := 0.0266 },
    intake := arXiv_2611_39641_intake }

/-- reversal of a higher-coverage arrangement. -/
def Rff24916c0dbb75f7 : Record ArrangementReversal :=
  { value := { buildSeed := 104004, coverageMax := 0.30, vQuarter := 0.0524, vThreeQuarter := -0.0536, amplitude := 0.0530 },
    intake := arXiv_2611_39641_intake }

/-- the fifteen independent hydroxyl arrangements of the structure-level reversal test. -/
def reversalArrangements : List (Record ArrangementReversal) :=
  [Rd37005eda50b4b60, Ra244761b252890bc, Ra63f3939765dd73e, Re46237941482f819, R4971d6b579305c6a,
   R865c3ae75fc5012f, Raba0f07da254aabc, Rcf3d724091293f69, R55a220a05790b292, R1b7a9c8585fe26bf,
   Rfe31b25a92aa203e, R1a118f99e9e25e2a, R3ac0417195594526, R4a253e0a6aa6a46b, Rff24916c0dbb75f7]

/-- the global fit with the wall temperature as driving field and uniform measured slip. -/
def R2e22ec2adaecdd42 : Record RescalingFit :=
  { value := { drivingField := .wallTemperature, slip := .uniformMeasured, statePoints := 24,
               scale := { center := 0.0158, halfWidth := 0.0019, kind := .unstated },
               offset := { center := -0.0024, halfWidth := 0.0032, kind := .unstated },
               chiSq := 12.3, dof := 22, chiSqP := 0.95 },
    intake := arXiv_2611_39641_intake }

/-- the reduction of the thermo-osmotic coefficient's modulation implied by the global rescaling. -/
def R3375ef88cbe09927 : Record ThermoOsmoticReduction :=
  { value := { factor := { center := 63, halfWidth := 8, kind := .unstated } },
    intake := arXiv_2611_39641_intake }

/-- the sweeps the single rescaling reproduces. -/
def Rd474f98c3cdfb386 : Record FittedSweeps :=
  { value := { sweeps := [.phaseOffset, .periodNumber, .driveAmplitude, .coverage] },
    intake := arXiv_2611_39641_intake }

/-- profile slip length on pristine graphene. -/
def R24e6d4510eb12340 : Record ProfileSlipLength :=
  { value := { coverage := 0, slipNm := { center := 45, halfWidth := 21, kind := .jackknifeStdError } },
    intake := arXiv_2611_39641_intake }

/-- profile slip length on the uniform wall at the lowest hydroxylated coverage of the first set. -/
def Rc2e72c5659763dd9 : Record ProfileSlipLength :=
  { value := { coverage := 0.10, slipNm := { center := -0.10, halfWidth := 0.04, kind := .jackknifeStdError } },
    intake := arXiv_2611_39641_intake }

/-- profile slip length on a uniform hydroxylated wall. -/
def Raf2808027e081bc6 : Record ProfileSlipLength :=
  { value := { coverage := 0.20, slipNm := { center := -0.08, halfWidth := 0.09, kind := .jackknifeStdError } },
    intake := arXiv_2611_39641_intake }

/-- profile slip length on a uniform hydroxylated wall. -/
def Raf67ce154bb2137e : Record ProfileSlipLength :=
  { value := { coverage := 0.30, slipNm := { center := -0.08, halfWidth := 0.01, kind := .jackknifeStdError } },
    intake := arXiv_2611_39641_intake }

/-- conductance-ratio slip length on pristine graphene. -/
def Re55cc17a5179ca83 : Record ConductanceSlipLength :=
  { value := { realisedCoverage := 0.00, conductanceRatio := 177.38, slipNm := 72.0 },
    intake := arXiv_2611_39641_intake }

/-- conductance-ratio slip length at the lowest added coverage. -/
def R632f5da7da35b260 : Record ConductanceSlipLength :=
  { value := { realisedCoverage := 0.0062, conductanceRatio := 8.02, slipNm := 2.87 },
    intake := arXiv_2611_39641_intake }

/-- conductance-ratio slip length at the middle added coverage. -/
def R92c1ed3daf049980 : Record ConductanceSlipLength :=
  { value := { realisedCoverage := 0.0188, conductanceRatio := 2.91, slipNm := 0.78 },
    intake := arXiv_2611_39641_intake }

/-- conductance-ratio slip length at the highest added coverage. -/
def R213708749f1dac42 : Record ConductanceSlipLength :=
  { value := { realisedCoverage := 0.0500, conductanceRatio := 1.57, slipNm := 0.23 },
    intake := arXiv_2611_39641_intake }

/-- the coverage the least-covered strip carries outside its hydroxyl-free core. -/
def R7444d2aed0b878f9 : Record StripCoverageRange :=
  { value := { lowApprox := 0.006, highApprox := 0.05 },
    intake := arXiv_2611_39641_intake }

/-- exact-Stokes ratio with the measured slip on the realised per-slice step map. -/
def Rf7980f753ef38e03 : Record SlipToThermoOsmoticFlowRatio :=
  { value := { slipMap := .realisedPerSliceStep, ratio := -7.59, intervalLow := -9.30, intervalHigh := -5.24 },
    intake := arXiv_2611_39641_intake }

/-- threshold depth for amplification to restore the observed direction. -/
def Rf036b6781b24e51f : Record AmplificationThreshold :=
  { value := { lowNm := 0.24, highNm := 0.38 },
    intake := arXiv_2611_39641_intake }

/-- centroid depth of the potential-energy excess over the near-pristine strips. -/
def R811ed0763174859f : Record ExcessCentroidDepth :=
  { value := { centralNm := 0.26, lowNm := 0.10, highNm := 0.36 },
    intake := arXiv_2611_39641_intake }

/-- χ² rise of the amplified shapes at the shallower depth. -/
def R032b0ab81a767966 : Record AmplifiedChiSqRise :=
  { value := { ellNm := 0.10, uniformChiSq := 12.3, riseLow := 4.7, riseHigh := 7.9, sameParameterCount := true },
    intake := arXiv_2611_39641_intake }

/-- χ² rise of the amplified shapes at the central centroid depth. -/
def R33037e206bc316b5 : Record AmplifiedChiSqRise :=
  { value := { ellNm := 0.26, uniformChiSq := 12.3, riseLow := 12.8, riseHigh := 27.0, sameParameterCount := true },
    intake := arXiv_2611_39641_intake }

/-- binding part of the excess coefficient. -/
def R5380b39ad76d698d : Record ExcessCoefficient :=
  { value := { part := .binding, cutoffAngstrom := 12,
               coefficient := { center := -0.340, halfWidth := 0.020, kind := .ci95 } },
    intake := arXiv_2611_39641_intake }

/-- density part of the excess coefficient. -/
def R114f8c4502a37331 : Record ExcessCoefficient :=
  { value := { part := .density, cutoffAngstrom := 12,
               coefficient := { center := 0.279, halfWidth := 0.048, kind := .ci95 } },
    intake := arXiv_2611_39641_intake }

/-- complete excess coefficient. -/
def R9f780c1627fa3fcb : Record ExcessCoefficient :=
  { value := { part := .complete, cutoffAngstrom := 12,
               coefficient := { center := -0.062, halfWidth := 0.064, kind := .ci95 } },
    intake := arXiv_2611_39641_intake }

/-- extra binding of first-layer water over the hydroxyl-rich wall. -/
def R980db5cf0ae5a19b : Record FirstLayerExtraBinding :=
  { value := { window := .hydroxylRich, extra := { center := 3.00, halfWidth := 0.04, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- extra binding of first-layer water over the hydroxyl-poor wall. -/
def R56565ef8d3e3c00a : Record FirstLayerExtraBinding :=
  { value := { window := .hydroxylPoor, extra := { center := 0.47, halfWidth := 0.03, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-- chemistry-locked density modulation of the first water layer. -/
def R6912064c4d40a97b : Record FirstLayerDensityModulation :=
  { value := { percent := { center := -16.9, halfWidth := 0.5, kind := .ci95StudentT } },
    intake := arXiv_2611_39641_intake }

/-! ## Claims -/

/-- Claim 1: Nonequilibrium molecular dynamics (172 runs, 3825 ns) gives a loop velocity sinusoidal in $δ$, null controls consistent with zero, and a flow direction that reverses between $δ= λ/4$ and $3λ/4$ in 13 of 15 independent hydroxyl arrangements ($p = 0.001$)

    "sinusoidal" is read as the paper reads it in its discussion: phase ordering significant by
    permutation (both the shuffled and the exhaustive p below the paper's 95% level). "Consistent
    with zero" is the 95% interval containing zero. "Reverses" is a positive structure-level
    amplitude (flow in +x at λ/4 relative to 3λ/4), counted over the fifteen arrangements. -/
theorem arXiv_2611_39641_claim_1 :
    R1173b2e7f02c6711.value.runs = 172 ∧
    R4187eecd8f39b574.value.nanoseconds = 3825 ∧
    R354096d2d5c022c0.value.shuffledP < significanceLevel95 ∧
    R354096d2d5c022c0.value.exhaustiveP < significanceLevel95 ∧
    R24e5ce52d1e01916.value.velocity.containsZero ∧
    Re20581b25e9d8d3c.value.velocity.containsZero ∧
    R65e374598ca8fe98.value.velocity.containsZero ∧
    Rd01b4098b3b4b558.value.velocity.containsZero ∧
    R92885d306f54419b.value.velocity.containsZero ∧
    reversalArrangements.length = 15 ∧
    (reversalArrangements.filter (fun r => decide (0 < r.value.amplitude))).length = 13 ∧
    Rbb2048c23d62e876.value.tTestP = 0.001 := by
  decide +kernel

/-- Claim 2: With uniform slip and the wall temperature as the drive, a single rescaling of the linear-response thermo-osmotic coefficient, by $63 \pm 8$, reproduces all 24 state points across four independent sweeps ($χ^2 = 12.3$ for 22 degrees of freedom)

    "reproduces" is read through the paper's χ² test: the χ² probability of the one fit lies
    above the paper's 95% level, so the fit is not rejected. -/
theorem arXiv_2611_39641_claim_2 :
    R2e22ec2adaecdd42.value.drivingField = ModelDrivingField.wallTemperature ∧
    R2e22ec2adaecdd42.value.slip = ModelSlipTreatment.uniformMeasured ∧
    R3375ef88cbe09927.value.factor.center = 63 ∧
    R3375ef88cbe09927.value.factor.halfWidth = 8 ∧
    R2e22ec2adaecdd42.value.statePoints = 24 ∧
    Rd474f98c3cdfb386.value.sweeps.length = 4 ∧
    R2e22ec2adaecdd42.value.chiSq = 12.3 ∧
    R2e22ec2adaecdd42.value.dof = 22 ∧
    significanceLevel95 < R2e22ec2adaecdd42.value.chiSqP := by
  decide +kernel

/-- Claim 3: The measured local slip, tens of nanometres on pristine graphene and none from 10% coverage, reverses the predicted direction even in exact hydrodynamics

    Pristine slip is in the tens of nanometres by both measurements (profile and conductance
    ratio); the profile slip at the hydroxylated uniform walls is not positive; and the exact
    Stokes flow with the measured local slip gives V_K/V_M whose whole 95% interval is below -1,
    the paper's criterion for the pre-registered direction, opposite to the observed one. -/
theorem arXiv_2611_39641_claim_3 :
    InTheTens R24e6d4510eb12340.value.slipNm.center ∧
    InTheTens Re55cc17a5179ca83.value.slipNm ∧
    Rc2e72c5659763dd9.value.coverage = 0.10 ∧
    Rc2e72c5659763dd9.value.slipNm.center ≤ 0 ∧
    Raf2808027e081bc6.value.slipNm.center ≤ 0 ∧
    Raf67ce154bb2137e.value.slipNm.center ≤ 0 ∧
    Rf7980f753ef38e03.value.intervalHigh < -1 := by
  decide +kernel

/-- Claim 4: Uniform walls at the coverages the least-covered strips carry lose 96 to 99.7% of that slip

    The fraction of the pristine conductance-ratio slip lost at the lowest and highest realised
    coverages rounds to 96% and 99.7%, the middle one lies between, and the realised coverages
    lie within the range the least-covered strip carries. -/
theorem arXiv_2611_39641_claim_4 :
    RoundsTo (slipLossFraction Re55cc17a5179ca83.value.slipNm R632f5da7da35b260.value.slipNm) 0.96 0.01 ∧
    RoundsTo (slipLossFraction Re55cc17a5179ca83.value.slipNm R213708749f1dac42.value.slipNm) 0.997 0.001 ∧
    slipLossFraction Re55cc17a5179ca83.value.slipNm R632f5da7da35b260.value.slipNm ≤
      slipLossFraction Re55cc17a5179ca83.value.slipNm R92c1ed3daf049980.value.slipNm ∧
    slipLossFraction Re55cc17a5179ca83.value.slipNm R92c1ed3daf049980.value.slipNm ≤
      slipLossFraction Re55cc17a5179ca83.value.slipNm R213708749f1dac42.value.slipNm ∧
    R7444d2aed0b878f9.value.lowApprox ≤ R632f5da7da35b260.value.realisedCoverage ∧
    R213708749f1dac42.value.realisedCoverage ≤ R7444d2aed0b878f9.value.highApprox := by
  decide +kernel

/-- Claim 5: with the measured local slip the exact flow still reverses, by a factor of 7.6

    The primary measured slip map gives V_K/V_M whose magnitude rounds to 7.6, with its whole
    95% interval below -1 (the pre-registered direction, opposite to the observed one). -/
theorem arXiv_2611_39641_claim_5 :
    Rf7980f753ef38e03.value.slipMap = LocalSlipMap.realisedPerSliceStep ∧
    RoundsTo (-Rf7980f753ef38e03.value.ratio) 7.6 0.1 ∧
    Rf7980f753ef38e03.value.intervalHigh < -1 := by
  decide +kernel

/-- Claim 6: slip amplification of the drive could restore the direction, but the period sweep favours uniform slip, leaving its origin open

    "could restore": the lower end of the measured centroid depth lies below the lowest threshold
    depth for restoring the observed direction. "favours uniform slip": at that depth and at the
    central depth, every amplified shape raises χ² of the global test above its uniform-slip value,
    for the same number of parameters.
    not stated: leaving its origin open: the paper gives no test of when an origin is open; it
    lists the accounts that remain without a criterion. -/
theorem arXiv_2611_39641_claim_6 :
    R811ed0763174859f.value.lowNm < Rf036b6781b24e51f.value.lowNm ∧
    R032b0ab81a767966.value.ellNm = R811ed0763174859f.value.lowNm ∧
    R33037e206bc316b5.value.ellNm = R811ed0763174859f.value.centralNm ∧
    0 < R032b0ab81a767966.value.riseLow ∧
    0 < R33037e206bc316b5.value.riseLow ∧
    R032b0ab81a767966.value.sameParameterCount = true ∧
    R33037e206bc316b5.value.sameParameterCount = true := by
  decide +kernel

/-- Claim 7: Over hydroxyl patches, stronger binding of interfacial water is nearly cancelled by its lower density, consistent with the reduced coefficient

    First-layer water is bound more strongly over the hydroxyl-rich wall than over the poor one,
    the chemistry-locked binding part is negative and the density part positive, the first-layer
    density modulation is negative with its interval excluding zero, and the complete excess, their
    sum, is consistent with zero (the paper's reading of the near cancellation).
    not stated: consistent with the reduced coefficient: the paper says the compensation is
    consistent with the small coefficient but does not measure it, and gives no quantitative test. -/
theorem arXiv_2611_39641_claim_7 :
    R56565ef8d3e3c00a.value.extra.center < R980db5cf0ae5a19b.value.extra.center ∧
    R5380b39ad76d698d.value.coefficient.center < 0 ∧
    0 < R114f8c4502a37331.value.coefficient.center ∧
    R6912064c4d40a97b.value.percent.center + R6912064c4d40a97b.value.percent.halfWidth < 0 ∧
    R9f780c1627fa3fcb.value.coefficient.containsZero := by
  decide +kernel

end Organum
