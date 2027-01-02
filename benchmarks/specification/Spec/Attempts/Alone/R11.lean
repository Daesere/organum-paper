import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R11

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


/-- Type of clinical sample analyzed for miR-545-3p expression -/
inductive «SampleType» where
  /-- plasma -/
  | «plasma»
  /-- serum -/
  | «serum»
  /-- whole blood -/
  | «wholeBlood»
  /-- tracheal aspirate -/
  | «trachealAspirate»
  deriving DecidableEq, Repr

/-- Laboratory method used to measure RNA expression levels -/
inductive «ExpressionMethod» where
  /-- RT-qPCR -/
  | «rtQpcr»
  /-- RNA sequencing -/
  | «rnaSequencing»
  /-- microarray -/
  | «microarray»
  /-- digital PCR -/
  | «digitalPcr»
  deriving DecidableEq, Repr

/-- Direction of miR-545-3p level change in NRDS compared with controls -/
inductive «ExpressionDirection» where
  /-- downregulated in NRDS -/
  | «downregulatedInNrds»
  /-- upregulated in NRDS -/
  | «upregulatedInNrds»
  /-- no difference -/
  | «noDifference»
  deriving DecidableEq, Repr

/-- In vitro cell model used to test inflammatory epithelial injury -/
inductive «CellModel» where
  /-- LPS-treated A549 cells -/
  | «lpsTreatedA549Cells»
  /-- BEAS-2B cells -/
  | «beas2bCells»
  /-- primary alveolar cells -/
  | «primaryAlveolarCells»
  /-- no cell model -/
  | «noCellModel»
  deriving DecidableEq, Repr

/-- Assay used to measure cell viability in the inflammation model -/
inductive «ViabilityAssay» where
  /-- CCK-8 -/
  | «cck8»
  /-- MTT -/
  | «mtt»
  /-- LDH release -/
  | «ldhRelease»
  /-- not measured -/
  | «notMeasured»
  deriving DecidableEq, Repr

/-- A completed clinical and laboratory study evaluating miR-545-3p expression, its diagnostic and prognostic accuracy, and its inflammatory mechanism in preterm neonates with NRDS. -/
structure Answer where
  /-- Number of preterm neonates with NRDS enrolled in the study -/
  «nrdsCount» : Rat
  /-- Number of preterm neonates without NRDS enrolled as controls -/
  «controlCount» : Rat
  /-- Type of clinical sample analyzed for miR-545-3p expression -/
  «sampleType» : «SampleType»
  /-- Laboratory method used to measure RNA expression levels -/
  «expressionMethod» : «ExpressionMethod»
  /-- Direction of miR-545-3p level change in NRDS compared with controls -/
  «expressionDirection» : «ExpressionDirection»
  /-- ROC area under the curve for diagnosing NRDS using miR-545-3p -/
  «diagnosticAuc» : Rat
  /-- Odds ratio from logistic regression for miR-545-3p and NRDS diagnosis -/
  «diagnosticOr» : Option (Rat)
  /-- ROC area under the curve for predicting non-survival in NRDS using miR-545-3p -/
  «prognosticAuc» : Rat
  /-- Odds ratio from logistic regression for miR-545-3p and non-survival in NRDS -/
  «prognosticOr» : Option (Rat)
  /-- Whether miR-545-3p expression was correlated with clinical severity scores such as LUS or SNAPPE-II -/
  «correlatedWithSeverityScores» : Option (Bool)
  /-- In vitro cell model used to test inflammatory epithelial injury -/
  «cellModel» : Option («CellModel»)
  /-- Whether a dual-luciferase reporter assay was performed to test direct target binding -/
  «luciferaseAssayDone» : Option (Bool)
  /-- Assay used to measure cell viability in the inflammation model -/
  «viabilityAssay» : Option («ViabilityAssay»)
  /-- Whether overexpressing the target gene reversed miR-545-3p effects on cell viability and inflammatory factors -/
  «targetReversesEffects» : Option (Bool)
  deriving DecidableEq, Repr

/-- The person asks about blood levels: airway fluid is a different sample. -/
def notBlood (a : Answer) : Bool :=
  a.sampleType == .trachealAspirate

/-- Too few babies with NRDS: neither diagnosis nor, above all, survival
    (only a handful of deaths) can be judged. -/
def tooFewPatients (a : Answer) : Bool :=
  decide (a.nrdsCount < 18)

/-- Too few preterm babies without NRDS: no usable comparison group. -/
def tooFewControls (a : Answer) : Bool :=
  decide (a.controlCount < 12)

/-- Group sizes that no such study could ever reach. -/
def impossibleSize (a : Answer) : Bool :=
  (decide (a.nrdsCount > 100000)) || (decide (a.controlCount > 100000))

/-- An area under the curve outside 0 to 1 is no measurement of diagnosis. -/
def diagnosticAucUnusable (a : Answer) : Bool :=
  !(within 0 1 a.diagnosticAuc)

/-- The same for the survival part. -/
def prognosticAucUnusable (a : Answer) : Bool :=
  !(within 0 1 a.prognosticAuc)

