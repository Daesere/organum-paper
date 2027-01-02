import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R41

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


/-- The technique used to read the grating signals. -/
inductive «Readout» where
  /-- Optical frequency domain reflectometry -/
  | «opticalFrequencyDomainReflectometry»
  /-- Optical time domain reflectometry -/
  | «opticalTimeDomainReflectometry»
  /-- Direct spectral measurement -/
  | «directSpectralMeasurement»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The type of model used by the proposed tracking method. -/
inductive «TrackingModel» where
  /-- One-dimensional convolutional network -/
  | «oneDimensionalConvolutionalNetwork»
  /-- Other neural network -/
  | «otherNeuralNetwork»
  /-- Spectral curve fit -/
  | «spectralCurveFit»
  /-- Reference spectrum matching -/
  | «referenceSpectrumMatching»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The method used for comparison. -/
inductive «ComparisonMethod» where
  /-- Same model trained on mean absolute error -/
  | «sameModelTrainedOnMeanAbsoluteError»
  /-- Same model trained on mean squared error -/
  | «sameModelTrainedOnMeanSquaredError»
  /-- Different neural network -/
  | «differentNeuralNetwork»
  /-- Peak detection -/
  | «peakDetection»
  /-- Reference spectrum matching -/
  | «referenceSpectrumMatching»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- How the reference shift was obtained when the target grating was heated unevenly. -/
inductive «UnevenHeatingReference» where
  /-- Calibrated mean of both end temperatures -/
  | «calibratedMeanOfBothEndTemperatures»
  /-- Calibrated center temperature -/
  | «calibratedCenterTemperature»
  /-- Calibrated temperature profile -/
  | «calibratedTemperatureProfile»
  /-- Separate optical measurement -/
  | «separateOpticalMeasurement»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- Which tracking method produced the estimates. -/
inductive «ResultsMethod» where
  /-- Proposed method -/
  | «proposedMethod»
  /-- Comparison method -/
  | «comparisonMethod»
  deriving DecidableEq, Repr

/-- How the gratings were heated for the test. -/
inductive «ResultsHeating» where
  /-- Uniform temperature -/
  | «uniformTemperature»
  /-- Neighboring gratings controlled independently -/
  | «neighboringGratingsControlledIndependently»
  /-- Target heated unevenly -/
  | «targetHeatedUnevenly»
  /-- Mixed conditions -/
  | «mixedConditions»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: The measured tracking errors for each method and heating condition. -/
structure «ResultsItem» where
  /-- Which tracking method produced the estimates. -/
  «method» : «ResultsMethod»
  /-- How the gratings were heated for the test. -/
  «heating» : «ResultsHeating»
  /-- The number of test spectra used to measure the errors. -/
  «testSize» : Option (Rat)
  /-- The root mean square error in the estimated wavelength shift in picometers. -/
  «rmse» : Rat
  /-- The 99th percentile of the absolute wavelength shift error in picometers. -/
  «p99» : Rat
  deriving DecidableEq, Repr

/-- A study describing a wavelength tracking method and reporting its errors alongside those of a comparison method in optical fiber heating experiments. -/
structure Answer where
  /-- The technique used to read the grating signals. -/
  «readout» : «Readout»
  /-- The length of the target grating in millimeters. -/
  «gratingLength» : Option (Rat)
  /-- The distance between the centers of the target grating and its nearest neighbor in millimeters. -/
  «gratingSpacing» : Option (Rat)
  /-- The nominal peak reflectivity of the target grating in percent. -/
  «reflectivity» : Option (Rat)
  /-- The type of model used by the proposed tracking method. -/
  «trackingModel» : «TrackingModel»
  /-- The number of spectral data points supplied for each shift estimate. -/
  «inputPoints» : Option (Rat)
  /-- Whether the training objective included a separate penalty for errors in the upper end of the error distribution. -/
  «tailPenalty» : Bool
  /-- Whether training gave more weight to individual examples on which the model made larger errors. -/
  «sampleWeighting» : Bool
  /-- The method used for comparison. -/
  «comparisonMethod» : «ComparisonMethod»
  /-- The number of independently seeded training runs per model used in the reported averages. -/
  «trainingRuns» : Option (Rat)
  /-- How the reference shift was obtained when the target grating was heated unevenly. -/
  «unevenHeatingReference» : Option («UnevenHeatingReference»)
  /-- The measured tracking errors for each method and heating condition. -/
  «results» : List «ResultsItem»
  deriving DecidableEq, Repr

