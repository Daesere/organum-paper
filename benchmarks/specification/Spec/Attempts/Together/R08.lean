import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R08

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


/-- How researchers observed activity at the sites. -/
inductive «ObservationMethod» where
  /-- Watched without taking part -/
  | «watchedWithoutTakingPart»
  /-- Took part in activities -/
  | «tookPartInActivities»
  /-- Used both approaches -/
  | «usedBothApproaches»
  /-- Did not observe activities -/
  | «didNotObserveActivities»
  deriving DecidableEq, Repr

/-- Who interacted with the vulnerable person in the visitor’s account. -/
inductive «EncountersOtherParty» where
  /-- Visitor -/
  | «visitor»
  /-- Trader -/
  | «trader»
  /-- Security worker -/
  | «securityWorker»
  /-- Site manager -/
  | «siteManager»
  /-- Several parties -/
  | «severalParties»
  /-- Other person -/
  | «otherPerson»
  deriving DecidableEq, Repr

/-- Where the encounter took place. -/
inductive «EncountersLocation» where
  /-- Worship area -/
  | «worshipArea»
  /-- Indoor heritage exhibit -/
  | «indoorHeritageExhibit»
  /-- Entrance or exit -/
  | «entranceOrExit»
  /-- Outer grounds -/
  | «outerGrounds»
  /-- Nearby street -/
  | «nearbyStreet»
  /-- Other location -/
  | «otherLocation»
  deriving DecidableEq, Repr

/-- What visitors said about their comfort during this type of encounter. -/
inductive «EncountersVisitorComfort» where
  /-- Felt comfortable -/
  | «feltComfortable»
  /-- Felt uncomfortable -/
  | «feltUncomfortable»
  /-- Reported no change -/
  | «reportedNoChange»
  /-- Accounts differed -/
  | «accountsDiffered»
  deriving DecidableEq, Repr

/-- How visitors described the site's treatment of vulnerable people in connection with the encounter. -/
inductive «EncountersSiteAtmosphere» where
  /-- Welcoming -/
  | «welcoming»
  /-- Tolerant within limits -/
  | «tolerantWithinLimits»
  /-- Unwelcoming -/
  | «unwelcoming»
  /-- Accounts differed -/
  | «accountsDiffered»
  deriving DecidableEq, Repr

/-- one of: Types of encounters with vulnerable people that visitors described. -/
structure «EncountersItem» where
  /-- Who interacted with the vulnerable person in the visitor’s account. -/
  «otherParty» : «EncountersOtherParty»
  /-- Where the encounter took place. -/
  «location» : Option («EncountersLocation»)
  /-- What visitors said about their comfort during this type of encounter. -/
  «visitorComfort» : Option («EncountersVisitorComfort»)
  /-- How visitors described the site's treatment of vulnerable people in connection with the encounter. -/
  «siteAtmosphere» : Option («EncountersSiteAtmosphere»)
  deriving DecidableEq, Repr

/-- Where researchers saw informal activities in relation to worship areas. -/
inductive «ActivityLocations» where
  /-- Inside worship areas only -/
  | «insideWorshipAreasOnly»
  /-- Outside worship areas only -/
  | «outsideWorshipAreasOnly»
  /-- Both inside and outside -/
  | «bothInsideAndOutside»
  /-- No informal activity observed -/
  | «noInformalActivityObserved»
  deriving DecidableEq, Repr

/-- What site staff said they used to decide where vulnerable people could stay on the premises. -/
inductive «AccessArrangements» where
  /-- Written rules -/
  | «writtenRules»
  /-- Informal agreements -/
  | «informalAgreements»
  /-- Both rules and agreements -/
  | «bothRulesAndAgreements»
  /-- Individual decisions without prior arrangements -/
  | «individualDecisionsWithoutPriorArrangements»
  deriving DecidableEq, Repr

