import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R32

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

/-- Rule 1: the review runs up to 2024 or later. -/
def reviewIsCurrent (a : Answer) : Bool :=
  decide (2024 ≤ a.cutoffYear)

/-- The measure reaches mainstream companies: listed, above a size threshold, or all. -/
def reachesMainstreamCompanies (m : BoardMeasuresItem) : Bool :=
  m.companyScope == BoardMeasuresCompanyScope.listedCompanies
    || m.companyScope == BoardMeasuresCompanyScope.companiesAboveASizeThreshold
    || m.companyScope == BoardMeasuresCompanyScope.allCompanies

/-- The measure is the 2024 board quota for mainstream companies,
with a stated share from 20 to 50 percent inclusive. -/
def isParityQuota2024 (m : BoardMeasuresItem) : Bool :=
  decide (m.adoptionYear = 2024)
    && m.mechanism == BoardMeasuresMechanism.boardCompositionTarget
    && reachesMainstreamCompanies m
    && knownAnd m.targetShare (fun s => within 20 50 s)

/-- Rule 2: at least one measure is the 2024 quota, meeting all its conditions at once. -/
def hasParityQuota2024 (a : Answer) : Bool :=
  (a.boardMeasures.any fun m => isParityQuota2024 m)

/-- Rule 3: at least one measure was adopted in 2007, whatever its other facts are. -/
def hasStartingPoint2007 (a : Answer) : Bool :=
  (a.boardMeasures.any fun m => decide (m.adoptionYear = 2007))

/-- Rule 4: the number of laws examined, if given, is 1 or greater. -/
def lawsWereExamined (a : Answer) : Bool :=
  missingOr a.lawsReviewed (fun n => decide (1 ≤ n))

/-- Rule 5: the year of the practice figures, if given, is 2015 or later. -/
def figuresAreRecent (a : Answer) : Bool :=
  missingOr a.observationYear (fun y => decide (2015 ≤ y))

/-- Rule 6: the number of companies behind the figures, if given, is 20 or greater. -/
def figuresCoverEnoughCompanies (a : Answer) : Bool :=
  missingOr a.companiesObserved (fun n => decide (20 ≤ n))

/-- An answer is accepted if it meets all six rules. -/
def accepts (a : Answer) : Bool :=
  reviewIsCurrent a
    && hasParityQuota2024 a
    && hasStartingPoint2007 a
    && lawsWereExamined a
    && figuresAreRecent a
    && figuresCoverEnoughCompanies a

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
  ⟨"What has Spain done through its laws to get more women onto company boards?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R32.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R32
