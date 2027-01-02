import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R12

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


/-- How staff members join the meetings. -/
inductive «Attendance» where
  /-- Open invitation -/
  | «openInvitation»
  /-- Personal invitation -/
  | «personalInvitation»
  /-- Required attendance -/
  | «requiredAttendance»
  /-- Mix of voluntary and required attendance -/
  | «mixOfVoluntaryAndRequiredAttendance»
  deriving DecidableEq, Repr

/-- Who chairs the meetings. -/
inductive «Chair» where
  /-- Same organizer each time -/
  | «sameOrganizerEachTime»
  /-- Rotating staff members -/
  | «rotatingStaffMembers»
  /-- Guest facilitator -/
  | «guestFacilitator»
  /-- No designated chair -/
  | «noDesignatedChair»
  deriving DecidableEq, Repr

/-- How the chair introduces the purpose of using English. -/
inductive «OpeningMessage» where
  /-- Discuss academic work -/
  | «discussAcademicWork»
  /-- Practice speaking English -/
  | «practiceSpeakingEnglish»
  /-- Demonstrate English skills -/
  | «demonstrateEnglishSkills»
  /-- Combine academic discussion and language practice -/
  | «combineAcademicDiscussionAndLanguagePractice»
  /-- No introduction -/
  | «noIntroduction»
  deriving DecidableEq, Repr

/-- How participants are grouped for discussion. -/
inductive «DiscussionFormat» where
  /-- Whole group -/
  | «wholeGroup»
  /-- Pairs -/
  | «pairs»
  /-- Small groups -/
  | «smallGroups»
  /-- Combination of formats -/
  | «combinationOfFormats»
  deriving DecidableEq, Repr

/-- How speakers get a turn during discussion. -/
inductive «SpeakingTurns» where
  /-- Volunteer -/
  | «volunteer»
  /-- Take turns in order -/
  | «takeTurnsInOrder»
  /-- Called on by the chair -/
  | «calledOnByTheChair»
  /-- Mix of methods -/
  | «mixOfMethods»
  deriving DecidableEq, Repr

/-- When participants are invited to use Japanese during discussion. -/
inductive «JapaneseUse» where
  /-- At any point -/
  | «atAnyPoint»
  /-- When stuck for words in English -/
  | «whenStuckForWordsInEnglish»
  /-- During designated parts only -/
  | «duringDesignatedPartsOnly»
  /-- On request to the chair -/
  | «onRequestToTheChair»
  /-- Never -/
  | «never»
  deriving DecidableEq, Repr

/-- What happens after someone makes a point in Japanese. -/
inductive «FollowUpLanguage» where
  /-- Speaker restates it in English -/
  | «speakerRestatesItInEnglish»
  /-- Another participant restates it in English -/
  | «anotherParticipantRestatesItInEnglish»
  /-- English restatement is optional -/
  | «englishRestatementIsOptional»
  /-- Discussion continues without restatement -/
  | «discussionContinuesWithoutRestatement»
  /-- No procedure specified -/
  | «noProcedureSpecified»
  deriving DecidableEq, Repr

/-- Which examples of spoken English the organizers use as models for participants. -/
inductive «SpeechModel» where
  /-- Japanese-accented English -/
  | «japaneseAccentedEnglish»
  /-- Native English speakers only -/
  | «nativeEnglishSpeakersOnly»
  /-- Speakers with a range of accents -/
  | «speakersWithARangeOfAccents»
  /-- No speech model -/
  | «noSpeechModel»
  deriving DecidableEq, Repr

/-- When the facilitator corrects participants’ spoken English. -/
inductive «LanguageCorrection» where
  /-- During each turn -/
  | «duringEachTurn»
  /-- After discussion -/
  | «afterDiscussion»
  /-- Only on request -/
  | «onlyOnRequest»
  /-- Only when meaning is unclear -/
  | «onlyWhenMeaningIsUnclear»
  /-- No correction -/
  | «noCorrection»
  deriving DecidableEq, Repr

/-- What the organizers count or rate. -/
inductive «ParticipationRecordsMeasure» where
  /-- Attendance -/
  | «attendance»
  /-- People who speak -/
  | «peopleWhoSpeak»
  /-- Voluntary contributions -/
  | «voluntaryContributions»
  /-- Questions asked -/
  | «questionsAsked»
  /-- Responses to colleagues -/
  | «responsesToColleagues»
  /-- Spoken fluency -/
  | «spokenFluency»
  deriving DecidableEq, Repr

