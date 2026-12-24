import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_17904_intake : Intake :=
  { source := "sha256:c59b29f277174eae201928135f0aa9c991d42124dda83728c90815ea89c2aced", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8fbe21423f6a", submitter := "organum-reader" }

/-- Which of the two kaon-momentum solutions of fixed-target two-body kinematics
    at a given laboratory angle is kept by the momentum selection. When the
    kinematics is double valued, the high-momentum solution and the
    low-momentum solution are distinct branches. -/
inductive TwoBodyKinematicBranch where
  | highMomentum
  | lowMomentum
  deriving DecidableEq, Repr

/-- A projected sensitivity of a planned missing-mass search for a narrow state.
    It is computed from a simulation of the planned measurement, not measured.
    It gives the median expected upper limit and the median local discovery
    threshold on a production cross section for one beam setting and one exposure. -/
structure ProjectedMissingMassSensitivity where
  /-- the reaction in which the missing mass is reconstructed -/
  reaction : String
  /-- the searched state -/
  searchedState : String
  /-- assumed true mass of the narrow searched state, in GeV/c^2 (intrinsic width neglected) -/
  assumedMass : Rat
  /-- incident pion beam momentum, in GeV/c -/
  beamMomentum : Rat
  /-- centre-of-mass energy sqrt(s), in GeV -/
  sqrtS : Rat
  /-- beam time of the separate exposure at this setting, in days -/
  exposureDays : Nat
  /-- lower edge of the laboratory kaon polar-angle interval of the average, in degrees -/
  labAngleLow : Nat
  /-- upper edge of the laboratory kaon polar-angle interval of the average, in degrees -/
  labAngleHigh : Nat
  /-- kinematic branch of the kaon on which the cross section is defined -/
  branch : TwoBodyKinematicBranch
  /-- angular template used for the signal -/
  angularTemplate : String
  /-- experiment whose resolutions, efficiency and continuum are adopted -/
  detectorInputsSource : String
  /-- which detector inputs are adopted from that experiment -/
  detectorInputs : String
  /-- the observable the limit and threshold refer to -/
  observable : String
  /-- median expected upper limit at ninety percent confidence level, in microbarn per steradian -/
  medianExpectedUpperLimitNinetyPercentCL : Rat
  /-- how the upper limit is obtained -/
  limitMethod : String
  /-- cross section giving a median local significance of five standard deviations
      at the assumed mass, in microbarn per steradian -/
  medianLocalFiveSigmaThreshold : Rat
  /-- how the discovery threshold is obtained -/
  thresholdMethod : String
  /-- where the numbers come from -/
  origin : String

/-- Spin-parity assignment of a spin one-half state: positive or negative parity. -/
inductive ThetaSpinHalfParity where
  | positive
  | negative
  deriving DecidableEq, Repr

/-- The coupling form at the kaon-nucleon-Theta vertex of a nucleon-exchange
    Born amplitude: pseudoscalar (PS) or pseudovector (PV). -/
inductive KNThetaVertexCoupling where
  | pseudoscalar
  | pseudovector
  deriving DecidableEq, Repr

/-- Form-factor prescription of a nucleon-exchange Born amplitude: the static
    form factor F_s or the covariant form factor F_c. -/
inductive NucleonExchangeFormFactor where
  | staticForm
  | covariantForm
  deriving DecidableEq, Repr

/-- One entry of a projected width conversion at one beam momentum: the model
    coefficient k between angle-averaged cross section and width, and the
    resulting median expected width upper limit (cross-section limit divided by k). -/
structure WidthConversionEntry where
  /-- incident pion beam momentum, in GeV/c -/
  beamMomentum : Rat
  /-- coefficient k, in (microbarn per steradian) per MeV -/
  kCoefficient : Rat
  /-- median expected ninety percent CL width upper limit, in MeV -/
  widthUpperLimit : Rat
  deriving DecidableEq

/-- One model variant of a nonresonant nucleon-exchange conversion from a
    projected cross-section limit to a projected width upper limit, with its
    entries at each beam momentum. -/
structure NucleonExchangeWidthConversionRow where
  /-- assumed spin-parity of the state -/
  parity : ThetaSpinHalfParity
  /-- vertex coupling of the variant -/
  vertex : KNThetaVertexCoupling
  /-- form factor of the variant -/
  formFactor : NucleonExchangeFormFactor
  /-- assumed mass of the state, in GeV/c^2 -/
  assumedMass : Rat
  /-- beam time of each separate exposure, in days -/
  exposureDays : Nat
  /-- kinematic branch on which k is evaluated -/
  branch : TwoBodyKinematicBranch
  /-- the production model -/
  model : String
  /-- the entries at each beam momentum -/
  entries : List WidthConversionEntry
  /-- where the numbers come from -/
  origin : String

/-- A decay width reported by another experiment, as a central value with a
    quoted uncertainty, both in MeV. -/
structure ReportedDecayWidth where
  /-- the state -/
  state : String
  /-- central value, in MeV -/
  central : Rat
  /-- quoted uncertainty, in MeV -/
  uncertainty : Rat
  /-- data from which it was extracted -/
  data : String
  /-- what the quoted uncertainty covers -/
  uncertaintyScope : String
  /-- where it comes from -/
  source : String

/-- Projected sensitivity at the E19 beam momentum. -/
def R8b4a325a925e2f11 : Record ProjectedMissingMassSensitivity :=
  { value :=
      { reaction := "pi- p -> K- X, missing mass on a liquid-hydrogen target at HIAF-HIRIBL"
        searchedState := "Theta+ (narrow, intrinsic width neglected)"
        assumedMass := 1.540
        beamMomentum := 2.01
        sqrtS := 2.16
        exposureDays := 10
        labAngleLow := 2
        labAngleHigh := 15
        branch := TwoBodyKinematicBranch.highMomentum
        angularTemplate := "pseudovector (PV) nucleon-exchange angular template"
        detectorInputsSource := "J-PARC E19"
        detectorInputs := "momentum and angle resolutions, total detection efficiency (kaon-decay factor recomputed) and genuine-kaon continuum density"
        observable := "laboratory differential cross section averaged over the stated polar-angle interval and full azimuth on the selected branch"
        medianExpectedUpperLimitNinetyPercentCL := 0.0293
        limitMethod := "background-only Asimov data, CLs prescription, profile likelihood with freely profiled quadratic background deformation"
        medianLocalFiveSigmaThreshold := 0.0894
        thresholdMethod := "signal-plus-background Asimov data, local significance at the fixed assumed mass"
        origin := "computed in this paper (sensitivity projection)" }
    intake := arXiv_2611_17904_intake }

/-- Projected sensitivity at the proposed N*(2400) formation beam momentum. -/
def R0c80f64e273a3ba2 : Record ProjectedMissingMassSensitivity :=
  { value :=
      { reaction := "pi- p -> K- X, missing mass on a liquid-hydrogen target at HIAF-HIRIBL"
        searchedState := "Theta+ (narrow, intrinsic width neglected)"
        assumedMass := 1.540
        beamMomentum := 2.586
        sqrtS := 2.4
        exposureDays := 10
        labAngleLow := 2
        labAngleHigh := 15
        branch := TwoBodyKinematicBranch.highMomentum
        angularTemplate := "pseudovector (PV) nucleon-exchange angular template"
        detectorInputsSource := "J-PARC E19"
        detectorInputs := "momentum and angle resolutions, total detection efficiency (kaon-decay factor recomputed) and genuine-kaon continuum density"
        observable := "laboratory differential cross section averaged over the stated polar-angle interval and full azimuth on the selected branch"
        medianExpectedUpperLimitNinetyPercentCL := 0.0356
        limitMethod := "background-only Asimov data, CLs prescription, profile likelihood with freely profiled quadratic background deformation"
        medianLocalFiveSigmaThreshold := 0.109
        thresholdMethod := "signal-plus-background Asimov data, local significance at the fixed assumed mass"
        origin := "computed in this paper (sensitivity projection)" }
    intake := arXiv_2611_17904_intake }

/-- Positive parity, PS vertex, static form factor. -/
def R97eccba6d0c7057f : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.positive
        vertex := KNThetaVertexCoupling.pseudoscalar
        formFactor := NucleonExchangeFormFactor.staticForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka"
        entries := [{ beamMomentum := 2.01, kCoefficient := 7.51, widthUpperLimit := 0.0039 },
                    { beamMomentum := 2.586, kCoefficient := 5.37, widthUpperLimit := 0.00664 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Positive parity, PS vertex, covariant form factor. -/
def Rf5684c56a2368a64 : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.positive
        vertex := KNThetaVertexCoupling.pseudoscalar
        formFactor := NucleonExchangeFormFactor.covariantForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka"
        entries := [{ beamMomentum := 2.01, kCoefficient := 3.85, widthUpperLimit := 0.00762 },
                    { beamMomentum := 2.586, kCoefficient := 1.22, widthUpperLimit := 0.0292 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Positive parity, PV vertex, static form factor. -/
def R4dbc79fb99c8b8d0 : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.positive
        vertex := KNThetaVertexCoupling.pseudovector
        formFactor := NucleonExchangeFormFactor.staticForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.901, widthUpperLimit := 0.0325 },
                    { beamMomentum := 2.586, kCoefficient := 1.98, widthUpperLimit := 0.0179 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Positive parity, PV vertex, covariant form factor. -/
def R2fe13ba01936b933 : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.positive
        vertex := KNThetaVertexCoupling.pseudovector
        formFactor := NucleonExchangeFormFactor.covariantForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.461, widthUpperLimit := 0.0634 },
                    { beamMomentum := 2.586, kCoefficient := 0.45, widthUpperLimit := 0.079 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Negative parity, PS vertex, static form factor. -/
def Ra189efb748ded19b : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.negative
        vertex := KNThetaVertexCoupling.pseudoscalar
        formFactor := NucleonExchangeFormFactor.staticForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka, scalar Theta vertex"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.149, widthUpperLimit := 0.196 },
                    { beamMomentum := 2.586, kCoefficient := 0.107, widthUpperLimit := 0.333 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Negative parity, PS vertex, covariant form factor. -/
def R331119c33b54b72d : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.negative
        vertex := KNThetaVertexCoupling.pseudoscalar
        formFactor := NucleonExchangeFormFactor.covariantForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka, scalar Theta vertex"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.0765, widthUpperLimit := 0.383 },
                    { beamMomentum := 2.586, kCoefficient := 0.0243, widthUpperLimit := 1.47 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Negative parity, PV vertex, static form factor. -/
def R8b1dacbaab8b1681 : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.negative
        vertex := KNThetaVertexCoupling.pseudovector
        formFactor := NucleonExchangeFormFactor.staticForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka, scalar Theta vertex"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.475, widthUpperLimit := 0.0617 },
                    { beamMomentum := 2.586, kCoefficient := 0.791, widthUpperLimit := 0.045 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- Negative parity, PV vertex, covariant form factor. -/
def R961698a93a4a9158 : Record NucleonExchangeWidthConversionRow :=
  { value :=
      { parity := ThetaSpinHalfParity.negative
        vertex := KNThetaVertexCoupling.pseudovector
        formFactor := NucleonExchangeFormFactor.covariantForm
        assumedMass := 1.540
        exposureDays := 10
        branch := TwoBodyKinematicBranch.highMomentum
        model := "nonresonant s-channel nucleon-exchange Born amplitudes of Hyodo, Hosaka and Oka, scalar Theta vertex"
        entries := [{ beamMomentum := 2.01, kCoefficient := 0.243, widthUpperLimit := 0.12 },
                    { beamMomentum := 2.586, kCoefficient := 0.18, widthUpperLimit := 0.198 }]
        origin := "computed in this paper" }
    intake := arXiv_2611_17904_intake }

/-- The Theta+ width reported by the DIANA Collaboration, as cited by this paper. -/
def Rd25da58b97a69881 : Record ReportedDecayWidth :=
  { value :=
      { state := "Theta+"
        central := 0.34
        uncertainty := 0.10
        data := "K+ Xe data (formation measurement)"
        uncertaintyScope := "quoted uncertainty excludes the systematic uncertainties of the extraction"
        source := "DIANA Collaboration, cited by this paper" }
    intake := arXiv_2611_17904_intake }

/-- The eight width-conversion rows recorded from the two tables of this paper. -/
def arXiv_2611_17904_bornRows : List NucleonExchangeWidthConversionRow :=
  [R97eccba6d0c7057f.value, Rf5684c56a2368a64.value, R4dbc79fb99c8b8d0.value,
   R2fe13ba01936b933.value, Ra189efb748ded19b.value, R331119c33b54b72d.value,
   R8b1dacbaab8b1681.value, R961698a93a4a9158.value]

/-- The recorded width-conversion rows for one spin-parity assignment. -/
def arXiv_2611_17904_rowsWithParity (p : ThetaSpinHalfParity) :
    List NucleonExchangeWidthConversionRow :=
  arXiv_2611_17904_bornRows.filter (fun r => decide (r.parity = p))

/-- All projected width upper limits of a list of rows, over every beam setting. -/
def nucleonExchangeWidthLimits : List NucleonExchangeWidthConversionRow → List Rat
  | [] => []
  | r :: rs => r.entries.map (fun e => e.widthUpperLimit) ++ nucleonExchangeWidthLimits rs

/-- A projected width upper limit tests a reported width when it lies below the
    reported central value. This is the paper's own criterion: in its summary,
    limits lying below the DIANA central value indicate sensitivity to that width
    scale. It differs from a comparison with the central value minus the
    uncertainty, which the paper does not use. -/
def testsReportedWidth (limit : Rat) (reported : ReportedDecayWidth) : Prop :=
  limit < reported.central

/-- The width test is decidable. -/
instance testsReportedWidthDecidable (limit : Rat) (reported : ReportedDecayWidth) :
    Decidable (testsReportedWidth limit reported) :=
  inferInstanceAs (Decidable (limit < reported.central))

/-- Claim 1: With the E19 resolutions, efficiency, and continuum, separate 10-day exposures at pion momenta of 2.01 and 2.586 GeV/$c$ give background-only median expected 90% CL upper limits of 0.0293 and 0.0356 $μ$b/sr, respectively, on the differential cross section averaged over $2^\circ$ to $15^\circ$ on the selected high-momentum branch -/
theorem arXiv_2611_17904_claim_1 :
    R8b4a325a925e2f11.value.detectorInputsSource = "J-PARC E19" ∧
    R8b4a325a925e2f11.value.beamMomentum = 2.01 ∧
    R8b4a325a925e2f11.value.exposureDays = 10 ∧
    R8b4a325a925e2f11.value.labAngleLow = 2 ∧
    R8b4a325a925e2f11.value.labAngleHigh = 15 ∧
    R8b4a325a925e2f11.value.branch = TwoBodyKinematicBranch.highMomentum ∧
    R8b4a325a925e2f11.value.medianExpectedUpperLimitNinetyPercentCL = 0.0293 ∧
    R0c80f64e273a3ba2.value.detectorInputsSource = "J-PARC E19" ∧
    R0c80f64e273a3ba2.value.beamMomentum = 2.586 ∧
    R0c80f64e273a3ba2.value.exposureDays = 10 ∧
    R0c80f64e273a3ba2.value.labAngleLow = 2 ∧
    R0c80f64e273a3ba2.value.labAngleHigh = 15 ∧
    R0c80f64e273a3ba2.value.branch = TwoBodyKinematicBranch.highMomentum ∧
    R0c80f64e273a3ba2.value.medianExpectedUpperLimitNinetyPercentCL = 0.0356 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 2: Median local $5σ$ discovery thresholds are 0.0894 and 0.109 $μ$b/sr. -/
theorem arXiv_2611_17904_claim_2 :
    R8b4a325a925e2f11.value.beamMomentum = 2.01 ∧
    R8b4a325a925e2f11.value.medianLocalFiveSigmaThreshold = 0.0894 ∧
    R0c80f64e273a3ba2.value.beamMomentum = 2.586 ∧
    R0c80f64e273a3ba2.value.medianLocalFiveSigmaThreshold = 0.109 :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Claim 3: Nonresonant nucleon-exchange models give width scales of 0.0039 to 0.079 MeV for $J^P=1/2^+$ and 0.045 to 1.47 MeV for $J^P=1/2^-$.
    Read as: over the four model variants and both beam settings, the projected
    width upper limits lie in the stated range, and both ends are attained. -/
theorem arXiv_2611_17904_claim_3 :
    (∀ w ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.positive),
        (0.0039 : Rat) ≤ w ∧ w ≤ 0.079) ∧
    (0.0039 : Rat) ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.positive) ∧
    (0.079 : Rat) ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.positive) ∧
    (∀ w ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.negative),
        (0.045 : Rat) ≤ w ∧ w ≤ 1.47) ∧
    (0.045 : Rat) ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.negative) ∧
    (1.47 : Rat) ∈ nucleonExchangeWidthLimits (arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.negative) := by
  decide +kernel

/-- Claim 4: All positive-parity variants would test the DIANA width scale of $0.34 \pm 0.10$ MeV
    "Would test" uses the paper's criterion (`testsReportedWidth`): the projected
    width limit lies below the reported central value. The paper states this at
    both beam momenta, so it is proved for every recorded beam setting. -/
theorem arXiv_2611_17904_claim_4 :
    Rd25da58b97a69881.value.central = 0.34 ∧
    Rd25da58b97a69881.value.uncertainty = 0.10 ∧
    ∀ r ∈ arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.positive, ∀ e ∈ r.entries,
      testsReportedWidth e.widthUpperLimit Rd25da58b97a69881.value := by
  decide +kernel

/-- Claim 5: negative-parity sensitivity depends on the variant.
    Read as: at each of the two beam settings, one negative-parity variant has a
    projected width limit that tests the DIANA width (`testsReportedWidth`), and
    another negative-parity variant has one that does not. -/
theorem arXiv_2611_17904_claim_5 :
    ∀ b ∈ [R8b4a325a925e2f11.value.beamMomentum, R0c80f64e273a3ba2.value.beamMomentum],
      (∃ r ∈ arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.negative, ∃ e ∈ r.entries,
          e.beamMomentum = b ∧ testsReportedWidth e.widthUpperLimit Rd25da58b97a69881.value) ∧
      (∃ r ∈ arXiv_2611_17904_rowsWithParity ThetaSpinHalfParity.negative, ∃ e ∈ r.entries,
          e.beamMomentum = b ∧ ¬ testsReportedWidth e.widthUpperLimit Rd25da58b97a69881.value) := by
  decide +kernel

end Organum
