import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R18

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


/-- how data were collected from drivers -/
inductive «DataCollectionMethod» where
  /-- questionnaire -/
  | «questionnaire»
  /-- interview -/
  | «interview»
  /-- app logs -/
  | «appLogs»
  /-- mixed methods -/
  | «mixedMethods»
  deriving DecidableEq, Repr

/-- ride-hailing platform the surveyed drivers worked for -/
inductive «Platform» where
  /-- Gojek -/
  | «gojek»
  /-- Grab -/
  | «grab»
  /-- multiple platforms -/
  | «multiplePlatforms»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- type of vehicle operated by the surveyed drivers -/
inductive «VehicleType» where
  /-- motorcycle taxi -/
  | «motorcycleTaxi»
  /-- car -/
  | «car»
  /-- both -/
  | «both»
  deriving DecidableEq, Repr

/-- how drivers were selected for the study -/
inductive «SamplingMethod» where
  /-- random -/
  | «random»
  /-- convenience -/
  | «convenience»
  /-- purposive -/
  | «purposive»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- main statistical method used to analyze the data -/
inductive «AnalysisMethod» where
  /-- multiple linear regression -/
  | «multipleLinearRegression»
  /-- simple linear regression -/
  | «simpleLinearRegression»
  /-- correlation -/
  | «correlation»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- direction of the relationship between customer ratings and driver performance -/
inductive «RatingEffectDirection» where
  /-- positive -/
  | «positive»
  /-- negative -/
  | «negative»
  /-- zero -/
  | «zero»
  deriving DecidableEq, Repr

/-- direction of the relationship between work motivation and driver performance -/
inductive «MotivationEffectDirection» where
  /-- positive -/
  | «positive»
  /-- negative -/
  | «negative»
  /-- zero -/
  | «zero»
  deriving DecidableEq, Repr

/-- A completed survey-based study measuring how customer ratings and work motivation relate to driver performance. -/
structure Answer where
  /-- number of drivers included in the study (drivers) -/
  «sampleSize» : Rat
  /-- how data were collected from drivers -/
  «dataCollectionMethod» : «DataCollectionMethod»
  /-- ride-hailing platform the surveyed drivers worked for -/
  «platform» : Option («Platform»)
  /-- type of vehicle operated by the surveyed drivers -/
  «vehicleType» : «VehicleType»
  /-- how drivers were selected for the study -/
  «samplingMethod» : Option («SamplingMethod»)
  /-- main statistical method used to analyze the data -/
  «analysisMethod» : «AnalysisMethod»
  /-- whether separate tests (such as t-tests) were run for each factor individually -/
  «partialTestUsed» : Option (Bool)
  /-- whether a combined test (such as an F-test) was run for both factors together -/
  «simultaneousTestUsed» : Option (Bool)
  /-- direction of the relationship between customer ratings and driver performance -/
  «ratingEffectDirection» : «RatingEffectDirection»
  /-- whether customer ratings had a statistically significant effect on driver performance -/
  «ratingSignificant» : Bool
  /-- direction of the relationship between work motivation and driver performance -/
  «motivationEffectDirection» : «MotivationEffectDirection»
  /-- whether work motivation had a statistically significant effect on driver performance -/
  «motivationSignificant» : Bool
  /-- whether customer ratings and work motivation together had a statistically significant effect on driver performance -/
  «combinedSignificant» : Bool
  /-- percentage of variance in driver performance explained by both factors together (%) -/
  «explainedVariance» : Rat
  deriving DecidableEq, Repr

/-- Rule 1: expects the drivers to be motorcycle taxi drivers only; `car` and `both` are refused. -/
def rightDrivers (a : Answer) : Bool :=
  a.vehicleType == VehicleType.motorcycleTaxi

/-- Rule 2: expects at least 25 drivers, with exactly 25 accepted and no upper limit. -/
def enoughDrivers (a : Answer) : Bool :=
  decide ((25 : Rat) ≤ a.sampleSize)

/-- Rule 3: expects a questionnaire, interviews or mixed methods; `appLogs` is refused. -/
def motivationMeasurable (a : Answer) : Bool :=
  a.dataCollectionMethod == DataCollectionMethod.questionnaire
    || a.dataCollectionMethod == DataCollectionMethod.interview
    || a.dataCollectionMethod == DataCollectionMethod.mixedMethods

