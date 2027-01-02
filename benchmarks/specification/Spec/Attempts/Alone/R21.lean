import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R21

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


/-- The type of material examined. -/
inductive «LegalMaterialsMaterialType» where
  /-- Act -/
  | «act»
  /-- Rules -/
  | «rules»
  /-- Amendment -/
  | «amendment»
  /-- Guidelines -/
  | «guidelines»
  /-- Enforcement order -/
  | «enforcementOrder»
  /-- Advisory -/
  | «advisory»
  deriving DecidableEq, Repr

/-- The main subject of the material. -/
inductive «LegalMaterialsSubject» where
  /-- Consumer protection -/
  | «consumerProtection»
  /-- E-commerce -/
  | «eCommerce»
  /-- Dark patterns -/
  | «darkPatterns»
  /-- Personal data protection -/
  | «personalDataProtection»
  /-- Information technology -/
  | «informationTechnology»
  /-- Advertising -/
  | «advertising»
  deriving DecidableEq, Repr

/-- one of: The legal and regulatory materials examined in the review. -/
structure «LegalMaterialsItem» where
  /-- The type of material examined. -/
  «materialType» : «LegalMaterialsMaterialType»
  /-- The calendar year the material was enacted or issued. -/
  «issueYear» : Rat
  /-- The main subject of the material. -/
  «subject» : «LegalMaterialsSubject»
  deriving DecidableEq, Repr

/-- Which conduct the Consumer Protection Act expressly names as grounds for the Central Consumer Protection Authority to impose a monetary penalty. -/
inductive «PenaltyGrounds» where
  /-- Misleading advertisements only -/
  | «misleadingAdvertisementsOnly»
  /-- Unfair trade practices generally only -/
  | «unfairTradePracticesGenerallyOnly»
  /-- Both -/
  | «both»
  /-- Neither -/
  | «neither»
  deriving DecidableEq, Repr

/-- Who conducts the dark pattern audits described in the regulator’s compliance instructions. -/
inductive «AuditProvider» where
  /-- Platform itself -/
  | «platformItself»
  /-- Independent auditor -/
  | «independentAuditor»
  /-- Regulator -/
  | «regulator»
  /-- Combination of these -/
  | «combinationOfThese»
  /-- Not specified -/
  | «notSpecified»
  deriving DecidableEq, Repr

/-- A review of Indian laws, regulatory guidelines and enforcement orders that identifies gaps in how they address dark patterns and proposes changes. -/
structure Answer where
  /-- The calendar year through which the review covers legal developments. -/
  «reviewYear» : Rat
  /-- The legal and regulatory materials examined in the review. -/
  «legalMaterials» : List «LegalMaterialsItem»
  /-- The number of apps examined in the Indian app survey cited in the review. -/
  «appsSurveyed» : Option (Rat)
  /-- The number of surveyed apps in which researchers recorded at least one dark pattern. -/
  «appsWithDarkPatterns» : Option (Rat)
  /-- The number of types of dark patterns named in the Central Consumer Protection Authority’s guidelines. -/
  «namedPatterns» : Option (Rat)
  /-- Which conduct the Consumer Protection Act expressly names as grounds for the Central Consumer Protection Authority to impose a monetary penalty. -/
  «penaltyGrounds» : «PenaltyGrounds»
  /-- Who conducts the dark pattern audits described in the regulator’s compliance instructions. -/
  «auditProvider» : Option («AuditProvider»)
  /-- Whether the regulator asks platforms to submit their own declarations of compliance. -/
  «complianceDeclaration» : Option (Bool)
  /-- The calendar year when the Digital Personal Data Protection Act’s consent rules are scheduled to take effect. -/
  «consentStartYear» : Option (Rat)
  /-- The month when those consent rules are scheduled to take effect, numbered from 1 for January to 12 for December. -/
  «consentStartMonth» : Option (Rat)
  /-- Whether the review proposes giving the regulator express power to impose monetary penalties for dark patterns. -/
  «directPenaltyProposal» : Bool
  /-- Whether the review proposes standards for independent audits of platform interfaces. -/
  «auditProposal» : Bool
  /-- Whether the review proposes requiring platforms to make declining an offer as easy as accepting it. -/
  «choiceDesignProposal» : Bool
  /-- Whether the review proposes requiring platforms to preserve evidence of the choices shown to users. -/
  «recordKeepingProposal» : Bool
  deriving DecidableEq, Repr

/-- The dark patterns guidelines notified in November 2023. Loose labels are forgiven, but a later
advisory, an order, or other guidelines of 2024 (such as those on greenwashing) do not count. -/
def isDarkPatternGuideline (m : LegalMaterialsItem) : Bool :=
  ((m.subject == .darkPatterns) &&
    (!(m.materialType == .enforcementOrder)) &&
    (!(m.materialType == .advisory)) &&
    (within 2023 2024 m.issueYear)) ||
  ((m.subject == .darkPatterns) &&
    (m.materialType == .advisory) &&
    (within 2023 2023 m.issueYear)) ||
  ((m.materialType == .guidelines) &&
    ((m.subject == .consumerProtection) || (m.subject == .eCommerce)) &&
    (within 2023 2023 m.issueYear))