/-- Rule 1: both entries of the pair have the same heating. -/
def pairSameHeating (p c : ResultsItem) : Bool :=
  p.heating == c.heating

/-- Rule 2: the heating is one of the three hard conditions. -/
def pairHardHeating (p : ResultsItem) : Bool :=
  p.heating == ResultsHeating.neighboringGratingsControlledIndependently
    || p.heating == ResultsHeating.targetHeatedUnevenly
    || p.heating == ResultsHeating.mixedConditions

/-- Rule 3: a stated test size is at least 100; a missing one passes. -/
def enoughSpectra (r : ResultsItem) : Bool :=
  missingOr r.testSize fun n => decide ((100 : Rat) ≤ n)

/-- Rule 4: if both test sizes are stated, the larger is at most 5 times the smaller. -/
def pairComparableSizes (p c : ResultsItem) : Bool :=
  missingOr p.testSize fun n =>
    missingOr c.testSize fun m =>
      decide (n ≤ (5 : Rat) * m) && decide (m ≤ (5 : Rat) * n)

/-- Rule 5, second part: with a calibrated center temperature, a stated grating length is at most 20. -/
def centerReferenceShortEnough (a : Answer) : Bool :=
  !(a.unevenHeatingReference == some UnevenHeatingReference.calibratedCenterTemperature)
    || (missingOr a.gratingLength fun len => decide (len ≤ (20 : Rat)))

/-- Rule 5: if the target is heated unevenly, the reference is present and usable. -/
def pairUsableReference (a : Answer) (p : ResultsItem) : Bool :=
  !(p.heating == ResultsHeating.targetHeatedUnevenly)
    || (a.unevenHeatingReference.isSome && centerReferenceShortEnough a)

/-- Rules 1 to 5 together for one proposed entry `p` and one comparison entry `c`. -/
def goodPair (a : Answer) (p c : ResultsItem) : Bool :=
  p.method == ResultsMethod.proposedMethod
    && c.method == ResultsMethod.comparisonMethod
    && pairSameHeating p c
    && pairHardHeating p
    && enoughSpectra p
    && enoughSpectra c
    && pairComparableSizes p c
    && pairUsableReference a p

/-- Rules 1 to 5: at least one single pair meets all of them. -/
def hasGoodPair (a : Answer) : Bool :=
  a.results.any fun p => a.results.any fun c => goodPair a p c

/-- Rule 6, the refused cases when neither tail penalty nor sample weighting is used. -/
def remedyUnclear (a : Answer) : Bool :=
  a.comparisonMethod == ComparisonMethod.sameModelTrainedOnMeanAbsoluteError
    || a.comparisonMethod == ComparisonMethod.sameModelTrainedOnMeanSquaredError
    || a.trackingModel == TrackingModel.other
    || (a.trackingModel == TrackingModel.referenceSpectrumMatching
        && a.comparisonMethod == ComparisonMethod.referenceSpectrumMatching)
    || (a.trackingModel == TrackingModel.otherNeuralNetwork
        && a.comparisonMethod == ComparisonMethod.differentNeuralNetwork)

/-- Rule 6: a tail penalty or sample weighting is used, or the remedy is otherwise recognizable. -/
def recognizableRemedy (a : Answer) : Bool :=
  a.tailPenalty || a.sampleWeighting || !(remedyUnclear a)

/-- Rule 7, frequency domain: spacing at most 50, or at most 2 times a stated grating length. -/
def spacingFineForFrequencyDomain (a : Answer) : Bool :=
  !(a.readout == Readout.opticalFrequencyDomainReflectometry)
    || (missingOr a.gratingSpacing fun s =>
          decide (s ≤ (50 : Rat))
            || (knownAnd a.gratingLength fun len => decide (s ≤ (2 : Rat) * len)))

/-- Rule 7, time domain: spacing at most 20000. -/
def spacingFineForTimeDomain (a : Answer) : Bool :=
  !(a.readout == Readout.opticalTimeDomainReflectometry)
    || (missingOr a.gratingSpacing fun s => decide (s ≤ (20000 : Rat)))

