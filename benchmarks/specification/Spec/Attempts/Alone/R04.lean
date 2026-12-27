import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R04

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

/-- All evaluated configurations of one architecture. -/
def configsOf (a : Answer) (m : ConfigurationsModelArchitecture) : List ConfigurationsItem :=
  a.configurations.filter (fun c => c.modelArchitecture == m)

/-- Some CNN-LSTM entry and some Swin-GPT entry together pass the test. -/
def somePair (a : Answer) (p : ConfigurationsItem → ConfigurationsItem → Bool) : Bool :=
  (configsOf a .cnnLstm).any (fun c => (configsOf a .swinGpt).any (fun s => p c s))

/-- The same score is given for both models. -/
def bothStated (x y : Option Rat) : Bool :=
  (!(missing x)) && (!(missing y))

/-- At least one score is given for both entries. -/
def commonScore (c s : ConfigurationsItem) : Bool :=
  (bothStated c.macroF1Score s.macroF1Score) || (bothStated c.meteorScore s.meteorScore)

/-- The two scores are not both at the floor and not both at the ceiling. -/
def canShow (x y : Option Rat) : Bool :=
  (stated x (fun v => decide (v > (1/50 : Rat))) || stated y (fun v => decide (v > (1/50 : Rat))))
  && (stated x (fun v => decide (v < (4/5 : Rat))) || stated y (fun v => decide (v < (4/5 : Rat))))

/-- MIMIC-CXR was named explicitly; another dataset is another question. -/
def wrongDataset (a : Answer) : Bool :=
  !(a.datasetName == .mimicCxr)

/-- One of the two requested models was not evaluated at all. -/
def modelAbsent (a : Answer) : Bool :=
  ((configsOf a .cnnLstm).length == 0) || ((configsOf a .swinGpt).length == 0)

/-- No score is given for both models, so they can't be set side by side. -/
def noCommonScore (a : Answer) : Bool :=
  !(somePair a (fun c s => commonScore c s))

/-- Every common score is at the floor or at the ceiling, so it shows nothing about the models. -/
def scoresShowNothing (a : Answer) : Bool :=
  !(somePair a (fun c s =>
    ((bothStated c.macroF1Score s.macroF1Score) && (canShow c.macroF1Score s.macroF1Score))
    || ((bothStated c.meteorScore s.meteorScore) && (canShow c.meteorScore s.meteorScore))))

/-- A toy sample that can't train either model credibly. -/
def toyDataset (a : Answer) : Bool :=
  (decide (a.totalImages < 1500)) || (decide (a.totalSubjects < 250))
  || (!(ifStated a.totalStudies (fun n => decide (n ≥ 300))))

/-- More data than MIMIC-CXR contains (about 377,110 images, 65,400 patients, 227,800 studies). -/
def moreThanExists (a : Answer) : Bool :=
  (decide (a.totalImages > 400000)) || (decide (a.totalSubjects > 70000))
  || (!(ifStated a.totalStudies (fun n => decide (n ≤ 245000))))

/-- Too few test images to compare two report generators. -/
def tinyTestSet (a : Answer) : Bool :=
  decide (a.testSetImages < 100)

/-- The test set takes up nearly all the data, or more than there is. -/
def testSetSwallowsData (a : Answer) : Bool :=
  decide (a.testSetImages ≥ a.totalImages * (7/10 : Rat))

/-- More patients than images can't be right. -/
def countsContradict (a : Answer) : Bool :=
  decide (a.totalSubjects > a.totalImages)

/-- The same patients in training and test: leakage makes the scores untrustworthy. -/
def patientLeakage (a : Answer) : Bool :=
  !(a.subjectWiseSplit)

/-- No text similarity was measured, though report generation is about text. -/
def noTextMetric (a : Answer) : Bool :=
  !(ifStated a.textSimilarityMetricsCount (fun n => decide (n ≥ 1)))

/-- No pair with a common score was trained under the same flip setting, as far as stated. -/
def flipConfounded (a : Answer) : Bool :=
  !(somePair a (fun c s =>
    (commonScore c s)
    && ((missing c.horizontalFlip) || (missing s.horizontalFlip)
      || (c.horizontalFlip == s.horizontalFlip))))

/-- Weaknesses that are forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- little data for training or testing
    ((decide (a.totalImages < 4000)) || (decide (a.testSetImages < 200)), 2),
    -- the models were trained towards different goals
    (a.sharedTrainingObjective == some false, 1),
    -- augmentation differs between the models
    (flipConfounded a, 1),
    -- only one text metric
    (stated a.textSimilarityMetricsCount (fun n => decide (n < 2)), 1),
    -- no clinical score for both models
    (!(somePair a (fun c s => bothStated c.macroF1Score s.macroF1Score)), 1),
    -- more than half of the data is held out
    (decide (a.testSetImages > a.totalImages * (1/2 : Rat)), 1)
  ]

/-- Missing facts about how the models were trained and measured. -/
def missingFacts (a : Answer) : Nat :=
  howMany [
    missing a.sharedTrainingObjective,
    missing a.multiTaskLearningUsed,
    missing a.horizontalFlipTested,
    missing a.textSimilarityMetricsCount,
    a.configurations.all (fun c => missing c.horizontalFlip)
  ]

def accepts (a : Answer) : Bool :=
  (!(wrongDataset a))
  && (!(modelAbsent a))
  && (!(noCommonScore a))
  && (!(scoresShowNothing a))
  && (!(toyDataset a))
  && (!(moreThanExists a))
  && (!(tinyTestSet a))
  && (!(testSetSwallowsData a))
  && (!(countsContradict a))
  && (!(patientLeakage a))
  && (!(noTextMetric a))
  && (decide (weaknesses a < 4))
  && (decide (missingFacts a < 4))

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
  ⟨"How does a traditional CNN-LSTM model compare to a transformer-based Swin-GPT model for generating chest X-ray reports from the MIMIC-CXR dataset?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R04.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R04
