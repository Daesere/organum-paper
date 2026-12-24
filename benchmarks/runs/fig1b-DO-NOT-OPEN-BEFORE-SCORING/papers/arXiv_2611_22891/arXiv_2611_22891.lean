import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_22891_intake : Intake :=
  { source := "sha256:094768dc94c8e75697bef4f63aeb75b2ad8ef92ebe84c93b6547725615848ab0", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4c76df26edbb", submitter := "organum-reader" }

/-- a PDF fit configuration to the combined HERA I+II inclusive deep-inelastic
    reduced cross sections of H1 and ZEUS (neutral and charged current; only
    measurements with Q² ≥ 3.5 GeV² kept, 1145 measurements), with QCD
    predictions at NNLO in the MS-bar scheme and fixed αs(MZ) = 0.118, fitted in
    xFitter with the HERAPDF2.0 χ² definition. -/
inductive HeraPdfFitSetup where
  /-- "HERAPDF2.0, NNLO, RTOPT": the HERAPDF2.0 parametrisation at
      Q0² = 1.9 GeV², fixed-order NNLO, RTOPT heavy-quark scheme for neutral
      current and zero-mass for charged current. -/
  | heraStandardNnloRtopt
  /-- "HERAPDF-BG, NNLO, RTOPT": the Bonvini–Giuli parametrisation, with ln x
      and (ln x)² terms, otherwise as the HERAPDF2.0, NNLO, RTOPT setup. -/
  | bonviniGiuliNnloRtopt
  /-- "HERAPDF-BG, NNLO+NLLx, FONLL-C": the Bonvini–Giuli parametrisation with
      Q0 = 1.6 GeV, mc = 1.46 GeV and μc = 1.12 mc, NNLO matched to NLLx small-x
      resummation (HELL 3.0) through APFEL in the FONLL-C scheme. -/
  | bonviniGiuliNnloNllxFonllC
  deriving DecidableEq, Repr

/-- the functional form of the input PDFs of a HERA fit. -/
inductive HeraPdfParametrisation where
  /-- the HERAPDF2.0 form: A x^B (1−x)^C P(x), with a negative extra gluon term. -/
  | heraStandardForm
  /-- the Bonvini–Giuli form, adding ln x and (ln x)² terms for more small-x
      shape freedom. -/
  | bonviniGiuliForm
  deriving DecidableEq, Repr

/-- the input parametrisation each fit setup uses. -/
def HeraPdfFitSetup.parametrisation : HeraPdfFitSetup → HeraPdfParametrisation
  | .heraStandardNnloRtopt => .heraStandardForm
  | .bonviniGiuliNnloRtopt => .bonviniGiuliForm
  | .bonviniGiuliNnloNllxFonllC => .bonviniGiuliForm

/-- whether a fit setup includes NLLx small-x resummation (otherwise it is
    fixed-order NNLO). -/
def HeraPdfFitSetup.hasSmallXResummation : HeraPdfFitSetup → Bool
  | .heraStandardNnloRtopt => false
  | .bonviniGiuliNnloRtopt => false
  | .bonviniGiuliNnloNllxFonllC => true

/-- the number of fitted PDF parameters of an input parametrisation. -/
structure PdfParametrisationSize where
  /-- the parametrisation. -/
  form : HeraPdfParametrisation
  /-- its number of fitted parameters. -/
  fittedParameters : Nat

/-- how the Gamma Variance Model error-on-error parameters ε_s of the 169
    correlated systematic sources are assigned in a fit. ε_s = 0 gives the usual
    quadratic nuisance-parameter constraint, ε_s > 0 a logarithmic one.
    Statistical and aggregated uncorrelated systematic uncertainties are left
    unchanged; PDF parameters and nuisance parameters are refitted. -/
inductive ErrorsOnErrorsTreatment where
  /-- the Gaussian baseline: ε_s = 0 for all correlated sources. -/
  | gaussian
  /-- the final fit of forward selection: starting from the Gaussian baseline,
      sources are added one at a time with ε_s = 0.6, each step keeping the one
      giving the largest reduction of the Bartlett-corrected minimum χ²_B, until
      the best remaining source reduces it by at most 1; all other sources keep
      ε_s = 0. -/
  | forwardSelection
  /-- the a priori assignment: ε_s = 0.6 for the seven procedural sources of the
      HERA combination, 0.3 for the 40 sysHZComb sources of the HERA combination
      pull study, 0 for the remaining 122. -/
  | informed
  deriving DecidableEq, Repr

/-- which minimum χ² is reported. -/
inductive MinimumChi2Kind where
  /-- the minimum of the fit's χ² (equal to the Bartlett-corrected value when all
      ε_s = 0). -/
  | rawMinimum
  /-- the minimum divided by the Bartlett factor C_χ² = 1 + b_χ²/n_dof. -/
  | bartlettCorrected
  deriving DecidableEq, Repr

