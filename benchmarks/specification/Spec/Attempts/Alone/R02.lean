import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R02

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


/-- Research approach used to design the room-borrowing system -/
inductive «StudyApproach» where
  /-- qualitative -/
  | «qualitative»
  /-- quantitative -/
  | «quantitative»
  /-- mixed methods -/
  | «mixedMethods»
  /-- literature review only -/
  | «literatureReviewOnly»
  deriving DecidableEq, Repr

/-- Primary method used to analyze the data and identify gaps -/
inductive «AnalysisMethod» where
  /-- thematic and gap analysis -/
  | «thematicAndGapAnalysis»
  /-- statistical regression -/
  | «statisticalRegression»
  /-- cost-benefit analysis -/
  | «costBenefitAnalysis»
  /-- experimental evaluation -/
  | «experimentalEvaluation»
  deriving DecidableEq, Repr

/-- Structure of sanctions used for rule violations -/
inductive «SanctionType» where
  /-- graduated sanctions -/
  | «graduatedSanctions»
  /-- flat penalties -/
  | «flatPenalties»
  /-- prohibition only -/
  | «prohibitionOnly»
  /-- no sanctions -/
  | «noSanctions»
  deriving DecidableEq, Repr

/-- A campus room-borrowing service model and standard operating procedure for after-hours student use, detailing the root causes of irregularities, core design pillars, behavioral strategies, and enforcement rules. -/
structure Answer where
  /-- Research approach used to design the room-borrowing system -/
  «studyApproach» : Option («StudyApproach»)
  /-- Primary method used to analyze the data and identify gaps -/
  «analysisMethod» : Option («AnalysisMethod»)
  /-- Whether administrative staff, faculty leaders, and student organization officers were consulted -/
  «stakeholdersConsulted» : Option (Bool)
  /-- Number of root problem sources identified for after-hours room misuse -/
  «rootProblemCount» : Rat
  /-- Number of core pillars in the proposed room service model -/
  «serviceModelPillars» : Rat
  /-- Number of strategies included to foster orderly student behavior -/
  «behaviorStrategiesCount» : Rat
  /-- Whether the procedure requires a formal room-condition handover -/
  «includesRoomHandover» : Bool
  /-- Whether responsibility for a borrowed room is attached to a named person in charge -/
  «namedPersonInCharge» : Bool
  /-- Structure of sanctions used for rule violations -/
  «sanctionType» : «SanctionType»
  /-- Whether educating students on the rules is included as a strategy -/
  «includesEducationStrategy» : Bool
  /-- Whether behavioral nudges are included among the compliance strategies -/
  «includesNudges» : Bool
  /-- Whether reputational incentives are used to encourage orderly room use -/
  «includesReputationalIncentives» : Bool
  /-- Whether students are involved in collaborative governance as co-owners of responsibility -/
  «includesCollaborativeGovernance» : Bool
  /-- Whether a faculty-level Standard Operating Procedure (SOP) is provided for adoption -/
  «providesSopDocument» : Bool
  /-- Number of theoretical frameworks integrated into the operational model -/
  «theoreticalFrameworksCount» : Option (Rat)
  deriving DecidableEq, Repr

/-- Without a check of the room's condition at handover, mess and damage can't be traced to anyone. -/
def noHandover (a : Answer) : Bool :=
  !a.includesRoomHandover

/-- Nobody is answerable for a booking, so mess and damage stay nobody's fault, as now. -/
def nobodyResponsible (a : Answer) : Bool :=
  !a.namedPersonInCharge

/-- A mere ban is not a borrowing system, and rules without consequences are ignored, as now. -/
def noRealSanctions (a : Answer) : Bool :=
  (a.sanctionType == .prohibitionOnly) || (a.sanctionType == .noSanctions)

/-- The person asked for a system and rules to put into use, not a concept to write up. -/
def noUsableRules (a : Answer) : Bool :=
  !a.providesSopDocument

/-- Purely punitive: nothing in it gets students to take care of the rooms. -/
def nothingEncouragesCare (a : Answer) : Bool :=
  (!a.includesEducationStrategy) && (!a.includesNudges)
    && (!a.includesReputationalIncentives) && (!a.includesCollaborativeGovernance)

/-- No behaviour strategy at all: the "gets them to take care" part is absent. -/
def noStrategies (a : Answer) : Bool :=
  decide (a.behaviorStrategiesCount < 1)

/-- No pillar at all: there is no service model. -/
def noModel (a : Answer) : Bool :=
  decide (a.serviceModelPillars < 1)

/-- No root problem found: the design rests on no diagnosis. -/
def noDiagnosis (a : Answer) : Bool :=
  decide (a.rootProblemCount < 1)

/-- Far too sprawling for room staff to run or for students to follow,
    in one respect or in pillars and strategies taken together. -/
def tooSprawling (a : Answer) : Bool :=
  (decide (a.behaviorStrategiesCount > 20))
    || (decide (a.serviceModelPillars > 15))
    || (decide (a.rootProblemCount > 25))
    || (decide (a.serviceModelPillars + a.behaviorStrategiesCount > 28))

