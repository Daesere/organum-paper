import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_25098_intake : Intake :=
  { source := "sha256:e34c521951071362adee8b611b91dd43fa212c794a8ab3546dde4fe9e386e55d", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- a unit of a scattering cross section. -/
inductive CrossSectionUnit where
  /-- square centimetres per target nucleon. -/
  | squareCentimetrePerNucleon
  deriving DecidableEq, Repr

/-- the split of a selected sample of interactions of one neutrino flavour
    into neutrino and antineutrino interactions, in percent, as a paper
    reports it. Unlike a measured statistic (such as the library's
    `ComparisonPercentStatistic`), this split may be a simulation
    prediction; `method` says how it was obtained. -/
structure PredictedNeutrinoComposition where
  /-- the neutrino flavour of the interactions. -/
  flavour : String
  /-- the sample the split is about. -/
  sample : String
  /-- how the split was obtained. -/
  method : String
  /-- the share of neutrino (not antineutrino) interactions, in percent. -/
  neutrinoPercent : Rat
  /-- the share of antineutrino interactions, in percent. -/
  antineutrinoPercent : Rat

/-- the number of data events passing an event selection on a beam exposure,
    with the minimum lepton energy the selection requires. -/
structure SelectedEventCount where
  /-- the detector, beam and data sample the events are selected from. -/
  sample : String
  /-- the beam exposure in protons on target: the mantissa. -/
  exposurePOTMantissa : Rat
  /-- the beam exposure in protons on target: the power of ten. -/
  exposurePOTExponent : Nat
  /-- the selection applied to the sample. -/
  selection : String
  /-- the minimum electron energy required, in MeV, as the paper words it;
      in the selection it is a strict lower bound on the energy of a
      reconstructed electromagnetic shower. -/
  minElectronEnergyMeV : Rat
  /-- the number of events selected. -/
  count : Nat

/-- a measured cross section with separate statistical and systematic
    uncertainties, given as a central value and uncertainties times a power
    of ten in a unit, together with the mean neutrino energy the paper
    attaches to it. -/
structure CrossSectionMeasurement where
  /-- the cross section measured. -/
  quantity : String
  /-- the target nucleus. -/
  target : String
  /-- the signal definition, beam and flux averaging the value holds for. -/
  conditions : String
  /-- how the value was obtained. -/
  method : String
  /-- the central value, in units of the power of ten times the unit. -/
  central : Rat
  /-- the statistical uncertainty, same scale. -/
  statUncertainty : Rat
  /-- the systematic uncertainty, same scale. -/
  systUncertainty : Rat
  /-- the power of ten the values are multiplied by. -/
  powerOfTen : Int
  /-- the unit. -/
  unit : CrossSectionUnit
  /-- the average neutrino energy attached to the value, in GeV. -/
  meanNeutrinoEnergyGeV : Rat
  /-- how that average energy was obtained. -/
  meanEnergyHow : String

/-- a neutrino event generator's prediction of a measured cross section,
    with the chi-square, degrees of freedom and p-value of its comparison
    with the measurement. Unlike the library's `ModelExperimentComparison`,
    which pairs predictions and measurements over many conditions, this is
    one predicted value against one measured value with a goodness-of-fit
    test. -/
structure GeneratorCrossSectionComparison where
  /-- the generator and its version. -/
  generator : String
  /-- the measurement compared to. -/
  measurement : String
  /-- how the prediction and the test statistic were obtained. -/
  how : String
  /-- the predicted value, in units of the power of ten times the unit. -/
  predictedCentral : Rat
  /-- the power of ten. -/
  powerOfTen : Int
  /-- the unit. -/
  unit : CrossSectionUnit
  /-- the chi-square of the comparison. -/
  chiSquare : Rat
  /-- the degrees of freedom of the comparison. -/
  degreesOfFreedom : Nat
  /-- the p-value of the comparison. -/
  pValue : Rat

/-- a natural number as a rational, by repeated addition of one. -/
private def natAsRat : Nat → Rat
  | 0 => 0
  | n + 1 => natAsRat n + 1

/-- the chi-square per degree of freedom of a generator comparison. -/
def GeneratorCrossSectionComparison.chiSquarePerDof
    (g : GeneratorCrossSectionComparison) : Rat :=
  g.chiSquare / natAsRat g.degreesOfFreedom

/-- the predicted neutrino / antineutrino split of the selected signal events. -/
def R0a2be31afdb17c9f : Record PredictedNeutrinoComposition :=
  { value :=
      { flavour := "electron neutrino",
        sample := "selected nu_e + nu_e-bar charged-current signal events of this analysis (outgoing electron above the energy threshold, vertex in the fiducial volume), SBND, Booster Neutrino Beam neutrino mode",
        method := "predicted by the analysis simulation (BNB flux simulation and GENIE neutrino interaction generator); not measured",
        neutrinoPercent := (95.2 : Rat),
        antineutrinoPercent := (4.8 : Rat) },
    intake := arXiv_2611_25098_intake }

/-- the number of candidate events selected in this analysis. -/
def Re7c926c20fac90f1 : Record SelectedEventCount :=
  { value :=
      { sample := "SBND on-beam data, Booster Neutrino Beam in neutrino mode, collected between late February and early April 2025, after beam quality cuts",
        exposurePOTMantissa := (8.81 : Rat),
        exposurePOTExponent := 19,
        selection := "all selection cuts of this analysis: light timing, PE and matching score, Pandora neutrino-cosmic BDT, Pandora vertex in the fiducial volume, at least one reconstructed shower above the energy threshold, leading track length cut, shower conversion gap, shower dE/dx, shower opening angle and shower length cuts",
        minElectronEnergyMeV := (500 : Rat),
        count := 729 },
    intake := arXiv_2611_25098_intake }

/-- the measured flux-averaged total inclusive electron-neutrino
    charged-current cross section on argon. -/
def R2f92836d4e21d1c3 : Record CrossSectionMeasurement :=
  { value :=
      { quantity := "flux-averaged total inclusive nu_e + nu_e-bar charged-current cross section per nucleon",
        target := "argon",
        conditions := "signal: nu_e or nu_e-bar charged-current interaction with an outgoing electron of energy greater than 500 MeV and interaction vertex in the fiducial volume; flux-averaged over the predicted nu_e + nu_e-bar flux in the fiducial volume; SBND, Booster Neutrino Beam neutrino mode",
        method := "selected data events minus predicted background after the conditional covariance background constraint, divided by selection efficiency, number of nucleon targets and integrated flux; measured in this paper",
        central := (3.90 : Rat),
        statUncertainty := (0.18 : Rat),
        systUncertainty := (0.41 : Rat),
        powerOfTen := -39,
        unit := CrossSectionUnit.squareCentimetrePerNucleon,
        meanNeutrinoEnergyGeV := (1.8 : Rat),
        meanEnergyHow := "average neutrino energy of the signal predicted by simulation, not measured" },
    intake := arXiv_2611_25098_intake }

/-- the NuWro prediction of the total cross section and its comparison with
    the measurement. -/
def R842c5ff7f6007a88 : Record GeneratorCrossSectionComparison :=
  { value :=
      { generator := "NuWro 25.11.1",
        measurement := "this paper's flux-averaged total inclusive nu_e + nu_e-bar charged-current cross section on argon",
        how := "generator prediction with the analysis signal definition, processed through NUISANCE; chi-square and p-value of its comparison with the measured total cross section, computed in this paper",
        predictedCentral := (4.37 : Rat),
        powerOfTen := -39,
        unit := CrossSectionUnit.squareCentimetrePerNucleon,
        chiSquare := (1.07 : Rat),
        degreesOfFreedom := 1,
        pValue := (0.301 : Rat) },
    intake := arXiv_2611_25098_intake }

/-- the GENIE prediction of the total cross section and its comparison with
    the measurement. -/
def Rcaa1bf7d9f0c151d : Record GeneratorCrossSectionComparison :=
  { value :=
      { generator := "GENIE 3.6.2",
        measurement := "this paper's flux-averaged total inclusive nu_e + nu_e-bar charged-current cross section on argon",
        how := "generator prediction with the analysis signal definition, processed through NUISANCE; chi-square and p-value of its comparison with the measured total cross section, computed in this paper",
        predictedCentral := (4.49 : Rat),
        powerOfTen := -39,
        unit := CrossSectionUnit.squareCentimetrePerNucleon,
        chiSquare := (1.66 : Rat),
        degreesOfFreedom := 1,
        pValue := (0.198 : Rat) },
    intake := arXiv_2611_25098_intake }

/-- the NEUT prediction of the total cross section and its comparison with
    the measurement. -/
def R235c38a73134b6be : Record GeneratorCrossSectionComparison :=
  { value :=
      { generator := "NEUT 6.1.4",
        measurement := "this paper's flux-averaged total inclusive nu_e + nu_e-bar charged-current cross section on argon",
        how := "generator prediction with the analysis signal definition, processed through NUISANCE; chi-square and p-value of its comparison with the measured total cross section, computed in this paper",
        predictedCentral := (4.77 : Rat),
        powerOfTen := -39,
        unit := CrossSectionUnit.squareCentimetrePerNucleon,
        chiSquare := (3.69 : Rat),
        degreesOfFreedom := 1,
        pValue := (0.055 : Rat) },
    intake := arXiv_2611_25098_intake }

/-- the GiBUU prediction of the total cross section and its comparison with
    the measurement. -/
def Rc431b80705734040 : Record GeneratorCrossSectionComparison :=
  { value :=
      { generator := "GiBUU 2025",
        measurement := "this paper's flux-averaged total inclusive nu_e + nu_e-bar charged-current cross section on argon",
        how := "generator prediction with the analysis signal definition, processed through NUISANCE; chi-square and p-value of its comparison with the measured total cross section, computed in this paper",
        predictedCentral := (5.03 : Rat),
        powerOfTen := -39,
        unit := CrossSectionUnit.squareCentimetrePerNucleon,
        chiSquare := (6.30 : Rat),
        degreesOfFreedom := 1,
        pValue := (0.012 : Rat) },
    intake := arXiv_2611_25098_intake }

/-- Claim 1: We present the highest statistics inclusive $ν_e + \bar ν_e$ (95.2% $ν_e$ and 4.8% $\barν_e$) charged-current cross section measurement on argon to date and the first inclusive $ν_e + \bar ν_e$ cross section measurement using the Booster Neutrino Beam.

    Proved: the selected signal sample is predicted to be the stated
    percentages of neutrino and antineutrino interactions.
    not stated: highest statistics: the paper gives no event counts or statistics of the prior argon measurements it cites, so the comparison cannot be checked over records.
    not stated: first: the paper gives no list of prior measurements on the Booster Neutrino Beam against which priority can be checked. -/
theorem arXiv_2611_25098_claim_1 :
    R0a2be31afdb17c9f.value.neutrinoPercent = (95.2 : Rat) ∧
    R0a2be31afdb17c9f.value.antineutrinoPercent = (4.8 : Rat) := by
  decide +kernel

/-- Claim 2: 729 candidate events are selected with a minimum electron energy of 500 MeV -/
theorem arXiv_2611_25098_claim_2 :
    Re7c926c20fac90f1.value.count = 729 ∧
    Re7c926c20fac90f1.value.minElectronEnergyMeV = (500 : Rat) := by
  decide +kernel

/-- Claim 3: The flux-averaged total cross section is measured to be $σ= [3.90 \pm 0.18\,\text{(stat)} \pm 0.41\,\text{(syst)}] \times 10^{-39}$ cm$^2$/nucleon for a predicted average neutrino energy of $\langle E_ν\rangle=1.8$ GeV for selected events. -/
theorem arXiv_2611_25098_claim_3 :
    R2f92836d4e21d1c3.value.central = (3.90 : Rat) ∧
    R2f92836d4e21d1c3.value.statUncertainty = (0.18 : Rat) ∧
    R2f92836d4e21d1c3.value.systUncertainty = (0.41 : Rat) ∧
    R2f92836d4e21d1c3.value.powerOfTen = -39 ∧
    R2f92836d4e21d1c3.value.unit = CrossSectionUnit.squareCentimetrePerNucleon ∧
    R2f92836d4e21d1c3.value.meanNeutrinoEnergyGeV = (1.8 : Rat) := by
  decide +kernel

/-- Claim 4: The data show a preference for generators that predict a lower overall cross section.

    Stated with the paper's criterion (chi-square per degree of freedom and
    p-value of the total cross section comparison) and its grouping: each of
    NuWro and GENIE predicts a lower total cross section than each of NEUT and
    GiBUU, and has a lower chi-square per degree of freedom and a higher
    p-value. -/