/-- Rule 4: expects multiple linear regression, correlation or another method;
`simpleLinearRegression` is refused. -/
def methodHandlesBoth (a : Answer) : Bool :=
  a.analysisMethod == AnalysisMethod.multipleLinearRegression
    || a.analysisMethod == AnalysisMethod.correlation
    || a.analysisMethod == AnalysisMethod.other

/-- Rule 5: expects that separate tests are not explicitly denied; `true` and missing are fine. -/
def eachFactorTested (a : Answer) : Bool :=
  missingOr a.partialTestUsed (fun b => b)

/-- Rule 6: expects that, if the method is correlation, a joint test is not explicitly denied;
`true` and missing are fine, and any other method meets this rule. -/
def correlationHasJointBasis (a : Answer) : Bool :=
  (!(a.analysisMethod == AnalysisMethod.correlation))
    || missingOr a.simultaneousTestUsed (fun b => b)

/-- Accepts exactly the answers that meet all six rules. -/
def accepts (a : Answer) : Bool :=
  rightDrivers a
    && enoughDrivers a
    && motivationMeasurable a
    && methodHandlesBoth a
    && eachFactorTested a
    && correlationHasJointBasis a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «sampleSize» := (450 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«multiplePlatforms»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«purposive»), «analysisMethod» := «AnalysisMethod».«other», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (368 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (60 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«convenience»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := false, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := false, «explainedVariance» := (79 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (96 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := none, «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«purposive»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«negative», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (73 / 2 : Rat) } : Answer),
   ({ «sampleSize» := (125 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«multiplePlatforms»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := none, «simultaneousTestUsed» := none, «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := true, «explainedVariance» := (379 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (92 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := none, «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := none, «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (307 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (120 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«multiplePlatforms»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«negative», «ratingSignificant» := false, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := false, «explainedVariance» := (19 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (275 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«mixedMethods», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := none, «analysisMethod» := «AnalysisMethod».«other», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«negative», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«negative», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (153 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (100 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«gojek»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«purposive»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (321 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (210 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«other»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«other»), «analysisMethod» := «AnalysisMethod».«other», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (236 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (320 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := true, «explainedVariance» := (63 / 2 : Rat) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «sampleSize» := (1800 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«appLogs», «platform» := some («Platform».«gojek»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (289 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (240 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«appLogs», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := true, «explainedVariance» := (347 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (5 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«interview», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«purposive»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«negative», «ratingSignificant» := false, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := false, «explainedVariance» := (457 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (6 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«mixedMethods», «platform» := some («Platform».«multiplePlatforms»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«convenience»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := true, «explainedVariance» := (90 : Rat) } : Answer),
   ({ «sampleSize» := (240 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«car», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (273 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (4 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«gojek»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«convenience»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := false, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := false, «combinedSignificant» := false, «explainedVariance» := (392 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (120 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«gojek»), «vehicleType» := «VehicleType».«car», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (293 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (460 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«multiplePlatforms»), «vehicleType» := «VehicleType».«both», «samplingMethod» := some («SamplingMethod».«random»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«negative», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (166 / 5 : Rat) } : Answer),
   ({ «sampleSize» := (4 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«interview», «platform» := some («Platform».«other»), «vehicleType» := «VehicleType».«motorcycleTaxi», «samplingMethod» := some («SamplingMethod».«other»), «analysisMethod» := «AnalysisMethod».«correlation», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«negative», «ratingSignificant» := false, «motivationEffectDirection» := «MotivationEffectDirection».«negative», «motivationSignificant» := false, «combinedSignificant» := false, «explainedVariance» := (613 / 10 : Rat) } : Answer),
   ({ «sampleSize» := (160 : Rat), «dataCollectionMethod» := «DataCollectionMethod».«questionnaire», «platform» := some («Platform».«grab»), «vehicleType» := «VehicleType».«both», «samplingMethod» := some («SamplingMethod».«purposive»), «analysisMethod» := «AnalysisMethod».«multipleLinearRegression», «partialTestUsed» := some (true), «simultaneousTestUsed» := some (true), «ratingEffectDirection» := «RatingEffectDirection».«positive», «ratingSignificant» := true, «motivationEffectDirection» := «MotivationEffectDirection».«positive», «motivationSignificant» := true, «combinedSignificant» := true, «explainedVariance» := (493 / 10 : Rat) } : Answer)]

/-- How much do customer ratings and work motivation affect the performance of online motorcycle taxi drivers? -/
def tried : Organum.Spec.Tried :=
  ⟨"How much do customer ratings and work motivation affect the performance of online motorcycle taxi drivers?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R18.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R18
