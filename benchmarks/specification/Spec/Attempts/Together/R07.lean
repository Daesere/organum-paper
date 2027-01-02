import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R07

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

/-- the item is a group of former conscripts. -/
def isConscriptEntry (g : InterviewedGroupsItem) : Bool :=
  g.role == InterviewedGroupsRole.formerConscripts

/-- the item is a group of trainers, military-education personnel or state officials. -/
def isAuthorityEntry (g : InterviewedGroupsItem) : Bool :=
  g.role == InterviewedGroupsRole.militaryTrainers ||
  g.role == InterviewedGroupsRole.militaryEducationPersonnel ||
  g.role == InterviewedGroupsRole.stateOfficials

/-- the stated count of a group, where a missing count adds 0. -/
def countOrZero (g : InterviewedGroupsItem) : Rat :=
  g.interviewCount.getD 0

/-- C: the sum of the counts over the conscript entries. -/
def conscriptCount (a : Answer) : Rat :=
  total ((a.interviewedGroups.filter fun g => isConscriptEntry g).map fun g => countOrZero g)

/-- the sum of the counts over the entries of people in authority. -/
def authorityCount (a : Answer) : Rat :=
  total ((a.interviewedGroups.filter fun g => isAuthorityEntry g).map fun g => countOrZero g)

/-- the sum of the counts over all roles. -/
def allRolesCount (a : Answer) : Rat :=
  total (a.interviewedGroups.map fun g => countOrZero g)

/-- at least one conscript entry has no stated count. -/
def someConscriptCountMissing (a : Answer) : Bool :=
  a.interviewedGroups.any fun g =>
    isConscriptEntry g && missingOr g.interviewCount (fun _ => false)

/-- Rule 1: expects mandatory conscription. -/
def okServiceType (a : Answer) : Bool :=
  a.serviceType == ServiceType.mandatoryConscription

/-- Rule 2: expects an introduction year from 2013 to 2015. -/
def okYearIntroduced (a : Answer) : Bool :=
  within 2013 2015 a.yearIntroduced

/-- Rule 3: expects fieldwork to end from 2014 to 2027, and not before
the introduction of the programme or the start of the fieldwork. -/
def okFieldworkYears (a : Answer) : Bool :=
  within 2014 2027 a.fieldworkEndYear &&
  decide (a.yearIntroduced ≤ a.fieldworkEndYear) &&
  decide (a.fieldworkStartYear ≤ a.fieldworkEndYear)

/-- Rule 4: expects at least one group of former conscripts. -/
def okHasConscripts (a : Answer) : Bool :=
  a.interviewedGroups.any fun g => isConscriptEntry g

/-- Rule 5: expects at least 4 conscripts, unless a conscript count is missing. -/
def okConscriptMinimum (a : Answer) : Bool :=
  someConscriptCountMissing a || decide ((4 : Rat) ≤ conscriptCount a)

/-- Rule 6: expects at least 6 stated conscripts when there is no ethnographic fieldwork. -/
def okInterviewOnlyCount (a : Answer) : Bool :=
  a.includesEthnographicFieldwork || decide ((6 : Rat) ≤ conscriptCount a)

/-- Rule 7: expects at least 6 conscripts when fieldwork ended before 2015,
unless a conscript count is missing. -/
def okEarlyFieldworkCount (a : Answer) : Bool :=
  decide ((2015 : Rat) ≤ a.fieldworkEndYear) ||
  someConscriptCountMissing a ||
  decide ((6 : Rat) ≤ conscriptCount a)

/-- Rule 8: expects interviews that are not structured when there is no ethnographic fieldwork. -/
def okInterviewFormat (a : Answer) : Bool :=
  a.includesEthnographicFieldwork ||
  !(a.interviewFormat == InterviewFormat.structured)

/-- Rule 9: expects more conscripts than people in authority when focus groups
are used without ethnographic fieldwork. -/
def okFocusGroupBalance (a : Answer) : Bool :=
  a.includesEthnographicFieldwork ||
  !(a.interviewFormat == InterviewFormat.focusGroups) ||
  decide (authorityCount a < conscriptCount a)

/-- Rule 10: expects from 1 to 10 analytical dimensions. -/
def okDimensionCount (a : Answer) : Bool :=
  within 1 10 a.analyticalDimensionCount

/-- Rule 11: expects at most 500 stated interviews over all roles. -/
def okFeasibleTotal (a : Answer) : Bool :=
  decide (allRolesCount a ≤ (500 : Rat))

/-- expects an answer that meets all eleven rules. -/
def accepts (a : Answer) : Bool :=
  okServiceType a &&
  okYearIntroduced a &&
  okFieldworkYears a &&
  okHasConscripts a &&
  okConscriptMinimum a &&
  okInterviewOnlyCount a &&
  okEarlyFieldworkCount a &&
  okInterviewFormat a &&
  okFocusGroupBalance a &&
  okDimensionCount a &&
  okFeasibleTotal a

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
  ⟨"How does Qatar's national military service reshape tribal loyalties and national identity among its citizens?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R07.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Together.R07
