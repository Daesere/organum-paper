import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_12218_intake : Intake :=
  { source := "sha256:80d4f24498a2535a8408c8a7d2889262a8fa1c0d55103f93134fefc306ada3fb", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-! ## Words -/

/-- how a set of reported phonon-model errors was obtained: the error
    measure, the reference model, the trial model the configurations come
    from, the cell and fit, the statistic over repetitions and the number of
    force calls. Unlike `ModelExperimentComparison`, the reference is another
    computed model, not a measurement. -/
structure PhononFitErrorSetting where
  /-- the error measure and its unit. -/
  measure : String
  /-- the model the errors are measured against. -/
  reference : String
  /-- the trial model from which the scored configurations were generated. -/
  trial : String
  /-- the supercell, electronic settings and force-constant basis of the fit. -/
  cellAndBasis : String
  /-- the statistic over repetitions or seeds, as the paper states it. -/
  statistic : String
  /-- the number of displaced force calls of each scored model. -/
  forceCalls : Nat

/-- one material's entry in one column of a reported table. -/
structure MaterialErrorEntry where
  /-- the material, as the paper names it. -/
  material : String
  /-- the value as printed (THz). -/
  value : Rat

/-- the per-material errors of one force-constant model at one setting. -/
structure MaterialErrorColumn where
  /-- the model scored. -/
  model : String
  /-- how the errors were obtained. -/
  setting : PhononFitErrorSetting
  /-- the per-material errors, in the table's order. -/
  rows : List MaterialErrorEntry

/-- one material's printed errors (THz) for five displacement designs at
    equal numbers of force calls. -/
structure FiveDesignPhononErrors where
  /-- the material. -/
  material : String
  /-- SOTC-D (D-optimal antithetic design). -/
  sotcD : Rat
  /-- random canonical subsets (median over draws). -/
  canonicalSubsets : Rat
  /-- random canonical ± pairs (median over draws). -/
  canonicalPairs : Rat
  /-- special displacements with Walsh sign patterns (ZG). -/
  specialDisplacements : Rat
  /-- thermal rattle (independent Gaussian atoms). -/
  thermalRattle : Rat

/-- a table of five-design errors with its setting. -/
structure FiveDesignPhononTable where
  /-- how the errors were obtained. -/
  setting : PhononFitErrorSetting
  /-- the rows, in the table's order. -/
  rows : List FiveDesignPhononErrors

/-- SOTC-D's printed error is not exceeded by any of the other four designs:
    the table's own criterion for "D best" (ties at printed precision count). -/
def FiveDesignPhononErrors.sotcDNotExceeded (r : FiveDesignPhononErrors) : Bool :=
  decide (r.sotcD ≤ r.canonicalSubsets ∧ r.sotcD ≤ r.canonicalPairs ∧
    r.sotcD ≤ r.specialDisplacements ∧ r.sotcD ≤ r.thermalRattle)

/-- one material's printed errors (THz) of a subject protocol and a competitor. -/
structure PairedPhononErrorRow where
  /-- the material. -/
  material : String
  /-- the subject protocol's error. -/
  subject : Rat
  /-- the competitor protocol's error. -/
  competitor : Rat

/-- a per-material comparison of two protocols at one setting. -/
structure PairedPhononErrorTable where
  /-- the subject protocol. -/
  subject : String
  /-- the competitor protocol. -/
  competitor : String
  /-- how the errors were obtained. -/
  setting : PhononFitErrorSetting
  /-- the rows, in the table's order. -/
  rows : List PairedPhononErrorRow

/-- one material's printed errors (THz) of four equal-cost protocols at eight
    and at sixteen force calls. -/
structure EqualCostProtocolRow where
  /-- the material. -/
  material : String
  /-- bootstrapped SOTC-D, eight calls. -/
  bootstrappedEight : Rat
  /-- two-iteration sTDEP fitted to its last iteration, eight calls. -/
  sTDEPLastEight : Rat
  /-- two-iteration sTDEP fitted to both iterations, eight calls. -/
  sTDEPPooledEight : Rat
  /-- one-shot canonical pairs from the harmonic trial, eight calls. -/
  canonicalPairsEight : Rat
  /-- bootstrapped SOTC-D, sixteen calls. -/
  bootstrappedSixteen : Rat
  /-- two-iteration sTDEP, last iteration, sixteen calls. -/
  sTDEPLastSixteen : Rat
  /-- two-iteration sTDEP, pooled, sixteen calls. -/
  sTDEPPooledSixteen : Rat
  /-- one-shot canonical pairs, sixteen calls. -/
  canonicalPairsSixteen : Rat

/-- a table of equal-cost protocol errors with its setting. -/
structure EqualCostProtocolTable where
  /-- how the errors were obtained. -/
  setting : String
  /-- the rows, in the table's order. -/
  rows : List EqualCostProtocolRow

/-- the number of cases in which the paper reports that one method beats
    another, out of the cases compared. Unlike `WithinFactorCount`, no
    numerical criterion is attached: it is the paper's reported outcome. -/
structure ReportedCaseCount where
  /-- what is compared, at which budgets, against which reference. -/
  comparison : String
  /-- the number of cases in which the subject is reported better. -/
  count : Nat
  /-- the number of cases compared. -/
  total : Nat

/-- one material's vibrational entropy (J mol⁻¹ K⁻¹ per atom) and spectral
    Debye temperature (K) from a reference model and from a scored model. -/
structure VibThermoAgreementRow where
  /-- the material. -/
  material : String
  /-- entropy of the reference model. -/
  entropyReference : Rat
  /-- entropy of the scored model. -/
  entropyModel : Rat
  /-- Debye temperature of the reference model. -/
  debyeReference : Rat
  /-- Debye temperature of the scored model. -/
  debyeModel : Rat

/-- a table of vibrational thermodynamics of a scored model and a reference. -/
structure VibThermoAgreementTable where
  /-- the scored model. -/
  model : String
  /-- the reference model. -/
  reference : String
  /-- the conditions (temperature, volume, how the quantities are computed). -/
  conditions : String
  /-- the rows, in the table's order. -/
  rows : List VibThermoAgreementRow

/-- the qualitative outcome a paper reports for one method against another. -/
inductive SystematicComparisonOutcome where
  /-- systematically better. -/
  | systematicallyBetter
  /-- not systematically better. -/
  | notSystematicallyBetter
  deriving DecidableEq, Repr

/-- a qualitative comparison outcome as the paper reports it, when the
    underlying per-case numbers are shown only in a figure. -/
structure QualitativeMethodComparison where
  /-- the method assessed. -/
  subject : String
  /-- the method it is compared with. -/
  competitor : String
  /-- the quantity compared. -/
  quantity : String
  /-- the comparisons the outcome summarises. -/
  basis : String
  /-- the reported outcome. -/
  outcome : SystematicComparisonOutcome

/-- the number of force calls a protocol needs to reach and keep a target
    error: either reached at a tested budget, or not reached within the
    largest tested budget. -/
inductive CallsToTarget where
  /-- reached at this number of calls. -/
  | reached (calls : Nat)
  /-- not reached within this tested number of calls. -/
  | notReachedWithin (tested : Nat)
  deriving DecidableEq, Repr

/-- whether the target was reached within the tested budgets. -/
def CallsToTarget.isReached : CallsToTarget → Bool
  | .reached _ => true
  | .notReachedWithin _ => false

/-- the slower protocol needs between `lo` and `hi` times the calls of the
    faster one. When the slower one did not reach the target, its tested
    budget is used, i.e. the lower bound of the factor is tested. -/
def CallsToTarget.factorWithin (lo hi : Nat) : CallsToTarget → CallsToTarget → Bool
  | .reached a, .reached b => decide (lo * a ≤ b ∧ b ≤ hi * a)
  | .reached a, .notReachedWithin t => decide (lo * a ≤ t ∧ t ≤ hi * a)
  | _, _ => false

/-- one material–threshold entry of a calls-to-target table. -/
structure CallsToTargetEntry where
  /-- the material. -/
  material : String
  /-- the target error (THz). -/
  targetTHz : Rat
  /-- the calls needed. -/
  calls : CallsToTarget

/-- a protocol's calls to reach each target, with the setting. -/
structure CallsToTargetTable where
  /-- the protocol. -/
  protocol : String
  /-- how the counts were obtained. -/
  setting : String
  /-- the entries, material by material and threshold by threshold. -/
  entries : List CallsToTargetEntry

/-- the errors (THz) of a subject and a competitor protocol at one budget. -/
structure HeadToHeadErrorPoint where
  /-- force calls. -/
  calls : Nat
  /-- the subject protocol's error. -/
  subjectError : Rat
  /-- the competitor protocol's error. -/
  competitorError : Rat

/-- the errors of two protocols over budgets in one material and setting. -/
structure HeadToHeadErrorSeries where
  /-- the material. -/
  material : String
  /-- cell, functional, temperature and reference. -/
  setting : String
  /-- the subject protocol. -/
  subject : String
  /-- the competitor protocol. -/
  competitor : String
  /-- the statistic over seeds, as stated. -/
  statistic : String
  /-- the points. -/
  points : List HeadToHeadErrorPoint

/-- a linear thermal expansion coefficient, in 10⁻⁶ K⁻¹. -/
structure LinearThermalExpansionValue where
  /-- the material. -/
  material : String
  /-- the temperature of the table row (K). -/
  temperatureK : Nat
  /-- the temperature of measurement where it differs from the row (K). -/
  measuredAtK : Option Nat
  /-- the value (10⁻⁶ K⁻¹). -/
  value : Rat
  /-- the stated standard deviation, if any (10⁻⁶ K⁻¹). -/
  uncertainty : Option Rat
  /-- how the value was obtained and where it comes from. -/
  obtainedBy : String

/-- bounds on the number of force calls from which one protocol is reported
    ahead of another in one cell. Where the paper gives one number for the
    cell both bounds equal it; otherwise they are the range it states. -/
structure CrossoverOnsetBounds where
  /-- the material. -/
  material : String
  /-- atoms in the cell. -/
  cellAtoms : Nat
  /-- the protocol reported ahead. -/
  ahead : String
  /-- the protocol reported behind. -/
  behind : String
  /-- lower bound on the onset (calls). -/
  onsetLow : Nat
  /-- upper bound on the onset (calls). -/
  onsetHigh : Nat

/-- the reported crossover onsets of a set of cells, with the setting. -/
structure CrossoverOnsetReport where
  /-- how the comparison was made. -/
  setting : String
  /-- the cells. -/
  cells : List CrossoverOnsetBounds

/-- how one seeded run of a self-consistent protocol ended. -/
inductive SeedRunOutcome where
  /-- stable, free of close contacts. -/
  | stableClean
  /-- stayed on an unstable branch. -/
  | unstableBranch
  /-- apparently stable, but stabilized by a configuration with a close interatomic contact. -/
  | contactStiffened
  deriving DecidableEq, Repr

/-- one seeded run's outcome and final error, where given (THz). -/
structure SeedRunResult where
  /-- the outcome. -/
  outcome : SeedRunOutcome
  /-- the final mesh error against the reference, if stated. -/
  finalErrorTHz : Option Rat

/-- the seeded runs of one protocol in one cell. -/
structure SeededRuns where
  /-- the material. -/
  material : String
  /-- the setting (temperature, settings, budget). -/
  setting : String
  /-- the protocol. -/
  protocol : String
  /-- atoms in the cell. -/
  cellAtoms : Nat
  /-- the reference of the final errors. -/
  reference : String
  /-- the seeds. -/
  seeds : List SeedRunResult

/-- the reported bootstrap noise of a free energy on a volume grid above a
    temperature, as an absolute range and as a range of percentages of the
    second difference between neighbouring volumes, with the paper's
    criterion for "not resolved". -/
structure FreeEnergyNoiseReport where
  /-- the material. -/
  material : String
  /-- the grid and how the noise was estimated. -/
  setting : String
  /-- the temperature above which the noise is reported (K). -/
  aboveTemperatureK : Nat
  /-- lower end of the noise (meV per atom). -/
  noiseLowMeVPerAtom : Rat
  /-- upper end of the noise (meV per atom). -/
  noiseHighMeVPerAtom : Rat
  /-- lower end of the noise as percent of the second difference. -/
  fractionLowPercent : Rat
  /-- upper end of the noise as percent of the second difference. -/
  fractionHighPercent : Rat
  /-- the paper's threshold: above this percent the curvature is not resolved. -/
  criterionPercent : Rat

/-- whether the free-energy curvature on a grid is marked resolved at a temperature. -/
structure CurvatureResolutionFlag where
  /-- the temperature (K). -/
  temperatureK : Nat
  /-- the grid. -/
  grid : String
  /-- whether resolved. -/
  resolved : Bool

/-- `a` and `b` differ by at most `d` (in either direction). -/
def absDiffAtMost (a b d : Rat) : Bool :=
  decide (a - b ≤ d ∧ b - a ≤ d)

/-- the relative deviation of `x` from a positive `ref`, in percent and
    rounded to a whole number, is at most `pct`: 100·|x − ref| < (pct + ½)·ref. -/
def relDevRoundsWithinPercent (x ref pct : Rat) : Bool :=
  decide (100 * (x - ref) < (pct + 1/2) * ref ∧ 100 * (ref - x) < (pct + 1/2) * ref)

/-! ## Settings shared by records -/

/-- setting of the D₈ column of Table III. -/
private def tableIIISetting : PhononFitErrorSetting :=
  { measure := "phonon-mesh RMSE on a 12^3 mesh, THz",
    reference := "effective FC2 fitted to all 40 canonical snapshots at the design temperature in the same SOTC cell",
    trial := "same-cell harmonic finite-displacement FC2 (iteration 0)",
    cellAndBasis := "SOTC supercell, identical electronic settings, space-group adapted fit in the supercell basis",
    statistic := "one SOTC-D design; values differ by up to 0.02 THz from those against the disjoint reference",
    forceCalls := 8 }

/-- setting of the eight-call mesh block of Table IV. -/
private def tableIVEightSetting : PhononFitErrorSetting :=
  { measure := "phonon-mesh RMSE, THz",
    reference := "effective FC2 fitted to the 40-n canonical snapshots disjoint from the scored design",
    trial := "same-cell harmonic finite-displacement FC2 (iteration 0), the same for all five designs",
    cellAndBasis := "SOTC supercell, identical electronic settings, fit in the supercell space-group basis",
    statistic := "canonical subsets and pairs: medians over 20 draws; SOTC-D, ZG and rattle as listed",
    forceCalls := 8 }

/-- setting of the four-call supercell-basis columns of the supplementary
    updated-trial table. -/
private def suppFourSetting : PhononFitErrorSetting :=
  { measure := "phonon-mesh RMSE, THz",
    reference := "40-snapshot iteration-1 effective FC2, which shares no configuration with the scored designs",
    trial := "harmonic trial; bootstrapped SOTC-D: first pair from the harmonic trial, later pairs from the model refitted to the first pair; competitor: canonical pairs from the harmonic trial (a single sTDEP iteration)",
    cellAndBasis := "SOTC supercell, supercell space-group basis",
    statistic := "not stated in this table's caption",
    forceCalls := 4 }

/-- setting of Table VI. -/
private def tableVISetting : String :=
  "DFT forces, equal cost; mesh RMSE (THz) against the 40-snapshot iteration-1 effective FC2 (supercell basis); no configuration of any protocol enters the reference; sTDEP: half of the calls as canonical ± pairs from the harmonic trial, half from the model refitted to them, median of three seeds; canonical pairs: median of 20 subsets; columns at 8 and 16 calls"

/-- comparison reported for bootstrapped SOTC-D against one-shot canonical pairs. -/
private def bootstrapVsCanonicalComparison : String :=
  "bootstrapped SOTC-D against one-shot canonical pairs from the harmonic trial (a single sTDEP iteration), scored against the iteration-1 effective FC2, supercell basis, at budgets of 2, 4, 8 and 16 calls; cases are crystals"

/-- comparison reported for bootstrapped SOTC-D at eight calls in Table VI. -/
private def bootstrapLowestAtEight : String :=
  "bootstrapped SOTC-D has the lowest error among bootstrapped SOTC-D, two-iteration sTDEP (last-iteration and pooled fits) and one-shot canonical pairs, with DFT forces at 8 calls, supercell basis; cases are crystals"

/-- setting of the end-to-end cost table on the surrogates. -/
private def surrogateCallsSetting : String :=
  "anharmonic FC2+FC3+FC4 surrogate model potentials fitted to DFT data; complete protocols started from the same harmonic trial; calls to reach and keep a median mesh error of each target against the exact self-consistent effective FC2; tested budgets 4-64 calls, SSCHA 8-384"

/-- setting of the HSE06 runs in Si. -/
private def hseSiSetting : String :=
  "HSE06, 64-atom Si cell at 600 K; mesh RMSE against the composite HSE06 reference (converged self-consistent PBE FC2 plus the harmonic HSE06-PBE difference)"

/-- setting of the HSE06 runs in NaCl. -/
private def hseNaClSetting : String :=
  "HSE06, 64-atom NaCl cell at 700 K, SG15 ONCV pseudopotentials; mesh RMSE against the composite HSE06 reference (converged self-consistent PBE FC2 plus the harmonic HSE06-PBE difference)"

/-- the independent-seed self-consistent grid of Al. -/
private def alphaSCIndependent : String :=
  "this paper: self-consistent SOTC-D in the 32-atom PBE cell on seven volumes, 32 force calls per volume and temperature, design seeds independent across volumes; alpha = (dS/dV)_T / 3B_T; uncertainty: standard deviation over 40 bootstrap resamplings of the ± pairs"

/-- the common-seed self-consistent grid of Al. -/
private def alphaSCCommon : String :=
  "this paper: self-consistent SOTC-D in the 32-atom PBE cell on seven volumes, 32 force calls per volume and temperature, design seeds common to all volumes; alpha = (dS/dV)_T / 3B_T; uncertainty: standard deviation over 40 bootstrap resamplings of the ± pairs"

/-- source of the experimental thermal expansion of Al. -/
private def alphaExperimentSource : String :=
  "cited: average of measured values compiled in Ref. nakashima2020, listed in the paper's 300 K row"

/-- setting of the large-cell crossover comparison. -/
private def largeCellSetting : String :=
  "Al at 300 K and Si at 600 K, cells of 108 and 256 (Al) and 128 and 216 (Si) atoms; SOTC-D-SC and pooled sTDEP with 32 calls and three seeds each from the FD harmonic trial of the same cell; reference: mean of the fits of iterations 2-4 of an sTDEP run with four iterations of 64 calls (favours sTDEP at large budgets)"

/-- the first NaCl large cell, by the order of the passage. -/
private def naclCellFirst : String :=
  "NaCl at 700 K, 128-atom cell (first of the two cells, by the order in which the paper discusses them); reference: mean of sTDEP iterations 2-4"

/-- the second NaCl large cell, by the order of the passage. -/
private def naclCellSecond : String :=
  "NaCl at 700 K, 216-atom cell (second of the two cells, by the order in which the paper discusses them); reference: mean of sTDEP iterations 2-4 with 32 calls per iteration"

/-- the bcc Zr setting. -/
private def zrSetting : String :=
  "bcc Zr at 1188 K, PBE, GBRV ultrasoft pseudopotential, a = 3.606 Å; harmonic trial with imaginary modes at N and P; three SOTC-D-SC seeds per cell (64 calls in the 54-atom cell, 32 calls in the 64-atom cell)"

/-- reference of the 54-atom Zr runs. -/
private def zrRef54 : String :=
  "pooled fit of a 4x64-call sTDEP run in the 54-atom cell"

/-- reference of the 64-atom Zr runs. -/
private def zrRef64 : String :=
  "mean of the two stable pooled-sTDEP seeds in the 64-atom cell"

/-- setting of the Al free-energy noise above 400 K. -/
private def alNoiseSetting : String :=
  "Al, self-consistent SOTC-D grids in the 32-atom cell with 32 force calls per volume and temperature; noise: bootstrap over 40 resamplings of the 16 ± pairs of every volume"

/-- the independent-seed grid (32 calls). -/
private def gridIndependent : String := "independent seeds, 32 calls"

/-- the common-seed grid (32 calls). -/
private def gridCommon : String := "common seeds, 32 calls"

/-- the common-seed grid extended to 128 calls. -/
private def gridExtended : String := "common seeds extended to 128 calls"

/-- shorthand for a five-design row. -/
private def fd (m : String) (d c p z r : Rat) : FiveDesignPhononErrors :=
  ⟨m, d, c, p, z, r⟩

/-- shorthand for a Table VI row. -/
private def ec (m : String) (a b c d e f g h : Rat) : EqualCostProtocolRow :=
  ⟨m, a, b, c, d, e, f, g, h⟩

/-- shorthand for a calls-to-target entry. -/
private def ct (m : String) (t : Rat) (c : CallsToTarget) : CallsToTargetEntry :=
  ⟨m, t, c⟩

/-! ## Records -/

/-- Table XII: vibrational entropy and Debye temperature at the design
    temperature of the same-cell effective FC2 and of the SOTC-C model. -/
def Rf3fe7cf5ae34502d : Record VibThermoAgreementTable :=
  { value :=
      { model := "correlator-matched SOTC-C model",
        reference := "same-cell effective FC2",
        conditions := "per atom at the design temperature, harmonic partition function of the fitted frequencies at the cell volume",
        rows :=
          [ ⟨"Al", 27.8, 28.2, 394, 396⟩,
            ⟨"Ag", 69.8, 68.9, 238, 252⟩,
            ⟨"Au", 78.8, 78.0, 204, 204⟩,
            ⟨"Cu", 65.9, 65.7, 332, 335⟩,
            ⟨"Mo", 68.8, 67.4, 354, 373⟩,
            ⟨"W", 72.7, 73.1, 303, 300⟩,
            ⟨"NaCl", 55.9, 56.7, 290, 286⟩,
            ⟨"MgO", 49.8, 50.1, 780, 774⟩,
            ⟨"PbTe", 75.2, 72.9, 140, 155⟩ ] },
    intake := arXiv_2611_12218_intake }

/-- the paper's reported outcome for SOTC-C dispersions against canonical sampling. -/
private def sotcCBasis : String :=
  "the comparisons of SOTC-C models with canonical sampling, including random canonical subsets of the same size fitted with the same prior (Supplementary Fig. S2b), as summarised in the Discussion"

/-- SOTC-C dispersions are not systematically better than canonical sampling. -/
def R2e55b4e1b54d64c1 : Record QualitativeMethodComparison :=
  { value :=
      { subject := "correlator-matched SOTC cells (SOTC-C models)",
        competitor := "canonical sampling",
        quantity := "phonon dispersions",
        basis := sotcCBasis,
        outcome := .notSystematicallyBetter },
    intake := arXiv_2611_12218_intake }

/-- Table III, column D₈: SOTC-D at eight force calls against the full
    same-cell effective FC2, eleven crystals. -/
def R9772bfbff34df861 : Record MaterialErrorColumn :=
  { value :=
      { model := "SOTC-D with the space-group adapted fit",
        setting := tableIIISetting,
        rows :=
          [ ⟨"Al", 0.08⟩, ⟨"Ag", 0.09⟩, ⟨"Au", 0.12⟩, ⟨"Cu", 0.31⟩,
            ⟨"Mo", 0.04⟩, ⟨"W", 0.04⟩, ⟨"NaCl", 0.14⟩, ⟨"MgO", 0.28⟩,
            ⟨"PbTe", 0.10⟩, ⟨"Si", 0.04⟩, ⟨"Mg", 0.03⟩ ] },
    intake := arXiv_2611_12218_intake }

/-- Table IV, mesh block, eight force calls: five designs, eleven crystals. -/
def R0b717535333d79c0 : Record FiveDesignPhononTable :=
  { value :=
      { setting := tableIVEightSetting,
        rows :=
          [ fd "Al" 0.09 0.19 0.12 0.13 0.22,
            fd "Ag" 0.10 0.21 0.17 0.20 0.27,
            fd "Au" 0.13 0.22 0.16 0.21 0.35,
            fd "Cu" 0.33 0.48 0.34 0.54 0.64,
            fd "Mo" 0.05 0.13 0.07 0.08 0.12,
            fd "W" 0.04 0.09 0.05 0.05 0.06,
            fd "NaCl" 0.15 0.23 0.17 0.19 0.89,
            fd "MgO" 0.29 0.44 0.39 0.38 0.81,
            fd "PbTe" 0.11 0.10 0.10 0.10 0.36,
            fd "Si" 0.05 0.09 0.05 0.03 0.64,
            fd "Mg" 0.04 0.07 0.04 0.04 0.20 ] },
    intake := arXiv_2611_12218_intake }

/-- supplementary updated-trial table (supercell basis), four calls:
    bootstrapped SOTC-D against one-shot canonical pairs. -/
def R6445c1c9b8888377 : Record PairedPhononErrorTable :=
  { value :=
      { subject := "bootstrapped SOTC-D",
        competitor := "one-shot canonical pairs from the harmonic trial",
        setting := suppFourSetting,
        rows :=
          [ ⟨"Al", 0.07, 0.15⟩, ⟨"Ag", 0.12, 0.17⟩, ⟨"Au", 0.14, 0.24⟩,
            ⟨"Cu", 0.55, 1.18⟩, ⟨"Mo", 0.06, 0.10⟩, ⟨"W", 0.05, 0.07⟩,
            ⟨"NaCl", 0.16, 0.23⟩, ⟨"MgO", 0.33, 0.44⟩, ⟨"PbTe", 0.09, 0.14⟩,
            ⟨"Si", 0.06, 0.09⟩, ⟨"Mg", 0.03, 0.04⟩ ] },
    intake := arXiv_2611_12218_intake }

/-- Table VI: equal-cost protocols with DFT forces at eight and sixteen calls. -/
def R97f3382c1fd3a39b : Record EqualCostProtocolTable :=
  { value :=
      { setting := tableVISetting,
        rows :=
          [ ec "Al" 0.07 0.15 0.12 0.12 0.06 0.10 0.08 0.10,
            ec "Ag" 0.09 0.12 0.14 0.16 0.08 0.10 0.12 0.13,
            ec "Au" 0.07 0.13 0.27 0.25 0.06 0.09 0.19 0.24,
            ec "Cu" 0.31 0.60 0.41 0.39 0.25 0.28 0.18 0.29,
            ec "Mo" 0.06 0.12 0.07 0.08 0.05 0.07 0.05 0.07,
            ec "W" 0.05 0.08 0.05 0.05 0.03 0.05 0.04 0.04,
            ec "NaCl" 0.10 0.20 0.14 0.18 0.07 0.16 0.18 0.15,
            ec "MgO" 0.19 0.32 0.33 0.36 0.16 0.30 0.26 0.30,
            ec "PbTe" 0.06 0.13 0.09 0.12 0.06 0.09 0.08 0.10,
            ec "Si" 0.05 0.08 0.08 0.07 0.04 0.05 0.06 0.06,
            ec "Mg" 0.02 0.05 0.03 0.04 0.02 0.04 0.04 0.03 ] },
    intake := arXiv_2611_12218_intake }

/-- reported: bootstrapped SOTC-D more accurate than one-shot canonical pairs
    in all 11 crystals at every budget. -/
def R1e7e427476c099f4 : Record ReportedCaseCount :=
  { value := { comparison := bootstrapVsCanonicalComparison, count := 11, total := 11 },
    intake := arXiv_2611_12218_intake }

/-- reported: at eight calls bootstrapped SOTC-D has the lowest error of the
    equal-cost protocols in all 11 crystals. -/
def R9e56ab5714b7e37d : Record ReportedCaseCount :=
  { value := { comparison := bootstrapLowestAtEight, count := 11, total := 11 },
    intake := arXiv_2611_12218_intake }

/-- Table X, SOTC-D-SC row: calls to reach 0.05/0.03/0.02 THz on the surrogates. -/
def Re0461806b15a7963 : Record CallsToTargetTable :=
  { value :=
      { protocol := "SOTC-D-SC",
        setting := surrogateCallsSetting,
        entries :=
          [ ct "Al" 0.05 (.reached 4), ct "Al" 0.03 (.reached 16), ct "Al" 0.02 (.reached 32),
            ct "W" 0.05 (.reached 4), ct "W" 0.03 (.reached 4), ct "W" 0.02 (.reached 8),
            ct "NaCl" 0.05 (.reached 32), ct "NaCl" 0.03 (.reached 64),
            ct "NaCl" 0.02 (.notReachedWithin 64),
            ct "Si" 0.05 (.reached 4), ct "Si" 0.03 (.reached 16), ct "Si" 0.02 (.reached 32),
            ct "Mg" 0.05 (.reached 4), ct "Mg" 0.03 (.reached 8), ct "Mg" 0.02 (.reached 32) ] },
    intake := arXiv_2611_12218_intake }

/-- Table X, SSCHA row: calls to reach 0.05/0.03/0.02 THz on the surrogates. -/
def R9d029f4fd76603d9 : Record CallsToTargetTable :=
  { value :=
      { protocol := "SSCHA (python-sscha with the surrogate as calculator)",
        setting := surrogateCallsSetting,
        entries :=
          [ ct "Al" 0.05 (.reached 8), ct "Al" 0.03 (.reached 16), ct "Al" 0.02 (.reached 64),
            ct "W" 0.05 (.reached 8), ct "W" 0.03 (.reached 8), ct "W" 0.02 (.reached 16),
            ct "NaCl" 0.05 (.reached 96), ct "NaCl" 0.03 (.reached 192),
            ct "NaCl" 0.02 (.notReachedWithin 384),
            ct "Si" 0.05 (.reached 64), ct "Si" 0.03 (.reached 128),
            ct "Si" 0.02 (.notReachedWithin 256),
            ct "Mg" 0.05 (.reached 16), ct "Mg" 0.03 (.reached 64), ct "Mg" 0.02 (.reached 64) ] },
    intake := arXiv_2611_12218_intake }

/-- HSE06 in Si: SOTC-D-SC against pooled sTDEP, composite reference. -/
def Rbdeebf6b42b50d82 : Record HeadToHeadErrorSeries :=
  { value :=
      { material := "Si",
        setting := hseSiSetting,
        subject := "SOTC-D-SC",
        competitor := "pooled sTDEP (four calls per iteration, fitted to all iterations)",
        statistic := "seed means",
        points := [⟨4, 0.063, 0.099⟩, ⟨8, 0.053, 0.076⟩, ⟨16, 0.046, 0.060⟩] },
    intake := arXiv_2611_12218_intake }

/-- HSE06 in NaCl: SOTC-D-SC against pooled sTDEP, composite reference. -/
def Rdd7f4f243e85788a : Record HeadToHeadErrorSeries :=
  { value :=
      { material := "NaCl",
        setting := hseNaClSetting,
        subject := "SOTC-D-SC",
        competitor := "pooled sTDEP (four calls per iteration, fitted to all iterations)",
        statistic := "not stated in the passage",
        points := [⟨4, 0.44, 0.52⟩, ⟨8, 0.25, 0.33⟩, ⟨16, 0.14, 0.23⟩] },
    intake := arXiv_2611_12218_intake }

/-- Table XIII, 300 K row: self-consistent thermal expansion of Al (two grids). -/
def R7f2f2fecaea34842 : Record (List LinearThermalExpansionValue) :=
  { value :=
      [ { material := "Al", temperatureK := 300, measuredAtK := none, value := 22.5,
          uncertainty := some 0.8, obtainedBy := alphaSCIndependent },
        { material := "Al", temperatureK := 300, measuredAtK := none, value := 23.0,
          uncertainty := some 0.9, obtainedBy := alphaSCCommon } ],
    intake := arXiv_2611_12218_intake }

/-- Table XIII, 300 K row: experimental thermal expansion of Al (cited). -/
def Ra436f5df8bfe7f39 : Record LinearThermalExpansionValue :=
  { value :=
      { material := "Al", temperatureK := 300, measuredAtK := some 298, value := 23.2,
        uncertainty := none, obtainedBy := alphaExperimentSource },
    intake := arXiv_2611_12218_intake }

/-- large Al and Si cells: call counts from which pooled sTDEP is ahead of SOTC-D-SC. -/
def Ra2811655c9fa7a8f : Record CrossoverOnsetReport :=
  { value :=
      { setting := largeCellSetting,
        cells :=
          [ ⟨"Al", 108, "pooled sTDEP", "SOTC-D-SC", 4, 16⟩,
            ⟨"Al", 256, "pooled sTDEP", "SOTC-D-SC", 16, 16⟩,
            ⟨"Si", 128, "pooled sTDEP", "SOTC-D-SC", 4, 4⟩,
            ⟨"Si", 216, "pooled sTDEP", "SOTC-D-SC", 4, 16⟩ ] },
    intake := arXiv_2611_12218_intake }

/-- large NaCl cells: SOTC-D-SC against pooled sTDEP at sixteen calls. -/
def Rd0d7676e9d1179cf : Record (List HeadToHeadErrorSeries) :=
  { value :=
      [ { material := "NaCl", setting := naclCellFirst, subject := "SOTC-D-SC",
          competitor := "pooled sTDEP", statistic := "not stated in the passage",
          points := [⟨16, 0.036, 0.082⟩] },
        { material := "NaCl", setting := naclCellSecond, subject := "SOTC-D-SC",
          competitor := "pooled sTDEP", statistic := "not stated in the passage",
          points := [⟨16, 0.034, 0.063⟩] } ],
    intake := arXiv_2611_12218_intake }

/-- bcc Zr, 54-atom cell: outcomes of the three SOTC-D-SC seeds. -/
def Re825c434956b060a : Record SeededRuns :=
  { value :=
      { material := "Zr (bcc, dynamically stabilized)", setting := zrSetting,
        protocol := "SOTC-D-SC", cellAtoms := 54, reference := zrRef54,
        seeds := [⟨.stableClean, some 0.074⟩, ⟨.unstableBranch, none⟩, ⟨.unstableBranch, none⟩] },
    intake := arXiv_2611_12218_intake }

/-- bcc Zr, 64-atom cell: outcomes of the three SOTC-D-SC seeds. -/
def Ra3bb3fed4be3bdcd : Record SeededRuns :=
  { value :=
      { material := "Zr (bcc, dynamically stabilized)", setting := zrSetting,
        protocol := "SOTC-D-SC", cellAtoms := 64, reference := zrRef64,
        seeds := [⟨.stableClean, some 0.046⟩, ⟨.contactStiffened, some 0.45⟩,
                  ⟨.contactStiffened, some 0.17⟩] },
    intake := arXiv_2611_12218_intake }

/-- Al: bootstrap noise of F(V) above 400 K, with the "not resolved" criterion. -/
def Raa2918aeb397eb1e : Record FreeEnergyNoiseReport :=
  { value :=
      { material := "Al", setting := alNoiseSetting, aboveTemperatureK := 400,
        noiseLowMeVPerAtom := 0.5, noiseHighMeVPerAtom := 1.3,
        fractionLowPercent := 17, fractionHighPercent := 37, criterionPercent := 15 },
    intake := arXiv_2611_12218_intake }

/-- Table XIII: resolution marks of the self-consistent grids above 400 K. -/
def Raa6a2a0d3f7346f9 : Record (List CurvatureResolutionFlag) :=
  { value :=
      [ ⟨500, gridIndependent, false⟩, ⟨500, gridCommon, false⟩,
        ⟨700, gridIndependent, false⟩, ⟨700, gridCommon, false⟩, ⟨700, gridExtended, false⟩,
        ⟨900, gridIndependent, false⟩, ⟨900, gridCommon, false⟩, ⟨900, gridExtended, false⟩ ],
    intake := arXiv_2611_12218_intake }

/-! ## Claims -/

/-- Claim 1: Cells that match displacement correlations instead give good thermodynamics but not better dispersions.

    Thermodynamics: over the nine SOTC-C crystals, the SOTC-C entropy is within
    1.4 J mol⁻¹ K⁻¹ of the effective reference for the first eight rows (the
    metals, NaCl and MgO) and within 2.3 for all (PbTe), and the Debye
    temperature within 19 K. Dispersions: the reported outcome against
    canonical sampling is "not systematically better".
    not stated: good: the paper says the thermodynamics agree closely but gives no threshold for good agreement. -/
theorem arXiv_2611_12218_claim_1 :
    Rf3fe7cf5ae34502d.value.rows.length = 9 ∧
    (Rf3fe7cf5ae34502d.value.rows.take 8).all
      (fun r => absDiffAtMost r.entropyReference r.entropyModel 1.4) = true ∧
    Rf3fe7cf5ae34502d.value.rows.all
      (fun r => absDiffAtMost r.entropyReference r.entropyModel 2.3) = true ∧
    Rf3fe7cf5ae34502d.value.rows.all
      (fun r => absDiffAtMost r.debyeReference r.debyeModel 19) = true ∧
    R2e55b4e1b54d64c1.value.outcome = SystematicComparisonOutcome.notSystematicallyBetter := by
  decide +kernel

/-- Claim 2: For eleven crystals, eight force calculations reproduce the effective dispersions within 0.03-0.31 THz, and SOTC-D is the most accurate of five designs in 9 of them.

    The range is over the D₈ column of Table III (against the full same-cell
    effective FC2). "Most accurate" is the table's criterion: no other design
    has a lower printed error at eight calls (against the disjoint reference). -/
theorem arXiv_2611_12218_claim_2 :
    R9772bfbff34df861.value.rows.length = 11 ∧
    R9772bfbff34df861.value.rows.all
      (fun r => decide ((0.03 : Rat) ≤ r.value ∧ r.value ≤ 0.31)) = true ∧
    R0b717535333d79c0.value.rows.length = 11 ∧
    (R0b717535333d79c0.value.rows.filter FiveDesignPhononErrors.sotcDNotExceeded).length = 9 := by
  decide +kernel

/-- Claim 3: After one trial update, it beats random sampling in all crystals at 4-16 calculations and two-iteration stochastic sampling (sTDEP) in all at eight (supercell basis).

    "It" is bootstrapped SOTC-D and "random sampling" one-shot canonical pairs
    from the harmonic trial. At 4 and 16 calls the printed errors are strictly
    lower in all eleven crystals. At 8 calls the printed errors are never
    higher than those of canonical pairs or of either two-iteration sTDEP fit
    (W ties at printed precision); the strict outcome is the paper's reported
    count, 11 of 11 for both comparisons. -/
theorem arXiv_2611_12218_claim_3 :
    R6445c1c9b8888377.value.rows.length = 11 ∧
    R6445c1c9b8888377.value.rows.all (fun r => decide (r.subject < r.competitor)) = true ∧
    R97f3382c1fd3a39b.value.rows.length = 11 ∧
    R97f3382c1fd3a39b.value.rows.all
      (fun r => decide (r.bootstrappedSixteen < r.canonicalPairsSixteen)) = true ∧
    R97f3382c1fd3a39b.value.rows.all
      (fun r => decide (r.bootstrappedEight ≤ r.canonicalPairsEight ∧
        r.bootstrappedEight ≤ r.sTDEPLastEight ∧ r.bootstrappedEight ≤ r.sTDEPPooledEight)) = true ∧
    R1e7e427476c099f4.value.count = R1e7e427476c099f4.value.total ∧
    R1e7e427476c099f4.value.total = 11 ∧
    R9e56ab5714b7e37d.value.count = R9e56ab5714b7e37d.value.total ∧
    R9e56ab5714b7e37d.value.total = 11 := by
  decide +kernel

/-- Claim 4: On model potentials, the self-consistent form needs 2-16 times fewer calculations than the stochastic self-consistent harmonic approximation in 13 of 14 cases.

    Cases are the material–threshold combinations SOTC-D-SC reaches (14 of
    15; NaCl at 0.02 THz is reached by no protocol). In 13 of them SSCHA's
    count lies between 2 and 16 times SOTC-D-SC's. For Si at 0.02 THz SSCHA did
    not reach the target within 256 calls, so only the lower bound of its
    factor (256/32 = 8) is known; that bound is what is tested there. -/
theorem arXiv_2611_12218_claim_4 :
    Re0461806b15a7963.value.entries.length = 15 ∧
    R9d029f4fd76603d9.value.entries.length = 15 ∧
    (Re0461806b15a7963.value.entries.zip R9d029f4fd76603d9.value.entries).all
      (fun p => p.1.targetTHz == p.2.targetTHz) = true ∧
    ((Re0461806b15a7963.value.entries.zip R9d029f4fd76603d9.value.entries).filter
      (fun p => p.1.calls.isReached)).length = 14 ∧
    ((Re0461806b15a7963.value.entries.zip R9d029f4fd76603d9.value.entries).filter
      (fun p => p.1.calls.isReached &&
        CallsToTarget.factorWithin 2 16 p.1.calls p.2.calls)).length = 13 := by
  decide +kernel

/-- Claim 5: With the HSE06 hybrid functional, it is ahead of pooled sTDEP at 4-16 calculations in Si and NaCl, and it gives the thermal expansion of Al within 3% of experiment at 300K.

    "It" is SOTC-D-SC. HSE06: errors against the composite HSE06 reference at
    4, 8 and 16 calls. Thermal expansion: both self-consistent grids at 300 K
    against the cited experimental value; "within 3%" is read at the paper's
    whole-percent precision (the printed independent-seed value is 3.02% below,
    which the paper reports as 1–3% below). -/
theorem arXiv_2611_12218_claim_5 :
    Rbdeebf6b42b50d82.value.points.map (·.calls) = [4, 8, 16] ∧
    Rbdeebf6b42b50d82.value.points.all
      (fun p => decide (p.subjectError < p.competitorError)) = true ∧
    Rdd7f4f243e85788a.value.points.map (·.calls) = [4, 8, 16] ∧
    Rdd7f4f243e85788a.value.points.all
      (fun p => decide (p.subjectError < p.competitorError)) = true ∧
    Ra436f5df8bfe7f39.value.temperatureK = 300 ∧
    R7f2f2fecaea34842.value.length = 2 ∧
    R7f2f2fecaea34842.value.all (fun a => a.temperatureK == 300 &&
      relDevRoundsWithinPercent a.value Ra436f5df8bfe7f39.value.value 3) = true := by
  decide +kernel

/-- Claim 6: in Al and Si cells of more than 100 atoms, sTDEP is more accurate beyond 4-16 calculations (not so in NaCl up to 16)

    Each Al and Si cell (108, 256, 128, 216 atoms) has a reported onset of
    pooled sTDEP being ahead between 4 and 16 calls, with 4 and 16 attained;
    in both large NaCl cells SOTC-D-SC has the lower error at 16 calls. -/
theorem arXiv_2611_12218_claim_6 :
    Ra2811655c9fa7a8f.value.cells.length = 4 ∧
    Ra2811655c9fa7a8f.value.cells.all (fun c => decide (100 < c.cellAtoms ∧
      4 ≤ c.onsetLow ∧ c.onsetLow ≤ c.onsetHigh ∧ c.onsetHigh ≤ 16)) = true ∧
    Ra2811655c9fa7a8f.value.cells.any (fun c => c.onsetLow == 4) = true ∧
    Ra2811655c9fa7a8f.value.cells.any (fun c => c.onsetHigh == 16) = true ∧
    Rd0d7676e9d1179cf.value.length = 2 ∧
    Rd0d7676e9d1179cf.value.all (fun s => s.points.all
      (fun p => decide (p.calls = 16 ∧ p.subjectError < p.competitorError))) = true := by
  decide +kernel

/-- Claim 7: for dynamically stabilized bcc Zr, the outcome depends on the seed

    In both the 54- and the 64-atom cell, the three SOTC-D-SC seeds do not all
    end with the same outcome. -/
theorem arXiv_2611_12218_claim_7 :
    ((Re825c434956b060a.value.seeds.map SeedRunResult.outcome).any fun a =>
      (Re825c434956b060a.value.seeds.map SeedRunResult.outcome).any fun b => a != b) = true ∧
    ((Ra3bb3fed4be3bdcd.value.seeds.map SeedRunResult.outcome).any fun a =>
      (Ra3bb3fed4be3bdcd.value.seeds.map SeedRunResult.outcome).any fun b => a != b) = true := by
  decide +kernel

/-- Claim 8: above 400 K, the free-energy curvature is not resolved

    By the paper's criterion (bootstrap noise of F(V) above 15% of its second
    difference): above 400 K the noise is 17–37% of the second difference, and
    every grid at every tested temperature above 400 K (500, 700, 900 K) is
    marked not resolved. -/
theorem arXiv_2611_12218_claim_8 :
    Raa2918aeb397eb1e.value.aboveTemperatureK = 400 ∧
    Raa2918aeb397eb1e.value.criterionPercent < Raa2918aeb397eb1e.value.fractionLowPercent ∧
    Raa6a2a0d3f7346f9.value.all
      (fun f => decide (400 < f.temperatureK) && !f.resolved) = true ∧
    (Raa6a2a0d3f7346f9.value.map CurvatureResolutionFlag.temperatureK).contains 500 = true ∧
    (Raa6a2a0d3f7346f9.value.map CurvatureResolutionFlag.temperatureK).contains 700 = true ∧
    (Raa6a2a0d3f7346f9.value.map CurvatureResolutionFlag.temperatureK).contains 900 = true := by
  decide +kernel

end Organum
