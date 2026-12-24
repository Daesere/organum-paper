import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_15767_intake : Intake :=
  { source := "sha256:b93ff782c9d67a98880b4eb5654fee284a4481aa1abfb4b033650773e271b8f4", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- the approach by which a thermal-expansion or lattice-dynamics result was
    obtained, as a paper names it. -/
inductive ThermalExpansionApproach where
  /-- harmonic phonons at fixed volumes, with volume dependence (quasi-harmonic
      approximation and mode Grüneisen parameters). -/
  | quasiHarmonic
  /-- modified quasi-harmonic approximation: vibrational free energies at
      dynamically unstable volumes extrapolated from stable volumes. -/
  | quasiHarmonicModified
  /-- temperature-dependent effective potential: effective second-order force
      constants fitted to thermally sampled configurations. -/
  | temperatureDependentEffectivePotential
  /-- molecular dynamics driven by a machine-learned interatomic potential
      trained on first-principles data. -/
  | mlMolecularDynamics
  /-- X-ray diffraction measurement. -/
  | xrayDiffraction
  deriving DecidableEq, Repr

/-- the sign a paper reports for a quantity, without a number. -/
inductive ReportedSign where
  /-- reported as negative. -/
  | negative
  /-- reported as positive. -/
  | positive
  deriving DecidableEq, Repr

/-- a reported sign of a quantity for a stated subject, with how it was
    obtained. Differs from a numeric record in carrying only the sign the
    paper states. -/
structure SignObservation where
  /-- the material or system. -/
  subject : String
  /-- the quantity whose sign is reported, and for which part of the system. -/
  quantity : String
  /-- the approach that produced it. -/
  approach : ThermalExpansionApproach
  /-- the reported sign. -/
  sign : ReportedSign
  /-- how the value was obtained and under which conditions. -/
  howObtained : String
  /-- where it comes from. -/
  source : String

/-- the direction in which a lattice parameter changes with rising temperature. -/
inductive LatticeTrend where
  /-- the lattice parameter decreases with rising temperature (negative thermal expansion). -/
  | contracting
  /-- the lattice parameter increases with rising temperature. -/
  | expanding
  deriving DecidableEq, Repr

/-- a reported direction of the temperature dependence of a lattice parameter,
    over a temperature range. -/
structure LatticeTrendObservation where
  /-- the material. -/
  material : String
  /-- the approach that produced it. -/
  approach : ThermalExpansionApproach
  /-- the temperature (K) above which the trend is reported, when the paper
      states one; `none` when it states only the range investigated. -/
  fromK : Option Rat
  /-- the reported direction. -/
  trend : LatticeTrend
  /-- how it was obtained. -/
  howObtained : String
  /-- where it comes from. -/
  source : String

/-- the direction of a reported change. -/
inductive ChangeDirection where
  /-- the quantity increases. -/
  | increase
  /-- the quantity decreases. -/
  | decrease
  deriving DecidableEq, Repr

/-- a reported approximate relative change, in percent, of a structural
    quantity as temperature rises, with its direction. -/
structure ApproxPercentChange where
  /-- the structural unit the quantity belongs to. -/
  subject : String
  /-- the quantity that changes. -/
  quantity : String
  /-- the approach that produced it. -/
  approach : ThermalExpansionApproach
  /-- the direction of the change. -/
  direction : ChangeDirection
  /-- the size of the change as stated (approximate), in percent. -/
  approxPercent : Rat
  /-- the temperature span the change refers to. -/
  over : String
  /-- how it was obtained. -/
  howObtained : String
  /-- where it comes from. -/
  source : String

/-- the material of this paper, named without formula digits. -/
private def zrvMaterial : String := "cubic zirconium divanadate"

/-- the sign of the mode Grüneisen parameters of the low-frequency phonon modes. -/
def R5224df3bdf4adf87 : Record SignObservation :=
  { value :=
      { subject := zrvMaterial,
        quantity := "mode-resolved Grüneisen parameters of the low-frequency phonon modes",
        approach := .quasiHarmonic,
        sign := .negative,
        howObtained := "harmonic phonons by finite displacements in a supercell with dispersion-corrected PBE, at the ground-state volume V0 and at a contraction of 0.9985^3 × V0, about 0.5 percent of V0, chosen to keep the spectrum dynamically stable",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the measured lattice-parameter trend, main-text reading: decrease from 400 K. -/
def Rcd279f72bde6255b : Record LatticeTrendObservation :=
  { value :=
      { material := zrvMaterial,
        approach := .xrayDiffraction,
        fromK := some (400 : Rat),
        trend := .contracting,
        howObtained := "in situ high-temperature high-energy synchrotron X-ray diffraction of a sol-gel synthesised single-phase powder, lattice parameter from indexing of diffraction peaks; the contraction is reported to weaken at the upper temperatures",
        source := "this paper (in-house measurement)" },
    intake := arXiv_2611_15767_intake }

/-- the measured lattice-parameter trend, supplementary reading: contraction from 300 K onward. -/
def R9e65fff658b07ac3 : Record LatticeTrendObservation :=
  { value :=
      { material := zrvMaterial,
        approach := .xrayDiffraction,
        fromK := some (300 : Rat),
        trend := .contracting,
        howObtained := "in situ X-ray diffraction: reflections shifting towards higher angles, i.e. decreasing lattice-plane spacing, read through Bragg's law",
        source := "this paper (in-house measurement, supplementary information)" },
    intake := arXiv_2611_15767_intake }

/-- the lattice-parameter trend computed with the modified quasi-harmonic approximation. -/
def R39509c6b4f208059 : Record LatticeTrendObservation :=
  { value :=
      { material := zrvMaterial,
        approach := .quasiHarmonicModified,
        fromK := none,
        trend := .contracting,
        howObtained := "modified quasi-harmonic approximation with dispersion-corrected PBE: vibrational free energies at contracted volumes extrapolated linearly from dynamically stable volumes, Vinet fit of the free energy at each temperature; over the investigated temperature range, with magnitude and temperature dependence markedly different from experiment",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the lattice-parameter trend computed with TDEP. -/
def R037a53c39908a3de : Record LatticeTrendObservation :=
  { value :=
      { material := zrvMaterial,
        approach := .temperatureDependentEffectivePotential,
        fromK := some (400 : Rat),
        trend := .contracting,
        howObtained := "stochastic temperature-dependent effective potential with forces from a machine-learned interatomic potential, free energy minimised over volume by a Vinet fit at each temperature",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the lattice-parameter trend computed with machine-learned-potential molecular dynamics. -/
def R737f2e5caeeb6026 : Record LatticeTrendObservation :=
  { value :=
      { material := zrvMaterial,
        approach := .mlMolecularDynamics,
        fromK := some (400 : Rat),
        trend := .contracting,
        howObtained := "molecular dynamics in the NPT ensemble at zero pressure driven by an on-the-fly trained machine-learned interatomic potential; normalized lattice parameter a/a400 averaged over the equilibrated trajectory, curve nearly overlapping the experimental one",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the change of the transversal displacement of the Zr–O–V linkage with temperature. -/
def R3250bceb6cb72cea : Record ApproxPercentChange :=
  { value :=
      { subject := "Zr–O–V linkage",
        quantity := "transversal displacement u_T of the bridging oxygen",
        approach := .mlMolecularDynamics,
        direction := .increase,
        approxPercent := (40 : Rat),
        over := "with increasing simulated temperature",
        howObtained := "perpendicular distance of the bridging O from the line joining the linked cations, averaged over the machine-learned-potential MD trajectories",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the change of the transversal displacement of the V–O–V linkage with temperature. -/
def R1aff85c8244ed56f : Record ApproxPercentChange :=
  { value :=
      { subject := "V–O–V linkage",
        quantity := "transversal displacement u_T of the bridging oxygen",
        approach := .mlMolecularDynamics,
        direction := .increase,
        approxPercent := (40 : Rat),
        over := "with increasing simulated temperature",
        howObtained := "perpendicular distance of the bridging O from the line joining the linked cations, averaged over the machine-learned-potential MD trajectories",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- the change of the Zr–O–V bond angle with temperature. -/
def R8668cadef40299b2 : Record ApproxPercentChange :=
  { value :=
      { subject := "Zr–O–V inter-polyhedral linkage",
        quantity := "Zr–O–V bond angle",
        approach := .mlMolecularDynamics,
        direction := .decrease,
        approxPercent := (2.5 : Rat),
        over := "with increasing simulated temperature, monotonically",
        howObtained := "bond angle averaged over the machine-learned-potential MD trajectories",
        source := "this paper" },
    intake := arXiv_2611_15767_intake }

/-- Claim 1: Quasi-harmonic lattice-dynamical calculations identify low-frequency phonon modes with negative Grüneisen parameters as inexpensive screening descriptors

    Proved part: the quasi-harmonic calculation gives negative mode Grüneisen
    parameters for the low-frequency phonon modes.
    not stated: inexpensive: the paper measures or compares no computational cost.
    not stated: screening descriptors: the paper screens no set of materials and gives no test of a descriptor's screening performance. -/
theorem arXiv_2611_15767_claim_1 :
    R5224df3bdf4adf87.value.approach = .quasiHarmonic ∧
    R5224df3bdf4adf87.value.sign = .negative := by
  decide +kernel

/-!
Claim 2: TDEP incorporates finite-temperature anharmonicity

No theorem: the sentence describes what the TDEP method does by construction
(force constants fitted to thermally sampled configurations), not an observed
result; no record can state it without changing its meaning.
-/

/-- Claim 3: ML-MD further reveals temperature-dependent structural distortions that drive the lattice contraction

    Proved part: in the ML-MD simulations the transversal displacements of both
    linkages increase and the Zr–O–V angle decreases with temperature, and the
    ML-MD lattice parameter contracts.
    not stated: drive: the paper gives no test of causation between the distortions and the contraction; it is an interpretation. -/
theorem arXiv_2611_15767_claim_3 :
    R3250bceb6cb72cea.value.approach = .mlMolecularDynamics ∧
    R3250bceb6cb72cea.value.direction = .increase ∧
    R1aff85c8244ed56f.value.approach = .mlMolecularDynamics ∧
    R1aff85c8244ed56f.value.direction = .increase ∧
    R8668cadef40299b2.value.approach = .mlMolecularDynamics ∧
    R8668cadef40299b2.value.direction = .decrease ∧
    R737f2e5caeeb6026.value.approach = .mlMolecularDynamics ∧
    R737f2e5caeeb6026.value.trend = .contracting := by
  decide +kernel

/-- Claim 4: The observations are further corroborated with X-ray diffraction (XRD) measurements.

    Proved part: the XRD lattice parameter contracts (under both readings of the
    onset), and the lattice parameters from QHA_mod, TDEP and ML-MD contract too.
    not stated: corroborated: the paper gives no criterion for when computed and measured behaviour corroborate each other; only the shared sign of the thermal expansion is checked. -/
theorem arXiv_2611_15767_claim_4 :
    Rcd279f72bde6255b.value.approach = .xrayDiffraction ∧
    Rcd279f72bde6255b.value.trend = .contracting ∧
    R9e65fff658b07ac3.value.approach = .xrayDiffraction ∧
    R9e65fff658b07ac3.value.trend = .contracting ∧
    R39509c6b4f208059.value.trend = .contracting ∧
    R037a53c39908a3de.value.trend = .contracting ∧
    R737f2e5caeeb6026.value.trend = .contracting := by
  decide +kernel

/-- Claim 5: The concurrent increase in transverse displacement (uT) provides microscopic evidence for a quasi-rigid-unit-mode (QRUM) mechanism underlying the NTE behaviour at elevated temperatures.

    Proved part: in ML-MD the transversal displacement of both linkages increases
    with temperature, and the ML-MD lattice contracts above 400 K.
    not stated: provides microscopic evidence for a quasi-rigid-unit-mode (QRUM) mechanism: the paper gives no test by which an increase of u_T establishes a QRUM mechanism; it is an interpretation. -/
theorem arXiv_2611_15767_claim_5 :
    R3250bceb6cb72cea.value.direction = .increase ∧
    R1aff85c8244ed56f.value.direction = .increase ∧
    R737f2e5caeeb6026.value.approach = .mlMolecularDynamics ∧
    R737f2e5caeeb6026.value.trend = .contracting ∧
    R737f2e5caeeb6026.value.fromK = some (400 : Rat) := by
  decide +kernel

/-!
Claim 6: This is consistent with previous reports on other framework materials,
including ZrW2O7, where collective polyhedral rotations and transverse atomic
motions have been linked to NTE.

No theorem: the paper reports no result on ZrW2O7 (it cites work on ZrW2O8 and
ScF3 only in words) and gives no criterion for consistency.

Claim 7: Overall, our results demonstrate how relatively inexpensive
lattice-dynamical descriptors can identify potential NTE materials, while
higher-level anharmonic simulations can then resolve the underlying structural
mechanisms at the atomic scale.

No theorem: the sentence is a programmatic summary; no materials are screened,
no cost is measured and no test of "identify" or "resolve" is given.
-/

end Organum