/-- Whose activity each record covers. -/
inductive «ParticipationRecordsRecordLevel» where
  /-- Individual participant -/
  | «individualParticipant»
  /-- Discussion group -/
  | «discussionGroup»
  /-- Entire meeting -/
  | «entireMeeting»
  deriving DecidableEq, Repr

/-- Who records the measure. -/
inductive «ParticipationRecordsRecorder» where
  /-- Facilitator -/
  | «facilitator»
  /-- Observer -/
  | «observer»
  /-- Participants themselves -/
  | «participantsThemselves»
  /-- Meeting secretary -/
  | «meetingSecretary»
  deriving DecidableEq, Repr

/-- one of: Measures the organizers record across meetings. -/
structure «ParticipationRecordsItem» where
  /-- What the organizers count or rate. -/
  «measure» : «ParticipationRecordsMeasure»
  /-- Whose activity each record covers. -/
  «recordLevel» : «ParticipationRecordsRecordLevel»
  /-- Who records the measure. -/
  «recorder» : Option («ParticipationRecordsRecorder»)
  deriving DecidableEq, Repr

/-- How organizers collect participants’ comments about the meetings. -/
inductive «FeedbackMethod» where
  /-- Anonymous questionnaire -/
  | «anonymousQuestionnaire»
  /-- Group discussion -/
  | «groupDiscussion»
  /-- Private conversation -/
  | «privateConversation»
  /-- Email -/
  | «email»
  /-- Multiple methods -/
  | «multipleMethods»
  /-- No feedback collected -/
  | «noFeedbackCollected»
  deriving DecidableEq, Repr

/-- A meeting plan that describes how to introduce the meetings, run each session and track participation over time. -/
structure Answer where
  /-- How staff members join the meetings. -/
  «attendance» : «Attendance»
  /-- Number of meetings per academic term. -/
  «frequency» : Option (Rat)
  /-- Length of a meeting in minutes. -/
  «duration» : Option (Rat)
  /-- Who chairs the meetings. -/
  «chair» : Option («Chair»)
  /-- Whether participants receive discussion materials before the meeting. -/
  «advanceMaterials» : Bool
  /-- How the chair introduces the purpose of using English. -/
  «openingMessage» : «OpeningMessage»
  /-- How participants are grouped for discussion. -/
  «discussionFormat» : «DiscussionFormat»
  /-- How speakers get a turn during discussion. -/
  «speakingTurns» : «SpeakingTurns»
  /-- When participants are invited to use Japanese during discussion. -/
  «japaneseUse» : «JapaneseUse»
  /-- What happens after someone makes a point in Japanese. -/
  «followUpLanguage» : Option («FollowUpLanguage»)
  /-- Which examples of spoken English the organizers use as models for participants. -/
  «speechModel» : «SpeechModel»
  /-- When the facilitator corrects participants’ spoken English. -/
  «languageCorrection» : Option («LanguageCorrection»)
  /-- Measures the organizers record across meetings. -/
  «participationRecords» : List «ParticipationRecordsItem»
  /-- How organizers collect participants’ comments about the meetings. -/
  «feedbackMethod» : Option («FeedbackMethod»)
  deriving DecidableEq, Repr

/-- The meetings recur within a term, but not clearly more often than weekly. -/
def frequencyOk (a : Answer) : Bool :=
  ifStated a.frequency (fun f => within (3/2 : Rat) 18 f)

/-- Long enough for an academic discussion, short enough for reluctant, busy staff. -/
def durationOk (a : Answer) : Bool :=
  ifStated a.duration (fun d => within 15 150 d)

/-- Total time per term: weekly meetings of two hours or more are not realistic. -/
def workloadOk (a : Answer) : Bool :=
  ifStated a.frequency (fun f =>
    ifStated a.duration (fun d => decide (f * d ≤ 1600)))

/-- Presenting the meeting as a show of English ability makes it a test before peers. -/
def framedAsTest (a : Answer) : Bool :=
  a.openingMessage == .demonstrateEnglishSkills

/-- Only native speakers as models tells colleagues that their own English falls short. -/
def nativeModelOnly (a : Answer) : Bool :=
  a.speechModel == .nativeEnglishSpeakersOnly

