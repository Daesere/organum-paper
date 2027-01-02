import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R25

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

/-- Fewer than two agents: "which works best" has no comparison at all. -/
def tooFewAgents (a : Answer) : Bool :=
  decide (a.agentsEvaluatedCount < 2)

/-- An implausible number of agents for a real screening in one food product. -/
def absurdAgentCount (a : Answer) : Bool :=
  decide (a.agentsEvaluatedCount > 30)

/-- A number of agents or formulations that is not whole cannot be a count. -/
def brokenCount (a : Answer) : Bool :=
  (!(a.agentsEvaluatedCount.den == 1)) ||
  (!(ifStated a.topGroupsCompared (fun n => n.den == 1)))

/-- Only one (or no) formulation examined in detail: the promised comparison is absent. -/
def noDetailedComparison (a : Answer) : Bool :=
  !(ifStated a.topGroupsCompared (fun n => decide (n ≥ 2)))

/-- Far more "top" formulations than any detailed comparison could hold. -/
def absurdTopGroups (a : Answer) : Bool :=
  !(ifStated a.topGroupsCompared (fun n => decide (n ≤ 30)))

/-- The winner is not named, so the person cannot learn which agent to use. -/
def winnerNotNamed (a : Answer) : Bool :=
  a.bestFormulation == .otherAgentOrBlend

/-- A best score of almost zero singles out no good formulation. -/
def scoreAtFloor (a : Answer) : Bool :=
  decide (a.highestQualityScore < (3/20 : Rat))

/-- Another stated ranking method may use its own scale, such as 0 to 100. -/
def otherScalePossible (a : Answer) : Bool :=
  stated a.rankingMethod (fun m => !(m == .greyRelationalAnalysis))

/-- A grey relational score cannot exceed 1; on other scales 100 is the limit. -/
def scoreImpossible (a : Answer) : Bool :=
  if otherScalePossible a then
    decide (a.highestQualityScore > 100)
  else
    decide (a.highestQualityScore > (101/100 : Rat))

/-- Far below 1 there is no fibrous texture; far above the usual range it is not credible. -/
def textureUnusable (a : Answer) : Bool :=
  !(within (3/5 : Rat) (5 : Rat) a.texturizationDegree)

/-- Holds practically no water, or as much as a superabsorbent: not a textured protein. -/
def waterUnusable (a : Answer) : Bool :=
  !(within (2/5 : Rat) (13 : Rat) a.waterHoldingCapacity)

/-- Holds practically no oil, or an incredible amount. -/
def oilUnusable (a : Answer) : Bool :=
  !(within (3/25 : Rat) (9 : Rat) a.oilHoldingCapacity)

/-- The moisture level is missing or explicitly not specified. -/
def moistureUnknown (a : Answer) : Bool :=
  !(stated a.moistureCondition (fun m => !(m == .unspecified)))

/-- Processing, ranking and extent of the comparison are all unknown:
    the person cannot tell what was done. -/
def studyUnclear (a : Answer) : Bool :=
  decide (howMany [
    moistureUnknown a,
    missing a.rankingMethod,
    missing a.topGroupsCompared
  ] ≥ 3)

/-- Most of what the answer promises to report is absent: too thin to use. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.moistureCondition,
    missing a.rankingMethod,
    missing a.topGroupsCompared,
    missing a.keyStructuralForce,
    missing a.thermalStabilityImproved,
    missing a.umamiEnhanced,
    missing a.aftertasteEnhanced
  ] ≥ 5)

/-- Weaknesses that are forgiven alone and only count when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- a very narrow choice of agents
    (decide (a.agentsEvaluatedCount < 3), 1),
    -- unclear which kind of product the result holds for
    (moistureUnknown a, 1),
    -- unclear how "best" was decided
    (missing a.rankingMethod, 1),
    -- overall quality of a food without tasting
    ((!(a.includedSensoryEvaluation)), 1),
    -- score and texture both sit at the bottom of their scales
    (((decide (a.highestQualityScore < (9/20 : Rat))) &&
      (decide (a.texturizationDegree < (21/20 : Rat)))), 1),
    -- all the promised structural and flavour findings are absent
    (((missing a.keyStructuralForce) && (missing a.thermalStabilityImproved) &&
      (missing a.umamiEnhanced) && (missing a.aftertasteEnhanced)), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(tooFewAgents a)) &&
  (!(absurdAgentCount a)) &&
  (!(brokenCount a)) &&
  (!(noDetailedComparison a)) &&
  (!(absurdTopGroups a)) &&
  (!(winnerNotNamed a)) &&
  (!(scoreAtFloor a)) &&
  (!(scoreImpossible a)) &&
  (!(textureUnusable a)) &&
  (!(waterUnusable a)) &&
  (!(oilUnusable a)) &&
  (!(studyUnclear a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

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
  ⟨"Which natural shaping agents work best to improve the texture and overall quality of walnut-based textured vegetable protein?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R25.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R25