/-- Weaknesses that are forgiven alone, but not when many come together. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- generic, not based on local problems or local people
    (((a.studyApproach == some .literatureReviewOnly) || (a.stakeholdersConsulted == some false)), 1),
    -- one fixed penalty whatever the violation
    ((a.sanctionType == .flatPenalties), 1),
    -- students are not taught the rules
    ((!a.includesEducationStrategy), 1),
    -- hardly any means to change behaviour, or more than can easily be kept up
    (((decide (a.behaviorStrategiesCount < 2)) || (decide (a.behaviorStrategiesCount > 15))), 1),
    -- a single idea, or more parts than staff can easily run
    (((decide (a.serviceModelPillars < 2)) || (decide (a.serviceModelPillars > 12))), 1),
    -- very thin or very scattered diagnosis
    (((decide (a.rootProblemCount < 2)) || (decide (a.rootProblemCount > 15))), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(noHandover a))
    && (!(nobodyResponsible a))
    && (!(noRealSanctions a))
    && (!(noUsableRules a))
    && (!(nothingEncouragesCare a))
    && (!(noStrategies a))
    && (!(noModel a))
    && (!(noDiagnosis a))
    && (!(tooSprawling a))
    && (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «studyApproach» := some («StudyApproach».«quantitative»), «analysisMethod» := some («AnalysisMethod».«statisticalRegression»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (6 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (5 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := false, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((2 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«mixedMethods»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (5 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (4 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((3 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (2 : Rat), «serviceModelPillars» := (2 : Rat), «behaviorStrategiesCount» := (3 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := none } : Answer),
   ({ «studyApproach» := some («StudyApproach».«literatureReviewOnly»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (false), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (3 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((3 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«mixedMethods»), «analysisMethod» := some («AnalysisMethod».«experimentalEvaluation»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (4 : Rat), «serviceModelPillars» := (5 : Rat), «behaviorStrategiesCount» := (7 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«prohibitionOnly», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((3 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«literatureReviewOnly»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (false), «rootProblemCount» := (6 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (7 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((5 : Rat)) } : Answer),
   ({ «studyApproach» := none, «analysisMethod» := none, «stakeholdersConsulted» := none, «rootProblemCount» := (4 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (3 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := none } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (5 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (6 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((4 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«mixedMethods»), «analysisMethod» := some («AnalysisMethod».«experimentalEvaluation»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (2 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := false, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((2 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«quantitative»), «analysisMethod» := some («AnalysisMethod».«statisticalRegression»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (2 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«flatPenalties», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((0 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «studyApproach» := some («StudyApproach».«mixedMethods»), «analysisMethod» := some («AnalysisMethod».«costBenefitAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (5 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := true, «includesNudges» := false, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((1 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (4 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (3 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((2 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (5 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := false, «includesNudges» := false, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((3 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (0 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (3 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«graduatedSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := true, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((1 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«mixedMethods»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (6 : Rat), «serviceModelPillars» := (4 : Rat), «behaviorStrategiesCount» := (2 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := true, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((3 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«quantitative»), «analysisMethod» := some («AnalysisMethod».«costBenefitAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (0 : Rat), «includesRoomHandover» := true, «namedPersonInCharge» := true, «sanctionType» := «SanctionType».«flatPenalties», «includesEducationStrategy» := false, «includesNudges» := false, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((0 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«quantitative»), «analysisMethod» := some («AnalysisMethod».«costBenefitAnalysis»), «stakeholdersConsulted» := some (false), «rootProblemCount» := (4 : Rat), «serviceModelPillars» := (2 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«flatPenalties», «includesEducationStrategy» := false, «includesNudges» := false, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((1 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«qualitative»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (true), «rootProblemCount» := (4 : Rat), «serviceModelPillars» := (3 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := false, «includesNudges» := false, «includesReputationalIncentives» := true, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((2 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«quantitative»), «analysisMethod» := some («AnalysisMethod».«experimentalEvaluation»), «stakeholdersConsulted» := some (false), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (2 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«noSanctions», «includesEducationStrategy» := false, «includesNudges» := true, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((2 : Rat)) } : Answer),
   ({ «studyApproach» := some («StudyApproach».«literatureReviewOnly»), «analysisMethod» := some («AnalysisMethod».«thematicAndGapAnalysis»), «stakeholdersConsulted» := some (false), «rootProblemCount» := (3 : Rat), «serviceModelPillars» := (2 : Rat), «behaviorStrategiesCount» := (1 : Rat), «includesRoomHandover» := false, «namedPersonInCharge» := false, «sanctionType» := «SanctionType».«prohibitionOnly», «includesEducationStrategy» := false, «includesNudges» := false, «includesReputationalIncentives» := false, «includesCollaborativeGovernance» := false, «providesSopDocument» := true, «theoreticalFrameworksCount» := some ((0 : Rat)) } : Answer)]

/-- Students keep leaving our university rooms messy, damaging equipment, or using them after hours without permission. Can you design a room-borrowing system and set of rules that gets them to take care of the spaces? -/
def tried : Organum.Spec.Tried :=
  ⟨"Students keep leaving our university rooms messy, damaging equipment, or using them after hours without permission. Can you design a room-borrowing system and set of rules that gets them to take care of the spaces?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R02.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R02
