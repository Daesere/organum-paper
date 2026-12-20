import Organum.Core

/-!
# Electrochemical batteries in distributed energy systems

Maturity, suitable storage duration, cost and environmental impact of
electrochemical batteries, as reported by a review of sector coupling and
flexibility measures in distributed renewable energy systems.
-/

namespace Organum

/-- how this file came in. -/
def W7117981572_intake : Intake :=
  { source := "sha256:d0f80cf4325b16614a1888d895761b66d9e32a92b794f2d26931c375702dbe78", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0", submitter := "organum-reader" }

/-- where a reported value comes from, as the reporting paper says it. -/
inductive LiteratureSource where
  /-- the reporting paper's own statement, with the place it stands in. -/
  | own (place : String)
  /-- compiled by the reporting paper from several cited works, which it does
      not tell apart value by value. -/
  | compiled (place : String) (references : List String)
  /-- taken from one cited work. -/
  | cited (reference : String)

/-- types of rechargeable electrochemical battery, by chemistry. -/
inductive BatteryChemistry where
  /-- lead-acid. -/
  | leadAcid
  /-- nickel-cadmium (Ni-Cd). -/
  | nickelCadmium
  /-- sodium-sulfur (NaS). -/
  | sodiumSulfur
  /-- lithium-ion (Li-ion), all lithium-ion chemistries together. -/
  | lithiumIon
  /-- vanadium redox flow battery (VRB). -/
  | vanadiumRedox
  /-- zinc-bromine flow battery (Zn-Br). -/
  | zincBromine

/-- what a statement about batteries is about: the whole class of
    electrochemical batteries, or one type. Unlike `BatteryChemistry`, it can
    hold statements made of batteries in general. -/
inductive BatteryScope where
  /-- electrochemical batteries in general. -/
  | wholeClass
  /-- one type of battery. -/
  | one (chemistry : BatteryChemistry)

/-- the label a source gives to how far a technology has come, in words
    rather than on a numbered readiness scale. -/
inductive MarketMaturity where
  /-- labelled a demonstration technology. -/
  | demonstration
  /-- labelled early commercial. -/
  | earlyCommercial
  /-- labelled commercial. -/
  | commercial
  /-- labelled mature. -/
  | mature

/-- whether a label counts as technically mature: the labels "mature" and
    "commercial" do, the labels "early commercial" and "demonstration" do not.
    This follows the review's own usage: it calls nickel-cadmium a mature
    technology in its text, and lithium-ion technically mature in its
    conclusions, and labels both commercial in its table. -/
def MarketMaturity.isMature : MarketMaturity → Bool
  | .mature => true
  | .commercial => true
  | .earlyCommercial => false
  | .demonstration => false

/-- the time units in which storage durations and flexibility needs are
    given when only the unit, and no number, is stated. -/
inductive DurationScale where
  /-- milliseconds. -/
  | millisecond
  /-- seconds. -/
  | second
  /-- minutes. -/
  | minute
  /-- hours. -/
  | hour
  /-- days. -/
  | day
  /-- weeks. -/
  | week
  /-- months. -/
  | month
  /-- seasons. -/
  | season

/-- the position of a time unit in the order from shortest to longest. Only
    the order has a meaning, not the number. -/
def DurationScale.rank : DurationScale → Nat
  | .millisecond => 0
  | .second => 1
  | .minute => 2
  | .hour => 3
  | .day => 4
  | .week => 5
  | .month => 6
  | .season => 7

/-- a range of durations given by the time units at its two ends, such as
    "minutes to hours". -/
structure DurationRange where
  /-- the unit at the short end. -/
  shortest : DurationScale
  /-- the unit at the long end. -/
  longest : DurationScale

/-- whether the first range contains the whole of the second one, compared by
    the time units at their ends. -/
def DurationRange.covers (a b : DurationRange) : Bool :=
  decide (a.shortest.rank ≤ b.shortest.rank) && decide (b.longest.rank ≤ a.longest.rank)

/-- one property of one technology, as a source reports it. -/
structure TechnologyProperty (τ α : Type) where
  /-- the technology the value is about. -/
  technology : τ
  /-- the property, in the source's terms. -/
  property : String
  /-- the value as reported. -/
  reading : α
  /-- the application the value is given for. -/
  application : String
  /-- how the value was determined; `none` when the source does not say. -/
  method : Option String
  /-- where the value comes from. -/
  source : LiteratureSource

/-- a class of power or energy system flexibility set apart by its time
    scale, with the services it supports. -/
structure FlexibilityBand where
  /-- the name of the class. -/
  name : String
  /-- the time scale that defines it. -/
  timescale : DurationRange
  /-- the services it is said to support. -/
  supports : List String
  /-- where the definition comes from. -/
  source : LiteratureSource

/-- the aspects of a technology that an appraisal can be about. -/
inductive TechnologyAspect where
  /-- what it costs. -/
  | cost
  /-- its impact on the environment. -/
  | environmentalImpact

/-- a source's verdict, in words, on how large something is. It is not a
    measured size and implies no numeric threshold. -/
inductive MagnitudeVerdict where
  /-- judged small enough to neglect. -/
  | negligible
  /-- judged not to be negligible. -/
  | notNegligible
  /-- judged too high. -/
  | tooHigh

/-- whether a verdict calls something significant in the plain, not the
    statistical, sense: it is judged too high, or judged not negligible. -/
def MagnitudeVerdict.isSignificant : MagnitudeVerdict → Bool
  | .negligible => false
  | .notNegligible => true
  | .tooHigh => true

/-- a verdict in words on one aspect of a technology. It differs from
    `TechnologyProperty` in holding a judgement by the source, not a value or
    a label in a comparison. -/
structure AspectAppraisal (τ : Type) where
  /-- what is judged. -/
  subject : τ
  /-- the aspect judged. -/
  aspect : TechnologyAspect
  /-- the verdict. -/
  verdict : MagnitudeVerdict
  /-- the application the verdict is given for; `none` when not stated. -/
  application : Option String
  /-- the consequence the source draws; `none` when it draws none. -/
  consequence : Option String
  /-- who passes the verdict. -/
  source : LiteratureSource
  /-- what the source gives in support, each with its origin; empty when it
      gives nothing. -/
  support : List (String × LiteratureSource)

/-- the appraisal is about this subject and this aspect, and its verdict calls
    that aspect significant. -/
def AspectAppraisal.FindsSignificant {τ : Type} (a : AspectAppraisal τ)
    (subject : τ) (aspect : TechnologyAspect) : Prop :=
  a.subject = subject ∧ a.aspect = aspect ∧ a.verdict.isSignificant = true

/-- more than half of the listed items have the property. -/
def MostOf {α : Type} (xs : List α) (p : α → Bool) : Prop :=
  xs.length < 2 * (xs.filter p).length

/-- an entry of the maturity row of the review's battery comparison table. -/
def W7117981572_maturityEntry (b : BatteryChemistry) (m : MarketMaturity) :
    TechnologyProperty BatteryChemistry MarketMaturity :=
  { technology := b
    property := "maturity"
    reading := m
    application := "stationary applications"
    method := none
    source := .compiled "Table 1" ["56", "60"] }

/-- an entry of the suitable storage duration row of the review's battery
    comparison table. -/
def W7117981572_durationEntry (b : BatteryChemistry) (shortest longest : DurationScale) :
    TechnologyProperty BatteryChemistry DurationRange :=
  { technology := b
    property := "suitable storage duration"
    reading := { shortest := shortest, longest := longest }
    application := "stationary applications"
    method := none
    source := .compiled "Table 1" ["56", "60"] }

/-- lead-acid batteries are labelled mature. -/
def R515fb8ca15118fdb : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .leadAcid .mature
    intake := W7117981572_intake }

