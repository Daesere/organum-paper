import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R41

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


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

/-- the proposed method is a neural network, so training facts apply to it. -/
def isTrainedNetwork (a : Answer) : Bool :=
  (a.trackingModel == .oneDimensionalConvolutionalNetwork) || (a.trackingModel == .otherNeuralNetwork)

/-- the baseline is the same model with another training loss. -/
def sameModelBaseline (a : Answer) : Bool :=
  (a.comparisonMethod == .sameModelTrainedOnMeanAbsoluteError)
    || (a.comparisonMethod == .sameModelTrainedOnMeanSquaredError)

/-- training contained some stated measure against large errors. -/
def hasTailMeasure (a : Answer) : Bool :=
  a.tailPenalty || a.sampleWeighting

/-- the test sizes of two rows are close enough to compare their rare errors. -/
def similarSizes (p c : ResultsItem) : Bool :=
  match p.testSize, c.testSize with
  | some x, some y => (decide (x ≤ 10 * y)) && (decide (y ≤ 10 * x))
  | _, _ => true

/-- the error figures of a row can be real measurements: not zero or negative. -/
def realErrors (r : ResultsItem) : Bool :=
  (decide (r.rmse ≥ (1/200 : Rat))) && (decide (r.p99 ≥ (1/200 : Rat)))

/-- both methods under the same heating, with enough spectra and possible figures. -/
def fairPair (p c : ResultsItem) : Bool :=
  (p.method == .proposedMethod) && (c.method == .comparisonMethod)
    && (p.heating == c.heating)
    && (ifStated p.testSize (fun n => decide (n ≥ 50)))
    && (ifStated c.testSize (fun n => decide (n ≥ 50)))
    && (similarSizes p c)
    && (realErrors p) && (realErrors c)
    && ((decide (p.rmse ≤ 2000)) || (decide (c.rmse ≤ 2000)))

/-- some fair pair of rows also passes a further test. -/
def anyFairPair (a : Answer) (ok : ResultsItem → ResultsItem → Bool) : Bool :=
  a.results.any (fun p => a.results.any (fun c => (fairPair p c) && (ok p c)))

/-- A grating far too short or too long is not a realistic wavelength shift sensor. -/
def badLength (a : Answer) : Bool :=
  !(ifStated a.gratingLength (fun x => within (1/5 : Rat) 150 x))

/-- No real distance, or an absurd one, is not a pair of neighboring gratings. -/
def badSpacing (a : Answer) : Bool :=
  !(ifStated a.gratingSpacing (fun x => within (1/10 : Rat) 100000 x))

/-- Frequency domain readout separates widely spaced gratings, so nothing overlaps. -/
def noOverlapWithFrequencyDomain (a : Answer) : Bool :=
  (a.readout == .opticalFrequencyDomainReflectometry)
    && (stated a.gratingSpacing (fun x => decide (x > 100)))

/-- Gratings written almost entirely on top of each other are not neighbors. -/
def gratingsOnTopOfEachOther (a : Answer) : Bool :=
  stated a.gratingLength (fun l => stated a.gratingSpacing (fun s => decide (4 * s < l)))

/-- A grating that reflects nothing, or more than everything, cannot be tracked. -/
def badReflectivity (a : Answer) : Bool :=
  !(ifStated a.reflectivity (fun x => within (1/10000 : Rat) 100 x))

/-- A handful of spectral points cannot describe overlapping peaks. -/
def badInput (a : Answer) : Bool :=
  !(ifStated a.inputPoints (fun x => within 16 1000000 x))

/-- A trained network with no training run was never really made. -/
def neverTrained (a : Answer) : Bool :=
  (isTrainedNetwork a) && !(ifStated a.trainingRuns (fun x => decide (x ≥ 1)))

/-- Nothing is known about the gratings, so the overlap cannot be judged. -/
def gratingsUnknown (a : Answer) : Bool :=
  (missing a.gratingLength) && (missing a.gratingSpacing) && (missing a.reflectivity)