/-- a reported goodness of fit of a HERA PDF fit: a minimum χ² with its number
    of degrees of freedom, as printed (whole units). -/
structure PdfFitGoodness where
  /-- the fit setup. -/
  setup : HeraPdfFitSetup
  /-- how errors-on-errors are assigned. -/
  treatment : ErrorsOnErrorsTreatment
  /-- which minimum χ² is reported. -/
  kind : MinimumChi2Kind
  /-- the minimum χ², as printed. -/
  chi2 : Nat
  /-- the number of degrees of freedom (measurements minus fitted PDF parameters). -/
  ndof : Nat

/-- the fit with errors-on-errors `e` has a lower reported minimum χ² than the
    Gaussian fit `g` of the same setup and degrees of freedom. -/
abbrev FitChi2LoweredFromGaussian (g e : PdfFitGoodness) : Prop :=
  g.setup = e.setup ∧ g.treatment = ErrorsOnErrorsTreatment.gaussian ∧
  e.treatment ≠ ErrorsOnErrorsTreatment.gaussian ∧ g.ndof = e.ndof ∧ e.chi2 < g.chi2

/-- a bin in the negative squared four-momentum transfer Q² (GeV²). -/
inductive QSquaredBin where
  /-- Q² < 10 GeV². -/
  | belowTen
  /-- 10 ≤ Q² < 30 GeV². -/
  | tenToThirty
  /-- 30 ≤ Q² < 100 GeV². -/
  | thirtyToHundred
  /-- 100 ≤ Q² < 1000 GeV². -/
  | hundredToThousand
  /-- Q² ≥ 1000 GeV². -/
  | thousandAndAbove
  deriving DecidableEq, Repr

/-- a bin in Bjorken x. -/
inductive BjorkenXBin where
  /-- x < 10⁻³. -/
  | belowThousandth
  /-- 10⁻³ ≤ x < 10⁻². -/
  | thousandthToHundredth
  /-- 10⁻² ≤ x < 10⁻¹. -/
  | hundredthToTenth
  /-- x ≥ 10⁻¹. -/
  | tenthAndAbove
  deriving DecidableEq, Repr

/-- the change of the pointwise data contribution χ²_data in one (Q², x) bin,
    with the number of fitted measurements in the bin. -/
structure BinnedDataChi2Change where
  /-- the Q² bin. -/
  qBin : QSquaredBin
  /-- the x bin. -/
  xBin : BjorkenXBin
  /-- χ²_data(modified) − χ²_data(baseline) in the bin; negative is a better
      description. -/
  change : Rat
  /-- the number of fitted measurements in the bin. -/
  points : Nat

/-- a table of the change of χ²_data between two fits of the same setup, binned
    in Q² and x. χ²_data is the first sum of the xFitter χ² (the pointwise data
    term), evaluated at each fit's best fit before the Bartlett correction, with
    the logarithmic normalisation and nuisance-parameter constraint terms
    excluded. Empty bins are absent; totals are as printed. -/
structure DataChi2ChangeTable where
  /-- the fit setup. -/
  setup : HeraPdfFitSetup
  /-- the reference fit. -/
  baseline : ErrorsOnErrorsTreatment
  /-- the compared fit. -/
  modified : ErrorsOnErrorsTreatment
  /-- the populated bins. -/
  cells : List BinnedDataChi2Change
  /-- the printed total of each Q² row. -/
  rowTotals : List (QSquaredBin × Rat)
  /-- the printed total of each x column. -/
  columnTotals : List (BjorkenXBin × Rat)
  /-- the printed grand total. -/
  total : Rat

/-- the change printed in a given bin, if populated. -/
def DataChi2ChangeTable.cellChange (t : DataChi2ChangeTable) (q : QSquaredBin)
    (x : BjorkenXBin) : Option Rat :=
  (t.cells.find? (fun c => decide (c.qBin = q) && decide (c.xBin = x))).map
    (fun c => c.change)

