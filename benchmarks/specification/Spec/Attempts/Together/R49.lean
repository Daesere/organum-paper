import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R49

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

/-- Rule 1: expects the study to analyze Strasbourg decisions. -/
def okEcthrCaseLaw (a : Answer) : Bool :=
  a.includesEcthrCaseLaw

/-- Rule 2: expects the study to analyze Hungarian Constitutional Court decisions. -/
def okHungarianCaseLaw (a : Answer) : Bool :=
  a.includesHungarianCcCaseLaw

/-- Rule 3: expects the case study to include Hungary. -/
def okCountry (a : Answer) : Bool :=
  a.caseStudyCountry == CaseStudyCountry.hungary ||
  a.caseStudyCountry == CaseStudyCountry.hungaryAndPoland

/-- Rule 4: expects both personnel and structural reforms to be studied. -/
def okBothReforms (a : Answer) : Bool :=
  a.removalOfOfficialsCovered && a.courtOrganizationCovered

/-- Rule 5: expects the political setting to be missing or a major change in government. -/
def okSetting (a : Answer) : Bool :=
  missingOr a.comparisonContext fun c => c == ComparisonContext.majorChangeInGovernment

/-- Rule 6: expects a framing that includes constitutional principle. -/
def okFraming (a : Answer) : Bool :=
  a.frameworkDimension == FrameworkDimension.constitutionalPrincipleOnly ||
  a.frameworkDimension == FrameworkDimension.bothConstitutionalPrincipleAndInstitutionalPractice

/-- Rule 7: expects at least 2 standards, identical entries each counting. -/
def okStandardsStated (a : Answer) : Bool :=
  decide (2 ≤ a.standardsIdentified.length)

/-- Rule 8, first part: expects at least one standard from the Strasbourg court. -/
def okStandardFromEcthr (a : Answer) : Bool :=
  a.standardsIdentified.any fun s =>
    s.standardSource == StandardsIdentifiedStandardSource.europeanCourtOfHumanRights ||
    s.standardSource == StandardsIdentifiedStandardSource.bothCourts

/-- Rule 8, second part: expects at least one standard from the Hungarian Constitutional Court. -/
def okStandardFromHungarianCc (a : Answer) : Bool :=
  a.standardsIdentified.any fun s =>
    s.standardSource == StandardsIdentifiedStandardSource.hungarianConstitutionalCourt ||
    s.standardSource == StandardsIdentifiedStandardSource.bothCourts

/-- Rule 9, first part: expects at least one standard for structural reform. -/
def okStandardForStructural (a : Answer) : Bool :=
  a.standardsIdentified.any fun s =>
    s.standardTarget == StandardsIdentifiedStandardTarget.structuralReform ||
    s.standardTarget == StandardsIdentifiedStandardTarget.both

/-- Rule 9, second part: expects at least one standard for personnel reform. -/
def okStandardForPersonnel (a : Answer) : Bool :=
  a.standardsIdentified.any fun s =>
    s.standardTarget == StandardsIdentifiedStandardTarget.personnelReform ||
    s.standardTarget == StandardsIdentifiedStandardTarget.both

/-- Rule 10: expects the number of Strasbourg decisions to be missing or from 2 to 200. -/
def okEcthrCount (a : Answer) : Bool :=
  missingOr a.ecthrDecisionsCount fun n => within 2 200 n

/-- Rule 11: expects the number of domestic decisions to be missing or from 1 to 100. -/
def okDomesticCount (a : Answer) : Bool :=
  missingOr a.domesticDecisionsCount fun n => within 1 100 n

/-- Rule 12: expects the period to be missing, or more than 1 and at most 70 years. -/
def okPeriod (a : Answer) : Bool :=
  missingOr a.timePeriodYears fun y => decide (1 < y) && decide (y ≤ 70)

/-- Accepts an answer exactly when it meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  okEcthrCaseLaw a &&
  okHungarianCaseLaw a &&
  okCountry a &&
  okBothReforms a &&
  okSetting a &&
  okFraming a &&
  okStandardsStated a &&
  okStandardFromEcthr a &&
  okStandardFromHungarianCc a &&
  okStandardForStructural a &&
  okStandardForPersonnel a &&
  okEcthrCount a &&
  okDomesticCount a &&
  okPeriod a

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
  ⟨"What legal standards do the European Court of Human Rights and the Hungarian Constitutional Court use when reviewing structural and personnel reforms of the judiciary after a change in government?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R49.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R49
