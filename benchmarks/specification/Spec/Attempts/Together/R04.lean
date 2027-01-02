import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R04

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


/-- The chest X-ray dataset used for training and evaluation. -/
inductive «DatasetName» where
  /-- MIMIC-CXR -/
  | «mimicCxr»
  /-- CheXpert -/
  | «chexpert»
  /-- IU X-Ray -/
  | «iuXRay»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- Which model architecture achieved higher corpus-level BLEU scores. -/
inductive «HigherBleuModel» where
  /-- CNN-LSTM -/
  | «cnnLstm»
  /-- Swin-GPT -/
  | «swinGpt»
  /-- Tie -/
  | «tie»
  deriving DecidableEq, Repr

/-- Which model architecture achieved higher CIDEr scores. -/
inductive «HigherCiderModel» where
  /-- CNN-LSTM -/
  | «cnnLstm»
  /-- Swin-GPT -/
  | «swinGpt»
  /-- Tie -/
  | «tie»
  deriving DecidableEq, Repr

/-- The architecture used for this configuration. -/
inductive «ConfigurationsModelArchitecture» where
  /-- CNN-LSTM -/
  | «cnnLstm»
  /-- Swin-GPT -/
  | «swinGpt»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: Model configurations evaluated on the test set. -/
structure «ConfigurationsItem» where
  /-- The architecture used for this configuration. -/
  «modelArchitecture» : «ConfigurationsModelArchitecture»
  /-- Whether horizontal flipping augmentation was applied during training. -/
  «horizontalFlip» : Option (Bool)
  /-- Clinical finding agreement measured as U-Zero macro-F1 score on a 0 to 1 scale. -/
  «macroF1Score» : Option (Rat)
  /-- Corpus-level METEOR score on a 0 to 1 scale. -/
  «meteorScore» : Option (Rat)
  deriving DecidableEq, Repr

/-- A completed comparative evaluation report of CNN-LSTM and Swin-GPT models for chest X-ray report generation with dataset details, model configurations, and measured text and clinical metrics. -/
structure Answer where
  /-- The chest X-ray dataset used for training and evaluation. -/
  «datasetName» : «DatasetName»
  /-- Total number of chest X-ray images across all data splits. -/
  «totalImages» : Rat
  /-- Total number of unique patients across all data splits. -/
  «totalSubjects» : Rat
  /-- Total number of imaging studies across all data splits. -/
  «totalStudies» : Option (Rat)
  /-- Number of chest X-ray images in the test set. -/
  «testSetImages» : Rat
  /-- Whether patients were strictly separated across training, validation, and test sets. -/
  «subjectWiseSplit» : Bool
  /-- Whether both model architectures were trained with the same objective. -/
  «sharedTrainingObjective» : Option (Bool)
  /-- Whether the Swin-GPT framework used multi-task learning. -/
  «multiTaskLearningUsed» : Option (Bool)
  /-- Whether the evaluation compared models with and without horizontal flipping augmentation. -/
  «horizontalFlipTested» : Option (Bool)
  /-- Number of text similarity metrics evaluated on the test set. -/
  «textSimilarityMetricsCount» : Option (Rat)
  /-- Which model architecture achieved higher corpus-level BLEU scores. -/
  «higherBleuModel» : «HigherBleuModel»
  /-- Which model architecture achieved higher CIDEr scores. -/
  «higherCiderModel» : Option («HigherCiderModel»)
  /-- Model configurations evaluated on the test set. -/
  «configurations» : List «ConfigurationsItem»
  deriving DecidableEq, Repr

/-- Rule 1: expects the dataset to be MIMIC-CXR. -/
def datasetIsMimic (a : Answer) : Bool :=
  a.datasetName == DatasetName.mimicCxr

/-- Rule 2: expects patients to be separated across the splits. -/
def patientsSeparated (a : Answer) : Bool :=
  a.subjectWiseSplit

/-- Rule 3: expects 1,000 to 500,000 images in total. -/
def imagesInRange (a : Answer) : Bool :=
  within 1000 500000 a.totalImages