/-- the printed total of a Q² row. -/
def DataChi2ChangeTable.rowTotal (t : DataChi2ChangeTable) (q : QSquaredBin) : Option Rat :=
  (t.rowTotals.find? (fun p => decide (p.1 = q))).map (fun p => p.2)

/-- the printed total of an x column. -/
def DataChi2ChangeTable.columnTotal (t : DataChi2ChangeTable) (x : BjorkenXBin) : Option Rat :=
  (t.columnTotals.find? (fun p => decide (p.1 = x))).map (fun p => p.2)

/-- `v` is at most every value of `vs` (the most negative, for changes). -/
abbrev RatAtMostAllOf (v : Rat) (vs : List Rat) : Prop := ∀ w ∈ vs, v ≤ w

/-- a PDF of the HERA fits. -/
inductive HeraPdfKind where
  /-- the up-valence distribution u_v. -/
  | upValence
  /-- the down-valence distribution d_v. -/
  | downValence
  /-- the gluon distribution g. -/
  | gluon
  deriving DecidableEq, Repr

/-- an approximate percentage as a paper words it. -/
inductive ApproxPercentBound where
  /-- "up to about" this many percent. -/
  | upToAbout (percent : Rat)
  /-- "about" a range from `low` to `high` percent. -/
  | aboutRange (low high : Rat)

/-- the stated percentage is an increase (positive). -/
def ApproxPercentBound.isIncrease : ApproxPercentBound → Bool
  | .upToAbout p => decide (0 < p)
  | .aboutRange lo hi => decide (0 < lo) && decide (lo ≤ hi)

/-- the reported broadening of a PDF's confidence interval of one fit relative to
    another, at a stated scale and x region, as read by the paper from its PDF
    comparison. -/
structure PdfIntervalBroadening where
  /-- the fit setup. -/
  setup : HeraPdfFitSetup
  /-- the reference fit. -/
  baseline : ErrorsOnErrorsTreatment
  /-- the compared fit. -/
  modified : ErrorsOnErrorsTreatment
  /-- the PDF. -/
  pdf : HeraPdfKind
  /-- the scale Q² of the comparison, GeV². -/
  scaleGeV2 : Rat
  /-- the x region the broadening is stated for, in the paper's terms. -/
  xRegion : String
  /-- the relative broadening of the interval. -/
  broadening : ApproxPercentBound

/-- the reported median, over a set of fitted measurements, of the absolute
    relative change of the unshifted theory prediction (the cross section from
    the fitted PDFs without nuisance-parameter shifts) between two fits. -/
structure MedianPredictionChange where
  /-- the fit setup. -/
  setup : HeraPdfFitSetup
  /-- the reference fit. -/
  baseline : ErrorsOnErrorsTreatment
  /-- the compared fit. -/
  modified : ErrorsOnErrorsTreatment
  /-- the Q² bin of the measurements; `none` for all fitted measurements. -/
  qBin : Option QSquaredBin
  /-- the x bin of the measurements; `none` for all fitted measurements. -/
  xBin : Option BjorkenXBin
  /-- the number of measurements. -/
  measurements : Nat
  /-- the median absolute change, percent. -/
  medianAbsChangePercent : Rat

/-- where a fit's PDF central value lies relative to the reference fit's
    uncertainty band, as the paper words it. -/
inductive CentralValueVsBand where
  /-- generally within the reference band. -/
  | generallyWithin
  /-- generally within, but marginally outside in some regions. -/
  | marginallyOutsideInSomeRegions
  deriving DecidableEq, Repr

/-- the reported position of each PDF's central value of one fit relative to the
    uncertainty band of another, at a stated scale. -/
structure PdfCentralValueComparison where
  /-- the fit setup. -/
  setup : HeraPdfFitSetup
  /-- the reference fit. -/
  baseline : ErrorsOnErrorsTreatment
  /-- the compared fit. -/
  modified : ErrorsOnErrorsTreatment
  /-- the scale Q² of the comparison, GeV². -/
  scaleGeV2 : Rat
  /-- each PDF with its position. -/
  positions : List (HeraPdfKind × CentralValueVsBand)

