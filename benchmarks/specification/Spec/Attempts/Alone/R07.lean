import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R07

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


/-- Type of military service program examined -/
inductive «ServiceType» where
  /-- mandatory conscription -/
  | «mandatoryConscription»
  /-- voluntary enlistment -/
  | «voluntaryEnlistment»
  /-- reserve service only -/
  | «reserveServiceOnly»
  deriving DecidableEq, Repr

/-- Format used for the interviews -/
inductive «InterviewFormat» where
  /-- semi-structured -/
  | «semiStructured»
  /-- structured -/
  | «structured»
  /-- unstructured -/
  | «unstructured»
  /-- focus groups -/
  | «focusGroups»
  deriving DecidableEq, Repr

/-- Role of the interviewee group -/
inductive «InterviewedGroupsRole» where
  /-- former conscripts -/
  | «formerConscripts»
  /-- military trainers -/
  | «militaryTrainers»
  /-- military-education personnel -/
  | «militaryEducationPersonnel»
  /-- state officials -/
  | «stateOfficials»
  /-- local academics -/
  | «localAcademics»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- one of: Groups of interviewees included in the study -/
structure «InterviewedGroupsItem» where
  /-- Role of the interviewee group -/
  «role» : «InterviewedGroupsRole»
  /-- Number of individuals interviewed in this group -/
  «interviewCount» : Option (Rat)
  deriving DecidableEq, Repr

/-- Effect of conscription on the boundary between citizens and noncitizens -/
inductive «CitizenNoncitizenBoundaryEffect» where
  /-- reinforced -/
  | «reinforced»
  /-- weakened -/
  | «weakened»
  /-- unchanged -/
  | «unchanged»
  /-- not reported -/
  | «notReported»
  deriving DecidableEq, Repr

/-- An ethnographic study of Qatar's national service program based on fieldwork and interviews with former conscripts, military personnel, state officials, and academics. -/
structure Answer where
  /-- Type of military service program examined -/
  «serviceType» : «ServiceType»
  /-- Year the national service program was introduced -/
  «yearIntroduced» : Rat
  /-- Year the ethnographic fieldwork started -/
  «fieldworkStartYear» : Rat
  /-- Year the ethnographic fieldwork ended -/
  «fieldworkEndYear» : Rat
  /-- Format used for the interviews -/
  «interviewFormat» : «InterviewFormat»
  /-- Whether the study conducted ethnographic fieldwork in addition to interviews -/
  «includesEthnographicFieldwork» : Bool
  /-- Groups of interviewees included in the study -/
  «interviewedGroups» : List «InterviewedGroupsItem»
  /-- Whether the analysis structures its themes around a slogan used in military camps -/
  «usesCampSlogan» : Bool
  /-- Number of analytical dimensions used to examine collective belonging -/
  «analyticalDimensionCount» : Rat
  /-- Whether the study observed new interactions across family and tribal boundaries -/
  «createsCrossBoundaryInteraction» : Bool
  /-- Whether the study found that existing family and tribal hierarchies were erased -/
  «erasesExistingHierarchies» : Bool
  /-- Whether the study found that tribal and familial solidarities were replaced by a new uniform identity -/
  «replacesTribalSolidarity» : Bool
  /-- Whether existing solidarities were reorganized within a state-centred framework -/
  «stateCenteredReorganization» : Bool
  /-- Effect of conscription on the boundary between citizens and noncitizens -/
  «citizenNoncitizenBoundaryEffect» : «CitizenNoncitizenBoundaryEffect»
  deriving DecidableEq, Repr

/-- The entries of one role. -/
def groupsOf (a : Answer) (r : InterviewedGroupsRole) : List InterviewedGroupsItem :=
  a.interviewedGroups.filter (fun g => g.role == r)

/-- The stated number of people in an entry, 0 if it is not stated. -/
def countOrZero (g : InterviewedGroupsItem) : Rat :=
  match g.interviewCount with
  | some n => n
  | none => 0

/-- A role was really heard: listed, and not with a count below one. -/
def heard (a : Answer) (r : InterviewedGroupsRole) : Bool :=
  (groupsOf a r).any (fun g => ifStated g.interviewCount (fun n => decide (n ≥ 1)))

/-- All former conscripts with a stated count, added up. -/
def conscriptTotal (a : Answer) : Rat :=
  sumOf ((groupsOf a .formerConscripts).map countOrZero)

/-- Everybody interviewed, as far as the counts are stated. -/
def everybodyTotal (a : Answer) : Rat :=
  sumOf (a.interviewedGroups.map countOrZero)

/-- Some entry of former conscripts has no count. -/
def conscriptCountUnknown (a : Answer) : Bool :=
  (groupsOf a .formerConscripts).any (fun g => missing g.interviewCount)