/-- Rule 7: neighbors are close enough to overlap; other readouts have no limit. -/
def neighborsCloseEnough (a : Answer) : Bool :=
  spacingFineForFrequencyDomain a && spacingFineForTimeDomain a

/-- Rule 8: a stated number of input points is from 10 to 1000000. -/
def sensibleInput (a : Answer) : Bool :=
  missingOr a.inputPoints fun n => within (10 : Rat) (1000000 : Rat) n

/-- Rule 9: a stated grating length is from 0.05 to 1000 millimeters. -/
def realGrating (a : Answer) : Bool :=
  missingOr a.gratingLength fun len => within (1/20 : Rat) (1000 : Rat) len

/-- The answer meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  hasGoodPair a
    && recognizableRemedy a
    && neighborsCloseEnough a
    && sensibleInput a
    && realGrating a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((15 : Rat)), «reflectivity» := some ((45 : Rat)), «trackingModel» := «TrackingModel».«otherNeuralNetwork», «inputPoints» := some ((1024 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«differentNeuralNetwork», «trainingRuns» := some ((4 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«separateOpticalMeasurement»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1500 : Rat)), «rmse» := (21 / 10 : Rat), «p99» := (24 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1500 : Rat)), «rmse» := (8 / 5 : Rat), «p99» := (19 / 2 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1500 : Rat)), «rmse» := (14 / 5 : Rat), «p99» := (67 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1500 : Rat)), «rmse» := (11 / 5 : Rat), «p99» := (57 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((2 : Rat)), «gratingSpacing» := some ((5 / 2 : Rat)), «reflectivity» := some ((3 / 100 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((128 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanAbsoluteError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«separateOpticalMeasurement»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((12000 : Rat)), «rmse» := (49 / 10 : Rat), «p99» := (64 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((12000 : Rat)), «rmse» := (9 / 2 : Rat), «p99» := (98 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((6000 : Rat)), «rmse» := (31 / 5 : Rat), «p99» := (183 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((6000 : Rat)), «rmse» := (59 / 10 : Rat), «p99» := (247 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«other», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((8 : Rat)), «reflectivity» := some ((1 / 2 : Rat)), «trackingModel» := «TrackingModel».«other», «inputPoints» := some ((600 : Rat)), «tailPenalty» := true, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«other», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedTemperatureProfile»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((900 : Rat)), «rmse» := (23 / 10 : Rat), «p99» := (11 / 2 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((900 : Rat)), «rmse» := (31 / 10 : Rat), «p99» := (127 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((900 : Rat)), «rmse» := (29 / 10 : Rat), «p99» := (71 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((900 : Rat)), «rmse» := (19 / 5 : Rat), «p99» := (76 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((8 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((15 : Rat)), «trackingModel» := «TrackingModel».«otherNeuralNetwork», «inputPoints» := some ((1024 : Rat)), «tailPenalty» := false, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((20 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((18000 : Rat)), «rmse» := (42 / 5 : Rat), «p99» := (347 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((18000 : Rat)), «rmse» := (36 / 5 : Rat), «p99» := (293 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((5 : Rat)), «gratingSpacing» := some ((6 : Rat)), «reflectivity» := some ((1 / 10 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((256 : Rat)), «tailPenalty» := true, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((10 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedMeanOfBothEndTemperatures»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((3200 : Rat)), «rmse» := (9 / 5 : Rat), «p99» := (26 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((3200 : Rat)), «rmse» := (21 / 10 : Rat), «p99» := (39 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((6400 : Rat)), «rmse» := (17 / 5 : Rat), «p99» := (53 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((6400 : Rat)), «rmse» := (57 / 10 : Rat), «p99» := (239 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((2400 : Rat)), «rmse» := (21 / 5 : Rat), «p99» := (69 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((2400 : Rat)), «rmse» := (61 / 10 : Rat), «p99» := (127 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((5 : Rat)), «gratingSpacing» := some ((7 : Rat)), «reflectivity» := some ((1 / 10 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((256 : Rat)), «tailPenalty» := false, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanAbsoluteError», «trainingRuns» := some ((3 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((800 : Rat)), «rmse» := (11 / 5 : Rat), «p99» := (53 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((800 : Rat)), «rmse» := (5 / 2 : Rat), «p99» := (49 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((800 : Rat)), «rmse» := (13 / 5 : Rat), «p99» := (32 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((800 : Rat)), «rmse» := (3 : Rat), «p99» := (56 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((1 / 20 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := none, «rmse» := (17 / 10 : Rat), «p99» := (9 / 2 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := none, «rmse» := (11 / 5 : Rat), «p99» := (81 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((1 / 20 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedTemperatureProfile»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((1000 : Rat)), «rmse» := (9 / 10 : Rat), «p99» := (21 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((1000 : Rat)), «rmse» := (1 : Rat), «p99» := (14 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1200 : Rat)), «rmse» := (9 / 5 : Rat), «p99» := (21 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1200 : Rat)), «rmse» := (23 / 10 : Rat), «p99» := (42 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1000 : Rat)), «rmse» := (12 / 5 : Rat), «p99» := (59 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1000 : Rat)), «rmse» := (29 / 10 : Rat), «p99» := (53 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((8 : Rat)), «gratingSpacing» := some ((10 : Rat)), «reflectivity» := some ((1 / 50 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := true, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedMeanOfBothEndTemperatures»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1000 : Rat)), «rmse» := (27 / 10 : Rat), «p99» := (48 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1000 : Rat)), «rmse» := (19 / 10 : Rat), «p99» := (31 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1000 : Rat)), «rmse» := (17 / 5 : Rat), «p99» := (121 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1000 : Rat)), «rmse» := (5 / 2 : Rat), «p99» := (8 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((1 : Rat)), «gratingSpacing» := some ((6 / 5 : Rat)), «reflectivity» := some ((1 / 200 : Rat)), «trackingModel» := «TrackingModel».«otherNeuralNetwork», «inputPoints» := some ((96 : Rat)), «tailPenalty» := true, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«differentNeuralNetwork», «trainingRuns» := some ((8 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«separateOpticalMeasurement»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((45000 : Rat)), «rmse» := (73 / 10 : Rat), «p99» := (118 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((45000 : Rat)), «rmse» := (49 / 5 : Rat), «p99» := (197 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((15000 : Rat)), «rmse» := (81 / 10 : Rat), «p99» := (131 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((15000 : Rat)), «rmse» := (56 / 5 : Rat), «p99» := (457 / 10 : Rat) } : «ResultsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((2 : Rat)), «gratingSpacing» := some ((3 : Rat)), «reflectivity» := some ((1 / 100 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((192 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«differentNeuralNetwork», «trainingRuns» := some ((6 : Rat)), «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedCenterTemperature»), «results» := [({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((2500 : Rat)), «rmse» := (13 / 5 : Rat), «p99» := (73 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((7500 : Rat)), «rmse» := (71 / 10 : Rat), «p99» := (59 / 2 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((2500 : Rat)), «rmse» := (89 / 10 : Rat), «p99» := (182 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((20 : Rat)), «reflectivity» := some ((6 : Rat)), «trackingModel» := «TrackingModel».«spectralCurveFit», «inputPoints» := some ((701 : Rat)), «tailPenalty» := false, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«peakDetection», «trainingRuns» := none, «unevenHeatingReference» := some («UnevenHeatingReference».«separateOpticalMeasurement»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((10000 : Rat)), «rmse» := (8 / 5 : Rat), «p99» := (24 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((10000 : Rat)), «rmse» := (23 / 10 : Rat), «p99» := (15 / 2 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((2 : Rat)), «rmse» := (5 : Rat), «p99» := (299 / 50 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((2 : Rat)), «rmse» := (10 : Rat), «p99» := (299 / 25 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1 : Rat)), «rmse» := (42 / 5 : Rat), «p99» := (42 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((1 : Rat)), «rmse» := (147 / 10 : Rat), «p99» := (147 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((8 : Rat)), «gratingSpacing» := some ((10 : Rat)), «reflectivity» := some ((5 : Rat)), «trackingModel» := «TrackingModel».«referenceSpectrumMatching», «inputPoints» := some ((401 : Rat)), «tailPenalty» := false, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«peakDetection», «trainingRuns» := none, «unevenHeatingReference» := some («UnevenHeatingReference».«calibratedTemperatureProfile»), «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((3000 : Rat)), «rmse» := (19 / 10 : Rat), «p99» := (27 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((6000 : Rat)), «rmse» := (53 / 10 : Rat), «p99» := (187 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«targetHeatedUnevenly», «testSize» := some ((3000 : Rat)), «rmse» := (67 / 10 : Rat), «p99» := (119 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((5 : Rat)), «gratingSpacing» := some ((6 : Rat)), «reflectivity» := some ((1 / 10 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((256 : Rat)), «tailPenalty» := true, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((1 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1 : Rat)), «rmse» := (18 / 5 : Rat), «p99» := (18 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1 : Rat)), «rmse» := (59 / 10 : Rat), «p99» := (59 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((40 : Rat)), «trackingModel» := «TrackingModel».«spectralCurveFit», «inputPoints» := some ((600 : Rat)), «tailPenalty» := false, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«peakDetection», «trainingRuns» := none, «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((800 : Rat)), «rmse» := (8 / 5 : Rat), «p99» := (41 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((800 : Rat)), «rmse» := (2 : Rat), «p99» := (53 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((15 : Rat)), «reflectivity» := some ((3 / 50 : Rat)), «trackingModel» := «TrackingModel».«otherNeuralNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := false, «sampleWeighting» := true, «comparisonMethod» := «ComparisonMethod».«referenceSpectrumMatching», «trainingRuns» := some ((4 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((900 : Rat)), «rmse» := (14 / 5 : Rat), «p99» := (99 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«mixedConditions», «testSize» := some ((900 : Rat)), «rmse» := (33 / 10 : Rat), «p99» := (121 / 10 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((8 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((35 : Rat)), «trackingModel» := «TrackingModel».«referenceSpectrumMatching», «inputPoints» := some ((512 : Rat)), «tailPenalty» := false, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«referenceSpectrumMatching», «trainingRuns» := none, «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((700 : Rat)), «rmse» := (21 / 10 : Rat), «p99» := (32 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((700 : Rat)), «rmse» := (12 / 5 : Rat), «p99» := (15 / 2 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«directSpectralMeasurement», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((4 : Rat)), «trackingModel» := «TrackingModel».«spectralCurveFit», «inputPoints» := some ((601 : Rat)), «tailPenalty» := false, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«peakDetection», «trainingRuns» := none, «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((5000 : Rat)), «rmse» := (12 / 5 : Rat), «p99» := (67 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((5000 : Rat)), «rmse» := (78 / 5 : Rat), «p99» := (321 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((10 : Rat)), «gratingSpacing» := some ((12 : Rat)), «reflectivity» := some ((1 / 20 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«uniformTemperature», «testSize» := some ((500 : Rat)), «rmse» := (4 / 5 : Rat), «p99» := (21 / 10 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((500 : Rat)), «rmse» := (5 / 2 : Rat), «p99» := (47 / 5 : Rat) } : «ResultsItem»)] } : Answer),
   ({ «readout» := «Readout».«opticalFrequencyDomainReflectometry», «gratingLength» := some ((5 : Rat)), «gratingSpacing» := some ((250 : Rat)), «reflectivity» := some ((1 / 5 : Rat)), «trackingModel» := «TrackingModel».«oneDimensionalConvolutionalNetwork», «inputPoints» := some ((512 : Rat)), «tailPenalty» := true, «sampleWeighting» := false, «comparisonMethod» := «ComparisonMethod».«sameModelTrainedOnMeanSquaredError», «trainingRuns» := some ((5 : Rat)), «unevenHeatingReference» := none, «results» := [({ «method» := «ResultsMethod».«proposedMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1000 : Rat)), «rmse» := (7 / 10 : Rat), «p99» := (9 / 5 : Rat) } : «ResultsItem»), ({ «method» := «ResultsMethod».«comparisonMethod», «heating» := «ResultsHeating».«neighboringGratingsControlledIndependently», «testSize» := some ((1000 : Rat)), «rmse» := (9 / 10 : Rat), «p99» := (13 / 5 : Rat) } : «ResultsItem»)] } : Answer)]

/-- How can I cut down on occasional large errors when tracking wavelength shifts in an optical fiber sensor where signals from neighboring Bragg gratings overlap? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I cut down on occasional large errors when tracking wavelength shifts in an optical fiber sensor where signals from neighboring Bragg gratings overlap?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R41.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R41
