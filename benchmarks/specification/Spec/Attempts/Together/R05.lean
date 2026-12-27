import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R05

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


/-- Which country dealt with Russia on this occasion. -/
inductive «ContactsCounterpart» where
  /-- India -/
  | «india»
  /-- Pakistan -/
  | «pakistan»
  /-- Both -/
  | «both»
  deriving DecidableEq, Repr

/-- The form the contact took. -/
inductive «ContactsContactType» where
  /-- Official visit -/
  | «officialVisit»
  /-- Meeting at a wider gathering -/
  | «meetingAtAWiderGathering»
  /-- Phone or video call -/
  | «phoneOrVideoCall»
  /-- Joint military exercise -/
  | «jointMilitaryExercise»
  /-- Agreement signing -/
  | «agreementSigning»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- The main subject of the contact. -/
inductive «ContactsMainTopic» where
  /-- Arms sales -/
  | «armsSales»
  /-- Military cooperation -/
  | «militaryCooperation»
  /-- Energy -/
  | «energy»
  /-- Other trade -/
  | «otherTrade»
  /-- Regional security -/
  | «regionalSecurity»
  /-- Other diplomacy -/
  | «otherDiplomacy»
  deriving DecidableEq, Repr

/-- one of: The contacts between Russia and either country documented in the timeline. -/
structure «ContactsItem» where
  /-- The calendar year of the contact. -/
  «year» : Rat
  /-- The month of the contact, numbered from 1 to 12. -/
  «month» : Option (Rat)
  /-- Which country dealt with Russia on this occasion. -/
  «counterpart» : «ContactsCounterpart»
  /-- The form the contact took. -/
  «contactType» : «ContactsContactType»
  /-- The main subject of the contact. -/
  «mainTopic» : Option («ContactsMainTopic»)
  deriving DecidableEq, Repr

/-- A study tracing Russia’s dealings with India and Pakistan over the same period, with a timeline of diplomatic, military and commercial contacts. -/
structure Answer where
  /-- The first calendar year covered by the study. -/
  «startYear» : Rat
  /-- The last calendar year covered by the study. -/
  «endYear» : Rat
  /-- Whether the study used Russian government records. -/
  «russianSources» : Bool
  /-- Whether the study used Indian government records. -/
  «indianSources» : Bool
  /-- Whether the study used Pakistani government records. -/
  «pakistaniSources» : Bool
  /-- Whether the study used trade figures from customs agencies. -/
  «tradeRecords» : Bool
  /-- Whether India publicly made cooperation with Russia conditional on Russia limiting its ties with Pakistan. -/
  «indianCondition» : Option (Bool)
  /-- Whether Pakistan publicly made cooperation with Russia conditional on Russia limiting its ties with India. -/
  «pakistaniCondition» : Option (Bool)
  /-- The contacts between Russia and either country documented in the timeline. -/
  «contacts» : List «ContactsItem»
  deriving DecidableEq, Repr

/-- The number is a whole number. -/
def isWholeNumber (x : Rat) : Bool := decide (x.den = 1)

/-- The entries whose year lies in the period of the study. -/
def countedEntries (a : Answer) : List ContactsItem :=
  a.contacts.filter fun e => within a.startYear a.endYear e.year

/-- The counted entries from 2014 onwards. -/
def recentEntries (a : Answer) : List ContactsItem :=
  (countedEntries a).filter fun e => decide (2014 ≤ e.year)

/-- The entry involves India, alone or together with Pakistan. -/
def involvesIndia (e : ContactsItem) : Bool :=
  e.counterpart == ContactsCounterpart.india || e.counterpart == ContactsCounterpart.both

/-- The entry involves Pakistan, alone or together with India. -/
def involvesPakistan (e : ContactsItem) : Bool :=
  e.counterpart == ContactsCounterpart.pakistan || e.counterpart == ContactsCounterpart.both

/-- The topic of an entry: a joint exercise without a main topic counts as military cooperation. -/
def topicOf (e : ContactsItem) : Option ContactsMainTopic :=
  if e.mainTopic.isNone && e.contactType == ContactsContactType.jointMilitaryExercise then
    some ContactsMainTopic.militaryCooperation
  else
    e.mainTopic

/-- The entry has a topic. -/
def hasTopic (e : ContactsItem) : Bool := (topicOf e).isSome

