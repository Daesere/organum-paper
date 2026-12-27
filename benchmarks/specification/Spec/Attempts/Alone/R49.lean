import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R49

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


/-- Country examined in the detailed case study -/
inductive «CaseStudyCountry» where
  /-- Hungary -/
  | «hungary»
  /-- Poland -/
  | «poland»
  /-- Hungary and Poland -/
  | «hungaryAndPoland»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- How judicial independence is framed in the analysis -/
inductive «FrameworkDimension» where
  /-- constitutional principle only -/
  | «constitutionalPrincipleOnly»
  /-- institutional practice only -/
  | «institutionalPracticeOnly»
  /-- both constitutional principle and institutional practice -/
  | «bothConstitutionalPrincipleAndInstitutionalPractice»
  deriving DecidableEq, Repr

/-- Political context framing the reforms examined in the study -/
inductive «ComparisonContext» where
  /-- routine administrative change -/
  | «routineAdministrativeChange»
  /-- major change in government -/
  | «majorChangeInGovernment»
  /-- constitutional amendment only -/
  | «constitutionalAmendmentOnly»
  deriving DecidableEq, Repr

/-- Court from which the standard originates -/
inductive «StandardsIdentifiedStandardSource» where
  /-- European Court of Human Rights -/
  | «europeanCourtOfHumanRights»
  /-- Hungarian Constitutional Court -/
  | «hungarianConstitutionalCourt»
  /-- both courts -/
  | «bothCourts»
  deriving DecidableEq, Repr

/-- Type of judicial reform the standard addresses -/
inductive «StandardsIdentifiedStandardTarget» where
  /-- structural reform -/
  | «structuralReform»
  /-- personnel reform -/
  | «personnelReform»
  /-- both -/
  | «both»
  deriving DecidableEq, Repr

/-- one of: Legal standards identified from the reviewed case law -/
structure «StandardsIdentifiedItem» where
  /-- Court from which the standard originates -/
  «standardSource» : «StandardsIdentifiedStandardSource»
  /-- Type of judicial reform the standard addresses -/
  «standardTarget» : «StandardsIdentifiedStandardTarget»
  /-- Whether the standard is applied to the reforms in the case study -/
  «appliedToCaseStudy» : Bool
  deriving DecidableEq, Repr

/-- A completed legal study analyzing court case law and a national case study to identify standards for judicial structural and personnel reforms. -/
structure Answer where
  /-- Whether the study analyzes decisions of the European Court of Human Rights -/
  «includesEcthrCaseLaw» : Bool
  /-- Whether the study analyzes decisions of the Hungarian Constitutional Court -/
  «includesHungarianCcCaseLaw» : Bool
  /-- Whether the study analyzes decisions of the Court of Justice of the European Union -/
  «includesCjeuCaseLaw» : Option (Bool)
  /-- Number of European Court of Human Rights decisions analyzed -/
  «ecthrDecisionsCount» : Option (Rat)
  /-- Number of domestic constitutional court decisions analyzed -/
  «domesticDecisionsCount» : Option (Rat)
  /-- Length of the time period covered by the case law review, in years -/
  «timePeriodYears» : Option (Rat)
  /-- Country examined in the detailed case study -/
  «caseStudyCountry» : «CaseStudyCountry»
  /-- Whether the study examines the removal or replacement of existing judges and court officials -/
  «removalOfOfficialsCovered» : Bool
  /-- Whether the study examines changes to court organization or administration -/
  «courtOrganizationCovered» : Bool
  /-- How judicial independence is framed in the analysis -/
  «frameworkDimension» : «FrameworkDimension»
  /-- Political context framing the reforms examined in the study -/
  «comparisonContext» : Option («ComparisonContext»)
  /-- Whether the study offers a normative assessment of the examined reforms -/
  «includesNormativeAssessment» : Bool
  /-- Legal standards identified from the reviewed case law -/
  «standardsIdentified» : List «StandardsIdentifiedItem»
  deriving DecidableEq, Repr

/-- the standard comes from the Strasbourg court (alone or shared). -/
def fromStrasbourg (s : StandardsIdentifiedItem) : Bool :=
  (s.standardSource == .europeanCourtOfHumanRights) || (s.standardSource == .bothCourts)

/-- the standard comes from the Hungarian Constitutional Court (alone or shared). -/
def fromHungarianCourt (s : StandardsIdentifiedItem) : Bool :=
  (s.standardSource == .hungarianConstitutionalCourt) || (s.standardSource == .bothCourts)

