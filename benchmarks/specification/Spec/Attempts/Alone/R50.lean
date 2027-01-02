import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R50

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


/-- statistical modeling approach used to estimate the relationships -/
inductive «ModelingMethod» where
  /-- PLS-SEM -/
  | «plsSem»
  /-- CB-SEM -/
  | «cbSem»
  /-- multiple regression -/
  | «multipleRegression»
  /-- mixed-effects model -/
  | «mixedEffectsModel»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- A completed structural equation modelling study reporting how AI tutoring quality, usefulness, engagement, and self-efficacy relate to perceived mathematics learning outcomes. -/
structure Answer where
  /-- number of records included in the analysis -/
  «recordCount» : Rat
  /-- number of latent constructs in the model -/
  «constructCount» : Rat
  /-- total number of indicators measured across the constructs -/
  «indicatorCount» : Rat
  /-- statistical modeling approach used to estimate the relationships -/
  «modelingMethod» : «ModelingMethod»
  /-- number of bootstrap resamples used in the analysis -/
  «bootstrapSamples» : Option (Rat)
  /-- number of folds used in repeated prediction evaluation -/
  «crossValidationFolds» : Option (Rat)
  /-- number of direct relationships tested in the structural model -/
  «directPathsTested» : Rat
  /-- number of tested direct relationships that are positive with confidence intervals excluding zero -/
  «positivePathsCount» : Rat
  /-- percentage of variance in perceived mathematics learning outcomes explained by the model, in percent -/
  «outcomesVarianceExplained» : Rat
  /-- number of endogenous indicators evaluated in out-of-sample prediction -/
  «endogenousIndicatorsTotal» : Option (Rat)
  /-- number of endogenous indicators where prediction outperforms the linear benchmark -/
  «endogenousIndicatorsBeatingLinear» : Option (Rat)
  /-- whether fieldwork and recruitment documentation are included with the dataset -/
  «hasFieldworkDocumentation» : Bool
  /-- whether the dataset uses hypothetical platform labels -/
  «platformLabelsHypothetical» : Option (Bool)
  /-- whether the study measures objective math test scores rather than self-reported outcomes -/
  «measuresObjectiveScores» : Bool
  /-- whether the study uses an experimental or randomized design -/
  «usesExperimentalDesign» : Bool
  deriving DecidableEq, Repr

/-- The outcome is test scores, not the students' own perception of their learning. -/
def wrongOutcome (a : Answer) : Bool :=
  a.measuresObjectiveScores

/-- Quality, engagement, confidence and perceived outcomes need at least four constructs. -/
def namedFactorAbsent (a : Answer) : Bool :=
  decide (a.constructCount < 4)

/-- Fewer than three links cannot tie the three named factors to the outcome, and
    fewer links than half the constructs must leave some construct unconnected. -/
def tooFewPaths (a : Answer) : Bool :=
  (decide (a.directPathsTested < 3))
    || (decide (2 * a.directPathsTested < a.constructCount))

/-- Far too few records to estimate several relationships at once. -/
def tinySample (a : Answer) : Bool :=
  decide (a.recordCount < 70)

/-- About one question for each broad idea: the constructs are not credibly measured. -/
def barelyMeasured (a : Answer) : Bool :=
  decide (a.indicatorCount < (3/2 : Rat) * a.constructCount)

/-- The model is hopelessly large for the data, so its estimates mean nothing. -/
def hopelesslyOverfitted (a : Answer) : Bool :=
  (decide (a.recordCount < 4 * a.directPathsTested))
    || (decide (a.recordCount < 2 * a.indicatorCount))

/-- A token number of resamples, on which the intervals depend.
    Zero is harmless when the method does not need resampling. -/
def tokenBootstrap (a : Answer) : Bool :=
  stated a.bootstrapSamples (fun (b : Rat) =>
    (decide (b < 100)) && ((decide (b > 0)) || (a.modelingMethod == .plsSem)))

/-- Almost all variance explained: predictors and outcome are practically the same questions. -/
def outcomeIsPredictor (a : Answer) : Bool :=
  decide (a.outcomesVarianceExplained > 95)

/-- Made-up platforms and no trace of fieldwork: not believable as real students' experience. -/
def originNotCredible (a : Answer) : Bool :=
  (a.platformLabelsHypothetical == some true) && (!a.hasFieldworkDocumentation)

