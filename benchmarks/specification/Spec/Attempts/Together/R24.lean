import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R24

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


/-- Systematic review protocol used to conduct the literature search and screening -/
inductive «ReviewProtocol» where
  /-- SPAR-4-SLR -/
  | «spar4Slr»
  /-- PRISMA -/
  | «prisma»
  /-- Cochrane -/
  | «cochrane»
  /-- narrative review -/
  | «narrativeReview»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Analytical framework used to classify and synthesize the included studies -/
inductive «AnalyticalFramework» where
  /-- TCCM -/
  | «tccm»
  /-- ADO -/
  | «ado»
  /-- CMO -/
  | «cmo»
  /-- grounded theory -/
  | «groundedTheory»
  /-- thematic analysis -/
  | «thematicAnalysis»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Primary industry sector covered by the included studies -/
inductive «SectorFocus» where
  /-- banking and financial services -/
  | «bankingAndFinancialServices»
  /-- e-commerce -/
  | «eCommerce»
  /-- healthcare -/
  | «healthcare»
  /-- cross-industry -/
  | «crossIndustry»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- Primary alignment or governance domain addressed by the proposition -/
inductive «PropositionsDomainFocus» where
  /-- detection-prevention -/
  | «detectionPrevention»
  /-- technology-behaviour -/
  | «technologyBehaviour»
  /-- organisational-systemic -/
  | «organisationalSystemic»
  /-- prevention-learning -/
  | «preventionLearning»
  /-- methodological -/
  | «methodological»
  /-- contextual -/
  | «contextual»
  deriving DecidableEq, Repr

/-- one of: Research propositions derived for the proposed governance framework -/
structure «PropositionsItem» where
  /-- Primary alignment or governance domain addressed by the proposition -/
  «domainFocus» : «PropositionsDomainFocus»
  /-- Whether the proposition specifies concrete actions for institutions or regulators -/
  «includesOperationalGuidance» : Bool
  /-- Whether the proposition is framed for future empirical testing -/
  «targetsEmpiricalTesting» : Bool
  deriving DecidableEq, Repr

/-- Primary stakeholder group addressed by the framework's practical implications -/
inductive «PrimaryAudience» where
  /-- financial institutions -/
  | «financialInstitutions»
  /-- regulators and policymakers -/
  | «regulatorsAndPolicymakers»
  /-- academic researchers -/
  | «academicResearchers»
  /-- mixed stakeholders -/
  | «mixedStakeholders»
  deriving DecidableEq, Repr

/-- A completed systematic literature review and conceptual governance framework for cyber fraud in banking and financial services, including its screening counts, analytical findings, and research propositions. -/
structure Answer where
  /-- Systematic review protocol used to conduct the literature search and screening -/
  «reviewProtocol» : «ReviewProtocol»
  /-- Analytical framework used to classify and synthesize the included studies -/
  «analyticalFramework» : «AnalyticalFramework»
  /-- Total number of initial records retrieved before screening (count) -/
  «initialRecordsCount» : Option (Rat)
  /-- Number of articles included in the final synthesis (count) -/
  «includedArticlesCount» : Rat
  /-- Earliest publication year of the included articles (calendar year) -/
  «startYear» : Option (Rat)
  /-- Latest publication year of the included articles (calendar year) -/
  «endYear» : Option (Rat)
  /-- Whether the final review sample includes only peer-reviewed journal articles -/
  «peerReviewedOnly» : Bool
  /-- Number of academic databases searched to assemble the initial pool (count) -/
  «databaseCount» : Option (Rat)
  /-- Primary industry sector covered by the included studies -/
  «sectorFocus» : «SectorFocus»
  /-- Number of recurring forms of fragmentation identified across the reviewed literature (count) -/
  «fragmentationFormsCount» : Option (Rat)
  /-- Research propositions derived for the proposed governance framework -/
  «propositions» : List «PropositionsItem»
  /-- Primary stakeholder group addressed by the framework's practical implications -/
  «primaryAudience» : «PrimaryAudience»
  /-- Whether the proposed framework explicitly addresses regulatory and policy actors -/
  «addressesRegulation» : Bool
  /-- Whether the answer includes a structured agenda for future empirical research -/
  «providesFutureAgenda» : Bool
  deriving DecidableEq, Repr

/-- Rule 1: expects the sector to be banking and financial services. -/
def sectorIsBanking (a : Answer) : Bool :=
  a.sectorFocus == SectorFocus.bankingAndFinancialServices

