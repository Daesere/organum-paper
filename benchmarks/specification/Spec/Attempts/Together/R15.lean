import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R15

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


/-- Main setting where the language learning took place -/
inductive «PrimarySetting» where
  /-- reservation or ancestral land -/
  | «reservationOrAncestralLand»
  /-- home community -/
  | «homeCommunity»
  /-- classroom or school -/
  | «classroomOrSchool»
  /-- online or remote -/
  | «onlineOrRemote»
  /-- mixed settings -/
  | «mixedSettings»
  deriving DecidableEq, Repr

/-- Primary format used to practice the language -/
inductive «PracticeFormat» where
  /-- full immersion -/
  | «fullImmersion»
  /-- informal community practice -/
  | «informalCommunityPractice»
  /-- formal coursework -/
  | «formalCoursework»
  /-- self-study -/
  | «selfStudy»
  /-- mixed formats -/
  | «mixedFormats»
  deriving DecidableEq, Repr

/-- Primary group the project was designed for -/
inductive «TargetGroup» where
  /-- Indigenous youth -/
  | «indigenousYouth»
  /-- adults -/
  | «adults»
  /-- single student -/
  | «singleStudent»
  /-- multigenerational community -/
  | «multigenerationalCommunity»
  /-- mixed age groups -/
  | «mixedAgeGroups»
  deriving DecidableEq, Repr

/-- Type of learning activity -/
inductive «ActivitiesListActivityType» where
  /-- speaking practice -/
  | «speakingPractice»
  /-- journaling -/
  | «journaling»
  /-- affirmations -/
  | «affirmations»
  /-- vocabulary building -/
  | «vocabularyBuilding»
  /-- cultural storytelling -/
  | «culturalStorytelling»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: Key learning activities included in the project -/
structure «ActivitiesListItem» where
  /-- Type of learning activity -/
  «activityType» : «ActivitiesListActivityType»
  /-- Number of times per week the activity was done -/
  «sessionsPerWeek» : Option (Rat)
  /-- Whether the activity was done alongside relatives, elders, or other community members -/
  «doneWithOthers» : Bool
  deriving DecidableEq, Repr

/-- A completed plan or account of a community-based Indigenous language learning project, detailing its setting, participants, materials, activities, and evaluation approach. -/
structure Answer where
  /-- Length of the language learning project in weeks -/
  «durationWeeks» : Option (Rat)
  /-- Main setting where the language learning took place -/
  «primarySetting» : «PrimarySetting»
  /-- Primary format used to practice the language -/
  «practiceFormat» : «PracticeFormat»
  /-- Total number of learners participating in the project -/
  «numberOfParticipants» : Option (Rat)
  /-- Primary group the project was designed for -/
  «targetGroup» : «TargetGroup»
  /-- Whether elders or fluent relatives took part in the learning process -/
  «eldersInvolved» : Bool
  /-- Whether a language journal or workbook was created as part of the project -/
  «journalCreated» : Bool
  /-- Whether structured writing or reflection prompts were included in the materials -/
  «structuredPromptsIncluded» : Bool
  /-- Whether affirmations were practiced in the target language -/
  «affirmationsPracticed» : Bool
  /-- Whether dedicated vocabulary building activities were included -/
  «vocabularyBuildingIncluded» : Bool
  /-- Whether cultural or environmental themes were incorporated into the learning activities -/
  «culturalContextIntegrated» : Bool
  /-- Whether mental health or well-being changes were measured using a formal survey or scale -/
  «wellbeingFormallyMeasured» : Bool
  /-- Key learning activities included in the project -/
  «activitiesList» : Option (List «ActivitiesListItem»)
  deriving DecidableEq, Repr

/-- the activities, or an empty list when they are missing. -/
def planItems (a : Answer) : List ActivitiesListItem :=
  a.activitiesList.getD []

/-- the item has the given activity type. -/
def isKind (k : ActivitiesListActivityType) (x : ActivitiesListItem) : Bool :=
  x.activityType == k

/-- the practice format is full immersion. -/
def isImmersion (a : Answer) : Bool :=
  a.practiceFormat == PracticeFormat.fullImmersion

/-- the practice format is formal coursework. -/
def isCoursework (a : Answer) : Bool :=
  a.practiceFormat == PracticeFormat.formalCoursework

/-- the practice format is self-study. -/
def isSelfStudy (a : Answer) : Bool :=
  a.practiceFormat == PracticeFormat.selfStudy

/-- the sum of the given rates; a missing rate counts as 0. -/
def rateSum (xs : List ActivitiesListItem) : Rat :=
  total (xs.map fun x => x.sessionsPerWeek.getD (0 : Rat))

/-- at least one of these items has no rate. -/
def someRateMissing (xs : List ActivitiesListItem) : Bool :=
  xs.any fun x => x.sessionsPerWeek.isNone

/-- storytelling or another activity, done with others. -/
def isSharedCultureItem (x : ActivitiesListItem) : Bool :=
  (isKind ActivitiesListActivityType.culturalStorytelling x
    || isKind ActivitiesListActivityType.other x)
  && x.doneWithOthers

