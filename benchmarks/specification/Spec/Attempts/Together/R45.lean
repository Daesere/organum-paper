import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R45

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


/-- country where the study was conducted -/
inductive «Country» where
  /-- Spain -/
  | «spain»
  /-- United Kingdom -/
  | «unitedKingdom»
  /-- United States -/
  | «unitedStates»
  /-- Germany -/
  | «germany»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- which gender group reported higher anxiety about using AI in future work -/
inductive «AnxietyGenderHigher» where
  /-- women -/
  | «women»
  /-- men -/
  | «men»
  /-- no difference -/
  | «noDifference»
  /-- not tested -/
  | «notTested»
  deriving DecidableEq, Repr

/-- which age group reported higher anxiety about using AI in future work -/
inductive «AnxietyAgeHigher» where
  /-- younger participants -/
  | «youngerParticipants»
  /-- older participants -/
  | «olderParticipants»
  /-- no difference -/
  | «noDifference»
  /-- not tested -/
  | «notTested»
  deriving DecidableEq, Repr

/-- position of AI anxiety within the correlation network -/
inductive «AnxietyNetworkPosition» where
  /-- central -/
  | «central»
  /-- peripheral -/
  | «peripheral»
  /-- not analyzed -/
  | «notAnalyzed»
  deriving DecidableEq, Repr

/-- type of empirical model proposed from the findings -/
inductive «ModelType» where
  /-- exploratory -/
  | «exploratory»
  /-- confirmatory -/
  | «confirmatory»
  /-- none proposed -/
  | «noneProposed»
  deriving DecidableEq, Repr

/-- A completed survey study of pre-service teachers measuring their AI-related attitudes, competencies, anxiety, and usage, analyzed with regression and network methods. -/
structure Answer where
  /-- number of pre-service teachers who completed the survey -/
  «sampleSize» : Rat
  /-- number of universities from which participants were recruited -/
  «numUniversities» : Option (Rat)
  /-- country where the study was conducted -/
  «country» : Option («Country»)
  /-- number of items in the survey instrument -/
  «numItems» : Option (Rat)
  /-- number of dimensions measured by the survey instrument -/
  «numDimensions» : Rat
  /-- whether confirmatory factor analysis was conducted on the instrument -/
  «cfaRun» : Option (Bool)
  /-- whether frequency of generative AI use was included as a predictor -/
  «usageFrequencyTested» : Bool
  /-- standardized regression coefficient (beta) of creativity predicting responsible AI use -/
  «creativityBeta» : Option (Rat)
  /-- standardized regression coefficient (beta) of digital flow predicting responsible AI use -/
  «digitalFlowBeta» : Option (Rat)
  /-- whether usage frequency made a unique positive contribution to responsible AI use -/
  «usageFreqUniquePositive» : Option (Bool)
  /-- which gender group reported higher anxiety about using AI in future work -/
  «anxietyGenderHigher» : Option («AnxietyGenderHigher»)
  /-- which age group reported higher anxiety about using AI in future work -/
  «anxietyAgeHigher» : Option («AnxietyAgeHigher»)
  /-- whether a correlation network analysis with hierarchical clustering was run -/
  «networkAnalysisRun» : Option (Bool)
  /-- position of AI anxiety within the correlation network -/
  «anxietyNetworkPosition» : Option («AnxietyNetworkPosition»)
  /-- type of empirical model proposed from the findings -/
  «modelType» : Option («ModelType»)
  deriving DecidableEq, Repr

/-- Rule 1: expects that frequency of use was included as a predictor. -/
def frequencyWasTested (a : Answer) : Bool :=
  a.usageFrequencyTested

/-- Rule 2: expects that the result for frequency is reported, whichever way it came out. -/
def frequencyResultReported (a : Answer) : Bool :=
  knownAnd a.usageFreqUniquePositive (fun _ => true)

/-- Rule 3: expects a coefficient, of any value, for creativity or for digital flow. -/
def somePredictorHasStrength (a : Answer) : Bool :=
  knownAnd a.creativityBeta (fun _ => true) || knownAnd a.digitalFlowBeta (fun _ => true)

/-- Rule 4: expects at least 60 participants. -/
def sampleLargeEnough (a : Answer) : Bool :=
  decide ((60 : Rat) ≤ a.sampleSize)

/-- Rule 5: expects from 3 to 20 dimensions. -/
def dimensionsWorkable (a : Answer) : Bool :=
  within 3 20 a.numDimensions

/-- Rule 6: expects at least ten participants per dimension. -/
def enoughPeoplePerDimension (a : Answer) : Bool :=
  decide ((10 : Rat) * a.numDimensions ≤ a.sampleSize)

