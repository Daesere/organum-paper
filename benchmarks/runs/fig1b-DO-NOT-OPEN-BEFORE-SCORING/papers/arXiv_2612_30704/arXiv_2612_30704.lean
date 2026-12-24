import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_30704_intake : Intake :=
  { source := "sha256:20fe3e0411d91e95db433acc973cd4a8318c5cca20a8894d74d8542d36201c0b", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- A number written as a paper writes it in scientific notation: either a
    mantissa times a power of ten, or a bare power of ten. It differs from a
    plain `Rat` only in keeping the written form, so very small or large
    values stay as stated. -/
inductive SciDecimal where
  /-- `mantissa × 10^exp10`. -/
  | times (mantissa : Rat) (exp10 : Int)
  /-- `10^exp10`, written with no mantissa. -/
  | pow10 (exp10 : Int)
  deriving DecidableEq

/-- Where a reported value comes from. -/
inductive ReportOrigin where
  /-- measured or computed in the paper itself. -/
  | thisPaper
  /-- taken from cited work. -/
  | cited (reference : String)
  /-- the paper states the value without saying where it comes from. -/
  | unstated
  deriving DecidableEq

/-- A reported magnetic-field sensitivity of a magnetometer: the one-sided
    amplitude spectral density `√S_BB` of its field noise, in fT/√Hz, at a
    stated frequency, with its 1σ uncertainties as reported. -/
structure FieldSensitivityReport where
  /-- the sensor. -/
  sensor : String
  /-- `√S_BB` in fT/√Hz. -/
  valueFemtoteslaPerRootHz : Rat
  /-- total 1σ uncertainty in fT/√Hz, if reported. -/
  totalUncertainty : Option Rat
  /-- statistical component in fT/√Hz, if reported. -/
  statisticalUncertainty : Option Rat
  /-- systematic component in fT/√Hz, if reported. -/
  systematicUncertainty : Option Rat
  /-- frequency at which the value holds, in Hz. -/
  frequencyHz : Rat
  /-- whether that frequency is a librational resonance of the sensor. -/
  atLibrationalResonance : Bool
  /-- how the value was obtained. -/
  obtainedBy : String
  /-- the conditions it holds for. -/
  conditions : String
  /-- where it comes from. -/
  origin : ReportOrigin

/-- A reported mechanical dissipation rate of an oscillator mode, from an
    energy ringdown. -/
structure DissipationRateReport where
  /-- the mode. -/
  mode : String
  /-- dissipation rate `γ = 1/τ_E` in s⁻¹. -/
  rateInverseSeconds : SciDecimal
  /-- energy decay time `τ_E` in s. -/
  energyDecayTimeSeconds : Rat
  /-- quality factor `Q = ω₀ τ_E`. -/
  qualityFactor : SciDecimal
  /-- how it was obtained. -/
  obtainedBy : String
  /-- the conditions it holds for. -/
  conditions : String
  /-- where it comes from. -/
  origin : ReportOrigin

/-- A reported effective temperature of a mechanical mode, `T_eff = I ω₀² ⟨θ²⟩ / k_B`,
    in kelvin, with its uncertainties as reported. -/
structure ModeTemperatureReport where
  /-- the mode. -/
  mode : String
  /-- mean value in K. -/
  meanKelvin : Rat
  /-- standard error of the mean (statistical) in K, if reported. -/
  statisticalKelvin : Option Rat
  /-- systematic uncertainty in K, if reported. -/
  systematicKelvin : Option Rat
  /-- total 1σ uncertainty in K, if reported. -/
  totalKelvin : Option Rat
  /-- how it was obtained. -/
  obtainedBy : String
  /-- where it comes from. -/
  origin : ReportOrigin

/-- A projected (computed, not measured) reach for a coupling constant: the
    smallest coupling magnitude at which a stated detection criterion would be
    met, given a stated sensitivity, integration time and assumptions. -/
structure CouplingProjection where
  /-- the coupling. -/
  coupling : String
  /-- the projected reach (magnitude, dimensionless). -/
  reach : SciDecimal
  /-- frequency near which the reach holds, in Hz. -/
  nearFrequencyHz : Rat
  /-- the field sensitivity used, in fT/√Hz. -/
  inputSensitivityFemtoteslaPerRootHz : Rat
  /-- the assumed integration time, in s. -/
  integrationTimeSeconds : SciDecimal
  /-- the factor applied to the signal for the residual response that survives magnetic shielding, if any. -/
  residualShieldingFactor : Option Rat
  /-- the detection criterion. -/
  detectionCriterion : String
  /-- the stated assumptions. -/
  assumptions : List String
  /-- where it comes from. -/
  origin : ReportOrigin

/-- A reported split of a material's magnetic moment into orbital and spin parts, in percent. -/
structure MomentCompositionReport where
  /-- the material. -/
  material : String
  /-- orbital share in percent. -/
  orbitalPercent : Rat
  /-- spin share in percent. -/
  spinPercent : Rat
  /-- whether the paper gives the shares as approximate. -/
  approximate : Bool
  /-- where it comes from. -/
  origin : ReportOrigin

/-- The magnetic-field sensitivity of the levitated-ferromagnet magnetometer at its librational resonance. -/
def R3c864a70b63c74f1 : Record FieldSensitivityReport :=
  { value :=
      { sensor := "diamagnetically levitated NdFeB ferromagnet magnetometer (DLFM), rectangular millimetre-scale magnet between bismuth plates, libration about its longitudinal axis read by an optical lever"
        valueFemtoteslaPerRootHz := 0.84
        totalUncertainty := some 0.11
        statisticalUncertainty := some 0.08
        systematicUncertainty := some 0.08
        frequencyHz := 155.42
        atLibrationalResonance := true
        obtainedBy := "mean effective temperature of the librational mode, from the undriven angular-displacement PSD, substituted into the fluctuation-dissipation thermal-noise formula for the field sensitivity; cross-checked by a coil-applied calibration field"
        conditions := "room temperature; permalloy and ferrite magnetic shielding, two-stage spring-mass vibration isolation, PID temperature stabilisation; static bias field present"
        origin := ReportOrigin.thisPaper }
    intake := arXiv_2612_30704_intake }

/-- The mechanical dissipation rate of the librational mode from the ringdown. -/
def Ree9899cfd752a5cc : Record DissipationRateReport :=
  { value :=
      { mode := "librational mode of the levitated NdFeB sensor"
        rateInverseSeconds := SciDecimal.times 9.3 (-4)
        energyDecayTimeSeconds := 1075
        qualityFactor := SciDecimal.times 1.05 6
        obtainedBy := "exponential fit to the rotational energy during a free ringdown after resonant magnetic excitation"
        conditions := "sensor centred between the two bismuth plates"
        origin := ReportOrigin.thisPaper }
    intake := arXiv_2612_30704_intake }

/-- The mean effective temperature of the librational mode. -/
def R7dc6c924dc19869a : Record ModeTemperatureReport :=
  { value :=
      { mode := "librational mode of the levitated NdFeB sensor"
        meanKelvin := 328
        statisticalKelvin := some 56
        systematicKelvin := some 20
        totalKelvin := some 59
        obtainedBy := "integration of the baseline-subtracted undriven angular-displacement PSD over the resonance, averaged over ten segments of the full record; statistical uncertainty is the standard error of the mean over the segments"
        origin := ReportOrigin.thisPaper }
    intake := arXiv_2612_30704_intake }

/-- The projected axion-electron coupling reach. -/
def R792e0670f1abf190 : Record CouplingProjection :=
  { value :=
      { coupling := "axion-electron coupling |g_ae|"
        reach := SciDecimal.times 2.6 (-9)
        nearFrequencyHz := 155.42
        inputSensitivityFemtoteslaPerRootHz := 0.84
        integrationTimeSeconds := SciDecimal.pow10 4
        residualShieldingFactor := some 0.21
        detectionCriterion := "signal-to-noise power ratio of unity"
        assumptions :=
          [ "axions constitute the entire local dark matter density",
            "finite axion coherence time accounted for by incoherent integration",
            "single-axis measurement, with a direction-averaged signal-power factor",
            "negligible resonance-frequency drift",
            "idealized strong-compensation limit of magnetic shielding, leaving the response of the orbital part of the moment" ]
        origin := ReportOrigin.thisPaper }
    intake := arXiv_2612_30704_intake }

/-- The orbital and spin shares of the NdFeB magnetic moment. -/
def R32d18c2153190e4d : Record MomentCompositionReport :=
  { value :=
      { material := "NdFeB"
        orbitalPercent := 21
        spinPercent := 79
        approximate := true
        origin := ReportOrigin.unstated }
    intake := arXiv_2612_30704_intake }

/-- Claim 1: By suppressing mechanical dissipation and environmental noise, we achieve a magnetic-field sensitivity of $0.84\,\mathrm{fT}/\sqrt{\mathrm{Hz}}$ at a librational resonance.

    Proved: the recorded sensitivity is 0.84 fT/√Hz and holds at a librational resonance.
    not stated: By suppressing mechanical dissipation and environmental noise: the paper reports no sensitivity obtained without these measures, so it gives no test that they caused the achieved value. -/
theorem arXiv_2612_30704_claim_1 :
    R3c864a70b63c74f1.value.valueFemtoteslaPerRootHz = 0.84 ∧
    R3c864a70b63c74f1.value.atLibrationalResonance = true :=
  ⟨rfl, rfl⟩

/-- Claim 2: we project a coupling reach of $|g_{ae}|=2.6\times10^{-9}$, accounting for the residual axion-wind response under magnetic shielding

    Proved: the recorded projection of the axion-electron coupling reach is 2.6×10⁻⁹, and it applies the residual shielding factor 0.21. -/
theorem arXiv_2612_30704_claim_2 :
    R792e0670f1abf190.value.reach = SciDecimal.times 2.6 (-9) ∧
    R792e0670f1abf190.value.residualShieldingFactor = some 0.21 :=
  ⟨rfl, rfl⟩

end Organum