/-- More positive links than links tested: the main result cannot be read. -/
def impossibleMainResult (a : Answer) : Bool :=
  decide (a.positivePathsCount > a.directPathsTested)

/-- Where the data came from and how the estimates were tested are all left open,
    for a method that normally reports resampling and a prediction check. -/
def cannotTellWhatItIs (a : Answer) : Bool :=
  ((a.modelingMethod == .plsSem) || (a.modelingMethod == .other))
    && (decide (howMany [
      missing a.bootstrapSamples,
      missing a.crossValidationFolds,
      missing a.platformLabelsHypothetical,
      !a.hasFieldworkDocumentation
    ] ≥ 4))

/-- Weaknesses that are forgiven alone. -/
def weaknessTotal (a : Answer) : Nat :=
  weight [
    -- small sample, by itself or for the number of questions
    ((decide (a.recordCount < 100)) || (decide (a.recordCount < 3 * a.indicatorCount)), 2),
    -- very short scales
    (decide (a.indicatorCount < (5/2 : Rat) * a.constructCount), 1),
    -- few resamples, or none reported where the method relies on them
    ((stated a.bootstrapSamples (fun (b : Rat) => (decide (b > 0)) && (decide (b < 500))))
      || ((missing a.bootstrapSamples) && (a.modelingMethod == .plsSem)), 1),
    -- crude prediction check
    (stated a.crossValidationFolds (fun (f : Rat) => decide (f < 3)), 1),
    -- origin of the data cannot be checked, or the platforms are made up
    ((!a.hasFieldworkDocumentation) || (a.platformLabelsHypothetical == some true), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(wrongOutcome a))
    && (!(namedFactorAbsent a))
    && (!(tooFewPaths a))
    && (!(tinySample a))
    && (!(barelyMeasured a))
    && (!(hopelesslyOverfitted a))
    && (!(tokenBootstrap a))
    && (!(outcomeIsPredictor a))
    && (!(originNotCredible a))
    && (!(impossibleMainResult a))
    && (!(cannotTellWhatItIs a))
    && (decide (weaknessTotal a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «recordCount» := (275 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (19 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((1000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (6 : Rat), «positivePathsCount» := (1 : Rat), «outcomesVarianceExplained» := (92 / 5 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := true } : Answer),
   ({ «recordCount» := (390 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (19 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (6 : Rat), «positivePathsCount» := (4 : Rat), «outcomesVarianceExplained» := (256 / 5 : Rat), «endogenousIndicatorsTotal» := some ((11 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((8 : Rat)), «hasFieldworkDocumentation» := false, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (384 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (7 : Rat), «positivePathsCount» := (5 : Rat), «outcomesVarianceExplained» := (527 / 10 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (495 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (18 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (4 : Rat), «positivePathsCount» := (4 : Rat), «outcomesVarianceExplained» := (681 / 10 : Rat), «endogenousIndicatorsTotal» := some ((10 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((7 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (168 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (18 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((10000 : Rat)), «crossValidationFolds» := some ((7 : Rat)), «directPathsTested» := (6 : Rat), «positivePathsCount» := (3 : Rat), «outcomesVarianceExplained» := (69 / 2 : Rat), «endogenousIndicatorsTotal» := some ((14 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((0 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (2400 : Rat), «constructCount» := (8 : Rat), «indicatorCount» := (40 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := none, «crossValidationFolds» := some ((5 : Rat)), «directPathsTested» := (16 : Rat), «positivePathsCount» := (11 : Rat), «outcomesVarianceExplained» := (731 / 10 : Rat), «endogenousIndicatorsTotal» := some ((25 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((19 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (true), «measuresObjectiveScores» := false, «usesExperimentalDesign» := true } : Answer),
   ({ «recordCount» := (732 : Rat), «constructCount» := (7 : Rat), «indicatorCount» := (32 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := some ((2000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (12 : Rat), «positivePathsCount» := (8 : Rat), «outcomesVarianceExplained» := (619 / 10 : Rat), «endogenousIndicatorsTotal» := some ((18 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((7 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := true } : Answer),
   ({ «recordCount» := (420 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (22 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (7 : Rat), «positivePathsCount» := (6 : Rat), «outcomesVarianceExplained» := (307 / 5 : Rat), «endogenousIndicatorsTotal» := some ((14 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((11 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (360 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := none, «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (6 : Rat), «positivePathsCount» := (4 : Rat), «outcomesVarianceExplained» := (253 / 5 : Rat), «endogenousIndicatorsTotal» := some ((12 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((8 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (340 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (21 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := some ((2000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (8 : Rat), «positivePathsCount» := (5 : Rat), «outcomesVarianceExplained» := (54 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := true } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «recordCount» := (410 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (7 : Rat), «positivePathsCount» := (5 : Rat), «outcomesVarianceExplained» := (99 / 2 : Rat), «endogenousIndicatorsTotal» := some ((12 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((9 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := true, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (375 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (1 : Rat), «positivePathsCount» := (1 : Rat), «outcomesVarianceExplained» := (132 / 5 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (860 : Rat), «constructCount» := (0 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«mixedEffectsModel», «bootstrapSamples» := some ((2000 : Rat)), «crossValidationFolds» := some ((5 : Rat)), «directPathsTested» := (6 : Rat), «positivePathsCount» := (4 : Rat), «outcomesVarianceExplained» := (497 / 10 : Rat), «endogenousIndicatorsTotal» := some ((4 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((3 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := true } : Answer),
   ({ «recordCount» := (540 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (25 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (8 : Rat), «positivePathsCount» := (6 : Rat), «outcomesVarianceExplained» := (623 / 10 : Rat), «endogenousIndicatorsTotal» := some ((20 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((14 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (480 : Rat), «constructCount» := (4 : Rat), «indicatorCount» := (16 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((10000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (2 : Rat), «positivePathsCount» := (2 : Rat), «outcomesVarianceExplained» := (83 / 2 : Rat), «endogenousIndicatorsTotal» := some ((8 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((6 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (450 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (18 : Rat), «modelingMethod» := «ModelingMethod».«multipleRegression», «bootstrapSamples» := some ((2000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (4 : Rat), «positivePathsCount» := (3 : Rat), «outcomesVarianceExplained» := (441 / 10 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (500 : Rat), «constructCount» := (0 : Rat), «indicatorCount» := (25 : Rat), «modelingMethod» := «ModelingMethod».«multipleRegression», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (4 : Rat), «positivePathsCount» := (3 : Rat), «outcomesVarianceExplained» := (293 / 5 : Rat), «endogenousIndicatorsTotal» := some ((5 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((0 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (610 : Rat), «constructCount» := (3 : Rat), «indicatorCount» := (12 : Rat), «modelingMethod» := «ModelingMethod».«cbSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := none, «directPathsTested» := (3 : Rat), «positivePathsCount» := (2 : Rat), «outcomesVarianceExplained» := (223 / 5 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (310 : Rat), «constructCount» := (4 : Rat), «indicatorCount» := (16 : Rat), «modelingMethod» := «ModelingMethod».«plsSem», «bootstrapSamples» := some ((5000 : Rat)), «crossValidationFolds» := some ((10 : Rat)), «directPathsTested» := (5 : Rat), «positivePathsCount» := (0 : Rat), «outcomesVarianceExplained» := (49 / 5 : Rat), «endogenousIndicatorsTotal» := some ((8 : Rat)), «endogenousIndicatorsBeatingLinear» := some ((0 : Rat)), «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer),
   ({ «recordCount» := (640 : Rat), «constructCount» := (5 : Rat), «indicatorCount» := (20 : Rat), «modelingMethod» := «ModelingMethod».«mixedEffectsModel», «bootstrapSamples» := some ((1000 : Rat)), «crossValidationFolds» := some ((5 : Rat)), «directPathsTested» := (4 : Rat), «positivePathsCount» := (3 : Rat), «outcomesVarianceExplained» := (467 / 10 : Rat), «endogenousIndicatorsTotal» := none, «endogenousIndicatorsBeatingLinear» := none, «hasFieldworkDocumentation» := true, «platformLabelsHypothetical» := some (false), «measuresObjectiveScores» := false, «usesExperimentalDesign» := false } : Answer)]

/-- How are AI tutoring quality, student engagement, and math confidence connected to students' perceived learning outcomes in mathematics? -/
def tried : Organum.Spec.Tried :=
  ⟨"How are AI tutoring quality, student engagement, and math confidence connected to students' perceived learning outcomes in mathematics?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R50.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R50