theorem arXiv_2611_25098_claim_4 :
    (R842c5ff7f6007a88.value.predictedCentral < R235c38a73134b6be.value.predictedCentral ∧
     R842c5ff7f6007a88.value.chiSquarePerDof < R235c38a73134b6be.value.chiSquarePerDof ∧
     R235c38a73134b6be.value.pValue < R842c5ff7f6007a88.value.pValue) ∧
    (R842c5ff7f6007a88.value.predictedCentral < Rc431b80705734040.value.predictedCentral ∧
     R842c5ff7f6007a88.value.chiSquarePerDof < Rc431b80705734040.value.chiSquarePerDof ∧
     Rc431b80705734040.value.pValue < R842c5ff7f6007a88.value.pValue) ∧
    (Rcaa1bf7d9f0c151d.value.predictedCentral < R235c38a73134b6be.value.predictedCentral ∧
     Rcaa1bf7d9f0c151d.value.chiSquarePerDof < R235c38a73134b6be.value.chiSquarePerDof ∧
     R235c38a73134b6be.value.pValue < Rcaa1bf7d9f0c151d.value.pValue) ∧
    (Rcaa1bf7d9f0c151d.value.predictedCentral < Rc431b80705734040.value.predictedCentral ∧
     Rcaa1bf7d9f0c151d.value.chiSquarePerDof < Rc431b80705734040.value.chiSquarePerDof ∧
     Rc431b80705734040.value.pValue < Rcaa1bf7d9f0c151d.value.pValue) := by
  decide +kernel

end Organum