/-- Rule 7: expects at least two items per dimension, if the item count is reported. -/
def enoughItemsPerDimension (a : Answer) : Bool :=
  missingOr a.numItems (fun n => decide ((2 : Rat) * a.numDimensions ≤ n))

/-- Rule 8: expects at most 150 items, if the item count is reported. -/
def surveyNotTooLong (a : Answer) : Bool :=
  missingOr a.numItems (fun n => decide (n ≤ (150 : Rat)))

/-- Accepts exactly the answers that meet all eight rules. -/
def accepts (a : Answer) : Bool :=
  frequencyWasTested a
    && frequencyResultReported a
    && somePredictorHasStrength a
    && sampleLargeEnough a
    && dimensionsWorkable a
    && enoughPeoplePerDimension a
    && enoughItemsPerDimension a
    && surveyNotTooLong a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «sampleSize» := (417 : Rat), «numUniversities» := some ((1 : Rat)), «country» := some («Country».«germany»), «numItems» := some ((35 : Rat)), «numDimensions» := (7 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((-3 / 25 : Rat)), «digitalFlowBeta» := some ((37 / 100 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«men»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«noDifference»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«central»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (315 : Rat), «numUniversities» := some ((3 : Rat)), «country» := some («Country».«unitedKingdom»), «numItems» := some ((44 : Rat)), «numDimensions» := (7 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((7 / 50 : Rat)), «digitalFlowBeta» := some ((37 / 100 : Rat)), «usageFreqUniquePositive» := some (true), «anxietyGenderHigher» := some («AnxietyGenderHigher».«noDifference»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«noDifference»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«central»), «modelType» := some («ModelType».«confirmatory») } : Answer),
   ({ «sampleSize» := (195 : Rat), «numUniversities» := some ((1 : Rat)), «country» := some («Country».«unitedStates»), «numItems» := some ((24 : Rat)), «numDimensions» := (4 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((31 / 100 : Rat)), «digitalFlowBeta» := some ((39 / 100 : Rat)), «usageFreqUniquePositive» := some (true), «anxietyGenderHigher» := some («AnxietyGenderHigher».«men»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (286 : Rat), «numUniversities» := some ((3 : Rat)), «country» := some («Country».«other»), «numItems» := some ((30 : Rat)), «numDimensions» := (6 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((21 / 50 : Rat)), «digitalFlowBeta» := some ((3 / 20 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«notTested»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«notTested»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (824 : Rat), «numUniversities» := some ((6 : Rat)), «country» := some («Country».«spain»), «numItems» := some ((48 : Rat)), «numDimensions» := (8 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((17 / 50 : Rat)), «digitalFlowBeta» := some ((13 / 50 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«youngerParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (305 : Rat), «numUniversities» := some ((3 : Rat)), «country» := some («Country».«unitedKingdom»), «numItems» := some ((40 : Rat)), «numDimensions» := (6 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((29 / 100 : Rat)), «digitalFlowBeta» := some ((11 / 50 : Rat)), «usageFreqUniquePositive» := some (true), «anxietyGenderHigher» := some («AnxietyGenderHigher».«men»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«youngerParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«notAnalyzed»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (612 : Rat), «numUniversities» := some ((8 : Rat)), «country» := some («Country».«unitedStates»), «numItems» := some ((56 : Rat)), «numDimensions» := (8 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((-1 / 20 : Rat)), «digitalFlowBeta» := some ((41 / 100 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«men»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«youngerParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«central»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (2096 : Rat), «numUniversities» := some ((23 : Rat)), «country» := some («Country».«unitedStates»), «numItems» := some ((72 : Rat)), «numDimensions» := (12 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((1 / 50 : Rat)), «digitalFlowBeta» := some ((-1 / 100 : Rat)), «usageFreqUniquePositive» := some (true), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«confirmatory») } : Answer),
   ({ «sampleSize» := (165 : Rat), «numUniversities» := some ((1 : Rat)), «country» := some («Country».«germany»), «numItems» := some ((28 : Rat)), «numDimensions» := (5 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((29 / 100 : Rat)), «digitalFlowBeta» := some ((21 / 100 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«notTested»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«notTested»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«noneProposed») } : Answer),
   ({ «sampleSize» := (731 : Rat), «numUniversities» := none, «country» := some («Country».«unitedStates»), «numItems» := some ((32 : Rat)), «numDimensions» := (7 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((51 / 100 : Rat)), «digitalFlowBeta» := some ((1 / 25 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«noDifference»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «sampleSize» := (28 : Rat), «numUniversities» := some ((2 : Rat)), «country» := some («Country».«other»), «numItems» := some ((144 : Rat)), «numDimensions» := (36 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((13 / 50 : Rat)), «digitalFlowBeta» := some ((7 / 20 : Rat)), «usageFreqUniquePositive» := some (true), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«central»), «modelType» := some («ModelType».«confirmatory») } : Answer),
   ({ «sampleSize» := (5 : Rat), «numUniversities» := some ((1 : Rat)), «country» := some («Country».«spain»), «numItems» := some ((28 : Rat)), «numDimensions» := (7 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((41 / 100 : Rat)), «digitalFlowBeta» := some ((7 / 25 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«notTested»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«notTested»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (210 : Rat), «numUniversities» := some ((1 : Rat)), «country» := some («Country».«unitedStates»), «numItems» := some ((30 : Rat)), «numDimensions» := (5 : Rat), «cfaRun» := some (false), «usageFrequencyTested» := true, «creativityBeta» := some ((27 / 100 : Rat)), «digitalFlowBeta» := some ((23 / 100 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«notTested»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«notTested»), «networkAnalysisRun» := some (false), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«notAnalyzed»), «modelType» := some («ModelType».«noneProposed») } : Answer),
   ({ «sampleSize» := (892 : Rat), «numUniversities» := some ((7 : Rat)), «country» := some («Country».«spain»), «numItems» := some ((45 : Rat)), «numDimensions» := (8 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := false, «creativityBeta» := some ((19 / 50 : Rat)), «digitalFlowBeta» := some ((6 / 25 : Rat)), «usageFreqUniquePositive» := none, «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«youngerParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (310 : Rat), «numUniversities» := some ((4 : Rat)), «country» := some («Country».«germany»), «numItems» := some ((40 : Rat)), «numDimensions» := (6 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := none, «digitalFlowBeta» := none, «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«youngerParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (330 : Rat), «numUniversities» := some ((3 : Rat)), «country» := some («Country».«spain»), «numItems» := some ((36 : Rat)), «numDimensions» := (6 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((31 / 100 : Rat)), «digitalFlowBeta» := some ((1 / 4 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (false), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«notAnalyzed»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (674 : Rat), «numUniversities» := some ((5 : Rat)), «country» := some («Country».«germany»), «numItems» := some ((42 : Rat)), «numDimensions» := (7 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := some ((11 / 50 : Rat)), «digitalFlowBeta» := some ((33 / 100 : Rat)), «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«noDifference»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (false), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«notAnalyzed»), «modelType» := some («ModelType».«confirmatory») } : Answer),
   ({ «sampleSize» := (1048 : Rat), «numUniversities» := some ((9 : Rat)), «country» := some («Country».«unitedStates»), «numItems» := some ((52 : Rat)), «numDimensions» := (9 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := none, «digitalFlowBeta» := none, «usageFreqUniquePositive» := none, «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«noDifference»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«central»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (340 : Rat), «numUniversities» := some ((4 : Rat)), «country» := some («Country».«spain»), «numItems» := some ((38 : Rat)), «numDimensions» := (6 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := false, «creativityBeta» := some ((8 / 25 : Rat)), «digitalFlowBeta» := some ((27 / 100 : Rat)), «usageFreqUniquePositive» := none, «anxietyGenderHigher» := some («AnxietyGenderHigher».«women»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«olderParticipants»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«peripheral»), «modelType» := some («ModelType».«exploratory») } : Answer),
   ({ «sampleSize» := (351 : Rat), «numUniversities» := some ((4 : Rat)), «country» := some («Country».«other»), «numItems» := some ((20 : Rat)), «numDimensions» := (2 : Rat), «cfaRun» := some (true), «usageFrequencyTested» := true, «creativityBeta» := none, «digitalFlowBeta» := none, «usageFreqUniquePositive» := some (false), «anxietyGenderHigher» := some («AnxietyGenderHigher».«notTested»), «anxietyAgeHigher» := some («AnxietyAgeHigher».«notTested»), «networkAnalysisRun» := some (true), «anxietyNetworkPosition» := some («AnxietyNetworkPosition».«notAnalyzed»), «modelType» := some («ModelType».«noneProposed») } : Answer)]

/-- What actually predicts whether future teachers use generative AI responsibly, rather than just using it often? -/
def tried : Organum.Spec.Tried :=
  ⟨"What actually predicts whether future teachers use generative AI responsibly, rather than just using it often?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R45.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Together.R45