/-- Helper: some proposition has the domain `d`. -/
def hasDomain (a : Answer) (d : PropositionsDomainFocus) : Bool :=
  a.propositions.any (fun (p : PropositionsItem) => p.domainFocus == d)

/-- Rule 2: expects at least two different domains out of the four that count.
Methodological and contextual propositions are allowed but not counted. -/
def coversSeveralDomains (a : Answer) : Bool :=
  decide (2 ≤ howMany [
    hasDomain a PropositionsDomainFocus.detectionPrevention,
    hasDomain a PropositionsDomainFocus.technologyBehaviour,
    hasDomain a PropositionsDomainFocus.organisationalSystemic,
    hasDomain a PropositionsDomainFocus.preventionLearning])

/-- Rule 3: expects at least one proposition that links lifecycle stages. -/
def linksLifecycleStages (a : Answer) : Bool :=
  hasDomain a PropositionsDomainFocus.detectionPrevention ||
  hasDomain a PropositionsDomainFocus.preventionLearning

/-- Rule 4: expects at least one proposition with operational guidance. -/
def givesGuidance (a : Answer) : Bool :=
  a.propositions.any (fun (p : PropositionsItem) => p.includesOperationalGuidance)

/-- Rule 5: expects 10 to 1000 included articles, both ends accepted. -/
def researchBaseSizeOk (a : Answer) : Bool :=
  decide (10 ≤ a.includedArticlesCount) && decide (a.includedArticlesCount ≤ 1000)

/-- Rule 6: expects the initial records, if given, to be strictly more than the included articles. -/
def screeningIsReal (a : Answer) : Bool :=
  missingOr a.initialRecordsCount (fun (n : Rat) => decide (a.includedArticlesCount < n))

/-- Rule 7: expects the latest publication year, if given, to be 2020 or later. -/
def notOutdated (a : Answer) : Bool :=
  missingOr a.endYear (fun (e : Rat) => decide (2020 ≤ e))

/-- Rule 8: expects a span of at least 3 years if both years are given,
a start in 2023 or earlier if only the start is given, and nothing if the start is missing. -/
def notSnapshot (a : Answer) : Bool :=
  missingOr a.startYear (fun (s : Rat) =>
    (knownAnd a.endYear (fun (e : Rat) => decide (3 ≤ e - s))) ||
    (a.endYear.isNone && decide (s ≤ 2023)))

/-- Rule 9: expects regulation to be addressed if the audience is regulators and policymakers. -/
def regulatorsServed (a : Answer) : Bool :=
  (!(a.primaryAudience == PrimaryAudience.regulatorsAndPolicymakers)) || a.addressesRegulation

