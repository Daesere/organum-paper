import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R14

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


/-- Where the workload measurements came from. -/
inductive «DatasetSource» where
  /-- public cloud trace -/
  | «publicCloudTrace»
  /-- private production cluster -/
  | «privateProductionCluster»
  /-- synthetic benchmark -/
  | «syntheticBenchmark»
  /-- simulated environment -/
  | «simulatedEnvironment»
  deriving DecidableEq, Repr

/-- How workload instances are mapped from the composite indicator to performance categories. -/
inductive «LabelingMethod» where
  /-- quantile thresholds -/
  | «quantileThresholds»
  /-- fixed manual thresholds -/
  | «fixedManualThresholds»
  /-- clustering -/
  | «clustering»
  /-- rule-based scoring -/
  | «ruleBasedScoring»
  deriving DecidableEq, Repr

/-- Algorithm used for prediction. -/
inductive «ModelsEvaluatedModelType» where
  /-- Random Forest -/
  | «randomForest»
  /-- Support Vector Machine -/
  | «supportVectorMachine»
  /-- Artificial Neural Network -/
  | «artificialNeuralNetwork»
  /-- Logistic Regression -/
  | «logisticRegression»
  /-- Gradient Boosting -/
  | «gradientBoosting»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: Machine learning models trained and evaluated to predict performance categories. -/
structure «ModelsEvaluatedItem» where
  /-- Algorithm used for prediction. -/
  «modelType» : «ModelsEvaluatedModelType»
  /-- Classification accuracy as a percentage. -/
  «accuracy» : Option (Rat)
  /-- Classification precision as a percentage. -/
  «precision» : Option (Rat)
  /-- Classification recall as a percentage. -/
  «recall» : Option (Rat)
  /-- Classification F1-score as a percentage. -/
  «f1Score» : Option (Rat)
  deriving DecidableEq, Repr

/-- The model that achieved the highest overall classification score. -/
inductive «BestModel» where
  /-- Random Forest -/
  | «randomForest»
  /-- Support Vector Machine -/
  | «supportVectorMachine»
  /-- Artificial Neural Network -/
  | «artificialNeuralNetwork»
  /-- Logistic Regression -/
  | «logisticRegression»
  /-- Gradient Boosting -/
  | «gradientBoosting»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- A completed framework and experimental evaluation that combines raw cloud workload metrics into a composite performance label and tests machine learning models at predicting those labels. -/
structure Answer where
  /-- Where the workload measurements came from. -/
  «datasetSource» : «DatasetSource»
  /-- Total number of workload instances in the dataset. -/
  «instanceCount» : Option (Rat)
  /-- Whether CPU and memory usage metrics are included as input features. -/
  «usesCpuMemory» : Bool
  /-- Whether execution time is included as an input feature. -/
  «usesExecutionTime» : Bool
  /-- Whether throughput is included as an input feature. -/
  «usesThroughput» : Bool
  /-- Whether eviction status is included in the composite indicator. -/
  «usesEvictionStatus» : Bool
  /-- Whether requested resources and node capacity are used to compute efficiency terms. -/
  «usesNodeCapacity» : Bool
  /-- Whether workload priority is included as an input feature. -/
  «usesPriority» : Option (Bool)
  /-- Whether the composite indicator includes penalty terms for slowdowns or failures. -/
  «penaltyTermsIncluded» : Bool
  /-- Number of discrete performance categories assigned to workloads. -/
  «labelCount» : Rat
  /-- How workload instances are mapped from the composite indicator to performance categories. -/
  «labelingMethod» : Option («LabelingMethod»)
  /-- Machine learning models trained and evaluated to predict performance categories. -/
  «modelsEvaluated» : List «ModelsEvaluatedItem»
  /-- The model that achieved the highest overall classification score. -/
  «bestModel» : Option («BestModel»)
  /-- Whether the dataset was split into separate training and evaluation sets. -/
  «trainTestSplitUsed» : Bool
  deriving DecidableEq, Repr

/-- Rule 1: expects CPU and memory metrics to be used. -/
def cpuMemoryOk (a : Answer) : Bool :=
  a.usesCpuMemory

/-- Rule 2: expects eviction status to go into the label; penalty terms do not replace it. -/
def evictionOk (a : Answer) : Bool :=
  a.usesEvictionStatus

