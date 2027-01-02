import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R47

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


/-- How the planning meetings are grouped by location. -/
inductive «MeetingArrangement» where
  /-- Local teams only -/
  | «localTeamsOnly»
  /-- Cross-country teams only -/
  | «crossCountryTeamsOnly»
  /-- Both local and cross-country teams -/
  | «bothLocalAndCrossCountryTeams»
  deriving DecidableEq, Repr

/-- Who makes the final choice of topics for the webinar. -/
inductive «AgendaDecisions» where
  /-- Young people -/
  | «youngPeople»
  /-- Adults -/
  | «adults»
  /-- Young people and adults together -/
  | «youngPeopleAndAdultsTogether»
  deriving DecidableEq, Repr

/-- How spoken languages are handled during the webinar. -/
inductive «WebinarLanguage» where
  /-- One shared language -/
  | «oneSharedLanguage»
  /-- Several languages with interpretation -/
  | «severalLanguagesWithInterpretation»
  /-- Several languages without interpretation -/
  | «severalLanguagesWithoutInterpretation»
  deriving DecidableEq, Repr

/-- The main activity in the session. -/
inductive «LiveSessionsFormat» where
  /-- Introductions -/
  | «introductions»
  /-- Presentation -/
  | «presentation»
  /-- Panel discussion -/
  | «panelDiscussion»
  /-- Small group discussion -/
  | «smallGroupDiscussion»
  /-- Creative activity -/
  | «creativeActivity»
  /-- Audience questions -/
  | «audienceQuestions»
  deriving DecidableEq, Repr

/-- Who leads the session. -/
inductive «LiveSessionsSessionLead» where
  /-- Young people -/
  | «youngPeople»
  /-- Adults -/
  | «adults»
  /-- Young people and adults together -/
  | «youngPeopleAndAdultsTogether»
  deriving DecidableEq, Repr

/-- one of: The sessions in the live webinar, in running order. -/
structure «LiveSessionsItem» where
  /-- The main activity in the session. -/
  «format» : «LiveSessionsFormat»
  /-- Time set aside for the session, in minutes. -/
  «duration» : Rat
  /-- Who leads the session. -/
  «sessionLead» : «LiveSessionsSessionLead»
  /-- Whether participants can contribute in writing during the session. -/
  «writtenInput» : Bool
  /-- Whether participants can contribute pictures or drawings during the session. -/
  «visualInput» : Bool
  deriving DecidableEq, Repr

/-- A webinar plan that sets out how young citizen scientists and adult researchers across countries will work together from the first planning meeting through the live event. -/
structure Answer where
  /-- Number of countries taking part in the webinar. -/
  «countryCount» : Rat
  /-- Number of young citizen scientists on the planning team. -/
  «youthCount» : Rat
  /-- Number of adult researchers on the planning team. -/
  «adultCount» : Rat
  /-- How long the local youth and adult teams have worked together before webinar planning starts, in months. -/
  «priorWork» : Option (Rat)
  /-- Time from the first planning meeting to the webinar, in weeks. -/
  «planningPeriod» : Rat
  /-- How the planning meetings are grouped by location. -/
  «meetingArrangement» : «MeetingArrangement»
  /-- Who makes the final choice of topics for the webinar. -/
  «agendaDecisions» : «AgendaDecisions»
  /-- Whether each local team chooses examples from its own community to share during the webinar. -/
  «localContent» : Bool
  /-- Whether young people meet researchers from other countries before the live event. -/
  «advanceIntroductions» : Bool
  /-- How spoken languages are handled during the webinar. -/
  «webinarLanguage» : Option («WebinarLanguage»)
  /-- The sessions in the live webinar, in running order. -/
  «liveSessions» : List «LiveSessionsItem»
  /-- Whether the team holds a rehearsal before the webinar. -/
  «rehearsal» : Option (Bool)
  /-- Whether the live webinar will be recorded. -/
  «recording» : Option (Bool)
  deriving DecidableEq, Repr