/-- The entry shows the security side of the courtship. -/
def isSecuritySide (e : ContactsItem) : Bool :=
  topicOf e == some ContactsMainTopic.armsSales
    || topicOf e == some ContactsMainTopic.militaryCooperation
    || topicOf e == some ContactsMainTopic.regionalSecurity
    || e.contactType == ContactsContactType.jointMilitaryExercise

/-- The entry shows the commercial or diplomatic side of the courtship. -/
def isCivilSide (e : ContactsItem) : Bool :=
  topicOf e == some ContactsMainTopic.energy
    || topicOf e == some ContactsMainTopic.otherTrade
    || topicOf e == some ContactsMainTopic.regionalSecurity
    || topicOf e == some ContactsMainTopic.otherDiplomacy

/-- Rule 1: starts by 2023 and ends from 2017 to 2027. -/
def periodFits (a : Answer) : Bool :=
  decide (a.startYear ≤ 2023) && within 2017 2027 a.endYear

/-- Rule 2: every item has a possible year and, if given, a possible month. -/
def datesPossible (a : Answer) : Bool :=
  a.contacts.all fun e =>
    isWholeNumber e.year && within 1900 2027 e.year
      && missingOr e.month (fun m => isWholeNumber m && within 1 12 m)

/-- Rule 3: at least 4 counted entries, or at least 8 if the period spans 50 years or more. -/
def enoughContacts (a : Answer) : Bool :=
  if decide (50 ≤ a.endYear - a.startYear) then
    decide (8 ≤ (countedEntries a).length)
  else
    decide (4 ≤ (countedEntries a).length)

/-- Rule 4: a recent entry with India alone and one with Pakistan alone, at most 3 years apart. -/
def separateDealingsTogether (a : Answer) : Bool :=
  (recentEntries a).any fun x =>
    x.counterpart == ContactsCounterpart.india
      && ((recentEntries a).any fun y =>
        y.counterpart == ContactsCounterpart.pakistan
          && decide (x.year - y.year ≤ 3) && decide (y.year - x.year ≤ 3))

/-- Rule 5: at least 2 recent entries involve India and at least 2 involve Pakistan. -/
def recentMoreThanToken (a : Answer) : Bool :=
  decide (2 ≤ ((recentEntries a).filter involvesIndia).length)
    && decide (2 ≤ ((recentEntries a).filter involvesPakistan).length)

/-- The counted entries of one country are at least 5, or at least 10% of all counted entries. -/
def sideNotDrowned (a : Answer) (p : ContactsItem → Bool) : Bool :=
  decide (5 ≤ ((countedEntries a).filter p).length)
    || decide ((countedEntries a).length ≤ 10 * ((countedEntries a).filter p).length)

/-- Rule 6: neither country is drowned by the other. -/
def noDrownedSide (a : Answer) : Bool :=
  sideNotDrowned a involvesIndia && sideNotDrowned a involvesPakistan

/-- Rule 7: the recent entries fall in at least 3 different years. -/
def spreadOverYears (a : Answer) : Bool :=
  decide (3 ≤ howManyDifferent ((recentEntries a).map fun e => e.year))

/-- One country has a counted entry in the last 6 years before the end of the period. -/
def sideReachesEnd (a : Answer) (p : ContactsItem → Bool) : Bool :=
  (countedEntries a).any fun e => p e && decide (a.endYear - 6 ≤ e.year)

/-- Rule 8: the period is covered to its end for both countries. -/
def coveredToItsEnd (a : Answer) : Bool :=
  sideReachesEnd a involvesIndia && sideReachesEnd a involvesPakistan

/-- At least one third of the counted entries of one country have a topic. -/
def sideHasSubjects (a : Answer) (p : ContactsItem → Bool) : Bool :=
  decide (((countedEntries a).filter p).length
    ≤ 3 * (((countedEntries a).filter p).filter hasTopic).length)

/-- Rule 9: the subjects are told for both countries. -/
def subjectsTold (a : Answer) : Bool :=
  sideHasSubjects a involvesIndia && sideHasSubjects a involvesPakistan

/-- Rule 10: a security side, a commercial or diplomatic side, and at least 2 different topics. -/
def severalSides (a : Answer) : Bool :=
  ((countedEntries a).any isSecuritySide)
    && ((countedEntries a).any isCivilSide)
    && decide (2 ≤ howManyDifferent (((countedEntries a).filter hasTopic).map topicOf))

/-- Rule 11: at least one quarter of the counted entries have a form different from "other". -/
def formsTold (a : Answer) : Bool :=
  decide ((countedEntries a).length
    ≤ 4 * ((countedEntries a).filter fun e =>
        !(e.contactType == ContactsContactType.other)).length)

