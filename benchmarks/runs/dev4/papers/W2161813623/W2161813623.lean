import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W2161813623_intake : Intake :=
  { source := "sha256:6bce10ffdb84e84091cd225c2ae4dbc82d0ee4cd42f947d10166f3d2d026a1c7", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+e0a4052b0711", submitter := "organum-reader" }

/-- animals studied, by species and life stage. -/
inductive StudyAnimal where
  | hynobiusRetardatusLarva
  | ranaPiricaTadpole
  deriving DecidableEq, Repr

/-- whether a prey animal carries a defensive phenotype or the basic one. -/
inductive PreyPhenotype where
  | defended
  | undefended
  deriving DecidableEq, Repr

/-- what is measured on animals in an experiment. `cannibalism` is the occurrence of
    an animal being eaten by a conspecific; `survivorship` is being alive at the end,
    whatever the cause of any death. -/
inductive AnimalMeasure where
  | survivorship
  | cannibalism
  | bodySize
  deriving DecidableEq, Repr

/-- how treatments were given to experimental units. -/
inductive TreatmentAssignment where
  | randomised
  | notRandomised
  | unknown
  deriving DecidableEq, Repr

/-- the design of an experiment that compares treatments: where it was done, what one
    replicate is, how treatments were assigned and replicated, what each replicate
    held, how long it ran and where the animals came from. -/
structure TreatmentDesign where
  setting     : String
  replicate   : String
  assignment  : TreatmentAssignment
  replication : String
  stocking    : String
  duration    : String
  selection   : String

/-- one value for each of two named groups. Unlike `BatteryComparison`, it is not tied
    to a kind of technology and always has exactly two groups. -/
structure TwoGroupValues (τ α : Type) where
  firstGroup  : τ
  first       : α
  secondGroup : τ
  second      : α

/-- a quantity observed in two groups of an experiment. -/
structure GroupedObservation (τ α : Type) where
  subject  : StudyAnimal
  measure  : AnimalMeasure
  detail   : String
  groups   : TwoGroupValues τ α
  design   : TreatmentDesign
  source   : StatedSource

/-- the number of units in which an event occurred, out of the units observed. -/
structure EventTally where
  events : Nat
  outOf  : Nat

/-- the proportion of observed units in which the event occurred. -/
def EventTally.proportion (t : EventTally) : Rat :=
  mkRat (Int.ofNat t.events) t.outOf

/-- a value stated in percent. -/
structure StatedPercent where
  percent : Rat

/-- a mean with its standard error, both in millimetres. -/
structure MeanStdErrMm where
  mean   : Rat
  stdErr : Rat

/-- body length and body width of a group of animals. -/
structure BodyLengthWidth where
  length : MeanStdErrMm
  width  : MeanStdErrMm

/-- a P value as printed: an exact value or an upper bound. -/
inductive StatedP where
  | exactly (p : Rat)
  | lessThan (p : Rat)

/-- a source's own verdict on a statistical test. -/
inductive SignificanceVerdict where
  | significant
  | notSignificant
  deriving DecidableEq, Repr

/-- a tested difference between two groups: which group is lower, which is higher, the
    test statistic and P value as printed and the source's verdict. Unlike
    `GroupedObservation`, it holds the outcome of a test and not the values of the
    groups. Degrees of freedom have no field of their own; `statistic` names the
    statistic and says what is known of them. -/
structure TestedDifference (τ : Type) where
  subject   : StudyAnimal
  measure   : AnimalMeasure
  lower     : τ
  higher    : τ
  method    : String
  statistic : String
  value     : Rat
  p         : StatedP
  verdict   : SignificanceVerdict
  design    : TreatmentDesign
  source    : StatedSource

/-- a grade given in words to how high a level is. -/
inductive LevelGrade where
  | veryLow
  | low
  | moderate
  | high
  | veryHigh
  deriving DecidableEq, Repr

/-- a source's grade in words of the level of a measure in one group, with the tally it
    is given for. Unlike `ImpactAssessment`, it grades a level and not its importance. -/
structure GradedLevel (τ : Type) where
  subject : StudyAnimal
  measure : AnimalMeasure
  group   : τ
  grade   : LevelGrade
  tally   : EventTally
  source  : StatedSource

/-- where a statement stands in a paper that cites by author and year. It differs from
    `StatedSource` only in that the cited works are named and not numbered. -/
structure AuthorYearSource where
  place    : String
  cited    : List String
  obtained : String

/-- a defensive phenotype that prey develop in response to a predator. -/
structure InducedDefense (τ : Type) where
  bearer     : StudyAnimal
  inducer    : StudyAnimal
  phenotype  : τ
  trait      : String
  protection : String
  source     : AuthorYearSource

/-- the number written out in words as three. -/
def threeInWords : Nat := 3

/-- design of the laboratory experiment on tadpoles and salamanders. -/
def salamanderLabDesign : TreatmentDesign :=
  { setting := "laboratory, polypropylene tanks filled with aged tap water"
    replicate := "one tank"
    assignment := .randomised
    replication := "23 defended and 15 undefended replicates; fewer undefended because not as many undefended tadpoles could be collected"
    stocking := "two salamanders, one large and one small, and 10 tadpoles, all defended or all undefended"
    duration := "three days"
    selection := "animals collected from the same ponds as for the field experiment" }

/-- design of the field experiment on tadpoles and salamanders. -/
def salamanderFieldDesign : TreatmentDesign :=
  { setting := "enclosures in a natural mountain pond in Hokkaido, Japan"
    replicate := "one mesh enclosure"
    assignment := .randomised
    replication := "four enclosures for each treatment"
    stocking := "16 salamanders and 74 tadpoles, all defended or all undefended, following natural density and size distributions"
    duration := "3 days"
    selection := "salamanders and defended tadpoles from the experimental pond; undefended tadpoles from nearby ponds without salamanders, conditioned to salamander predation risk for two days" }

/-- the bulgy body of the tadpoles is a defense induced by larval salamanders. -/
def R929f4f35c75cc205 : Record (InducedDefense PreyPhenotype) :=
  { value :=
      { bearer := .ranaPiricaTadpole
        inducer := .hynobiusRetardatusLarva
        phenotype := .defended
        trait := "bulgier body, by thickening of the epithelium tissues"
        protection := "reduces vulnerability to salamander predation, being more difficult to swallow than non-induced morphs"
        source :=
          { place := "Materials and Methods, study system and background"
            cited := ["Kishida and Nishimura 2004"]
            obtained := "background stated by the paper; the citation is attached to the sentence on induction" } }
    intake := W2161813623_intake }

/-- body size of the defended and undefended tadpoles used in the laboratory. -/
def R961d934fd220f7f8 : Record (GroupedObservation PreyPhenotype BodyLengthWidth) :=
  { value :=
      { subject := .ranaPiricaTadpole
        measure := .bodySize
        detail := "body length and body width of the tadpoles used; number of tadpoles measured not stated with the values"
        groups :=
          { firstGroup := .defended
            first :=
              { length := { mean := 11.42, stdErr := 0.30 }
                width := { mean := 9.07, stdErr := 0.69 } }
            secondGroup := .undefended
            second :=
              { length := { mean := 11.43, stdErr := 0.28 }
                width := { mean := 6.21, stdErr := 0.60 } } }
        design := salamanderLabDesign
        source :=
          { place := "Materials and Methods, laboratory experiment"
            cited := []
            obtained := "measured by the authors; mean and standard error" } }
    intake := W2161813623_intake }

/-- laboratory replicates in which the small salamander was cannibalized. -/
def R2e5f1fb3e4dca905 : Record (GroupedObservation PreyPhenotype EventTally) :=
  { value :=
      { subject := .hynobiusRetardatusLarva
        measure := .cannibalism
        detail := "replicates in which the small salamander was cannibalized, out of all replicates of the treatment"
        groups :=
          { firstGroup := .defended
            first := { events := 13, outOf := 23 }
            secondGroup := .undefended
            second := { events := threeInWords, outOf := 15 } }
        design := salamanderLabDesign
        source :=
          { place := "Results, laboratory experiment"
            cited := []
            obtained := "survivors counted at the end and identified by comparing initial and final photographs" } }
    intake := W2161813623_intake }

/-- test of the treatment effect on salamander survivorship in the laboratory. -/
def Ra27fa9a35e8a6764 : Record (TestedDifference PreyPhenotype) :=
  { value :=
      { subject := .hynobiusRetardatusLarva
        measure := .survivorship
        lower := .defended
        higher := .undefended
        method := "likelihood ratio test in a multiple logistic regression on binomial data (surviving, cannibalized), with tadpole phenotype, the gape-width to head-width ratio and their interaction"
        statistic := "chi-squared with 1 degree of freedom"
        value := 9.71
        p := .exactly 0.0018
        verdict := .significant
        design := salamanderLabDesign
        source :=
          { place := "Results, laboratory experiment"
            cited := []
            obtained := "computed by the authors from their laboratory experiment" } }
    intake := W2161813623_intake }

/-- the paper's grade of overall cannibalism with undefended tadpoles. -/
def R67ca4685525abc1b : Record (GradedLevel PreyPhenotype) :=
  { value :=
      { subject := .hynobiusRetardatusLarva
        measure := .cannibalism
        group := .undefended
        grade := .veryLow
        tally := { events := threeInWords, outOf := 15 }
        source :=
          { place := "Discussion"
            cited := []
            obtained := "the authors' description of their laboratory result" } }
    intake := W2161813623_intake }

/-- salamander survivorship in the field experiment. -/
def Rd15867737a710b02 : Record (GroupedObservation PreyPhenotype StatedPercent) :=
  { value :=
      { subject := .hynobiusRetardatusLarva
        measure := .survivorship
        detail := "salamanders surviving to the end of the experiment; the cause of deaths is not given with the values"
        groups :=
          { firstGroup := .defended
            first := { percent := 77 }
            secondGroup := .undefended
            second := { percent := 89 } }
        design := salamanderFieldDesign
        source :=
          { place := "Results, field experiment"
            cited := []
            obtained := "surviving larvae counted by the authors at the end of the experiment" } }
    intake := W2161813623_intake }

/-- test of the treatment effect on salamander survivorship in the field. -/
def Rd9e800431db903b7 : Record (TestedDifference PreyPhenotype) :=
  { value :=
      { subject := .hynobiusRetardatusLarva
        measure := .survivorship
        lower := .defended
        higher := .undefended
        method := "one-way ANOVA with tadpole phenotype as a fixed effect"
        statistic := "F; the paper prints its degrees of freedom as a subscript, which is not transcribed here"
        value := 8.73
        p := .exactly 0.026
        verdict := .significant
        design := salamanderFieldDesign
        source :=
          { place := "Results, field experiment"
            cited := []
            obtained := "computed by the authors from their field experiment" } }
    intake := W2161813623_intake }

/-- the first group compared carries a defense induced by the given predator: it is the
    defended phenotype of the same prey, and has the wider body. -/
def CarriesInducedDefense (d : InducedDefense PreyPhenotype) (predator : StudyAnimal)
    (size : GroupedObservation PreyPhenotype BodyLengthWidth) : Prop :=
  d.inducer = predator ∧ d.bearer = size.subject ∧
    d.phenotype = size.groups.firstGroup ∧
    size.groups.second.width.mean < size.groups.first.width.mean

/-- under randomly assigned treatments, cannibalism among the given animals is more
    frequent in the first group than in the second, and the source's test finds
    survivorship (surviving against cannibalized) significantly lower in the first. -/
def CannibalismIntensified (animal : StudyAnimal)
    (counts : GroupedObservation PreyPhenotype EventTally)
    (test : TestedDifference PreyPhenotype) : Prop :=
  counts.subject = animal ∧ counts.measure = .cannibalism ∧
    counts.design.assignment = .randomised ∧
    counts.groups.second.proportion < counts.groups.first.proportion ∧
    test.subject = animal ∧ test.measure = .survivorship ∧
    test.lower = counts.groups.firstGroup ∧
    test.higher = counts.groups.secondGroup ∧
    test.verdict = .significant

/-- how great an increase is, without a threshold: the level in the second group is one
    the source itself grades as very low, and the proportion in the first group is
    exactly `factor` times as large. -/
def IncreasedFromVeryLowBy (factor : Rat)
    (counts : GroupedObservation PreyPhenotype EventTally)
    (baseline : GradedLevel PreyPhenotype) : Prop :=
  baseline.subject = counts.subject ∧ baseline.measure = counts.measure ∧
    baseline.group = counts.groups.secondGroup ∧ baseline.grade = .veryLow ∧
    counts.groups.first.proportion = factor * counts.groups.second.proportion

/-- under randomly assigned treatments, survivorship of the given animals is lower in the
    first group than in the second, and the source's test finds it significantly so. -/
def SurvivorshipLowered (animal : StudyAnimal)
    (values : GroupedObservation PreyPhenotype StatedPercent)
    (test : TestedDifference PreyPhenotype) : Prop :=
  values.subject = animal ∧ values.measure = .survivorship ∧
    values.design.assignment = .randomised ∧
    values.groups.first.percent < values.groups.second.percent ∧
    test.subject = animal ∧ test.measure = .survivorship ∧
    test.lower = values.groups.firstGroup ∧
    test.higher = values.groups.secondGroup ∧
    test.verdict = .significant

/-- Inducible defenses in tadpole prey greatly intensify cannibalism in predatory larval
    salamanders. The defended tadpoles carry a defense induced by larval salamanders;
    with them, cannibalism is significantly more frequent in the laboratory. The paper
    gives no numerical criterion for "greatly", so the size is stated: 65/23 times a
    level the paper grades as very low. In the field the effect shows as lower
    salamander survivorship, which the paper reads as intensified cannibalism. -/
theorem W2161813623_claim :
    CarriesInducedDefense R929f4f35c75cc205.value .hynobiusRetardatusLarva
      R961d934fd220f7f8.value ∧
    CannibalismIntensified .hynobiusRetardatusLarva
      R2e5f1fb3e4dca905.value Ra27fa9a35e8a6764.value ∧
    IncreasedFromVeryLowBy (65 / 23 : Rat)
      R2e5f1fb3e4dca905.value R67ca4685525abc1b.value ∧
    SurvivorshipLowered .hynobiusRetardatusLarva
      Rd15867737a710b02.value Rd9e800431db903b7.value := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold CarriesInducedDefense
    decide +kernel
  · unfold CannibalismIntensified
    decide +kernel
  · unfold IncreasedFromVeryLowBy
    decide +kernel
  · unfold SurvivorshipLowered
    decide +kernel

end Organum
