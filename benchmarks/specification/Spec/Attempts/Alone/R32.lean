import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R32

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


/-- Which companies the measure covers. -/
inductive «BoardMeasuresCompanyScope» where
  /-- All companies -/
  | «allCompanies»
  /-- Listed companies -/
  | «listedCompanies»
  /-- Companies above a size threshold -/
  | «companiesAboveASizeThreshold»
  /-- State-controlled companies -/
  | «stateControlledCompanies»
  /-- Other defined group -/
  | «otherDefinedGroup»
  deriving DecidableEq, Repr

/-- What the measure calls for. -/
inductive «BoardMeasuresMechanism» where
  /-- Board composition target -/
  | «boardCompositionTarget»
  /-- Director selection procedure -/
  | «directorSelectionProcedure»
  /-- Public reporting -/
  | «publicReporting»
  /-- Financial incentive -/
  | «financialIncentive»
  /-- Other action -/
  | «otherAction»
  deriving DecidableEq, Repr

/-- one of: The measures the review identified concerning the representation of women on company boards. -/
structure «BoardMeasuresItem» where
  /-- The calendar year the measure was adopted. -/
  «adoptionYear» : Rat
  /-- Which companies the measure covers. -/
  «companyScope» : «BoardMeasuresCompanyScope»
  /-- What the measure calls for. -/
  «mechanism» : «BoardMeasuresMechanism»
  /-- The minimum share of board seats specified for women, as a percentage. -/
  «targetShare» : Option (Rat)
  /-- Whether the text of the measure specifies a penalty for noncompliance. -/
  «penaltySpecified» : Bool
  deriving DecidableEq, Repr

/-- Where the review obtained information on what companies did in practice. -/
inductive «ImplementationSources» where
  /-- Company disclosures -/
  | «companyDisclosures»
  /-- Public agency reports -/
  | «publicAgencyReports»
  /-- Published research -/
  | «publishedResearch»
  /-- Court records -/
  | «courtRecords»
  /-- Multiple sources -/
  | «multipleSources»
  deriving DecidableEq, Repr

/-- A review of Spanish laws on women’s representation on company boards, with findings on how companies have put the measures into practice. -/
structure Answer where
  /-- The last calendar year covered by the review. -/
  «cutoffYear» : Rat
  /-- Whether the review examined the equality provisions of the Spanish Constitution. -/
  «constitutionReviewed» : Bool
  /-- The number of Spanish laws examined, excluding the Constitution. -/
  «lawsReviewed» : Option (Rat)
  /-- Whether the review examined court decisions. -/
  «courtDecisions» : Bool
  /-- Whether the review drew on published academic studies. -/
  «academicLiterature» : Bool
  /-- Whether the review included corporate governance codes. -/
  «governanceCodes» : Option (Bool)
  /-- The measures the review identified concerning the representation of women on company boards. -/
  «boardMeasures» : List «BoardMeasuresItem»
  /-- Whether the review identified a public body assigned to monitor board composition. -/
  «monitoringBody» : Option (Bool)
  /-- Where the review obtained information on what companies did in practice. -/
  «implementationSources» : «ImplementationSources»
  /-- The number of companies covered by the most recent board composition figures cited. -/
  «companiesObserved» : Option (Rat)
  /-- The calendar year to which the most recent board composition figures refer. -/
  «observationYear» : Option (Rat)
  /-- The percentage of board seats held by women in the most recent figures cited. -/
  «womenBoardShare» : Option (Rat)
  deriving DecidableEq, Repr

/-- The item sets a share of seats: coded as a composition target, or with a stated share. -/
def isTargetLike (m : BoardMeasuresItem) : Bool :=
  (m.mechanism == .boardCompositionTarget) || (!(missing m.targetShare))

/-- The item reaches beyond state-controlled companies. -/
def isGeneralScope (m : BoardMeasuresItem) : Bool :=
  !(m.companyScope == .stateControlledCompanies)