/-- Rule 4: expects 200 to 70,000 patients in total. -/
def subjectsInRange (a : Answer) : Bool :=
  within 200 70000 a.totalSubjects

/-- Rule 5: expects patients ≤ images, and patients ≤ studies ≤ images when studies are given. -/
def countsFitTogether (a : Answer) : Bool :=
  decide (a.totalSubjects ≤ a.totalImages) &&
  missingOr a.totalStudies (fun n => within a.totalSubjects a.totalImages n)

/-- Rule 6: expects at least 100 test images. -/
def testSetLargeEnough (a : Answer) : Bool :=
  decide (100 ≤ a.testSetImages)

/-- Rule 7: expects the test set to be at most half of all images. -/
def testSetAtMostHalf (a : Answer) : Bool :=
  decide (2 * a.testSetImages ≤ a.totalImages)

/-- Expects a score that is present and from 0 to 1. -/
def validScore (x : Option Rat) : Bool :=
  knownAnd x (fun v => within 0 1 v)

/-- Rule 8(a): expects a valid macro-F1 in both entries, or a valid METEOR in both entries. -/
def commonScore (c s : ConfigurationsItem) : Bool :=
  (validScore c.macroF1Score && validScore s.macroF1Score) ||
  (validScore c.meteorScore && validScore s.meteorScore)

/-- Expects the entry to state its flip setting, or to be the only entry with its architecture. -/
def flipKnownOrOnlyEntry (a : Answer) (e : ConfigurationsItem) : Bool :=
  knownAnd e.horizontalFlip (fun _ => true) ||
  decide ((a.configurations.filter fun x =>
    x.modelArchitecture == e.modelArchitecture).length = 1)

/-- Rule 8(b): expects equal flip settings when both are known; otherwise the pair is matched,
    but if flipping was tested, each entry with a missing setting must be the only one of its model. -/
def sameFlipSetting (a : Answer) (c s : ConfigurationsItem) : Bool :=
  match c.horizontalFlip, s.horizontalFlip with
  | some x, some y => x == y
  | _, _ =>
    (!(a.horizontalFlipTested == some true)) ||
    (flipKnownOrOnlyEntry a c && flipKnownOrOnlyEntry a s)

/-- Rule 8: expects one CNN-LSTM entry and one Swin-GPT entry that together meet (a) and (b). -/
def hasMatchedComparison (a : Answer) : Bool :=
  a.configurations.any fun c =>
    (c.modelArchitecture == ConfigurationsModelArchitecture.cnnLstm) &&
    (a.configurations.any fun s =>
      (s.modelArchitecture == ConfigurationsModelArchitecture.swinGpt) &&
      commonScore c s &&
      sameFlipSetting a c s)