/-- A field study describing encounters at Medan’s tourist sites and the impressions visitors reported in connection with them. -/
structure Answer where
  /-- Number of places of worship studied, in sites. -/
  «worshipSites» : Rat
  /-- Number of secular heritage sites studied, in sites. -/
  «secularSites» : Rat
  /-- Time from the first to the last field visit, in days. -/
  «fieldworkDuration» : Option (Rat)
  /-- Number of people who took part in interviews or group discussions, in people. -/
  «participantCount» : Rat
  /-- Number of participants who spoke about their own experiences as members of vulnerable groups, in people. -/
  «vulnerableParticipants» : Option (Rat)
  /-- Number of visitors who took part in the study, in people. -/
  «visitorCount» : Option (Rat)
  /-- Whether researchers held focus group discussions. -/
  «groupDiscussions» : Bool
  /-- How researchers observed activity at the sites. -/
  «observationMethod» : «ObservationMethod»
  /-- Types of encounters with vulnerable people that visitors described. -/
  «encounters» : List «EncountersItem»
  /-- Where researchers saw informal activities in relation to worship areas. -/
  «activityLocations» : Option («ActivityLocations»)
  /-- What site staff said they used to decide where vulnerable people could stay on the premises. -/
  «accessArrangements» : Option («AccessArrangements»)
  /-- Number of vulnerable participants who reported access to an organised welfare or livelihood programme through the sites, in people. -/
  «programmeAccess» : Option (Rat)
  deriving DecidableEq, Repr

/-- Rules 9 and 10: total sites = places of worship + secular heritage sites. -/
def siteSum (a : Answer) : Rat := a.worshipSites + a.secularSites

/-- A telling encounter: visitor comfort is given, site atmosphere is given, or both are. -/
def isTelling (e : EncountersItem) : Bool :=
  e.visitorComfort.isSome || e.siteAtmosphere.isSome

/-- All telling encounters of the answer. -/
def tellingOnes (a : Answer) : List EncountersItem :=
  a.encounters.filter fun e => isTelling e

/-- Two encounters differ in at least one of the four facts; missing differs from given. -/
def encountersDiffer (x y : EncountersItem) : Bool :=
  (!(decide (x.otherParty = y.otherParty))) ||
  (!(decide (x.location = y.location))) ||
  (!(decide (x.visitorComfort = y.visitorComfort))) ||
  (!(decide (x.siteAtmosphere = y.siteAtmosphere)))

/-- Rule 1: expects 1 to 15 places of worship. -/
def worshipSitesOk (a : Answer) : Bool := within 1 15 a.worshipSites

/-- Rule 2: expects 1 to 15 secular heritage sites. -/
def secularSitesOk (a : Answer) : Bool := within 1 15 a.secularSites

/-- Rule 3: expects at least two telling encounters that differ from each other. -/
def variedEncountersOk (a : Answer) : Bool :=
  (tellingOnes a).any fun x => (tellingOnes a).any fun y => encountersDiffer x y

/-- Rule 4: expects a telling encounter with a visitor or several parties as the other party. -/
def visitorContactOk (a : Answer) : Bool :=
  (tellingOnes a).any fun e =>
    (e.otherParty == EncountersOtherParty.visitor) ||
    (e.otherParty == EncountersOtherParty.severalParties)

/-- Every telling encounter has the given location; a missing location does not count as it. -/
def allLocatedAt (a : Answer) (l : EncountersLocation) : Bool :=
  (tellingOnes a).all fun e => knownAnd e.location (fun x => decide (x = l))

/-- Rule 5: expects telling encounters not all in the worship area, not all in the indoor
heritage exhibit, and not all in the nearby street. -/
def locationMixOk (a : Answer) : Bool :=
  (!(allLocatedAt a EncountersLocation.worshipArea)) &&
  (!(allLocatedAt a EncountersLocation.indoorHeritageExhibit)) &&
  (!(allLocatedAt a EncountersLocation.nearbyStreet))

