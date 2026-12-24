import Organum.Core
import Organum.arXiv_2612_25786

namespace Organum

/-- how this file came in. -/
def arXiv_2611_07819_intake : Intake :=
  { source := "sha256:ebd78385f8d1f1899d8be9fbc09172c243fe99c3a42e599066856bb689058204", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- The reference a luminosity block's histogram shapes are compared with in a
    shape-compatibility statistic. -/
inductive ShapeReference where
  /-- the median of the block's own run (within-run comparison) -/
  | ownRunMedian
  /-- the median of the medians of all other runs (across-run comparison) -/
  | otherRunsMedianOfMedians
  deriving DecidableEq, Repr

/-- The median, over a set of luminosity blocks, of a goodness-of-fit statistic
    of their histogram shapes against a stated reference. It differs from the
    library's `ComparisonPercentStatistic` in that it is the median of a
    shape-compatibility statistic (e.g. chi-squared per degree of freedom), not
    a percent summary of model–experiment agreement. -/
structure ShapeCompatibilityMedian where
  /-- the reference the shapes are compared with -/
  reference : ShapeReference
  /-- the statistic whose median is taken -/
  statistic : String
  /-- the median as stated -/
  median : Rat
  /-- the blocks the median is over and how they were selected -/
  sample : String
  /-- how the statistic was computed -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- The false-positive rate a monitoring protocol calibrates every detector to. -/
structure TargetFalsePositiveRate where
  /-- the target rate, in percent -/
  percent : Rat
  /-- how the alarm threshold is set to meet it -/
  method : String

/-- A range, as stated, of one performance metric over a named group of
    detectors, in percent. Differs from `ValueRangeEV` in the library by being
    in percent and about a group of detectors, not a set of computed energies. -/
structure DetectorGroupRange where
  /-- the group of detectors -/
  group : String
  /-- the metric whose range is stated -/
  metric : String
  /-- the low end of the stated range, in percent -/
  lowPercent : Rat
  /-- the high end of the stated range, in percent -/
  highPercent : Rat
  /-- the test sample and conditions -/
  sample : String
  /-- where the range comes from -/
  provenance : String

/-- A data-quality detector of luminosity blocks evaluated on the benchmark. -/
inductive DQDetector where
  /-- learned detector with temporal context (CTX): a gradient-boosted tree
      classifier on position-invariant features of within-run pulls, trained on
      synthetic defects derived from the injected catalogue, calibrated by
      split-conformal prediction on earlier runs -/
  | learnedContext
  /-- the same learned detector with half its synthetic defects drawn from the
      pattern-agnostic generic detector-failure prior (CTX+g) -/
  | learnedContextGenericPrior
  /-- the within-run scan: matched filters on the within-run pulls -/
  | withinRunScan
  /-- KNOWN(real): a single-histogram test that knows the true defect pattern,
      applied as a matched filter to the real residuals of the most affected
      histogram -/
  | knownPatternReal
  deriving DecidableEq, Repr

/-- Which injected defect types a detector's training included, relative to the
    types it is evaluated on. -/
inductive TrainingCoverage where
  /-- every type of the defect catalogue was in training -/
  | catalogueInTraining
  /-- for the blocks of each type, a model trained without that type -/
  | typeLeftOut
  /-- the detector is not trained on defects (fixed filters or known-pattern tests) -/
  | notTrainedOnDefects
  deriving DecidableEq, Repr

/-- How the alarm threshold of an efficiency is set. -/
inductive ThresholdCalibration where
  /-- split-conformal threshold from clean reference blocks of earlier runs; the
      false-positive rate on clean test blocks is then measured, not fixed -/
  | conformal
  /-- threshold at the quantile of the clean test blocks that gives exactly the
      target false-positive rate on them ("test FPR") -/
  | testQuantile
  deriving DecidableEq, Repr

/-- A detection efficiency (true-positive rate) of a data-quality detector on
    luminosity blocks with injected defects, with how its threshold was set and,
    for conformal thresholds, the measured false-positive rate when stated.
    Differs from a generic rate by fixing the operating point it holds at. -/
structure DetectionEfficiency where
  /-- the detector -/
  detector : DQDetector
  /-- which defect types its training included -/
  coverage : TrainingCoverage
  /-- how the threshold was set -/
  calibration : ThresholdCalibration
  /-- low end of the measured conformal false-positive rate, percent, if stated -/
  conformalFPRLowPercent : Option Rat
  /-- high end of the measured conformal false-positive rate, percent, if stated -/
  conformalFPRHighPercent : Option Rat
  /-- the efficiency as stated, in percent -/
  efficiencyPercent : Rat
  /-- the test sample and evaluation conditions -/
  sample : String
  /-- how many trained models (seeds) the value rests on -/
  seeds : String
  /-- where the value comes from -/
  provenance : String

/-- Median within-run shape compatibility of clean blocks. -/
def R11399f493865238b : Record ShapeCompatibilityMedian :=
  { value :=
      { reference := .ownRunMedian
        statistic := "chi-squared per degree of freedom of the histogram shapes, averaged over the one-dimensional histograms and the eta-phi maps"
        median := (1.11 : Rat)
        sample := "clean certified luminosity blocks at the highest statistics level; blocks with too few events and the run emptied by the event cleaning are excluded"
        method := "each block compared with the median of its own run"
        provenance := "this paper, ATLAS Open Data proton-proton collisions" },
    intake := arXiv_2611_07819_intake }

/-- Median across-run shape compatibility of clean blocks. -/
def Rec9fe5db2581644a : Record ShapeCompatibilityMedian :=
  { value :=
      { reference := .otherRunsMedianOfMedians
        statistic := "chi-squared per degree of freedom of the histogram shapes, averaged over the one-dimensional histograms and the eta-phi maps"
        median := (5.90 : Rat)
        sample := "clean certified luminosity blocks at the highest statistics level; blocks with too few events and the run emptied by the event cleaning are excluded"
        method := "each block compared with the median of the medians of all other runs"
        provenance := "this paper, ATLAS Open Data proton-proton collisions" },
    intake := arXiv_2611_07819_intake }

/-- The target false-positive rate of the evaluation protocol. -/
def R03e3b6e8c4977d60 : Record TargetFalsePositiveRate :=
  { value :=
      { percent := (1 : Rat)
        method := "split-conformal quantile of the scores of clean reference blocks, set separately in every fold" },
    intake := arXiv_2611_07819_intake }

/-- Conformal false-positive rates of the explicit across-run references. -/
def Rc3796523ca5049a1 : Record DetectorGroupRange :=
  { value :=
      { group := "explicit references built across runs: static, mu-binned and mu-polynomial references"
        metric := "conformal false-positive rate on clean test blocks"
        lowPercent := (9 : Rat)
        highPercent := (19 : Rat)
        sample := "rolling split, highest statistics level, clean certified test blocks"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Efficiency of the learned detector with temporal context, catalogue in training. -/
def R1e079c8fd33ad553 : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContext
        coverage := .catalogueInTraining
        calibration := .conformal
        conformalFPRLowPercent := some (1.0 : Rat)
        conformalFPRHighPercent := some (1.0 : Rat)
        efficiencyPercent := (43 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks"
        seeds := "average of three models with different random seeds"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Efficiency of the within-run scan, rounded to the percent. -/
def R91e055382885f884 : Record DetectionEfficiency :=
  { value :=
      { detector := .withinRunScan
        coverage := .notTrainedOnDefects
        calibration := .conformal
        conformalFPRLowPercent := some (0.9 : Rat)
        conformalFPRHighPercent := some (1.0 : Rat)
        efficiencyPercent := (25 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks; the false-positive range is stated jointly for the within-run reference and the scan"
        seeds := "not applicable, no trained model"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Efficiency of the known-pattern single-histogram test on real residuals. -/
def R44187c3324e9a62a : Record DetectionEfficiency :=
  { value :=
      { detector := .knownPatternReal
        coverage := .notTrainedOnDefects
        calibration := .testQuantile
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (63 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks, most affected histogram"
        seeds := "not applicable, no trained model"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Conformal efficiency of the catalogue-trained learned detector on unseen types. -/
def R80643d899a0c68bd : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContext
        coverage := .typeLeftOut
        calibration := .conformal
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (17.4 : Rat)
        sample := "rolling split, highest statistics level, injected test blocks of each type scored by a model trained without that type"
        seeds := "not stated"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Test-FPR efficiency of the catalogue-trained learned detector on unseen types. -/
def Rf2ac6bb8017088a4 : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContext
        coverage := .typeLeftOut
        calibration := .testQuantile
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (17.9 : Rat)
        sample := "rolling split, highest statistics level, injected test blocks of each type scored by a model trained without that type"
        seeds := "one seed"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Efficiency of the within-run scan, to one decimal. -/
def R33afceb2bd50d21d : Record DetectionEfficiency :=
  { value :=
      { detector := .withinRunScan
        coverage := .notTrainedOnDefects
        calibration := .conformal
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (24.5 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks; the scan is untrained, so its efficiency is the same whether a type is seen or unseen"
        seeds := "not applicable, no trained model"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Test-FPR efficiency of the generic-prior learned detector on unseen types. -/
def R0c0ef6797d49993f : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContextGenericPrior
        coverage := .typeLeftOut
        calibration := .testQuantile
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (33.8 : Rat)
        sample := "rolling split, highest statistics level, injected test blocks of each type scored by a model trained without that type"
        seeds := "one seed"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Test-FPR efficiency of the generic-prior learned detector on known types. -/
def R2c35dbe94645064a : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContextGenericPrior
        coverage := .catalogueInTraining
        calibration := .testQuantile
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (40.3 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks, every type in training"
        seeds := "one seed"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Test-FPR efficiency of the catalogue-trained learned detector on known types. -/
def Rf2c5b0ecd45076dd : Record DetectionEfficiency :=
  { value :=
      { detector := .learnedContext
        coverage := .catalogueInTraining
        calibration := .testQuantile
        conformalFPRLowPercent := none
        conformalFPRHighPercent := none
        efficiencyPercent := (43.2 : Rat)
        sample := "rolling split, highest statistics level, injected certified test blocks, every type in training"
        seeds := "one seed"
        provenance := "this paper" },
    intake := arXiv_2611_07819_intake }

/-- Claim 1: Histogram shapes differ far more between runs than within a run (median $χ^2/n_\mathrm{dof}$ of 5.9 against 1.1)
    Stated over the two medians: the across-run median (5.90) rounds to 5.9,
    the within-run median (1.11) rounds to 1.1, and the across-run one is larger.
    not stated: far: the paper gives no threshold on the ratio or difference of the two medians beyond calling it several times larger. -/
theorem arXiv_2611_07819_claim_1 :
    R11399f493865238b.value.reference = .ownRunMedian ∧
    Rec9fe5db2581644a.value.reference = .otherRunsMedianOfMedians ∧
    RoundsTo Rec9fe5db2581644a.value.median (5.9 : Rat) (0.05 : Rat) ∧
    RoundsTo R11399f493865238b.value.median (1.1 : Rat) (0.05 : Rat) ∧
    R11399f493865238b.value.median < Rec9fe5db2581644a.value.median := by
  unfold RoundsTo; decide +kernel

/-- Claim 2: so references and autoencoders built across runs fail, and all competitive detectors use residuals with respect to a robust reference of each run
    The part the paper gives a test for: the explicit references built across
    runs fail by not reaching the target false-positive rate, the lowest of
    their conformal false-positive rates exceeding the protocol's target.
    not stated: fail: for the autoencoders, which keep the false-positive rate, the paper gives no efficiency threshold below which a detector counts as failing.
    not stated: competitive: the paper gives no criterion for which detectors count as competitive. -/
theorem arXiv_2611_07819_claim_2 :
    R03e3b6e8c4977d60.value.percent < Rc3796523ca5049a1.value.lowPercent := by
  decide +kernel

/-- Claim 3: A gradient-boosted classifier on position-invariant features of these residuals, trained on synthetic defects and calibrated by split-conformal prediction, detects 43\% of the luminosity blocks with injected defects at a false-positive rate of 1.0\%, against 25\% for a matched-filter scan and 63\% for a single-histogram test that knows the defect pattern
    The learned detector with temporal context reaches 43% at a measured
    conformal false-positive rate of 1.0%, the within-run scan 25%, and the
    known-pattern single-histogram test on real residuals 63%. -/
theorem arXiv_2611_07819_claim_3 :
    R1e079c8fd33ad553.value.detector = .learnedContext ∧
    R1e079c8fd33ad553.value.calibration = .conformal ∧
    R1e079c8fd33ad553.value.efficiencyPercent = (43 : Rat) ∧
    R1e079c8fd33ad553.value.conformalFPRLowPercent = some (1.0 : Rat) ∧
    R1e079c8fd33ad553.value.conformalFPRHighPercent = some (1.0 : Rat) ∧
    R91e055382885f884.value.detector = .withinRunScan ∧
    R91e055382885f884.value.efficiencyPercent = (25 : Rat) ∧
    R44187c3324e9a62a.value.detector = .knownPatternReal ∧
    R44187c3324e9a62a.value.efficiencyPercent = (63 : Rat) := by
  decide +kernel

/-- Claim 4: For defect types excluded from its training, its efficiency falls to 18\%
    Read at the test-FPR operating point, the reading under which 18% is the
    rounding (the conformal value, 17.4%, rounds to 17%): the unseen-type
    efficiency 17.9% rounds to 18% and is below the same detector's efficiency
    on known types at the same operating point. -/
theorem arXiv_2611_07819_claim_4 :
    Rf2ac6bb8017088a4.value.detector = .learnedContext ∧
    Rf2ac6bb8017088a4.value.coverage = .typeLeftOut ∧
    Rf2ac6bb8017088a4.value.calibration = .testQuantile ∧
    RoundsTo Rf2ac6bb8017088a4.value.efficiencyPercent (18 : Rat) (0.5 : Rat) ∧
    Rf2c5b0ecd45076dd.value.detector = .learnedContext ∧
    Rf2c5b0ecd45076dd.value.coverage = .catalogueInTraining ∧
    Rf2c5b0ecd45076dd.value.calibration = .testQuantile ∧
    Rf2ac6bb8017088a4.value.efficiencyPercent < Rf2c5b0ecd45076dd.value.efficiencyPercent := by
  unfold RoundsTo; decide +kernel

/-- Claim 5: adding pattern-agnostic synthetic detector failures to the training raises it to 34\%, above the scan, at a cost of three percentage points on the known types
    With the generic prior, the unseen-type efficiency (33.8%) rounds to 34% and
    exceeds the catalogue-only unseen-type efficiency (17.9%) and the scan's
    stated efficiency (24.5%, conformal; the scan is untrained, so seen and
    unseen types are alike for it); the known-type efficiency drops from 43.2%
    to 40.3%, a difference that rounds to three percentage points. -/
theorem arXiv_2611_07819_claim_5 :
    R0c0ef6797d49993f.value.detector = .learnedContextGenericPrior ∧
    R0c0ef6797d49993f.value.coverage = .typeLeftOut ∧
    RoundsTo R0c0ef6797d49993f.value.efficiencyPercent (34 : Rat) (0.5 : Rat) ∧
    Rf2ac6bb8017088a4.value.efficiencyPercent < R0c0ef6797d49993f.value.efficiencyPercent ∧
    R33afceb2bd50d21d.value.detector = .withinRunScan ∧
    R33afceb2bd50d21d.value.efficiencyPercent < R0c0ef6797d49993f.value.efficiencyPercent ∧
    R2c35dbe94645064a.value.detector = .learnedContextGenericPrior ∧
    R2c35dbe94645064a.value.coverage = .catalogueInTraining ∧
    Rf2c5b0ecd45076dd.value.coverage = .catalogueInTraining ∧
    RoundsTo (Rf2c5b0ecd45076dd.value.efficiencyPercent - R2c35dbe94645064a.value.efficiencyPercent)
      (3 : Rat) (0.5 : Rat) := by
  unfold RoundsTo; decide +kernel

end Organum
