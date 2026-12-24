import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_08672_intake : Intake :=
  { source := "sha256:55d2650ba8163a48ed4ba5cd20096ddbbe871b87c3b3e5f46de7a4e8ecc7c007", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A method of determining the gain of a photomultiplier tube from a
    charge spectrum taken with a pulsed light source. -/
inductive PMTGainMethod where
  /-- occupancy: the Poisson mean from the share of entries below a threshold
      set on the pedestal, the gain from the means of spectrum and pedestal. -/
  | occupancy
  /-- fit of the full charge response with a parametrized
      single-photoelectron model (the conventional fitting approach). -/
  | spectrumFit
  /-- DFT scaling: the Poisson mean from the scaling factor between the
      magnitudes of the Fourier transforms of the charge spectrum and of the
      pedestal, the gain from the means of spectrum and pedestal. -/
  | dftScaling
  deriving DecidableEq, Repr

/-- The scale in which a text states a size that it gives without a number. -/
inductive MagnitudeScale where
  /-- parts per thousand. -/
  | perMille
  /-- parts per hundred. -/
  | percent
  deriving DecidableEq, Repr

/-- A size a text states only in words, such as "a few per mille": a
    qualifier and a scale, with no number. Differs from `StatedQuantity` in
    that no numeric value is given, so none is recorded. -/
structure WordedMagnitude where
  /-- the qualifier as printed. -/
  qualifier : String
  /-- the scale the size is stated in. -/
  scale : MagnitudeScale

/-- The bias of one or more gain-determination methods found in a simulation
    study, with the size as the text words it. -/
structure GainBiasStudy where
  /-- the methods the stated size refers to. -/
  methods : List PMTGainMethod
  /-- the quantity the bias is. -/
  quantity : String
  /-- the conditions of the simulation. -/
  conditions : String
  /-- the size as stated in words. -/
  size : WordedMagnitude
  /-- where the value comes from. -/
  provenance : String

/-- The stated difference between the gains that two methods obtain from the
    same measured data. -/
structure GainMethodDifference where
  /-- the method compared. -/
  method : PMTGainMethod
  /-- the method it is compared with. -/
  reference : PMTGainMethod
  /-- the quantity compared. -/
  quantity : String
  /-- the data analysed. -/
  data : String
  /-- the difference as stated. -/
  difference : StatedQuantity
  /-- where the value comes from. -/
  provenance : String

/-- Gain bias of the fitting and DFT methods in the toy Monte Carlo study. -/
def R62a46f14cbec7c18 : Record GainBiasStudy :=
  { value :=
      { methods := [PMTGainMethod.spectrumFit, PMTGainMethod.dftScaling],
        quantity := "mean over toy experiments of the fractional gain difference (G - G_true)/G_true, as a function of the injected mu; the text gives one statement for the fitting and DFT methods together",
        conditions := "toy Monte Carlo SPE spectra from the exponential-plus-gamma SPE model with a gaussian pedestal; injected mu from 0.5 to 3.0 in steps of 0.5; 10^3 toy experiments per configuration; SPE histograms of 5.0 10^5 entries; pedestal mean and width from a simulated pedestal run before each case",
        size := { qualifier := "a few", scale := MagnitudeScale.perMille },
        provenance := "this paper, toy Monte Carlo study" },
    intake := arXiv_2612_08672_intake }

/-- Difference between the mean gains of the DFT and fitting methods on the
    measured data. -/
def R69e5cac1abb9c21f : Record GainMethodDifference :=
  { value :=
      { method := PMTGainMethod.dftScaling,
        reference := PMTGainMethod.spectrumFit,
        quantity := "mean of the gain distribution over the datasets",
        data := "fourteen datasets taken with a Hamamatsu R1408 PMT at varying LED intensity, mu between roughly 0.5 and 3.0; DFT gain from the means of spectrum and pedestal, fit gain from the exponential-plus-gamma SPE model",
        difference := { value := (1.7 : Rat), unit := "percent", approximate := false },
        provenance := "this paper, re-analysis of measured data" },
    intake := arXiv_2612_08672_intake }

/-!
Claim 1: This method does not rely on a specific charge amplification model and it appears to be general and efficient enough to deal with the task of gain determination.
No theorem: model independence is a property of how the method is built, not
an observation, and the other words have no test in the paper.
not stated: general: the only check, a Monte Carlo study with Smirnov's model, is reported as more or less the same, with no numbers and no criterion.
not stated: efficient enough: no measure of efficiency or required performance is given.

Claim 2: Additionally, it is faster than the conventional fitting approach.
No theorem: no timing of either method is reported.
not stated: faster: no computing time of either method is measured; the paper only says the FFT calculations are expected to be fast.

Claim 3: Here, it is very important that the standard deviation of the SPE response is larger than that of the pedestal.
No theorem: a methodological requirement from the derivation; no values of the
two standard deviations are printed.
not stated: very important: a requirement argued from the derivation of the asymptotic formula; the paper does not test what happens when it fails.
-/

/-- Claim 4: we demonstrate that the gain is computed without any significant bias
    Stated over the toy Monte Carlo bias record: the bias of the DFT method
    (stated together with the fitting method) is given at the per-mille scale.
    not stated: significant: the paper gives no criterion for when a bias counts as significant. -/
theorem arXiv_2612_08672_claim_4 :
    PMTGainMethod.dftScaling ∈ R62a46f14cbec7c18.value.methods ∧
    R62a46f14cbec7c18.value.size.scale = MagnitudeScale.perMille := by
  decide +kernel

/-- Claim 5: The results are in good agreement with previous studies.
    The paper prints no gain values from the earlier analyses of this sample;
    stated over the reading of the outlook, the comparison with the
    conventional fitting method: the mean DFT gain differs from the mean fit
    gain by 1.7 percent, a value not marked approximate.
    not stated: good agreement: the paper gives no threshold for agreement. -/
theorem arXiv_2612_08672_claim_5 :
    R69e5cac1abb9c21f.value.method = PMTGainMethod.dftScaling ∧
    R69e5cac1abb9c21f.value.reference = PMTGainMethod.spectrumFit ∧
    R69e5cac1abb9c21f.value.difference.value = (1.7 : Rat) ∧
    R69e5cac1abb9c21f.value.difference.approximate = false := by
  decide +kernel

end Organum
