import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_01425_intake : Intake :=
  { source := "sha256:52675f954553f451188bd4039d07664b33c26ae010a851138cfa53a4226ab694", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- ten to the power `n`, as a rational number. -/
def arXiv_2612_01425_tenPow : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * arXiv_2612_01425_tenPow n

/-- The chirality structure of the lepton current that a lepton-flavour-violating
    axion-like particle (ALP) couples to in the decay μ⁺ → e⁺ a.
    `isotropic`: only one of the vector or the axial-vector μ–e coupling is nonzero,
    so the positron emission does not depend on the muon spin;
    `vMinusA`: the ALP couples only to left-handed leptons (C^V = −C^A);
    `vPlusA`: the ALP couples only to right-handed leptons (C^V = C^A). -/
inductive AlpLeptonCurrent where
  /-- only one of the vector or axial-vector coupling is nonzero. -/
  | isotropic
  /-- couples to a V−A current (left-handed leptons only). -/
  | vMinusA
  /-- couples to a V+A current (right-handed leptons only). -/
  | vPlusA
  deriving DecidableEq, Repr

/-- whether a bound limits its quantity from above or from below. -/
inductive BoundSide where
  /-- the quantity is bounded from above. -/
  | upper
  /-- the quantity is bounded from below. -/
  | lower
  deriving DecidableEq, Repr

/-- A projected (expected, simulation-based) confidence-level bound from a planned
    search for the lepton-flavour-violating decay μ⁺ → e⁺ a with an invisible ALP:
    the bound on a quantity (a branching ratio or an ALP parameter), its side and unit,
    the confidence level, the coupling scenario, the ALP mass, the spin rotation angle
    of the muon beam, the number of muon decays assumed, and how it was obtained.
    It is a projection, not a measured limit. -/
structure ProjectedAlpSearchBound where
  /-- the planned experiment and configuration. -/
  experiment : String
  /-- the quantity bounded. -/
  quantity : String
  /-- upper or lower bound. -/
  side : BoundSide
  /-- the value of the bound, in `unit`. -/
  bound : Rat
  /-- the unit of `bound` ("" when dimensionless). -/
  unit : String
  /-- the confidence level, in percent. -/
  confidenceLevelPercent : Nat
  /-- the ALP coupling scenario. -/
  current : AlpLeptonCurrent
  /-- the ALP mass the bound holds for. -/
  alpMass : String
  /-- the muon spin rotation angle by the Wien Filter, in degrees. -/
  spinRotationDeg : Nat
  /-- the muon beam polarization assumed in the simulation, in percent. -/
  beamPolarizationPercent : Nat
  /-- the number of muon decays detected by the calorimeter assumed. -/
  muonDecaysDetected : Nat
  /-- the run period this number of decays corresponds to. -/
  runPeriod : String
  /-- how the bound was obtained. -/
  method : String
  /-- where the bound comes from. -/
  source : String

/-- Projected 90% C.L. upper limit on BR(μ⁺ → e⁺ a), isotropic coupling, m_a ≃ 0,
    spin rotation 60°, 10^14 muon decays detected by the ECAL, response profiled. -/
def R054f3a25c77bc0ef : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "branching ratio BR(mu+ -> e+ a)"
        side := .upper
        bound := (6.3 : Rat) / arXiv_2612_01425_tenPow 8
        unit := ""
        confidenceLevelPercent := 90
        current := .isotropic
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "expected limit from a background-only Asimov data set with a three-dimensional binned profile likelihood in reconstructed positron energy, polar and azimuthal angle; signal and Michel templates from full detector simulation (MACESW) convolved with a Crystal Ball ECAL response; the seven ECAL response coefficients profiled as nuisance parameters with Gaussian priors from a simulated calibration; Michel decay taken as the sole background"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Projected 90% C.L. upper limit on BR(μ⁺ → e⁺ a), V−A coupling, m_a ≃ 0,
    spin rotation 60°, 10^14 muon decays detected by the ECAL, response profiled. -/
def Re2569555f25054fd : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "branching ratio BR(mu+ -> e+ a)"
        side := .upper
        bound := (2.0 : Rat) / arXiv_2612_01425_tenPow 7
        unit := ""
        confidenceLevelPercent := 90
        current := .vMinusA
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "expected limit from a background-only Asimov data set with a three-dimensional binned profile likelihood in reconstructed positron energy, polar and azimuthal angle; signal and Michel templates from full detector simulation (MACESW) convolved with a Crystal Ball ECAL response; the seven ECAL response coefficients profiled as nuisance parameters with Gaussian priors from a simulated calibration; Michel decay taken as the sole background"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Projected 90% C.L. upper limit on BR(μ⁺ → e⁺ a), V+A coupling, m_a ≃ 0,
    spin rotation 60°, 10^14 muon decays detected by the ECAL, response profiled. -/
def Redf4b5c66fc14a85 : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "branching ratio BR(mu+ -> e+ a)"
        side := .upper
        bound := (3.0 : Rat) / arXiv_2612_01425_tenPow 8
        unit := ""
        confidenceLevelPercent := 90
        current := .vPlusA
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "expected limit from a background-only Asimov data set with a three-dimensional binned profile likelihood in reconstructed positron energy, polar and azimuthal angle; signal and Michel templates from full detector simulation (MACESW) convolved with a Crystal Ball ECAL response; the seven ECAL response coefficients profiled as nuisance parameters with Gaussian priors from a simulated calibration; Michel decay taken as the sole background"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Projected 90% C.L. lower limit on the ALP decay constant f_a, isotropic coupling,
    m_a ≃ 0, spin rotation 60°, 10^14 muon decays detected by the ECAL. -/
def R8e2092a5bf9017dc : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "ALP decay constant f_a"
        side := .lower
        bound := (1.8 : Rat) * arXiv_2612_01425_tenPow 10
        unit := "GeV"
        confidenceLevelPercent := 90
        current := .isotropic
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "computed from the projected upper limit on BR(mu+ -> e+ a) for the same coupling through the paper's relation between the branching ratio and f_a, with one of the vector or axial-vector mu-e couplings set to one and the other to zero"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Projected 90% C.L. lower limit on the ALP decay constant f_a, V+A coupling,
    m_a ≃ 0, spin rotation 60°, 10^14 muon decays detected by the ECAL. -/
def R45fae52b7cca36d6 : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "ALP decay constant f_a"
        side := .lower
        bound := (3.6 : Rat) * arXiv_2612_01425_tenPow 10
        unit := "GeV"
        confidenceLevelPercent := 90
        current := .vPlusA
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "computed from the projected upper limit on BR(mu+ -> e+ a) for the same coupling through the paper's relation between the branching ratio and f_a, with vector and axial-vector mu-e couplings equal and of unit size (V+A benchmark)"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Projected 90% C.L. lower limit on the ALP decay constant f_a, V−A coupling,
    m_a ≃ 0, spin rotation 60°, 10^14 muon decays detected by the ECAL. -/
def Rc89b208c4e70af29 : Record ProjectedAlpSearchBound :=
  { value :=
      { experiment := "proposed MACE Phase-I search, ECAL alone, with Wien Filter muon spin rotation"
        quantity := "ALP decay constant f_a"
        side := .lower
        bound := (1.4 : Rat) * arXiv_2612_01425_tenPow 10
        unit := "GeV"
        confidenceLevelPercent := 90
        current := .vMinusA
        alpMass := "practically massless ALP (m_a ≃ 0)"
        spinRotationDeg := 60
        beamPolarizationPercent := 95
        muonDecaysDetected := 10 ^ 14
        runPeriod := "approximately one year of data taking"
        method := "computed from the projected upper limit on BR(mu+ -> e+ a) for the same coupling through the paper's relation between the branching ratio and f_a, with vector and axial-vector mu-e couplings of unit size and opposite sign (V-A benchmark)"
        source := "this paper (projection)" }
    intake := arXiv_2612_01425_intake }

/-- Claim 1: We project that, with $10^{14}$ muon decays detected by the ECAL (corresponding to approximately one year of data taking), MACE can reach a 90\% C.L.\ sensitivity on $\mathrm{BR}(μ^+ \to e^+ a)$ of $6.3\times10^{-8}$, $2.0\times10^{-7}$, $3.0\times10^{-8}$, for a practically massless ALP coupling with, respectively, an isotropic, $V-A$, or $V+A$ current. -/
theorem arXiv_2612_01425_claim_1 :
    R054f3a25c77bc0ef.value.current = .isotropic ∧
    R054f3a25c77bc0ef.value.side = .upper ∧
    R054f3a25c77bc0ef.value.confidenceLevelPercent = 90 ∧
    R054f3a25c77bc0ef.value.muonDecaysDetected = 10 ^ 14 ∧
    R054f3a25c77bc0ef.value.bound = (6.3 : Rat) / arXiv_2612_01425_tenPow 8 ∧
    Re2569555f25054fd.value.current = .vMinusA ∧
    Re2569555f25054fd.value.side = .upper ∧
    Re2569555f25054fd.value.confidenceLevelPercent = 90 ∧
    Re2569555f25054fd.value.muonDecaysDetected = 10 ^ 14 ∧
    Re2569555f25054fd.value.bound = (2.0 : Rat) / arXiv_2612_01425_tenPow 7 ∧
    Redf4b5c66fc14a85.value.current = .vPlusA ∧
    Redf4b5c66fc14a85.value.side = .upper ∧
    Redf4b5c66fc14a85.value.confidenceLevelPercent = 90 ∧
    Redf4b5c66fc14a85.value.muonDecaysDetected = 10 ^ 14 ∧
    Redf4b5c66fc14a85.value.bound = (3.0 : Rat) / arXiv_2612_01425_tenPow 8 := by
  decide +kernel

/-- Claim 2: This translates into lower bounds on the ALP decay constant above $10^{10}$\,GeV, offering a highly competitive approach for exploring ultralight new physics and dark sectors.
    not stated: highly competitive: the paper compares with other searches only through a figure whose values it does not print, and gives no criterion for "highly competitive". -/
theorem arXiv_2612_01425_claim_2 :
    R8e2092a5bf9017dc.value.current = .isotropic ∧
    R8e2092a5bf9017dc.value.side = .lower ∧
    R8e2092a5bf9017dc.value.unit = "GeV" ∧
    arXiv_2612_01425_tenPow 10 < R8e2092a5bf9017dc.value.bound ∧
    Rc89b208c4e70af29.value.current = .vMinusA ∧
    Rc89b208c4e70af29.value.side = .lower ∧
    Rc89b208c4e70af29.value.unit = "GeV" ∧
    arXiv_2612_01425_tenPow 10 < Rc89b208c4e70af29.value.bound ∧
    R45fae52b7cca36d6.value.current = .vPlusA ∧
    R45fae52b7cca36d6.value.side = .lower ∧
    R45fae52b7cca36d6.value.unit = "GeV" ∧
    arXiv_2612_01425_tenPow 10 < R45fae52b7cca36d6.value.bound := by
  decide +kernel

end Organum