/-- the standard concerns personnel reform. -/
def aboutPersonnel (s : StandardsIdentifiedItem) : Bool :=
  (s.standardTarget == .personnelReform) || (s.standardTarget == .both)

/-- the standard concerns structural reform. -/
def aboutStructure (s : StandardsIdentifiedItem) : Bool :=
  (s.standardTarget == .structuralReform) || (s.standardTarget == .both)

/-- Strasbourg case law is not analysed: one of the two named courts is absent. -/
def lacksStrasbourgCases (a : Answer) : Bool :=
  !a.includesEcthrCaseLaw

/-- Hungarian Constitutional Court case law is not analysed: the other named court is absent. -/
def lacksHungarianCases (a : Answer) : Bool :=
  !a.includesHungarianCcCaseLaw

/-- No or a single Strasbourg decision cannot show which standards that court uses. -/
def strasbourgBasisPointless (a : Answer) : Bool :=
  !(ifStated a.ecthrDecisionsCount (fun n => decide (n ≥ 2)))

/-- No or a single domestic decision cannot show which standards that court uses. -/
def hungarianBasisPointless (a : Answer) : Bool :=
  !(ifStated a.domesticDecisionsCount (fun n => decide (n ≥ 2)))

/-- Too short to capture reforms and their review, or longer than the courts have existed. -/
def periodPointless (a : Answer) : Bool :=
  !(ifStated a.timePeriodYears (fun y => within 2 70 y))

/-- The removal or replacement of judges is left out: the personnel half is gone. -/
def lacksPersonnelHalf (a : Answer) : Bool :=
  !a.removalOfOfficialsCovered

/-- Court organisation is left out: the structural half is gone. -/
def lacksStructuralHalf (a : Answer) : Bool :=
  !a.courtOrganizationCovered

/-- Routine administrative change is another situation than a change in government. -/
def wrongSetting (a : Answer) : Bool :=
  a.comparisonContext == some .routineAdministrativeChange

/-- No standard is reported from Strasbourg (also true for an empty list). -/
def noStrasbourgStandard (a : Answer) : Bool :=
  !(a.standardsIdentified.any fromStrasbourg)

/-- No standard is reported from the Hungarian court (also true for an empty list). -/
def noHungarianStandard (a : Answer) : Bool :=
  !(a.standardsIdentified.any fromHungarianCourt)

/-- No reported standard concerns personnel reform. -/
def noPersonnelStandard (a : Answer) : Bool :=
  !(a.standardsIdentified.any aboutPersonnel)

/-- No reported standard concerns structural reform. -/
def noStructuralStandard (a : Answer) : Bool :=
  !(a.standardsIdentified.any aboutStructure)

/-- Size of the case law on both sides, period and political setting are all unstated:
    the reader cannot tell what the standards rest on. -/
