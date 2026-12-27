import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R13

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


/-- How participants were recruited. -/
inductive «Recruitment» where
  /-- Online survey panels -/
  | «onlineSurveyPanels»
  /-- Social media ads -/
  | «socialMediaAds»
  /-- Public invitations -/
  | «publicInvitations»
  /-- Population registers -/
  | «populationRegisters»
  /-- Other -/
  | «other»
  /-- Mixed sources -/
  | «mixedSources»
  deriving DecidableEq, Repr

/-- How the videos presented their material. -/
inductive «VideoFormat» where
  /-- Animation -/
  | «animation»
  /-- Presenter speaking to camera -/
  | «presenterSpeakingToCamera»
  /-- Narrated footage -/
  | «narratedFootage»
  /-- Text on screen -/
  | «textOnScreen»
  /-- Mixed formats -/
  | «mixedFormats»
  deriving DecidableEq, Repr

/-- How the study measured support for democracy. -/
inductive «SupportMeasure» where
  /-- Single survey question -/
  | «singleSurveyQuestion»
  /-- Score from several survey questions -/
  | «scoreFromSeveralSurveyQuestions»
  /-- Choice between political systems -/
  | «choiceBetweenPoliticalSystems»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The main subject of the video. -/
inductive «VideoGroupsMessage» where
  /-- Civic rights -/
  | «civicRights»
  /-- Separation of powers -/
  | «separationOfPowers»
  /-- Economic and social outcomes -/
  | «economicAndSocialOutcomes»
  /-- Several arguments for democracy -/
  | «severalArgumentsForDemocracy»
  /-- Topic unrelated to democracy -/
  | «topicUnrelatedToDemocracy»
  /-- Other argument for democracy -/
  | «otherArgumentForDemocracy»
  deriving DecidableEq, Repr

/-- one of: The videos shown and the results for the people assigned to each one. -/
structure «VideoGroupsItem» where
  /-- The main subject of the video. -/
  «message» : «VideoGroupsMessage»
  /-- Length of the video, in seconds. -/
  «duration» : Option (Rat)
  /-- Number of participants assigned to the video, in people. -/
  «groupSize» : Rat
  /-- Average support for democracy at the first survey after viewing, in points on a 0–100 scale. -/
  «initialSupport» : Rat
  /-- Average support for democracy at the last follow-up survey, in points on a 0–100 scale. -/
  «followUpSupport» : Option (Rat)
  deriving DecidableEq, Repr

/-- How countries were weighted when combining the results. -/
inductive «CountryWeighting» where
  /-- Equal weight per country -/
  | «equalWeightPerCountry»
  /-- By number of participants -/
  | «byNumberOfParticipants»
  /-- By population size -/
  | «byPopulationSize»
  /-- Other weighting -/
  | «otherWeighting»
  /-- Results not combined -/
  | «resultsNotCombined»
  deriving DecidableEq, Repr

/-- A completed online experiment comparing how much people supported democracy after watching videos that made different arguments for it. -/
structure Answer where
  /-- Number of countries where participants lived, in countries. -/
  «countryCount» : Rat
  /-- How participants were recruited. -/
  «recruitment» : Option («Recruitment»)
  /-- Minimum age for taking part, in years. -/
  «minimumAge» : Option (Rat)
  /-- Whether participants were assigned to videos at random. -/
  «randomAssignment» : Bool
  /-- Whether participants were asked about their support for democracy before watching a video. -/
  «baselineSurvey» : Bool
  /-- How the videos presented their material. -/
  «videoFormat» : Option («VideoFormat»)
  /-- How the study measured support for democracy. -/
  «supportMeasure» : «SupportMeasure»
  /-- Time between the video and the first survey after viewing, in hours. -/
  «firstSurveyDelay» : Rat
  /-- Time between the video and the last follow-up survey, in days. -/
  «followUpDelay» : Option (Rat)
  /-- The videos shown and the results for the people assigned to each one. -/
  «videoGroups» : List «VideoGroupsItem»
  /-- Whether participants answered questions testing their knowledge of democracy. -/
  «knowledgeTest» : Option (Bool)
  /-- Whether participants were asked how they would vote in a hypothetical election involving a candidate who opposed democratic rules. -/
  «candidateChoice» : Option (Bool)
  /-- How countries were weighted when combining the results. -/
  «countryWeighting» : Option («CountryWeighting»)
  deriving DecidableEq, Repr

/-- The five kinds of message that argue for democracy. -/
def argumentMessages : List VideoGroupsMessage :=
  [VideoGroupsMessage.civicRights,
   VideoGroupsMessage.separationOfPowers,
   VideoGroupsMessage.economicAndSocialOutcomes,
   VideoGroupsMessage.severalArgumentsForDemocracy,
   VideoGroupsMessage.otherArgumentForDemocracy]

