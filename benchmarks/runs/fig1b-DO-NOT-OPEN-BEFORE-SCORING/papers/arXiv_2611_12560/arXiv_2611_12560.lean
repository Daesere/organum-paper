import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_12560_intake : Intake :=
  { source := "sha256:7e712feb8a8e29faadd5724146c55ae248f8ed9184c515e36cad65b87f4fe947", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A closed range as a text prints it: its two bounds and their unit in words.
    Unlike a single stated quantity, it holds two bounds of one quantity, such as a
    period interval in days or a radius range in Earth radii. -/
structure IntervalBounds where
  /-- the lower bound as printed -/
  lower : Rat
  /-- the upper bound as printed -/
  upper : Rat
  /-- the unit of both bounds, in words -/
  unit : String

/-- A central value with asymmetric uncertainties as printed, x^{+a}_{-b}.
    It differs from a plain stated quantity by keeping the upper and lower errors.
    What the errors mean (for example which percentiles) is kept only when the text says it. -/
structure AsymmetricErrorEstimate where
  /-- the central value as printed -/
  central : Rat
  /-- the printed upper error -/
  plusError : Rat
  /-- the printed lower error -/
  minusError : Rat
  /-- what the errors mean, when the text states it -/
  errorMeaning : Option String

/-- A planet survey whose occurrence rates a contrast is based on. -/
inductive OccurrenceSurvey where
  /-- the Kepler mission -/
  | kepler
  /-- TESS full-frame images processed by the SPOC pipeline -/
  | tessSpoc

/-- One row of a ridge-savanna occurrence contrast comparison. It holds the contrast of
    mean occurrence density per unit period (C), the contrast a log-uniform population
    with no ridge would give per unit period (C_flat), and the contrast per unit
    logarithmic period (C_ln), for a radius range and a pair of period intervals. -/
structure RidgeSavannaContrastEntry where
  /-- the planet radius range -/
  radiusRange : IntervalBounds
  /-- the ridge period interval -/
  ridge : IntervalBounds
  /-- the savanna period interval -/
  savanna : IntervalBounds
  /-- C: ratio of mean occurrence density per unit period, ridge over savanna -/
  contrastPerPeriod : AsymmetricErrorEstimate
  /-- C_flat: the per-unit-period contrast of a log-uniform population with no ridge -/
  logUniformContrastPerPeriod : Rat
  /-- C_ln: ratio of mean occurrence density per unit logarithmic period, ridge over savanna -/
  contrastPerLogPeriod : AsymmetricErrorEstimate
  /-- the survey the occurrence rates come from -/
  survey : OccurrenceSurvey
  /-- the reference the row is attributed to -/
  reference : String
  /-- where the contrast C comes from -/
  contrastSource : String
  /-- how C_flat and C_ln were obtained -/
  derivation : String
  /-- the sample and conditions the row holds for -/
  conditions : String
  /-- the percentage of posterior samples that support an excess, when stated -/
  posteriorPercentSupportingExcess : Option Rat

/-- The per-unit-period ridge-savanna contrast that a population uniform in ln P gives
    for a stated pair of intervals, with the stated width ratio of the intervals.
    This is a computed expectation, not a measurement. -/
structure LogUniformPeriodContrast where
  /-- the ridge period interval -/
  ridge : IntervalBounds
  /-- the savanna period interval -/
  savanna : IntervalBounds
  /-- the savanna-to-ridge width ratio in period, as stated (in words: "twice as wide") -/
  savannaToRidgeWidthRatio : Rat
  /-- the contrast per unit period for a log-uniform population -/
  contrastPerPeriod : Rat
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A ridge-savanna contrast per unit period computed in a simulated planet population
    that has a desert built in by construction. -/
structure SimulatedPeriodContrast where
  /-- how the simulated population was drawn -/
  population : String
  /-- the percentage of drawn planets kept inside the desert boundaries -/
  keptPercentInsideDesert : Rat
  /-- true when the paper states the density per unit ln P is flat outside the desert by construction -/
  flatPerLogPeriodOutsideDesert : Bool
  /-- the radius strip the value is computed in, when the paper names it -/
  radiusStrip : Option IntervalBounds
  /-- the ridge and savanna intervals used, in words -/
  intervals : String
  /-- the contrast per unit period, C -/
  contrastPerPeriod : Rat
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- Ridge-savanna contrasts for the Howard et al. Kepler row, compiled by CG26 and converted here. -/
def R33438ae2bab30e68 : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (5.66 : Rat), upper := (8.00 : Rat), unit := "Earth radii" }
        ridge := { lower := (3.42 : Rat), upper := (5.85 : Rat), unit := "days" }
        savanna := { lower := (5.85 : Rat), upper := (10.00 : Rat), unit := "days" }
        contrastPerPeriod := { central := (1.58 : Rat), plusError := (1.11 : Rat), minusError := (0.74 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (1.71 : Rat)
        contrastPerLogPeriod := { central := (0.92 : Rat), plusError := (0.65 : Rat), minusError := (0.43 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.kepler
        reference := "howardPLANETOCCURRENCE0252012a"
        contrastSource := "adapted from table D.2 of CG26, compiled from the cited Kepler occurrence study"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "as in the cited Kepler study; not stated in this paper"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts for the Fressin et al. Kepler row, compiled by CG26 and converted here. -/
def Rb277c8f2bec25fbf : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (4.00 : Rat), upper := (6.00 : Rat), unit := "Earth radii" }
        ridge := { lower := (3.42 : Rat), upper := (5.85 : Rat), unit := "days" }
        savanna := { lower := (5.85 : Rat), upper := (10.00 : Rat), unit := "days" }
        contrastPerPeriod := { central := (2.07 : Rat), plusError := (1.20 : Rat), minusError := (0.71 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (1.71 : Rat)
        contrastPerLogPeriod := { central := (1.21 : Rat), plusError := (0.70 : Rat), minusError := (0.42 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.kepler
        reference := "fressinFALSEPOSITIVERATE2013"
        contrastSource := "adapted from table D.2 of CG26, compiled from the cited Kepler occurrence study"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "as in the cited Kepler study; not stated in this paper"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts for the Mulders et al. Kepler row, compiled by CG26 and converted here. -/
def R02a8502685d03cab : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (5.50 : Rat), upper := (8.50 : Rat), unit := "Earth radii" }
        ridge := { lower := (3.20 : Rat), upper := (5.70 : Rat), unit := "days" }
        savanna := { lower := (5.70 : Rat), upper := (13.20 : Rat), unit := "days" }
        contrastPerPeriod := { central := (1.65 : Rat), plusError := (0.64 : Rat), minusError := (0.47 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (2.06 : Rat)
        contrastPerLogPeriod := { central := (0.80 : Rat), plusError := (0.31 : Rat), minusError := (0.23 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.kepler
        reference := "muldersStelLARMASSDEPENDENTDROPPLANET2015"
        contrastSource := "adapted from table D.2 of CG26, compiled from the cited Kepler occurrence study"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "as in the cited Kepler study; not stated in this paper"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts for the Kunimoto et al. Kepler row, compiled by CG26 and converted here. -/
def R2fe48d88a67c2887 : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (4.00 : Rat), upper := (8.00 : Rat), unit := "Earth radii" }
        ridge := { lower := (3.13 : Rat), upper := (6.25 : Rat), unit := "days" }
        savanna := { lower := (6.25 : Rat), upper := (12.50 : Rat), unit := "days" }
        contrastPerPeriod := { central := (2.08 : Rat), plusError := (1.62 : Rat), minusError := (0.88 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (2.00 : Rat)
        contrastPerLogPeriod := { central := (1.04 : Rat), plusError := (0.81 : Rat), minusError := (0.44 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.kepler
        reference := "kunimotoSearchingEntiretyKepler2020"
        contrastSource := "adapted from table D.2 of CG26, compiled from the cited Kepler occurrence study"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "as in the cited Kepler study; not stated in this paper"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts for the CG24 Kepler row, compiled by CG26 and converted here. -/
def R2e4f01f2c2b225b3 : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (5.50 : Rat), upper := (8.50 : Rat), unit := "Earth radii" }
        ridge := { lower := (3.20 : Rat), upper := (5.70 : Rat), unit := "days" }
        savanna := { lower := (5.70 : Rat), upper := (13.20 : Rat), unit := "days" }
        contrastPerPeriod := { central := (2.16 : Rat), plusError := (0.99 : Rat), minusError := (0.73 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (2.06 : Rat)
        contrastPerLogPeriod := { central := (1.05 : Rat), plusError := (0.48 : Rat), minusError := (0.35 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.kepler
        reference := "CG24"
        contrastSource := "adapted from table D.2 of CG26, compiled from the cited Kepler occurrence study"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "as in the cited Kepler study; not stated in this paper"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts for the TESS-SPOC row based on Paper I, as reported by CG26 and converted here. -/
def Rdb3b8c5a4f59758e : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (5.02 : Rat), upper := (7.96 : Rat), unit := "Earth radii" }
        ridge := { lower := (2.83 : Rat), upper := (5.66 : Rat), unit := "days" }
        savanna := { lower := (5.66 : Rat), upper := (11.31 : Rat), unit := "days" }
        contrastPerPeriod := { central := (2.14 : Rat), plusError := (0.64 : Rat), minusError := (0.49 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (2.00 : Rat)
        contrastPerLogPeriod := { central := (1.07 : Rat), plusError := (0.32 : Rat), minusError := (0.25 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.tessSpoc
        reference := "Paper I"
        contrastSource := "adapted from table D.2 of CG26; the excess reported by CG26 from the TESS-SPOC occurrence rates of Paper I"
        derivation := "C_flat computed in this paper from the widths of the two intervals in period and in logarithmic period; the table column is C_ln = C/C_flat"
        conditions := "TESS-SPOC occurrence posteriors of Paper I, as analysed by CG26"
        posteriorPercentSupportingExcess := none },
    intake := arXiv_2611_12560_intake }

/-- Ridge-savanna contrasts from this paper's TESS-SPOC reanalysis. -/
def R25e9bd62b6e7e67c : Record RidgeSavannaContrastEntry :=
  { value :=
      { radiusRange := { lower := (5.50 : Rat), upper := (8.50 : Rat), unit := "Earth radii" }
        ridge := { lower := (2.83 : Rat), upper := (5.66 : Rat), unit := "days" }
        savanna := { lower := (5.66 : Rat), upper := (11.31 : Rat), unit := "days" }
        contrastPerPeriod := { central := (1.82 : Rat), plusError := (0.42 : Rat), minusError := (0.32 : Rat), errorMeaning := none }
        logUniformContrastPerPeriod := (2.00 : Rat)
        contrastPerLogPeriod := { central := (0.91 : Rat), plusError := (0.21 : Rat), minusError := (0.16 : Rat), errorMeaning := none }
        survey := OccurrenceSurvey.tessSpoc
        reference := "this paper"
        contrastSource := "this paper, re-measured occurrence profile, using two bins for each region, as CG26 did"
        derivation := "C_ln from the posterior samples of the re-measured occurrence profile; the table column is C_ln = C/C_flat"
        conditions := "TESS-SPOC FGK sample, detection pipeline and hierarchical Bayesian framework of Papers I and II, restricted to 5.5 < R_p < 8.5 Earth radii and 0.5 < P < 11.31 d"
        posteriorPercentSupportingExcess := some (33 : Rat) },
    intake := arXiv_2611_12560_intake }

/-- The per-unit-period contrast a log-uniform population gives for the CG26 ridge and savanna intervals. -/
def Rc22a8073afd62171 : Record LogUniformPeriodContrast :=
  { value :=
      { ridge := { lower := (2.83 : Rat), upper := (5.66 : Rat), unit := "days" }
        savanna := { lower := (5.66 : Rat), upper := (11.31 : Rat), unit := "days" }
        savannaToRidgeWidthRatio := (2 : Rat)
        contrastPerPeriod := (2 : Rat)
        method := "C_flat = (Delta ln P_R / Delta P_R) / (Delta ln P_S / Delta P_S); when both intervals span the same factor in period, C_flat = Delta P_S / Delta P_R"
        provenance := "this paper, analytic computation for the intervals adopted by CG26" },
    intake := arXiv_2611_12560_intake }

/-- The per-unit-period contrast in a simulated population with a desert but no ridge. -/
def R49409974017a5aad : Record SimulatedPeriodContrast :=
  { value :=
      { population := "10,000 planets drawn uniformly in ln P over 0.5 to 50 d and in ln R_p over 1 to 16 Earth radii; of those inside the desert boundaries of CG24 only 1 per cent kept"
        keptPercentInsideDesert := (1 : Rat)
        flatPerLogPeriodOutsideDesert := true
        radiusStrip := none
        intervals := "the intervals of CG24 in Table D.2 of CG26"
        contrastPerPeriod := (2.14 : Rat)
        method := "contrast per unit period computed in the simulated population with the stated intervals"
        provenance := "this paper, simulation" },
    intake := arXiv_2611_12560_intake }

/-- true when `x` lies within the printed uncertainty interval of `e`; this is the paper's
    test of being consistent with a value "within their uncertainties". -/
def AsymmetricErrorEstimate.covers (e : AsymmetricErrorEstimate) (x : Rat) : Bool :=
  decide (e.central - e.minusError ≤ x) && decide (x ≤ e.central + e.plusError)

/-- true when `x` lies in the closed range from `lo` to `hi`. -/
def inClosedRange (x lo hi : Rat) : Bool :=
  decide (lo ≤ x) && decide (x ≤ hi)

/-- true when `x` rounds to `t` at one decimal place (half-up convention). -/
def roundsToTenth (x t : Rat) : Bool :=
  decide (t - 0.05 ≤ x) && decide (x < t + 0.05)

/-- the published TESS and Kepler ridge-savanna rows compiled by CG26 (table D.2). -/
def compiledContrastRows : List (Record RidgeSavannaContrastEntry) :=
  [R33438ae2bab30e68, Rb277c8f2bec25fbf, R02a8502685d03cab,
   R2fe48d88a67c2887, R2e4f01f2c2b225b3, Rdb3b8c5a4f59758e]

/-- Claim 1: We show that the reported excess arises from expressing the occurrence density per unit period, $\mathrm{d}N/\mathrm{d}P$, rather than per unit logarithmic period, $\mathrm{d}N/\mathrm{d}\ln P$, where the logarithmic form is standard in planet demographics.
    Stated over the excess CG26 reported from the TESS-SPOC rates: it is above unity per
    unit period; it equals the log-uniform contrast C_flat times the per-ln P contrast;
    its uncertainty interval contains C_flat; and the per-ln P contrast is consistent
    with unity.
    not stated: standard: the paper asserts the logarithmic form is standard, with citations, but gives no count or test of what makes a form standard. -/
theorem arXiv_2611_12560_claim_1 :
    (1 : Rat) < Rdb3b8c5a4f59758e.value.contrastPerPeriod.central ∧
    Rdb3b8c5a4f59758e.value.contrastPerPeriod.central =
      Rdb3b8c5a4f59758e.value.logUniformContrastPerPeriod *
        Rdb3b8c5a4f59758e.value.contrastPerLogPeriod.central ∧
    Rdb3b8c5a4f59758e.value.contrastPerPeriod.covers
      Rdb3b8c5a4f59758e.value.logUniformContrastPerPeriod = true ∧
    Rdb3b8c5a4f59758e.value.contrastPerLogPeriod.covers 1 = true := by
  decide +kernel

/-- Claim 2: Because the savanna interval used for comparison is twice as wide in period as the ridge, a population uniform in $\ln P$ naturally produces a factor-of-two contrast in $\mathrm{d}N/\mathrm{d}P$.
    Stated over the computation for the CG26 intervals: the stated width ratio is 2, the
    log-uniform per-period contrast equals that width ratio, and it is 2. -/
theorem arXiv_2611_12560_claim_2 :
    Rc22a8073afd62171.value.savannaToRidgeWidthRatio = 2 ∧
    Rc22a8073afd62171.value.contrastPerPeriod =
      Rc22a8073afd62171.value.savannaToRidgeWidthRatio ∧
    Rc22a8073afd62171.value.contrastPerPeriod = 2 := by
  decide +kernel

/-- Claim 3: When expressed per unit $\ln P$, the published TESS and Kepler ridge-to-savanna contrasts decrease from 1.6-2.2 to 0.8-1.2, all consistent with unity.
    Stated over the six compiled rows: each per-ln P contrast is below its per-period
    contrast; each per-ln P contrast's interval contains 1; the per-period contrasts lie
    between the Howard row (rounding to 1.6) and the CG24 row (rounding to 2.2); the
    per-ln P contrasts lie between the Mulders row (rounding to 0.8) and the Fressin row
    (rounding to 1.2). -/
theorem arXiv_2611_12560_claim_3 :
    compiledContrastRows.all (fun r =>
      decide (r.value.contrastPerLogPeriod.central < r.value.contrastPerPeriod.central)) = true ∧
    compiledContrastRows.all (fun r => r.value.contrastPerLogPeriod.covers 1) = true ∧
    compiledContrastRows.all (fun r =>
      inClosedRange r.value.contrastPerPeriod.central
        R33438ae2bab30e68.value.contrastPerPeriod.central
        R2e4f01f2c2b225b3.value.contrastPerPeriod.central) = true ∧
    compiledContrastRows.all (fun r =>
      inClosedRange r.value.contrastPerLogPeriod.central
        R02a8502685d03cab.value.contrastPerLogPeriod.central
        Rb277c8f2bec25fbf.value.contrastPerLogPeriod.central) = true ∧
    roundsToTenth R33438ae2bab30e68.value.contrastPerPeriod.central 1.6 = true ∧
    roundsToTenth R2e4f01f2c2b225b3.value.contrastPerPeriod.central 2.2 = true ∧
    roundsToTenth R02a8502685d03cab.value.contrastPerLogPeriod.central 0.8 = true ∧
    roundsToTenth Rb277c8f2bec25fbf.value.contrastPerLogPeriod.central 1.2 = true := by
  decide +kernel

/-- Claim 4: A simulated population with a desert but no intrinsic excess reproduces the appearance of a ridge in $\mathrm{d}N/\mathrm{d}P$ precisely.
    Stated over the simulation: the desert is depleted (fewer than all planets kept), the
    density per unit ln P is flat outside the desert by construction, the simulated
    per-period contrast is above unity, and it lies within the uncertainty interval of the
    CG24 contrast it is compared with.
    not stated: precisely: the paper calls the match "almost identical" but gives no tolerance for a precise reproduction. -/
theorem arXiv_2611_12560_claim_4 :
    R49409974017a5aad.value.keptPercentInsideDesert < 100 ∧
    R49409974017a5aad.value.flatPerLogPeriodOutsideDesert = true ∧
    (1 : Rat) < R49409974017a5aad.value.contrastPerPeriod ∧
    R2e4f01f2c2b225b3.value.contrastPerPeriod.covers
      R49409974017a5aad.value.contrastPerPeriod = true := by
  decide +kernel

/-- Claim 5: we find a ridge-to-savanna ratio of $0.91^{+0.21}_{-0.16}$ per unit $\ln P$, which does not support the claimed overdensity at the ridge
    Stated over this paper's TESS-SPOC row: the per-ln P ratio is 0.91 +0.21 -0.16, its
    central value is below 1, and its interval contains 1. -/
theorem arXiv_2611_12560_claim_5 :
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.central = 0.91 ∧
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.plusError = 0.21 ∧
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.minusError = 0.16 ∧
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.central < 1 ∧
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.covers 1 = true := by
  decide +kernel

/-- Claim 6: Taken together, these tests imply that the published ridge is a result of the scale choice used, rather than a definitive property of the observed planet population.
    Stated over the tests: every published contrast is above unity per unit period but
    consistent with unity per unit ln P; the simulation without excess gives a per-period
    contrast within the CG24 interval; and this paper's per-ln P ratio is consistent with
    unity.
    not stated: definitive: the paper gives no criterion for when a feature counts as a definitive property of the population. -/
theorem arXiv_2611_12560_claim_6 :
    compiledContrastRows.all (fun r =>
      decide ((1 : Rat) < r.value.contrastPerPeriod.central)) = true ∧
    compiledContrastRows.all (fun r => r.value.contrastPerLogPeriod.covers 1) = true ∧
    R49409974017a5aad.value.flatPerLogPeriodOutsideDesert = true ∧
    R2e4f01f2c2b225b3.value.contrastPerPeriod.covers
      R49409974017a5aad.value.contrastPerPeriod = true ∧
    R25e9bd62b6e7e67c.value.contrastPerLogPeriod.covers 1 = true := by
  decide +kernel

end Organum
