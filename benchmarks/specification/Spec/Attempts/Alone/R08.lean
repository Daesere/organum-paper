import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R08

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

/-- The encounter comes with something visitors felt or thought. -/
def hasImpression (e : EncountersItem) : Bool :=
  (!(missing e.visitorComfort)) || (!(missing e.siteAtmosphere))

/-- The encounter took place at a named spot on the site itself. -/
def onSiteSpot (e : EncountersItem) : Bool :=
  stated e.location (fun l =>
    (l == .worshipArea) || (l == .indoorHeritageExhibit) ||
    (l == .entranceOrExit) || (l == .outerGrounds))

/-- The other party is named clearly enough to picture the encounter. -/
def clearParty (e : EncountersItem) : Bool :=
  (e.otherParty == .visitor) || (e.otherParty == .trader) ||
  (e.otherParty == .securityWorker) || (e.otherParty == .siteManager)

/-- The impression can be tied to a site: by the spot, or by how the site came across. -/
def tiedToSite (e : EncountersItem) : Bool :=
  (hasImpression e) &&
  ((onSiteSpot e) ||
   ((!(missing e.siteAtmosphere)) &&
    ((e.location == some .nearbyStreet) || (clearParty e))))

/-- The encounters that say something about impressions. -/
def tellingEncounters (a : Answer) : List EncountersItem :=
  a.encounters.filter (fun e => hasImpression e)

/-- All sites studied. -/
def siteTotal (a : Answer) : Rat := a.worshipSites + a.secularSites

/-- More than half of the listed encounters have this gap. -/
def mostHaveGap (a : Answer) (gap : EncountersItem → Bool) : Bool :=
  decide ((a.encounters.filter gap).length * 2 > a.encounters.length)

/-- Places of worship are named first in the request; none was studied. -/
def noWorshipSite (a : Answer) : Bool := decide (a.worshipSites < 1)

/-- Secular heritage sites are left out, so half of the setting is gone. -/
def noHeritageSite (a : Answer) : Bool := decide (a.secularSites < 1)

/-- A single day in the field cannot show everyday encounters. -/
def hardlyAnyFieldwork (a : Answer) : Bool :=
  stated a.fieldworkDuration (fun d => decide (d < 2))

/-- A few days spread over many sites: each was only glanced at. -/
def sitesOnlySkimmed (a : Answer) : Bool :=
  stated a.fieldworkDuration (fun d => decide (d * 3 < siteTotal a))

/-- A handful of people cannot carry an account of the city's sites. -/
def tooFewParticipants (a : Answer) : Bool := decide (a.participantCount < 6)

/-- No more people than sites: each site rests on one voice or none. -/
def oneVoicePerSite (a : Answer) : Bool :=
  decide (a.participantCount ≤ siteTotal a)

/-- The question is about visitors' impressions, but hardly any visitor was heard. -/
def hardlyAnyVisitors (a : Answer) : Bool :=
  stated a.visitorCount (fun v => decide (v < 4))

/-- Visitor number not given, and the vulnerable participants already fill the sample. -/
def noRoomForVisitors (a : Answer) : Bool :=
  (missing a.visitorCount) &&
  (stated a.vulnerableParticipants (fun v => decide (a.participantCount - v < 3)))

/-- No encounter is described together with an impression: the central content is absent. -/
def noImpressions (a : Answer) : Bool :=
  !(a.encounters.any (fun e => hasImpression e))

/-- No impression can be tied to a site: unknown places, vague parties, or only street life. -/
def impressionsNotTiedToSites (a : Answer) : Bool :=
  !(a.encounters.any (fun e => tiedToSite e))

/-- Every impression comes from inside heritage exhibits: nothing on places of worship. -/
def onlyExhibitImpressions (a : Answer) : Bool :=
  (tellingEncounters a).all (fun e => e.location == some .indoorHeritageExhibit)

/-- Every impression comes from worship areas: nothing on the heritage sites. -/
def onlyWorshipImpressions (a : Answer) : Bool :=
  (tellingEncounters a).all (fun e => e.location == some .worshipArea)

/-- So much is left out that the reader cannot tell whose impressions of what these are. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.visitorCount,
    missing a.vulnerableParticipants,
    missing a.fieldworkDuration,
    (missing a.activityLocations) && (!(a.observationMethod == .didNotObserveActivities)),
    missing a.accessArrangements,
    mostHaveGap a (fun e => missing e.location),
    mostHaveGap a (fun e => (missing e.visitorComfort) || (missing e.siteAtmosphere))
  ] ≥ 4)

/-- Very short fieldwork for the number of sites. -/
def rushedFieldwork (a : Answer) : Bool :=
  stated a.fieldworkDuration (fun d => decide (d * 2 < siteTotal a))

/-- Fewer than two people for each site. -/
def thinPerSite (a : Answer) : Bool :=
  decide (a.participantCount < siteTotal a * 2)

/-- Visitors are only a sliver of the people heard. -/
def visitorSliver (a : Answer) : Bool :=
  stated a.visitorCount (fun v => decide (v * 10 < a.participantCount))

/-- The visitor and vulnerable groups together clearly exceed the total. -/
def groupsExceedTotal (a : Answer) : Bool :=
  stated a.visitorCount (fun v =>
    (decide (v > a.participantCount)) ||
    (stated a.vulnerableParticipants (fun w =>
      decide ((v + w) * 10 > a.participantCount * 12))))

/-- Weaknesses that are forgiven alone but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    ((stated a.fieldworkDuration (fun d => decide (d < 7))) || (rushedFieldwork a),
      (if rushedFieldwork a then 2 else 1)),
    ((decide (a.participantCount < 10)) || (thinPerSite a),
      (if thinPerSite a then 2 else 1)),
    ((stated a.visitorCount (fun v => decide (v < 6))) || (visitorSliver a),
      (if visitorSliver a then 2 else 1)),
    ((a.observationMethod == .didNotObserveActivities), 1),
    ((decide ((tellingEncounters a).length < 2)), 1),
    ((groupsExceedTotal a), 2)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(noWorshipSite a)) &&
  (!(noHeritageSite a)) &&
  (!(hardlyAnyFieldwork a)) &&
  (!(sitesOnlySkimmed a)) &&
  (!(tooFewParticipants a)) &&
  (!(oneVoicePerSite a)) &&
  (!(hardlyAnyVisitors a)) &&
  (!(noRoomForVisitors a)) &&
  (!(noImpressions a)) &&
  (!(impressionsNotTiedToSites a)) &&
  (!(onlyExhibitImpressions a)) &&
  (!(onlyWorshipImpressions a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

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
  ⟨"How do everyday encounters with vulnerable people shape visitors’ impressions of places of worship and heritage sites in Medan, Indonesia?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R08.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R08
