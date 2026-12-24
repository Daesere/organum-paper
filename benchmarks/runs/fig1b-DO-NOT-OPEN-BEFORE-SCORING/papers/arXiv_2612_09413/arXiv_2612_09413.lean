import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_09413_intake : Intake :=
  { source := "sha256:6e04d743d3f90fcfc971b30fc6019515618b180bc1c4a82f17851d3cd25039bf", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- Ten to the power `n`, as a rational number, so that values printed as
    `10^n` can be written as the text prints them. -/
private def tenPow : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPow n

/-- The readout scheme of a microwave cavity haloscope. -/
inductive HaloscopeReadout where
  /-- a phase-preserving linear amplifier that measures both field quadratures -/
  | linearAmplifier
  /-- a single-microwave-photon detector that counts photons and discards the phase -/
  | singlePhotonDetection
  deriving DecidableEq, Repr

/-- How the required signal-to-noise ratio (RSNR) of a haloscope detection
    test is determined. The RSNR is the smallest SNR at which both error
    probabilities of the test are met. -/
inductive RSNRPrescription where
  /-- fixed at its large-sample Gaussian value, with the axion-induced power fixed at its mean -/
  | fixedLargeSample
  /-- from the finite-sample test-statistic distributions, with the axion-induced power fixed at its mean -/
  | finiteSampleFixedPower
  /-- from the finite-sample distributions, with the axion-induced power fluctuating as for a stochastic, virialized axion field -/
  | finiteSampleStochastic
  deriving DecidableEq, Repr

/-- A required signal-to-noise ratio reported for a haloscope detection test.
    It records the readouts it applies to and how it was determined. It also
    records the number of effectively independent measurements it is for, or
    that it is the large-sample limit, the error criteria and its value. -/
structure RequiredSNRResult where
  /-- the readouts the value applies to -/
  readouts : List HaloscopeReadout
  /-- how the value was determined -/
  prescriptions : List RSNRPrescription
  /-- the name of the number of independent measurements used by the text -/
  measurementNumberName : String
  /-- that number, or `none` when the value is a large-sample limit -/
  measurementNumber : Option Rat
  /-- true when the text marks that number as approximate -/
  measurementNumberApproximate : Bool
  /-- true when the value is the large-sample (Gaussian) limit -/
  largeSampleLimit : Bool
  /-- the error-probability criteria of the test -/
  criteria : String
  /-- the required SNR as stated -/
  rsnr : StatedQuantity
  /-- the conditions the value holds for -/
  conditions : String
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- How an optimized haloscope scan rate behaves as the unloaded cavity
    quality factor increases. -/
inductive ScanRateQualityTrend where
  /-- it grows in proportion to the quality factor -/
  | growsLinearly
  /-- it stops growing and levels off -/
  | saturates
  deriving DecidableEq, Repr

/-- A reported finding on how the scan rate of a haloscope readout depends on
    the unloaded cavity quality factor. -/
structure ScanRateTrendFinding where
  /-- the readout -/
  readout : HaloscopeReadout
  /-- the RSNR prescriptions the scan rate was computed with -/
  prescriptions : List RSNRPrescription
  /-- the regime of quality factor and target coupling the finding refers to -/
  regime : String
  /-- the behavior found -/
  trend : ScanRateQualityTrend
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A range of a quantity as a text states it ("= 2", "> 2", "≫ 10^4",
    "7--14", "≈ 4"). It has optional lower and upper bounds. It also marks
    whether the lower bound is strict, whether the text writes "much greater
    than", and whether the text marks the value approximate. It differs from
    `StatedQuantity` by allowing one-sided and two-sided ranges, not only a
    single number. -/
structure StatedInterval where
  /-- the lower bound, if any -/
  lower : Option Rat
  /-- the upper bound, if any -/
  upper : Option Rat
  /-- true when the lower bound is strict -/
  strictLower : Bool
  /-- true when the text writes "much greater than" the lower bound -/
  muchGreater : Bool
  /-- true when the text marks the value as approximate -/
  approximate : Bool
  /-- the unit, in words -/
  unit : String

/-- True when every value in `a` is above every value in `b`, as far as the
    stated bounds show. -/
def StatedInterval.entirelyAbove (a b : StatedInterval) : Bool :=
  match a.lower, b.upper with
  | some l, some u => decide (u < l) || (decide (u = l) && a.strictLower)
  | _, _ => false

/-- True when every value in `a` is below every value in `b`, as far as the
    stated bounds show. -/
def StatedInterval.entirelyBelow (a b : StatedInterval) : Bool :=
  match a.upper, b.lower with
  | some u, some l => decide (u < l) || (decide (u = l) && b.strictLower)
  | _, _ => false

/-- The role an operating point plays in a scan-rate study. -/
inductive OperatingPointRole where
  /-- the point at which the scan rate is maximal -/
  | scanRateOptimum
  /-- a reference configuration used for normalization -/
  | referenceConfiguration
  deriving DecidableEq, Repr

/-- An operating point of a haloscope scan, given by its antenna coupling and
    its amount of averaging, as reported for a regime of quality factor and
    target coupling. -/
structure HaloscopeOperatingPoint where
  /-- the readout -/
  readout : HaloscopeReadout
  /-- the RSNR prescriptions the point refers to -/
  prescriptions : List RSNRPrescription
  /-- optimum or reference -/
  role : OperatingPointRole
  /-- the quality-factor regime -/
  qualityFactorRegime : String
  /-- the target coupling -/
  targetCoupling : String
  /-- the antenna coupling kappa -/
  antennaCoupling : StatedInterval
  /-- the name of the averaging quantity -/
  averagingName : String
  /-- the amount of averaging -/
  averaging : StatedInterval
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A benchmark QCD-axion model that sets the target axion-photon coupling. -/
inductive AxionBenchmarkModel where
  /-- Kim-Shifman-Vainshtein-Zakharov -/
  | ksvz
  /-- Dine-Fischler-Srednicki-Zhitnitsky -/
  | dfsz
  deriving DecidableEq, Repr

/-- A benchmark comparison of two haloscope scan rates for one configuration.
    The first is computed with the fixed large-sample RSNR. The second is
    corrected with the RSNR from the full distributions. -/
structure HaloscopeScanRateBenchmark where
  /-- the readout -/
  readout : HaloscopeReadout
  /-- the configuration, in words -/
  configuration : String
  /-- the cavity frequency -/
  cavityFrequency : StatedQuantity
  /-- the unloaded cavity quality factor -/
  unloadedQualityFactor : Rat
  /-- the system noise temperature -/
  systemNoiseTemperature : StatedQuantity
  /-- the target coupling model -/
  target : AxionBenchmarkModel
  /-- the number of measurements at the fixed-RSNR operating point -/
  referenceMeasurementNumber : StatedQuantity
  /-- the scan rate with the fixed large-sample RSNR -/
  fixedRSNRRate : StatedQuantity
  /-- the corrected scan rate -/
  correctedRate : StatedQuantity
  /-- how the rates were obtained -/
  method : String
  /-- where they come from -/
  provenance : String

/-- The conventional large-sample RSNR. -/
def R7861d87e7df1abaf : Record RequiredSNRResult :=
  { value :=
      { readouts := [HaloscopeReadout.linearAmplifier, HaloscopeReadout.singlePhotonDetection]
        prescriptions := [RSNRPrescription.fixedLargeSample]
        measurementNumberName := "number of independent measurements averaged at each frequency step"
        measurementNumber := none
        measurementNumberApproximate := false
        largeSampleLimit := true
        criteria := "missed-signal probability alpha = 0.1 with noise-flagged probability beta = 10^{-4}; the text gives the same value for alpha = 0.05 with beta = 4 x 10^{-4}"
        rsnr := { value := (5.0 : Rat), unit := "dimensionless (signal-to-noise ratio)", approximate := false }
        conditions := "many independent measurements averaged, so that the test statistic is Gaussian and the signal power can be treated as fixed"
        method := "sum of the two Gaussian quantiles for the chosen error probabilities"
        provenance := "this paper; the large-sample value routinely used in scan-rate estimates" },
    intake := arXiv_2612_09413_intake }

/-- The linear-amplifier RSNR for a single effective average, with the
    stochastic axion signal. -/
def Rebeba35d91f453c0 : Record RequiredSNRResult :=
  { value :=
      { readouts := [HaloscopeReadout.linearAmplifier]
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        measurementNumberName := "effective number of averages N_eff after horizontal combination of frequency bins"
        measurementNumber := some 1
        measurementNumberApproximate := false
        largeSampleLimit := false
        criteria := "alpha = 0.1, beta = 10^{-4}, the example values the text gives for this threshold test"
        rsnr := { value := (86 : Rat), unit := "dimensionless (signal-to-noise ratio)", approximate := true }
        conditions := "a single spectrum, N_rec. = 1; bin powers combined with weights matched to the response shape; the text says the curves for different loaded quality factors merge as N_eff goes to 1"
        method := "numerical calculation from the finite-sample distribution of the weighted test statistic, with the axion-induced bin power fluctuating"
        provenance := "this paper, numerical calculation" },
    intake := arXiv_2612_09413_intake }

/-- The large-N_eff limit that the linear-amplifier RSNR curves approach. -/
def R06d9e25be030f1e7 : Record RequiredSNRResult :=
  { value :=
      { readouts := [HaloscopeReadout.linearAmplifier]
        prescriptions := [RSNRPrescription.finiteSampleFixedPower, RSNRPrescription.finiteSampleStochastic]
        measurementNumberName := "effective number of averages N_eff after horizontal combination of frequency bins"
        measurementNumber := none
        measurementNumberApproximate := false
        largeSampleLimit := true
        criteria := "alpha = 0.1, beta = 10^{-4}, the example values the text gives for this threshold test"
        rsnr := { value := (5.0 : Rat), unit := "dimensionless (signal-to-noise ratio)", approximate := false }
        conditions := "N_eff much greater than 10^{4}; the value is the one all curves approach, as the central limit theorem applies"
        method := "numerical calculation from the finite-sample distributions of the weighted test statistic"
        provenance := "this paper, numerical calculation" },
    intake := arXiv_2612_09413_intake }

/-- The single-photon-detection RSNR at about one effectively independent
    measurement. -/
def R50c7a30be2c6e510 : Record RequiredSNRResult :=
  { value :=
      { readouts := [HaloscopeReadout.singlePhotonDetection]
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        measurementNumberName := "effective measurement number M of the integrated axion-induced intensity"
        measurementNumber := some 1
        measurementNumberApproximate := true
        largeSampleLimit := false
        criteria := "(alpha, beta) = (0.1, 10^{-4})"
        rsnr := { value := (90 : Rat), unit := "dimensionless (signal-to-noise ratio)", approximate := true }
        conditions := "detector bandwidth 0.1 MHz, cavity frequency 1 GHz, dark-count rate 100 Hz, physical temperature 40 mK, total detection efficiency set to unity; computed for loaded quality factors 10^{5} and 10^{7}, and the text gives one value"
        method := "computed from the exact photon-count distribution including thermal photons; for this readout the fixed-power and stochastic cases give nearly the same count statistics, and only the stochastic case is shown"
        provenance := "this paper, numerical calculation" },
    intake := arXiv_2612_09413_intake }

/-- The large-M Gaussian limit that the single-photon-detection RSNR approaches. -/
def R4a59f4a075747d7f : Record RequiredSNRResult :=
  { value :=
      { readouts := [HaloscopeReadout.singlePhotonDetection]
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        measurementNumberName := "effective measurement number M of the integrated axion-induced intensity"
        measurementNumber := none
        measurementNumberApproximate := false
        largeSampleLimit := true
        criteria := "(alpha, beta) = (0.1, 10^{-4})"
        rsnr := { value := (5.0 : Rat), unit := "dimensionless (signal-to-noise ratio)", approximate := false }
        conditions := "large-M Gaussian limit of the same photon-count calculation"
        method := "photon-count distribution of the same calculation"
        provenance := "this paper, numerical calculation" },
    intake := arXiv_2612_09413_intake }

/-- The behavior of the optimized linear-amplifier scan rate at high Q_c. -/
def R16e958da40b1fd09 : Record ScanRateTrendFinding :=
  { value :=
      { readout := HaloscopeReadout.linearAmplifier
        prescriptions := [RSNRPrescription.finiteSampleFixedPower, RSNRPrescription.finiteSampleStochastic]
        regime := "high unloaded cavity quality factor Q_c, scan rate optimized over antenna coupling and resolution bandwidth"
        trend := ScanRateQualityTrend.saturates
        method := "numerical maximization of the scan rate over kappa and the resolution-bandwidth ratio r at each Q_c, using the finite-sample RSNRs; haloscope parameters benchmarked to the CAPP-12TB system"
        provenance := "this paper, numerical optimization" },
    intake := arXiv_2612_09413_intake }

/-- The behavior of the optimized single-photon-detection scan rate at high Q_c. -/
def Rfee46280a97a9a14 : Record ScanRateTrendFinding :=
  { value :=
      { readout := HaloscopeReadout.singlePhotonDetection
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        regime := "high unloaded cavity quality factor Q_c; for the largest target coupling saturation is reached within the plotted range, for the smaller target couplings only at higher Q_c"
        trend := ScanRateQualityTrend.saturates
        method := "scan over candidate pairs (M, kappa) for each Q_c and target coupling, keeping pairs whose SNR reaches the RSNR and maximizing the scan rate over that set"
        provenance := "this paper, numerical optimization" },
    intake := arXiv_2612_09413_intake }

/-- The optimized linear-amplifier operating point at low Q_c. -/
def Ra30938894b9cbf90 : Record HaloscopeOperatingPoint :=
  { value :=
      { readout := HaloscopeReadout.linearAmplifier
        prescriptions := [RSNRPrescription.finiteSampleFixedPower, RSNRPrescription.finiteSampleStochastic]
        role := OperatingPointRole.scanRateOptimum
        qualityFactorRegime := "low unloaded cavity quality factor Q_c"
        targetCoupling := "the target couplings of the optimization"
        antennaCoupling := { lower := some 2, upper := some 2, strictLower := false, muchGreater := false, approximate := false, unit := "dimensionless (antenna coupling kappa)" }
        averagingName := "effective number of averages N_eff"
        averaging := { lower := some (tenPow 4), upper := none, strictLower := true, muchGreater := true, approximate := false, unit := "dimensionless" }
        method := "numerical optimization of the scan rate; the fixed-RSNR optimum kappa = 2, Q_L = Q_c/3, is recovered"
        provenance := "this paper, numerical optimization" },
    intake := arXiv_2612_09413_intake }

/-- The optimized linear-amplifier operating point as Q_c increases, for the
    stochastic axion. -/
def R8c3ef6bd06f7e0d5 : Record HaloscopeOperatingPoint :=
  { value :=
      { readout := HaloscopeReadout.linearAmplifier
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        role := OperatingPointRole.scanRateOptimum
        qualityFactorRegime := "increasing unloaded cavity quality factor Q_c; the optimal averaging approaches this range"
        targetCoupling := "the target couplings of the optimization"
        antennaCoupling := { lower := some 2, upper := none, strictLower := true, muchGreater := false, approximate := false, unit := "dimensionless (antenna coupling kappa)" }
        averagingName := "effective number of averages N_eff"
        averaging := { lower := some 7, upper := some 14, strictLower := false, muchGreater := false, approximate := false, unit := "dimensionless" }
        method := "numerical optimization of the scan rate"
        provenance := "this paper, numerical optimization" },
    intake := arXiv_2612_09413_intake }

/-- The single-photon-detection reference configuration for the largest
    target coupling. -/
def Rf2ed61f81d4dea77 : Record HaloscopeOperatingPoint :=
  { value :=
      { readout := HaloscopeReadout.singlePhotonDetection
        prescriptions := []
        role := OperatingPointRole.referenceConfiguration
        qualityFactorRegime := "reference unloaded quality factor Q_{c,0} = 10^5"
        targetCoupling := "g^2/g_0^2 = 10; the reference number of samples is 0.01 x N_{s,0} for this coupling"
        antennaCoupling := { lower := some 2, upper := some 2, strictLower := false, muchGreater := false, approximate := false, unit := "dimensionless (antenna coupling kappa)" }
        averagingName := "effective measurement number M"
        averaging := { lower := some ((1.5 : Rat) * tenPow 2), upper := some ((1.5 : Rat) * tenPow 2), strictLower := false, muchGreater := false, approximate := false, unit := "dimensionless" }
        method := "reference number of measurement samples scaled as N_s proportional to g^{-4} and mapped to M through the simulated map M(N_s, Q_L)"
        provenance := "this paper" },
    intake := arXiv_2612_09413_intake }

/-- The optimized single-photon-detection operating point for the largest
    target coupling. -/
def R00d8c2da6a0516d1 : Record HaloscopeOperatingPoint :=
  { value :=
      { readout := HaloscopeReadout.singlePhotonDetection
        prescriptions := [RSNRPrescription.finiteSampleStochastic]
        role := OperatingPointRole.scanRateOptimum
        qualityFactorRegime := "increasing Q_c within the plotted interval; M* approaches this value"
        targetCoupling := "the largest target coupling considered, g^2/g_0^2 = 10"
        antennaCoupling := { lower := some 1, upper := none, strictLower := true, muchGreater := true, approximate := false, unit := "dimensionless (antenna coupling kappa)" }
        averagingName := "effective measurement number M"
        averaging := { lower := some 4, upper := some 4, strictLower := false, muchGreater := false, approximate := true, unit := "dimensionless" }
        method := "scan over candidate pairs (M, kappa) for each Q_c and target coupling, maximizing the scan rate over the feasible set"
        provenance := "this paper, numerical optimization" },
    intake := arXiv_2612_09413_intake }

/-- The linear-amplifier benchmark at Q_c = 10^7, T_sys = 0.2 K, KSVZ target. -/
def R188222aa4b3197cb : Record HaloscopeScanRateBenchmark :=
  { value :=
      { readout := HaloscopeReadout.linearAmplifier
        configuration := "CAPP-12TB-like benchmark, illustrative future benchmark rather than a projection for a specific experiment; physical temperature 40 mK"
        cavityFrequency := { value := (1.1 : Rat), unit := "GHz", approximate := false }
        unloadedQualityFactor := tenPow 7
        systemNoiseTemperature := { value := (0.2 : Rat), unit := "K", approximate := false }
        target := AxionBenchmarkModel.ksvz
        referenceMeasurementNumber := { value := (1 : Rat), unit := "dimensionless (N^0 at the fixed-RSNR operating point)", approximate := true }
        fixedRSNRRate := { value := (0.57 : Rat), unit := "GHz per hour", approximate := false }
        correctedRate := { value := (0.11 : Rat), unit := "GHz per hour", approximate := false }
        method := "fixed-RSNR rate: large-sample RSNR, scaled from the 0.4 MHz/hr reference of Eq. (4) of the cited CAPP-12TB paper, at the reference coupling kappa = 2; corrected rate: RSNR of the stochastic axion from the full distributions, optimized over kappa and the number of averages"
        provenance := "this paper, benchmark calculation scaled from the cited CAPP-12TB experiment" },
    intake := arXiv_2612_09413_intake }

/-- The linear-amplifier benchmark at Q_c = 10^7, T_sys = 0.1 K, KSVZ target. -/
def R86f85ce13dd407df : Record HaloscopeScanRateBenchmark :=
  { value :=
      { readout := HaloscopeReadout.linearAmplifier
        configuration := "CAPP-12TB-like benchmark, illustrative future benchmark rather than a projection for a specific experiment; physical temperature 40 mK"
        cavityFrequency := { value := (1.1 : Rat), unit := "GHz", approximate := false }
        unloadedQualityFactor := tenPow 7
        systemNoiseTemperature := { value := (0.1 : Rat), unit := "K", approximate := false }
        target := AxionBenchmarkModel.ksvz
        referenceMeasurementNumber := { value := (1 : Rat), unit := "dimensionless (N^0 at the fixed-RSNR operating point)", approximate := true }
        fixedRSNRRate := { value := (2.29 : Rat), unit := "GHz per hour", approximate := false }
        correctedRate := { value := (0.25 : Rat), unit := "GHz per hour", approximate := false }
        method := "fixed-RSNR rate: large-sample RSNR, scaled from the 0.4 MHz/hr reference of Eq. (4) of the cited CAPP-12TB paper, at the reference coupling kappa = 2; corrected rate: RSNR of the stochastic axion from the full distributions, optimized over kappa and the number of averages"
        provenance := "this paper, benchmark calculation scaled from the cited CAPP-12TB experiment" },
    intake := arXiv_2612_09413_intake }

/-- Claim 1: As the number of independent measurements decreases, the RSNR rises well above 5.0 and reaches about 90 for a single independent measurement.
    Read over the records as follows. The conventional large-sample RSNR is
    5.0. For the linear amplifier with the stochastic axion, the RSNR at
    N_eff = 1 (about 86) exceeds both 5.0 and the large-N_eff limit its curves
    approach. For single-photon detection, the RSNR at M about 1 is about 90
    and exceeds both 5.0 and the large-M limit. "Rises as the number
    decreases" is read as the single-measurement value exceeding the
    large-sample limit. The intermediate points are shown only in figures.
    not stated: well: the paper gives no test for how far above 5.0 counts as "well above". -/
theorem arXiv_2612_09413_claim_1 :
    R7861d87e7df1abaf.value.largeSampleLimit = true ∧
    R7861d87e7df1abaf.value.rsnr.value = (5.0 : Rat) ∧
    HaloscopeReadout.linearAmplifier ∈ Rebeba35d91f453c0.value.readouts ∧
    RSNRPrescription.finiteSampleStochastic ∈ Rebeba35d91f453c0.value.prescriptions ∧
    Rebeba35d91f453c0.value.measurementNumber = some 1 ∧
    R7861d87e7df1abaf.value.rsnr.value < Rebeba35d91f453c0.value.rsnr.value ∧
    R06d9e25be030f1e7.value.largeSampleLimit = true ∧
    R06d9e25be030f1e7.value.rsnr.value < Rebeba35d91f453c0.value.rsnr.value ∧
    HaloscopeReadout.singlePhotonDetection ∈ R50c7a30be2c6e510.value.readouts ∧
    R50c7a30be2c6e510.value.measurementNumber = some 1 ∧
    R50c7a30be2c6e510.value.measurementNumberApproximate = true ∧
    R50c7a30be2c6e510.value.rsnr.value = (90 : Rat) ∧
    R50c7a30be2c6e510.value.rsnr.approximate = true ∧
    R7861d87e7df1abaf.value.rsnr.value < R50c7a30be2c6e510.value.rsnr.value ∧
    R4a59f4a075747d7f.value.largeSampleLimit = true ∧
    R4a59f4a075747d7f.value.rsnr.value < R50c7a30be2c6e510.value.rsnr.value := by
  decide +kernel

/-- Claim 2: The resulting scan rate saturates at high cavity quality factor, and the optimal operating point shifts to fewer averages and stronger antenna coupling.
    Read over the records as follows. The optimized scan rate saturates at
    high Q_c for both readouts. For the linear amplifier, the optimum at
    increasing Q_c (kappa > 2, N_eff* in 7--14) lies above the low-Q_c optimum
    (kappa = 2) in antenna coupling. It lies below that optimum
    (N_eff ≫ 10^4) in averaging. For single-photon detection at the largest
    target coupling, the optimum M* ≈ 4 lies below the reference
    configuration's M = 1.5 x 10^2.
    not stated: stronger: for the single-photon readout the paper states the optimal coupling only as kappa ≫ 1 and gives no test of "≫ 1" against the reference kappa = 2; the shift to stronger coupling is proved for the linear amplifier only. -/
theorem arXiv_2612_09413_claim_2 :
    R16e958da40b1fd09.value.readout = HaloscopeReadout.linearAmplifier ∧
    R16e958da40b1fd09.value.trend = ScanRateQualityTrend.saturates ∧
    Rfee46280a97a9a14.value.readout = HaloscopeReadout.singlePhotonDetection ∧
    Rfee46280a97a9a14.value.trend = ScanRateQualityTrend.saturates ∧
    R8c3ef6bd06f7e0d5.value.antennaCoupling.entirelyAbove Ra30938894b9cbf90.value.antennaCoupling = true ∧
    R8c3ef6bd06f7e0d5.value.averaging.entirelyBelow Ra30938894b9cbf90.value.averaging = true ∧
    R00d8c2da6a0516d1.value.averaging.entirelyBelow Rf2ed61f81d4dea77.value.averaging = true := by
  decide +kernel

/-- Claim 3: For CAPP-12TB-like configurations at the Kim-Shifman-Vainshtein-Zakharov (KSVZ) coupling and a cavity quality factor of $10^7$, the fixed-RSNR estimate exceeds the linear-amplifier scan rate by up to a factor of about 10.
    Stated over the two linear-amplifier benchmark rows at Q_c = 10^7 with
    the KSVZ target. In both rows the fixed-RSNR rate exceeds the corrected
    rate. The ratios are 57/11 (T_sys 0.2 K) and 229/25 (T_sys 0.1 K), and
    the larger one, 229/25 ≈ 9.16, is the "up to" value. The rates of each
    row are in GHz per hour.
    not stated: about: the paper gives no tolerance for "about 10". -/
theorem arXiv_2612_09413_claim_3 :
    R188222aa4b3197cb.value.readout = HaloscopeReadout.linearAmplifier ∧
    R188222aa4b3197cb.value.target = AxionBenchmarkModel.ksvz ∧
    R188222aa4b3197cb.value.unloadedQualityFactor = tenPow 7 ∧
    R86f85ce13dd407df.value.readout = HaloscopeReadout.linearAmplifier ∧
    R86f85ce13dd407df.value.target = AxionBenchmarkModel.ksvz ∧
    R86f85ce13dd407df.value.unloadedQualityFactor = tenPow 7 ∧
    R188222aa4b3197cb.value.correctedRate.value < R188222aa4b3197cb.value.fixedRSNRRate.value ∧
    R86f85ce13dd407df.value.correctedRate.value < R86f85ce13dd407df.value.fixedRSNRRate.value ∧
    R188222aa4b3197cb.value.fixedRSNRRate.value / R188222aa4b3197cb.value.correctedRate.value = (57 / 11 : Rat) ∧
    R86f85ce13dd407df.value.fixedRSNRRate.value / R86f85ce13dd407df.value.correctedRate.value = (229 / 25 : Rat) ∧
    R188222aa4b3197cb.value.fixedRSNRRate.value / R188222aa4b3197cb.value.correctedRate.value ≤
      R86f85ce13dd407df.value.fixedRSNRRate.value / R86f85ce13dd407df.value.correctedRate.value := by
  decide +kernel

end Organum