/-- Rule 6: expects at least 3 visitors, if the count is given. -/
def enoughVisitorsOk (a : Answer) : Bool :=
  missingOr a.visitorCount (fun v => decide (3 ≤ v))

/-- Rule 7: expects at least 3 participants besides the vulnerable ones, if those are given. -/
def otherPeopleOk (a : Answer) : Bool :=
  missingOr a.vulnerableParticipants (fun v => decide (3 ≤ a.participantCount - v))

/-- Rule 8: expects 6 to 500 participants. -/
def participantCountOk (a : Answer) : Bool := within 6 500 a.participantCount

/-- Rule 9: expects at least 2 participants per site and, if the visitor count is given,
twice the visitors to be at least the total sites. -/
def notTooThinOk (a : Answer) : Bool :=
  (decide ((2 : Rat) * siteSum a ≤ a.participantCount)) &&
  (missingOr a.visitorCount (fun v => decide (siteSum a ≤ (2 : Rat) * v)))

/-- Rule 10: expects, if the duration is given, 2 to 3650 days and at most 2.5 sites per day. -/
def fieldworkOk (a : Answer) : Bool :=
  missingOr a.fieldworkDuration (fun d =>
    (within 2 3650 d) && (decide (siteSum a ≤ (5/2 : Rat) * d)))

/-- Rule 11: expects visitors to be at most all participants, if given. -/
def visitorsFitOk (a : Answer) : Bool :=
  missingOr a.visitorCount (fun v => decide (v ≤ a.participantCount))

/-- Rule 11: expects programme access to be at most the vulnerable participants, if both given. -/
def programmeFitsOk (a : Answer) : Bool :=
  missingOr a.programmeAccess (fun p =>
    missingOr a.vulnerableParticipants (fun v => decide (p ≤ v)))

/-- Rule 11: expects vulnerable participants and programme access not to be negative, if given. -/
def notNegativeOk (a : Answer) : Bool :=
  (missingOr a.vulnerableParticipants (fun v => decide (0 ≤ v))) &&
  (missingOr a.programmeAccess (fun p => decide (0 ≤ p)))