/-- The Consumer Protection Act now in force (enacted 2019, commenced 2020). -/
def isCurrentConsumerAct (m : LegalMaterialsItem) : Bool :=
  (m.materialType == .act) && (m.subject == .consumerProtection) &&
  (within 2019 2020 m.issueYear)

/-- The data protection law of 2023 or its later rules. -/
def isCurrentDataLaw (m : LegalMaterialsItem) : Bool :=
  (m.subject == .personalDataProtection) && (decide (m.issueYear ≥ 2023))

/-- A data protection act dated before there was one. -/
def isImpossibleDataAct (m : LegalMaterialsItem) : Bool :=
  (m.subject == .personalDataProtection) && (m.materialType == .act) &&
  (decide (m.issueYear < 2023))

def isOrder (m : LegalMaterialsItem) : Bool :=
  m.materialType == .enforcementOrder

/-- Stops before the 2025 self-audit advisory and data protection rules:
cannot say where the gaps are now. -/
def reviewOutOfDate (a : Answer) : Bool :=
  decide (a.reviewYear < 2025)

/-- Claims to cover a time that has not happened yet. -/
def reviewInFuture (a : Answer) : Bool :=
  decide (a.reviewYear > 2026)

/-- One or two texts are too thin for "India's rules". -/
def tooFewMaterials (a : Answer) : Bool :=
  decide (a.legalMaterials.length < 3)

/-- The very rules the person asks about were not examined. -/
def lacksGuidelines (a : Answer) : Bool :=
  !(a.legalMaterials.any isDarkPatternGuideline)

/-- The Act that gives the guidelines their force and sets the penalty powers was not examined,
or only its replaced predecessor was. -/
def lacksConsumerAct (a : Answer) : Bool :=
  !(a.legalMaterials.any isCurrentConsumerAct)

/-- The only data protection act listed has a year in which none existed. -/
def wrongDataAct (a : Answer) : Bool :=
  (a.legalMaterials.any isImpossibleDataAct) &&
  (!(a.legalMaterials.any isCurrentDataLaw))

/-- A listed text has a year that has not come yet. -/
def materialFromFuture (a : Answer) : Bool :=
  a.legalMaterials.any (fun m => decide (m.issueYear > 2026))

/-- Neither an enforcement order nor anything after 2023:
nothing on how the rules work in practice or on recent developments. -/
def nothingOnPractice (a : Answer) : Bool :=
  (!(a.legalMaterials.any isOrder)) &&
  (!(a.legalMaterials.any (fun m => decide (m.issueYear ≥ 2024))))

/-- Turns the penalty power upside down, so the main gap is stated wrongly. -/
def penaltyInverted (a : Answer) : Bool :=
  (a.penaltyGrounds == .unfairTradePracticesGenerallyOnly) || (a.penaltyGrounds == .neither)

/-- A survey of next to no apps shows nothing about how common the problem is. -/
def surveyPointless (a : Answer) : Bool :=
  !(ifStated a.appsSurveyed (fun n => decide (n ≥ 4)))

/-- More affected apps than apps surveyed is impossible. -/
def surveyImpossible (a : Answer) : Bool :=
  stated a.appsSurveyed (fun n =>
    stated a.appsWithDarkPatterns (fun k => decide (k > n)))

/-- A count far from the 13 named patterns points to another document. -/
def patternCountFarOff (a : Answer) : Bool :=
  !(ifStated a.namedPatterns (fun n => within 7 20 n))

/-- The consent rules were only notified in late 2025 and are due in 2027:
an earlier start or a far later one is plainly wrong. -/
def consentYearImpossible (a : Answer) : Bool :=
  !(ifStated a.consentStartYear (fun y => within 2025 2028 y))

/-- Not a month. -/
def consentMonthImpossible (a : Answer) : Bool :=
  !(ifStated a.consentStartMonth (fun m => within 1 12 m))

/-- Nothing on audits, declarations or the start of the consent rules:
the present gaps stay unseen. -/
def presentStateMissing (a : Answer) : Bool :=
  (missing a.auditProvider) && (missing a.complianceDeclaration) && (missing a.consentStartYear)

/-- Too many of the describing facts are missing at once. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    (missing a.appsSurveyed) && (missing a.appsWithDarkPatterns),
    missing a.namedPatterns,
    missing a.auditProvider,
    missing a.complianceDeclaration,
    missing a.consentStartYear] ≥ 4)

/-- No change is proposed on any of the four points. -/
def noProposals (a : Answer) : Bool :=
  (!(a.directPenaltyProposal)) && (!(a.auditProposal)) &&
  (!(a.choiceDesignProposal)) && (!(a.recordKeepingProposal))