def basisUnknown (a : Answer) : Bool :=
  decide (howMany [
    missing a.ecthrDecisionsCount,
    missing a.domesticDecisionsCount,
    missing a.timePeriodYears,
    missing a.comparisonContext] ≥ 4)

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- describes how courts run rather than legal principle
    (a.frameworkDimension == .institutionalPracticeOnly, 2),
    -- close to the setting asked for but not quite it, or no way to tell the setting
    ((a.comparisonContext == some .constitutionalAmendmentOnly)
      || ((missing a.comparisonContext) && (a.caseStudyCountry == .other)), 1),
    -- unclear why this country fits the two courts
    (a.caseStudyCountry == .other, 1),
    -- very thin case law on either side
    ((!(ifStated a.ecthrDecisionsCount (fun n => decide (n ≥ 4))))
      || (!(ifStated a.domesticDecisionsCount (fun n => decide (n ≥ 3)))), 1),
    -- short period, likely to miss part of the leading cases
    (!(ifStated a.timePeriodYears (fun y => decide (y ≥ 5))), 1),
    -- a single standard, or a case study that hangs loose
    ((decide (a.standardsIdentified.length ≤ 1))
      || (!(a.standardsIdentified.any (fun s => s.appliedToCaseStudy))), 1)
    ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(lacksStrasbourgCases a))
  && (!(lacksHungarianCases a))
  && (!(strasbourgBasisPointless a))
  && (!(hungarianBasisPointless a))
  && (!(periodPointless a))
  && (!(lacksPersonnelHalf a))
  && (!(lacksStructuralHalf a))
  && (!(wrongSetting a))
  && (!(noStrasbourgStandard a))
  && (!(noHungarianStandard a))
  && (!(noPersonnelStandard a))
  && (!(noStructuralStandard a))
  && (!(basisUnknown a))
  && (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((19 : Rat)), «domesticDecisionsCount» := some ((15 : Rat)), «timePeriodYears» := some ((12 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«institutionalPracticeOnly», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((29 : Rat)), «domesticDecisionsCount» := some ((9 : Rat)), «timePeriodYears» := some ((14 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«poland», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((28 : Rat)), «domesticDecisionsCount» := some ((21 : Rat)), «timePeriodYears» := some ((14 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungaryAndPoland», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«constitutionalPrincipleOnly», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((13 : Rat)), «domesticDecisionsCount» := some ((11 : Rat)), «timePeriodYears» := some ((25 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«constitutionalPrincipleOnly», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((9 : Rat)), «domesticDecisionsCount» := some ((12 : Rat)), «timePeriodYears» := some ((5 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := false } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((8 : Rat)), «domesticDecisionsCount» := some ((6 : Rat)), «timePeriodYears» := some ((12 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := none, «domesticDecisionsCount» := none, «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((22 : Rat)), «domesticDecisionsCount» := some ((16 : Rat)), «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«constitutionalPrincipleOnly», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((17 : Rat)), «domesticDecisionsCount» := some ((7 : Rat)), «timePeriodYears» := some ((9 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungaryAndPoland», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := false } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((24 : Rat)), «domesticDecisionsCount» := some ((16 : Rat)), «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «includesEcthrCaseLaw» := false, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((0 : Rat)), «domesticDecisionsCount» := some ((22 : Rat)), «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((15 : Rat)), «domesticDecisionsCount» := some ((12 : Rat)), «timePeriodYears» := some ((20 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«routineAdministrativeChange»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := false, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((26 : Rat)), «domesticDecisionsCount» := some ((0 : Rat)), «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((26 : Rat)), «domesticDecisionsCount» := some ((8 : Rat)), «timePeriodYears» := some ((14 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungaryAndPoland», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((24 : Rat)), «domesticDecisionsCount» := some ((15 : Rat)), «timePeriodYears» := some ((14 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«both», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((20 : Rat)), «domesticDecisionsCount» := some ((15 : Rat)), «timePeriodYears» := some ((16 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«institutionalPracticeOnly», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [] } : Answer),
   ({ «includesEcthrCaseLaw» := false, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((0 : Rat)), «domesticDecisionsCount» := some ((18 : Rat)), «timePeriodYears» := some ((16 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((18 : Rat)), «domesticDecisionsCount» := some ((14 : Rat)), «timePeriodYears» := some ((12 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (true), «ecthrDecisionsCount» := some ((22 : Rat)), «domesticDecisionsCount» := some ((9 : Rat)), «timePeriodYears» := some ((15 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := true, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«personnelReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer),
   ({ «includesEcthrCaseLaw» := true, «includesHungarianCcCaseLaw» := true, «includesCjeuCaseLaw» := some (false), «ecthrDecisionsCount» := some ((20 : Rat)), «domesticDecisionsCount» := some ((18 : Rat)), «timePeriodYears» := some ((12 : Rat)), «caseStudyCountry» := «CaseStudyCountry».«hungary», «removalOfOfficialsCovered» := true, «courtOrganizationCovered» := true, «frameworkDimension» := «FrameworkDimension».«bothConstitutionalPrincipleAndInstitutionalPractice», «comparisonContext» := some («ComparisonContext».«majorChangeInGovernment»), «includesNormativeAssessment» := false, «standardsIdentified» := [({ «standardSource» := «StandardsIdentifiedStandardSource».«europeanCourtOfHumanRights», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«hungarianConstitutionalCourt», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»), ({ «standardSource» := «StandardsIdentifiedStandardSource».«bothCourts», «standardTarget» := «StandardsIdentifiedStandardTarget».«structuralReform», «appliedToCaseStudy» := true } : «StandardsIdentifiedItem»)] } : Answer)]

/-- What legal standards do the European Court of Human Rights and the Hungarian Constitutional Court use when reviewing structural and personnel reforms of the judiciary after a change in government? -/
def tried : Organum.Spec.Tried :=
  ⟨"What legal standards do the European Court of Human Rights and the Hungarian Constitutional Court use when reviewing structural and personnel reforms of the judiciary after a change in government?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R49.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R49