/-- the Gaussian-baseline minimum χ² of the HERAPDF2.0, NNLO, RTOPT fit. -/
def Rfc091d3f725c2169 : Record PdfFitGoodness :=
  { value := { setup := .heraStandardNnloRtopt, treatment := .gaussian,
               kind := .rawMinimum, chi2 := 1363, ndof := 1131 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the final forward-selection fit of the
    HERAPDF2.0, NNLO, RTOPT setup. -/
def Rb9f06b12db5c18d3 : Record PdfFitGoodness :=
  { value := { setup := .heraStandardNnloRtopt, treatment := .forwardSelection,
               kind := .bartlettCorrected, chi2 := 1306, ndof := 1131 },
    intake := arXiv_2611_22891_intake }

/-- the Gaussian-baseline minimum χ² of the HERAPDF-BG, NNLO, RTOPT fit. -/
def R8a89ef10993f7af3 : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloRtopt, treatment := .gaussian,
               kind := .rawMinimum, chi2 := 1301, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the final forward-selection fit of the
    HERAPDF-BG, NNLO, RTOPT setup. -/
def R19115fcf6368d1d8 : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloRtopt, treatment := .forwardSelection,
               kind := .bartlettCorrected, chi2 := 1254, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the Gaussian-baseline minimum χ² of the HERAPDF-BG, NNLO+NLLx, FONLL-C fit. -/
def R99584abfedddb6be : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloNllxFonllC, treatment := .gaussian,
               kind := .rawMinimum, chi2 := 1283, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the final forward-selection fit of the
    HERAPDF-BG, NNLO+NLLx, FONLL-C setup. -/
def Rfbe06b402c74bb38 : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloNllxFonllC, treatment := .forwardSelection,
               kind := .bartlettCorrected, chi2 := 1247, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the informed fit of the HERAPDF2.0,
    NNLO, RTOPT setup. -/
def R964f772bab083ac5 : Record PdfFitGoodness :=
  { value := { setup := .heraStandardNnloRtopt, treatment := .informed,
               kind := .bartlettCorrected, chi2 := 1328, ndof := 1131 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the informed fit of the HERAPDF-BG,
    NNLO, RTOPT setup. -/
def Rc35208467fe1be7f : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloRtopt, treatment := .informed,
               kind := .bartlettCorrected, chi2 := 1276, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the Bartlett-corrected minimum χ² of the informed fit of the HERAPDF-BG,
    NNLO+NLLx, FONLL-C setup. -/
def R2296c4e7b49eab7a : Record PdfFitGoodness :=
  { value := { setup := .bonviniGiuliNnloNllxFonllC, treatment := .informed,
               kind := .bartlettCorrected, chi2 := 1267, ndof := 1127 },
    intake := arXiv_2611_22891_intake }

/-- the number of fitted parameters of the HERAPDF2.0 parametrisation. -/
def R7e0772e3eb64f26b : Record PdfParametrisationSize :=
  { value := { form := .heraStandardForm, fittedParameters := 14 },
    intake := arXiv_2611_22891_intake }

/-- the number of fitted parameters of the Bonvini–Giuli parametrisation. -/
def R181744bc7e9f6c09 : Record PdfParametrisationSize :=
  { value := { form := .bonviniGiuliForm, fittedParameters := 18 },
    intake := arXiv_2611_22891_intake }

/-- the binned change of χ²_data between the final seven-source forward-selection
    fit and the Gaussian baseline of the HERAPDF2.0, NNLO, RTOPT setup. -/
def Rb4b416822967d91b : Record DataChi2ChangeTable :=
  { value :=
      { setup := .heraStandardNnloRtopt,
        baseline := .gaussian,
        modified := .forwardSelection,
        cells :=
          [ ⟨.belowTen, .belowThousandth, -21.0, 108⟩,
            ⟨.belowTen, .thousandthToHundredth, -2.5, 17⟩,
            ⟨.belowTen, .hundredthToTenth, -1.6, 4⟩,
            ⟨.tenToThirty, .belowThousandth, -0.8, 109⟩,
            ⟨.tenToThirty, .thousandthToHundredth, -6.9, 56⟩,
            ⟨.tenToThirty, .hundredthToTenth, 1.4, 9⟩,
            ⟨.thirtyToHundred, .belowThousandth, -7.0, 27⟩,
            ⟨.thirtyToHundred, .thousandthToHundredth, -5.2, 128⟩,
            ⟨.thirtyToHundred, .hundredthToTenth, -2.2, 25⟩,
            ⟨.thirtyToHundred, .tenthAndAbove, 0.0, 2⟩,
            ⟨.hundredToThousand, .thousandthToHundredth, 1.5, 128⟩,
            ⟨.hundredToThousand, .hundredthToTenth, -2.6, 195⟩,
            ⟨.hundredToThousand, .tenthAndAbove, -5.3, 118⟩,
            ⟨.thousandAndAbove, .hundredthToTenth, -5.7, 79⟩,
            ⟨.thousandAndAbove, .tenthAndAbove, 0.0, 140⟩ ],
        rowTotals :=
          [ (.belowTen, -25.1), (.tenToThirty, -6.2), (.thirtyToHundred, -14.3),
            (.hundredToThousand, -6.4), (.thousandAndAbove, -5.7) ],
        columnTotals :=
          [ (.belowThousandth, -28.7), (.thousandthToHundredth, -13.1),
            (.hundredthToTenth, -10.7), (.tenthAndAbove, -5.2) ],
        total := -57.7 },
    intake := arXiv_2611_22891_intake }

/-- the broadening of the u_v confidence interval of the forward-selection fit
    relative to the Gaussian baseline, HERAPDF2.0, NNLO, RTOPT. -/
def Rf7c42a5e8772efa2 : Record PdfIntervalBroadening :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, pdf := .upValence, scaleGeV2 := 4,
               xRegion := "low x", broadening := .upToAbout 25 },
    intake := arXiv_2611_22891_intake }

/-- the broadening of the d_v confidence interval of the forward-selection fit
    relative to the Gaussian baseline, HERAPDF2.0, NNLO, RTOPT. -/
def R996fc31e7ce3019c : Record PdfIntervalBroadening :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, pdf := .downValence, scaleGeV2 := 4,
               xRegion := "low x", broadening := .upToAbout 15 },
    intake := arXiv_2611_22891_intake }

