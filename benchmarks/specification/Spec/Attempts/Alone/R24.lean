import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R24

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

/-- the list has a proposition in this domain. -/
def hasDomain (a : Answer) (d : PropositionsDomainFocus) : Bool :=
  a.propositions.any (fun p => p.domainFocus == d)

/-- how many different domains about managing fraud (not about how to research it) are covered. -/
def substantiveDomains (a : Answer) : Nat :=
  howMany [
    hasDomain a .detectionPrevention,
    hasDomain a .technologyBehaviour,
    hasDomain a .organisationalSystemic,
    hasDomain a .preventionLearning
  ]

/-- some proposition tells institutions or regulators what to do. -/
def anyGuidance (a : Answer) : Bool :=
  a.propositions.any (fun p => p.includesOperationalGuidance)

/-- the evidence comes from another sector than banking and financial services. -/
def wrongSector (a : Answer) : Bool :=
  (a.sectorFocus == .healthcare) || (a.sectorFocus == .eCommerce) || (a.sectorFocus == .other)

/-- cross-industry evidence, and nothing else ties it to banks or their regulators. -/
def driftsFromFinance (a : Answer) : Bool :=
  (a.sectorFocus == .crossIndustry) && (a.primaryAudience == .academicResearchers)
    && (!a.addressesRegulation)

/-- a handful of papers cannot carry a unified framework based on existing research. -/
def tooFewArticles (a : Answer) : Bool :=
  decide (a.includedArticlesCount < 12)

/-- the search found next to nothing, or no database was searched at all. -/
def noRealSearch (a : Answer) : Bool :=
  (!(ifStated a.initialRecordsCount (fun n => decide (n ≥ 30))))
    || (!(ifStated a.databaseCount (fun n => decide (n ≥ 1))))

/-- more articles included than were ever found: the counts contradict each other. -/
def impossibleCounts (a : Answer) : Bool :=
  !(ifStated a.initialRecordsCount (fun n => decide (a.includedArticlesCount ≤ n)))

/-- the literature stops before modern digital payments and current detection methods. -/
def outdated (a : Answer) : Bool :=
  !(ifStated a.endYear (fun y => decide (y ≥ 2017)))

/-- the period lies in the future or runs backwards. -/
def impossiblePeriod (a : Answer) : Bool :=
  (!(ifStated a.endYear (fun y => decide (y ≤ 2027))))
    || (!(ifStated a.startYear (fun y => decide (y ≤ 2027))))
    || (stated a.startYear (fun s => stated a.endYear (fun e => decide (s > e))))

/-- all studies come from one single year: that is not "existing research". -/
def singleYear (a : Answer) : Bool :=
  stated a.startYear (fun s => stated a.endYear (fun e => decide (e - s < 1)))

/-- only two years of literature, unless the sample is large and very recent. -/
def windowTooShort (a : Answer) : Bool :=
  (stated a.startYear (fun s => stated a.endYear (fun e => decide (e - s < 2))))
    && (!((decide (a.includedArticlesCount ≥ 40))
          && (stated a.endYear (fun e => decide (e ≥ 2023)))))

/-- no propositions or a single one: the framework has no visible content that unifies anything. -/
def noFramework (a : Answer) : Bool :=
  decide (a.propositions.length < 2)

/-- fewer than two different domains of managing fraud: only one piece of the lifecycle,
    or only advice on how to do research. -/
def onlyOnePart (a : Answer) : Bool :=
  decide (substantiveDomains a < 2)

/-- for academics only, no guidance, no regulation and a thin set of propositions:
    nothing is left of "managing". -/
def nothingToManageWith (a : Answer) : Bool :=
  (a.primaryAudience == .academicResearchers) && (!a.addressesRegulation)
    && (!(anyGuidance a)) && (decide (substantiveDomains a < 3))

/-- the person cannot tell what the review rests on. -/
def basisUnknown (a : Answer) : Bool :=
  decide (howMany [
    missing a.initialRecordsCount,
    missing a.startYear,
    missing a.endYear,
    missing a.databaseCount
  ] ≥ 4)

/-- weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- a small sample
    (decide (a.includedArticlesCount < 20), 2),
    -- the literature stops some years ago
    (!(ifStated a.endYear (fun y => decide (y ≥ 2020))), 1),
    -- only the bare minimum of domains
    (decide (substantiveDomains a < 3), 1),
    -- evidence not specific to finance
    ((a.sectorFocus == .crossIndustry), 2),
    -- neither concrete actions nor regulation
    ((!(anyGuidance a)) && (!a.addressesRegulation), 1),
    -- practically nothing was screened out
    (stated a.initialRecordsCount
      (fun n => decide (a.includedArticlesCount > (9/10 : Rat) * n)), 2)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(wrongSector a))
    && (!(driftsFromFinance a))
    && (!(tooFewArticles a))
    && (!(noRealSearch a))
    && (!(impossibleCounts a))
    && (!(outdated a))
    && (!(impossiblePeriod a))
    && (!(singleYear a))
    && (!(windowTooShort a))
    && (!(noFramework a))
    && (!(onlyOnePart a))
    && (!(nothingToManageWith a))
    && (!(basisUnknown a))
    && (!(tooManyWeaknesses a))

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
  ⟨"Can you propose a unified framework for managing cyber fraud across its lifecycle in banking and financial services, based on existing research?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R24.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R24