/-- Summed minutes of the live sessions that pass `p`. -/
def minutesWhere (a : Answer) (p : LiveSessionsItem → Bool) : Rat :=
  total ((a.liveSessions.filter p).map fun s => s.duration)

/-- Total live time: minutes of all sessions. -/
def totalLiveTime (a : Answer) : Rat :=
  total (a.liveSessions.map fun s => s.duration)

/-- The session is not an introductions session. -/
def isContent (s : LiveSessionsItem) : Bool :=
  !(s.format == LiveSessionsFormat.introductions)

/-- Content time: minutes of all sessions that are not introductions. -/
def contentTime (a : Answer) : Rat :=
  minutesWhere a isContent

/-- The session is led by young people, alone or together with adults. -/
def isYouthLed (s : LiveSessionsItem) : Bool :=
  (s.sessionLead == LiveSessionsSessionLead.youngPeople) ||
  (s.sessionLead == LiveSessionsSessionLead.youngPeopleAndAdultsTogether)

/-- There is at least one live session. -/
def hasSessions (a : Answer) : Bool :=
  !(a.liveSessions.isEmpty)

/-- Rule 1: young people choose the topics, alone or together with adults. -/
def topicsOk (a : Answer) : Bool :=
  (a.agendaDecisions == AgendaDecisions.youngPeople) ||
  (a.agendaDecisions == AgendaDecisions.youngPeopleAndAdultsTogether)

/-- Rule 2: from 2 to 25 countries. -/
def countriesOk (a : Answer) : Bool :=
  within 2 25 a.countryCount

/-- Rule 3: from 3 to 60 young people, and at least as many as countries. -/
def youthOk (a : Answer) : Bool :=
  within 3 60 a.youthCount && decide (a.countryCount ≤ a.youthCount)

/-- Rule 4: from 1 to 40 adults, and at most 2 times the young people. -/
def adultsOk (a : Answer) : Bool :=
  within 1 40 a.adultCount && decide (a.adultCount ≤ 2 * a.youthCount)

/-- Rule 5: from 2 to 52 weeks of planning. -/
def planningOk (a : Answer) : Bool :=
  within 2 52 a.planningPeriod

/-- Rule 6: if prior work is given and under 1 month, at least 4 weeks of planning. -/
def newTeamsOk (a : Answer) : Bool :=
  missingOr a.priorWork (fun (m : Rat) =>
    decide (1 ≤ m) || decide (4 ≤ a.planningPeriod))

/-- Rule 7: not local teams only without advance introductions. -/
def countriesLinked (a : Answer) : Bool :=
  !((a.meetingArrangement == MeetingArrangement.localTeamsOnly) && !a.advanceIntroductions)

/-- Rule 8: sessions exist, each is over 0 and at most 100 minutes, total is 30 to 240 minutes. -/
def liveEventOk (a : Answer) : Bool :=
  hasSessions a &&
  (a.liveSessions.all fun s => decide (0 < s.duration) && decide (s.duration ≤ 100)) &&
  within 30 240 (totalLiveTime a)

/-- Rule 9: sessions exist, and content time is at least half of total live time. -/
def mostlyContent (a : Answer) : Bool :=
  hasSessions a && decide ((1/2 : Rat) * totalLiveTime a ≤ contentTime a)

/-- Rule 10 (a): youth-led content is at least one fifth of content time. -/
def youthShareOk (a : Answer) : Bool :=
  decide ((1/5 : Rat) * contentTime a ≤ minutesWhere a (fun s => isYouthLed s && isContent s))

/-- The format is a presentation, panel, small group discussion or audience questions. -/
def isSubstantial (s : LiveSessionsItem) : Bool :=
  (s.format == LiveSessionsFormat.presentation) ||
  (s.format == LiveSessionsFormat.panelDiscussion) ||
  (s.format == LiveSessionsFormat.smallGroupDiscussion) ||
  (s.format == LiveSessionsFormat.audienceQuestions)

