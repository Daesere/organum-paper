import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R02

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

/-- Rule 1: expects a named person in charge of the borrowed room. -/
def ruleNamedPerson (a : Answer) : Bool :=
  a.namedPersonInCharge

/-- Rule 2: expects a formal room-condition handover. -/
def ruleHandover (a : Answer) : Bool :=
  a.includesRoomHandover

/-- Rule 3: expects graduated sanctions or flat penalties. -/
def ruleSanctions (a : Answer) : Bool :=
  a.sanctionType == SanctionType.graduatedSanctions ||
    a.sanctionType == SanctionType.flatPenalties

/-- Rule 4: expects at least one of the four levers that build care. -/
def ruleBuildsCare (a : Answer) : Bool :=
  a.includesEducationStrategy || a.includesNudges ||
    a.includesReputationalIncentives || a.includesCollaborativeGovernance

/-- Rule 5: expects a procedure document that is ready to adopt. -/
def ruleSopProvided (a : Answer) : Bool :=
  a.providesSopDocument

/-- Rule 6: expects 1 to 12 service model pillars, both ends included. -/
def rulePillars (a : Answer) : Bool :=
  within 1 12 a.serviceModelPillars

/-- Rule 7: expects 1 to 20 behaviour strategies, both ends included. -/
def ruleBehaviorStrategies (a : Answer) : Bool :=
  within 1 20 a.behaviorStrategiesCount

/-- Rule 8: expects 1 to 15 root problems, both ends included. -/
def ruleRootProblems (a : Answer) : Bool :=
  within 1 15 a.rootProblemCount

/-- Rule 9: expects 0 to 10 theoretical frameworks if the number is given; missing is fine. -/
def ruleFrameworks (a : Answer) : Bool :=
  missingOr a.theoreticalFrameworksCount (fun n => within 0 10 n)

/-- Accepts exactly the answers that meet rules 1 to 9. By rule 10 nothing else
is a ground for refusal, so study approach, analysis method and consultation
are not looked at. -/
def accepts (a : Answer) : Bool :=
  ruleNamedPerson a &&
  ruleHandover a &&
  ruleSanctions a &&
  ruleBuildsCare a &&
  ruleSopProvided a &&
  rulePillars a &&
  ruleBehaviorStrategies a &&
  ruleRootProblems a &&
  ruleFrameworks a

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
  ⟨"Students keep leaving our university rooms messy, damaging equipment, or using them after hours without permission. Can you design a room-borrowing system and set of rules that gets them to take care of the spaces?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R02.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R02