/-- All entries of `videoGroups` with the message `m`. -/
def groupsWith (a : Answer) (m : VideoGroupsMessage) : List VideoGroupsItem :=
  a.videoGroups.filter fun g => g.message == m

/-- Pooled size: the sum of `groupSize` over all entries with the message `m`. -/
def pooledSize (a : Answer) (m : VideoGroupsMessage) : Rat :=
  total ((groupsWith a m).map fun g => g.groupSize)

/-- Tested messages: argument messages with a pooled size of at least 50, each listed once. -/
def testedMessages (a : Answer) : List VideoGroupsMessage :=
  argumentMessages.filter fun m => decide (50 ≤ pooledSize a m)

/-- The given durations of the entries with the message `m`; missing ones are left out. -/
def givenDurations (a : Answer) (m : VideoGroupsMessage) : List Rat :=
  (groupsWith a m).filterMap fun g => g.duration

/-- Plain average of a list that is not empty. -/
def plainAverage (ds : List Rat) : Rat :=
  total ds / total (ds.map fun _ => (1 : Rat))

/-- Average duration of each tested message that has at least one given duration. -/
def averageDurations (a : Answer) : List Rat :=
  (((testedMessages a).map fun m => givenDurations a m).filter fun ds => !(ds.isEmpty)).map
    fun ds => plainAverage ds

/-- Rule 1: participants were assigned to videos at random. -/
def randomlyAssigned (a : Answer) : Bool :=
  a.randomAssignment

/-- Rule 2: at least two different tested messages. -/
def comparesMessages (a : Answer) : Bool :=
  decide (2 ≤ (testedMessages a).length)

/-- Rule 3: a baseline survey, or at least 50 people who saw an unrelated video. -/
def hasReferencePoint (a : Answer) : Bool :=
  a.baselineSurvey ||
    decide (50 ≤ pooledSize a VideoGroupsMessage.topicUnrelatedToDemocracy)

/-- Rule 4: every given duration of an argument group is from 5 to 900 seconds. -/
def onlineVideoLength (a : Answer) : Bool :=
  (a.videoGroups.all fun g =>
    (g.message == VideoGroupsMessage.topicUnrelatedToDemocracy) ||
      (missingOr g.duration fun d => within 5 900 d))

/-- Rule 5: the largest average duration is at most 4 times the smallest,
    said as: each average is at most 4 times each other average. -/
def lengthsComparable (a : Answer) : Bool :=
  ((averageDurations a).all fun x =>
    ((averageDurations a).all fun y => decide (x ≤ 4 * y)))

/-- Rule 6: the first survey came at most 720 hours after the video. -/
def firstSurveySoonEnough (a : Answer) : Bool :=
  decide (a.firstSurveyDelay ≤ 720)

/-- Rule 7: the minimum age, if given, is from 10 to 30 years. -/
def ordinaryViewers (a : Answer) : Bool :=
  (missingOr a.minimumAge fun y => within 10 30 y)

/-- The weighting is one in which each country's result counts separately. -/
def countriesCountSeparately (a : Answer) : Bool :=
  (a.countryWeighting == some CountryWeighting.byPopulationSize) ||
  (a.countryWeighting == some CountryWeighting.equalWeightPerCountry) ||
  (a.countryWeighting == some CountryWeighting.resultsNotCombined)

/-- Rule 8: if countries count separately, at least two different tested messages
    each have a pooled size of at least 5 times the number of countries. -/
def enoughPeoplePerCountry (a : Answer) : Bool :=
  (!(countriesCountSeparately a)) ||
    decide (2 ≤ ((testedMessages a).filter fun m =>
      decide (5 * a.countryCount ≤ pooledSize a m)).length)

