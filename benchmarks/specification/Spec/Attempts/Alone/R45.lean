import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R45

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

/-- Too few people for a regression with several predictors: nothing reliable can come out.
    Ordinary is 150 and more, about 50 is hopeless. -/
def sampleTooSmall (a : Answer) : Bool :=
  decide (a.sampleSize < 60)

/-- "Rather than just using it often" is half of the question: without frequency
    among the predictors the contrast is absent. -/
def frequencyNotTested (a : Answer) : Bool :=
  !a.usageFrequencyTested

/-- Frequency was tested, but what came out is withheld: the very point asked about is missing. -/
def frequencyResultMissing (a : Answer) : Bool :=
  missing a.usageFreqUniquePositive

/-- No result for any other predictor: "what actually predicts" stays unanswered. -/
def noPredictorResult (a : Answer) : Bool :=
  (missing a.creativityBeta) && (missing a.digitalFlowBeta)

/-- With one or two dimensions, responsible use and several distinct predictors
    cannot be told apart. -/
def tooFewDimensions (a : Answer) : Bool :=
  decide (a.numDimensions < 3)

/-- A handful of questions cannot measure several constructs. -/
def tooFewItems (a : Answer) : Bool :=
  !(ifStated a.numItems (fun n => decide (n ≥ 8)))

/-- About one question per dimension or fewer: the measurement has no sound basis. -/
def itemsDoNotCoverDimensions (a : Answer) : Bool :=
  !(ifStated a.numItems (fun n => decide (n ≥ a.numDimensions * (3/2 : Rat))))

/-- Fewer people than questions: hopelessly overfitted. -/
def fewerPeopleThanItems (a : Answer) : Bool :=
  !(ifStated a.numItems (fun n => decide (a.sampleSize ≥ n)))

/-- No university at all, or more universities than participants: impossible. -/
def impossibleUniversities (a : Answer) : Bool :=
  !(ifStated a.numUniversities (fun u => (decide (u ≥ 1)) && (decide (u ≤ a.sampleSize))))

/-- Where the people came from, how long the questionnaire was, whether it was
    validated and how it was analysed: with four of these missing the person
    cannot judge what the study is. -/
def cannotTellWhatItIs (a : Answer) : Bool :=
  decide (howMany [
    missing a.numUniversities,
    missing a.country,
    missing a.numItems,
    missing a.cfaRun,
    missing a.networkAnalysisRun
  ] ≥ 4)

/-- A standardized beta beyond 1 in size casts doubt on the analysis. -/
def betaImplausible (a : Answer) : Bool :=
  (!(ifStated a.creativityBeta (fun b => within (-1) 1 b))) ||
  (!(ifStated a.digitalFlowBeta (fun b => within (-1) 1 b)))

/-- Few dimensions, or barely two questions for each. -/
def thinInstrument (a : Answer) : Bool :=
  (decide (a.numDimensions < 4)) ||
  (!(ifStated a.numItems (fun n => decide (n ≥ a.numDimensions * (5/2 : Rat)))))

/-- A network position is reported although no network was run. -/
def networkContradiction (a : Answer) : Bool :=
  (a.networkAnalysisRun == some false) &&
  (stated a.anxietyNetworkPosition (fun p => (p == .central) || (p == .peripheral)))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (decide (a.sampleSize < 100), 2),
    (thinInstrument a, 1),
    (a.cfaRun == some false, 1),
    ((missing a.creativityBeta) || (missing a.digitalFlowBeta), 1),
    (betaImplausible a, 2),
    (networkContradiction a, 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(sampleTooSmall a)) &&
  (!(frequencyNotTested a)) &&
  (!(frequencyResultMissing a)) &&
  (!(noPredictorResult a)) &&
  (!(tooFewDimensions a)) &&
  (!(tooFewItems a)) &&
  (!(itemsDoNotCoverDimensions a)) &&
  (!(fewerPeopleThanItems a)) &&
  (!(impossibleUniversities a)) &&
  (!(cannotTellWhatItIs a)) &&
  (!(tooManyWeaknesses a))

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
  ⟨"What actually predicts whether future teachers use generative AI responsibly, rather than just using it often?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R45.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R45