/-- nickel-cadmium batteries are labelled commercial. -/
def Rb8ef53b50f7c3337 : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .nickelCadmium .commercial
    intake := W7117981572_intake }

/-- sodium-sulfur batteries are labelled commercial. -/
def R2c4767fe996d827e : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .sodiumSulfur .commercial
    intake := W7117981572_intake }

/-- lithium-ion batteries are labelled commercial. -/
def R9755cc5af60a8c85 : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .lithiumIon .commercial
    intake := W7117981572_intake }

/-- vanadium redox batteries are labelled early commercial. -/
def R5aa825d34022f42e : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .vanadiumRedox .earlyCommercial
    intake := W7117981572_intake }

/-- zinc-bromine batteries are labelled demonstration. -/
def R44be421841965c06 : Record (TechnologyProperty BatteryChemistry MarketMaturity) :=
  { value := W7117981572_maturityEntry .zincBromine .demonstration
    intake := W7117981572_intake }

/-- lead-acid batteries suit storage durations from minutes to days. -/
def R38d5445788b7d7a5 : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .leadAcid .minute .day
    intake := W7117981572_intake }

/-- nickel-cadmium batteries suit storage durations from minutes to days. -/
def R5596f61d142c8fef : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .nickelCadmium .minute .day
    intake := W7117981572_intake }