/-- An answer is accepted if it meets all eight rules. -/
def accepts (a : Answer) : Bool :=
  randomlyAssigned a &&
  comparesMessages a &&
  hasReferencePoint a &&
  onlineVideoLength a &&
  lengthsComparable a &&
  firstSurveySoonEnough a &&
  ordinaryViewers a &&
  enoughPeoplePerCountry a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«publicInvitations»), «minimumAge» := some ((21 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«textOnScreen»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (1 / 4 : Rat), «followUpDelay» := some ((7 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((45 : Rat)), «groupSize» := (375 : Rat), «initialSupport» := (362 / 5 : Rat), «followUpSupport» := some ((359 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((45 : Rat)), «groupSize» := (378 : Rat), «initialSupport» := (362 / 5 : Rat), «followUpSupport» := some ((359 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((45 : Rat)), «groupSize» := (372 : Rat), «initialSupport» := (723 / 10 : Rat), «followUpSupport» := some ((719 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (2 : Rat), «recruitment» := some («Recruitment».«publicInvitations»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«mixedFormats»), «supportMeasure» := «SupportMeasure».«singleSurveyQuestion», «firstSurveyDelay» := (1 : Rat), «followUpDelay» := some ((7 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((30 : Rat)), «groupSize» := (154 : Rat), «initialSupport» := (336 / 5 : Rat), «followUpSupport» := some ((329 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((30 : Rat)), «groupSize» := (149 : Rat), «initialSupport» := (145 / 2 : Rat), «followUpSupport» := some ((691 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((30 : Rat)), «groupSize» := (152 : Rat), «initialSupport» := (342 / 5 : Rat), «followUpSupport» := some ((663 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((30 : Rat)), «groupSize» := (147 : Rat), «initialSupport» := (619 / 10 : Rat), «followUpSupport» := some ((62 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := none, «candidateChoice» := none, «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (2 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«singleSurveyQuestion», «firstSurveyDelay» := (48 : Rat), «followUpDelay» := some ((180 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((240 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (369 / 5 : Rat), «followUpSupport» := some ((741 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((240 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (391 / 5 : Rat), «followUpSupport» := some ((353 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((240 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (701 / 10 : Rat), «followUpSupport» := some ((703 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (4 : Rat), «recruitment» := some («Recruitment».«populationRegisters»), «minimumAge» := some ((16 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«narratedFootage»), «supportMeasure» := «SupportMeasure».«choiceBetweenPoliticalSystems», «firstSurveyDelay» := (24 : Rat), «followUpDelay» := some ((90 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((180 : Rat)), «groupSize» := (1600 : Rat), «initialSupport» := (325 / 4 : Rat), «followUpSupport» := some ((157 / 2 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((180 : Rat)), «groupSize» := (1600 : Rat), «initialSupport» := (85 : Rat), «followUpSupport» := some ((82 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((180 : Rat)), «groupSize» := (1600 : Rat), «initialSupport» := (159 / 2 : Rat), «followUpSupport» := some ((77 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((180 : Rat)), «groupSize» := (1600 : Rat), «initialSupport» := (76 : Rat), «followUpSupport» := some ((153 / 2 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«byNumberOfParticipants») } : Answer),
   ({ «countryCount» := (4 : Rat), «recruitment» := some («Recruitment».«socialMediaAds»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«textOnScreen»), «supportMeasure» := «SupportMeasure».«choiceBetweenPoliticalSystems», «firstSurveyDelay» := (48 : Rat), «followUpDelay» := some ((45 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((60 : Rat)), «groupSize» := (356 : Rat), «initialSupport» := (64 : Rat), «followUpSupport» := some ((316 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((60 : Rat)), «groupSize» := (348 : Rat), «initialSupport» := (137 / 2 : Rat), «followUpSupport» := some ((671 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((60 : Rat)), «groupSize» := (351 : Rat), «initialSupport» := (334 / 5 : Rat), «followUpSupport» := some ((65 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((60 : Rat)), «groupSize» := (345 : Rat), «initialSupport» := (603 / 10 : Rat), «followUpSupport» := some ((601 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«byNumberOfParticipants») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := none, «minimumAge» := none, «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := none, «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := none, «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := none, «groupSize» := (508 : Rat), «initialSupport» := (332 / 5 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := none, «groupSize» := (497 : Rat), «initialSupport» := (641 / 10 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := none, «groupSize» := (502 : Rat), «initialSupport» := (71 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := none, «groupSize» := (511 : Rat), «initialSupport» := (687 / 10 : Rat), «followUpSupport» := none } : «VideoGroupsItem»)], «knowledgeTest» := none, «candidateChoice» := none, «countryWeighting» := none } : Answer),
   ({ «countryCount» := (12 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (1 / 4 : Rat), «followUpDelay» := some ((14 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((90 : Rat)), «groupSize» := (705 : Rat), «initialSupport» := (139 / 2 : Rat), «followUpSupport» := some ((681 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((95 : Rat)), «groupSize» := (698 : Rat), «initialSupport» := (336 / 5 : Rat), «followUpSupport» := some ((66 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((88 : Rat)), «groupSize» := (712 : Rat), «initialSupport» := (359 / 5 : Rat), «followUpSupport» := some ((347 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((92 : Rat)), «groupSize» := (701 : Rat), «initialSupport» := (703 / 10 : Rat), «followUpSupport» := some ((687 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((85 : Rat)), «groupSize» := (694 : Rat), «initialSupport» := (669 / 10 : Rat), «followUpSupport» := some ((329 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((90 : Rat)), «groupSize» := (710 : Rat), «initialSupport» := (125 / 2 : Rat), «followUpSupport» := some ((312 / 5 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«byPopulationSize») } : Answer),
   ({ «countryCount» := (12 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«animation»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((30 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((120 : Rat)), «groupSize» := (2400 : Rat), «initialSupport» := (392 / 5 : Rat), «followUpSupport» := some ((376 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((120 : Rat)), «groupSize» := (2400 : Rat), «initialSupport» := (741 / 10 : Rat), «followUpSupport» := some ((364 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((120 : Rat)), «groupSize» := (2400 : Rat), «initialSupport» := (363 / 5 : Rat), «followUpSupport» := some ((719 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (2400 : Rat), «initialSupport» := (767 / 10 : Rat), «followUpSupport» := some ((743 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (2400 : Rat), «initialSupport» := (703 / 10 : Rat), «followUpSupport» := some ((141 / 2 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := none, «minimumAge» := none, «randomAssignment» := true, «baselineSurvey» := false, «videoFormat» := none, «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := none, «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((90 : Rat)), «groupSize» := (1500 : Rat), «initialSupport» := (831 / 10 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((90 : Rat)), «groupSize» := (1500 : Rat), «initialSupport» := (155 / 2 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((90 : Rat)), «groupSize» := (1500 : Rat), «initialSupport» := (396 / 5 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((90 : Rat)), «groupSize» := (1500 : Rat), «initialSupport» := (377 / 5 : Rat), «followUpSupport» := none } : «VideoGroupsItem»)], «knowledgeTest» := none, «candidateChoice» := none, «countryWeighting» := none } : Answer),
   ({ «countryCount» := (3 : Rat), «recruitment» := some («Recruitment».«socialMediaAds»), «minimumAge» := some ((16 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«narratedFootage»), «supportMeasure» := «SupportMeasure».«choiceBetweenPoliticalSystems», «firstSurveyDelay» := (2 : Rat), «followUpDelay» := some ((14 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((150 : Rat)), «groupSize» := (810 : Rat), «initialSupport» := (623 / 10 : Rat), «followUpSupport» := some ((619 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((148 : Rat)), «groupSize» := (795 : Rat), «initialSupport» := (621 / 10 : Rat), «followUpSupport» := some ((62 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((152 : Rat)), «groupSize» := (804 : Rat), «initialSupport» := (125 / 2 : Rat), «followUpSupport» := some ((311 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((150 : Rat)), «groupSize» := (815 : Rat), «initialSupport» := (312 / 5 : Rat), «followUpSupport» := some ((621 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«byNumberOfParticipants») } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «countryCount» := (3 : Rat), «recruitment» := some («Recruitment».«populationRegisters»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := false, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«choiceBetweenPoliticalSystems», «firstSurveyDelay» := (24 : Rat), «followUpDelay» := some ((60 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((150 : Rat)), «groupSize» := (1000 : Rat), «initialSupport» := (89 : Rat), «followUpSupport» := some ((87 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((150 : Rat)), «groupSize» := (1000 : Rat), «initialSupport» := (71 : Rat), «followUpSupport» := some ((70 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((150 : Rat)), «groupSize» := (1000 : Rat), «initialSupport» := (58 : Rat), «followUpSupport» := some ((57 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«publicInvitations»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«animation»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((28 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((180 : Rat)), «groupSize» := (600 : Rat), «initialSupport» := (387 / 5 : Rat), «followUpSupport» := some ((151 / 2 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((180 : Rat)), «groupSize» := (600 : Rat), «initialSupport» := (847 / 10 : Rat), «followUpSupport» := some ((813 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«severalArgumentsForDemocracy», «duration» := some ((180 : Rat)), «groupSize» := (600 : Rat), «initialSupport» := (361 / 5 : Rat), «followUpSupport» := some ((358 / 5 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (3 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«narratedFootage»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((30 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((10 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (356 / 5 : Rat), «followUpSupport» := some ((141 / 2 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((300 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (384 / 5 : Rat), «followUpSupport» := some ((747 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((2700 : Rat)), «groupSize» := (1200 : Rat), «initialSupport» := (423 / 5 : Rat), «followUpSupport» := some ((813 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«narratedFootage»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((14 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((30 : Rat)), «groupSize» := (502 : Rat), «initialSupport» := (317 / 5 : Rat), «followUpSupport» := some ((621 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((180 : Rat)), «groupSize» := (498 : Rat), «initialSupport» := (697 / 10 : Rat), «followUpSupport» := some ((673 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((420 : Rat)), «groupSize» := (505 : Rat), «initialSupport» := (721 / 10 : Rat), «followUpSupport» := some ((349 / 5 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (4 : Rat), «recruitment» := some («Recruitment».«socialMediaAds»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«singleSurveyQuestion», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((7 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((100 : Rat)), «groupSize» := (1300 : Rat), «initialSupport» := (821 / 10 : Rat), «followUpSupport» := some ((398 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((100 : Rat)), «groupSize» := (1300 : Rat), «initialSupport» := (359 / 5 : Rat), «followUpSupport» := some ((709 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((100 : Rat)), «groupSize» := (1300 : Rat), «initialSupport» := (153 / 2 : Rat), «followUpSupport» := some ((741 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((100 : Rat)), «groupSize» := (1300 : Rat), «initialSupport» := (697 / 10 : Rat), «followUpSupport» := some ((347 / 5 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«byNumberOfParticipants») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := false, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«animation»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((30 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((120 : Rat)), «groupSize» := (2500 : Rat), «initialSupport» := (793 / 10 : Rat), «followUpSupport» := some ((771 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (4 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«animation»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((30 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((120 : Rat)), «groupSize» := (850 : Rat), «initialSupport» := (356 / 5 : Rat), «followUpSupport» := some ((137 / 2 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (845 : Rat), «initialSupport» := (651 / 10 : Rat), «followUpSupport» := some ((649 / 10 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (true), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«socialMediaAds»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := false, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«textOnScreen»), «supportMeasure» := «SupportMeasure».«singleSurveyQuestion», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := none, «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((60 : Rat)), «groupSize» := (3658 : Rat), «initialSupport» := (426 / 5 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((60 : Rat)), «groupSize» := (1243 : Rat), «initialSupport» := (367 / 5 : Rat), «followUpSupport» := none } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((60 : Rat)), «groupSize» := (5119 : Rat), «initialSupport» := (689 / 10 : Rat), «followUpSupport» := none } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer),
   ({ «countryCount» := (3 : Rat), «recruitment» := some («Recruitment».«onlineSurveyPanels»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := true, «baselineSurvey» := true, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((30 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (500 : Rat), «initialSupport» := (312 / 5 : Rat), «followUpSupport» := some ((306 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (505 : Rat), «initialSupport» := (681 / 10 : Rat), «followUpSupport» := some ((133 / 2 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (495 : Rat), «initialSupport» := (597 / 10 : Rat), «followUpSupport» := some ((589 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«otherArgumentForDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (502 : Rat), «initialSupport» := (653 / 10 : Rat), «followUpSupport» := some ((64 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (true), «countryWeighting» := some («CountryWeighting».«equalWeightPerCountry») } : Answer),
   ({ «countryCount» := (1 : Rat), «recruitment» := some («Recruitment».«socialMediaAds»), «minimumAge» := some ((18 : Rat)), «randomAssignment» := false, «baselineSurvey» := false, «videoFormat» := some («VideoFormat».«presenterSpeakingToCamera»), «supportMeasure» := «SupportMeasure».«scoreFromSeveralSurveyQuestions», «firstSurveyDelay» := (0 : Rat), «followUpDelay» := some ((14 : Rat)), «videoGroups» := [({ «message» := «VideoGroupsMessage».«civicRights», «duration» := some ((120 : Rat)), «groupSize» := (420 : Rat), «initialSupport» := (381 / 5 : Rat), «followUpSupport» := some ((374 / 5 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«separationOfPowers», «duration» := some ((120 : Rat)), «groupSize» := (385 : Rat), «initialSupport» := (143 / 2 : Rat), «followUpSupport» := some ((701 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«economicAndSocialOutcomes», «duration» := some ((120 : Rat)), «groupSize» := (410 : Rat), «initialSupport» := (643 / 10 : Rat), «followUpSupport» := some ((637 / 10 : Rat)) } : «VideoGroupsItem»), ({ «message» := «VideoGroupsMessage».«topicUnrelatedToDemocracy», «duration» := some ((120 : Rat)), «groupSize» := (390 : Rat), «initialSupport» := (299 / 5 : Rat), «followUpSupport» := some ((119 / 2 : Rat)) } : «VideoGroupsItem»)], «knowledgeTest» := some (false), «candidateChoice» := some (false), «countryWeighting» := some («CountryWeighting».«resultsNotCombined») } : Answer)]

/-- What kind of message works best in an online video to get people to support democracy? -/
def tried : Organum.Spec.Tried :=
  ⟨"What kind of message works best in an online video to get people to support democracy?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R13.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R13