/-- Accepts exactly the answers that meet all eleven rules. -/
def accepts (a : Answer) : Bool :=
  worshipSitesOk a &&
  secularSitesOk a &&
  variedEncountersOk a &&
  visitorContactOk a &&
  locationMixOk a &&
  enoughVisitorsOk a &&
  otherPeopleOk a &&
  participantCountOk a &&
  notTooThinOk a &&
  fieldworkOk a &&
  visitorsFitOk a &&
  programmeFitsOk a &&
  notNegativeOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «worshipSites» := (4 : Rat), «secularSites» := (1 : Rat), «fieldworkDuration» := some ((35 : Rat)), «participantCount» := (45 : Rat), «vulnerableParticipants» := some ((12 : Rat)), «visitorCount» := some ((25 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«siteManager», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«nearbyStreet»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«writtenRules»), «programmeAccess» := some ((0 : Rat)) } : Answer),
   ({ «worshipSites» := (5 : Rat), «secularSites» := (4 : Rat), «fieldworkDuration» := some ((180 : Rat)), «participantCount» := (95 : Rat), «vulnerableParticipants» := some ((25 : Rat)), «visitorCount» := some ((55 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«feltUncomfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«unwelcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«siteManager», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«severalParties», «location» := some («EncountersLocation».«nearbyStreet»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«accountsDiffered») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := none, «programmeAccess» := none } : Answer),
   ({ «worshipSites» := (1 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((7 : Rat)), «participantCount» := (12 : Rat), «vulnerableParticipants» := some ((3 : Rat)), «visitorCount» := some ((6 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«tookPartInActivities», «encounters» := [({ «otherParty» := «EncountersOtherParty».«otherPerson», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«individualDecisionsWithoutPriorArrangements»), «programmeAccess» := some ((0 : Rat)) } : Answer),
   ({ «worshipSites» := (2 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((14 : Rat)), «participantCount» := (24 : Rat), «vulnerableParticipants» := some ((8 : Rat)), «visitorCount» := some ((16 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«accountsDiffered») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := none, «programmeAccess» := some ((1 : Rat)) } : Answer),
   ({ «worshipSites» := (2 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((30 : Rat)), «participantCount» := (40 : Rat), «vulnerableParticipants» := some ((10 : Rat)), «visitorCount» := some ((24 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«noInformalActivityObserved»), «accessArrangements» := some («AccessArrangements».«writtenRules»), «programmeAccess» := some ((5 : Rat)) } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((60 : Rat)), «participantCount» := (48 : Rat), «vulnerableParticipants» := some ((12 : Rat)), «visitorCount» := some ((28 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«feltUncomfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«accountsDiffered») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«siteManager», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := some («AccessArrangements».«bothRulesAndAgreements»), «programmeAccess» := some ((4 : Rat)) } : Answer),
   ({ «worshipSites» := (2 : Rat), «secularSites» := (1 : Rat), «fieldworkDuration» := some ((28 : Rat)), «participantCount» := (30 : Rat), «vulnerableParticipants» := some ((0 : Rat)), «visitorCount» := some ((24 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«feltUncomfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«severalParties», «location» := some («EncountersLocation».«nearbyStreet»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«accountsDiffered») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«informalAgreements»), «programmeAccess» := none } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (1 : Rat), «fieldworkDuration» := some ((21 : Rat)), «participantCount» := (26 : Rat), «vulnerableParticipants» := some ((6 : Rat)), «visitorCount» := some ((16 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«nearbyStreet»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := none, «accessArrangements» := some («AccessArrangements».«bothRulesAndAgreements»), «programmeAccess» := some ((2 : Rat)) } : Answer),
   ({ «worshipSites» := (1 : Rat), «secularSites» := (3 : Rat), «fieldworkDuration» := some ((10 : Rat)), «participantCount» := (19 : Rat), «vulnerableParticipants» := some ((3 : Rat)), «visitorCount» := some ((12 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«otherPerson», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«noInformalActivityObserved»), «accessArrangements» := some («AccessArrangements».«individualDecisionsWithoutPriorArrangements»), «programmeAccess» := some ((0 : Rat)) } : Answer),
   ({ «worshipSites» := (2 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((30 : Rat)), «participantCount» := (34 : Rat), «vulnerableParticipants» := some ((8 : Rat)), «visitorCount» := some ((20 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := none, «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := none, «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := none, «siteAtmosphere» := some («EncountersSiteAtmosphere».«unwelcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := some («AccessArrangements».«informalAgreements»), «programmeAccess» := some ((2 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «worshipSites» := (2 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((2 : Rat)), «participantCount» := (1 : Rat), «vulnerableParticipants» := some ((0 : Rat)), «visitorCount» := some ((1 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«insideWorshipAreasOnly»), «accessArrangements» := none, «programmeAccess» := none } : Answer),
   ({ «worshipSites» := (2 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((75 : Rat)), «participantCount» := (0 : Rat), «vulnerableParticipants» := some ((0 : Rat)), «visitorCount» := some ((0 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := none, «programmeAccess» := some ((0 : Rat)) } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (3 : Rat), «fieldworkDuration» := some ((90 : Rat)), «participantCount» := (28 : Rat), «vulnerableParticipants» := some ((28 : Rat)), «visitorCount» := some ((0 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«tookPartInActivities», «encounters» := [], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := none, «programmeAccess» := some ((7 : Rat)) } : Answer),
   ({ «worshipSites» := (4 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((84 : Rat)), «participantCount» := (41 : Rat), «vulnerableParticipants» := some ((25 : Rat)), «visitorCount» := some ((0 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«bothRulesAndAgreements»), «programmeAccess» := some ((17 : Rat)) } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((42 : Rat)), «participantCount» := (28 : Rat), «vulnerableParticipants» := some ((18 : Rat)), «visitorCount» := some ((0 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := some («AccessArrangements».«bothRulesAndAgreements»), «programmeAccess» := some ((5 : Rat)) } : Answer),
   ({ «worshipSites» := (5 : Rat), «secularSites» := (0 : Rat), «fieldworkDuration» := some ((32 : Rat)), «participantCount» := (47 : Rat), «vulnerableParticipants» := some ((11 : Rat)), «visitorCount» := some ((26 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«tookPartInActivities», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«feltComfortable»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«accountsDiffered»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«tolerantWithinLimits») } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«siteManager», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := some («EncountersVisitorComfort».«reportedNoChange»), «siteAtmosphere» := some («EncountersSiteAtmosphere».«welcoming») } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«insideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«informalAgreements»), «programmeAccess» := some ((4 : Rat)) } : Answer),
   ({ «worshipSites» := (6 : Rat), «secularSites» := (4 : Rat), «fieldworkDuration» := some ((50 : Rat)), «participantCount» := (30 : Rat), «vulnerableParticipants» := some ((0 : Rat)), «visitorCount» := some ((0 : Rat)), «groupDiscussions» := false, «observationMethod» := «ObservationMethod».«didNotObserveActivities», «encounters» := [], «activityLocations» := none, «accessArrangements» := some («AccessArrangements».«writtenRules»), «programmeAccess» := some ((0 : Rat)) } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((45 : Rat)), «participantCount» := (63 : Rat), «vulnerableParticipants» := some ((16 : Rat)), «visitorCount» := some ((35 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [({ «otherParty» := «EncountersOtherParty».«visitor», «location» := some («EncountersLocation».«entranceOrExit»), «visitorComfort» := none, «siteAtmosphere» := none } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«trader», «location» := some («EncountersLocation».«outerGrounds»), «visitorComfort» := none, «siteAtmosphere» := none } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«securityWorker», «location» := some («EncountersLocation».«worshipArea»), «visitorComfort» := none, «siteAtmosphere» := none } : «EncountersItem»), ({ «otherParty» := «EncountersOtherParty».«severalParties», «location» := some («EncountersLocation».«indoorHeritageExhibit»), «visitorComfort» := none, «siteAtmosphere» := none } : «EncountersItem»)], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := some («AccessArrangements».«bothRulesAndAgreements»), «programmeAccess» := some ((6 : Rat)) } : Answer),
   ({ «worshipSites» := (3 : Rat), «secularSites» := (2 : Rat), «fieldworkDuration» := some ((35 : Rat)), «participantCount» := (30 : Rat), «vulnerableParticipants» := some ((8 : Rat)), «visitorCount» := some ((18 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«usedBothApproaches», «encounters» := [], «activityLocations» := some («ActivityLocations».«bothInsideAndOutside»), «accessArrangements» := some («AccessArrangements».«informalAgreements»), «programmeAccess» := some ((2 : Rat)) } : Answer),
   ({ «worshipSites» := (4 : Rat), «secularSites» := (3 : Rat), «fieldworkDuration» := some ((60 : Rat)), «participantCount» := (72 : Rat), «vulnerableParticipants» := some ((13 : Rat)), «visitorCount» := some ((44 : Rat)), «groupDiscussions» := true, «observationMethod» := «ObservationMethod».«watchedWithoutTakingPart», «encounters» := [], «activityLocations» := some («ActivityLocations».«outsideWorshipAreasOnly»), «accessArrangements» := some («AccessArrangements».«writtenRules»), «programmeAccess» := some ((5 : Rat)) } : Answer)]

/-- How do everyday encounters with vulnerable people shape visitors’ impressions of places of worship and heritage sites in Medan, Indonesia? -/
def tried : Organum.Spec.Tried :=
  ⟨"How do everyday encounters with vulnerable people shape visitors’ impressions of places of worship and heritage sites in Medan, Indonesia?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R08.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Together.R08