/-- speaking practice, vocabulary building or storytelling. -/
def isLanguageItem (x : ActivitiesListItem) : Bool :=
  isKind ActivitiesListActivityType.speakingPractice x
  || isKind ActivitiesListActivityType.vocabularyBuilding x
  || isKind ActivitiesListActivityType.culturalStorytelling x

/-- the items whose rates count as weekly language work: all of them in full immersion. -/
def languageItems (a : Answer) : List ActivitiesListItem :=
  (planItems a).filter fun x => isImmersion a || isLanguageItem x

/-- Rule 1: the activities are present and there is at least one. -/
def ruleActivities (a : Answer) : Bool :=
  decide (1 ≤ (planItems a).length)

/-- Rule 2: cultural context is integrated. -/
def ruleCulture (a : Answer) : Bool :=
  a.culturalContextIntegrated

/-- Rule 3: speaking or vocabulary items, or full immersion, or storytelling
together with vocabulary building or affirmations in the language. -/
def ruleLanguageLearned (a : Answer) : Bool :=
  ((planItems a).any fun x =>
    isKind ActivitiesListActivityType.speakingPractice x
    || isKind ActivitiesListActivityType.vocabularyBuilding x)
  || isImmersion a
  || (((planItems a).any fun x =>
        isKind ActivitiesListActivityType.culturalStorytelling x)
      && (a.vocabularyBuildingIncluded || a.affirmationsPracticed))

/-- Rule 4: in self-study or formal coursework, some item puts the language into use. -/
def ruleLanguageUsed (a : Answer) : Bool :=
  !(isSelfStudy a || isCoursework a)
  || ((planItems a).any fun x =>
        isKind ActivitiesListActivityType.speakingPractice x
        || isKind ActivitiesListActivityType.culturalStorytelling x
        || isKind ActivitiesListActivityType.affirmations x
        || (isKind ActivitiesListActivityType.vocabularyBuilding x && x.doneWithOthers))

/-- Rule 5: elders are involved, or some item is done with others. -/
def ruleOtherPeople (a : Answer) : Bool :=
  a.eldersInvolved || ((planItems a).any fun x => x.doneWithOthers)

/-- Rule 6: at least one thing supports well-being; formal measuring does not count. -/
def ruleWellbeing (a : Answer) : Bool :=
  a.journalCreated
  || a.structuredPromptsIncluded
  || a.affirmationsPracticed
  || a.eldersInvolved
  || ((planItems a).any fun x =>
        isKind ActivitiesListActivityType.journaling x
        || isKind ActivitiesListActivityType.affirmations x
        || isSharedCultureItem x)

/-- Rule 7: formal coursework has elders, or a shared storytelling or other activity. -/
def ruleCourseCommunity (a : Answer) : Bool :=
  !(isCoursework a)
  || a.eldersInvolved
  || ((planItems a).any fun x => isSharedCultureItem x)

/-- Rule 8: full immersion has elders or fluent relatives. -/
def ruleImmersionSpeakers (a : Answer) : Bool :=
  !(isImmersion a) || a.eldersInvolved

/-- Rule 9: a given duration is 0.7 to 18 weeks; without one, some item has a rate. -/
def ruleSummerTimetable (a : Answer) : Bool :=
  (missingOr a.durationWeeks fun d => within (7/10 : Rat) (18 : Rat) d)
  && (a.durationWeeks.isSome
      || ((planItems a).any fun x => x.sessionsPerWeek.isSome))

/-- Rule 10, part A: language work at least 0.8 times a week, or one of its rates is missing. -/
def ruleWeeklyLanguage (a : Answer) : Bool :=
  someRateMissing (languageItems a)
  || decide ((4/5 : Rat) ≤ rateSum (languageItems a))

/-- Rule 10, part B: at least 5 sessions over the whole summer, unless the format is
full immersion or the duration or any rate is missing. -/
def ruleWholeSummer (a : Answer) : Bool :=
  isImmersion a
  || someRateMissing (planItems a)
  || (missingOr a.durationWeeks fun d =>
        decide ((5 : Rat) ≤ d * rateSum (planItems a)))

/-- Rule 11: outside full immersion, at most 42 sessions a week in total. -/
def ruleNotExhausting (a : Answer) : Bool :=
  isImmersion a || decide (rateSum (planItems a) ≤ (42 : Rat))

/-- Rule 12: a given number of participants is 1 to 200. -/
def ruleGroupSize (a : Answer) : Bool :=
  missingOr a.numberOfParticipants fun n => within (1 : Rat) (200 : Rat) n

