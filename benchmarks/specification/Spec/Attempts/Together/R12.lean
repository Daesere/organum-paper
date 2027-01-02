import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R12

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

/-- Rule 1: Japanese is not banned. -/
def japaneseIsAllowed (a : Answer) : Bool :=
  !(a.japaneseUse == JapaneseUse.never)

/-- Rule 2: spoken English is not corrected during each turn; missing is fine. -/
def noCorrectionEachTurn (a : Answer) : Bool :=
  !(a.languageCorrection == some LanguageCorrection.duringEachTurn)

/-- Rule 3, first part: the opening does not ask people to demonstrate English skills. -/
def openingIsNotATest (a : Answer) : Bool :=
  !(a.openingMessage == OpeningMessage.demonstrateEnglishSkills)

/-- Rule 3, second part: an opening about practising English does not go with
required attendance or with correction after the discussion. -/
def openingIsNotALanguageClass (a : Answer) : Bool :=
  !(a.openingMessage == OpeningMessage.practiceSpeakingEnglish) ||
    (!(a.attendance == Attendance.requiredAttendance) &&
      !(a.languageCorrection == some LanguageCorrection.afterDiscussion))

/-- Rule 4: native speakers are not the only speech model. -/
def nativeSpeakersNotOnlyModel (a : Answer) : Bool :=
  !(a.speechModel == SpeechModel.nativeEnglishSpeakersOnly)

/-- Rule 5, helper: the record rates the fluency of a person or of a discussion group. -/
def ratesColleaguesFluency (r : ParticipationRecordsItem) : Bool :=
  (r.measure == ParticipationRecordsMeasure.spokenFluency) &&
    ((r.recordLevel == ParticipationRecordsRecordLevel.individualParticipant) ||
      (r.recordLevel == ParticipationRecordsRecordLevel.discussionGroup))

/-- Rule 5: every such fluency record is made by the participants themselves;
a missing recorder is refused. -/
def fluencyOnlySelfRated (a : Answer) : Bool :=
  (a.participationRecords.all fun r =>
    !(ratesColleaguesFluency r) ||
      (r.recorder == some ParticipationRecordsRecorder.participantsThemselves))

/-- Rule 6: if Japanese is welcome at any point, the follow-up leads back to English;
a missing follow-up is fine. -/
def unrestrictedJapaneseReturnsToEnglish (a : Answer) : Bool :=
  !(a.japaneseUse == JapaneseUse.atAnyPoint) ||
    (!(a.followUpLanguage == some FollowUpLanguage.discussionContinuesWithoutRestatement) &&
      !(a.followUpLanguage == some FollowUpLanguage.noProcedureSpecified))

/-- Rule 7, first part: 1 to 16 meetings per term, if given. -/
def frequencyIsBearable (a : Answer) : Bool :=
  missingOr a.frequency (fun f => within 1 16 f)

/-- Rule 7, second part: 15 to 150 minutes per meeting, if given. -/
def durationIsBearable (a : Answer) : Bool :=
  missingOr a.duration (fun d => within 15 150 d)

/-- Rule 7, third part: at most 1200 minutes per term, if both numbers are given. -/
def termLoadIsBearable (a : Answer) : Bool :=
  missingOr a.frequency (fun f =>
    missingOr a.duration (fun d => decide (f * d ≤ (1200 : Rat))))

/-- Rule 8: not whole group, without materials, and with turns by volunteering
or by being called on, all at once. -/
def wholeGroupHasSupport (a : Answer) : Bool :=
  !((a.discussionFormat == DiscussionFormat.wholeGroup) &&
    (!a.advanceMaterials) &&
    ((a.speakingTurns == SpeakingTurns.calledOnByTheChair) ||
      (a.speakingTurns == SpeakingTurns.volunteer)))

/-- Rule 9: not required attendance, being called on, and whole group, all at once. -/
def noDoubleCompulsion (a : Answer) : Bool :=
  !((a.attendance == Attendance.requiredAttendance) &&
    (a.speakingTurns == SpeakingTurns.calledOnByTheChair) &&
    (a.discussionFormat == DiscussionFormat.wholeGroup))

/-- Rule 10: without a designated chair, neither turns nor the use of Japanese
go through the chair; a missing chair is fine. -/
def noDutiesForAbsentChair (a : Answer) : Bool :=
  !(a.chair == some Chair.noDesignatedChair) ||
    (!(a.speakingTurns == SpeakingTurns.calledOnByTheChair) &&
      !(a.japaneseUse == JapaneseUse.onRequestToTheChair))

/-- Rule 11: some logistics are given, or else the plan says how language is handled:
a correction policy, or a follow-up other than "no procedure specified". -/
def enoughIsSaid (a : Answer) : Bool :=
  a.frequency.isSome ||
    a.duration.isSome ||
    a.chair.isSome ||
    a.languageCorrection.isSome ||
    knownAnd a.followUpLanguage (fun f => !(f == FollowUpLanguage.noProcedureSpecified))

/-- Rule 12: at most 10 participation records. -/
def recordKeepingIsManageable (a : Answer) : Bool :=
  decide (a.participationRecords.length ≤ 10)

/-- The answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  japaneseIsAllowed a &&
  noCorrectionEachTurn a &&
  openingIsNotATest a &&
  openingIsNotALanguageClass a &&
  nativeSpeakersNotOnlyModel a &&
  fluencyOnlySelfRated a &&
  unrestrictedJapaneseReturnsToEnglish a &&
  frequencyIsBearable a &&
  durationIsBearable a &&
  termLoadIsBearable a &&
  wholeGroupHasSupport a &&
  noDoubleCompulsion a &&
  noDutiesForAbsentChair a &&
  enoughIsSaid a &&
  recordKeepingIsManageable a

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
  ⟨"How can I run regular academic meetings in English at a teacher training university in Japan when most of my colleagues share Japanese as a first language and are reluctant to speak English?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R12.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Together.R12