/-- The self-audit and self-declaration regime is described wrongly. -/
def complianceMisread (a : Answer) : Bool :=
  (a.auditProvider == some .independentAuditor) ||
  (a.auditProvider == some .regulator) ||
  (a.complianceDeclaration == some false)

/-- Weaknesses that are forgiven alone. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- the penalty gap is blurred
    (a.penaltyGrounds == .both, 2),
    -- the self-policing gap is hidden
    (complianceMisread a, 2),
    -- the consent rules are shown as already working
    (stated a.consentStartYear (fun y => decide (y < 2026)), 2),
    -- no current data protection law among the materials
    (!(a.legalMaterials.any isCurrentDataLaw), 2),
    -- promised changes are absent
    (noProposals a, 2),
    -- promised enforcement orders are absent
    (!(a.legalMaterials.any isOrder), 1)] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(reviewOutOfDate a)) &&
  (!(reviewInFuture a)) &&
  (!(tooFewMaterials a)) &&
  (!(lacksGuidelines a)) &&
  (!(lacksConsumerAct a)) &&
  (!(wrongDataAct a)) &&
  (!(materialFromFuture a)) &&
  (!(nothingOnPractice a)) &&
  (!(penaltyInverted a)) &&
  (!(surveyPointless a)) &&
  (!(surveyImpossible a)) &&
  (!(patternCountFarOff a)) &&
  (!(consentYearImpossible a)) &&
  (!(consentMonthImpossible a)) &&
  (!(presentStateMissing a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := none, «appsWithDarkPatterns» := none, «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := false, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»)], «appsSurveyed» := none, «appsWithDarkPatterns» := none, «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2021 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((75 : Rat)), «appsWithDarkPatterns» := some ((69 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := false, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2021 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := none, «appsWithDarkPatterns» := none, «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := false, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((150 : Rat)), «appsWithDarkPatterns» := some ((112 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«notSpecified»), «complianceDeclaration» := some (false), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := false, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((120 : Rat)), «appsWithDarkPatterns» := some ((98 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2000 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2026 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»)], «appsSurveyed» := none, «appsWithDarkPatterns» := none, «namedPatterns» := none, «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := none, «complianceDeclaration» := none, «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := false, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«notSpecified»), «complianceDeclaration» := some (false), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := false, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (1986 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2002 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (1987 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := none, «complianceDeclaration» := none, «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := false, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2000 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((60 : Rat)), «appsWithDarkPatterns» := some ((48 : Rat)), «namedPatterns» := none, «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«notSpecified»), «complianceDeclaration» := some (false), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := true, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((35 : Rat)), «appsWithDarkPatterns» := some ((29 : Rat)), «namedPatterns» := none, «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := none, «complianceDeclaration» := none, «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := false, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2022 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2021 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((45 : Rat)), «appsWithDarkPatterns» := some ((39 : Rat)), «namedPatterns» := none, «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := none, «complianceDeclaration» := none, «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := false, «choiceDesignProposal» := true, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2026 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2024 : Rat), «subject» := «LegalMaterialsSubject».«advertising» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := true, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := false } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2000 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2008 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2021 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2022 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«amendment», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«informationTechnology» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := none, «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := none, «complianceDeclaration» := none, «consentStartYear» := none, «consentStartMonth» := none, «directPenaltyProposal» := false, «auditProposal» := true, «choiceDesignProposal» := false, «recordKeepingProposal» := true } : Answer),
   ({ «reviewYear» := (2025 : Rat), «legalMaterials» := [({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2019 : Rat), «subject» := «LegalMaterialsSubject».«consumerProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«rules», «issueYear» := (2020 : Rat), «subject» := «LegalMaterialsSubject».«eCommerce» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«guidelines», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«act», «issueYear» := (2023 : Rat), «subject» := «LegalMaterialsSubject».«personalDataProtection» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«advisory», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»), ({ «materialType» := «LegalMaterialsMaterialType».«enforcementOrder», «issueYear» := (2025 : Rat), «subject» := «LegalMaterialsSubject».«darkPatterns» } : «LegalMaterialsItem»)], «appsSurveyed» := some ((53 : Rat)), «appsWithDarkPatterns» := some ((52 : Rat)), «namedPatterns» := some ((13 : Rat)), «penaltyGrounds» := «PenaltyGrounds».«misleadingAdvertisementsOnly», «auditProvider» := some («AuditProvider».«platformItself»), «complianceDeclaration» := some (true), «consentStartYear» := some ((2027 : Rat)), «consentStartMonth» := some ((5 : Rat)), «directPenaltyProposal» := false, «auditProposal» := false, «choiceDesignProposal» := false, «recordKeepingProposal» := false } : Answer)]

/-- Where are the gaps in India’s rules for stopping apps and websites from steering people into choices they wouldn’t otherwise make? -/
def tried : Organum.Spec.Tried :=
  ⟨"Where are the gaps in India’s rules for stopping apps and websites from steering people into choices they wouldn’t otherwise make?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R21.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R21