/-- Correction at every turn embarrasses colleagues and interrupts the discussion. -/
def correctedEveryTurn (a : Answer) : Bool :=
  a.languageCorrection == some .duringEachTurn

/-- A total ban on Japanese leaves reluctant speakers no way out when stuck. -/
def japaneseBanned (a : Answer) : Bool :=
  a.japaneseUse == .never

/-- Japanese at any time and nothing or nobody that brings the talk back:
no longer an English meeting. -/
def turnsIntoJapanese (a : Answer) : Bool :=
  (a.japaneseUse == .atAnyPoint) &&
  ((a.followUpLanguage == some .discussionContinuesWithoutRestatement) ||
   ((a.followUpLanguage == some .noProcedureSpecified) &&
    (a.chair == some .noDesignatedChair)))

/-- Waiting for volunteers before the whole group relies on the willingness that is missing. -/
def predictableSilence (a : Answer) : Bool :=
  (a.discussionFormat == .wholeGroup) && (a.speakingTurns == .volunteer)

/-- The plan depends on a chair, but says that there is none. -/
def chairNeededButAbsent (a : Answer) : Bool :=
  (a.chair == some .noDesignatedChair) &&
  ((a.speakingTurns == .calledOnByTheChair) || (a.japaneseUse == .onRequestToTheChair))

/-- A record that shows whether people take part by speaking. -/
def showsSpeaking (r : ParticipationRecordsItem) : Bool :=
  (r.measure == .peopleWhoSpeak) || (r.measure == .voluntaryContributions) ||
  (r.measure == .questionsAsked) || (r.measure == .responsesToColleagues)

def tracksSpeaking (a : Answer) : Bool :=
  a.participationRecords.any showsSpeaking

/-- Nothing is tracked, although tracking over time is promised. -/
def nothingTracked (a : Answer) : Bool :=
  a.participationRecords.length == 0

/-- Colleagues are graded on fluency, and nothing shows whether they take part. -/
def onlyGradesFluency (a : Answer) : Bool :=
  (a.participationRecords.any (fun r => r.measure == .spokenFluency)) && (!(tracksSpeaking a))

/-- Too little is said to run a meeting from. -/
def tooVague (a : Answer) : Bool :=
  decide (howMany [
    missing a.frequency,
    missing a.duration,
    missing a.chair,
    missing a.followUpLanguage,
    missing a.languageCorrection,
    missing a.feedbackMethod ] ≥ 4)

/-- Japanese at any time, with no word on how the talk returns to English. -/
def driftRisk (a : Answer) : Bool :=
  (a.japaneseUse == .atAnyPoint) &&
  ((missing a.followUpLanguage) || (a.followUpLanguage == some .noProcedureSpecified))

/-- Milder trouble with Japanese support: asking permission, or points that may stay
in Japanese. -/
def awkwardJapaneseSupport (a : Answer) : Bool :=
  (a.japaneseUse == .onRequestToTheChair) ||
  (a.followUpLanguage == some .discussionContinuesWithoutRestatement) ||
  ((a.japaneseUse == .atAnyPoint) &&
   (a.followUpLanguage == some .englishRestatementIsOptional))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- may be beyond the organizer's power and breeds resentment
    (a.attendance == .requiredAttendance, 1),
    -- people must improvise in English
    (!(a.advanceMaterials), 1),
    -- being put on the spot, worse before everyone
    (a.speakingTurns == .calledOnByTheChair,
      (if (a.discussionFormat == .wholeGroup) then 2 else 1)),
    -- Japanese support that is awkward or lets the meeting drift
    ((driftRisk a) || (awkwardJapaneseSupport a),
      (if (driftRisk a) then 2 else 1)),
    -- a language class, or no reason given for using English
    ((a.openingMessage == .practiceSpeakingEnglish) || (a.openingMessage == .noIntroduction), 1),
    -- only who came is recorded, not whether anyone spoke
    (!(tracksSpeaking a), 2) ]