/-- the broadening of the gluon confidence interval of the forward-selection fit
    relative to the Gaussian baseline, HERAPDF2.0, NNLO, RTOPT. -/
def R4087ffb94140e66c : Record PdfIntervalBroadening :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, pdf := .gluon, scaleGeV2 := 4,
               xRegion := "most of the high-x region", broadening := .aboutRange 10 13 },
    intake := arXiv_2611_22891_intake }

/-- the median absolute change of the unshifted predictions over all fitted
    measurements, forward-selection fit versus Gaussian baseline,
    HERAPDF2.0, NNLO, RTOPT. -/
def R3ce8386159e31b4f : Record MedianPredictionChange :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, qBin := none, xBin := none,
               measurements := 1145, medianAbsChangePercent := 0.20 },
    intake := arXiv_2611_22891_intake }

/-- the median absolute change of the unshifted predictions over the
    measurements with Q² < 10 GeV² and x < 10⁻³, forward-selection fit versus
    Gaussian baseline, HERAPDF2.0, NNLO, RTOPT. -/
def R0013f9390f046794 : Record MedianPredictionChange :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, qBin := some .belowTen,
               xBin := some .belowThousandth,
               measurements := 108, medianAbsChangePercent := 0.19 },
    intake := arXiv_2611_22891_intake }

/-- the position of the forward-selection PDF central values relative to the
    Gaussian-baseline uncertainty bands, HERAPDF2.0, NNLO, RTOPT. -/
def R4152766bcd854d33 : Record PdfCentralValueComparison :=
  { value := { setup := .heraStandardNnloRtopt, baseline := .gaussian,
               modified := .forwardSelection, scaleGeV2 := 4,
               positions :=
                 [ (HeraPdfKind.upValence, CentralValueVsBand.marginallyOutsideInSomeRegions),
                   (HeraPdfKind.downValence, CentralValueVsBand.generallyWithin),
                   (HeraPdfKind.gluon, CentralValueVsBand.generallyWithin) ] },
    intake := arXiv_2611_22891_intake }

/-!
Claim 1: As a result, the usual quadratic nuisance parameter constraints in the
$χ^2$ are replaced with logarithmic ones.