/-- sodium-sulfur batteries suit storage durations from seconds to hours. -/
def Rd291b3b7d209c9c1 : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .sodiumSulfur .second .hour
    intake := W7117981572_intake }

/-- lithium-ion batteries suit storage durations from minutes to days. -/
def R592255e87a957fd2 : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .lithiumIon .minute .day
    intake := W7117981572_intake }

/-- vanadium redox batteries suit storage durations from hours to months. -/
def Rc90afd0bf4462f45 : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .vanadiumRedox .hour .month
    intake := W7117981572_intake }

/-- zinc-bromine batteries suit storage durations from hours to months. -/
def Rf4a1d7a7010c9197 : Record (TechnologyProperty BatteryChemistry DurationRange) :=
  { value := W7117981572_durationEntry .zincBromine .hour .month
    intake := W7117981572_intake }

/-- short-term flexibility is that of minutes to hours, and supports ramping
    and intra-day balancing. -/
def R0a4cc3cbd8d8a18a : Record FlexibilityBand :=
  { value :=
      { name := "short-term flexibility"
        timescale := { shortest := .minute, longest := .hour }
        supports := ["ramping", "intra-day balancing"]
        source := .cited "43" }
    intake := W7117981572_intake }

/-- the costs of lithium-ion batteries are judged still too high, and the main
    barrier for their deployment. -/
def R2a5977e5af84ec7b : Record (AspectAppraisal BatteryScope) :=
  { value :=
      { subject := .one .lithiumIon
        aspect := .cost
        verdict := .tooHigh
        application := none
        consequence := some "the main barrier for their deployment"
        source := .own "text on lithium-ion batteries"
        support := [] }
    intake := W7117981572_intake }

/-- the environmental impact of stationary electrochemical batteries is judged
    not to be negligible, with the main issues found by a cited review of life
    cycle assessment studies. -/
def Rb47e369d73ba9279 : Record (AspectAppraisal BatteryScope) :=
  { value :=
      { subject := .wholeClass
        aspect := .environmentalImpact
        verdict := .notNegligible
        application := some "stationary applications"
        consequence := none
        source := .own "text on the environmental impact of stationary batteries"
        support :=
          [("main environmental issues are correlated with battery replacement due to short lifetime, from a review of several life cycle assessment studies",
              .cited "69"),
           ("main environmental issues are correlated with the disposal of chemicals, from a review of several life cycle assessment studies",
              .cited "69")] }
    intake := W7117981572_intake }

/-- the maturity labels of all the battery types the review compares. -/
def W7117981572_maturity : List (Record (TechnologyProperty BatteryChemistry MarketMaturity)) :=
  [R515fb8ca15118fdb, Rb8ef53b50f7c3337, R2c4767fe996d827e,
   R9755cc5af60a8c85, R5aa825d34022f42e, R44be421841965c06]

/-- the suitable storage durations of all the battery types the review
    compares. -/
def W7117981572_durations : List (Record (TechnologyProperty BatteryChemistry DurationRange)) :=
  [R38d5445788b7d7a5, R5596f61d142c8fef, Rd291b3b7d209c9c1,
   R592255e87a957fd2, Rc90afd0bf4462f45, Rf4a1d7a7010c9197]

/-- Electrochemical batteries are technically mature and well suited for
    short-term balancing, but costs and environmental impacts are significant.

    The statement about batteries in general is read as one about most of the
    compared types, which is how the review itself generalises; it does not
    hold of every type. Mature: the type is labelled mature or commercial.
    Suited for short-term balancing: the type's suitable storage durations
    cover the whole short-term range of minutes to hours. Significant: the
    review's own verdict in words, since it gives no threshold. Its cost
    verdict is passed on lithium-ion batteries, its environmental verdict on
    stationary batteries as a class. -/
theorem W7117981572_claim :
    MostOf W7117981572_maturity (fun r => r.value.reading.isMature) ∧
    MostOf W7117981572_durations
      (fun r => r.value.reading.covers R0a4cc3cbd8d8a18a.value.timescale) ∧
    R2a5977e5af84ec7b.value.FindsSignificant
      (BatteryScope.one BatteryChemistry.lithiumIon) TechnologyAspect.cost ∧
    Rb47e369d73ba9279.value.FindsSignificant
      BatteryScope.wholeClass TechnologyAspect.environmentalImpact := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold MostOf
    decide +kernel
  · unfold MostOf
    decide +kernel
  · unfold AspectAppraisal.FindsSignificant
    exact ⟨rfl, rfl, rfl⟩
  · unfold AspectAppraisal.FindsSignificant
    exact ⟨rfl, rfl, rfl⟩

end Organum