/-- Recognisable as the board target of the 2007 Equality Law. -/
def isLaw2007 (m : BoardMeasuresItem) : Bool :=
  (within 2007 2008 m.adoptionYear) && (isGeneralScope m) && (isTargetLike m)

/-- Recognisable as the binding parity law of 2024. -/
def isLaw2024 (m : BoardMeasuresItem) : Bool :=
  (within 2024 2025 m.adoptionYear) && (isGeneralScope m) &&
    ((isTargetLike m) || (m.mechanism == .directorSelectionProcedure))

/-- The share, if stated, is near the real 40 percent. -/
def shareCredible (m : BoardMeasuresItem) : Bool :=
  ifStated m.targetShare (fun s => within 30 50 s)

def has2007 (a : Answer) : Bool := a.boardMeasures.any isLaw2007

def has2024 (a : Answer) : Bool := a.boardMeasures.any isLaw2024

/-- The 2007 law started Spain's effort; without it the story has no core.
    This also catches empty lists, codes only, state companies only and wrong dates. -/
def lacks2007Law (a : Answer) : Bool := !(has2007 a)

/-- A review that claims to run to 2025 or later but omits the binding quota misleads. -/
def lacks2024LawThoughCurrent (a : Answer) : Bool :=
  (decide (a.cutoffYear ≥ 2025)) && (!(has2024 a))

/-- The review ended about a decade ago or more, so today's law is absent. -/
def longOutOfDate (a : Answer) : Bool := decide (a.cutoffYear < 2016)

/-- A review cannot cover years that have not come yet. -/
def cutoffInFuture (a : Answer) : Bool := decide (a.cutoffYear > 2026)

/-- No law was examined, though the question is about laws. -/
def noLawExamined (a : Answer) : Bool :=
  !(ifStated a.lawsReviewed (fun n => decide (n ≥ 1)))

/-- A Spanish board quota long before 2006 contradicts the known history. -/
def quotaBeforeItsTime (a : Answer) : Bool :=
  a.boardMeasures.any (fun m =>
    (m.mechanism == .boardCompositionTarget) && (decide (m.adoptionYear < 2005)))

/-- The early targets are known for having no penalty; claiming one is a serious error. -/
def falsePenaltyOnSoftTarget (a : Answer) : Bool :=
  a.boardMeasures.any (fun m =>
    (m.mechanism == .boardCompositionTarget) && (isGeneralScope m) &&
      (decide (m.adoptionYear < 2023)) && m.penaltySpecified)

/-- A main target is plainly false: no entry for that law has a credible share. -/
def falseMainTarget (a : Answer) : Bool :=
  ((has2007 a) && (!(a.boardMeasures.any (fun m => (isLaw2007 m) && (shareCredible m))))) ||
  ((has2024 a) && (!(a.boardMeasures.any (fun m => (isLaw2024 m) && (shareCredible m)))))

/-- Neither main law comes with the share it demands, so nobody can tell what is asked. -/
def noTargetShareAtAll (a : Answer) : Bool :=
  !(a.boardMeasures.any (fun m =>
    ((isLaw2007 m) || (isLaw2024 m)) && (!(missing m.targetShare))))

/-- Measures or figures dated clearly after the end of the review. -/
def datesImpossible (a : Answer) : Bool :=
  (a.boardMeasures.any (fun m => decide (m.adoptionYear > a.cutoffYear + 1))) ||
  (!(ifStated a.observationYear (fun y => decide (y ≤ a.cutoffYear + 1))))

/-- Figures from before the laws could work show only the starting point. -/
def figuresBeforeEffect (a : Answer) : Bool :=
  !(ifStated a.observationYear (fun y => decide (y ≥ 2009)))

/-- A handful of firms says nothing about Spanish companies. -/
def hardlyAnyCompany (a : Answer) : Bool :=
  !(ifStated a.companiesObserved (fun n => decide (n ≥ 5)))

