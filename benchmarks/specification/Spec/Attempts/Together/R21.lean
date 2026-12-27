import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R21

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

/-- Rule 1: expects the review year to be from 2023 to 2027. -/
def periodCovered (a : Answer) : Bool :=
  within 2023 2027 a.reviewYear

/-- Expects material from 2023 or later that is either on dark patterns (not an enforcement order),
or guidelines or an advisory on consumer protection or e-commerce. -/
def isDarkPatternInstrument (x : LegalMaterialsItem) : Bool :=
  decide (2023 ≤ x.issueYear) &&
  ((x.subject == LegalMaterialsSubject.darkPatterns &&
      !(x.materialType == LegalMaterialsMaterialType.enforcementOrder)) ||
   ((x.subject == LegalMaterialsSubject.consumerProtection ||
      x.subject == LegalMaterialsSubject.eCommerce) &&
    (x.materialType == LegalMaterialsMaterialType.guidelines ||
      x.materialType == LegalMaterialsMaterialType.advisory)))

/-- Rule 2: expects at least one dark-pattern instrument among the materials. -/
def instrumentExamined (a : Answer) : Bool :=
  (a.legalMaterials.any fun x => isDarkPatternInstrument x)

/-- Expects a consumer protection act or amendment from 2019 or later. -/
def isCurrentParentAct (x : LegalMaterialsItem) : Bool :=
  x.subject == LegalMaterialsSubject.consumerProtection &&
  (x.materialType == LegalMaterialsMaterialType.act ||
    x.materialType == LegalMaterialsMaterialType.amendment) &&
  decide (2019 ≤ x.issueYear)

/-- Rule 3: expects the current parent Act among the materials. -/
def parentActExamined (a : Answer) : Bool :=
  (a.legalMaterials.any fun x => isCurrentParentAct x)

/-- Expects at least one of the audit provider, compliance declaration or consent start year
to be given, with any value. -/
def recentFactGiven (a : Answer) : Bool :=
  a.auditProvider.isSome || a.complianceDeclaration.isSome || a.consentStartYear.isSome

/-- Rule 4: expects a review dated 2025 or later to have material from 2025 or later,
or one of the recent facts. -/
def currencyShown (a : Answer) : Bool :=
  !(decide (2025 ≤ a.reviewYear)) ||
  (a.legalMaterials.any fun x => decide (2025 ≤ x.issueYear)) ||
  recentFactGiven a

/-- Expects material on personal data protection. -/
def isPrivacyMaterial (x : LegalMaterialsItem) : Bool :=
  x.subject == LegalMaterialsSubject.personalDataProtection

/-- Rule 5: expects privacy law, if covered, to include material from 2023 or later,
or the consent start year to be given. -/
def privacyNotOutdated (a : Answer) : Bool :=
  !(a.legalMaterials.any fun x => isPrivacyMaterial x) ||
  (a.legalMaterials.any fun x => isPrivacyMaterial x && decide (2023 ≤ x.issueYear)) ||
  a.consentStartYear.isSome

/-- Expects at least one proposal other than the direct penalty power. -/
def otherProposalMade (a : Answer) : Bool :=
  a.auditProposal || a.choiceDesignProposal || a.recordKeepingProposal

/-- Rule 6: expects at least one proposal or at least one of the recent facts. -/
def moreThanCatalogue (a : Answer) : Bool :=
  a.directPenaltyProposal || otherProposalMade a || recentFactGiven a

/-- Expects the review to say that the Act already allows penalties for unfair trade practices. -/
def penaltyPowerExists (a : Answer) : Bool :=
  a.penaltyGrounds == PenaltyGrounds.both ||
  a.penaltyGrounds == PenaltyGrounds.unfairTradePracticesGenerallyOnly

/-- Rule 7: expects another proposal too when the review proposes a penalty power
that it says already exists. -/
def proposalNotRedundant (a : Answer) : Bool :=
  !(penaltyPowerExists a && a.directPenaltyProposal) || otherProposalMade a

/-- Expects all seven rules to be met. -/
def accepts (a : Answer) : Bool :=
  periodCovered a &&
  instrumentExamined a &&
  parentActExamined a &&
  currencyShown a &&
  privacyNotOutdated a &&
  moreThanCatalogue a &&
  proposalNotRedundant a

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
  ⟨"Where are the gaps in India’s rules for stopping apps and websites from steering people into choices they wouldn’t otherwise make?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R21.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R21