def accepts (a : Answer) : Bool :=
  (frequencyOk a) &&
  (durationOk a) &&
  (workloadOk a) &&
  (!(framedAsTest a)) &&
  (!(nativeModelOnly a)) &&
  (!(correctedEveryTurn a)) &&
  (!(japaneseBanned a)) &&
  (!(turnsIntoJapanese a)) &&
  (!(predictableSilence a)) &&
  (!(chairNeededButAbsent a)) &&
  (!(nothingTracked a)) &&
  (!(onlyGradesFluency a)) &&
  (!(tooVague a)) &&
  (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «attendance» := «Attendance».«mixOfVoluntaryAndRequiredAttendance», «frequency» := some ((6 : Rat)), «duration» := some ((90 : Rat)), «chair» := some («Chair».«guestFacilitator»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«combineAcademicDiscussionAndLanguagePractice», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«takeTurnsInOrder», «japaneseUse» := «JapaneseUse».«duringDesignatedPartsOnly», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«afterDiscussion»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«questionsAsked», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((7 : Rat)), «duration» := some ((50 : Rat)), «chair» := some («Chair».«rotatingStaffMembers»), «advanceMaterials» := false, «openingMessage» := «OpeningMessage».«combineAcademicDiscussionAndLanguagePractice», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«atAnyPoint», «followUpLanguage» := some («FollowUpLanguage».«speakerRestatesItInEnglish»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«multipleMethods») } : Answer),
   ({ «attendance» := «Attendance».«requiredAttendance», «frequency» := some ((4 : Rat)), «duration» := some ((90 : Rat)), «chair» := some («Chair».«rotatingStaffMembers»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«combineAcademicDiscussionAndLanguagePractice», «discussionFormat» := «DiscussionFormat».«pairs», «speakingTurns» := «SpeakingTurns».«takeTurnsInOrder», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«speakerRestatesItInEnglish»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«privateConversation») } : Answer),
   ({ «attendance» := «Attendance».«mixOfVoluntaryAndRequiredAttendance», «frequency» := some ((12 : Rat)), «duration» := some ((30 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«duringDesignatedPartsOnly», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«email») } : Answer),
   ({ «attendance» := «Attendance».«mixOfVoluntaryAndRequiredAttendance», «frequency» := some ((5 : Rat)), «duration» := some ((50 : Rat)), «chair» := some («Chair».«guestFacilitator»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«duringDesignatedPartsOnly», «followUpLanguage» := some («FollowUpLanguage».«anotherParticipantRestatesItInEnglish»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«onlyOnRequest»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«multipleMethods») } : Answer),
   ({ «attendance» := «Attendance».«requiredAttendance», «frequency» := some ((3 : Rat)), «duration» := some ((75 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«duringDesignatedPartsOnly», «followUpLanguage» := some («FollowUpLanguage».«speakerRestatesItInEnglish»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«questionsAsked», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((6 : Rat)), «duration» := some ((45 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«anotherParticipantRestatesItInEnglish»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((9 : Rat)), «duration» := some ((30 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«discussionContinuesWithoutRestatement»), «speechModel» := «SpeechModel».«noSpeechModel», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«noFeedbackCollected») } : Answer),
   ({ «attendance» := «Attendance».«personalInvitation», «frequency» := some ((15 : Rat)), «duration» := some ((40 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«onRequestToTheChair», «followUpLanguage» := some («FollowUpLanguage».«discussionContinuesWithoutRestatement»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«questionsAsked», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«privateConversation») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((12 : Rat)), «duration» := some ((25 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := false, «openingMessage» := «OpeningMessage».«combineAcademicDiscussionAndLanguagePractice», «discussionFormat» := «DiscussionFormat».«pairs», «speakingTurns» := «SpeakingTurns».«takeTurnsInOrder», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«anotherParticipantRestatesItInEnglish»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«onlyOnRequest»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«questionsAsked», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((1 : Rat)), «duration» := some ((120 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«email») } : Answer),
   ({ «attendance» := «Attendance».«mixOfVoluntaryAndRequiredAttendance», «frequency» := some ((6 : Rat)), «duration» := some ((60 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«spokenFluency», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«personalInvitation», «frequency» := some ((4 : Rat)), «duration» := some ((60 : Rat)), «chair» := some («Chair».«guestFacilitator»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«combineAcademicDiscussionAndLanguagePractice», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«duringDesignatedPartsOnly», «followUpLanguage» := some («FollowUpLanguage».«anotherParticipantRestatesItInEnglish»), «speechModel» := «SpeechModel».«japaneseAccentedEnglish», «languageCorrection» := some («LanguageCorrection».«onlyOnRequest»), «participationRecords» := [], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«requiredAttendance», «frequency» := some ((7 : Rat)), «duration» := some ((50 : Rat)), «chair» := some («Chair».«rotatingStaffMembers»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«demonstrateEnglishSkills», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«takeTurnsInOrder», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«speakerRestatesItInEnglish»), «speechModel» := «SpeechModel».«nativeEnglishSpeakersOnly», «languageCorrection» := some («LanguageCorrection».«afterDiscussion»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«spokenFluency», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«spokenFluency», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«voluntaryContributions», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«groupDiscussion») } : Answer),
   ({ «attendance» := «Attendance».«requiredAttendance», «frequency» := some ((5 : Rat)), «duration» := some ((60 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := false, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«wholeGroup», «speakingTurns» := «SpeakingTurns».«calledOnByTheChair», «japaneseUse» := «JapaneseUse».«never», «followUpLanguage» := none, «speechModel» := «SpeechModel».«noSpeechModel», «languageCorrection» := some («LanguageCorrection».«onlyWhenMeaningIsUnclear»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«responsesToColleagues», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((6 : Rat)), «duration» := some ((60 : Rat)), «chair» := some («Chair».«noDesignatedChair»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«noIntroduction», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«questionsAsked», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«participantsThemselves») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((8 : Rat)), «duration» := some ((40 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«wholeGroup», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«atAnyPoint», «followUpLanguage» := some («FollowUpLanguage».«discussionContinuesWithoutRestatement»), «speechModel» := «SpeechModel».«noSpeechModel», «languageCorrection» := some («LanguageCorrection».«noCorrection»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«meetingSecretary») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«groupDiscussion») } : Answer),
   ({ «attendance» := «Attendance».«personalInvitation», «frequency» := some ((6 : Rat)), «duration» := some ((50 : Rat)), «chair» := some («Chair».«guestFacilitator»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«takeTurnsInOrder», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«speakerRestatesItInEnglish»), «speechModel» := «SpeechModel».«nativeEnglishSpeakersOnly», «languageCorrection» := some («LanguageCorrection».«duringEachTurn»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«spokenFluency», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«openInvitation», «frequency» := some ((6 : Rat)), «duration» := some ((60 : Rat)), «chair» := some («Chair».«sameOrganizerEachTime»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«smallGroups», «speakingTurns» := «SpeakingTurns».«volunteer», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«englishRestatementIsOptional»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«duringEachTurn»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«attendance», «recordLevel» := «ParticipationRecordsRecordLevel».«entireMeeting», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»), ({ «measure» := «ParticipationRecordsMeasure».«peopleWhoSpeak», «recordLevel» := «ParticipationRecordsRecordLevel».«discussionGroup», «recorder» := some («ParticipationRecordsRecorder».«facilitator») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«anonymousQuestionnaire») } : Answer),
   ({ «attendance» := «Attendance».«mixOfVoluntaryAndRequiredAttendance», «frequency» := some ((6 : Rat)), «duration» := some ((45 : Rat)), «chair» := some («Chair».«rotatingStaffMembers»), «advanceMaterials» := true, «openingMessage» := «OpeningMessage».«discussAcademicWork», «discussionFormat» := «DiscussionFormat».«combinationOfFormats», «speakingTurns» := «SpeakingTurns».«mixOfMethods», «japaneseUse» := «JapaneseUse».«whenStuckForWordsInEnglish», «followUpLanguage» := some («FollowUpLanguage».«anotherParticipantRestatesItInEnglish»), «speechModel» := «SpeechModel».«speakersWithARangeOfAccents», «languageCorrection» := some («LanguageCorrection».«onlyOnRequest»), «participationRecords» := [({ «measure» := «ParticipationRecordsMeasure».«spokenFluency», «recordLevel» := «ParticipationRecordsRecordLevel».«individualParticipant», «recorder» := some («ParticipationRecordsRecorder».«observer») } : «ParticipationRecordsItem»)], «feedbackMethod» := some («FeedbackMethod».«privateConversation») } : Answer)]

/-- How can I run regular academic meetings in English at a teacher training university in Japan when most of my colleagues share Japanese as a first language and are reluctant to speak English? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I run regular academic meetings in English at a teacher training university in Japan when most of my colleagues share Japanese as a first language and are reluctant to speak English?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R12.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R12
