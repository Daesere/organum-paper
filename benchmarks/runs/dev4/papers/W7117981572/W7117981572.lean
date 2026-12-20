import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7117981572_intake : Intake :=
  { source := "sha256:d0f80cf4325b16614a1888d895761b66d9e32a92b794f2d26931c375702dbe78", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0", submitter := "organum-reader" }

/-- where a reported value stands in a paper, which numbered references of that
    paper it is attributed to (empty if none is attached), and how it was obtained. -/
structure StatedSource where
  place    : String
  cited    : List Nat
  obtained : String

/-- kinds of energy storage, by the form in which energy is held. -/
inductive StorageKind where
  | electrochemicalBattery
  | thermalStorage
  deriving DecidableEq, Repr

/-- rechargeable battery technologies. Finer than `StorageKind`, which has one
    word for all of them. `sodiumSulfur` is the technology written NaS. -/
inductive BatteryTech where
  | leadAcid
  | nickelCadmium
  | sodiumSulfur
  | lithiumIon
  | vanadiumRedox
  | zincBromine
  deriving DecidableEq, Repr

/-- how far a technology has come towards established commercial use. -/
inductive MarketStage where
  | demonstration
  | earlyCommercial
  | commercial
  | mature
  deriving DecidableEq, Repr

/-- the stages at which a technology is in full commercial use: `commercial` and
    `mature`, but neither `earlyCommercial` nor `demonstration`. -/
def MarketStage.established : MarketStage → Bool
  | .demonstration   => false
  | .earlyCommercial => false
  | .commercial      => true
  | .mature          => true

/-- the unit in which a duration is named when no number is given with it. -/
inductive DurationUnit where
  | millisecond
  | second
  | minute
  | hour
  | day
  | week
  | month
  | season
  deriving DecidableEq, Repr

/-- position of a duration unit in the order from shortest to longest. -/
def DurationUnit.rank : DurationUnit → Nat
  | .millisecond => 0
  | .second      => 1
  | .minute      => 2
  | .hour        => 3
  | .day         => 4
  | .week        => 5
  | .month       => 6
  | .season      => 7

/-- a range of durations named only by its two end units, such as minutes to days. -/
structure DurationSpan where
  shortest : DurationUnit
  longest  : DurationUnit
  deriving DecidableEq, Repr

/-- the first span contains the whole of the second. -/
def DurationSpan.covers (a b : DurationSpan) : Bool :=
  decide (a.shortest.rank ≤ b.shortest.rank) && decide (b.longest.rank ≤ a.longest.rank)

/-- the named time horizons of storage or flexibility. The span each one means is
    given by a source (see `FlexibilityBand`), not by this word. -/
inductive TimeHorizon where
  | veryShortTerm
  | shortTerm
  | mediumTerm
  | longTerm
  deriving DecidableEq, Repr

/-- what a source means by a time horizon of flexibility: its span and the
    services it supports. -/
structure FlexibilityBand where
  horizon  : TimeHorizon
  span     : DurationSpan
  supports : List String
  source   : StatedSource

/-- one parameter compared across battery technologies, one entry per technology. -/
structure BatteryComparison (α : Type) where
  parameter   : String
  application : String
  entries     : List (BatteryTech × α)
  selection   : String
  source      : StatedSource

/-- the part of a group a statement speaks of, when given in words only. -/
inductive StatedShare where
  | all
  | most
  | some
  | unspecified
  deriving DecidableEq, Repr

/-- a statement that a share of a group, given in words, has a property. Unlike
    `BatteryComparison`, it does not say which members have it. -/
structure ShareStatement (α : Type) where
  group    : String
  share    : StatedShare
  property : α
  reason   : String
  source   : StatedSource

/-- a market stage together with how long it has been held, in the source's words. -/
structure HeldStage where
  stage   : MarketStage
  heldFor : String

/-- aspects of a technology that can weigh against it. -/
inductive BurdenAspect where
  | cost
  | environmentalImpact
  | technicalPerformance
  deriving DecidableEq, Repr

/-- an aspect reported as a barrier to the deployment of a battery technology;
    `isMain` says whether it is reported as the main one. -/
structure DeploymentBarrier where
  technology : BatteryTech
  aspect     : BurdenAspect
  isMain     : Bool
  detail     : String
  source     : StatedSource

/-- how many times more cost-effective one kind of storage is reported to be than
    another. A ratio of cost-effectiveness, not a ratio of prices. -/
structure CostEffectivenessRatio where
  favoured     : StorageKind
  comparedWith : StorageKind
  qualifier    : String
  factor       : Nat
  approximate  : Bool
  conditions   : String
  source       : StatedSource

/-- the number written out in words as one hundred. -/
def oneHundredInWords : Nat := 100

/-- a verdict in words on whether an impact may be left out of account. -/
inductive ImpactVerdict where
  | cannotBeNeglected
  | negligible
  deriving DecidableEq, Repr

/-- a verdict on the environmental impact of a kind of storage in an application. -/
structure ImpactAssessment where
  subject     : StorageKind
  application : String
  verdict     : ImpactVerdict
  source      : StatedSource

/-- the main environmental issues reported for a kind of storage. Unlike
    `ImpactAssessment`, it names the issues and gives no verdict on their weight. -/
structure ImpactIssues where
  subject     : StorageKind
  application : String
  mainIssues  : List String
  source      : StatedSource

/-- maturity of six battery technologies, as tabulated in the review. -/
def R2c4c1cf35fcbac86 : Record (BatteryComparison MarketStage) :=
  { value :=
      { parameter := "maturity"
        application := "stationary applications"
        entries :=
          [ (.leadAcid, .mature),
            (.nickelCadmium, .commercial),
            (.sodiumSulfur, .commercial),
            (.lithiumIon, .commercial),
            (.vanadiumRedox, .earlyCommercial),
            (.zincBromine, .demonstration) ]
        selection := "how the technologies were chosen is not stated"
        source :=
          { place := "table comparing the main parameters of electrochemical batteries"
            cited := [56, 60]
            obtained := "compiled by the review from the cited works" } }
    intake := W7117981572_intake }

/-- most available battery options have long been commercial. -/
def R916454dc5978bae9 : Record (ShareStatement HeldStage) :=
  { value :=
      { group := "available options of rechargeable electrochemical batteries"
        share := .most
        property := { stage := .commercial, heldFor := "several decades" }
        reason := "none given"
        source :=
          { place := "text of the section on electric batteries"
            cited := [51]
            obtained := "stated by the review, with a citation at the end of the sentence" } }
    intake := W7117981572_intake }

/-- suitable storage duration of six battery technologies, as tabulated in the review. -/
def Ref76754794994a4e : Record (BatteryComparison DurationSpan) :=
  { value :=
      { parameter := "suitable storage duration"
        application := "stationary applications"
        entries :=
          [ (.leadAcid, { shortest := .minute, longest := .day }),
            (.nickelCadmium, { shortest := .minute, longest := .day }),
            (.sodiumSulfur, { shortest := .second, longest := .hour }),
            (.lithiumIon, { shortest := .minute, longest := .day }),
            (.vanadiumRedox, { shortest := .hour, longest := .month }),
            (.zincBromine, { shortest := .hour, longest := .month }) ]
        selection := "how the technologies were chosen is not stated"
        source :=
          { place := "table comparing the main parameters of electrochemical batteries"
            cited := [56, 60]
            obtained := "compiled by the review from the cited works" } }
    intake := W7117981572_intake }

/-- what the review means by short-term flexibility. -/
def R5c982edd9a4d862e : Record FlexibilityBand :=
  { value :=
      { horizon := .shortTerm
        span := { shortest := .minute, longest := .hour }
        supports := ["ramping", "intra-day balancing"]
        source :=
          { place := "text of the section on system flexibility"
            cited := [43]
            obtained := "classification taken from the cited work" } }
    intake := W7117981572_intake }

/-- most electrochemical batteries are viable for short-term storage. -/
def R0480fda06a7b96a1 : Record (ShareStatement TimeHorizon) :=
  { value :=
      { group := "electrochemical batteries"
        share := .most
        property := .shortTerm
        reason := "their self-discharge losses are described as consistent"
        source :=
          { place := "text of the section on electric batteries"
            cited := [61]
            obtained := "stated by the review from the cited work" } }
    intake := W7117981572_intake }

/-- cost is the main barrier to the deployment of lithium-ion batteries. -/
def R0a64ced9e3fe9d8f : Record DeploymentBarrier :=
  { value :=
      { technology := .lithiumIon
        aspect := .cost
        isMain := true
        detail := "costs are described as still too high; no amount is given with the statement"
        source :=
          { place := "text of the section on electric batteries"
            cited := []
            obtained := "stated by the review, no citation attached to the sentence" } }
    intake := W7117981572_intake }

/-- cost-effectiveness of thermal storage relative to traditional batteries. -/
def R9230be0cd9e5b6d7 : Record CostEffectivenessRatio :=
  { value :=
      { favoured := .thermalStorage
        comparedWith := .electrochemicalBattery
        qualifier := "the batteries compared are described as traditional"
        factor := oneHundredInWords
        approximate := true
        conditions := "holds under certain conditions, which the review does not specify"
        source :=
          { place := "text of the section on Power-to-Heat"
            cited := [6]
            obtained := "finding of the cited comparison of energy storage solutions" } }
    intake := W7117981572_intake }

/-- the review's verdict on the environmental impact of stationary batteries. -/
def R83bf0d518b52db74 : Record ImpactAssessment :=
  { value :=
      { subject := .electrochemicalBattery
        application := "stationary"
        verdict := .cannotBeNeglected
        source :=
          { place := "text of the section on electric batteries"
            cited := []
            obtained := "stated by the review, introducing a cited review of life cycle assessments" } }
    intake := W7117981572_intake }

/-- the main environmental issues of batteries found by a cited review. -/
def R229cfdcd9eb8e501 : Record ImpactIssues :=
  { value :=
      { subject := .electrochemicalBattery
        application := "stationary applications"
        mainIssues :=
          [ "replacement of the batteries due to their short lifetime",
            "disposal of chemicals" ]
        source :=
          { place := "text of the section on electric batteries"
            cited := [69]
            obtained := "cited review of several life cycle assessment studies on energy storage systems" } }
    intake := W7117981572_intake }

/-- more than half of the members of a list satisfy a test. -/
def MostOf {α : Type} (p : α → Bool) (l : List α) : Prop :=
  l.length < 2 * (l.filter p).length

/-- a class of batteries is technically mature, as a statement about the class and
    not about every member: most technologies compared are in full commercial use,
    and most available options are stated to have reached that stage. -/
def TechnicallyMature (table : BatteryComparison MarketStage)
    (text : ShareStatement HeldStage) : Prop :=
  MostOf (fun e => e.2.established) table.entries ∧
    text.share = .most ∧ text.property.stage.established = true

/-- a class of batteries is suited to a flexibility band: for most technologies
    compared, the suitable storage duration covers the whole band, and most of the
    class is stated to be viable at that horizon. -/
def SuitedToBand (table : BatteryComparison DurationSpan) (band : FlexibilityBand)
    (text : ShareStatement TimeHorizon) : Prop :=
  MostOf (fun e => e.2.covers band.span) table.entries ∧
    text.share = .most ∧ text.property = band.horizon

/-- battery costs are significant in the sense the source gives: cost is the main
    barrier to deployment of a battery technology, and batteries are less
    cost-effective than the storage they are compared with. -/
def BatteryCostsSignificant (barrier : DeploymentBarrier)
    (ratio : CostEffectivenessRatio) : Prop :=
  barrier.aspect = .cost ∧ barrier.isMain = true ∧
    ratio.comparedWith = .electrochemicalBattery ∧ 1 < ratio.factor

/-- battery environmental impacts are significant in the sense the source gives:
    they cannot be neglected, and main environmental issues are reported. -/
def BatteryImpactsSignificant (assessment : ImpactAssessment)
    (issues : ImpactIssues) : Prop :=
  assessment.subject = .electrochemicalBattery ∧
    assessment.verdict = .cannotBeNeglected ∧
    issues.subject = .electrochemicalBattery ∧ 0 < issues.mainIssues.length

/-- Electrochemical batteries are technically mature and well suited for short-term
    balancing, but costs and environmental impacts are significant. -/
theorem W7117981572_claim :
    TechnicallyMature R2c4c1cf35fcbac86.value R916454dc5978bae9.value ∧
    SuitedToBand Ref76754794994a4e.value R5c982edd9a4d862e.value R0480fda06a7b96a1.value ∧
    BatteryCostsSignificant R0a64ced9e3fe9d8f.value R9230be0cd9e5b6d7.value ∧
    BatteryImpactsSignificant R83bf0d518b52db74.value R229cfdcd9eb8e501.value := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold TechnicallyMature MostOf
    decide +kernel
  · unfold SuitedToBand MostOf
    decide +kernel
  · unfold BatteryCostsSignificant
    decide +kernel
  · unfold BatteryImpactsSignificant
    decide +kernel

end Organum