/-- Practically no women, or a clear majority, contradicts what is known of Spanish boards. -/
def shareImpossible (a : Answer) : Bool :=
  !(ifStated a.womenBoardShare (fun s => (decide (s > 1)) && (decide (s < 55))))

/-- The promised findings on practice are empty. -/
def noPracticeFigures (a : Answer) : Bool :=
  (missing a.womenBoardShare) && (missing a.observationYear) && (missing a.companiesObserved)

/-- A law is listed, but none of its entries states the share. -/
def lawWithoutShare (a : Answer) (p : BoardMeasuresItem → Bool) : Bool :=
  (a.boardMeasures.any p) &&
    (!(a.boardMeasures.any (fun m => (p m) && (!(missing m.targetShare)))))

/-- Too many of the describing facts are missing. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.lawsReviewed,
    missing a.governanceCodes,
    missing a.monitoringBody,
    missing a.companiesObserved,
    missing a.observationYear,
    missing a.womenBoardShare,
    lawWithoutShare a isLaw2007,
    lawWithoutShare a isLaw2024
  ] ≥ 4)

/-- The review is dated, or closed in 2024 without the law of that year. -/
def somewhatDated (a : Answer) : Bool :=
  (decide (a.cutoffYear < 2019)) ||
  ((decide (a.cutoffYear ≥ 2024)) && (!(has2024 a)))

/-- Figures much older than the review, or a slip of a year in the dates. -/
def datesWeak (a : Answer) : Bool :=
  (!(ifStated a.observationYear (fun y =>
      (decide (a.cutoffYear - y < 7)) && (decide (y ≤ a.cutoffYear))))) ||
  (a.boardMeasures.any (fun m => decide (m.adoptionYear > a.cutoffYear)))

/-- The share is missing, or hard to believe for its year. -/
def shareWeak (a : Answer) : Bool :=
  (missing a.womenBoardShare) ||
  ((stated a.observationYear (fun y => decide (y ≤ 2012))) &&
    (stated a.womenBoardShare (fun s => decide (s > 25)))) ||
  ((stated a.observationYear (fun y => decide (y ≥ 2020))) &&
    (stated a.womenBoardShare (fun s => decide (s < 10))))

/-- The force, the reach or the share of a main law is described misleadingly or left out. -/
def legalDetailWeak (a : Answer) : Bool :=
  ((has2024 a) &&
    (!(a.boardMeasures.any (fun m => (isLaw2024 m) && m.penaltySpecified)))) ||
  ((has2007 a) &&
    (!(a.boardMeasures.any (fun m =>
      (isLaw2007 m) && (!(m.companyScope == .allCompanies)))))) ||
  (lawWithoutShare a isLaw2007) ||
  (lawWithoutShare a isLaw2024)