/-- Accepts an answer exactly when all nine rules are met. -/
def accepts (a : Answer) : Bool :=
  sectorIsBanking a &&
  coversSeveralDomains a &&
  linksLifecycleStages a &&
  givesGuidance a &&
  researchBaseSizeOk a &&
  screeningIsReal a &&
  notOutdated a &&
  notSnapshot a &&
  regulatorsServed a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «reviewProtocol» := «ReviewProtocol».«other», «analyticalFramework» := «AnalyticalFramework».«groundedTheory», «initialRecordsCount» := some ((431 : Rat)), «includedArticlesCount» := (48 : Rat), «startYear» := some ((2015 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((2 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := false, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((850 : Rat)), «includedArticlesCount» := (52 : Rat), «startYear» := some ((2018 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((3 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((2376 : Rat)), «includedArticlesCount» := (183 : Rat), «startYear» := some ((2000 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((6 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((6 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«methodological», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«ado», «initialRecordsCount» := some ((3189 : Rat)), «includedArticlesCount» := (214 : Rat), «startYear» := some ((2003 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := false, «databaseCount» := some ((8 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((7 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«mixedStakeholders», «addressesRegulation» := true, «providesFutureAgenda» := false } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«spar4Slr», «analyticalFramework» := «AnalyticalFramework».«tccm», «initialRecordsCount» := some ((1248 : Rat)), «includedArticlesCount» := (126 : Rat), «startYear» := some ((2005 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((4 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«mixedStakeholders», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((293 : Rat)), «includedArticlesCount» := (36 : Rat), «startYear» := some ((2018 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((2 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((2 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := false, «providesFutureAgenda» := false } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«cochrane», «analyticalFramework» := «AnalyticalFramework».«cmo», «initialRecordsCount» := some ((1500 : Rat)), «includedArticlesCount» := (73 : Rat), «startYear» := some ((2017 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((2 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«regulatorsAndPolicymakers», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«other», «analyticalFramework» := «AnalyticalFramework».«other», «initialRecordsCount» := some ((1106 : Rat)), «includedArticlesCount» := (103 : Rat), «startYear» := some ((2007 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := false, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((5 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«regulatorsAndPolicymakers», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«other», «initialRecordsCount» := some ((980 : Rat)), «includedArticlesCount» := (57 : Rat), «startYear» := some ((2013 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((3 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((4 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«regulatorsAndPolicymakers», «addressesRegulation» := true, «providesFutureAgenda» := false } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«spar4Slr», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((815 : Rat)), «includedArticlesCount» := (94 : Rat), «startYear» := some ((2010 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((3 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((4 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := true, «providesFutureAgenda» := false } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«tccm», «initialRecordsCount» := some ((347 : Rat)), «includedArticlesCount» := (39 : Rat), «startYear» := some ((1975 : Rat)), «endYear» := some ((1994 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((3 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := true, «providesFutureAgenda» := false } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((17 : Rat)), «includedArticlesCount» := (1 : Rat), «startYear» := some ((2024 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((1 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((0 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«tccm», «initialRecordsCount» := some ((1200 : Rat)), «includedArticlesCount» := (64 : Rat), «startYear» := some ((2015 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«eCommerce», «fragmentationFormsCount» := some ((4 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«mixedStakeholders», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«ado», «initialRecordsCount» := some ((2468 : Rat)), «includedArticlesCount» := (205 : Rat), «startYear» := some ((2014 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((6 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := false, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«spar4Slr», «analyticalFramework» := «AnalyticalFramework».«cmo», «initialRecordsCount» := some ((738 : Rat)), «includedArticlesCount» := (81 : Rat), «startYear» := some ((2005 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := false, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((4 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«regulatorsAndPolicymakers», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«tccm», «initialRecordsCount» := some ((760 : Rat)), «includedArticlesCount» := (44 : Rat), «startYear» := some ((2001 : Rat)), «endYear» := some ((2010 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«preventionLearning», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«mixedStakeholders», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«cmo», «initialRecordsCount» := some ((892 : Rat)), «includedArticlesCount» := (68 : Rat), «startYear» := some ((2009 : Rat)), «endYear» := some ((2024 : Rat)), «peerReviewedOnly» := false, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«contextual», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«academicResearchers», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«spar4Slr», «analyticalFramework» := «AnalyticalFramework».«tccm», «initialRecordsCount» := some ((1762 : Rat)), «includedArticlesCount» := (164 : Rat), «startYear» := some ((2010 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((4 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((5 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«methodological», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«methodological», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«methodological», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«methodological», «includesOperationalGuidance» := false, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«academicResearchers», «addressesRegulation» := false, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«prisma», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((1064 : Rat)), «includedArticlesCount» := (92 : Rat), «startYear» := some ((2013 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((5 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«financialInstitutions», «addressesRegulation» := false, «providesFutureAgenda» := true } : Answer),
   ({ «reviewProtocol» := «ReviewProtocol».«narrativeReview», «analyticalFramework» := «AnalyticalFramework».«thematicAnalysis», «initialRecordsCount» := some ((420 : Rat)), «includedArticlesCount» := (45 : Rat), «startYear» := some ((2016 : Rat)), «endYear» := some ((2025 : Rat)), «peerReviewedOnly» := true, «databaseCount» := some ((3 : Rat)), «sectorFocus» := «SectorFocus».«bankingAndFinancialServices», «fragmentationFormsCount» := some ((3 : Rat)), «propositions» := [({ «domainFocus» := «PropositionsDomainFocus».«detectionPrevention», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«technologyBehaviour», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := false } : «PropositionsItem»), ({ «domainFocus» := «PropositionsDomainFocus».«organisationalSystemic», «includesOperationalGuidance» := true, «targetsEmpiricalTesting» := true } : «PropositionsItem»)], «primaryAudience» := «PrimaryAudience».«mixedStakeholders», «addressesRegulation» := true, «providesFutureAgenda» := true } : Answer)]

/-- Can you propose a unified framework for managing cyber fraud across its lifecycle in banking and financial services, based on existing research? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you propose a unified framework for managing cyber fraud across its lifecycle in banking and financial services, based on existing research?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R24.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R24