/-- Rule 3: expects at least one fact that says something about performance; priority plays no part. -/
def performanceSignalOk (a : Answer) : Bool :=
  a.usesExecutionTime || a.usesThroughput || a.usesNodeCapacity || a.penaltyTermsIncluded

/-- Rule 4: expects a whole number of categories, from 2 to 10 inclusive. -/
def labelCountOk (a : Answer) : Bool :=
  within 2 10 a.labelCount && decide (a.labelCount.den = 1)

/-- Rule 5: expects the way of cutting the score into categories to be stated, whichever it is. -/
def labelingMethodOk (a : Answer) : Bool :=
  a.labelingMethod.isSome

/-- A usable score: accuracy, or F1, or both precision and recall. -/
def hasUsableScore (m : ModelsEvaluatedItem) : Bool :=
  m.accuracy.isSome || m.f1Score.isSome || (m.precision.isSome && m.recall.isSome)

/-- At least one of the four measures is present. -/
def hasAnyMeasure (m : ModelsEvaluatedItem) : Bool :=
  m.accuracy.isSome || m.precision.isSome || m.recall.isSome || m.f1Score.isSome

/-- Rule 6: expects at least one model that is not `other` and has a usable score. -/
def identifiableModelOk (a : Answer) : Bool :=
  a.modelsEvaluated.any fun m =>
    (!(m.modelType == ModelsEvaluatedModelType.other)) && hasUsableScore m

/-- Two or more entries have at least one measure. -/
def severalScored (a : Answer) : Bool :=
  decide (2 ≤ (a.modelsEvaluated.filter fun m => hasAnyMeasure m).length)

/-- At least one of the four measures is present in two or more entries. -/
def sharedMeasure (a : Answer) : Bool :=
  decide (2 ≤ (a.modelsEvaluated.filter fun m => m.accuracy.isSome).length) ||
  decide (2 ≤ (a.modelsEvaluated.filter fun m => m.precision.isSome).length) ||
  decide (2 ≤ (a.modelsEvaluated.filter fun m => m.recall.isSome).length) ||
  decide (2 ≤ (a.modelsEvaluated.filter fun m => m.f1Score.isSome).length)

/-- Rule 7: with two or more scored models, expects a named best model or a shared measure. -/
def comparableModelsOk (a : Answer) : Bool :=
  (!(severalScored a)) || a.bestModel.isSome || sharedMeasure a

/-- Rule 8: expects testing on separate data. -/
def separateTestOk (a : Answer) : Bool :=
  a.trainTestSplitUsed

/-- Rule 9: expects at least 200 workloads if the number is given. -/
def enoughWorkloadsOk (a : Answer) : Bool :=
  missingOr a.instanceCount fun n => decide (200 ≤ n)

/-- Rule 10: expects at least 40 workloads per category if the number is given. -/
def enoughPerCategoryOk (a : Answer) : Bool :=
  missingOr a.instanceCount fun n => decide (40 * a.labelCount ≤ n)

