import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_10271_intake : Intake :=
  { source := "sha256:0dea616af871192d2a72600c4f1ddb322d0d79016b201578b9ea282a1dced0ae", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+861f65b065c3", submitter := "organum-reader" }

/-- A number as a text states it: its value, its unit in words, and whether the
    text marks it as approximate ("approximately", "about", "~", "≃").
    Differs from a bare `Rat` by keeping the unit and the approximation mark,
    so that an "approximately 6%" is not read as an exact 6. -/
structure StatedQuantity where
  /-- the number as printed -/
  value : Rat
  /-- the unit as printed, in words -/
  unit : String
  /-- true when the text marks the number as approximate -/
  approximate : Bool

/-- A fractional systematic uncertainty on a selected event sample that comes
    from varying a neutrino-interaction model (e.g. reweighting parameters of
    an event generator). It records the sample, the model varied, which
    component of the variation is meant (full, or shape-only after removing
    normalization), the region of the spectrum it refers to, and its size. -/
structure InteractionModelUncertainty where
  /-- the selected event sample the uncertainty refers to -/
  sample : String
  /-- the interaction model and the set of variations applied -/
  model : String
  /-- which component of the variation: full, or shape-only -/
  component : String
  /-- where in the spectrum the value applies (integrated, or a given bin) -/
  scope : String
  /-- the size of the uncertainty as stated -/
  size : StatedQuantity
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A parameter of the 3+1 sterile-neutrino oscillation model. -/
inductive SterileOscParameter where
  /-- the electron-flavor mixing |U_e4|^2 -/
  | electronMixing
  /-- the muon-flavor mixing |U_mu4|^2 -/
  | muonMixing
  /-- the tau-flavor mixing |U_tau4|^2 -/
  | tauMixing
  /-- the mass-squared splitting Delta m^2 (Delta m^2_41) -/
  | massSplitting
  deriving DecidableEq, Repr

/-- A kind of oscillation signal that a sensitivity can draw on. -/
inductive OscillationSignalKind where
  /-- changes of the absolute event rate relative to the null prediction -/
  | absoluteRateChange
  /-- resolvable energy-dependent distortions of the reconstructed-energy spectra -/
  | resolvableSpectralDistortion
  deriving DecidableEq, Repr

/-- The polarity of the magnetic focusing horns of an accelerator neutrino beam. -/
inductive HornPolarity where
  /-- forward horn current ("neutrino mode", FHC) -/
  | forward
  /-- reverse horn current ("antineutrino mode", RHC) -/
  | reverse
  deriving DecidableEq, Repr

/-- A range of an oscillation parameter that a paper reports as the region of
    its strongest expected sensitivity, with the bounds as stated and the kinds
    of oscillation signal the paper says contribute there. -/
structure StrongestSensitivityRange where
  /-- the parameter the range is in -/
  parameter : SterileOscParameter
  /-- the lower bound as stated -/
  lower : StatedQuantity
  /-- the upper bound as stated -/
  upper : StatedQuantity
  /-- the kinds of signal the paper says contribute in this range -/
  contributions : List OscillationSignalKind
  /-- the conditions of the study the range holds for -/
  conditions : String
  /-- how the sensitivity was obtained -/
  method : String
  /-- where the finding comes from -/
  provenance : String

/-- The expected reach of a sensitivity study in one mixing parameter: the
    smallest value of the parameter the study expects to be able to exclude at
    a stated confidence level, under stated running conditions. -/
structure MixingSensitivityReach where
  /-- the mixing parameter the reach is in -/
  parameter : SterileOscParameter
  /-- the reach as stated -/
  reach : StatedQuantity
  /-- the confidence level, in percent -/
  confidenceLevelPercent : Rat
  /-- true when the text says the reach depends on the other mixing parameter -/
  dependsOnOtherMixingParameter : Bool
  /-- the horn polarity of the assumed running -/
  hornPolarity : HornPolarity
  /-- true when the assumed exposure is on the beam axis -/
  onAxis : Bool
  /-- the assumed exposure, in words -/
  exposure : String
  /-- which slices of parameter space the reach refers to -/
  slices : String
  /-- how the sensitivity was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A critical value of a test statistic at a confidence level, with how it
    was constructed and under which hypothesis. -/
structure CriticalTestValue where
  /-- the test statistic -/
  statistic : String
  /-- the critical value as stated -/
  value : Rat
  /-- the confidence level, in percent -/
  confidenceLevelPercent : Rat
  /-- the construction used to obtain it -/
  construction : String
  /-- the hypothesis under which the ensemble was generated -/
  hypothesis : String

/-- Full GENIE interaction-model uncertainty, integrated over the fitted range,
    for the selected CC muon-neutrino sample. -/
def Re07986044ff56fea : Record InteractionModelUncertainty :=
  { value :=
      { sample := "selected CC muon-neutrino sample with the low reconstructed energy transfer selection, simulated DUNE ND-LAr"
        model := "GENIE systematic parameter variations used in the analysis"
        component := "full variation, normalization and shape together"
        scope := "integrated normalization uncertainty over the fitted reconstructed-energy range"
        size := { value := (15.6 : Rat), unit := "percent", approximate := true }
        method := "shifted GENIE predictions compared with the nominal spectrum; two-sided nuisance parameters use the average of the positive and negative variations, one-sided nuisance parameters the single variation"
        provenance := "this paper, simulation study" },
    intake := arXiv_2611_10271_intake }

/-- Full GENIE interaction-model uncertainty, integrated over the fitted range,
    for the selected CC electron-neutrino sample. -/
def Rc182bdea319505a0 : Record InteractionModelUncertainty :=
  { value :=
      { sample := "selected CC electron-neutrino sample with the low reconstructed energy transfer selection, simulated DUNE ND-LAr"
        model := "GENIE systematic parameter variations used in the analysis"
        component := "full variation, normalization and shape together"
        scope := "integrated normalization uncertainty over the fitted reconstructed-energy range"
        size := { value := (15.5 : Rat), unit := "percent", approximate := true }
        method := "shifted GENIE predictions compared with the nominal spectrum; two-sided nuisance parameters use the average of the positive and negative variations, one-sided nuisance parameters the single variation"
        provenance := "this paper, simulation study" },
    intake := arXiv_2611_10271_intake }

/-- Residual shape-only GENIE uncertainty in the lowest reconstructed-energy
    bin of the selected CC samples, after removing the normalization component. -/
def R21e8ed2dfef12f5d : Record InteractionModelUncertainty :=
  { value :=
      { sample := "selected CC muon-neutrino and CC electron-neutrino samples with the low reconstructed energy transfer selection; the text gives one value without separating the two samples"
        model := "GENIE systematic parameter variations used in the analysis"
        component := "shape-only, after each shifted prediction is renormalized to the nominal event yield over the fitted energy range"
        scope := "lowest reconstructed-energy bin"
        size := { value := (6 : Rat), unit := "percent", approximate := true }
        method := "each shifted GENIE prediction renormalized to the nominal yield before its deviation from the nominal spectrum is evaluated, in the bins entering the oscillation fit"
        provenance := "this paper, simulation study" },
    intake := arXiv_2611_10271_intake }

/-- The mass-squared-splitting range the paper reports as its strongest
    sensitivity, with the signals it says contribute there. -/
def R487d17f00fdef671 : Record StrongestSensitivityRange :=
  { value :=
      { parameter := SterileOscParameter.massSplitting
        lower := { value := (4 : Rat), unit := "eV squared", approximate := true }
        upper := { value := (10 : Rat), unit := "eV squared", approximate := true }
        contributions := [OscillationSignalKind.absoluteRateChange,
                          OscillationSignalKind.resolvableSpectralDistortion]
        conditions := "simulated DUNE near detector, combined highly elastic CC muon-neutrino, highly elastic CC electron-neutrino and neutrino-electron elastic-scattering samples; one year-equivalent of on-axis exposure; fixed mass-squared-splitting slices with the tau mixing fixed to zero"
        method := "Asimov data set under the null hypothesis; Delta chi-squared surface read against a common Feldman-Cousins critical value from the null-hypothesis ensemble"
        provenance := "this paper, simulation-based sensitivity study" },
    intake := arXiv_2611_10271_intake }

/-- The expected reach in the muon-flavor mixing |U_mu4|^2. -/
def Rbadfe6eff7db2f1a : Record MixingSensitivityReach :=
  { value :=
      { parameter := SterileOscParameter.muonMixing
        reach := { value := (0.01 : Rat), unit := "dimensionless", approximate := true }
        confidenceLevelPercent := (90 : Rat)
        dependsOnOtherMixingParameter := true
        hornPolarity := HornPolarity.forward
        onAxis := true
        exposure := "one year-equivalent of on-axis DUNE ND exposure in FHC mode"
        slices := "the parameter slices considered: fixed mass-squared-splitting slices of the Asimov sensitivity surface with the tau mixing fixed to zero; the results section places this reach in the strongest-sensitivity region"
        method := "Asimov data set under the null hypothesis; Delta chi-squared surface read against a common Feldman-Cousins critical value from the null-hypothesis ensemble, as an approximation to a point-by-point construction"
        provenance := "this paper, simulation-based sensitivity study" },
    intake := arXiv_2611_10271_intake }

/-- The expected reach in the electron-flavor mixing |U_e4|^2. -/
def R8d115cc4011a31ba : Record MixingSensitivityReach :=
  { value :=
      { parameter := SterileOscParameter.electronMixing
        reach := { value := (0.015 : Rat), unit := "dimensionless", approximate := true }
        confidenceLevelPercent := (90 : Rat)
        dependsOnOtherMixingParameter := true
        hornPolarity := HornPolarity.forward
        onAxis := true
        exposure := "one year-equivalent of on-axis DUNE ND exposure in FHC mode"
        slices := "the parameter slices considered: fixed mass-squared-splitting slices of the Asimov sensitivity surface with the tau mixing fixed to zero; the results section places this reach in the strongest-sensitivity region"
        method := "Asimov data set under the null hypothesis; Delta chi-squared surface read against a common Feldman-Cousins critical value from the null-hypothesis ensemble, as an approximation to a point-by-point construction"
        provenance := "this paper, simulation-based sensitivity study" },
    intake := arXiv_2611_10271_intake }

/-- The common Feldman-Cousins critical value used for the sensitivity slices. -/
def R392dc4d2c5ccd3c0 : Record CriticalTestValue :=
  { value :=
      { statistic := "Delta chi-squared"
        value := (10.06 : Rat)
        confidenceLevelPercent := (90 : Rat)
        construction := "Feldman-Cousins ensemble of pseudo-experiments, used for all slices as an approximation to a full point-by-point construction"
        hypothesis := "no-oscillation hypothesis" },
    intake := arXiv_2611_10271_intake }

/-- Claim 1: Residual interaction-model dependence remains in the CC samples.
    Read over the records as: with the low reconstructed energy transfer
    selection applied, the GENIE interaction-model uncertainty is nonzero for
    the selected CC muon-neutrino sample and for the selected CC
    electron-neutrino sample, and its shape-only part, after removing the
    normalization component, is still nonzero (in the lowest bin). -/
theorem arXiv_2611_10271_claim_1 :
    (0 : Rat) < Re07986044ff56fea.value.size.value ∧
    (0 : Rat) < Rc182bdea319505a0.value.size.value ∧
    (0 : Rat) < R21e8ed2dfef12f5d.value.size.value := by
  decide +kernel

/-- Claim 2: The strongest sensitivity occurs for $4 \lesssim Δm^2 \lesssim 10~\mathrm{eV}^2$, where oscillations produce resolvable distortions of the reconstructed-energy spectra.
    Stated over the reported strongest-sensitivity range: it is in the
    mass-squared splitting, with approximate bounds 4 and 10 (eV squared), and
    resolvable spectral distortions are among the signals contributing there. -/
theorem arXiv_2611_10271_claim_2 :
    R487d17f00fdef671.value.parameter = SterileOscParameter.massSplitting ∧
    R487d17f00fdef671.value.lower.value = (4 : Rat) ∧
    R487d17f00fdef671.value.lower.approximate = true ∧
    R487d17f00fdef671.value.upper.value = (10 : Rat) ∧
    R487d17f00fdef671.value.upper.approximate = true ∧
    OscillationSignalKind.resolvableSpectralDistortion ∈ R487d17f00fdef671.value.contributions := by
  decide +kernel

/-- Claim 3: For one year of on-axis forward-horn-current running, the 90\% confidence-level sensitivity reaches approximately $|U_{\mu4}|^2 \simeq 0.01$ and $|U_{e4}|^2 \simeq 0.015$, depending on the value of the other mixing parameter.
    Stated over the two reach records: both are at 90% C.L., for on-axis
    forward-horn-current running, approximately 0.01 in the muon mixing and
    approximately 0.015 in the electron mixing, each depending on the other
    mixing parameter. -/
theorem arXiv_2611_10271_claim_3 :
    Rbadfe6eff7db2f1a.value.parameter = SterileOscParameter.muonMixing ∧
    Rbadfe6eff7db2f1a.value.reach.value = (0.01 : Rat) ∧
    Rbadfe6eff7db2f1a.value.reach.approximate = true ∧
    Rbadfe6eff7db2f1a.value.confidenceLevelPercent = (90 : Rat) ∧
    Rbadfe6eff7db2f1a.value.hornPolarity = HornPolarity.forward ∧
    Rbadfe6eff7db2f1a.value.onAxis = true ∧
    Rbadfe6eff7db2f1a.value.dependsOnOtherMixingParameter = true ∧
    R8d115cc4011a31ba.value.parameter = SterileOscParameter.electronMixing ∧
    R8d115cc4011a31ba.value.reach.value = (0.015 : Rat) ∧
    R8d115cc4011a31ba.value.reach.approximate = true ∧
    R8d115cc4011a31ba.value.confidenceLevelPercent = (90 : Rat) ∧
    R8d115cc4011a31ba.value.hornPolarity = HornPolarity.forward ∧
    R8d115cc4011a31ba.value.onAxis = true ∧
    R8d115cc4011a31ba.value.dependsOnOtherMixingParameter = true := by
  decide +kernel

end Organum