/-- Several real weaknesses come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (somewhatDated a, 2),
    (!(ifStated a.companiesObserved (fun n => decide (n ≥ 15))), 2),
    (a.implementationSources == .courtRecords, 2),
    (datesWeak a, 2),
    (shareWeak a, 2),
    (legalDetailWeak a, 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(lacks2007Law a)) &&
  (!(lacks2024LawThoughCurrent a)) &&
  (!(longOutOfDate a)) &&
  (!(cutoffInFuture a)) &&
  (!(noLawExamined a)) &&
  (!(quotaBeforeItsTime a)) &&
  (!(falsePenaltyOnSoftTarget a)) &&
  (!(falseMainTarget a)) &&
  (!(noTargetShareAtAll a)) &&
  (!(datesImpossible a)) &&
  (!(figuresBeforeEffect a)) &&
  (!(hardlyAnyCompany a)) &&
  (!(shareImpossible a)) &&
  (!(noPracticeFigures a)) &&
  (!(tooMuchMissing a)) &&
  (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((6 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := none, «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«allCompanies», «mechanism» := «BoardMeasuresMechanism».«financialIncentive», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publishedResearch», «companiesObserved» := some ((112 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((167 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((8 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := some ((118 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((181 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((2 : Rat)), «courtDecisions» := false, «academicLiterature» := false, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«otherDefinedGroup», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((35 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((4127 / 100 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((8 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«otherDefinedGroup», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := some ((100 : Rat)), «observationYear» := some ((2025 : Rat)), «womenBoardShare» := some ((77 / 2 : Rat)) } : Answer),
   ({ «cutoffYear» := (2023 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((6 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2006 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((35 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((4007 / 100 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((6 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publishedResearch», «companiesObserved» := some ((1250 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((241 / 10 : Rat)) } : Answer),
   ({ «cutoffYear» := (2024 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((4 : Rat)), «courtDecisions» := false, «academicLiterature» := false, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((122 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((179 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := false, «lawsReviewed» := none, «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := none, «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((1829 / 50 : Rat)) } : Answer),
   ({ «cutoffYear» := (2024 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((7 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := some ((90 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((169 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((11 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2018 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«publicReporting», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := some ((119 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((369 / 10 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «cutoffYear» := (2016 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((4 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publishedResearch», «companiesObserved» := some ((850 : Rat)), «observationYear» := some ((2015 : Rat)), «womenBoardShare» := some ((74 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((4 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«stateControlledCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((42 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((198 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2024 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((0 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((116 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((341 / 10 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((6 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((135 : Rat)), «observationYear» := some ((2008 : Rat)), «womenBoardShare» := some ((81 / 10 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((0 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2006 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2015 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((30 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((35 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((4127 / 100 : Rat)) } : Answer),
   ({ «cutoffYear» := (2006 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((3 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [], «monitoringBody» := some (false), «implementationSources» := «ImplementationSources».«publishedResearch», «companiesObserved» := some ((112 : Rat)), «observationYear» := some ((2005 : Rat)), «womenBoardShare» := some ((31 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((5 : Rat)), «courtDecisions» := true, «academicLiterature» := true, «governanceCodes» := some (true), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2014 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«directorSelectionProcedure», «targetShare» := none, «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2020 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«listedCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := true } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publishedResearch», «companiesObserved» := some ((120 : Rat)), «observationYear» := some ((2005 : Rat)), «womenBoardShare» := some ((11 / 2 : Rat)) } : Answer),
   ({ «cutoffYear» := (2025 : Rat), «constitutionReviewed» := true, «lawsReviewed» := some ((1 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (false), «implementationSources» := «ImplementationSources».«multipleSources», «companiesObserved» := some ((2100 : Rat)), «observationYear» := some ((2024 : Rat)), «womenBoardShare» := some ((243 / 10 : Rat)) } : Answer),
   ({ «cutoffYear» := (2024 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((1 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«companiesAboveASizeThreshold», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((120 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((172 / 5 : Rat)) } : Answer),
   ({ «cutoffYear» := (2024 : Rat), «constitutionReviewed» := false, «lawsReviewed» := some ((2 : Rat)), «courtDecisions» := false, «academicLiterature» := true, «governanceCodes» := some (false), «boardMeasures» := [({ «adoptionYear» := (2007 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«stateControlledCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»), ({ «adoptionYear» := (2024 : Rat), «companyScope» := «BoardMeasuresCompanyScope».«stateControlledCompanies», «mechanism» := «BoardMeasuresMechanism».«boardCompositionTarget», «targetShare» := some ((40 : Rat)), «penaltySpecified» := false } : «BoardMeasuresItem»)], «monitoringBody» := some (true), «implementationSources» := «ImplementationSources».«publicAgencyReports», «companiesObserved» := some ((42 : Rat)), «observationYear» := some ((2023 : Rat)), «womenBoardShare» := some ((193 / 5 : Rat)) } : Answer)]

/-- What has Spain done through its laws to get more women onto company boards? -/
def tried : Organum.Spec.Tried :=
  ⟨"What has Spain done through its laws to get more women onto company boards?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R32.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R32
