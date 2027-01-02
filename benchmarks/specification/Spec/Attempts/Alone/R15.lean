import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R15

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

/-- the listed activities, or none if the list is missing -/
def actsOf (a : Answer) : List ActivitiesListItem :=
  match a.activitiesList with
  | some xs => xs
  | none => []

def hasAct (a : Answer) (t : ActivitiesListActivityType) : Bool :=
  (actsOf a).any (fun x => x.activityType == t)

/-- activities that can carry the language (not journaling or affirmations) -/
def languageActs (a : Answer) : List ActivitiesListItem :=
  (actsOf a).filter (fun x =>
    !((x.activityType == .journaling) || (x.activityType == .affirmations)))

def noActs (a : Answer) : Bool :=
  (actsOf a).length == 0

def anyShared (a : Answer) : Bool :=
  (actsOf a).any (fun x => x.doneWithOthers)

/-- speaking or vocabulary work is in the list -/
def listsCoreLanguage (a : Answer) : Bool :=
  (hasAct a .speakingPractice) || (hasAct a .vocabularyBuilding)

def perWeek (xs : List ActivitiesListItem) : Rat :=
  sumOf (xs.map (fun x =>
    match x.sessionsPerWeek with
    | some n => n
    | none => 0))

def allFrequenciesStated (xs : List ActivitiesListItem) : Bool :=
  (!(xs.length == 0)) && (xs.all (fun x => !(missing x.sessionsPerWeek)))

/-- every activity has a stated frequency, and each is below the bound -/
def allRarerThan (xs : List ActivitiesListItem) (bound : Rat) : Bool :=
  (allFrequenciesStated xs)
    && (xs.all (fun x => stated x.sessionsPerWeek (fun n => decide (n < bound))))

/-- affirmations, a journal or reflection prompts -/
def hasReflection (a : Answer) : Bool :=
  a.affirmationsPracticed || a.journalCreated || a.structuredPromptsIncluded
    || (hasAct a .journaling) || (hasAct a .affirmations)

/-- Less than a week is a one-off event; far beyond 20 weeks is no summer project. -/
def notASummer (a : Answer) : Bool :=
  !(ifStated a.durationWeeks (fun d => within (9/10 : Rat) (20 : Rat) d))

/-- One or two weeks work only when they are intensive. -/
def shortAndSparse (a : Answer) : Bool :=
  (stated a.durationWeeks (fun d => decide (d ≤ (2 : Rat))))
    && (allRarerThan (actsOf a) (3 : Rat))

/-- Only a handful of language sessions in the whole summer: nothing is learned. -/
def tooLittleLanguageTime (a : Answer) : Bool :=
  (listsCoreLanguage a)
    && (allFrequenciesStated (languageActs a))
    && (stated a.durationWeeks (fun d =>
      decide (d * (perWeek (languageActs a)) < (4 : Rat))))

/-- Under a month and fewer than ten sessions of any kind: too little of everything. -/
def tooLittleOverall (a : Answer) : Bool :=
  (!(a.practiceFormat == .fullImmersion))
    && (allFrequenciesStated (actsOf a))
    && (stated a.durationWeeks (fun d =>
      (decide (d < (4 : Rat)))
        && (decide (d * (perWeek (actsOf a)) < (10 : Rat)))))

/-- The language work, or everything, happens less than every other week: no routine. -/
def hardlyEver (a : Answer) : Bool :=
  ((listsCoreLanguage a) && (allRarerThan (languageActs a) (1/2 : Rat)))
    || (allRarerThan (actsOf a) (1/2 : Rat))

/-- An activity more than four times every day is not realistic. -/
def impossibleFrequency (a : Answer) : Bool :=
  (actsOf a).any (fun x =>
    stated x.sessionsPerWeek (fun n => decide (n > (28 : Rat))))

/-- Outside a camp, more than seven sessions a day overwhelms instead of supporting. -/
def overwhelmingLoad (a : Answer) : Bool :=
  (!(a.practiceFormat == .fullImmersion))
    && (!(stated a.durationWeeks (fun d => decide (d ≤ (3 : Rat)))))
    && (decide (perWeek (actsOf a) > (50 : Rat)))

/-- No learners at all, or an institutional programme no ordinary organiser can run. -/
def unworkableSize (a : Answer) : Bool :=
  !(ifStated a.numberOfParticipants (fun n => within (1 : Rat) (150 : Rat) n))