/-- Military personnel: trainers or education personnel, either will do. -/
def militaryHeard (a : Answer) : Bool :=
  (heard a .militaryTrainers) || (heard a .militaryEducationPersonnel)

/-- How many of the promised groups besides the conscripts were not heard. -/
def promisedGroupsMissing (a : Answer) : Nat :=
  howMany [
    !(militaryHeard a),
    !(heard a .stateOfficials),
    !(heard a .localAcademics)
  ]

/-- Volunteers or reservists are another institution than the compulsory service asked about. -/
def wrongService (a : Answer) : Bool :=
  !(a.serviceType == .mandatoryConscription)

/-- The service was approved in 2013 and began in 2014; a clearly different year
contradicts known history. -/
def wrongIntroduction (a : Answer) : Bool :=
  !(within 2013 2015 a.yearIntroduced)

/-- Fieldwork that ended before anybody had served cannot show what the service does. -/
def fieldworkBeforeService (a : Answer) : Bool :=
  (decide (a.fieldworkEndYear < 2014))
    || (decide (a.fieldworkEndYear < a.yearIntroduced))

/-- Fieldwork begun before the service and stopped in its launch year is about the time before. -/
def fieldworkMostlyBefore (a : Answer) : Bool :=
  (decide (a.fieldworkStartYear < 2013)) && (decide (a.fieldworkEndYear < 2015))

/-- The fieldwork dates are impossible: the end precedes the start, or they lie in the future. -/
def impossibleDates (a : Answer) : Bool :=
  (decide (a.fieldworkEndYear < a.fieldworkStartYear))
    || (decide (a.fieldworkStartYear > 2026))
    || (decide (a.fieldworkEndYear > 2026))

/-- Fieldwork stretching over more years than the service has existed. -/
def absurdSpan (a : Answer) : Bool :=
  decide (a.fieldworkEndYear - a.fieldworkStartYear > 12)

/-- Nobody who did the service was heard, so only the institution's view is known. -/
def noConscripts (a : Answer) : Bool :=
  !(heard a .formerConscripts)

/-- A handful of conscripts cannot stand for citizens of different tribes. -/
def tooFewConscripts (a : Answer) : Bool :=
  (!(conscriptCountUnknown a)) && (decide (conscriptTotal a < 5))

/-- Many hundreds of in-depth interviews are not credible in this setting. -/
def incredibleSample (a : Answer) : Bool :=
  decide (everybodyTotal a > 500)

/-- A negative number of interviews is nonsense. -/
def negativeCount (a : Answer) : Bool :=
  a.interviewedGroups.any (fun g => !(ifStated g.interviewCount (fun n => decide (n ≥ 0))))

/-- Two or more of the promised groups (military, officials, academics) are absent. -/
def mostPromisedGroupsMissing (a : Answer) : Bool :=
  decide (promisedGroupsMissing a ≥ 2)

/-- A fixed questionnaire without any fieldwork cannot bring out meaning and belonging. -/
def noAccessToMeaning (a : Answer) : Bool :=
  (!(a.includesEthnographicFieldwork)) && (a.interviewFormat == .structured)

/-- Without any dimension there is no analysis of belonging. -/
def noAnalysis (a : Answer) : Bool :=
  decide (a.analyticalDimensionCount < 1)

/-- Far too many dimensions are no usable analysis. -/
def scatteredAnalysis (a : Answer) : Bool :=
  decide (a.analyticalDimensionCount > 15)

/-- Few conscripts, their number not told, or a few of them drowned among the others. -/
def thinConscriptBase (a : Answer) : Bool :=
  (decide (conscriptTotal a < 7))
    || ((decide (conscriptTotal a < 10))
      && (decide (everybodyTotal a - conscriptTotal a > 4 * conscriptTotal a)))

/-- Leaving out the academics is milder than leaving out the military or the officials. -/
def missingGroupWeight (a : Answer) : Nat :=
  if heard a .localAcademics then 2 else 1

