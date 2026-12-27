import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R25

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


/-- Moisture level used to process the walnut textured vegetable protein -/
inductive «MoistureCondition» where
  /-- high moisture -/
  | «highMoisture»
  /-- low moisture -/
  | «lowMoisture»
  /-- unspecified -/
  | «unspecified»
  deriving DecidableEq, Repr

/-- Evaluation method used to rank overall quality across formulations -/
inductive «RankingMethod» where
  /-- grey relational analysis -/
  | «greyRelationalAnalysis»
  /-- principal component analysis -/
  | «principalComponentAnalysis»
  /-- weighted scoring -/
  | «weightedScoring»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Shaping agent formulation that achieved the highest overall quality -/
inductive «BestFormulation» where
  /-- CMC alone -/
  | «cmcAlone»
  /-- SA alone -/
  | «saAlone»
  /-- CMC and SA blend -/
  | «cmcAndSaBlend»
  /-- other agent or blend -/
  | «otherAgentOrBlend»
  deriving DecidableEq, Repr

/-- Predominant molecular force stabilizing the gel network in the best formulation -/
inductive «KeyStructuralForce» where
  /-- disulfide bonds -/
  | «disulfideBonds»
  /-- hydrogen bonds -/
  | «hydrogenBonds»
  /-- hydrophobic interactions -/
  | «hydrophobicInteractions»
  /-- electrostatic interactions -/
  | «electrostaticInteractions»
  deriving DecidableEq, Repr

/-- A completed evaluation comparing different natural shaping agents added to walnut textured vegetable protein, reporting their quality scores, functional properties, structural features, and flavor characteristics. -/
structure Answer where
  /-- Number of natural shaping agents evaluated in the initial screening -/
  «agentsEvaluatedCount» : Rat
  /-- Moisture level used to process the walnut textured vegetable protein -/
  «moistureCondition» : Option («MoistureCondition»)
  /-- Evaluation method used to rank overall quality across formulations -/
  «rankingMethod» : Option («RankingMethod»)
  /-- Whether sensory evaluation was included in the overall quality assessment -/
  «includedSensoryEvaluation» : Bool
  /-- Number of top-performing formulations selected for detailed comparison -/
  «topGroupsCompared» : Option (Rat)
  /-- Shaping agent formulation that achieved the highest overall quality -/
  «bestFormulation» : «BestFormulation»
  /-- Highest overall quality score achieved (grey relational coefficient) -/
  «highestQualityScore» : Rat
  /-- Measured texturization degree of the best-performing formulation -/
  «texturizationDegree» : Rat
  /-- Whether quality differences among the compared formulations were statistically significant (P < 0.05) -/
  «statisticallySignificantDifferences» : Bool
  /-- Water-holding capacity of the best-performing formulation in g/g -/
  «waterHoldingCapacity» : Rat
  /-- Oil-holding capacity of the best-performing formulation in g/g -/
  «oilHoldingCapacity» : Rat
  /-- Predominant molecular force stabilizing the gel network in the best formulation -/
  «keyStructuralForce» : Option («KeyStructuralForce»)
  /-- Whether thermal stability improved in the best-performing formulation -/
  «thermalStabilityImproved» : Option (Bool)
  /-- Whether umami flavor intensity increased in the best-performing formulation -/
  «umamiEnhanced» : Option (Bool)
  /-- Whether aftertaste intensity increased in the best-performing formulation -/
  «aftertasteEnhanced» : Option (Bool)
  deriving DecidableEq, Repr

/-- Rule 1: expects between 3 and 40 agents evaluated in the screening. -/
def agentsCountOk (a : Answer) : Bool :=
  within 3 40 a.agentsEvaluatedCount

/-- Rule 2: expects between 2 and 12 top formulations compared, or no number given. -/
def topGroupsOk (a : Answer) : Bool :=
  missingOr a.topGroupsCompared (fun n => within 2 12 n)

/-- Rule 3: expects some evidence of taste: a sensory evaluation, or a umami or
aftertaste result that is given, in either direction. -/
def tasteEvidenceOk (a : Answer) : Bool :=
  a.includedSensoryEvaluation || a.umamiEnhanced.isSome || a.aftertasteEnhanced.isSome