No theorem: this is an analytic consequence of the Gamma Variance Model (the
profiled χ² of the paper's equations), not an observation; no record holds it,
and its statement needs real logarithms, which Lean core does not provide.
-/

/-- Claim 2: a robustness test estimates the largest errors-on-errors effects that could be present in our reproduction of the HERAPDF2.0 NNLO fit, reducing $χ^2/n_{\rm dof}$ from 1363/1131 to 1306/1131, with the main impact concentrated at low Bjorken $x$ and low squared momentum transfer, $Q^2$.

    The Gaussian baseline minimum is 1363 for 1131 degrees of freedom and the
    Bartlett-corrected minimum of the final forward-selection fit is 1306 for
    1131. The main impact is read as the paper's "largest contribution": in the
    binned χ²_data change, the bin Q² < 10 GeV², x < 10⁻³ has the most negative
    change of all bins, the Q² < 10 GeV² row the most negative row total, and the
    x < 10⁻³ column the most negative column total.
    not stated: largest: ε_s = 0.6 is chosen as large but plausible; the paper gives no test that the estimated effects are the largest possible.
    not stated: concentrated: the paper gives no share of the improvement above which it counts as concentrated. -/
theorem arXiv_2611_22891_claim_2 :
    Rfc091d3f725c2169.value.setup = HeraPdfFitSetup.heraStandardNnloRtopt ∧
    Rfc091d3f725c2169.value.treatment = ErrorsOnErrorsTreatment.gaussian ∧
    Rfc091d3f725c2169.value.chi2 = 1363 ∧ Rfc091d3f725c2169.value.ndof = 1131 ∧
    Rb9f06b12db5c18d3.value.setup = HeraPdfFitSetup.heraStandardNnloRtopt ∧
    Rb9f06b12db5c18d3.value.treatment = ErrorsOnErrorsTreatment.forwardSelection ∧
    Rb9f06b12db5c18d3.value.kind = MinimumChi2Kind.bartlettCorrected ∧
    Rb9f06b12db5c18d3.value.chi2 = 1306 ∧ Rb9f06b12db5c18d3.value.ndof = 1131 ∧
    Rb9f06b12db5c18d3.value.chi2 < Rfc091d3f725c2169.value.chi2 ∧
    Rb4b416822967d91b.value.setup = HeraPdfFitSetup.heraStandardNnloRtopt ∧
    Rb4b416822967d91b.value.baseline = ErrorsOnErrorsTreatment.gaussian ∧
    Rb4b416822967d91b.value.modified = ErrorsOnErrorsTreatment.forwardSelection ∧
    Rb4b416822967d91b.value.cellChange .belowTen .belowThousandth = some (-21.0 : Rat) ∧
    RatAtMostAllOf (-21.0 : Rat) (Rb4b416822967d91b.value.cells.map (fun c => c.change)) ∧
    Rb4b416822967d91b.value.rowTotal .belowTen = some (-25.1 : Rat) ∧
    RatAtMostAllOf (-25.1 : Rat) (Rb4b416822967d91b.value.rowTotals.map (fun p => p.2)) ∧
    Rb4b416822967d91b.value.columnTotal .belowThousandth = some (-28.7 : Rat) ∧
    RatAtMostAllOf (-28.7 : Rat) (Rb4b416822967d91b.value.columnTotals.map (fun p => p.2)) := by
  decide +kernel

/-- Claim 3: Comparable reductions are observed with a more flexible small-$x$ parametrisation, both at fixed NNLO and with NNLO+NLL$_x$ resummation.

    The Bonvini–Giuli parametrisation has more fitted parameters than the
    HERAPDF2.0 one; with it, the final forward-selection Bartlett-corrected
    minimum is below the Gaussian minimum at the same degrees of freedom both in
    the fixed-order NNLO RTOPT setup and in the NNLO+NLLx FONLL-C setup.
    not stated: Comparable: the paper gives no criterion for when two χ² reductions (here 57, 47 and 36 units) count as comparable. -/
theorem arXiv_2611_22891_claim_3 :
    R7e0772e3eb64f26b.value.form = HeraPdfParametrisation.heraStandardForm ∧
    R181744bc7e9f6c09.value.form = HeraPdfParametrisation.bonviniGiuliForm ∧
    R7e0772e3eb64f26b.value.fittedParameters < R181744bc7e9f6c09.value.fittedParameters ∧
    HeraPdfFitSetup.heraStandardNnloRtopt.parametrisation = HeraPdfParametrisation.heraStandardForm ∧
    HeraPdfFitSetup.bonviniGiuliNnloRtopt.parametrisation = HeraPdfParametrisation.bonviniGiuliForm ∧
    HeraPdfFitSetup.bonviniGiuliNnloNllxFonllC.parametrisation = HeraPdfParametrisation.bonviniGiuliForm ∧
    HeraPdfFitSetup.bonviniGiuliNnloRtopt.hasSmallXResummation = false ∧
    HeraPdfFitSetup.bonviniGiuliNnloNllxFonllC.hasSmallXResummation = true ∧
    R8a89ef10993f7af3.value.setup = HeraPdfFitSetup.bonviniGiuliNnloRtopt ∧
    R19115fcf6368d1d8.value.treatment = ErrorsOnErrorsTreatment.forwardSelection ∧
    R19115fcf6368d1d8.value.kind = MinimumChi2Kind.bartlettCorrected ∧
    FitChi2LoweredFromGaussian R8a89ef10993f7af3.value R19115fcf6368d1d8.value ∧
    R99584abfedddb6be.value.setup = HeraPdfFitSetup.bonviniGiuliNnloNllxFonllC ∧
    Rfbe06b402c74bb38.value.treatment = ErrorsOnErrorsTreatment.forwardSelection ∧
    Rfbe06b402c74bb38.value.kind = MinimumChi2Kind.bartlettCorrected ∧
    FitChi2LoweredFromGaussian R99584abfedddb6be.value Rfbe06b402c74bb38.value := by
  decide +kernel

/-- Claim 4: Taken together, the results indicate that errors-on-errors can account for a substantial part of the apparent data-theory tension in the combined HERA dataset, improving the inferred compatibility and widening the fitted PDF uncertainties without appreciably displacing the PDFs or cross-section predictions themselves.

    In all three setups, both the forward-selection and the informed
    Bartlett-corrected minima are below the Gaussian minimum at the same degrees
    of freedom; in the HERAPDF2.0, NNLO, RTOPT forward-selection fit the u_v, d_v
    and gluon confidence intervals broaden; the recorded displacements are a
    median prediction change of 0.20 % over all fitted measurements and 0.19 % in
    the lowest Q², x bin, and PDF central values generally within the baseline
    bands, u_v marginally outside in some regions.
    not stated: substantial: the paper gives no share of the χ² excess above which the part accounted for counts as substantial.
    not stated: appreciably: the paper gives no threshold on PDF or prediction shifts below which a displacement is not appreciable. -/
theorem arXiv_2611_22891_claim_4 :
    FitChi2LoweredFromGaussian Rfc091d3f725c2169.value Rb9f06b12db5c18d3.value ∧
    FitChi2LoweredFromGaussian Rfc091d3f725c2169.value R964f772bab083ac5.value ∧
    FitChi2LoweredFromGaussian R8a89ef10993f7af3.value R19115fcf6368d1d8.value ∧
    FitChi2LoweredFromGaussian R8a89ef10993f7af3.value Rc35208467fe1be7f.value ∧
    FitChi2LoweredFromGaussian R99584abfedddb6be.value Rfbe06b402c74bb38.value ∧
    FitChi2LoweredFromGaussian R99584abfedddb6be.value R2296c4e7b49eab7a.value ∧
    Rf7c42a5e8772efa2.value.pdf = HeraPdfKind.upValence ∧
    Rf7c42a5e8772efa2.value.modified = ErrorsOnErrorsTreatment.forwardSelection ∧
    Rf7c42a5e8772efa2.value.broadening.isIncrease = true ∧
    R996fc31e7ce3019c.value.pdf = HeraPdfKind.downValence ∧
    R996fc31e7ce3019c.value.modified = ErrorsOnErrorsTreatment.forwardSelection ∧
    R996fc31e7ce3019c.value.broadening.isIncrease = true ∧
    R4087ffb94140e66c.value.pdf = HeraPdfKind.gluon ∧
    R4087ffb94140e66c.value.modified = ErrorsOnErrorsTreatment.forwardSelection ∧
    R4087ffb94140e66c.value.broadening.isIncrease = true ∧
    R3ce8386159e31b4f.value.qBin = none ∧
    R3ce8386159e31b4f.value.medianAbsChangePercent = (0.20 : Rat) ∧
    R0013f9390f046794.value.qBin = some QSquaredBin.belowTen ∧
    R0013f9390f046794.value.xBin = some BjorkenXBin.belowThousandth ∧
    R0013f9390f046794.value.medianAbsChangePercent = (0.19 : Rat) ∧
    R4152766bcd854d33.value.positions =
      [ (HeraPdfKind.upValence, CentralValueVsBand.marginallyOutsideInSomeRegions),
        (HeraPdfKind.downValence, CentralValueVsBand.generallyWithin),
        (HeraPdfKind.gluon, CentralValueVsBand.generallyWithin) ] := by
  decide +kernel

end Organum