/-- Weaknesses that are forgiven alone, each about another side of the study. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- the voices of those who served are thin
    (thinConscriptBase a, 2),
    -- one promised group was left out
    (decide (promisedGroupsMissing a = 1), missingGroupWeight a),
    -- called an ethnography, but there was no fieldwork
    (!(a.includesEthnographicFieldwork), 2),
    -- fieldwork ended in the launch year, when hardly anybody had finished
    (decide (a.fieldworkEndYear < 2015), 2),
    -- fixed questions are stiff for matters of identity
    (a.interviewFormat == .structured, 1),
    -- one dimension for a question with a tribal and a national side
    (decide (a.analyticalDimensionCount < 2), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(wrongService a))
    && (!(wrongIntroduction a))
    && (!(fieldworkBeforeService a))
    && (!(fieldworkMostlyBefore a))
    && (!(impossibleDates a))
    && (!(absurdSpan a))
    && (!(noConscripts a))
    && (!(tooFewConscripts a))
    && (!(incredibleSample a))
    && (!(negativeCount a))
    && (!(mostPromisedGroupsMissing a))
    && (!(noAccessToMeaning a))
    && (!(noAnalysis a))
    && (!(scatteredAnalysis a))
    && (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2018 : Rat), «fieldworkEndYear» := (2022 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((32 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2021 : Rat), «fieldworkEndYear» := (2025 : Rat), «interviewFormat» := «InterviewFormat».«focusGroups», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((72 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((12 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((10 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«other», «interviewCount» := some ((18 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«weakened» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2014 : Rat), «fieldworkEndYear» := (2016 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((20 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((2 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (4 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«notReported» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2015 : Rat), «fieldworkEndYear» := (2017 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((18 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((3 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (2 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2022 : Rat), «fieldworkEndYear» := (2022 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((18 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((3 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«other», «interviewCount» := some ((3 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (5 : Rat), «createsCrossBoundaryInteraction» := false, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2017 : Rat), «fieldworkEndYear» := (2018 : Rat), «interviewFormat» := «InterviewFormat».«focusGroups», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((30 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((3 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (2 : Rat), «createsCrossBoundaryInteraction» := false, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := true, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«weakened» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2013 : Rat), «fieldworkStartYear» := (2015 : Rat), «fieldworkEndYear» := (2016 : Rat), «interviewFormat» := «InterviewFormat».«structured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((35 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (2 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«notReported» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2018 : Rat), «fieldworkEndYear» := (2025 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((104 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((15 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((10 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((12 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((9 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (6 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2022 : Rat), «fieldworkEndYear» := (2023 : Rat), «interviewFormat» := «InterviewFormat».«focusGroups», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((48 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (4 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«notReported» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2019 : Rat), «fieldworkEndYear» := (2021 : Rat), «interviewFormat» := «InterviewFormat».«structured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((63 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((9 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «serviceType» := «ServiceType».«voluntaryEnlistment», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2018 : Rat), «fieldworkEndYear» := (2019 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((20 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2017 : Rat), «fieldworkEndYear» := (2021 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((45 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (4 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2017 : Rat), «fieldworkEndYear» := (2019 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2016 : Rat), «fieldworkEndYear» := (2020 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((36 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«reserveServiceOnly», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2019 : Rat), «fieldworkEndYear» := (2020 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((19 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((3 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2018 : Rat), «fieldworkEndYear» := (2020 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := false, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((25 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((5 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2020 : Rat), «fieldworkEndYear» := (2025 : Rat), «interviewFormat» := «InterviewFormat».«semiStructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((54 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((10 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((9 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (5 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := false, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«reserveServiceOnly», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2020 : Rat), «fieldworkEndYear» := (2024 : Rat), «interviewFormat» := «InterviewFormat».«unstructured», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((38 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((7 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((4 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := false, «analyticalDimensionCount» := (4 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«unchanged» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2019 : Rat), «fieldworkEndYear» := (2022 : Rat), «interviewFormat» := «InterviewFormat».«structured», «includesEthnographicFieldwork» := false, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«formerConscripts», «interviewCount» := some ((120 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryTrainers», «interviewCount» := some ((12 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«militaryEducationPersonnel», «interviewCount» := some ((6 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«stateOfficials», «interviewCount» := some ((8 : Rat)) } : «InterviewedGroupsItem»), ({ «role» := «InterviewedGroupsRole».«localAcademics», «interviewCount» := some ((9 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«reinforced» } : Answer),
   ({ «serviceType» := «ServiceType».«mandatoryConscription», «yearIntroduced» := (2014 : Rat), «fieldworkStartYear» := (2020 : Rat), «fieldworkEndYear» := (2021 : Rat), «interviewFormat» := «InterviewFormat».«focusGroups», «includesEthnographicFieldwork» := true, «interviewedGroups» := [({ «role» := «InterviewedGroupsRole».«other», «interviewCount» := some ((18 : Rat)) } : «InterviewedGroupsItem»)], «usesCampSlogan» := true, «analyticalDimensionCount» := (3 : Rat), «createsCrossBoundaryInteraction» := true, «erasesExistingHierarchies» := false, «replacesTribalSolidarity» := false, «stateCenteredReorganization» := true, «citizenNoncitizenBoundaryEffect» := «CitizenNoncitizenBoundaryEffect».«notReported» } : Answer)]

/-- How does Qatar's national military service reshape tribal loyalties and national identity among its citizens? -/
def tried : Organum.Spec.Tried :=
  ⟨"How does Qatar's national military service reshape tribal loyalties and national identity among its citizens?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R07.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Alone.R07
