import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_30673_intake : Intake :=
  { source := "sha256:fcb452453ca24f877f23f85a085116164daf648911c34a22a4be080dba61a15e", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- the target star of this paper, by its Henry Draper designation. -/
def tapasNineTargetStar : String := "HD 102272"

/-- A subset of a multi-season, multi-instrument stellar radial-velocity (RV) time
    series, named by observing season or by combination, as a paper names it. -/
inductive RVSeasonSubset where
  /-- the first observing season (HET/HRS). -/
  | hrsSeasonOne
  /-- the second observing season (HET/HRS). -/
  | hrsSeasonTwo
  /-- the third observing season (HARPS archive). -/
  | harpsSeasonThree
  /-- all HRS data combined. -/
  | allHrs
  /-- all data of all instruments combined. -/
  | allCombined
  deriving DecidableEq, Repr

/-- A quantity measured from stellar spectra: the radial velocity or a
    spectroscopic activity / line-shape indicator. -/
inductive StellarSpectrumQuantity where
  /-- the radial velocity. -/
  | radialVelocity
  /-- the chromatic index CRX (slope of RV against log wavelength, serval). -/
  | chromaticIndex
  /-- the differential line width dLW (serval). -/
  | differentialLineWidth
  /-- the line-width difference ΔFe = FWHM(Fe I 6842) minus FWHM(Fe I 6810),
      in km/s, between a magnetically sensitive and a reference iron line. -/
  | feLineWidthDifference
  /-- a Mount-Wilson-like S_HK calcium-line index. -/
  | mountWilsonLikeSIndex
  deriving DecidableEq, Repr

/-- The strongest peak of a periodogram of stellar RVs, as reported: the data
    subsets it is found in, its period, and whether the periodogram is of
    residuals after removing a signal. Differs from a fitted orbital period:
    it is a periodogram feature, not a model parameter. -/
structure StrongestRVPeriodogramPeak where
  /-- the star observed. -/
  star : String
  /-- the data subsets in each of which this is the strongest peak. -/
  subsets : List RVSeasonSubset
  /-- the signal removed before computing the periodogram, if any. -/
  residualsAfter : Option String
  /-- the period of the peak, in days. -/
  periodDays : Rat
  /-- whether the period is stated only approximately. -/
  approximate : Bool
  /-- the periodogram used. -/
  periodogram : String
  /-- where it comes from. -/
  origin : String

/-- Amplitudes of a stellar RV variation reported separately per observing season. -/
structure SeasonalRVAmplitudes where
  /-- the star observed. -/
  star : String
  /-- each season with its amplitude. -/
  amplitudes : List (RVSeasonSubset × Rat)
  /-- unit of the amplitudes. -/
  unit : String
  /-- the kind of amplitude (semi-amplitude, peak-to-peak), if stated. -/
  amplitudeKind : Option String
  /-- where it comes from. -/
  origin : String

/-- A difference of Bayesian log-evidences, ln Z of one model minus ln Z of
    another fitted to the same data; positive favours the first. Differs from a
    summary error statistic: it ranks two models, it does not measure agreement. -/
structure BayesianEvidenceComparison where
  /-- the star observed. -/
  star : String
  /-- the model favoured when the difference is positive. -/
  favouredIfPositive : String
  /-- the model it is compared with. -/
  alternative : String
  /-- the period of the extra periodic term of the favoured model, in days, if fixed. -/
  addedPeriodDays : Option Rat
  /-- the data fitted jointly. -/
  fittedData : List String
  /-- ln Z(favoured) minus ln Z(alternative). -/
  deltaLnZ : Rat
  /-- the stated plus-or-minus uncertainty, if any. -/
  plusMinus : Option Rat
  /-- how the evidences were computed. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A fitted model parameter reported as a central value with asymmetric
    upper and lower uncertainties. -/
structure AsymmetricPosteriorEstimate where
  /-- what is estimated. -/
  quantity : String
  /-- unit. -/
  unit : String
  /-- the central value. -/
  central : Rat
  /-- upper uncertainty. -/
  plusErr : Rat
  /-- lower uncertainty. -/
  minusErr : Rat
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- The peak-to-peak amplitude of one spectroscopic observable as predicted by a
    stellar-variability model from synthetic spectra and as measured in observed
    spectra. Differs from a model–experiment comparison over many conditions:
    it is a single paired value for one model and one star. -/
structure SyntheticObservedPeakToPeak where
  /-- the star observed. -/
  star : String
  /-- the model producing the synthetic spectra. -/
  model : String
  /-- the observable compared. -/
  observable : StellarSpectrumQuantity
  /-- unit of both amplitudes. -/
  unit : String
  /-- synthetic peak-to-peak amplitude. -/
  synthetic : Rat
  /-- observed peak-to-peak amplitude. -/
  observed : Rat
  /-- how the synthetic value was obtained. -/
  syntheticMethod : String
  /-- how the observed value was obtained. -/
  observedMethod : String
  /-- where it comes from. -/
  origin : String

/-- A reported Pearson correlation between two quantities measured on the same
    epochs, with its coefficient and p-value. -/
structure PearsonCorrelationReport where
  /-- the star observed. -/
  star : String
  /-- first quantity. -/
  x : StellarSpectrumQuantity
  /-- second quantity. -/
  y : StellarSpectrumQuantity
  /-- instrument and reduction. -/
  instrument : String
  /-- number of epochs, if stated. -/
  epochs : Option Nat
  /-- Pearson coefficient r. -/
  r : Rat
  /-- p-value. -/
  p : Rat
  /-- where it comes from. -/
  origin : String

/-- How many stars of a selected sample show a correlation between two
    spectroscopic quantities by a stated criterion, with the printed percentage. -/
structure CorrelationOccurrence where
  /-- the stellar population. -/
  population : String
  /-- the data source. -/
  dataSource : String
  /-- how the sample was selected. -/
  selection : String
  /-- number of stars in the sample. -/
  sampleSize : Nat
  /-- number of stars meeting the criterion. -/
  withCorrelation : Nat
  /-- the percentage as printed. -/
  percentStated : Rat
  /-- its printed plus-or-minus uncertainty (percentage points). -/
  percentPlusMinus : Rat
  /-- the criterion for counting a star. -/
  criterion : String
  /-- where it comes from. -/
  origin : String

/-- the p-value below which this paper calls a Pearson correlation statistically
    significant ("We adopted p<0.02 as the threshold"). -/
def arXiv_2612_30673_pearsonPThreshold : Rat := 0.02

/-- the log-evidence difference at or above which the scale the paper cites
    (Trotta 2008) counts as strong evidence. -/
def arXiv_2612_30673_strongEvidenceDeltaLnZ : Rat := 5

/-- `a` out of `n` is a larger fraction than `b` out of `m` (cross-multiplied). -/
abbrev CountFractionExceeds (a n b m : Nat) : Prop := b * n < a * m

/-- the ≈128 d periodicity as the strongest GLS peak in each season and combined. -/
def Rdee16c6511077dbd : Record StrongestRVPeriodogramPeak :=
  { value :=
      { star := tapasNineTargetStar
        subsets := [.hrsSeasonOne, .hrsSeasonTwo, .harpsSeasonThree, .allCombined]
        residualsAfter := none
        periodDays := (128 : Rat)
        approximate := true
        periodogram := "generalised Lomb-Scargle periodogram of the RVs"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- the RV amplitudes of the three observing seasons. -/
def R9bea4f74d7d96e77 : Record SeasonalRVAmplitudes :=
  { value :=
      { star := tapasNineTargetStar
        amplitudes := [(.hrsSeasonOne, (395 : Rat)), (.hrsSeasonTwo, (378 : Rat)), (.harpsSeasonThree, (345 : Rat))]
        unit := "m/s"
        amplitudeKind := none
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- GP evidence comparison for the HARPS RVs alone. -/
def R5bff9a0d9172e9b7 : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "quasi-periodic Gaussian-process model plus an RV sinusoid"
        alternative := "otherwise identical activity-only Gaussian-process model"
        addedPeriodDays := some (128.5 : Rat)
        fittedData := ["HARPS RV"]
        deltaLnZ := (1.7 : Rat)
        plusMinus := none
        method := "Bayesian evidences from dynesty dynamic nested sampling"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- GP evidence comparison for the HARPS RVs fitted jointly with dLW. -/
def R61faf2167cd96684 : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "joint RV and activity-indicator Gaussian-process model with one shared quasi-periodic latent function, plus an RV sinusoid"
        alternative := "otherwise identical activity-only Gaussian-process model"
        addedPeriodDays := some (128.5 : Rat)
        fittedData := ["HARPS RV", "HARPS dLW (serval)"]
        deltaLnZ := (14.3 : Rat)
        plusMinus := none
        method := "Bayesian evidences from dynesty dynamic nested sampling"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- GP evidence comparison for the HARPS RVs fitted jointly with H-alpha. -/
def R804a7b1d641d4662 : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "joint RV and activity-indicator Gaussian-process model with one shared quasi-periodic latent function, plus an RV sinusoid"
        alternative := "otherwise identical activity-only Gaussian-process model"
        addedPeriodDays := some (128.5 : Rat)
        fittedData := ["HARPS RV", "HARPS H-alpha (serval)"]
        deltaLnZ := (6.9 : Rat)
        plusMinus := none
        method := "Bayesian evidences from dynesty dynamic nested sampling"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- GP evidence comparison for the HARPS RVs fitted jointly with all three indicators. -/
def Rd67a5fd485435eea : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "joint RV and activity-indicator Gaussian-process model with one shared quasi-periodic latent function, plus an RV sinusoid"
        alternative := "otherwise identical activity-only Gaussian-process model"
        addedPeriodDays := some (128.5 : Rat)
        fittedData := ["HARPS RV", "HARPS CRX (serval)", "HARPS dLW (serval)", "HARPS H-alpha (serval)"]
        deltaLnZ := (13.1 : Rat)
        plusMinus := none
        method := "Bayesian evidences from dynesty dynamic nested sampling"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- GP evidence comparison for the HARPS RVs fitted jointly with CRX. -/
def R1a92aa887f1e4a91 : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "joint RV and activity-indicator Gaussian-process model with one shared quasi-periodic latent function, plus an RV sinusoid"
        alternative := "otherwise identical activity-only Gaussian-process model"
        addedPeriodDays := some (128.5 : Rat)
        fittedData := ["HARPS RV", "HARPS CRX (serval)"]
        deltaLnZ := (3.4 : Rat)
        plusMinus := none
        method := "Bayesian evidences from dynesty dynamic nested sampling"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- evidence comparison of the two-planet N-body solution with a single Keplerian. -/
def R03ed4a2e1870fc1b : Record BayesianEvidenceComparison :=
  { value :=
      { star := tapasNineTargetStar
        favouredIfPositive := "two-planet N-body model"
        alternative := "single-Keplerian model fitted to the same data using the same procedure"
        addedPeriodDays := none
        fittedData := ["HRS RV, nightly binned", "HARPS RV, nightly binned"]
        deltaLnZ := (1.45 : Rat)
        plusMinus := some (0.28 : Rat)
        method := "Bayesian evidences from dynesty nested sampling; orientation (two-planet minus single-planet) as implied by the paper reading the value as weak evidence and saying the data do not strongly favour the two-planet model"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- the fitted orbital period of the candidate outer companion c. -/
def R8a678cfdbb13e9b4 : Record AsymmetricPosteriorEstimate :=
  { value :=
      { quantity := "orbital period of candidate planet c in the two-planet N-body solution"
        unit := "d"
        central := (1824 : Rat)
        plusErr := (115 : Rat)
        minusErr := (98 : Rat)
        method := "rebound N-body model fitted to HRS and HARPS RVs with dynesty nested sampling; which statistic the central value is, is not stated"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- the strongest residual periodogram peak after removing the planet b signal. -/
def Rbef6f58283931315 : Record StrongestRVPeriodogramPeak :=
  { value :=
      { star := tapasNineTargetStar
        subsets := [.allCombined]
        residualsAfter := some "the 128.5 d signal of planet b"
        periodDays := (1800 : Rat)
        approximate := true
        periodogram := "generalised Lomb-Scargle periodogram of the RV residuals"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- synthetic and observed RV peak-to-peak amplitudes for the adopted NRO model. -/
def R17881e47ea46ec3a : Record SyntheticObservedPeakToPeak :=
  { value :=
      { star := tapasNineTargetStar
        model := "pyoscillot single sectoral (l,m)=(1,+1) non-radial oscillation mode, inclination 90 deg, k = 2410, velocity only"
        observable := .radialVelocity
        unit := "m/s"
        synthetic := (351.7 : Rat)
        observed := (346.1 : Rat)
        syntheticMethod := "unscaled synthetic disk-integrated spectra from pyoscillot measured with serval"
        observedMethod := "HARPS spectra measured with serval"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- synthetic and observed CRX peak-to-peak amplitudes for the adopted NRO model. -/
def Rcac3125a5eff896c : Record SyntheticObservedPeakToPeak :=
  { value :=
      { star := tapasNineTargetStar
        model := "pyoscillot single sectoral (l,m)=(1,+1) non-radial oscillation mode, inclination 90 deg, k = 2410, velocity only"
        observable := .chromaticIndex
        unit := "m/s per neper"
        synthetic := (40.0 : Rat)
        observed := (83.0 : Rat)
        syntheticMethod := "synthetic disk-integrated spectra from pyoscillot measured with serval; no independent CRX amplitude rescaling"
        observedMethod := "HARPS spectra measured with serval"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- Pearson correlation of ΔFe with the HARPS RVs. -/
def Ra3d141d3b71cf52e : Record PearsonCorrelationReport :=
  { value :=
      { star := tapasNineTargetStar
        x := .feLineWidthDifference
        y := .radialVelocity
        instrument := "HARPS"
        epochs := some 24
        r := (0.47 : Rat)
        p := (0.022 : Rat)
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- Pearson correlation of ΔFe with CRX in the HARPS spectra. -/
def Rd80bd4cdafdc7769 : Record PearsonCorrelationReport :=
  { value :=
      { star := tapasNineTargetStar
        x := .feLineWidthDifference
        y := .chromaticIndex
        instrument := "HARPS"
        epochs := none
        r := (0.57 : Rat)
        p := (0.004 : Rat)
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- Pearson correlation of ΔFe with the Mount-Wilson-like S_HK index in the HARPS spectra. -/
def R810a4273c779f838 : Record PearsonCorrelationReport :=
  { value :=
      { star := tapasNineTargetStar
        x := .feLineWidthDifference
        y := .mountWilsonLikeSIndex
        instrument := "HARPS"
        epochs := none
        r := (-0.59 : Rat)
        p := (0.002 : Rat)
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- giants of the public HARPS database with a significant CRX–RV correlation. -/
def Rf1fb9204e1f62fa3 : Record CorrelationOccurrence :=
  { value :=
      { population := "giant stars"
        dataSource := "public HARPS data (the HARPS public RV database cited by the paper)"
        selection := "among 529 giant stars with log g < 3.5, those with more than 20 RV and CRX measurements in total, after removing obvious outlier points"
        sampleSize := 65
        withCorrelation := 27
        percentStated := (42 : Rat)
        percentPlusMinus := (8 : Rat)
        criterion := "statistically significant correlation between CRX and RV, p < 0.02"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- M dwarfs of the public HARPS database with a significant RV–CRX correlation. -/
def R5f8c53a74dde3b8b : Record CorrelationOccurrence :=
  { value :=
      { population := "M dwarfs"
        dataSource := "HARPS public database"
        selection := "log g > 4.5 and 2380 K <= Teff <= 3850 K, with at least 20 RV and CRX epochs"
        sampleSize := 96
        withCorrelation := 7
        percentStated := (7 : Rat)
        percentPlusMinus := (3 : Rat)
        criterion := "statistically significant correlation between RV and CRX, p < 0.02"
        origin := "this paper" }
    intake := arXiv_2612_30673_intake }

/-- CARMENES M dwarfs with a strong-to-moderate CRX–RV correlation (cited study). -/
def R001d773f42aa7e56 : Record CorrelationOccurrence :=
  { value :=
      { population := "M dwarfs"
        dataSource := "CARMENES"
        selection := "the 215 M dwarfs analysed in the cited study"
        sampleSize := 215
        withCorrelation := 39
        percentStated := (18 : Rat)
        percentPlusMinus := (3 : Rat)
        criterion := "strong-to-moderate CRX-RV correlation, by the cited study's own classification"
        origin := "cited study, reference key 2025A&A...696A..27J" }
    intake := arXiv_2612_30673_intake }

/-- CARMENES M dwarfs with a linear CRX–RV relationship (cited study). -/
def R0bb3b2c4bd5577eb : Record CorrelationOccurrence :=
  { value :=
      { population := "M dwarfs"
        dataSource := "CARMENES"
        selection := "the 215 M dwarfs analysed in the cited study"
        sampleSize := 215
        withCorrelation := 13
        percentStated := (6 : Rat)
        percentPlusMinus := (2 : Rat)
        criterion := "linear CRX-RV relationship (all with negative gradients), by the cited study's own classification"
        origin := "cited study, reference key 2025A&A...696A..27J" }
    intake := arXiv_2612_30673_intake }

/-- Claim 1: We find a consistent 128.5-day periodic signal in the RVs and propose a planet as the most likely explanation for this signal.

    Stated as: the ≈128 d periodicity is the strongest GLS peak in each of the
    three seasons separately and in the combined data, and the joint fit of the
    RVs with all three HARPS activity indicators favours adding a 128.5 d RV
    sinusoid over the activity-only GP model with a log-evidence difference at
    or above the cited strong-evidence level (5).
    not stated: consistent: beyond the period being the strongest peak in every season (proved), the paper calls the seasonal amplitudes similar and the signal stable in amplitude and phase but gives no test of similarity or stability.
    not stated: most likely: the paper tests the planet against stellar activity alone by Bayesian evidence (proved), but ranks it against non-radial oscillations and other explanations only qualitatively, with no stated criterion. -/
theorem arXiv_2612_30673_claim_1 :
    Rdee16c6511077dbd.value.subsets =
      [RVSeasonSubset.hrsSeasonOne, RVSeasonSubset.hrsSeasonTwo,
       RVSeasonSubset.harpsSeasonThree, RVSeasonSubset.allCombined] ∧
    Rdee16c6511077dbd.value.residualsAfter = none ∧
    Rdee16c6511077dbd.value.periodDays = (128 : Rat) ∧
    Rd67a5fd485435eea.value.addedPeriodDays = some (128.5 : Rat) ∧
    arXiv_2612_30673_strongEvidenceDeltaLnZ ≤ Rd67a5fd485435eea.value.deltaLnZ := by
  decide +kernel

/-- Claim 2: We further present evidence of another candidate companion in a 1824 d orbit.

    Stated as: the fitted period of candidate c is 1824 d, the strongest peak of
    the residuals after removing the planet b signal lies near 1800 d, and the
    log-evidence difference of the two-planet over the single-Keplerian model is
    positive (the paper's scale reads a positive value as favouring the model
    with the planet; 1.45 is called weak evidence). -/
theorem arXiv_2612_30673_claim_2 :
    R8a678cfdbb13e9b4.value.central = (1824 : Rat) ∧
    Rbef6f58283931315.value.residualsAfter.isSome = true ∧
    Rbef6f58283931315.value.periodDays = (1800 : Rat) ∧
    (0 : Rat) < R03ed4a2e1870fc1b.value.deltaLnZ := by
  decide +kernel

/-- Claim 3: Our non-radial oscillation models reproduce the observed RV amplitude, but the chromatic index (CRX) amplitudes predicted from the synthetic spectra do not match those measured in the HARPS spectra.

    Stated as the recorded comparison: for the adopted NRO model the synthetic
    and observed RV peak-to-peak amplitudes are 351.7 and 346.1 m/s, and the
    synthetic and observed CRX peak-to-peak amplitudes are 40.0 and 83.0 m/s per neper.
    not stated: reproduce: the paper calls the synthetic RV amplitude close to the observed one but states no tolerance within which an amplitude counts as reproduced.
    not stated: do not match: the paper says the CRX amplitudes do not agree as well and are underpredicted by about a factor of two, but states no tolerance for agreement. -/
theorem arXiv_2612_30673_claim_3 :
    R17881e47ea46ec3a.value.observable = StellarSpectrumQuantity.radialVelocity ∧
    R17881e47ea46ec3a.value.synthetic = (351.7 : Rat) ∧
    R17881e47ea46ec3a.value.observed = (346.1 : Rat) ∧
    Rcac3125a5eff896c.value.observable = StellarSpectrumQuantity.chromaticIndex ∧
    Rcac3125a5eff896c.value.synthetic = (40.0 : Rat) ∧
    Rcac3125a5eff896c.value.observed = (83.0 : Rat) := by
  decide +kernel

/-- Claim 4: We present variations in the difference between the line widths of FeI $λ$6842.7 AA and $λ$6810.3 AA ($Δ{\rm Fe}$) as a possible indicator of magnetic activity, based on its observed correlation with the RVs and other activity indicators in our data.

    Stated as: ΔFe has a positive observed Pearson coefficient with the RVs, and
    its correlations with CRX and with the S_HK index are below the paper's
    significance threshold p < 0.02. Reading taken for "correlation with the
    RVs": the observed coefficient (r = +0.47); on the reading "statistically
    significant", the paper's own threshold refutes it (p = 0.022).
    not stated: possible indicator of magnetic activity: the paper gives no test for when a quantity counts as an indicator of magnetic activity. -/
theorem arXiv_2612_30673_claim_4 :
    Ra3d141d3b71cf52e.value.x = StellarSpectrumQuantity.feLineWidthDifference ∧
    Ra3d141d3b71cf52e.value.y = StellarSpectrumQuantity.radialVelocity ∧
    (0 : Rat) < Ra3d141d3b71cf52e.value.r ∧
    Rd80bd4cdafdc7769.value.x = StellarSpectrumQuantity.feLineWidthDifference ∧
    Rd80bd4cdafdc7769.value.y = StellarSpectrumQuantity.chromaticIndex ∧
    Rd80bd4cdafdc7769.value.p < arXiv_2612_30673_pearsonPThreshold ∧
    R810a4273c779f838.value.x = StellarSpectrumQuantity.feLineWidthDifference ∧
    R810a4273c779f838.value.y = StellarSpectrumQuantity.mountWilsonLikeSIndex ∧
    R810a4273c779f838.value.p < arXiv_2612_30673_pearsonPThreshold := by
  decide +kernel

/-- Claim 5: Finally, we show that RV chromaticity (i.e. a correlation between the RV and CRX) is more common among giant stars than among M dwarfs.

    Stated as: the fraction of HARPS giants with a significant CRX–RV
    correlation (27 of 65) exceeds the fraction of HARPS M dwarfs with one
    (7 of 96, same criterion p < 0.02) and the fractions of CARMENES M dwarfs of
    the cited study under both of its classifications (39 of 215 strong-to-moderate,
    13 of 215 linear), whose criteria differ from the p < 0.02 test. -/
theorem arXiv_2612_30673_claim_5 :
    CountFractionExceeds Rf1fb9204e1f62fa3.value.withCorrelation Rf1fb9204e1f62fa3.value.sampleSize
      R5f8c53a74dde3b8b.value.withCorrelation R5f8c53a74dde3b8b.value.sampleSize ∧
    CountFractionExceeds Rf1fb9204e1f62fa3.value.withCorrelation Rf1fb9204e1f62fa3.value.sampleSize
      R001d773f42aa7e56.value.withCorrelation R001d773f42aa7e56.value.sampleSize ∧
    CountFractionExceeds Rf1fb9204e1f62fa3.value.withCorrelation Rf1fb9204e1f62fa3.value.sampleSize
      R0bb3b2c4bd5577eb.value.withCorrelation R0bb3b2c4bd5577eb.value.sampleSize := by
  decide +kernel

end Organum