/-- Part of rule 4: expects the moisture condition to be given as high or low moisture. -/
def moistureStated (a : Answer) : Bool :=
  a.moistureCondition == some MoistureCondition.highMoisture ||
    a.moistureCondition == some MoistureCondition.lowMoisture

/-- Rule 4: expects a ranking method of any kind; if it is missing, expects a sensory
evaluation, a number of top formulations and a stated moisture condition. -/
def rankingBasisOk (a : Answer) : Bool :=
  a.rankingMethod.isSome ||
    (a.includedSensoryEvaluation && a.topGroupsCompared.isSome && moistureStated a)

/-- Part of rule 5: expects a score greater than 0 and at most 1. -/
def scoreInGreyRange (a : Answer) : Bool :=
  decide (0 < a.highestQualityScore) && decide (a.highestQualityScore ≤ 1)

/-- Rule 5: expects a score in the grey relational range when the method is grey
relational analysis or missing; any score is fine for the other methods. -/
def qualityScoreOk (a : Answer) : Bool :=
  knownAnd a.rankingMethod (fun m => !(m == RankingMethod.greyRelationalAnalysis)) ||
    scoreInGreyRange a

/-- Rule 6: expects a texturization degree between 0.4 and 6. -/
def texturizationOk (a : Answer) : Bool :=
  within (2/5 : Rat) 6 a.texturizationDegree

/-- Rule 7, water: expects a water-holding capacity between 0.3 and 15 g/g. -/
def waterHoldingOk (a : Answer) : Bool :=
  within (3/10 : Rat) 15 a.waterHoldingCapacity

/-- Rule 7, oil: expects an oil-holding capacity between 0.1 and 10 g/g. -/
def oilHoldingOk (a : Answer) : Bool :=
  within (1/10 : Rat) 10 a.oilHoldingCapacity

