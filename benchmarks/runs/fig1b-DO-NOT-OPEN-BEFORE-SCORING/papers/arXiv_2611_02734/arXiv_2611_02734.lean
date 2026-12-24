import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_02734_intake : Intake :=
  { source := "sha256:53d7990301e571092e0d9f13a59ef59b80b2ab6ec23a141f126f92bc9f08c065", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- whether a p-value counts deviations in one direction only or in both. -/
inductive PValueSidedness where
  /-- one-sided: only excesses in the signal direction count. -/
  | oneSided
  /-- two-sided: deviations in either direction count. -/
  | twoSided
  deriving DecidableEq

/-- the smallest local p-value of the background-only hypothesis found when a
    signal search is scanned over a range of assumed signal frequencies. It is
    local: no correction for the number of frequencies tried is applied.
    Differs from `LargestLocalExcessInMassScan` in that it gives the p-value
    itself, not a significance in standard deviations, and the scan is over
    signal frequency, not resonance mass. -/
structure MinimumLocalPValueInFrequencyScan where
  /-- the signal hypothesis that was scanned. -/
  signal : String
  /-- lower end of the scanned assumed signal frequency range, in GHz. -/
  scanLow_GHz : Rat
  /-- upper end of the scanned assumed signal frequency range, in GHz. -/
  scanHigh_GHz : Rat
  /-- step of the scan, in kHz. -/
  scanStep_kHz : Rat
  /-- the smallest local p-value over the scan. -/
  minLocalPValue : Rat
  /-- whether the local p-values are one- or two-sided. -/
  sidedness : PValueSidedness
  /-- how the local p-values were obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- the range of upper limits on a coupling constant set over a mass range at a
    given confidence level: across the mass range the limit takes values between
    `lowMantissa × 10^powerOfTen` and `highMantissa × 10^powerOfTen`.
    Differs from `MSSMTanBetaExclusion` in that it bounds a coupling from above
    over a mass interval, rather than excluding tan β above a threshold at one
    mass point. -/
structure CouplingUpperLimitRange where
  /-- the coupling that is bounded. -/
  coupling : String
  /-- mantissa of the smallest upper-limit value over the mass range. -/
  lowMantissa : Rat
  /-- mantissa of the largest upper-limit value over the mass range. -/
  highMantissa : Rat
  /-- the power of ten multiplying both mantissas. -/
  powerOfTen : Int
  /-- confidence level of the limits, in percent. -/
  confidenceLevel_percent : Rat
  /-- lower end of the mass range, in meV. -/
  massLow_meV : Rat
  /-- upper end of the mass range, in meV. -/
  massHigh_meV : Rat
  /-- local dark matter density assumed, in GeV/cm^3. -/
  assumedDensity_GeVPerCm3 : Rat
  /-- polarization factor assumed, as stated. -/
  assumedPolarizationFactor : String
  /-- Galactic rotational speed and Earth speed assumed in the signal model, in km/s. -/
  assumedSpeed_kmPerS : Rat
  /-- whether the total systematic uncertainty is incorporated into the limits. -/
  systematicsIncorporated : Bool
  /-- the data the limits are derived from. -/
  dataUsed : String
  /-- where the value comes from. -/
  origin : String

/-- smallest local p-value in the dark-photon-dark-matter frequency scan. -/
def R3eaaf3562992e305 : Record MinimumLocalPValueInFrequencyScan :=
  { value :=
      { signal := "conversion-photon signal of dark photon dark matter at the surface of a metal plate"
        scanLow_GHz := 242.94935
        scanHigh_GHz := 242.94983
        scanStep_kHz := 20
        minLocalPValue := 0.33
        sidedness := .oneSided
        method := "evaluated from the null-sample distribution of the fitted signal power divided by its fit uncertainty; null samples formed by subtracting pairs of calibrated spectra"
        origin := "this paper" }
    intake := arXiv_2611_02734_intake }

/-- upper limits on the kinetic-mixing coupling constant over the searched mass range. -/
def Rd64614d03c5aeb16 : Record CouplingUpperLimitRange :=
  { value :=
      { coupling := "kinetic mixing coupling constant chi of dark photon dark matter"
        lowMantissa := 1.6
        highMantissa := 1.9
        powerOfTen := -9
        confidenceLevel_percent := 95
        massLow_meV := 1.0047578
        massHigh_meV := 1.0047598
        assumedDensity_GeVPerCm3 := 0.39
        assumedPolarizationFactor := "alpha = sqrt(1/3), single-polarization receiver, randomly oriented DPDM polarization"
        assumedSpeed_kmPerS := 220
        systematicsIncorporated := true
        dataUsed := "the present data set from the SIS-mixer receiver"
        origin := "this paper" }
    intake := arXiv_2611_02734_intake }

/-- Claim 1: No significant excess was found, and we set upper limits of $χ< (1.6\text{-}1.9)\times10^{-9}$ at the 95% confidence level.

    Proved part: the smallest one-sided local p-value over the scan is 0.33, and
    the upper limits on χ over the searched mass range lie between 1.6 × 10^-9
    and 1.9 × 10^-9 at the 95% confidence level.
    not stated: significant: the paper gives no p-value or significance threshold above which an excess would count as significant; it only reports the minimum local p-value of 0.33. -/
theorem arXiv_2611_02734_claim_1 :
    (R3eaaf3562992e305.value.minLocalPValue = (0.33 : Rat) ∧
      R3eaaf3562992e305.value.sidedness = .oneSided) ∧
    (Rd64614d03c5aeb16.value.lowMantissa = (1.6 : Rat) ∧
      Rd64614d03c5aeb16.value.highMantissa = (1.9 : Rat) ∧
      Rd64614d03c5aeb16.value.powerOfTen = -9 ∧
      Rd64614d03c5aeb16.value.confidenceLevel_percent = (95 : Rat)) := by
  decide +kernel

end Organum
