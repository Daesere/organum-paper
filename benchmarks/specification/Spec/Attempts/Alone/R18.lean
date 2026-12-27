import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R18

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

/-- Car drivers are another group with other costs, earnings and work. If cars and
motorcycles are pooled, nothing can be said about motorcycle taxi drivers. -/
def wrongDrivers (a : Answer) : Bool :=
  !(a.vehicleType == .motorcycleTaxi)

/-- Work motivation is a state of mind: someone has to ask the driver. App logs alone
do not contain it, so one of the two factors was never measured. -/
def motivationNotMeasured (a : Answer) : Bool :=
  a.dataCollectionMethod == .appLogs

/-- With fewer than about 30 drivers a model with two predictors shows nothing
that this person could cite or act on. -/
def tooFewDrivers (a : Answer) : Bool :=
  decide (a.sampleSize < 30)

/-- The method looks at one factor at a time. -/
def oneFactorAtATime (a : Answer) : Bool :=
  (a.analysisMethod == .simpleLinearRegression) || (a.analysisMethod == .correlation)

/-- One factor at a time and no joint test reported: the effects cannot be separated
and the claim about both factors together has no support. -/
def noJointAnalysis (a : Answer) : Bool :=
  (oneFactorAtATime a) && (!(a.simultaneousTestUsed == some true))

/-- A share of explained variance outside 0 to 100 percent is impossible. -/
def impossibleVariance (a : Answer) : Bool :=
  !(within 0 100 a.explainedVariance)

/-- Facts that say who was studied and how the claims were tested. -/
def missingFacts (a : Answer) : Nat :=
  howMany [
    missing a.platform,
    missing a.samplingMethod,
    missing a.partialTestUsed,
    missing a.simultaneousTestUsed
  ]

/-- All of these facts are missing: the reader cannot tell what the study rests on. -/
def tooMuchUnstated (a : Answer) : Bool :=
  decide (missingFacts a ≥ 4)

/-- Weaknesses that are forgiven alone. Results, platform and way of sampling
never count. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a thin sample for two predictors: usable only if the analysis is sound
    (decide (a.sampleSize < 50), 2),
    -- interviews give less uniform scores than a questionnaire
    (a.dataCollectionMethod == .interview, 1),
    -- association or single-factor models, even with a joint test
    (oneFactorAtATime a, 2),
    -- significance is claimed although neither kind of test was run
    ((a.partialTestUsed == some false) && (a.simultaneousTestUsed == some false), 2),
    -- nearly everything explained: the same thing was probably measured twice
    (decide (a.explainedVariance > 97), 2),
    -- most of the reporting details are missing
    (decide (missingFacts a ≥ 3), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(wrongDrivers a))
  && (!(motivationNotMeasured a))
  && (!(tooFewDrivers a))
  && (!(noJointAnalysis a))
  && (!(impossibleVariance a))
  && (!(tooMuchUnstated a))
  && (decide (weaknesses a < 4))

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
  ⟨"How much do customer ratings and work motivation affect the performance of online motorcycle taxi drivers?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R18.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R18