/-- Rule 10 (b): a youth-led substantial session, or youth-led creative activity
that is at least one third of content time. -/
def youthSubstanceOk (a : Answer) : Bool :=
  (a.liveSessions.any fun s => isYouthLed s && isSubstantial s) ||
  decide ((1/3 : Rat) * contentTime a ≤
    minutesWhere a (fun s => isYouthLed s && (s.format == LiveSessionsFormat.creativeActivity)))

/-- Rule 10: sessions exist, and both parts (a) and (b) hold. -/
def youthRunSubstance (a : Answer) : Bool :=
  hasSessions a && youthShareOk a && youthSubstanceOk a

/-- The format is a small group discussion, creative activity or audience questions. -/
def isInteractive (s : LiveSessionsItem) : Bool :=
  (s.format == LiveSessionsFormat.smallGroupDiscussion) ||
  (s.format == LiveSessionsFormat.creativeActivity) ||
  (s.format == LiveSessionsFormat.audienceQuestions)

/-- Rule 11: written or visual input somewhere, or an interactive session in an event
that is not known to use one shared language. -/
def participantsContribute (a : Answer) : Bool :=
  (a.liveSessions.any fun s => s.writtenInput || s.visualInput) ||
  ((missingOr a.webinarLanguage (fun (l : WebinarLanguage) =>
      !(l == WebinarLanguage.oneSharedLanguage))) &&
    (a.liveSessions.any fun s => isInteractive s))

/-- The format is a small group discussion or a creative activity. -/
def isGroupWork (s : LiveSessionsItem) : Bool :=
  (s.format == LiveSessionsFormat.smallGroupDiscussion) ||
  (s.format == LiveSessionsFormat.creativeActivity)

/-- Rule 12: with several languages and no interpretation, group work is at least
half of total live time. -/
def peopleCanFollow (a : Answer) : Bool :=
  missingOr a.webinarLanguage (fun (l : WebinarLanguage) =>
    !(l == WebinarLanguage.severalLanguagesWithoutInterpretation) ||
    decide ((1/2 : Rat) * totalLiveTime a ≤ minutesWhere a isGroupWork))