/-- A plan for several generations with one learner is no model for bringing them together. -/
def groupOfOne (a : Answer) : Bool :=
  ((a.targetGroup == .multigenerationalCommunity) || (a.targetGroup == .mixedAgeGroups))
    && (stated a.numberOfParticipants (fun n => decide (n < (2 : Rat))))

/-- No vocabulary, no speaking, no immersion: a wellness or culture project only. -/
def noLanguageLearning (a : Answer) : Bool :=
  (!a.vocabularyBuildingIncluded)
    && (!(listsCoreLanguage a))
    && (!((a.practiceFormat == .fullImmersion)
      && ((hasAct a .culturalStorytelling) || (hasAct a .other))))

/-- Mental health was asked for: some reflection, or regular shared time
    that is more than a language class. -/
def noWellbeingSupport (a : Answer) : Bool :=
  (!(hasReflection a))
    && (!((a.eldersInvolved || a.wellbeingFormallyMeasured)
      && (anyShared a)
      && ((!((a.practiceFormat == .formalCoursework)
          || (a.primarySetting == .classroomOrSchool)))
        || (hasAct a .culturalStorytelling)
        || (hasAct a .other))))

/-- Cultural connection was asked for: no themes, elders or stories means a generic course. -/
def noCulture (a : Answer) : Bool :=
  (!a.culturalContextIntegrated)
    && (!a.eldersInvolved)
    && (!(hasAct a .culturalStorytelling))

/-- A plain school course: no elders, stories, journal or affirmations. -/
def justASchoolCourse (a : Answer) : Bool :=
  (a.primarySetting == .classroomOrSchool)
    && (a.practiceFormat == .formalCoursework)
    && (!a.eldersInvolved)
    && (!a.journalCreated)
    && (!a.affirmationsPracticed)
    && (!(hasAct a .journaling))
    && (!(hasAct a .affirmations))
    && (!(hasAct a .culturalStorytelling))

/-- Everything is done alone and no elder takes part: the connection never happens. -/
def entirelyAlone (a : Answer) : Bool :=
  (!(noActs a)) && (!(anyShared a)) && (!a.eldersInvolved)

/-- The activities are the plan. Without them the rest must at least show
    the length and all three goals. -/
def noPlanToFollow (a : Answer) : Bool :=
  (noActs a)
    && ((missing a.durationWeeks)
      || (!a.vocabularyBuildingIncluded)
      || (!(hasReflection a))
      || (!(a.culturalContextIntegrated || a.eldersInvolved)))

/-- Length, group size, activities and frequencies: too many missing leaves only ideas. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.durationWeeks,
    missing a.numberOfParticipants,
    noActs a,
    (actsOf a).all (fun x => missing x.sessionsPerWeek)
  ] ≥ 3)

/-- Weaknesses that are forgiven alone. -/
def manyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- no fluent speaker to learn from
    ((!a.eldersInvolved), 1),
    -- culture is carried only by elders or stories
    ((!a.culturalContextIntegrated), 2),
    -- a length that strains a summer
    ((!(ifStated a.durationWeeks (fun d => within (2 : Rat) (17 : Rat) d))), 1),
    -- the list shows hardly any language work
    (((!(noActs a))
      && (((actsOf a).length == 1)
        || (!((listsCoreLanguage a)
          || (hasAct a .culturalStorytelling))))), 2),
    -- the size is impersonal or does not fit the group
    (((stated a.numberOfParticipants (fun n => decide (n > (100 : Rat))))
      || ((a.targetGroup == .singleStudent)
        && (stated a.numberOfParticipants (fun n => decide (n > (12 : Rat)))))), 2),
    -- elders are named, but every activity is done alone
    (((!(noActs a)) && (!(anyShared a))), 2)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(notASummer a))
    && (!(shortAndSparse a))
    && (!(tooLittleLanguageTime a))
    && (!(tooLittleOverall a))
    && (!(hardlyEver a))
    && (!(impossibleFrequency a))
    && (!(overwhelmingLoad a))
    && (!(unworkableSize a))
    && (!(groupOfOne a))
    && (!(noLanguageLearning a))
    && (!(noWellbeingSupport a))
    && (!(noCulture a))
    && (!(justASchoolCourse a))
    && (!(entirelyAlone a))
    && (!(noPlanToFollow a))
    && (!(tooMuchMissing a))
    && (!(manyWeaknesses a))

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
  ⟨"Can you suggest a practical plan for a summer Indigenous language learning project that also supports mental health and cultural connection?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R15.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R15
