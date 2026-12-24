import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_19266_intake : Intake :=
  { source := "sha256:aec66c213d145710de6dd392ccfc987a36a3eb6ab1afd862605f55474938f58d", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- How a number is qualified where a text states it. The tolerance of an
    approximate statement is not part of the value: the text gives none. -/
inductive StatedQualifier where
  /-- stated with no qualifier. -/
  | exact
  /-- stated with "~" (approximately); no tolerance given. -/
  | approx
  /-- stated with "≳" (greater than or approximately equal to); no tolerance given. -/
  | approxAtLeast
  deriving Repr, DecidableEq

/-- A number as a text states it: its value and its qualifier. -/
structure StatedQuantity where
  /-- the number as written. -/
  value : Rat
  /-- how the text qualifies it. -/
  qualifier : StatedQualifier

/-- The bins of stellar-to-object size ratio R_s/R_p used to evaluate the
    transit-shape anomaly classifier (smallest ratio = largest object). -/
inductive RadiusRatioBin where
  /-- R_s/R_p in (2,5): the largest objects. -/
  | ratioTwoToFive
  /-- R_s/R_p in (5,10). -/
  | ratioFiveToTen
  /-- R_s/R_p in (10,15). -/
  | ratioTenToFifteen
  /-- R_s/R_p in (15,20). -/
  | ratioFifteenToTwenty
  /-- R_s/R_p in (20,30): the smallest objects. -/
  | ratioTwentyToThirty
  deriving Repr, DecidableEq

/-- Which size-ratio bins a reported metric covers. -/
inductive RadiusRatioScope where
  /-- every size-ratio bin. -/
  | allBins
  /-- one size-ratio bin. -/
  | bin (b : RadiusRatioBin)
  deriving Repr, DecidableEq

/-- The signal-to-noise condition under which a value is reported. -/
inductive SNRCondition where
  /-- SNR at least the given value. -/
  | atLeast (n : Nat)
  /-- SNR equal to the given value. -/
  | equals (n : Nat)
  deriving Repr, DecidableEq

/-- whether every SNR allowed by the condition is at least `n`. -/
def SNRCondition.impliesAtLeast : SNRCondition → Nat → Bool
  | .atLeast m, n => decide (n ≤ m)
  | .equals m, n => decide (n ≤ m)

/-- The two standard binary-classification metrics. -/
inductive BinaryClassificationMetric where
  /-- TP / (TP + FP). -/
  | precision
  /-- TP / (TP + FN). -/
  | recall
  deriving Repr, DecidableEq

/-- A classifier metric in percent, reported for some size-ratio bins under an
    SNR condition, with the dataset and labelling it was computed on. -/
structure BinnedClassifierMetric where
  /-- which metric. -/
  metric : BinaryClassificationMetric
  /-- which size-ratio bins. -/
  scope : RadiusRatioScope
  /-- the SNR condition. -/
  snr : SNRCondition
  /-- the value in percent, as stated. -/
  percent : StatedQuantity
  /-- the data the metric was computed on. -/
  dataset : String
  /-- how true and predicted labels were made. -/
  labelling : String
  /-- where the value comes from. -/
  source : String

/-- Class assigned to a reconstructed transit shape by a circularity classifier. -/
inductive TransitShapeClass where
  /-- consistent with a circular disk. -/
  | circular
  /-- non-circular, an anomaly candidate. -/
  | anomalous
  deriving Repr, DecidableEq

/-- A text's verbal description of how circular reconstructed shapes are,
    made without a quantitative test. -/
inductive ReportedCircularity where
  /-- described as circular or near-circular. -/
  | circular
  /-- described as not perfectly (imperfectly) circular. -/
  | notPerfectlyCircular
  /-- described as clearly non-circular. -/
  | nonCircular
  deriving Repr, DecidableEq

/-- The impact-parameter condition of the transits a statement is about. -/
inductive ImpactParameterCondition where
  /-- zero impact parameter. -/
  | zero
  /-- non-zero impact parameter. -/
  | nonZero
  /-- not stated. -/
  | notStated
  deriving Repr, DecidableEq

/-- A text's description of the circularity of reconstructed opacity maps. -/
structure ReportedShapeJudgement where
  /-- what the maps are of. -/
  subject : String
  /-- the input light curves. -/
  input : String
  /-- the impact-parameter condition. -/
  impact : ImpactParameterCondition
  /-- the description, as a category. -/
  judgement : ReportedCircularity
  /-- the paper's own words. -/
  wording : String
  /-- how the description was obtained. -/
  how : String
  /-- where it comes from. -/
  source : String

/-- A reported standardized distance δ_C of a target from the classifier's
    decision boundary in the C₁–C₂ plane. -/
structure BoundaryDistanceReport where
  /-- the target. -/
  subject : String
  /-- δ_C, as stated. -/
  delta : StatedQuantity
  /-- the conditions of the computation. -/
  conditions : String
  /-- where it comes from. -/
  source : String

/-- The class a classifier assigned to one target. -/
structure ClassificationOutcome where
  /-- the target. -/
  subject : String
  /-- the assigned class. -/
  outcome : TransitShapeClass
  /-- the conditions of the classification. -/
  conditions : String
  /-- where it comes from. -/
  source : String

/-- One target's assigned class and its stated boundary distance δ_C. -/
structure TargetBoundaryResult where
  /-- the assigned class. -/
  outcome : TransitShapeClass
  /-- δ_C, as stated. -/
  delta : StatedQuantity

/-- Classes and boundary distances reported for a sample of targets. -/
structure SampleBoundaryResults where
  /-- the sample. -/
  sample : String
  /-- one entry per target, names not given in the passage. -/
  results : List TargetBoundaryResult
  /-- the conditions of the classification. -/
  conditions : String
  /-- where it comes from. -/
  source : String

/-- The selection properties stated for a sample of observed targets. -/
structure TargetSelection where
  /-- the sample. -/
  sample : String
  /-- the SNR, as stated. -/
  snr : StatedQuantity
  /-- the size ratio R_s/R_p, as stated. -/
  sizeRatio : StatedQuantity
  /-- how the targets and the values were obtained. -/
  how : String
  /-- where it comes from. -/
  source : String

/-- The paper's criterion: δ_C > 1 indicates a confident classification. -/
abbrev confidentByBoundaryDistance (d : Rat) : Prop := d > 1

/-- The paper's criterion: δ_C < 1 indicates an ambiguous classification, a
    target too close to the decision boundary. -/
abbrev ambiguousByBoundaryDistance (d : Rat) : Prop := d < 1

/-- the main synthetic test dataset of the paper. -/
private def mainTestDataset : String :=
  "the paper's main synthetic test dataset: equal numbers of circular and irregular shapes, a few irregular shapes drawn manually and the rest Bezier-generated; light curves simulated with the size ratio sampled uniformly within each bin and limb-darkening coefficients from the training distributions, then Gaussian noise added at the stated SNR"

/-- how labels were made for the classifier metrics. -/
private def metricLabelling : String :=
  "a shape is anomalous (positive) when both circularity statistics pass fixed per-bin thresholds calibrated on circles at a single SNR; true labels from the binary input maps, predicted labels from the network's predicted maps; one trained network, sample variance and training stochasticity not accounted for"

/-- Precision of the anomaly classifier for all size-ratio bins with SNR ≥ 200. -/
def R3d3d203ef0568111 : Record BinnedClassifierMetric :=
  { value := { metric := .precision, scope := .allBins, snr := .atLeast 200,
               percent := { value := 97, qualifier := .approxAtLeast },
               dataset := mainTestDataset, labelling := metricLabelling,
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- Recall of the anomaly classifier for the largest objects at SNR = 500. -/
def R25696c9b3facc4f6 : Record BinnedClassifierMetric :=
  { value := { metric := .recall, scope := .bin .ratioTwoToFive, snr := .equals 500,
               percent := { value := 88, qualifier := .approx },
               dataset := mainTestDataset, labelling := metricLabelling,
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- Recall of the anomaly classifier for the smallest objects at SNR = 500. -/
def Red74f28096b3fde0 : Record BinnedClassifierMetric :=
  { value := { metric := .recall, scope := .bin .ratioTwentyToThirty, snr := .equals 500,
               percent := { value := 60, qualifier := .approx },
               dataset := mainTestDataset, labelling := metricLabelling,
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- Recall of the anomaly classifier for the smallest objects with SNR ≥ 200. -/
def Rfb9a3729fd134d56 : Record BinnedClassifierMetric :=
  { value := { metric := .recall, scope := .bin .ratioTwentyToThirty, snr := .atLeast 200,
               percent := { value := 44, qualifier := .approx },
               dataset := mainTestDataset, labelling := metricLabelling,
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- The paper's description of the predicted maps for analytic zero-impact-parameter transits. -/
def Re0b114b15ed11ab8 : Record ReportedShapeJudgement :=
  { value := { subject := "predicted opacity maps for analytic planet transit light curves",
               input := "analytic planet light curves generated with BATMAN, preprocessed as the training data, Gaussian noise added",
               impact := .zero, judgement := .circular,
               wording := "the predicted maps are very circular",
               how := "the authors' description of the predicted maps; no quantitative test stated for this set",
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- Boundary distance δ_C of the beta Pictoris exocomet. -/
def Rbe82e3fa9eddadc7 : Record BoundaryDistanceReport :=
  { value := { subject := "exocomet transiting beta Pictoris",
               delta := { value := 16, qualifier := .approx },
               conditions := "input is the best-fitting model light curve of Zieba et al. (cited), taken from their figure, extrapolated to unit flux and scaled as the synthetic data, with Gaussian noise added; size ratio unknown, so the thresholds are approximate and assumed similar to those used for the Kepler targets",
               source := "model light curve from a cited work; distance computed in this paper" },
    intake := arXiv_2612_19266_intake }

/-- Class assigned to the beta Pictoris exocomet. -/
def R47ef67e288a92a54 : Record ClassificationOutcome :=
  { value := { subject := "exocomet transiting beta Pictoris",
               outcome := .anomalous,
               conditions := "model light curve of Zieba et al. (cited) passed through the trained network and the circle-fitting classifier",
               source := "model light curve from a cited work; classification in this paper" },
    intake := arXiv_2612_19266_intake }

/-- Classes and boundary distances δ_C of the three Kepler planets. -/
def Rb6ae1f2345637db5 : Record SampleBoundaryResults :=
  { value := { sample := "three confirmed Kepler planets from the NASA Exoplanet Archive",
               results := [ { outcome := .circular, delta := { value := 0.63, qualifier := .approx } },
                            { outcome := .anomalous, delta := { value := 0.28, qualifier := .approx } },
                            { outcome := .anomalous, delta := { value := 0.12, qualifier := .approx } } ],
               conditions := "Kepler long-cadence PDCSAP light curves of the final data release, phase-folded with archive periods and mid-transit times, binned, Savitzky-Golay smoothed and preprocessed as the training data without added noise; thresholds of the size-ratio bin from five to ten; differences standardized by the RMS dispersion of the whole test dataset",
               source := "Kepler data from MAST; classification in this paper" },
    intake := arXiv_2612_19266_intake }

/-- The paper's description of the predicted maps of the three Kepler planets. -/
def Rf95ba3f788287368 : Record ReportedShapeJudgement :=
  { value := { subject := "predicted opacity maps of the three Kepler planets",
               input := "phase-folded Kepler light curves",
               impact := .nonZero, judgement := .notPerfectlyCircular,
               wording := "imperfectly circular prediction maps",
               how := "the authors' description of the predicted maps; no quantitative test stated for this description",
               source := "this paper" },
    intake := arXiv_2612_19266_intake }

/-- Selection SNR and size ratio of the three Kepler planets. -/
def R9ee041f3782a22ce : Record TargetSelection :=
  { value := { sample := "three confirmed Kepler planets",
               snr := { value := 300, qualifier := .approx },
               sizeRatio := { value := 10, qualifier := .approx },
               how := "selected visually, with well-sampled phase-folded light curves; the passage gives the values as provided in the KOI cumulative table of the NASA Exoplanet Archive, while the paper also says SNR was calculated from archive transit depths and the mean flux uncertainty of the phase-folded light curve",
               source := "NASA Exoplanet Archive (cited) and this paper" },
    intake := arXiv_2612_19266_intake }

/-- Claim 1: On independently generated in-distribution test data with $\mathrm{SNR}\geq200$, the classifier reaches precision $\gtrsim 97\%$ in all size bins, with recall decreasing from $\sim80\%$ for the largest to $\sim45\%$ for the smallest objects.
    Proved over the text's numbers: precision is reported ≳97% for all bins with
    SNR ≥ 200; at an SNR ≥ 200 (SNR = 500) recall for the largest-object bin exceeds
    that for the smallest; the smallest-object recall with SNR ≥ 200 is reported ~44%,
    below the largest-object value. The ~80% largest-object recall is not printed in
    the text: the per-bin recall at SNR = 200 is given only in a figure. -/
theorem arXiv_2612_19266_claim_1 :
    R3d3d203ef0568111.value.metric = .precision ∧
    R3d3d203ef0568111.value.scope = .allBins ∧
    R3d3d203ef0568111.value.snr = .atLeast 200 ∧
    R3d3d203ef0568111.value.percent.qualifier = .approxAtLeast ∧
    R3d3d203ef0568111.value.percent.value = 97 ∧
    R25696c9b3facc4f6.value.metric = .recall ∧
    Red74f28096b3fde0.value.metric = .recall ∧
    R25696c9b3facc4f6.value.scope = .bin .ratioTwoToFive ∧
    Red74f28096b3fde0.value.scope = .bin .ratioTwentyToThirty ∧
    R25696c9b3facc4f6.value.snr = Red74f28096b3fde0.value.snr ∧
    R25696c9b3facc4f6.value.snr.impliesAtLeast 200 = true ∧
    Red74f28096b3fde0.value.percent.value < R25696c9b3facc4f6.value.percent.value ∧
    Rfb9a3729fd134d56.value.metric = .recall ∧
    Rfb9a3729fd134d56.value.scope = .bin .ratioTwentyToThirty ∧
    Rfb9a3729fd134d56.value.snr = .atLeast 200 ∧
    Rfb9a3729fd134d56.value.percent.value < R25696c9b3facc4f6.value.percent.value := by
  decide +kernel

/-- Claim 2: The model recovers near-circular shapes for analytic transit light curves with zero impact parameter
    Proved over the paper's description of the predicted maps for zero-impact-parameter
    analytic (BATMAN) light curves.
    not stated: near-circular: the paper's circle classification test is reported only for b_t < 0.4 in one size bin; for the zero-impact-parameter maps alone it gives a description ("very circular") without a test. -/
theorem arXiv_2612_19266_claim_2 :
    Re0b114b15ed11ab8.value.impact = .zero ∧
    Re0b114b15ed11ab8.value.judgement = .circular := by
  decide +kernel

/-- Claim 3: confidently classifies the model light curve of the $β~$Pictoris exocomet as non-circular
    The exocomet is classified anomalous and its boundary distance meets the paper's
    criterion δ_C > 1 for a confident classification. -/
theorem arXiv_2612_19266_claim_3 :
    R47ef67e288a92a54.value.outcome = .anomalous ∧
    confidentByBoundaryDistance Rbe82e3fa9eddadc7.value.delta.value := by
  decide +kernel

/-- Claim 4: For three $\textit{Kepler}$ planets with $\mathrm{SNR}\sim300$, the reconstructions deviate mildly from circularity but lie close to the decision boundary
    Proved: the sample's SNR is stated ~300; the three targets' maps are described as
    imperfectly circular; every δ_C meets the paper's criterion δ_C < 1 (ambiguous, too
    close to the decision boundary).
    not stated: mildly: the paper gives no measure of how far a reconstruction deviates from circularity, only the boundary distance and a verbal description. -/
theorem arXiv_2612_19266_claim_4 :
    R9ee041f3782a22ce.value.snr.value = 300 ∧
    R9ee041f3782a22ce.value.snr.qualifier = .approx ∧
    Rb6ae1f2345637db5.value.results.length = 3 ∧
    Rf95ba3f788287368.value.judgement = .notPerfectlyCircular ∧
    (∀ t ∈ Rb6ae1f2345637db5.value.results, ambiguousByBoundaryDistance t.delta.value) := by
  decide +kernel

end Organum