/-- The answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  topicsOk a &&
  countriesOk a &&
  youthOk a &&
  adultsOk a &&
  planningOk a &&
  newTeamsOk a &&
  countriesLinked a &&
  liveEventOk a &&
  mostlyContent a &&
  youthRunSubstance a &&
  participantsContribute a &&
  peopleCanFollow a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «countryCount» := (4 : Rat), «youthCount» := (8 : Rat), «adultCount» := (10 : Rat), «priorWork» := some ((3 : Rat)), «planningPeriod» := (10 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (6 : Rat), «adultCount» := (6 : Rat), «priorWork» := some ((0 : Rat)), «planningPeriod» := (12 : Rat), «meetingArrangement» := «MeetingArrangement».«crossCountryTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := false, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (35 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (5 : Rat), «youthCount» := (15 : Rat), «adultCount» := (5 : Rat), «priorWork» := some ((9 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := none, «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (35 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (false) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (6 : Rat), «adultCount» := (4 : Rat), «priorWork» := some ((18 : Rat)), «planningPeriod» := (6 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (false), «recording» := some (true) } : Answer),
   ({ «countryCount» := (4 : Rat), «youthCount» := (8 : Rat), «adultCount» := (12 : Rat), «priorWork» := some ((3 : Rat)), «planningPeriod» := (9 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (8 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (12 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (false) } : Answer),
   ({ «countryCount» := (5 : Rat), «youthCount» := (15 : Rat), «adultCount» := (5 : Rat), «priorWork» := some ((6 : Rat)), «planningPeriod» := (6 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«creativeActivity», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (false) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (3 : Rat), «adultCount» := (3 : Rat), «priorWork» := some ((9 : Rat)), «planningPeriod» := (5 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (5 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (9 : Rat), «adultCount» := (3 : Rat), «priorWork» := some ((12 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (false) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (12 : Rat), «adultCount» := (6 : Rat), «priorWork» := some ((36 : Rat)), «planningPeriod» := (4 : Rat), «meetingArrangement» := «MeetingArrangement».«crossCountryTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := false, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«creativeActivity», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«creativeActivity», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»)], «rehearsal» := some (false), «recording» := some (false) } : Answer),
   ({ «countryCount» := (5 : Rat), «youthCount» := (10 : Rat), «adultCount» := (5 : Rat), «priorWork» := some ((24 : Rat)), «planningPeriod» := (20 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«creativeActivity», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := none } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «countryCount» := (4 : Rat), «youthCount» := (8 : Rat), «adultCount» := (4 : Rat), «priorWork» := some ((0 : Rat)), «planningPeriod» := (1 / 100 : Rat), «meetingArrangement» := «MeetingArrangement».«crossCountryTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«creativeActivity», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (false), «recording» := some (false) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (9 : Rat), «adultCount» := (0 : Rat), «priorWork» := some ((6 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«crossCountryTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeople», «localContent» := true, «advanceIntroductions» := false, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (1 : Rat), «adultCount» := (10 : Rat), «priorWork» := some ((6 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (4 : Rat), «youthCount» := (12 : Rat), «adultCount» := (8 : Rat), «priorWork» := some ((12 : Rat)), «planningPeriod» := (7 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«adults», «localContent» := false, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (5 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (45 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (9 : Rat), «adultCount» := (6 : Rat), «priorWork» := some ((6 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (5 : Rat), «youthCount» := (15 : Rat), «adultCount» := (10 : Rat), «priorWork» := some ((8 : Rat)), «planningPeriod» := (6 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (5 : Rat), «youthCount» := (20 : Rat), «adultCount» := (10 : Rat), «priorWork» := some ((0 : Rat)), «planningPeriod» := (1 : Rat), «meetingArrangement» := «MeetingArrangement».«localTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := false, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithoutInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (false), «recording» := some (true) } : Answer),
   ({ «countryCount» := (4 : Rat), «youthCount» := (12 : Rat), «adultCount» := (8 : Rat), «priorWork» := some ((3 : Rat)), «planningPeriod» := (10 : Rat), «meetingArrangement» := «MeetingArrangement».«localTeamsOnly», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := false, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (10 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := true } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«smallGroupDiscussion», «duration» := (25 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (4 : Rat), «youthCount» := (16 : Rat), «adultCount» := (8 : Rat), «priorWork» := some ((10 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«adults», «localContent» := false, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«severalLanguagesWithInterpretation»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (5 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeople», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«presentation», «duration» := (30 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«panelDiscussion», «duration» := (35 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»), ({ «format» := «LiveSessionsFormat».«audienceQuestions», «duration» := (20 : Rat), «sessionLead» := «LiveSessionsSessionLead».«adults», «writtenInput» := true, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer),
   ({ «countryCount» := (3 : Rat), «youthCount» := (9 : Rat), «adultCount» := (6 : Rat), «priorWork» := some ((6 : Rat)), «planningPeriod» := (8 : Rat), «meetingArrangement» := «MeetingArrangement».«bothLocalAndCrossCountryTeams», «agendaDecisions» := «AgendaDecisions».«youngPeopleAndAdultsTogether», «localContent» := true, «advanceIntroductions» := true, «webinarLanguage» := some («WebinarLanguage».«oneSharedLanguage»), «liveSessions» := [({ «format» := «LiveSessionsFormat».«introductions», «duration» := (15 : Rat), «sessionLead» := «LiveSessionsSessionLead».«youngPeopleAndAdultsTogether», «writtenInput» := false, «visualInput» := false } : «LiveSessionsItem»)], «rehearsal» := some (true), «recording» := some (true) } : Answer)]

/-- How can we give young citizen scientists from several countries a real say in planning and running a webinar on social inclusion? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can we give young citizen scientists from several countries a real say in planning and running a webinar on social inclusion?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R47.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R47