/-- So many facts about what was done are missing that the study
    cannot be judged. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.diagnosticOr,
    missing a.prognosticOr,
    missing a.correlatedWithSeverityScores,
    missing a.cellModel,
    missing a.luciferaseAssayDone,
    missing a.viabilityAssay,
    missing a.targetReversesEffects
  ] ≥ 5)

/-- No laboratory support at all: no cell model and no binding test. -/
def noLaboratoryPart (a : Answer) : Bool :=
  ((missing a.cellModel) || (a.cellModel == some .noCellModel))
    && (!(a.luciferaseAssayDone == some true))

/-- An odds ratio of zero or below makes no sense. -/
def oddsRatioSenseless (a : Answer) : Bool :=
  (!(ifStated a.diagnosticOr (fun r => decide (r > 0))))
    || (!(ifStated a.prognosticOr (fun r => decide (r > 0))))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- small groups: survival rests on a handful of deaths, or few controls
    ((decide (a.nrdsCount < 25)) || (decide (a.controlCount < 18)), 2),
    -- no regression support for either question
    ((missing a.diagnosticOr) && (missing a.prognosticOr), 1),
    -- nothing on the mechanism
    (noLaboratoryPart a, 1),
    -- no difference in level, yet an excellent diagnostic accuracy
    ((a.expressionDirection == .noDifference)
      && (decide (a.diagnosticAuc ≥ (17/20 : Rat))), 1),
    -- impossible regression result
    (oddsRatioSenseless a, 2)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(notBlood a))
    && (!(tooFewPatients a))
    && (!(tooFewControls a))
    && (!(impossibleSize a))
    && (!(diagnosticAucUnusable a))
    && (!(prognosticAucUnusable a))
    && (!(tooMuchMissing a))
    && (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «nrdsCount» := (450 : Rat), «controlCount» := (300 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (157 / 250 : Rat), «diagnosticOr» := some ((663 / 500 : Rat)), «prognosticAuc» := (114 / 125 : Rat), «prognosticOr» := some ((941 / 250 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (210 : Rat), «controlCount» := (175 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«rnaSequencing», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (391 / 500 : Rat), «diagnosticOr» := some ((1157 / 500 : Rat)), «prognosticAuc» := (769 / 1000 : Rat), «prognosticOr» := some ((1987 / 1000 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«beas2bCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«ldhRelease»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (42 : Rat), «controlCount» := (38 : Rat), «sampleType» := «SampleType».«serum», «expressionMethod» := «ExpressionMethod».«digitalPcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (39 / 50 : Rat), «diagnosticOr» := some ((12 / 25 : Rat)), «prognosticAuc» := (16 / 25 : Rat), «prognosticOr» := some ((18 / 25 : Rat)), «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«beas2bCells»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«ldhRelease»), «targetReversesEffects» := some (false) } : Answer),
   ({ «nrdsCount» := (142 : Rat), «controlCount» := (96 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (863 / 1000 : Rat), «diagnosticOr» := some ((451 / 1000 : Rat)), «prognosticAuc» := (791 / 1000 : Rat), «prognosticOr» := some ((539 / 1000 : Rat)), «correlatedWithSeverityScores» := none, «cellModel» := some («CellModel».«beas2bCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«mtt»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (174 : Rat), «controlCount» := (120 : Rat), «sampleType» := «SampleType».«serum», «expressionMethod» := «ExpressionMethod».«digitalPcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (161 / 200 : Rat), «diagnosticOr» := some ((17 / 25 : Rat)), «prognosticAuc» := (437 / 500 : Rat), «prognosticOr» := some ((79 / 200 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«primaryAlveolarCells»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (58 : Rat), «controlCount» := (54 : Rat), «sampleType» := «SampleType».«serum», «expressionMethod» := «ExpressionMethod».«rnaSequencing», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (79 / 100 : Rat), «diagnosticOr» := some ((109 / 50 : Rat)), «prognosticAuc» := (37 / 50 : Rat), «prognosticOr» := some ((48 / 25 : Rat)), «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«ldhRelease»), «targetReversesEffects» := some (false) } : Answer),
   ({ «nrdsCount» := (75 : Rat), «controlCount» := (70 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«digitalPcr», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (21 / 25 : Rat), «diagnosticOr» := some ((73 / 25 : Rat)), «prognosticAuc» := (79 / 100 : Rat), «prognosticOr» := some ((241 / 100 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«beas2bCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«mtt»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (156 : Rat), «controlCount» := (110 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«digitalPcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (847 / 1000 : Rat), «diagnosticOr» := some ((72 / 125 : Rat)), «prognosticAuc» := (813 / 1000 : Rat), «prognosticOr» := some ((621 / 1000 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«primaryAlveolarCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«mtt»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (98 : Rat), «controlCount» := (74 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (457 / 500 : Rat), «diagnosticOr» := none, «prognosticAuc» := (401 / 500 : Rat), «prognosticOr» := none, «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«primaryAlveolarCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (320 : Rat), «controlCount» := (240 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«rnaSequencing», «expressionDirection» := «ExpressionDirection».«noDifference», «diagnosticAuc» := (64 / 125 : Rat), «diagnosticOr» := some ((122 / 125 : Rat)), «prognosticAuc» := (417 / 500 : Rat), «prognosticOr» := some ((231 / 500 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«primaryAlveolarCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«ldhRelease»), «targetReversesEffects» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «nrdsCount» := (80 : Rat), «controlCount» := (6 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«microarray», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (79 / 100 : Rat), «diagnosticOr» := none, «prognosticAuc» := (3 / 4 : Rat), «prognosticOr» := some ((13 / 25 : Rat)), «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«noCellModel»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«notMeasured»), «targetReversesEffects» := some (false) } : Answer),
   ({ «nrdsCount» := (134 : Rat), «controlCount» := (86 : Rat), «sampleType» := «SampleType».«trachealAspirate», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (887 / 1000 : Rat), «diagnosticOr» := some ((193 / 500 : Rat)), «prognosticAuc» := (829 / 1000 : Rat), «prognosticOr» := some ((123 / 250 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (240 : Rat), «controlCount» := (215 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (83 / 100 : Rat), «diagnosticOr» := some ((41 / 100 : Rat)), «prognosticAuc» := (39 / 50 : Rat), «prognosticOr» := some ((49 / 100 : Rat)), «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«noCellModel»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«notMeasured»), «targetReversesEffects» := some (false) } : Answer),
   ({ «nrdsCount» := (2 : Rat), «controlCount» := (120 : Rat), «sampleType» := «SampleType».«serum», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (7 / 8 : Rat), «diagnosticOr» := none, «prognosticAuc» := (1 : Rat), «prognosticOr» := none, «correlatedWithSeverityScores» := none, «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«mtt»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (10 : Rat), «controlCount» := (10 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«rnaSequencing», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (37 / 50 : Rat), «diagnosticOr» := none, «prognosticAuc» := (17 / 25 : Rat), «prognosticOr» := none, «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«notMeasured»), «targetReversesEffects» := some (false) } : Answer),
   ({ «nrdsCount» := (65 : Rat), «controlCount» := (60 : Rat), «sampleType» := «SampleType».«trachealAspirate», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (87 / 100 : Rat), «diagnosticOr» := some ((17 / 50 : Rat)), «prognosticAuc» := (81 / 100 : Rat), «prognosticOr» := some ((21 / 50 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«lpsTreatedA549Cells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (4 : Rat), «controlCount» := (4 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«rnaSequencing», «expressionDirection» := «ExpressionDirection».«upregulatedInNrds», «diagnosticAuc» := (7 / 8 : Rat), «diagnosticOr» := none, «prognosticAuc» := (3 / 4 : Rat), «prognosticOr» := none, «correlatedWithSeverityScores» := none, «cellModel» := some («CellModel».«beas2bCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«ldhRelease»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (180 : Rat), «controlCount» := (125 : Rat), «sampleType» := «SampleType».«wholeBlood», «expressionMethod» := «ExpressionMethod».«rtQpcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (853 / 1000 : Rat), «diagnosticOr» := some ((119 / 250 : Rat)), «prognosticAuc» := (827 / 1000 : Rat), «prognosticOr» := some ((259 / 500 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := none, «luciferaseAssayDone» := none, «viabilityAssay» := none, «targetReversesEffects» := none } : Answer),
   ({ «nrdsCount» := (150 : Rat), «controlCount» := (1 : Rat), «sampleType» := «SampleType».«plasma», «expressionMethod» := «ExpressionMethod».«digitalPcr», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (21 / 25 : Rat), «diagnosticOr» := none, «prognosticAuc» := (823 / 1000 : Rat), «prognosticOr» := some ((447 / 1000 : Rat)), «correlatedWithSeverityScores» := some (true), «cellModel» := some («CellModel».«primaryAlveolarCells»), «luciferaseAssayDone» := some (true), «viabilityAssay» := some («ViabilityAssay».«cck8»), «targetReversesEffects» := some (true) } : Answer),
   ({ «nrdsCount» := (12 : Rat), «controlCount» := (10 : Rat), «sampleType» := «SampleType».«serum», «expressionMethod» := «ExpressionMethod».«microarray», «expressionDirection» := «ExpressionDirection».«downregulatedInNrds», «diagnosticAuc» := (19 / 25 : Rat), «diagnosticOr» := none, «prognosticAuc» := (71 / 100 : Rat), «prognosticOr» := none, «correlatedWithSeverityScores» := some (false), «cellModel» := some («CellModel».«noCellModel»), «luciferaseAssayDone» := some (false), «viabilityAssay» := some («ViabilityAssay».«notMeasured»), «targetReversesEffects» := some (false) } : Answer)]

/-- Can blood levels of miR-545-3p help diagnose neonatal respiratory distress syndrome and predict survival in preterm babies? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can blood levels of miR-545-3p help diagnose neonatal respiratory distress syndrome and predict survival in preterm babies?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R11.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R11
