import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R50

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

/-- Rule 1. Data origin: refuse only when the platforms are known to be hypothetical
and there is no fieldwork documentation. Missing is fine. -/
def dataOriginOk (a : Answer) : Bool :=
  missingOr a.platformLabelsHypothetical (fun (h : Bool) => !h || a.hasFieldworkDocumentation)

/-- Rule 2. Perceived outcomes: the study must not measure objective test scores instead. -/
def perceivedOutcomesOk (a : Answer) : Bool :=
  !a.measuresObjectiveScores

/-- Rule 3. All four concepts, still visible: between 4 and 20 constructs. -/
def conceptsOk (a : Answer) : Bool :=
  within 4 20 a.constructCount

/-- Rule 4. Links really tested: at least 3 direct paths, at least constructs minus 1,
and at most 40. -/
def linksTestedOk (a : Answer) : Bool :=
  within 3 40 a.directPathsTested
    && decide (a.constructCount - 1 ≤ a.directPathsTested)

/-- Rule 5. Concepts really measured: at least 8 indicators, at least 1.5 per construct,
and at most 150. -/
def indicatorsOk (a : Answer) : Bool :=
  within 8 150 a.indicatorCount
    && decide ((3/2 : Rat) * a.constructCount ≤ a.indicatorCount)

/-- Rule 6. Enough students: at least 80 records, no upper limit. -/
def enoughStudentsOk (a : Answer) : Bool :=
  decide (80 ≤ a.recordCount)

/-- Rule 7. Sample fits the model: at least 5 records per direct path
and at least 2 records per indicator. -/
def sampleFitsModelOk (a : Answer) : Bool :=
  decide (5 * a.directPathsTested ≤ a.recordCount)
    && decide (2 * a.indicatorCount ≤ a.recordCount)

/-- Helper for rule 8: the methods for which zero bootstrap resamples is acceptable
(every method except PLS-SEM). -/
def zeroBootstrapAllowed (a : Answer) : Bool :=
  (a.modelingMethod == ModelingMethod.cbSem)
    || (a.modelingMethod == ModelingMethod.multipleRegression)
    || (a.modelingMethod == ModelingMethod.mixedEffectsModel)
    || (a.modelingMethod == ModelingMethod.other)

/-- Rule 8. No token bootstrap: a reported count is at least 200, or it is 0 with a method
that has its own intervals. Missing is fine for every method. -/
def bootstrapOk (a : Answer) : Bool :=
  missingOr a.bootstrapSamples (fun (n : Rat) =>
    decide (200 ≤ n) || (decide (n = 0) && zeroBootstrapAllowed a))

/-- Helper for rule 9: indicators beating the linear benchmark do not exceed the total,
checked only when both are present. -/
def endogenousCountsOk (a : Answer) : Bool :=
  missingOr a.endogenousIndicatorsBeatingLinear (fun (b : Rat) =>
    missingOr a.endogenousIndicatorsTotal (fun (t : Rat) => decide (b ≤ t)))

/-- Rule 9. Possible numbers: positive paths do not exceed tested paths, explained variance
is at most 100 percent, and the endogenous counts do not contradict each other. -/
def possibleNumbersOk (a : Answer) : Bool :=
  decide (a.positivePathsCount ≤ a.directPathsTested)
    && decide (a.outcomesVarianceExplained ≤ 100)
    && endogenousCountsOk a

/-- An answer is accepted if it meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  dataOriginOk a
    && perceivedOutcomesOk a
    && conceptsOk a
    && linksTestedOk a
    && indicatorsOk a
    && enoughStudentsOk a
    && sampleFitsModelOk a
    && bootstrapOk a
    && possibleNumbersOk a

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
  ⟨"How are AI tutoring quality, student engagement, and math confidence connected to students' perceived learning outcomes in mathematics?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R50.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Together.R50