/-- Accepts an answer exactly when it meets all seven rules. -/
def accepts (a : Answer) : Bool :=
  agentsCountOk a &&
  topGroupsOk a &&
  tasteEvidenceOk a &&
  rankingBasisOk a &&
  qualityScoreOk a &&
  texturizationOk a &&
  waterHoldingOk a &&
  oilHoldingOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (883 / 1000 : Rat), «texturizationDegree» := (183 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (189 / 50 : Rat), «oilHoldingCapacity» := (121 / 50 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((4 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (79 / 100 : Rat), «texturizationDegree» := (81 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (97 / 20 : Rat), «oilHoldingCapacity» := (291 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (5 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAndSaBlend», «highestQualityScore» := (927 / 1000 : Rat), «texturizationDegree» := (251 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (247 / 50 : Rat), «oilHoldingCapacity» := (59 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«disulfideBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((2 : Rat)), «bestFormulation» := «BestFormulation».«saAlone», «highestQualityScore» := (18 / 25 : Rat), «texturizationDegree» := (149 / 100 : Rat), «statisticallySignificantDifferences» := false, «waterHoldingCapacity» := (98 / 25 : Rat), «oilHoldingCapacity» := (66 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((4 : Rat)), «bestFormulation» := «BestFormulation».«saAlone», «highestQualityScore» := (887 / 1000 : Rat), «texturizationDegree» := (107 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (461 / 100 : Rat), «oilHoldingCapacity» := (99 / 50 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«electrostaticInteractions»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (8 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAndSaBlend», «highestQualityScore» := (87 / 100 : Rat), «texturizationDegree» := (97 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (271 / 50 : Rat), «oilHoldingCapacity» := (92 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«disulfideBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (3 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«saAlone», «highestQualityScore» := (61 / 100 : Rat), «texturizationDegree» := (61 / 50 : Rat), «statisticallySignificantDifferences» := false, «waterHoldingCapacity» := (53 / 20 : Rat), «oilHoldingCapacity» := (47 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrophobicInteractions»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (5 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (863 / 1000 : Rat), «texturizationDegree» := (189 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (197 / 50 : Rat), «oilHoldingCapacity» := (243 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := false, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (423 / 500 : Rat), «texturizationDegree» := (221 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (439 / 100 : Rat), «oilHoldingCapacity» := (231 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrophobicInteractions»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAndSaBlend», «highestQualityScore» := (459 / 500 : Rat), «texturizationDegree» := (121 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (451 / 100 : Rat), «oilHoldingCapacity» := (56 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«disulfideBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «agentsEvaluatedCount» := (4 : Rat), «moistureCondition» := some («MoistureCondition».«unspecified»), «rankingMethod» := some («RankingMethod».«other»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((2 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (33 / 50 : Rat), «texturizationDegree» := (67 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (161 / 50 : Rat), «oilHoldingCapacity» := (209 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (6 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (4 / 5 : Rat), «texturizationDegree» := (169 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (237 / 50 : Rat), «oilHoldingCapacity» := (31 / 10 : Rat), «keyStructuralForce» := none, «thermalStabilityImproved» := none, «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (10 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((5 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (91 / 100 : Rat), «texturizationDegree» := (109 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (156 / 25 : Rat), «oilHoldingCapacity» := (87 / 20 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«disulfideBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (4 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((4 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (901 / 1000 : Rat), «texturizationDegree» := (62 / 25 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (483 / 100 : Rat), «oilHoldingCapacity» := (113 / 50 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrophobicInteractions»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (7 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«saAlone», «highestQualityScore» := (77 / 100 : Rat), «texturizationDegree» := (161 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (43 / 10 : Rat), «oilHoldingCapacity» := (139 / 50 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrophobicInteractions»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := none, «aftertasteEnhanced» := none } : Answer),
   ({ «agentsEvaluatedCount» := (8 : Rat), «moistureCondition» := some («MoistureCondition».«lowMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (891 / 1000 : Rat), «texturizationDegree» := (97 / 50 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (193 / 50 : Rat), «oilHoldingCapacity» := (237 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrophobicInteractions»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (1 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((1 : Rat)), «bestFormulation» := «BestFormulation».«cmcAlone», «highestQualityScore» := (39 / 50 : Rat), «texturizationDegree» := (39 / 25 : Rat), «statisticallySignificantDifferences» := false, «waterHoldingCapacity» := (21 / 5 : Rat), «oilHoldingCapacity» := (11 / 4 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (false), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (5 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«other»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((3 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (71 / 100 : Rat), «texturizationDegree» := (29 / 20 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (97 / 25 : Rat), «oilHoldingCapacity» := (63 / 25 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer),
   ({ «agentsEvaluatedCount» := (10 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«greyRelationalAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((6 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (823 / 1000 : Rat), «texturizationDegree» := (49 / 25 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (387 / 100 : Rat), «oilHoldingCapacity» := (127 / 50 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«disulfideBonds»), «thermalStabilityImproved» := some (false), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (true) } : Answer),
   ({ «agentsEvaluatedCount» := (9 : Rat), «moistureCondition» := some («MoistureCondition».«highMoisture»), «rankingMethod» := some («RankingMethod».«principalComponentAnalysis»), «includedSensoryEvaluation» := true, «topGroupsCompared» := some ((4 : Rat)), «bestFormulation» := «BestFormulation».«otherAgentOrBlend», «highestQualityScore» := (112 / 125 : Rat), «texturizationDegree» := (229 / 100 : Rat), «statisticallySignificantDifferences» := true, «waterHoldingCapacity» := (119 / 25 : Rat), «oilHoldingCapacity» := (209 / 100 : Rat), «keyStructuralForce» := some («KeyStructuralForce».«hydrogenBonds»), «thermalStabilityImproved» := some (true), «umamiEnhanced» := some (true), «aftertasteEnhanced» := some (false) } : Answer)]

/-- Which natural shaping agents work best to improve the texture and overall quality of walnut-based textured vegetable protein? -/
def tried : Organum.Spec.Tried :=
  ⟨"Which natural shaping agents work best to improve the texture and overall quality of walnut-based textured vegetable protein?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R25.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 9 := by decide +kernel

end Organum.Spec.Attempts.Together.R25
