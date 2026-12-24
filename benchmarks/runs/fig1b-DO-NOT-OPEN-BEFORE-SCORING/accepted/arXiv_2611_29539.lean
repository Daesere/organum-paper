import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_29539_intake : Intake :=
  { source := "sha256:60b161386cc2798f135a649ecf626ce826cbeb3bf85a02eaebb1e37c59998678", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- how a computed amorphous-structure ensemble was prepared, starting from
    random placement of atoms under distance and coordination constraints.
    No library word names a preparation route. The closest is the free-text
    `model` / `predictedBy` description of `ModelExperimentComparison`
    (arXiv_2611_35318). That word describes how a prediction was made; this
    one names the structural preparation route, so that ensembles grown from
    the same placements can be compared route against route. -/
inductive AmorphousPrepRoute where
  /-- random placement followed by relaxation of the atoms (and, where
      stated, the cell). -/
  | randomRelax
  /-- random placement, then a fixed-volume liquid anneal, quench,
      low-temperature equilibration and final optimisation. -/
  | hybridAnnealQuench
  deriving DecidableEq, Repr

/-- what a structural reference value is taken from. It differs from the
    free-text `measuredBy` of `ModelExperimentComparison` in separating
    references computed from model structures from measured ones. -/
inductive StructuralReferenceKind where
  /-- computed from reference model structures. -/
  | modelStructures
  /-- measured on samples (diffraction, absorption spectroscopy, ...). -/
  | measurement
  deriving DecidableEq, Repr

/-- `a` and `b` differ by at most `tol` (inclusive), written without an
    absolute value. -/
abbrev AbsDiffAtMost (a b tol : Rat) : Prop := a - b ≤ tol ∧ b - a ≤ tol

/-- one cation species' mean coordination number in one computed ensemble,
    as tabulated, with the reference mean coordination number of the same
    species printed in the same table row. -/
structure CationCoordinationEntry where
  /-- the cation species. -/
  cation : String
  /-- the preparation route of the computed ensemble. -/
  route : AmorphousPrepRoute
  /-- number of structures in the computed ensemble. -/
  ensembleSize : Nat
  /-- computed mean coordination number, as printed. -/
  computedMeanCN : Rat
  /-- reference mean coordination number, as printed. -/
  referenceMeanCN : Rat
  /-- the uncertainty of the reference value, if the paper gives one. -/
  referenceUncertainty : Option Rat
  deriving DecidableEq, Repr

/-- a table of mean cation coordination numbers of computed amorphous
    ensembles of one material against one reference source. -/
structure CationCoordinationComparison where
  /-- the material. -/
  material : String
  /-- atoms per cubic simulation cell. -/
  atomsPerCell : Nat
  /-- the interatomic potential. -/
  potential : String
  /-- how neighbours are counted. -/
  neighbourCriterion : String
  /-- how the ensembles were prepared. -/
  preparation : String
  /-- what kind of reference the values are compared with. -/
  referenceKind : StructuralReferenceKind
  /-- where the reference comes from. -/
  referenceSource : String
  /-- the compared entries. -/
  entries : List CationCoordinationEntry

/-- a reported comparison of the peaks of a computed structure factor with
    reference or measured ones. Every numerical part is optional, because
    papers report different parts for different materials. -/
structure StructureFactorPeakReport where
  /-- the material. -/
  material : String
  /-- radiation and weighting of the structure factor. -/
  weighting : String
  /-- which computed ensembles. -/
  ensembles : String
  /-- what it is compared with. -/
  comparedWith : String
  /-- q above which peak positions are reported to match (per ångström). -/
  peakPositionsMatchFromPerAngstrom : Option Rat
  /-- lower end of the reported range by which the computed first peak is
      lower than the compared curves (percent). -/
  firstPeakLowerPercentMin : Option Rat
  /-- upper end of that range (percent). -/
  firstPeakLowerPercentMax : Option Rat
  /-- computed first-peak position (per ångström). -/
  computedFirstPeakPerAngstrom : Option Rat
  /-- measured first-peak position (per ångström). -/
  measuredFirstPeakPerAngstrom : Option Rat

/-- the position of one feature of a computed EXAFS Fourier transform
    against the same feature read from a measured transform. -/
structure TransformPeakPositionComparison where
  /-- the material. -/
  material : String
  /-- absorber and edge. -/
  absorberEdge : String
  /-- which feature. -/
  feature : String
  /-- how the computed spectrum was obtained. -/
  computedBy : String
  /-- number of computed cells averaged. -/
  cellCount : Nat
  /-- density of the computed cells (g/cm³). -/
  densityGramsPerCubicCentimetre : Rat
  /-- where the measured value comes from. -/
  measuredBy : String
  /-- computed position (Å). -/
  computedPositionAngstrom : Rat
  /-- measured position (Å). -/
  measuredPositionAngstrom : Rat

/-- the residual of fitting a computed EXAFS spectrum to a measured one, with
    the residual of the reduced fit the paper reports beside it. -/
structure SpectrumFitResidual where
  /-- the material. -/
  material : String
  /-- absorber and edge. -/
  absorberEdge : String
  /-- how the computed spectrum was obtained. -/
  computedBy : String
  /-- number of computed cells averaged. -/
  cellCount : Nat
  /-- the measured spectrum. -/
  measuredBy : String
  /-- k-weighting of the fitted spectrum. -/
  weighting : String
  /-- fitted parameters. -/
  fittedParameters : String
  /-- lower end of the fitted k range (per ångström). -/
  kMinPerAngstrom : Rat
  /-- upper end of the fitted k range (per ångström). -/
  kMaxPerAngstrom : Rat
  /-- normalized squared residual of the full fit. -/
  residual : Rat
  /-- normalized squared residual when only scale and offset are fitted. -/
  residualScaleOffsetOnly : Rat

/-- the percentage of atoms of one species in the target coordination, in
    the random + relax ensemble and in the hybrid ensemble made with one
    potential. -/
structure RouteCoordinationFractions where
  /-- the material. -/
  material : String
  /-- the species. -/
  species : String
  /-- the target coordination counted. -/
  targetCoordination : String
  /-- the interatomic potential. -/
  potential : String
  /-- how neighbours are counted. -/
  neighbourCriterion : String
  /-- the ensembles. -/
  ensembles : String
  /-- percentage in the target coordination after random + relax. -/
  randomRelaxPercent : Rat
  /-- percentage in the target coordination after the hybrid route. -/
  hybridPercent : Rat

/-- the percentage of atoms not in the target coordination, given the
    percentage that is: 100 minus it. -/
def notInTargetCoordinationPercent (p : Rat) : Rat := 100 - p

/-- the reported presence of anion–anion dimers before the anneal, and the
    count of annealed cells free of them. -/
structure DimerCountAfterAnneal where
  /-- the material. -/
  material : String
  /-- the interatomic potential. -/
  potential : String
  /-- how a dimer is defined. -/
  dimerCriterion : String
  /-- whether every random + relax structure is reported to contain a dimer. -/
  everyRandomRelaxStructureHasDimer : Bool
  /-- annealed (hybrid) cells free of dimers. -/
  hybridCellsWithoutDimer : Nat
  /-- annealed (hybrid) cells examined. -/
  hybridCells : Nat

/-- position and height of a first sharp diffraction peak. -/
structure FSDPReading where
  /-- position (per ångström). -/
  positionPerAngstrom : Rat
  /-- height. -/
  height : Rat
  deriving DecidableEq, Repr

/-- the first sharp diffraction peak of the random + relax and hybrid
    ensembles made with one potential. `none` means the paper reports no
    such peak. -/
structure RouteFSDP where
  /-- the material. -/
  material : String
  /-- the interatomic potential. -/
  potential : String
  /-- how the structure factor was computed. -/
  processing : String
  /-- density at which the anneal ran (g/cm³). -/
  annealDensityGramsPerCubicCentimetre : Rat
  /-- the peak after random + relax, if any. -/
  randomRelax : Option FSDPReading
  /-- the peak after the hybrid route, if any. -/
  hybrid : Option FSDPReading

/-- both peaks are present and the second is higher than the first. -/
def fsdpHeightRises : Option FSDPReading → Option FSDPReading → Bool
  | some a, some b => decide (a.height < b.height)
  | _, _ => false

/-- mean Ga coordination of the amorphous gallium oxide ensembles against the reference model structures. -/
def R428029b86ca22fab : Record CationCoordinationComparison :=
  { value :=
      { material := "amorphous Ga2O3",
        atomsPerCell := 400,
        potential := "foundation machine-learning interatomic potential MACE-MPA-0",
        neighbourCriterion := "neighbour cutoff at the first minimum of each partial pair distribution function of the ensemble",
        preparation := "cubic cells built at a supplied reference density; the hybrid ensemble anneals relaxed random + relax structures at fixed volume, then quenches, equilibrates and optimises them",
        referenceKind := StructuralReferenceKind.modelStructures,
        referenceSource := "the 20 a-Ga2O3 reference structures of the cited earlier study (Kaewmeechai et al.), made by melt-quench with the classical potential of Blanco et al. and optimized with PBE0-TC-LRC",
        entries :=
          [ { cation := "Ga", route := .randomRelax, ensembleSize := 100,
              computedMeanCN := (4.5 : Rat), referenceMeanCN := (4.5 : Rat), referenceUncertainty := none },
            { cation := "Ga", route := .hybridAnnealQuench, ensembleSize := 20,
              computedMeanCN := (4.5 : Rat), referenceMeanCN := (4.5 : Rat), referenceUncertainty := none } ] },
    intake := arXiv_2611_29539_intake }

/-- mean Ti coordination of the amorphous titania ensembles against diffraction. -/
def R0b993b4694f2b4d7 : Record CationCoordinationComparison :=
  { value :=
      { material := "amorphous TiO2",
        atomsPerCell := 270,
        potential := "foundation machine-learning interatomic potential MACE-MPA-0",
        neighbourCriterion := "neighbour cutoff at the first minimum of each partial pair distribution function of the ensemble",
        preparation := "cubic cells built at a supplied reference density; the hybrid ensemble anneals relaxed random + relax structures at fixed volume, then quenches, equilibrates and optimises them",
        referenceKind := StructuralReferenceKind.measurement,
        referenceSource := "diffraction measurement of the cited study (Petkov et al.)",
        entries :=
          [ { cation := "Ti", route := .randomRelax, ensembleSize := 100,
              computedMeanCN := (5.2 : Rat), referenceMeanCN := (5.3 : Rat), referenceUncertainty := none },
            { cation := "Ti", route := .hybridAnnealQuench, ensembleSize := 20,
              computedMeanCN := (5.2 : Rat), referenceMeanCN := (5.3 : Rat), referenceUncertainty := none } ] },
    intake := arXiv_2611_29539_intake }

/-- mean In, Ga and Zn coordination of the amorphous indium gallium zinc oxide ensembles against EXAFS. -/
def R9b7d484908d200ff : Record CationCoordinationComparison :=
  { value :=
      { material := "amorphous InGaZnO4",
        atomsPerCell := 350,
        potential := "foundation machine-learning interatomic potential MACE-MPA-0",
        neighbourCriterion := "neighbour cutoff at the first minimum of each partial pair distribution function of the ensemble",
        preparation := "cubic cells built at a supplied reference density; the hybrid ensemble anneals relaxed random + relax structures at fixed volume, then quenches, equilibrates and optimises them",
        referenceKind := StructuralReferenceKind.measurement,
        referenceSource := "EXAFS of the cited study (Kumara et al.), with the uncertainties reported there",
        entries :=
          [ { cation := "In", route := .randomRelax, ensembleSize := 100,
              computedMeanCN := (5.3 : Rat), referenceMeanCN := (5.1 : Rat), referenceUncertainty := some (0.7 : Rat) },
            { cation := "Ga", route := .randomRelax, ensembleSize := 100,
              computedMeanCN := (4.4 : Rat), referenceMeanCN := (3.9 : Rat), referenceUncertainty := some (0.6 : Rat) },
            { cation := "Zn", route := .randomRelax, ensembleSize := 100,
              computedMeanCN := (4.2 : Rat), referenceMeanCN := (3.7 : Rat), referenceUncertainty := some (0.5 : Rat) },
            { cation := "In", route := .hybridAnnealQuench, ensembleSize := 20,
              computedMeanCN := (5.4 : Rat), referenceMeanCN := (5.1 : Rat), referenceUncertainty := some (0.7 : Rat) },
            { cation := "Ga", route := .hybridAnnealQuench, ensembleSize := 20,
              computedMeanCN := (4.3 : Rat), referenceMeanCN := (3.9 : Rat), referenceUncertainty := some (0.6 : Rat) },
            { cation := "Zn", route := .hybridAnnealQuench, ensembleSize := 20,
              computedMeanCN := (4.2 : Rat), referenceMeanCN := (3.7 : Rat), referenceUncertainty := some (0.5 : Rat) } ] },
    intake := arXiv_2611_29539_intake }

/-- X-ray structure-factor peak comparison for amorphous gallium oxide. -/
def R1be968c0783f21e6 : Record StructureFactorPeakReport :=
  { value :=
      { material := "amorphous Ga2O3",
        weighting := "X-ray, Faber–Ziman weighting with q-dependent form factors",
        ensembles := "both MACE-MPA-0 ensembles (random + relax and hybrid)",
        comparedWith := "the reference model set (Kaewmeechai et al., cited) and the measured film of the cited study (Liu et al.)",
        peakPositionsMatchFromPerAngstrom := some (2.5 : Rat),
        firstPeakLowerPercentMin := some (15 : Rat),
        firstPeakLowerPercentMax := some (20 : Rat),
        computedFirstPeakPerAngstrom := none,
        measuredFirstPeakPerAngstrom := none },
    intake := arXiv_2611_29539_intake }

/-- X-ray structure-factor first-peak positions for amorphous titania. -/
def R6a5e6a61702f1c2d : Record StructureFactorPeakReport :=
  { value :=
      { material := "amorphous TiO2",
        weighting := "X-ray, Faber–Ziman weighting with q-dependent form factors",
        ensembles := "MACE-MPA-0 ensembles; the passage does not say which",
        comparedWith := "X-ray diffraction of the cited study (Petkov et al.)",
        peakPositionsMatchFromPerAngstrom := none,
        firstPeakLowerPercentMin := none,
        firstPeakLowerPercentMax := none,
        computedFirstPeakPerAngstrom := some (1.95 : Rat),
        measuredFirstPeakPerAngstrom := some (2.28 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- Zn K-edge first-shell maximum, computed against measured. -/
def R7cbeec9ed351a7be : Record TransformPeakPositionComparison :=
  { value :=
      { material := "amorphous InGaZnO4",
        absorberEdge := "Zn K",
        feature := "first-shell maximum of the phase-corrected |chi(R)|",
        computedBy := "FEFF8.5L from static MACE-MPA-0 random + relax cells relaxed with the cell held fixed, averaged over all absorber sites and then over cells; phase-corrected with the phase of the shortest metal–O single-scattering path; thermal vibrations not included",
        cellCount := 504,
        densityGramsPerCubicCentimetre := (6.10 : Rat),
        measuredBy := "read in this paper from Fig. 4 of the cited study (Kumara et al.): phase-corrected transform of a UHV-sputtered film with 1 percent O2, k^3 weighting, Hanning window, k range not stated",
        computedPositionAngstrom := (1.969 : Rat),
        measuredPositionAngstrom := (1.934 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- Ga K-edge first-shell maximum, computed against measured. -/
def R06e090800352430b : Record TransformPeakPositionComparison :=
  { value :=
      { material := "amorphous InGaZnO4",
        absorberEdge := "Ga K",
        feature := "first-shell maximum of the phase-corrected |chi(R)|",
        computedBy := "FEFF8.5L from static MACE-MPA-0 random + relax cells relaxed with the cell held fixed, averaged over all absorber sites and then over cells; phase-corrected with the phase of the shortest metal–O single-scattering path; thermal vibrations not included",
        cellCount := 504,
        densityGramsPerCubicCentimetre := (6.10 : Rat),
        measuredBy := "read in this paper from Fig. 4 of the cited study (Kumara et al.): phase-corrected transform of a UHV-sputtered film with 1 percent O2, k^3 weighting, Hanning window, k range not stated",
        computedPositionAngstrom := (1.871 : Rat),
        measuredPositionAngstrom := (1.867 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- In K-edge first-shell maximum, computed against measured. -/
def R234e9e3a7126089a : Record TransformPeakPositionComparison :=
  { value :=
      { material := "amorphous InGaZnO4",
        absorberEdge := "In K",
        feature := "first-shell maximum of the phase-corrected |chi(R)|",
        computedBy := "FEFF8.5L from static MACE-MPA-0 random + relax cells relaxed with the cell held fixed, averaged over all absorber sites and then over cells; phase-corrected with the phase of the shortest metal–O single-scattering path; thermal vibrations not included",
        cellCount := 504,
        densityGramsPerCubicCentimetre := (6.10 : Rat),
        measuredBy := "read in this paper from Fig. 4 of the cited study (Kumara et al.): phase-corrected transform of a UHV-sputtered film with 1 percent O2, k^3 weighting, Hanning window, k range not stated",
        computedPositionAngstrom := (2.128 : Rat),
        measuredPositionAngstrom := (2.142 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- fit residual of the computed Ga K-edge spectrum of amorphous gallium oxide against the measured film. -/
def Ra1ae2705c83e49cf : Record SpectrumFitResidual :=
  { value :=
      { material := "amorphous Ga2O3",
        absorberEdge := "Ga K",
        computedBy := "FEFF8.5L from static MACE-MPA-0 random + relax cells, averaged over Ga sites and then over cells; thermal vibrations not included",
        cellCount := 100,
        measuredBy := "as-deposited film of the cited study (Reis et al.)",
        weighting := "k-squared",
        fittedParameters := "a scale, an offset, an energy shift and an extra damping term (Delta sigma squared)",
        kMinPerAngstrom := (2.5 : Rat),
        kMaxPerAngstrom := (12 : Rat),
        residual := (0.043 : Rat),
        residualScaleOffsetOnly := (0.68 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- four-fold Si percentage of the silica ensembles made with MACE-MPA-0. -/
def Rd5ca4dbf29e340cb : Record RouteCoordinationFractions :=
  { value :=
      { material := "amorphous SiO2",
        species := "Si",
        targetCoordination := "four-fold",
        potential := "MACE-MPA-0",
        neighbourCriterion := "cutoff at the first minimum of each partial pair distribution function of the ensemble",
        ensembles := "random + relax and hybrid ensembles of 648-atom cubic cells; the anneal ran at the relaxed density",
        randomRelaxPercent := (83 : Rat),
        hybridPercent := (99.3 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- four-fold Si percentage of the silica ensembles made with the BKS potential. -/
def Rabcd99f049da8bed : Record RouteCoordinationFractions :=
  { value :=
      { material := "amorphous SiO2",
        species := "Si",
        targetCoordination := "four-fold",
        potential := "classical potential of van Beest, Kramer and van Santen (BKS)",
        neighbourCriterion := "cutoff at the first minimum of each partial pair distribution function of the ensemble",
        ensembles := "random + relax and hybrid ensembles of 648-atom cubic cells from the same placements as with MACE-MPA-0; relaxation and anneal at the generation density",
        randomRelaxPercent := (89 : Rat),
        hybridPercent := (99 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- three-fold As percentage of the arsenic ensembles made with the potential of Liu et al. -/
def Rdb5f2ee24aa776db : Record RouteCoordinationFractions :=
  { value :=
      { material := "amorphous As",
        species := "As",
        targetCoordination := "three-fold",
        potential := "system-specific MACE potential of Liu et al. (cited)",
        neighbourCriterion := "the neighbour cutoff of Liu et al. (cited)",
        ensembles := "five 2000-atom cells per route",
        randomRelaxPercent := (89.3 : Rat),
        hybridPercent := (93.1 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- three-fold As percentage of the arsenic ensembles made with MACE-MPA-0. -/
def Rcb3132e5833153de : Record RouteCoordinationFractions :=
  { value :=
      { material := "amorphous As",
        species := "As",
        targetCoordination := "three-fold",
        potential := "MACE-MPA-0",
        neighbourCriterion := "the neighbour cutoff of Liu et al. (cited)",
        ensembles := "five 2000-atom cells per route",
        randomRelaxPercent := (82.6 : Rat),
        hybridPercent := (85.5 : Rat) },
    intake := arXiv_2611_29539_intake }

/-- O–O dimers in the silica ensembles made with MACE-MPA-0, before and after the anneal. -/
def Rfc670c4e359ee5d4 : Record DimerCountAfterAnneal :=
  { value :=
      { material := "amorphous SiO2",
        potential := "MACE-MPA-0",
        dimerCriterion := "an O–O pair closer than 0.85 times its minimum placement separation",
        everyRandomRelaxStructureHasDimer := true,
        hybridCellsWithoutDimer := 16,
        hybridCells := 20 },
    intake := arXiv_2611_29539_intake }

/-- first sharp diffraction peak of the silica ensembles made with MACE-MPA-0. -/
def Rf990dfbc53c988ff : Record RouteFSDP :=
  { value :=
      { material := "amorphous SiO2",
        potential := "MACE-MPA-0",
        processing := "X-ray structure factor computed on the reciprocal-lattice vectors with Faber–Ziman weighting, averaged over structures of the ensemble",
        annealDensityGramsPerCubicCentimetre := (2.12 : Rat),
        randomRelax := none,
        hybrid := some { positionPerAngstrom := (1.50 : Rat), height := (1.26 : Rat) } },
    intake := arXiv_2611_29539_intake }

/-- first sharp diffraction peak of the silica ensembles made with the BKS potential. -/
def Rdfacadebef83c42b : Record RouteFSDP :=
  { value :=
      { material := "amorphous SiO2",
        potential := "classical potential of van Beest, Kramer and van Santen (BKS)",
        processing := "X-ray structure factor computed on the reciprocal-lattice vectors with Faber–Ziman weighting, averaged over structures of the ensemble",
        annealDensityGramsPerCubicCentimetre := (2.20 : Rat),
        randomRelax := some { positionPerAngstrom := (1.70 : Rat), height := (1.06 : Rat) },
        hybrid := some { positionPerAngstrom := (1.74 : Rat), height := (1.48 : Rat) } },
    intake := arXiv_2611_29539_intake }

/-- Claim 1: For amorphous Ga2O3, TiO2 and InGaZnO4, the cation coordination numbers are close to reference models and measurements, and the X-ray structure factors reproduce the main measured peaks.

    "Close" is the paper's own test, "random + relax gives cation
    coordination within 0.5 of the references", taken as inclusive. It is
    proved for every tabulated cation, for both the random + relax and the
    hybrid ensembles. The Ga2O3 reference is a set of model structures; the
    TiO2 (diffraction) and InGaZnO4 (EXAFS) references are measurements.
    not stated: reproduce the main measured peaks: the paper reports peak positions matching above 2.5 per ångström, a first peak 15–20 percent lower for Ga2O3 and a TiO2 first peak at 1.95 against 2.28 per ångström, but it gives no criterion for when the structure factor counts as reproducing a peak. -/
theorem arXiv_2611_29539_claim_1 :
    (∀ e ∈ R428029b86ca22fab.value.entries,
        AbsDiffAtMost e.computedMeanCN e.referenceMeanCN (0.5 : Rat)) ∧
    (∀ e ∈ R0b993b4694f2b4d7.value.entries,
        AbsDiffAtMost e.computedMeanCN e.referenceMeanCN (0.5 : Rat)) ∧
    (∀ e ∈ R9b7d484908d200ff.value.entries,
        AbsDiffAtMost e.computedMeanCN e.referenceMeanCN (0.5 : Rat)) ∧
    R428029b86ca22fab.value.referenceKind = StructuralReferenceKind.modelStructures ∧
    R0b993b4694f2b4d7.value.referenceKind = StructuralReferenceKind.measurement ∧
    R9b7d484908d200ff.value.referenceKind = StructuralReferenceKind.measurement := by
  decide +kernel

/-- Claim 2: The EXAFS spectra for Ga2O3 and InGaZnO4 also capture the dominant first-shell features observed experimentally.

    For InGaZnO4, the test is the paper's own: "the first-shell maxima
    agree within \SI{0.04}{\angstrom}". It is proved for the Zn, Ga and In K
    edges against the transforms read from Kumara et al.
    not stated: capture: for a-Ga2O3 the paper reports a normalized squared residual of 0.043 (0.68 with scale and offset only) and says the fit reproduces the dominant Ga–O shell, but it gives no threshold for when a fit captures a feature. -/
theorem arXiv_2611_29539_claim_2 :
    AbsDiffAtMost R7cbeec9ed351a7be.value.computedPositionAngstrom
      R7cbeec9ed351a7be.value.measuredPositionAngstrom (0.04 : Rat) ∧
    AbsDiffAtMost R06e090800352430b.value.computedPositionAngstrom
      R06e090800352430b.value.measuredPositionAngstrom (0.04 : Rat) ∧
    AbsDiffAtMost R234e9e3a7126089a.value.computedPositionAngstrom
      R234e9e3a7126089a.value.measuredPositionAngstrom (0.04 : Rat) := by
  decide +kernel

/-- Claim 3: The hybrid route reduces bonding defects in SiO2 and As and builds the first sharp diffraction peak of SiO2.

    Bonding defects are read in two ways.
    (a) Atoms not in the target coordination (four-fold Si, three-fold As),
    as in "relaxation alone leaves \SI{17}{\percent} of Si and
    \SIrange{11}{17}{\percent} of As wrongly coordinated". Their percentage
    falls under the hybrid route with every potential tested.
    (b) O–O dimers in silica made with MACE-MPA-0. Every relaxed structure
    has one, and some annealed cells have none.
    "Builds the FSDP" is also read in two ways: with MACE-MPA-0 the
    random + relax ensemble has no FSDP and the hybrid one has one; with BKS
    the FSDP is present in both and grows higher under the hybrid route. -/
theorem arXiv_2611_29539_claim_3 :
    notInTargetCoordinationPercent Rd5ca4dbf29e340cb.value.hybridPercent <
      notInTargetCoordinationPercent Rd5ca4dbf29e340cb.value.randomRelaxPercent ∧
    notInTargetCoordinationPercent Rabcd99f049da8bed.value.hybridPercent <
      notInTargetCoordinationPercent Rabcd99f049da8bed.value.randomRelaxPercent ∧
    notInTargetCoordinationPercent Rdb5f2ee24aa776db.value.hybridPercent <
      notInTargetCoordinationPercent Rdb5f2ee24aa776db.value.randomRelaxPercent ∧
    notInTargetCoordinationPercent Rcb3132e5833153de.value.hybridPercent <
      notInTargetCoordinationPercent Rcb3132e5833153de.value.randomRelaxPercent ∧
    Rfc670c4e359ee5d4.value.everyRandomRelaxStructureHasDimer = true ∧
    0 < Rfc670c4e359ee5d4.value.hybridCellsWithoutDimer ∧
    Rf990dfbc53c988ff.value.randomRelax = none ∧
    Rf990dfbc53c988ff.value.hybrid.isSome = true ∧
    fsdpHeightRises Rdfacadebef83c42b.value.randomRelax Rdfacadebef83c42b.value.hybrid = true := by
  decide +kernel

/-!
Claim 4: By simplifying ensemble generation and standardizing structural assessment, AmorphGen makes it practical to compare amorphous models across compositions, potentials, and preparation routes, and to screen new amorphous compositions.

No theorem: the sentence is evaluative and programmatic.
not stated: simplifying: no measure of simplicity, and no comparison of workflow effort with other tools.
not stated: standardizing: no test of standardization is given.
not stated: makes it practical: wall times are reported, but no threshold of practicality is given.
not stated: screen new amorphous compositions: no screening of new compositions is carried out or evaluated.
-/

end Organum