/-- Rule 12: Russian records, or the records of both rivals. -/
def balancedBasis (a : Answer) : Bool :=
  a.russianSources || (a.indianSources && a.pakistaniSources)

/-- The answer meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  periodFits a
    && datesPossible a
    && enoughContacts a
    && separateDealingsTogether a
    && recentMoreThanToken a
    && noDrownedSide a
    && spreadOverYears a
    && coveredToItsEnd a
    && subjectsTold a
    && severalSides a
    && formsTold a
    && balancedBasis a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «startYear» := (2000 : Rat), «endYear» := (2019 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2000 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2007 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»), ({ «year» := (2011 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2020 : Rat), «endYear» := (2021 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := false, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2020 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2020 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((4 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((4 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := false, «indianSources» := false, «pakistaniSources» := false, «tradeRecords» := false, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2015 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((4 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((1 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2015 : Rat), «endYear» := (2016 : Rat), «russianSources» := true, «indianSources» := false, «pakistaniSources» := false, «tradeRecords» := false, «indianCondition» := none, «pakistaniCondition» := none, «contacts» := [({ «year» := (2015 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2014 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2014 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((8 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2015 : Rat), «endYear» := (2022 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := false, «indianCondition» := some (true), «pakistaniCondition» := some (true), «contacts» := [({ «year» := (2015 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((8 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2017 : Rat), «endYear» := (2018 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := false, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := none, «contacts» := [({ «year» := (2017 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((2 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2016 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2014 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2014 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2019 : Rat), «endYear» := (2025 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2019 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((2 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2025 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«other», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2016 : Rat), «endYear» := (2024 : Rat), «russianSources» := false, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((8 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((4 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «startYear» := (2017 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2017 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2021 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := false, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := none, «contacts» := [({ «year» := (2014 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := false, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := none, «contacts» := [({ «year» := (2014 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := false, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2019 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2014 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := some ((2 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((7 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((9 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((2 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2014 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := none, «pakistaniCondition» := none, «contacts» := [({ «year» := (2014 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := none } : «ContactsItem»), ({ «year» := (2016 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := none } : «ContactsItem»), ({ «year» := (2018 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := none } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := none } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := none, «counterpart» := «ContactsCounterpart».«both», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := none } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (1993 : Rat), «endYear» := (2024 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (1993 : Rat), «month» := some ((1 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (1996 : Rat), «month» := some ((11 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (2000 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2022 : Rat), «month» := some ((2 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2024 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«jointMilitaryExercise», «mainTopic» := some («ContactsMainTopic».«militaryCooperation») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (1992 : Rat), «endYear» := (2023 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := some (false), «pakistaniCondition» := some (false), «contacts» := [({ «year» := (1992 : Rat), «month» := some ((1 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherDiplomacy») } : «ContactsItem»), ({ «year» := (1993 : Rat), «month» := some ((1 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«armsSales») } : «ContactsItem»), ({ «year» := (1996 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2019 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«meetingAtAWiderGathering», «mainTopic» := some («ContactsMainTopic».«regionalSecurity») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((4 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«officialVisit», «mainTopic» := some («ContactsMainTopic».«otherTrade») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((1 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»)] } : Answer),
   ({ «startYear» := (2015 : Rat), «endYear» := (2023 : Rat), «russianSources» := true, «indianSources» := true, «pakistaniSources» := true, «tradeRecords» := true, «indianCondition» := none, «pakistaniCondition» := none, «contacts» := [({ «year» := (2015 : Rat), «month» := some ((10 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2017 : Rat), «month» := some ((12 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2021 : Rat), «month» := some ((5 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((3 : Rat)), «counterpart» := «ContactsCounterpart».«india», «contactType» := «ContactsContactType».«agreementSigning», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»), ({ «year» := (2023 : Rat), «month» := some ((6 : Rat)), «counterpart» := «ContactsCounterpart».«pakistan», «contactType» := «ContactsContactType».«other», «mainTopic» := some («ContactsMainTopic».«energy») } : «ContactsItem»)] } : Answer)]

/-- How has Russia courted India and Pakistan at the same time despite their rivalry? -/
def tried : Organum.Spec.Tried :=
  ⟨"How has Russia courted India and Pakistan at the same time despite their rivalry?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R05.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 6 := by decide +kernel

end Organum.Spec.Attempts.Together.R05
