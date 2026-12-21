import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7225145950_intake : Intake :=
  { source := "sha256:4db485aa9a7a185b52fd2b6898290e390123ffac7cd4316ad49cb57d77f5a66c", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4787d4f2795f", submitter := "organum-reader" }

/-- How a qualitative case-study finding was reached. It differs from an
    instrument or survey protocol: no measurement is made, and the finding is
    the analyst's reading of documents or of cited work. -/
inductive QualitativeCaseMethod where
  /-- the reporting paper's own qualitative multi-case comparison, built only on
      secondary data (corporate information, policy documents and media reports),
      with no interviews or visitor surveys. -/
  | multiCaseSecondaryData
  /-- taken from other work that the reporting paper cites, described in words. -/
  | citedWork (what : String)
  deriving DecidableEq, Repr

/-- A finding reported by a qualitative study: what it is about, the finding
    itself (a categorical or textual value, not a measured quantity with a unit),
    how it was reached, and the conditions (scope) it is stated for. -/
structure QualitativeCaseFinding (α : Type) where
  /-- what the finding is about. -/
  subject : String
  /-- the finding as the paper states it. -/
  finding : α
  /-- how it was reached. -/
  method  : QualitativeCaseMethod
  /-- the setting the finding is stated for. -/
  scope   : String

/-- A force named as contributing to the development of factory (industrial)
    tourism. -/
inductive FactoryTourismDriver where
  /-- change in what consumers want from visits (engagement, learning, sharing). -/
  | consumerDemandChange
  /-- support from public institutions: standards, plans, designations. -/
  | institutionalSupport
  /-- firms' own strategic decisions on whether and how to open factories. -/
  | corporateStrategy
  deriving DecidableEq, Repr

/-- An observation the paper gives for one driver of factory tourism. -/
structure FactoryTourismDriverObservation where
  /-- the driver the observation is about. -/
  driver      : FactoryTourismDriver
  /-- what was observed, in words. -/
  observation : String

/-- A policy document mentioned by name, with its year of release when the
    passage gives one. -/
structure PolicyDocumentMention where
  /-- the document's title as named. -/
  title      : String
  /-- year of release, when stated in the passage. -/
  issuedYear : Option Nat

/-- Designations of demonstration bases made over a period. The number of
    batches is left unknown when the paper does not give it. -/
structure DemonstrationBaseDesignationPeriod where
  /-- what kind of base was designated and where. -/
  scope       : String
  /-- number of designation batches, if stated. -/
  batches     : Option Nat
  /-- first year of the period. -/
  periodStart : Nat
  /-- last year of the period. -/
  periodEnd   : Nat

/-- A case of a working intelligent factory that is open to visitors. -/
inductive IntelligentFactoryCase where
  /-- Xiaomi's automobile factory (Beijing). -/
  | xiaomiAutoFactory
  /-- Haier's Intelligent Manufacturing Experience Space. -/
  | haierIntelligentManufacturingExperienceSpace
  /-- BY-HEALTH's Transparent Factory. -/
  | byHealthTransparentFactory
  deriving DecidableEq, Repr

/-- An operational mode of opening a working factory to tourists. -/
inductive FactoryTourismMode where
  /-- publicity-amplification: visits used to attract attention. -/
  | publicityAmplification
  /-- ecosystem-embedded: visits incorporated into a larger corporate ecosystem narrative. -/
  | ecosystemEmbedded
  /-- transparency-and-trust: visits used to build trust through transparent production. -/
  | transparencyAndTrust
  deriving DecidableEq, Repr

/-- A kind of limitation or contradiction faced by tourism in working factories. -/
inductive FactoryTourismLimitation where
  /-- visitor demand exceeds the factory's reception capacity. -/
  | demandExceedsReceptionCapacity
  /-- the display narrative is too abstract for ordinary visitors. -/
  | narrativeTooAbstractForVisitors
  /-- visitors' expectations of transparency keep rising, raising costs. -/
  | risingTransparencyExpectations
  /-- openness to visitors conflicts with keeping processes confidential. -/
  | opennessVersusConfidentiality
  /-- the logic of production order conflicts with the logic of tourism services. -/
  | productionVersusTourismLogic
  deriving DecidableEq, Repr

/-- One case's operational mode, as the paper profiles it: mode, case, the
    logic of its openness and its main limitation. -/
structure FactoryTourismModeProfile where
  /-- the mode. -/
  mode                 : FactoryTourismMode
  /-- the case it is drawn from. -/
  factoryCase          : IntelligentFactoryCase
  /-- the logic of openness, in words. -/
  logicOfOpenness      : String
  /-- the main limitation, as a kind. -/
  mainLimitation       : FactoryTourismLimitation
  /-- the main limitation, in words. -/
  mainLimitationDetail : String

/-- Whether visitor demand exceeds reception capacity. -/
inductive DemandCapacityRelation where
  /-- demand is greater than capacity. -/
  | demandExceedsCapacity
  /-- demand is within capacity. -/
  | demandWithinCapacity
  deriving DecidableEq, Repr

/-- A finding on visitor demand against capacity, with the condition under
    which it holds and what becomes the bottleneck. -/
structure DemandCapacityFinding where
  /-- the condition under which the relation holds. -/
  condition  : String
  /-- the relation of demand to capacity. -/
  relation   : DemandCapacityRelation
  /-- what becomes the bottleneck. -/
  bottleneck : String

/-- A finding on how far production is disclosed to visitors. -/
structure DisclosureFinding where
  /-- whether factories are fully open and transparent. -/
  fullyOpen                       : Bool
  /-- whether more advanced technology usually means more secrecy. -/
  secrecyUsuallyRisesWithTechnology : Bool
  /-- what is kept guarded. -/
  guarded                         : List String
  /-- who decides what is disclosed. -/
  disclosureDecidedBy             : String

/-- A priority that an operating logic places first or stresses. -/
inductive OperationalPriority where
  /-- production efficiency. -/
  | efficiency
  /-- discipline. -/
  | discipline
  /-- risk control. -/
  | riskControl
  /-- accessibility for visitors. -/
  | accessibility
  /-- quality of the visitor experience. -/
  | experienceQuality
  deriving DecidableEq, Repr

/-- A finding on two operating logics sharing one space: the priorities of each,
    whether coexistence needs additional effort, and the measures named. -/
structure LogicCoexistenceFinding where
  /-- the first logic. -/
  firstLogic                       : String
  /-- its priorities. -/
  firstPriorities                  : List OperationalPriority
  /-- the second logic. -/
  secondLogic                      : String
  /-- its priorities. -/
  secondPriorities                 : List OperationalPriority
  /-- whether having both in one space needs additional effort. -/
  coexistenceNeedsAdditionalEffort : Bool
  /-- measures named for coexistence. -/
  requiredMeasures                 : List String

/-- The forces the paper finds contributing to intelligent factory tourism in China. -/
def Ra8ddbf0582d44218 : Record (QualitativeCaseFinding (List FactoryTourismDriver)) :=
  { value :=
      { subject := "forces contributing to the development of intelligent factory industrial tourism in China",
        finding := [.consumerDemandChange, .institutionalSupport, .corporateStrategy],
        method := .multiCaseSecondaryData,
        scope := "intelligent factory industrial tourism in China, from the Xiaomi, Haier and BY-HEALTH cases" },
    intake := W7225145950_intake }

/-- Consumer demand: visitors want engagement, learning and sharing, taken from cited work. -/
def R12bc00d7983d3b0a : Record (QualitativeCaseFinding FactoryTourismDriverObservation) :=
  { value :=
      { subject := "what visitors today want from visits",
        finding :=
          { driver := .consumerDemandChange,
            observation := "visitors are not contented with mere sightseeing; they want to be engaged, learn something and share their experiences" },
        method := .citedWork "work on factory tourism, the experience economy and tourist behaviour cited by the paper",
        scope := "visitors today" },
    intake := W7225145950_intake }

/-- Institutional support: policy measures have played a driving role. -/
def R67a7288441cfcbd3 : Record (QualitativeCaseFinding FactoryTourismDriverObservation) :=
  { value :=
      { subject := "role of policy measures in intelligent factory tourism in China",
        finding :=
          { driver := .institutionalSupport,
            observation := "policy measures have played a driving role" },
        method := .multiCaseSecondaryData,
        scope := "intelligent factory industrial tourism in China" },
    intake := W7225145950_intake }

/-- Corporate strategy: enterprises make the final decision on opening, and these decisions led to different types. -/
def R6c46c657bdfac23a : Record (QualitativeCaseFinding FactoryTourismDriverObservation) :=
  { value :=
      { subject := "who decides whether factories open to visitors",
        finding :=
          { driver := .corporateStrategy,
            observation := "enterprises make the final decision on whether to open up, and these decisions have led to different types of intelligent factory tourism" },
        method := .multiCaseSecondaryData,
        scope := "intelligent factory industrial tourism in China" },
    intake := W7225145950_intake }

/-- The national industrial tourism demonstration base standard released in 2017. -/
def Rac528701c3e11f9f : Record (QualitativeCaseFinding PolicyDocumentMention) :=
  { value :=
      { subject := "release of a national standard for industrial tourism demonstration bases",
        finding :=
          { title := "National Industrial Tourism Demonstration Base Standards and Evaluation",
            issuedYear := some 2017 },
        method := .citedWork "the standard as issued by the national tourism administration, cited by the paper",
        scope := "China, national level" },
    intake := W7225145950_intake }

/-- Two policy documents the paper says embed industrial tourism in a larger policy context; release years not given in the passage. -/
def Rb22feef22ce466a0 : Record (QualitativeCaseFinding (List PolicyDocumentMention)) :=
  { value :=
      { subject := "policy documents that embed industrial tourism into a larger policy context",
        finding :=
          [ { title := "Implementation Plan for Promoting the Development of Industrial Culture (2021-2025)",
              issuedYear := none },
            { title := "Tourism Development Outline of the 14th Five-Year Plan",
              issuedYear := none } ],
        method := .citedWork "the policy documents as issued, cited by the paper",
        scope := "China, national level" },
    intake := W7225145950_intake }

/-- Several batches of national industrial tourism demonstration bases created over a stated period; the number of batches is not given. -/
def Rc269d9356b5754ff : Record (QualitativeCaseFinding DemonstrationBaseDesignationPeriod) :=
  { value :=
      { subject := "creation of national industrial tourism demonstration bases",
        finding :=
          { scope := "national industrial tourism demonstration bases throughout China",
            batches := none,
            periodStart := 2017,
            periodEnd := 2023 },
        method := .citedWork "the list of national industrial tourism demonstration bases of the Ministry of Culture and Tourism, cited by the paper",
        scope := "China, national level" },
    intake := W7225145950_intake }

/-- The Xiaomi automobile factory case: publicity-amplification mode, its logic of openness and its main limitation. -/
def R34e21717452c0a13 : Record (QualitativeCaseFinding FactoryTourismModeProfile) :=
  { value :=
      { subject := "operational mode of tourism at Xiaomi's automobile factory",
        finding :=
          { mode := .publicityAmplification,
            factoryCase := .xiaomiAutoFactory,
            logicOfOpenness := "communication effects generated through high popularity and scarcity",
            mainLimitation := .demandExceedsReceptionCapacity,
            mainLimitationDetail := "demand far exceeds reception capacity, creating persistent reservation pressure; demand is always greater than reception capacity and booking pressure is consistently high" },
        method := .multiCaseSecondaryData,
        scope := "Xiaomi's automobile factory as open to visitors" },
    intake := W7225145950_intake }

/-- The Haier case: ecosystem-embedded mode, its logic of openness and its main limitation. -/
def R67a9fdf7fcc476e1 : Record (QualitativeCaseFinding FactoryTourismModeProfile) :=
  { value :=
      { subject := "operational mode of tourism at Haier's Intelligent Manufacturing Experience Space",
        finding :=
          { mode := .ecosystemEmbedded,
            factoryCase := .haierIntelligentManufacturingExperienceSpace,
            logicOfOpenness := "extension of factory opening through a systematic narrative",
            mainLimitation := .narrativeTooAbstractForVisitors,
            mainLimitationDetail := "narrative is relatively abstract, requiring strong interpretation and experience design; the more systematic the narration, the harder for ordinary visitors to comprehend" },
        method := .multiCaseSecondaryData,
        scope := "Haier's Intelligent Manufacturing Experience Space as open to visitors" },
    intake := W7225145950_intake }

/-- The BY-HEALTH case: transparency-and-trust mode, its logic of openness and its main limitation. -/
def R9db7764e6da04057 : Record (QualitativeCaseFinding FactoryTourismModeProfile) :=
  { value :=
      { subject := "operational mode of tourism at BY-HEALTH's Transparent Factory",
        finding :=
          { mode := .transparencyAndTrust,
            factoryCase := .byHealthTransparentFactory,
            logicOfOpenness := "reduction of quality uncertainty through visible production",
            mainLimitation := .risingTransparencyExpectations,
            mainLimitationDetail := "expectations of transparency continue to rise, increasing operational and maintenance costs" },
        method := .multiCaseSecondaryData,
        scope := "BY-HEALTH's Transparent Factory as open to visitors" },
    intake := W7225145950_intake }

/-- The developmental limitations the paper finds for intelligent factory tourism. -/
def R1a61fcd328cc90ac : Record (QualitativeCaseFinding (List FactoryTourismLimitation)) :=
  { value :=
      { subject := "limitations of intelligent factory industrial tourism in its development",
        finding := [.demandExceedsReceptionCapacity, .opennessVersusConfidentiality, .productionVersusTourismLogic],
        method := .multiCaseSecondaryData,
        scope := "intelligent factory industrial tourism in China" },
    intake := W7225145950_intake }

/-- Supply-demand shortage: when a factory gets popular, reservation demand exceeds supply and reception capacity becomes a bottleneck. -/
def R810404ffd3b4da04 : Record (QualitativeCaseFinding DemandCapacityFinding) :=
  { value :=
      { subject := "visitor reservation demand against reception supply at intelligent factories",
        finding :=
          { condition := "a factory gets popular",
            relation := .demandExceedsCapacity,
            bottleneck := "reception capacity" },
        method := .multiCaseSecondaryData,
        scope := "intelligent factories initially aimed at production efficiency rather than accommodating masses of tourists" },
    intake := W7225145950_intake }

/-- Openness against confidentiality: factories are not totally open; companies decide what to disclose and what to keep secret. -/
def R72ace1a85563e4d8 : Record (QualitativeCaseFinding DisclosureFinding) :=
  { value :=
      { subject := "openness and confidentiality in intelligent factories open to visitors",
        finding :=
          { fullyOpen := false,
            secrecyUsuallyRisesWithTechnology := true,
            guarded := ["fundamental processes", "data systems", "operational workflows", "trade secrets", "intellectual property"],
            disclosureDecidedBy := "companies" },
        method := .multiCaseSecondaryData,
        scope := "intelligent factories open to visitors" },
    intake := W7225145950_intake }

/-- Production order against tourism services: different priorities, and coexistence in one space needs additional effort. -/
def Rc292f0bd9e52eeb9 : Record (QualitativeCaseFinding LogicCoexistenceFinding) :=
  { value :=
      { subject := "production order and tourism services in the same factory space",
        finding :=
          { firstLogic := "production systems",
            firstPriorities := [.efficiency, .discipline, .riskControl],
            secondLogic := "travel services",
            secondPriorities := [.accessibility, .experienceQuality],
            coexistenceNeedsAdditionalEffort := true,
            requiredMeasures := ["organized visitor routes", "guide systems", "security"] },
        method := .multiCaseSecondaryData,
        scope := "intelligent factories open to visitors" },
    intake := W7225145950_intake }

/-- Claim 1: Three key factors have an impact on the evolution of intelligent factory tourism in China, namely, the alteration of consumer demand, institutional support, and corporate strategy.
    not stated: key: the paper gives no test for which contributing forces count as key. -/
theorem W7225145950_claim_1 :
    Ra8ddbf0582d44218.value.finding =
      [FactoryTourismDriver.consumerDemandChange, FactoryTourismDriver.institutionalSupport,
       FactoryTourismDriver.corporateStrategy] ∧
    [R12bc00d7983d3b0a.value.finding.driver, R67a7288441cfcbd3.value.finding.driver,
     R6c46c657bdfac23a.value.finding.driver] = Ra8ddbf0582d44218.value.finding := by
  decide +kernel

/-- Claim 2: There are currently three models; attracting attention through visits; Incorporating visits into the ecosystem; Build trust through transparency. -/
theorem W7225145950_claim_2 :
    [R34e21717452c0a13.value.finding.mode, R67a9fdf7fcc476e1.value.finding.mode,
     R9db7764e6da04057.value.finding.mode] =
      [FactoryTourismMode.publicityAmplification, FactoryTourismMode.ecosystemEmbedded,
       FactoryTourismMode.transparencyAndTrust] := by
  decide +kernel

/-- Claim 3: Nevertheless, every model has its own contradictions. -/
theorem W7225145950_claim_3 :
    [R34e21717452c0a13.value.finding.mode, R67a9fdf7fcc476e1.value.finding.mode,
     R9db7764e6da04057.value.finding.mode] =
      [FactoryTourismMode.publicityAmplification, FactoryTourismMode.ecosystemEmbedded,
       FactoryTourismMode.transparencyAndTrust] ∧
    R34e21717452c0a13.value.finding.mainLimitation ≠ R67a9fdf7fcc476e1.value.finding.mainLimitation ∧
    R34e21717452c0a13.value.finding.mainLimitation ≠ R9db7764e6da04057.value.finding.mainLimitation ∧
    R67a9fdf7fcc476e1.value.finding.mainLimitation ≠ R9db7764e6da04057.value.finding.mainLimitation := by
  decide +kernel

/-- Claim 4: The demand of visitors may be high than the production capacity and hence it is hard to balance between openness and confidentiality
    not stated: hence: the paper lists the supply-demand shortage and the openness-confidentiality paradox as separate constraints and gives no evidence that one causes the other. -/
theorem W7225145950_claim_4 :
    FactoryTourismLimitation.demandExceedsReceptionCapacity ∈ R1a61fcd328cc90ac.value.finding ∧
    R810404ffd3b4da04.value.finding.relation = DemandCapacityRelation.demandExceedsCapacity ∧
    FactoryTourismLimitation.opennessVersusConfidentiality ∈ R1a61fcd328cc90ac.value.finding ∧
    R72ace1a85563e4d8.value.finding.fullyOpen = false := by
  decide +kernel

/-- Claim 5: production order and tourism services are not necessarily coordinated. -/
theorem W7225145950_claim_5 :
    FactoryTourismLimitation.productionVersusTourismLogic ∈ R1a61fcd328cc90ac.value.finding ∧
    (Rc292f0bd9e52eeb9.value.finding.firstPriorities.all
      (fun p => !(Rc292f0bd9e52eeb9.value.finding.secondPriorities.contains p))) = true ∧
    Rc292f0bd9e52eeb9.value.finding.coexistenceNeedsAdditionalEffort = true := by
  decide +kernel

end Organum