/-- Accepts an answer only if it meets all ten rules. -/
def accepts (a : Answer) : Bool :=
  cpuMemoryOk a &&
  evictionOk a &&
  performanceSignalOk a &&
  labelCountOk a &&
  labelingMethodOk a &&
  identifiableModelOk a &&
  comparableModelsOk a &&
  separateTestOk a &&
  enoughWorkloadsOk a &&
  enoughPerCategoryOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((125000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (3 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((457 / 5 : Rat)), «precision» := some ((911 / 10 : Rat)), «recall» := some ((91 : Rat)), «f1Score» := some ((91 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((434 / 5 : Rat)), «precision» := some ((432 / 5 : Rat)), «recall» := some ((431 / 5 : Rat)), «f1Score» := some ((863 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := some ((446 / 5 : Rat)), «precision» := some ((889 / 10 : Rat)), «recall» := some ((887 / 10 : Rat)), «f1Score» := some ((444 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((159 / 2 : Rat)), «precision» := some ((791 / 10 : Rat)), «recall» := some ((394 / 5 : Rat)), «f1Score» := some ((789 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((931 / 10 : Rat)), «precision» := some ((464 / 5 : Rat)), «recall» := some ((929 / 10 : Rat)), «f1Score» := some ((464 / 5 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«privateProductionCluster», «instanceCount» := some ((12000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := false, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := none, «penaltyTermsIncluded» := false, «labelCount» := (2 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((427 / 5 : Rat)), «precision» := some ((85 : Rat)), «recall» := some ((423 / 5 : Rat)), «f1Score» := some ((424 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((416 / 5 : Rat)), «precision» := some ((414 / 5 : Rat)), «recall» := some ((412 / 5 : Rat)), «f1Score» := some ((413 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((841 / 10 : Rat)), «precision» := some ((837 / 10 : Rat)), «recall» := some ((833 / 10 : Rat)), «f1Score» := some ((167 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«other», «accuracy» := some ((79 : Rat)), «precision» := some ((157 / 2 : Rat)), «recall» := some ((781 / 10 : Rat)), «f1Score» := some ((783 / 10 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«logisticRegression»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«simulatedEnvironment», «instanceCount» := some ((350000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := false, «usesPriority» := some (true), «penaltyTermsIncluded» := false, «labelCount» := (4 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((773 / 10 : Rat)), «precision» := some ((769 / 10 : Rat)), «recall» := some ((153 / 2 : Rat)), «f1Score» := some ((767 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := some ((384 / 5 : Rat)), «precision» := some ((382 / 5 : Rat)), «recall» := some ((76 : Rat)), «f1Score» := some ((381 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((789 / 10 : Rat)), «precision» := some ((157 / 2 : Rat)), «recall» := some ((391 / 5 : Rat)), «f1Score» := some ((783 / 10 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«simulatedEnvironment», «instanceCount» := some ((60000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := false, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (false), «penaltyTermsIncluded» := true, «labelCount» := (4 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := some ((179 / 2 : Rat)), «precision» := some ((179 / 2 : Rat)), «recall» := some ((179 / 2 : Rat)), «f1Score» := some ((179 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((436 / 5 : Rat)), «precision» := some ((436 / 5 : Rat)), «recall» := some ((436 / 5 : Rat)), «f1Score» := some ((436 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((417 / 5 : Rat)), «precision» := some ((417 / 5 : Rat)), «recall» := some ((417 / 5 : Rat)), «f1Score» := some ((417 / 5 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«artificialNeuralNetwork»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((80000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (50 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((423 / 10 : Rat)), «precision» := some ((209 / 5 : Rat)), «recall» := some ((206 / 5 : Rat)), «f1Score» := some ((83 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((441 / 10 : Rat)), «precision» := some ((218 / 5 : Rat)), «recall» := some ((43 : Rat)), «f1Score» := some ((433 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((142 / 5 : Rat)), «precision» := some ((138 / 5 : Rat)), «recall» := some ((271 / 10 : Rat)), «f1Score» := some ((273 / 10 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((64000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (4 : Rat), «labelingMethod» := some («LabelingMethod».«fixedManualThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((448 / 5 : Rat)), «precision» := some ((446 / 5 : Rat)), «recall» := some ((89 : Rat)), «f1Score» := some ((891 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((841 / 10 : Rat)), «precision» := some ((837 / 10 : Rat)), «recall» := some ((833 / 10 : Rat)), «f1Score» := some ((167 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := some ((462 / 5 : Rat)), «precision» := some ((921 / 10 : Rat)), «recall» := some ((919 / 10 : Rat)), «f1Score» := some ((92 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((379 / 5 : Rat)), «precision» := some ((376 / 5 : Rat)), «recall» := some ((373 / 5 : Rat)), «f1Score» := some ((749 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((454 / 5 : Rat)), «precision» := some ((181 / 2 : Rat)), «recall» := some ((451 / 5 : Rat)), «f1Score» := some ((903 / 10 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«other», «accuracy» := some ((82 : Rat)), «precision» := some ((408 / 5 : Rat)), «recall» := some ((811 / 10 : Rat)), «f1Score» := some ((813 / 10 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«artificialNeuralNetwork»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((2400000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := false, «usesThroughput» := false, «usesEvictionStatus» := true, «usesNodeCapacity» := false, «usesPriority» := none, «penaltyTermsIncluded» := true, «labelCount» := (3 : Rat), «labelingMethod» := some («LabelingMethod».«ruleBasedScoring»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((1527 / 20 : Rat)), «precision» := none, «recall» := none, «f1Score» := some ((3791 / 50 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((1978 / 25 : Rat)), «precision» := none, «recall» := none, «f1Score» := some ((1966 / 25 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«syntheticBenchmark», «instanceCount» := some ((20000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (false), «penaltyTermsIncluded» := true, «labelCount» := (6 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((85 / 2 : Rat)), «precision» := some ((85 / 2 : Rat)), «recall» := some ((85 / 2 : Rat)), «f1Score» := some ((85 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((163 / 4 : Rat)), «precision» := some ((163 / 4 : Rat)), «recall» := some ((163 / 4 : Rat)), «f1Score» := some ((163 / 4 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((125 / 4 : Rat)), «precision» := some ((125 / 4 : Rat)), «recall» := some ((125 / 4 : Rat)), «f1Score» := some ((125 / 4 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«randomForest»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((125000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (5 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((471 / 5 : Rat)), «precision» := some ((471 / 5 : Rat)), «recall» := some ((471 / 5 : Rat)), «f1Score» := some ((471 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((443 / 5 : Rat)), «precision» := some ((443 / 5 : Rat)), «recall» := some ((443 / 5 : Rat)), «f1Score» := some ((443 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := some ((462 / 5 : Rat)), «precision» := some ((462 / 5 : Rat)), «recall» := some ((462 / 5 : Rat)), «f1Score» := some ((462 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((409 / 5 : Rat)), «precision» := some ((409 / 5 : Rat)), «recall» := some ((409 / 5 : Rat)), «f1Score» := some ((409 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((478 / 5 : Rat)), «precision» := some ((478 / 5 : Rat)), «recall» := some ((478 / 5 : Rat)), «f1Score» := some ((478 / 5 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«privateProductionCluster», «instanceCount» := some ((48000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := false, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (3 : Rat), «labelingMethod» := some («LabelingMethod».«fixedManualThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((183 / 2 : Rat)), «precision» := some ((183 / 2 : Rat)), «recall» := some ((183 / 2 : Rat)), «f1Score» := some ((183 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((313 / 4 : Rat)), «precision» := some ((313 / 4 : Rat)), «recall» := some ((313 / 4 : Rat)), «f1Score» := some ((313 / 4 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((363 / 4 : Rat)), «precision» := some ((363 / 4 : Rat)), «recall» := some ((363 / 4 : Rat)), «f1Score» := some ((363 / 4 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«randomForest»), «trainTestSplitUsed» := true } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((85000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (5 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((2499 / 25 : Rat)), «precision» := some ((2499 / 25 : Rat)), «recall» := some ((2499 / 25 : Rat)), «f1Score» := some ((2499 / 25 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((492 / 5 : Rat)), «precision» := some ((492 / 5 : Rat)), «recall» := some ((492 / 5 : Rat)), «f1Score» := some ((492 / 5 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((426 / 5 : Rat)), «precision» := some ((426 / 5 : Rat)), «recall» := some ((426 / 5 : Rat)), «f1Score» := some ((426 / 5 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«randomForest»), «trainTestSplitUsed» := false } : Answer),
   ({ «datasetSource» := «DatasetSource».«simulatedEnvironment», «instanceCount» := some ((250 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (250 : Rat), «labelingMethod» := some («LabelingMethod».«quantileThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((0 : Rat)), «precision» := some ((0 : Rat)), «recall» := some ((0 : Rat)), «f1Score» := some ((0 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((0 : Rat)), «precision» := some ((0 : Rat)), «recall» := some ((0 : Rat)), «f1Score» := some ((0 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := none, «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«syntheticBenchmark», «instanceCount» := some ((1200 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (900 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((35 / 2 : Rat)), «precision» := some ((35 / 2 : Rat)), «recall» := some ((35 / 2 : Rat)), «f1Score» := some ((35 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := some ((25 / 2 : Rat)), «precision» := some ((25 / 2 : Rat)), «recall» := some ((25 / 2 : Rat)), «f1Score» := some ((25 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«other», «accuracy» := some ((20 : Rat)), «precision» := some ((20 : Rat)), «recall» := some ((20 : Rat)), «f1Score» := some ((20 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«other»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«syntheticBenchmark», «instanceCount» := some ((40000 : Rat)), «usesCpuMemory» := false, «usesExecutionTime» := false, «usesThroughput» := false, «usesEvictionStatus» := false, «usesNodeCapacity» := false, «usesPriority» := some (false), «penaltyTermsIncluded» := false, «labelCount» := (3 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((139 / 2 : Rat)), «precision» := some ((139 / 2 : Rat)), «recall» := some ((139 / 2 : Rat)), «f1Score» := some ((139 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«gradientBoosting», «accuracy» := some ((285 / 4 : Rat)), «precision» := some ((285 / 4 : Rat)), «recall» := some ((285 / 4 : Rat)), «f1Score» := some ((285 / 4 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«gradientBoosting»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«privateProductionCluster», «instanceCount» := some ((72000 : Rat)), «usesCpuMemory» := false, «usesExecutionTime» := false, «usesThroughput» := false, «usesEvictionStatus» := true, «usesNodeCapacity» := false, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (2 : Rat), «labelingMethod» := some («LabelingMethod».«ruleBasedScoring»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((165 / 2 : Rat)), «precision» := some ((165 / 2 : Rat)), «recall» := some ((165 / 2 : Rat)), «f1Score» := some ((165 / 2 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((333 / 4 : Rat)), «precision» := some ((333 / 4 : Rat)), «recall» := some ((333 / 4 : Rat)), «f1Score» := some ((333 / 4 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«randomForest»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«privateProductionCluster», «instanceCount» := some ((36000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (4 : Rat), «labelingMethod» := some («LabelingMethod».«ruleBasedScoring»), «modelsEvaluated» := [], «bestModel» := none, «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((90000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (4 : Rat), «labelingMethod» := some («LabelingMethod».«clustering»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := none, «precision» := none, «recall» := none, «f1Score» := none } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«supportVectorMachine», «accuracy» := none, «precision» := none, «recall» := none, «f1Score» := none } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«artificialNeuralNetwork», «accuracy» := none, «precision» := none, «recall» := none, «f1Score» := none } : «ModelsEvaluatedItem»)], «bestModel» := none, «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«privateProductionCluster», «instanceCount» := some ((3 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (2 : Rat), «labelingMethod» := some («LabelingMethod».«fixedManualThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«logisticRegression», «accuracy» := some ((100 : Rat)), «precision» := some ((100 : Rat)), «recall» := some ((100 : Rat)), «f1Score» := some ((100 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((0 : Rat)), «precision» := some ((0 : Rat)), «recall» := some ((0 : Rat)), «f1Score» := some ((0 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := some («BestModel».«logisticRegression»), «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«syntheticBenchmark», «instanceCount» := some ((12000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (false), «penaltyTermsIncluded» := true, «labelCount» := (1 : Rat), «labelingMethod» := some («LabelingMethod».«fixedManualThresholds»), «modelsEvaluated» := [({ «modelType» := «ModelsEvaluatedModelType».«randomForest», «accuracy» := some ((100 : Rat)), «precision» := some ((100 : Rat)), «recall» := some ((100 : Rat)), «f1Score» := some ((100 : Rat)) } : «ModelsEvaluatedItem»), ({ «modelType» := «ModelsEvaluatedModelType».«other», «accuracy» := some ((100 : Rat)), «precision» := some ((100 : Rat)), «recall» := some ((100 : Rat)), «f1Score» := some ((100 : Rat)) } : «ModelsEvaluatedItem»)], «bestModel» := none, «trainTestSplitUsed» := true } : Answer),
   ({ «datasetSource» := «DatasetSource».«publicCloudTrace», «instanceCount» := some ((110000 : Rat)), «usesCpuMemory» := true, «usesExecutionTime» := true, «usesThroughput» := true, «usesEvictionStatus» := true, «usesNodeCapacity» := true, «usesPriority» := some (true), «penaltyTermsIncluded» := true, «labelCount» := (3 : Rat), «labelingMethod» := some («LabelingMethod».«ruleBasedScoring»), «modelsEvaluated» := [], «bestModel» := none, «trainTestSplitUsed» := false } : Answer)]

/-- How can I turn raw cloud workload metrics like CPU, memory, and eviction logs into a single performance label and predict it automatically? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I turn raw cloud workload metrics like CPU, memory, and eviction logs into a single performance label and predict it automatically?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R14.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R14
