import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_12566_intake : Intake :=
  { source := "sha256:f182299e2bb17ed4c5cbd96749315a4b3f6919a1e53e0035e855a53271026904", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- One compound's row of a benchmark of ferromagnetic–antiferromagnetic (FM–AFM)
    energy differences per magnetic atom. It holds the value each electronic method
    gives and the reference value the methods are compared with.
    No library word holds such a row. The closest is `CenterDifference`
    (arXiv_2612_25786), which is one computed difference of band-gap centres for one
    method. This word is a set of method values set against one reference, for one
    compound. -/
structure FMAFMEnergyBenchmarkRow where
  /-- the compound. -/
  compound : String
  /-- the magnetic configurations whose energies are differenced. -/
  configurations : String
  /-- the PBE value. -/
  pbe : Rat
  /-- the PBE plus linear-response Hubbard U value. -/
  pbePlusLinearResponseU : Rat
  /-- the r²SCAN meta-GGA value. -/
  rSquaredScan : Rat
  /-- the HSE06 screened-hybrid value. -/
  hse : Rat
  /-- the fixed-node diffusion Monte Carlo (DMC) value. -/
  dmc : Rat
  /-- the statistical uncertainty of the DMC value. -/
  dmcStatisticalUncertainty : Rat
  /-- the reference value the methods are compared with. -/
  reference : Rat
  /-- the unit of every value in the row. -/
  unit : String
  /-- how the method values were obtained. -/
  computedBy : String
  /-- how the reference value was obtained, and where it comes from. -/
  referenceBy : String

/-- The mean absolute error of each electronic method of an FM–AFM energy-difference
    benchmark, taken against the benchmark's reference values over its compounds.
    It differs from `ComparisonPercentStatistic` (arXiv_2611_35318) in three ways:
    it is an absolute error in energy units, not a percentage; it gives one value per
    method; and its reference is a model energy, not a measurement. -/
structure MethodMeanAbsoluteErrors where
  /-- the compounds the mean runs over. -/
  compounds : String
  /-- the PBE mean absolute error. -/
  pbe : Rat
  /-- the PBE plus linear-response Hubbard U mean absolute error. -/
  pbePlusLinearResponseU : Rat
  /-- the r²SCAN mean absolute error. -/
  rSquaredScan : Rat
  /-- the HSE06 mean absolute error. -/
  hse : Rat
  /-- the DMC mean absolute error. -/
  dmc : Rat
  /-- the unit. -/
  unit : String
  /-- what the errors are taken against. -/
  against : String

/-- Which classical Monte Carlo transition-temperature estimate is compared with a
    quantum spin simulation. -/
inductive ClassicalTemperatureEstimate where
  /-- the classical Monte Carlo temperature as obtained, T_CMC. -/
  | unrescaled
  /-- the classical Monte Carlo temperature multiplied by (S+1)/S, with S the spin
      quantum number. -/
  | spinRescaled
  deriving DecidableEq, Repr

/-- A summary statistic of the deviations of one set of temperature estimates from a
    reference set, compound by compound.
    It differs from `ComparisonStatistic` (arXiv_2611_35318) in two ways: it adds a
    mean absolute difference in absolute units, and its relative form is taken
    against a reference simulation, not a measurement. -/
inductive DeviationStatistic where
  /-- the mean over compounds of the absolute difference estimate − reference. -/
  | meanAbsoluteDifference
  /-- the mean over compounds of |estimate − reference| / reference, in percent. -/
  | meanAbsolutePercentageDifference
  deriving DecidableEq, Repr

/-- A reported summary statistic of how far classical Monte Carlo transition
    temperatures lie from quantum spin-model transition temperatures. The two sides
    use the same spin Hamiltonians. -/
structure ClassicalQuantumTemperatureDeviation where
  /-- which classical estimate is compared. -/
  estimate : ClassicalTemperatureEstimate
  /-- which statistic. -/
  statistic : DeviationStatistic
  /-- the statistic as stated. -/
  amount : Rat
  /-- the unit of `amount`. -/
  unit : String
  /-- the quantum simulation the classical estimates are compared with. -/
  quantumReference : String
  /-- the number of compounds the statistic runs over. -/
  compoundCount : Nat
  /-- the spin models used on both sides. -/
  models : String
  /-- how the transition temperatures and the statistic were obtained. -/
  estimation : String
  /-- where the value comes from. -/
  source : String

/-- the configurations of the energy benchmark. -/
private def benchConfigurations : String :=
  "ferromagnetic configuration minus the experimentally established collinear antiferromagnetic configuration, the same configurations for every method and for the reference, divided by the number of magnetic atoms in the common cell"

/-- how the energy-benchmark method values were obtained. -/
private def benchComputedBy : String :=
  "this paper: PBE, the HSE screened hybrid and the r-squared-SCAN meta-GGA in VASP with PAW; PBE plus Hubbard U determined self-consistently by DFPT linear response, separately for each configuration, in Quantum ESPRESSO; fixed-node diffusion Monte Carlo in QMCPACK with Slater–Jastrow trial wave functions built from PBE+U orbitals at the U minimising the DMC energy, production supercells with sixteen magnetic atoms and twist-averaged boundary conditions, time-step and finite-size convergence tested only for NiO and MnO; DMC uncertainty is statistical, FM and AFM uncertainties combined in quadrature assuming independence; experimental lattice parameters"

/-- how the energy-benchmark reference values were obtained. -/
private def benchReferenceBy : String :=
  "static exchange energy difference evaluated in this paper from the full INS-fitted Heisenberg exchange parameterisation compiled in the cited dataset (Alaei et al.), for the same collinear configurations; a model energy, not a measured electronic total-energy difference; no quantum ground-state correlation correction added"

/-- FM–AFM energy-difference benchmark row for MnO. -/
def Rb5437a6f6635f099 : Record FMAFMEnergyBenchmarkRow :=
  { value :=
      { compound := "MnO", configurations := benchConfigurations,
        pbe := (152.0 : Rat), pbePlusLinearResponseU := (45.2 : Rat),
        rSquaredScan := (107.7 : Rat), hse := (87 : Rat),
        dmc := (54.9 : Rat), dmcStatisticalUncertainty := (3.5 : Rat),
        reference := (64 : Rat), unit := "meV per magnetic atom",
        computedBy := benchComputedBy, referenceBy := benchReferenceBy },
    intake := arXiv_2611_12566_intake }

/-- FM–AFM energy-difference benchmark row for chromium(III) oxide. -/
def R7e4343e8f3db6cb9 : Record FMAFMEnergyBenchmarkRow :=
  { value :=
      { compound := "chromium(III) oxide, corundum structure", configurations := benchConfigurations,
        pbe := (141.4 : Rat), pbePlusLinearResponseU := (32.9 : Rat),
        rSquaredScan := (84.4 : Rat), hse := (67.1 : Rat),
        dmc := (58.3 : Rat), dmcStatisticalUncertainty := (9.2 : Rat),
        reference := (81 : Rat), unit := "meV per magnetic atom",
        computedBy := benchComputedBy, referenceBy := benchReferenceBy },
    intake := arXiv_2611_12566_intake }

/-- FM–AFM energy-difference benchmark row for MnTe. -/
def R691ca5b3c7ce01b8 : Record FMAFMEnergyBenchmarkRow :=
  { value :=
      { compound := "MnTe", configurations := benchConfigurations,
        pbe := (176.8 : Rat), pbePlusLinearResponseU := (64.1 : Rat),
        rSquaredScan := (146.9 : Rat), hse := (111.3 : Rat),
        dmc := (62.0 : Rat), dmcStatisticalUncertainty := (3.2 : Rat),
        reference := (83 : Rat), unit := "meV per magnetic atom",
        computedBy := benchComputedBy, referenceBy := benchReferenceBy },
    intake := arXiv_2611_12566_intake }

/-- FM–AFM energy-difference benchmark row for NiO. -/
def Re1bad250dd8aab1e : Record FMAFMEnergyBenchmarkRow :=
  { value :=
      { compound := "NiO", configurations := benchConfigurations,
        pbe := (272.0 : Rat), pbePlusLinearResponseU := (83.8 : Rat),
        rSquaredScan := (170.2 : Rat), hse := (115 : Rat),
        dmc := (77.7 : Rat), dmcStatisticalUncertainty := (2.6 : Rat),
        reference := (106 : Rat), unit := "meV per magnetic atom",
        computedBy := benchComputedBy, referenceBy := benchReferenceBy },
    intake := arXiv_2611_12566_intake }

/-- FM–AFM energy-difference benchmark row for iron(III) oxide. -/
def R03971c2b237f30ef : Record FMAFMEnergyBenchmarkRow :=
  { value :=
      { compound := "iron(III) oxide, corundum structure", configurations := benchConfigurations,
        pbe := (392.9 : Rat), pbePlusLinearResponseU := (171.2 : Rat),
        rSquaredScan := (506.9 : Rat), hse := (338.8 : Rat),
        dmc := (159.9 : Rat), dmcStatisticalUncertainty := (3.3 : Rat),
        reference := (239.5 : Rat), unit := "meV per magnetic atom",
        computedBy := benchComputedBy, referenceBy := benchReferenceBy },
    intake := arXiv_2611_12566_intake }

/-- Mean absolute errors of the five methods of the FM–AFM energy benchmark. -/
def Rb1298134f54c20e3 : Record MethodMeanAbsoluteErrors :=
  { value :=
      { compounds := "the five antiferromagnetic benchmark compounds: MnO, NiO, chromium(III) oxide, iron(III) oxide and MnTe",
        pbe := (112.3 : Rat), pbePlusLinearResponseU := (35.3 : Rat),
        rSquaredScan := (88.5 : Rat), hse := (34.7 : Rat), dmc := (32.1 : Rat),
        unit := "meV per magnetic atom",
        against := "the INS-based reference FM–AFM energy differences reconstructed in this paper from the exchange parameters of the cited dataset (Alaei et al.)" },
    intake := arXiv_2611_12566_intake }

/-- the spin models of the classical–quantum temperature comparison. -/
private def tempModels : String :=
  "INS-derived Heisenberg Hamiltonians compiled in the cited dataset (Alaei et al.), with the same retained interactions in the classical and quantum simulations and an exchange normalisation that matches collinear-state energies; reduced Hamiltonians for NiO (only the second-neighbour exchange retained, single-ion anisotropy omitted) and chromium triiodide (sixth-neighbour exchange omitted)"

/-- how the transition temperatures and the deviation statistics were obtained. -/
private def tempEstimation : String :=
  "transition temperature of each model and method taken as the sampled temperature of the largest mean specific heat on its temperature grid, from the same periodic supercells of about four thousand magnetic sites for classical Monte Carlo (ALPS spinmc, local updates) and SSE, with eight independently seeded simulations per temperature, no interpolation and no extrapolation to the thermodynamic limit; the statistics are computed from the unrounded sampled maxima, with the rescaling applied before rounding"

/-- the quantum reference of the classical–quantum temperature comparison. -/
private def tempQuantumReference : String :=
  "directed-loop stochastic series expansion (ALPS dirloop_sse) of the corresponding quantum spin-S Hamiltonian, sign-problem-free"

/-- Mean absolute difference of the unrescaled classical temperatures from SSE. -/
def R945af63b89cebbc6 : Record ClassicalQuantumTemperatureDeviation :=
  { value :=
      { estimate := .unrescaled, statistic := .meanAbsoluteDifference,
        amount := (81.7 : Rat), unit := "kelvin",
        quantumReference := tempQuantumReference, compoundCount := 17,
        models := tempModels, estimation := tempEstimation,
        source := "this paper, simulation study" },
    intake := arXiv_2611_12566_intake }

/-- Mean absolute difference of the (S+1)/S-rescaled classical temperatures from SSE. -/
def R1ab770987ec7ce96 : Record ClassicalQuantumTemperatureDeviation :=
  { value :=
      { estimate := .spinRescaled, statistic := .meanAbsoluteDifference,
        amount := (8.2 : Rat), unit := "kelvin",
        quantumReference := tempQuantumReference, compoundCount := 17,
        models := tempModels, estimation := tempEstimation,
        source := "this paper, simulation study" },
    intake := arXiv_2611_12566_intake }

/-- Mean absolute percentage difference of the rescaled classical temperatures from SSE. -/
def R4a76926d4e360755 : Record ClassicalQuantumTemperatureDeviation :=
  { value :=
      { estimate := .spinRescaled, statistic := .meanAbsolutePercentageDifference,
        amount := (5.9 : Rat), unit := "percent, relative to SSE",
        quantumReference := tempQuantumReference, compoundCount := 17,
        models := tempModels, estimation := tempEstimation,
        source := "this paper, simulation study" },
    intake := arXiv_2611_12566_intake }

/-- Claim 1: DMC underestimates these references but achieves a mean absolute error comparable to the best-performing functionals tested.

    "Underestimates" is proved in two readings, for all five compounds:
    (a) the DMC central value is below the INS-based reference;
    (b) the DMC value plus its statistical uncertainty is still below it.
    "The best-performing functionals tested" are identified by the paper's own measure,
    the mean absolute error. HSE06 and PBE+U^LR each have a lower MAE than PBE and than
    r²SCAN. Their MAEs are 34.7 and 35.3 meV per magnetic atom; DMC's is 32.1.
    not stated: comparable: the paper calls the MAEs of 32.1, 34.7 and 35.3 meV per magnetic atom comparable, but it gives no threshold or test for when two mean absolute errors count as comparable. -/
theorem arXiv_2611_12566_claim_1 :
    (∀ r ∈ [Rb5437a6f6635f099.value, R7e4343e8f3db6cb9.value, R691ca5b3c7ce01b8.value,
            Re1bad250dd8aab1e.value, R03971c2b237f30ef.value],
        r.dmc < r.reference) ∧
    (∀ r ∈ [Rb5437a6f6635f099.value, R7e4343e8f3db6cb9.value, R691ca5b3c7ce01b8.value,
            Re1bad250dd8aab1e.value, R03971c2b237f30ef.value],
        r.dmc + r.dmcStatisticalUncertainty < r.reference) ∧
    Rb1298134f54c20e3.value.hse < Rb1298134f54c20e3.value.pbe ∧
    Rb1298134f54c20e3.value.hse < Rb1298134f54c20e3.value.rSquaredScan ∧
    Rb1298134f54c20e3.value.pbePlusLinearResponseU < Rb1298134f54c20e3.value.pbe ∧
    Rb1298134f54c20e3.value.pbePlusLinearResponseU < Rb1298134f54c20e3.value.rSquaredScan := by
  decide +kernel

/-- Claim 2: Rescaling reduces the mean absolute classical-quantum temperature difference from 81.7 to 8.2 K, with a mean absolute percentage difference of 5.9 %.

    The mean absolute difference of the classical Monte Carlo temperatures from the SSE
    temperatures is 81.7 K unrescaled and 8.2 K after (S+1)/S rescaling, so rescaling
    lowers it. The rescaled estimates have a mean absolute percentage difference of 5.9
    percent from SSE. -/
theorem arXiv_2611_12566_claim_2 :
    R945af63b89cebbc6.value.estimate = .unrescaled ∧
    R945af63b89cebbc6.value.statistic = .meanAbsoluteDifference ∧
    R945af63b89cebbc6.value.amount = (81.7 : Rat) ∧
    R1ab770987ec7ce96.value.estimate = .spinRescaled ∧
    R1ab770987ec7ce96.value.statistic = .meanAbsoluteDifference ∧
    R1ab770987ec7ce96.value.amount = (8.2 : Rat) ∧
    R1ab770987ec7ce96.value.amount < R945af63b89cebbc6.value.amount ∧
    R4a76926d4e360755.value.estimate = .spinRescaled ∧
    R4a76926d4e360755.value.statistic = .meanAbsolutePercentageDifference ∧
    R4a76926d4e360755.value.amount = (5.9 : Rat) := by
  decide +kernel

/-!
Claim 3: These results establish a direct quantum benchmark for the rescaling within the tested models

No theorem. The sentence judges the role of the study. It reports no observation.
not stated: establish: the paper gives no test for when a comparison counts as establishing a benchmark.
not stated: direct quantum benchmark: "direct" describes the study design (SSE of the same Hamiltonians as the classical runs). It is a method choice, not a measured or computed result that could be recorded.
-/

end Organum