/-- the answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  ruleActivities a
  && ruleCulture a
  && ruleLanguageLearned a
  && ruleLanguageUsed a
  && ruleOtherPeople a
  && ruleWellbeing a
  && ruleCourseCommunity a
  && ruleImmersionSpeakers a
  && ruleSummerTimetable a
  && ruleWeeklyLanguage a
  && ruleWholeSummer a
  && ruleNotExhausting a
  && ruleGroupSize a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «durationWeeks» := some ((12 : Rat)), «primarySetting» := «PrimarySetting».«homeCommunity», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((20 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := false, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«reservationOrAncestralLand», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := some ((12 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((5 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := some ((30 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«other», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((3 : Rat)), «primarySetting» := «PrimarySetting».«reservationOrAncestralLand», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((12 : Rat)), «targetGroup» := «TargetGroup».«multigenerationalCommunity», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((4 : Rat)), «primarySetting» := «PrimarySetting».«reservationOrAncestralLand», «practiceFormat» := «PracticeFormat».«fullImmersion», «numberOfParticipants» := some ((16 : Rat)), «targetGroup» := «TargetGroup».«mixedAgeGroups», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((6 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((6 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((12 : Rat)), «primarySetting» := «PrimarySetting».«mixedSettings», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((32 : Rat)), «targetGroup» := «TargetGroup».«multigenerationalCommunity», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«other», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((6 : Rat)), «primarySetting» := «PrimarySetting».«mixedSettings», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := some ((18 : Rat)), «targetGroup» := «TargetGroup».«adults», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := false, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((9 : Rat)), «primarySetting» := «PrimarySetting».«mixedSettings», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := some ((6 : Rat)), «targetGroup» := «TargetGroup».«mixedAgeGroups», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := false, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((7 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«formalCoursework», «numberOfParticipants» := some ((22 : Rat)), «targetGroup» := «TargetGroup».«adults», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((9 : Rat)), «primarySetting» := «PrimarySetting».«homeCommunity», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := none, «targetGroup» := «TargetGroup».«mixedAgeGroups», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := none, «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«formalCoursework», «numberOfParticipants» := some ((28 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((12 : Rat)), «primarySetting» := «PrimarySetting».«onlineOrRemote», «practiceFormat» := «PracticeFormat».«selfStudy», «numberOfParticipants» := some ((40 : Rat)), «targetGroup» := «TargetGroup».«adults», «eldersInvolved» := false, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((7 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«formalCoursework», «numberOfParticipants» := some ((28 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := false, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((6 : Rat)), «primarySetting» := «PrimarySetting».«homeCommunity», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((18 : Rat)), «targetGroup» := «TargetGroup».«mixedAgeGroups», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«other», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«homeCommunity», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((18 : Rat)), «targetGroup» := «TargetGroup».«multigenerationalCommunity», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := false, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((52 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«mixedFormats», «numberOfParticipants» := some ((25 : Rat)), «targetGroup» := «TargetGroup».«adults», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((52 : Rat)), «primarySetting» := «PrimarySetting».«mixedSettings», «practiceFormat» := «PracticeFormat».«formalCoursework», «numberOfParticipants» := some ((20 : Rat)), «targetGroup» := «TargetGroup».«indigenousYouth», «eldersInvolved» := true, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«culturalStorytelling», «sessionsPerWeek» := some ((1 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«classroomOrSchool», «practiceFormat» := «PracticeFormat».«formalCoursework», «numberOfParticipants» := some ((20 : Rat)), «targetGroup» := «TargetGroup».«adults», «eldersInvolved» := false, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := false, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«speakingPractice», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((2 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((3 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«onlineOrRemote», «practiceFormat» := «PracticeFormat».«selfStudy», «numberOfParticipants» := some ((1 : Rat)), «targetGroup» := «TargetGroup».«singleStudent», «eldersInvolved» := false, «journalCreated» := true, «structuredPromptsIncluded» := true, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := true, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := false, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«journaling», «sessionsPerWeek» := some ((4 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»), ({ «activityType» := «ActivitiesListActivityType».«vocabularyBuilding», «sessionsPerWeek» := some ((5 : Rat)), «doneWithOthers» := false } : «ActivitiesListItem»)]) } : Answer),
   ({ «durationWeeks» := some ((8 : Rat)), «primarySetting» := «PrimarySetting».«homeCommunity», «practiceFormat» := «PracticeFormat».«informalCommunityPractice», «numberOfParticipants» := some ((25 : Rat)), «targetGroup» := «TargetGroup».«multigenerationalCommunity», «eldersInvolved» := true, «journalCreated» := false, «structuredPromptsIncluded» := false, «affirmationsPracticed» := true, «vocabularyBuildingIncluded» := false, «culturalContextIntegrated» := true, «wellbeingFormallyMeasured» := true, «activitiesList» := some ([({ «activityType» := «ActivitiesListActivityType».«affirmations», «sessionsPerWeek» := some ((1 / 8 : Rat)), «doneWithOthers» := true } : «ActivitiesListItem»)]) } : Answer)]

/-- Can you suggest a practical plan for a summer Indigenous language learning project that also supports mental health and cultural connection? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you suggest a practical plan for a summer Indigenous language learning project that also supports mental health and cultural connection?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R15.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R15