/-- Accepts an answer exactly when it meets all eight rules. -/
def accepts (a : Answer) : Bool :=
  datasetIsMimic a &&
  patientsSeparated a &&
  imagesInRange a &&
  subjectsInRange a &&
  countsFitTogether a &&
  testSetLargeEnough a &&
  testSetAtMostHalf a &&
  hasMatchedComparison a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (68500 : Rat), «totalSubjects» := (18400 : Rat), «totalStudies» := some ((42100 : Rat)), «testSetImages» := (6850 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := none, «multiTaskLearningUsed» := none, «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((3 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := none, «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((33 / 100 : Rat)), «meteorScore» := some ((7 / 50 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((2 / 5 : Rat)), «meteorScore» := some ((17 / 100 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (377110 : Rat), «totalSubjects» := (65379 : Rat), «totalStudies» := some ((227835 : Rat)), «testSetImages» := (5159 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((6 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((3 / 10 : Rat)), «meteorScore» := some ((3 / 25 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((9 / 20 : Rat)), «meteorScore» := some ((1 / 5 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«other», «horizontalFlip» := some (false), «macroF1Score» := some ((39 / 100 : Rat)), «meteorScore» := some ((4 / 25 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (50000 : Rat), «totalSubjects» := (15824 : Rat), «totalStudies» := some ((32417 : Rat)), «testSetImages» := (5000 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((2 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := none, «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((129 / 500 : Rat)), «meteorScore» := some ((18 / 125 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((241 / 1000 : Rat)), «meteorScore» := some ((139 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (368960 : Rat), «totalSubjects» := (64312 : Rat), «totalStudies» := some ((222758 : Rat)), «testSetImages» := (4940 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((7 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((267 / 1000 : Rat)), «meteorScore» := some ((137 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((81 / 250 : Rat)), «meteorScore» := some ((81 / 500 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (243324 : Rat), «totalSubjects» := (64588 : Rat), «totalStudies» := some ((227827 : Rat)), «testSetImages» := (3670 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((19 / 50 : Rat)), «meteorScore» := some ((17 / 100 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((17 / 50 : Rat)), «meteorScore» := some ((3 / 20 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (120000 : Rat), «totalSubjects» := (28742 : Rat), «totalStudies» := some ((76815 : Rat)), «testSetImages» := (12064 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (true), «textSimilarityMetricsCount» := some ((5 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((143 / 500 : Rat)), «meteorScore» := some ((149 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (true), «macroF1Score» := some ((279 / 1000 : Rat)), «meteorScore» := some ((147 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((273 / 1000 : Rat)), «meteorScore» := some ((31 / 200 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (true), «macroF1Score» := some ((281 / 1000 : Rat)), «meteorScore» := some ((157 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (120000 : Rat), «totalSubjects» := (25000 : Rat), «totalStudies» := some ((75000 : Rat)), «testSetImages» := (12000 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((5 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((9 / 25 : Rat)), «meteorScore» := some ((4 / 25 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((41 / 100 : Rat)), «meteorScore» := some ((9 / 50 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (301428 : Rat), «totalSubjects» := (58702 : Rat), «totalStudies» := some ((185631 : Rat)), «testSetImages» := (15420 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((3 : Rat)), «higherBleuModel» := «HigherBleuModel».«tie», «higherCiderModel» := some («HigherCiderModel».«tie»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((49 / 250 : Rat)), «meteorScore» := some ((121 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((49 / 250 : Rat)), «meteorScore» := some ((121 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (24000 : Rat), «totalSubjects» := (8200 : Rat), «totalStudies» := some ((15600 : Rat)), «testSetImages» := (3200 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((3 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((33 / 100 : Rat)), «meteorScore» := some ((7 / 50 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((7 / 25 : Rat)), «meteorScore» := some ((11 / 100 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (218436 : Rat), «totalSubjects» := (62841 : Rat), «totalStudies» := some ((218436 : Rat)), «testSetImages» := (3112 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((6 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((39 / 125 : Rat)), «meteorScore» := some ((21 / 125 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((347 / 1000 : Rat)), «meteorScore» := some ((79 / 500 : Rat)) } : «ConfigurationsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (112 : Rat), «totalSubjects» := (1 : Rat), «totalStudies» := some ((87 : Rat)), «testSetImages» := (24 : Rat), «subjectWiseSplit» := false, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (true), «textSimilarityMetricsCount» := some ((7 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((317 / 1000 : Rat)), «meteorScore» := some ((109 / 500 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (true), «macroF1Score» := some ((13 / 40 : Rat)), «meteorScore» := some ((28 / 125 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((37 / 125 : Rat)), «meteorScore» := some ((203 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (true), «macroF1Score» := some ((38 / 125 : Rat)), «meteorScore» := some ((209 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«chexpert», «totalImages» := (224316 : Rat), «totalSubjects» := (65240 : Rat), «totalStudies» := some ((191229 : Rat)), «testSetImages» := (668 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (true), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((17 / 50 : Rat)), «meteorScore» := some ((3 / 20 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (true), «macroF1Score» := some ((9 / 20 : Rat)), «meteorScore» := some ((1 / 5 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (6000 : Rat), «totalSubjects» := (15 : Rat), «totalStudies» := some ((1800 : Rat)), «testSetImages» := (600 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((29 / 100 : Rat)), «meteorScore» := some ((13 / 100 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((7 / 20 : Rat)), «meteorScore» := some ((4 / 25 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«other», «totalImages» := (95000 : Rat), «totalSubjects» := (28000 : Rat), «totalStudies» := some ((60000 : Rat)), «testSetImages» := (4750 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((8 / 25 : Rat)), «meteorScore» := some ((7 / 50 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((41 / 100 : Rat)), «meteorScore» := some ((9 / 50 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (377110 : Rat), «totalSubjects» := (65379 : Rat), «totalStudies» := some ((227835 : Rat)), «testSetImages» := (5159 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (356482 : Rat), «totalSubjects» := (63418 : Rat), «totalStudies» := some ((216385 : Rat)), «testSetImages» := (5038 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (true), «textSimilarityMetricsCount» := some ((7 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := none, «meteorScore» := some ((157 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (true), «macroF1Score» := none, «meteorScore» := some ((79 / 500 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := none, «meteorScore» := some ((81 / 500 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (true), «macroF1Score» := none, «meteorScore» := some ((161 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (12002 : Rat), «totalSubjects» := (12002 : Rat), «totalStudies» := some ((12002 : Rat)), «testSetImages» := (12000 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((7 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((37 / 1000 : Rat)), «meteorScore» := some ((71 / 1000 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((17 / 250 : Rat)), «meteorScore» := some ((93 / 1000 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (377110 : Rat), «totalSubjects» := (65379 : Rat), «totalStudies» := some ((227835 : Rat)), «testSetImages» := (10 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((3 / 10 : Rat)), «meteorScore» := some ((13 / 100 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((21 / 50 : Rat)), «meteorScore» := some ((19 / 100 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (180 : Rat), «totalSubjects» := (120 : Rat), «totalStudies» := some ((150 : Rat)), «testSetImages» := (20 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (true), «multiTaskLearningUsed» := some (false), «horizontalFlipTested» := some (false), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«cnnLstm», «higherCiderModel» := some («HigherCiderModel».«cnnLstm»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((11 / 50 : Rat)), «meteorScore» := some ((9 / 100 : Rat)) } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((19 / 100 : Rat)), «meteorScore» := some ((2 / 25 : Rat)) } : «ConfigurationsItem»)] } : Answer),
   ({ «datasetName» := «DatasetName».«mimicCxr», «totalImages» := (150000 : Rat), «totalSubjects» := (38000 : Rat), «totalStudies» := some ((94000 : Rat)), «testSetImages» := (7500 : Rat), «subjectWiseSplit» := true, «sharedTrainingObjective» := some (false), «multiTaskLearningUsed» := some (true), «horizontalFlipTested» := some (true), «textSimilarityMetricsCount» := some ((4 : Rat)), «higherBleuModel» := «HigherBleuModel».«swinGpt», «higherCiderModel» := some («HigherCiderModel».«swinGpt»), «configurations» := [({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (false), «macroF1Score» := some ((29 / 100 : Rat)), «meteorScore» := none } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«cnnLstm», «horizontalFlip» := some (true), «macroF1Score» := some ((31 / 100 : Rat)), «meteorScore» := none } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (false), «macroF1Score» := some ((41 / 100 : Rat)), «meteorScore» := none } : «ConfigurationsItem»), ({ «modelArchitecture» := «ConfigurationsModelArchitecture».«swinGpt», «horizontalFlip» := some (true), «macroF1Score» := some ((43 / 100 : Rat)), «meteorScore» := none } : «ConfigurationsItem»)] } : Answer)]

/-- How does a traditional CNN-LSTM model compare to a transformer-based Swin-GPT model for generating chest X-ray reports from the MIMIC-CXR dataset? -/
def tried : Organum.Spec.Tried :=
  ⟨"How does a traditional CNN-LSTM model compare to a transformer-based Swin-GPT model for generating chest X-ray reports from the MIMIC-CXR dataset?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R04.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R04
