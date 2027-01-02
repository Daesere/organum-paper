import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R47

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

/-- Young people lead or co-lead this session. -/
def youthInLead (s : LiveSessionsItem) : Bool :=
  (s.sessionLead == .youngPeople) || (s.sessionLead == .youngPeopleAndAdultsTogether)

/-- The session is more than a round of hellos. -/
def isSubstantive (s : LiveSessionsItem) : Bool :=
  !(s.format == .introductions)

/-- The audience or the group takes part in this session. -/
def isInteractive (s : LiveSessionsItem) : Bool :=
  (s.format == .panelDiscussion) || (s.format == .smallGroupDiscussion)
    || (s.format == .creativeActivity) || (s.format == .audienceQuestions)

/-- Hands-on or small-group work, where a language gap is easier to bridge. -/
def isGroupWork (s : LiveSessionsItem) : Bool :=
  (s.format == .smallGroupDiscussion) || (s.format == .creativeActivity)

/-- Total minutes of the live event. -/
def totalMinutes (a : Answer) : Rat :=
  sumOf (a.liveSessions.map (fun s => s.duration))

/-- Minutes led or co-led by young people. -/
def youthMinutes (a : Answer) : Rat :=
  sumOf ((a.liveSessions.filter youthInLead).map (fun s => s.duration))

/-- Minutes that go to more than hellos. -/
def substantiveMinutes (a : Answer) : Rat :=
  sumOf ((a.liveSessions.filter isSubstantive).map (fun s => s.duration))

/-- A session too short to do what it is meant for. -/
def pointlessSession (s : LiveSessionsItem) : Bool :=
  (decide (s.duration ≤ 0))
    || ((isSubstantive s) && (decide (s.duration < 2)))
    || (((isGroupWork s) || (s.format == .panelDiscussion)) && (decide (s.duration < 5)))

/-- A head count must be a whole number. -/
def isWhole (x : Rat) : Bool := x.den == 1

def accepts (a : Answer) : Bool :=
  -- The request is about several countries; one country is another situation.
  let notSeveralCountries : Bool := decide (a.countryCount < 2)
  -- Dozens of countries cannot be handled by a planning team of this kind.
  let absurdlyManyCountries : Bool := decide (a.countryCount > 30)
  -- Half a country or half a person makes no sense in a plan.
  let brokenCounts : Bool :=
    !((isWhole a.countryCount) && (isWhole a.youthCount) && (isWhole a.adultCount))
  -- One or two young people are not a youth voice.
  let hardlyAnyYouth : Bool := decide (a.youthCount < 3)
  -- Such a crowd cannot plan one webinar together.
  let crowdNotTeam : Bool :=
    (decide (a.youthCount > 100)) || (decide (a.adultCount > 100))
  -- Half of the countries or more have no young person in the planning.
  let countriesWithoutYouth : Bool := decide (a.youthCount * 2 ≤ a.countryCount)
  -- The plan is about young people working with adult researchers.
  let noAdults : Bool := decide (a.adultCount < 1)
  -- Adults outnumber young people so far that the shared say is nominal.
  let adultsSwampYouth : Bool := decide (a.adultCount ≥ a.youthCount * 3)
  -- Too short for young people to shape anything.
  let planningTooShort : Bool := decide (a.planningPeriod < 2)
  -- Far too long for one webinar; young people drop out or age out.
  let planningTooLong : Bool := decide (a.planningPeriod > 78)
  -- Adults choose the topics, so there is no real say in planning.
  let adultsDecide : Bool := a.agendaDecisions == .adults
  -- Hardly any live programme beyond hellos (also true for an empty list).
  let noRealProgramme : Bool := decide (substantiveMinutes a < 15)
  -- Young people lead no real part of the event.
  let noYouthLedPart : Bool :=
    !(a.liveSessions.any (fun s =>
      (youthInLead s) && (isSubstantive s) && (decide (s.duration ≥ 5))))
  -- Young people lead only a token slice of the time.
  let tokenYouthTime : Bool := decide (youthMinutes a * 5 < totalMinutes a)
  -- The whole event is too short for several countries to contribute.
  let eventTooShort : Bool := decide (totalMinutes a < 30)
  -- The whole event is too long to sit through online.
  let eventTooLong : Bool := decide (totalMinutes a > 300)
  -- One session alone goes on for more than two hours.
  let endlessSession : Bool :=
    a.liveSessions.any (fun s => decide (s.duration > 120))
  -- A session has no usable time at all.
  let hasPointlessSession : Bool := a.liveSessions.any pointlessSession
  -- Nobody meets across borders before going live.
  let countriesNeverMeet : Bool :=
    (a.meetingArrangement == .localTeamsOnly) && (!a.advanceIntroductions)
      && (!(stated a.rehearsal (fun r => r)))
  -- Several languages, no interpretation, and nothing that bridges the gap.
  let noInterpretation : Bool :=
    stated a.webinarLanguage (fun l => l == .severalLanguagesWithoutInterpretation)
  let anyVisual : Bool := a.liveSessions.any (fun s => s.visualInput)
  let anyWritten : Bool := a.liveSessions.any (fun s => s.writtenInput)
  let anyGroupWork : Bool := a.liveSessions.any isGroupWork
  let languageShutsOut : Bool :=
    noInterpretation
      && (((!anyVisual) && (!anyWritten)) || ((!anyVisual) && (!anyGroupWork)))
  -- Teams new to each other, a rushed schedule and no early introductions.
  let rushedStrangers : Bool :=
    (decide (a.planningPeriod < 4))
      && (stated a.priorWork (fun m => decide (m < 1)))
      && (!a.advanceIntroductions)
  -- An impossible history of working together.
  let absurdPriorWork : Bool :=
    !(ifStated a.priorWork (fun m => within 0 240 m))
  let spoiled : Bool :=
    notSeveralCountries || absurdlyManyCountries || brokenCounts
      || hardlyAnyYouth || crowdNotTeam
      || countriesWithoutYouth || noAdults || adultsSwampYouth
      || planningTooShort || planningTooLong || adultsDecide
      || noRealProgramme || noYouthLedPart || tokenYouthTime
      || eventTooShort || eventTooLong || endlessSession || hasPointlessSession
      || countriesNeverMeet || languageShutsOut || rushedStrangers || absurdPriorWork
  -- The four facts that may be left out.
  let unstated : Nat :=
    howMany [missing a.priorWork, missing a.webinarLanguage,
      missing a.rehearsal, missing a.recording]
  -- Weaknesses that are forgiven alone.
  let doubts : Nat := weight [
    -- the team is thin or lopsided for the number of countries
    ((decide (a.adultCount ≥ a.youthCount * 2))
      || (decide (a.youthCount < a.countryCount))
      || (decide (a.adultCount * 2 < a.countryCount)), 1),
    -- a hurried schedule without earlier work, or a very drawn-out one
    (((decide (a.planningPeriod < 4))
        && (!(stated a.priorWork (fun m => decide (m ≥ 3)))))
      || (decide (a.planningPeriod > 52)), 2),
    -- little contact across borders before the event
    ((a.meetingArrangement == .localTeamsOnly) && (!a.advanceIntroductions), 2),
    -- several languages without interpretation
    (noInterpretation, 2),
    -- a live event with nothing interactive
    (!(a.liveSessions.any isInteractive), 2),
    -- all the optional details are missing
    (decide (unstated ≥ 4), 1)]
  (!spoiled) && (decide (doubts < 4))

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
  ⟨"How can we give young citizen scientists from several countries a real say in planning and running a webinar on social inclusion?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R47.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R47