/-- The same model against itself, with no stated measure against large errors. -/
def nothingChanged (a : Answer) : Bool :=
  ((sameModelBaseline a) && !(hasTailMeasure a))
    || ((a.trackingModel == .referenceSpectrumMatching)
        && (a.comparisonMethod == .referenceSpectrumMatching))

/-- Neither the method nor its remedy or baseline is identified: nothing to adopt. -/
def methodUnknown (a : Answer) : Bool :=
  (a.trackingModel == .other)
    && ((a.comparisonMethod == .other) || !(hasTailMeasure a))

/-- Both methods must share a heating condition, with a test that can show rare errors. -/
def noComparison (a : Answer) : Bool :=
  !(anyFairPair a (fun _ _ => true))

/-- At uniform temperature all gratings shift together, so the hard case is untested. -/
def onlyUniformCompared (a : Answer) : Bool :=
  !(anyFairPair a (fun p _ => !(p.heating == .uniformTemperature)))

/-- Only uneven heating is compared, and nothing says where the true shift came from. -/
def noTrueShift (a : Answer) : Bool :=
  (missing a.unevenHeatingReference)
    && !(anyFairPair a (fun p _ =>
          (!(p.heating == .uniformTemperature)) && (!(p.heating == .targetHeatedUnevenly))))

/-- some results were taken with an unevenly heated target. -/
def hasUnevenResults (a : Answer) : Bool :=
  a.results.any (fun r => r.heating == .targetHeatedUnevenly)

/-- too many facts about the setup, the method and the test are missing. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.gratingLength,
    missing a.gratingSpacing,
    missing a.reflectivity,
    missing a.inputPoints,
    (isTrainedNetwork a) && (missing a.trainingRuns),
    a.results.all (fun r => missing r.testSize),
    (hasUnevenResults a) && (missing a.unevenHeatingReference),
    (a.trackingModel == .other)
  ] ≥ 4)

/-- several real weaknesses together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- time domain readout cannot separate gratings only millimeters apart
    ((a.readout == .opticalTimeDomainReflectometry)
      && (stated a.gratingSpacing (fun x => decide (x < 20))), 2),
    -- the 99th percentile rests on fewer than a hundred spectra
    (!(anyFairPair a (fun p c =>
        (!(p.heating == .uniformTemperature))
          && (ifStated p.testSize (fun n => decide (n ≥ 100)))
          && (ifStated c.testSize (fun n => decide (n ≥ 100))))), 2),
    -- neighbors were never compared while shifting on their own
    (!(anyFairPair a (fun p _ =>
        (p.heating == .neighboringGratingsControlledIndependently)
          || (p.heating == .mixedConditions))), 1),
    -- a method without training is compared with the same model trained otherwise
    (((a.trackingModel == .spectralCurveFit) || (a.trackingModel == .referenceSpectrumMatching))
      && (sameModelBaseline a), 2),
    -- a single training run may be luck
    ((isTrainedNetwork a) && (stated a.trainingRuns (fun x => decide (x < 2))), 1),
    -- the gratings clearly lie over each other
    (stated a.gratingLength (fun l =>
      stated a.gratingSpacing (fun s => decide (s < (4/5 : Rat) * l))), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  !(badLength a)
    && !(badSpacing a)
    && !(noOverlapWithFrequencyDomain a)
    && !(gratingsOnTopOfEachOther a)
    && !(badReflectivity a)
    && !(badInput a)
    && !(neverTrained a)
    && !(gratingsUnknown a)
    && !(nothingChanged a)
    && !(methodUnknown a)
    && !(noComparison a)
    && !(onlyUniformCompared a)
    && !(noTrueShift a)
    && !(tooMuchMissing a)
    && !(tooManyWeaknesses a)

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
  ⟨"How can I cut down on occasional large errors when tracking wavelength shifts in an optical fiber sensor where signals from neighboring Bragg gratings overlap?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R41.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R41
