import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R05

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

/-- contacts with India alone -/
def indiaContacts (a : Answer) : List ContactsItem :=
  a.contacts.filter (fun c => c.counterpart == .india)

/-- contacts with Pakistan alone -/
def pakistanContacts (a : Answer) : List ContactsItem :=
  a.contacts.filter (fun c => c.counterpart == .pakistan)

/-- contacts that involved both countries -/
def sharedContacts (a : Answer) : List ContactsItem :=
  a.contacts.filter (fun c => c.counterpart == .both)

/-- the reader cannot tell what the contact was about (an exercise speaks for itself) -/
def subjectUnknown (c : ContactsItem) : Bool :=
  (missing c.mainTopic) && (!(c.contactType == .jointMilitaryExercise))

/-- Three contacts or fewer show no pattern of courtship. -/
def tooFewContacts (a : Answer) : Bool :=
  decide (a.contacts.length < 4)

/-- Without direct dealings with India, half of the question is missing. -/
def indiaAbsent (a : Answer) : Bool :=
  decide ((indiaContacts a).length = 0)

/-- Without direct dealings with Pakistan, half of the question is missing. -/
def pakistanAbsent (a : Answer) : Bool :=
  decide ((pakistanContacts a).length = 0)

/-- One country is there in name only: a single contact against many for the other. -/
def oneSideToken (a : Answer) : Bool :=
  let i : Nat := (indiaContacts a).length
  let p : Nat := (pakistanContacts a).length
  let b : Nat := (sharedContacts a).length
  (decide (i + b ≤ 1) && decide (p ≥ 4)) || (decide (p + b ≤ 1) && decide (i ≥ 4))

/-- a side that is represented by one or two calls and nothing else -/
def onlyCalls (cs : List ContactsItem) : Bool :=
  (decide (cs.length ≤ 2)) && (cs.all (fun c => c.contactType == .phoneOrVideoCall))

/-- One country got no more than a call or two, so its courting is not shown. -/
def oneSideOnlyCalls (a : Answer) : Bool :=
  (decide ((sharedContacts a).length ≤ 1)) &&
  ((onlyCalls (indiaContacts a)) || (onlyCalls (pakistanContacts a)))

/-- The study, or everything listed in it, stops before Russia began to court Pakistan. -/
def endsBeforeThaw (a : Answer) : Bool :=
  (decide (a.endYear < 2005)) ||
  (a.contacts.all (fun c => decide (c.year < 2005)))

/-- The period runs backwards, or years are documented that have not happened yet. -/
def impossiblePeriod (a : Answer) : Bool :=
  (decide (a.endYear < a.startYear)) ||
  (decide (a.endYear > 2026)) ||
  (a.contacts.any (fun c => decide (c.year > 2026)))

/-- A few events from one single year are a snapshot, not an account of courtship. -/
def singleYearSnapshot (a : Answer) : Bool :=
  let sameYear : Bool :=
    a.contacts.all (fun c => a.contacts.all (fun d => decide (c.year = d.year)))
  (decide (a.contacts.length < 10)) &&
  (sameYear || (decide (a.endYear - a.startYear < 1)))

/-- India and Pakistan never appear close together in the modern period,
    so nothing shows that both were courted at the same time. -/
def neverAtTheSameTime (a : Answer) : Bool :=
  !((indiaContacts a).any (fun i =>
      (decide (i.year ≥ 2003)) &&
      ((pakistanContacts a).any (fun p =>
        (decide (p.year ≥ 2003)) && (within (-4) 4 (i.year - p.year))))))

/-- Many contacts lie outside the period the study claims to cover. -/
def manyOutsidePeriod (a : Answer) : Bool :=
  let strays : Nat :=
    (a.contacts.filter (fun c => !(within a.startYear a.endYear c.year))).length
  (decide (strays ≥ 2)) && (decide (strays * 3 > a.contacts.length))

/-- For most contacts the subject is missing, so the "how" is gone. -/
def mostSubjectsUnknown (a : Answer) : Bool :=
  decide ((a.contacts.filter subjectUnknown).length * 2 > a.contacts.length)

/-- For one of the two countries no contact at all says what it was about. -/
def oneSideBlank (a : Answer) : Bool :=
  ((indiaContacts a).all subjectUnknown) || ((pakistanContacts a).all subjectUnknown)

/-- All contacts have the same form. -/
def onlyOneForm (a : Answer) : Bool :=
  a.contacts.all (fun c => a.contacts.all (fun d => c.contactType == d.contactType))

/-- All contacts have the same subject. -/
def onlyOneSubject (a : Answer) : Bool :=
  a.contacts.all (fun c => a.contacts.all (fun d => c.mainTopic == d.mainTopic))

/-- One of the countries drops out of the later years of a study that runs on. -/
def oneSideFadesOut (a : Answer) : Bool :=
  ((indiaContacts a).all (fun c => decide (a.endYear - c.year > 10))) ||
  ((pakistanContacts a).all (fun c => decide (a.endYear - c.year > 10)))

/-- Several entries that clash with the known timeline, or with the calendar. -/
def severalOddEntries (a : Answer) : Bool :=
  decide ((a.contacts.filter (fun c =>
    ((c.counterpart == .pakistan) && (c.contactType == .jointMilitaryExercise)
      && (decide (c.year < 2012))) ||
    (!(ifStated c.month (fun m => within 1 12 m))))).length ≥ 2)

/-- Weaknesses that are forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a thin list
    (decide (a.contacts.length < 5), 1),
    -- no official records of any kind behind it
    ((!a.russianSources) && (!a.indianSources) && (!a.pakistaniSources)
      && (!a.tradeRecords), 1),
    -- only one form of contact, graver if the subject is always the same too
    (onlyOneForm a, 1),
    (onlyOneForm a && onlyOneSubject a, 1),
    -- a good part of the subjects is missing
    (decide ((a.contacts.filter subjectUnknown).length * 3 > a.contacts.length), 1),
    -- the period is badly covered: too early, very short, or one side fades out
    ((decide (a.endYear < 2012)) || (decide (a.endYear - a.startYear < 2))
      || (oneSideFadesOut a), 1)
  ] + (if severalOddEntries a then 2 else 0)

def accepts (a : Answer) : Bool :=
  (!(tooFewContacts a)) &&
  (!(indiaAbsent a)) &&
  (!(pakistanAbsent a)) &&
  (!(oneSideToken a)) &&
  (!(oneSideOnlyCalls a)) &&
  (!(endsBeforeThaw a)) &&
  (!(impossiblePeriod a)) &&
  (!(singleYearSnapshot a)) &&
  (!(neverAtTheSameTime a)) &&
  (!(manyOutsidePeriod a)) &&
  (!(mostSubjectsUnknown a)) &&
  (!(oneSideBlank a)) &&
  (decide (weaknesses a < 4))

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
  ⟨"How has Russia courted India and Pakistan at the same time despite their rivalry?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R05.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R05
