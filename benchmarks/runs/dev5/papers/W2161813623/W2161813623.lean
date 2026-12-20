import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2161813623_intake : Intake :=
  { source := "sha256:6bce10ffdb84e84091cd225c2ae4dbc82d0ee4cd42f947d10166f3d2d026a1c7", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+8183f35c46f2", submitter := "organum-reader" }

/-- A whole number that the source spells out as an English word instead of
    printing it in digits. It differs from a plain `Nat` only in keeping that
    the source gives the word; `NumberWord.toNat` gives its value. -/
inductive NumberWord where
  | zero
  | one
  | two
  | three
  | four
  | five
  | six
  | seven
  | eight
  | nine
  | ten
  | eleven
  | twelve
  deriving Repr, DecidableEq

/-- The natural number that a spelled-out number word means. -/
def NumberWord.toNat : NumberWord → Nat
  | .zero => 0
  | .one => 1
  | .two => 2
  | .three => 3
  | .four => 4
  | .five => 5
  | .six => 6
  | .seven => 7
  | .eight => 8
  | .nine => 9
  | .ten => 10
  | .eleven => 11
  | .twelve => 12

/-- Whether the prey in a treatment carry an inducible defence (a defence that
    develops in response to predator cues) or the basic, non-induced form. -/
inductive PreyDefenceState where
  | expressed
  | notExpressed
  deriving Repr, DecidableEq

/-- The two fates distinguished when the only deaths counted are those by
    cannibalism: the animal survived to the end, or a conspecific ate it. -/
inductive CannibalismFate where
  | survived
  | cannibalised
  deriving Repr, DecidableEq

/-- Whether a reported observation is the paper's own or taken from a cited work. -/
inductive ReportOrigin where
  | thisPaper
  | cited (reference : String)
  deriving Repr, DecidableEq

/-- How treatments were allotted to the experimental units. -/
inductive ArmAssignment where
  | randomised
  | notRandomised
  | notStated
  deriving Repr, DecidableEq

/-- An experiment comparing treatment arms: where it was done, what one
    experimental unit is and holds, where the subjects came from, how the arms
    were allotted to units and how long it ran. -/
structure ArmedExperiment where
  origin        : ReportOrigin
  setting       : String
  unit          : String
  stocking      : String
  subjectSource : String
  assignment    : ArmAssignment
  duration      : String
  deriving Repr, DecidableEq

/-- In one arm of an experiment, the number of replicate units in which the
    named subject had the given outcome, out of all units of that arm. -/
structure ArmOutcomeCount (A O : Type) where
  experiment       : ArmedExperiment
  arm              : A
  subject          : String
  outcome          : O
  unitsWithOutcome : Nat
  units            : Nat

/-- A mean reported for one arm of an experiment, with its standard error and
    the number of replicate units where given (`none` when not given with the
    value). Unlike `ArmOutcomeCount` it holds a summary, not a count. -/
structure ArmSummary (A : Type) where
  experiment    : ArmedExperiment
  arm           : A
  quantity      : String
  measuredIn    : String
  mean          : Rat
  standardError : Option Rat
  replicates    : Option Nat

/-- A reported statistical test of an outcome between two arms: which arm had
    the outcome less often, the statistic, its degrees of freedom, the P value,
    and whether the paper itself calls the difference significant. -/
structure ArmContrast (A O : Type) where
  experiment        : ArmedExperiment
  subject           : String
  response          : O
  method            : String
  lowerArm          : A
  higherArm         : A
  statisticName     : String
  degreesOfFreedom  : List Nat
  statistic         : Rat
  pValue            : Rat
  calledSignificant : Bool

/-- A reported plastic response: a species changes a trait when exposed to an
    inducing cue. -/
structure InducedTraitResponse where
  origin  : ReportOrigin
  species : String
  change  : String
  inducer : String

/-- The treated arm raises the frequency of `outcome` over the control arm:
    both arms belong to one experiment with randomly allotted treatments, the
    share of units with the outcome is larger in the treated arm (compared by
    cross-multiplication), and the paper's test in that experiment finds the
    opposite outcome significantly less often in the treated arm. It sets no
    size for the increase. -/
def RaisesOutcomeFrequency {A O : Type} (outcome opposite : O)
    (treated control : ArmOutcomeCount A O) (test : ArmContrast A O) : Prop :=
  treated.experiment = control.experiment ∧
  test.experiment = treated.experiment ∧
  treated.experiment.assignment = ArmAssignment.randomised ∧
  treated.outcome = outcome ∧
  control.outcome = outcome ∧
  0 < treated.units ∧
  control.unitsWithOutcome * treated.units < treated.unitsWithOutcome * control.units ∧
  test.response = opposite ∧
  test.lowerArm = treated.arm ∧
  test.higherArm = control.arm ∧
  test.calledSignificant = true

/-- The paper's laboratory experiment. -/
def tadpoleSalamanderLabExperiment : ArmedExperiment :=
  { origin := ReportOrigin.thisPaper
    setting := "laboratory; polypropylene tanks filled with aged tap water"
    unit := "one tank"
    stocking := "two larval salamanders (Hynobius retardatus), one large and one small, and ten Rana pirica tadpoles, all of the defended (bulgy) morph or all of the undefended morph according to the arm"
    subjectSource := "animals collected from the same ponds as for the field experiment; undefended tadpoles came from nearby ponds without salamanders; whether undefended tadpoles were conditioned to predation risk beforehand is not stated for this experiment"
    assignment := ArmAssignment.randomised
    duration := "three days" }

/-- The paper's field experiment. -/
def tadpoleSalamanderFieldExperiment : ArmedExperiment :=
  { origin := ReportOrigin.thisPaper
    setting := "mesh enclosures placed in a natural mountain pond in Hokkaido, Japan"
    unit := "one enclosure"
    stocking := "sixteen larval salamanders (Hynobius retardatus) and seventy-four Rana pirica tadpoles, all of the defended (bulgy) morph or all of the undefended morph according to the arm"
    subjectSource := "defended tadpoles and salamanders collected from the experimental pond; undefended tadpoles collected from several nearby ponds without salamanders and conditioned to salamander predation risk for two days before the experiment"
    assignment := ArmAssignment.randomised
    duration := "three days" }

/-- Laboratory experiment, defended tadpoles: replicates in which the small
    salamander was cannibalised. -/
def R40bb3d9c78ed5a6a : Record (ArmOutcomeCount PreyDefenceState CannibalismFate) :=
  { value :=
      { experiment := tadpoleSalamanderLabExperiment
        arm := PreyDefenceState.expressed
        subject := "the small salamander of the replicate"
        outcome := CannibalismFate.cannibalised
        unitsWithOutcome := 13
        units := 23 }
    intake := W2161813623_intake }

/-- Laboratory experiment, undefended tadpoles: replicates in which the small
    salamander was cannibalised. The paper spells this count out as a word. -/
def R32cf0674f9da0af6 : Record (ArmOutcomeCount PreyDefenceState CannibalismFate) :=
  { value :=
      { experiment := tadpoleSalamanderLabExperiment
        arm := PreyDefenceState.notExpressed
        subject := "the small salamander of the replicate"
        outcome := CannibalismFate.cannibalised
        unitsWithOutcome := NumberWord.three.toNat
        units := 15 }
    intake := W2161813623_intake }

/-- Laboratory experiment: the test of tadpole phenotype on salamander
    survivorship, scored as surviving or cannibalised. -/
def R4202334c8721b275 : Record (ArmContrast PreyDefenceState CannibalismFate) :=
  { value :=
      { experiment := tadpoleSalamanderLabExperiment
        subject := "salamanders, scored as surviving or cannibalised"
        response := CannibalismFate.survived
        method := "likelihood ratio test in a multiple logistic regression whose final model has tadpole phenotype, the ratio of gape width of the large salamander to head width of the small salamander, and their interaction"
        lowerArm := PreyDefenceState.expressed
        higherArm := PreyDefenceState.notExpressed
        statisticName := "likelihood ratio chi-square"
        degreesOfFreedom := [1]
        statistic := 9.71
        pValue := 0.0018
        calledSignificant := true }
    intake := W2161813623_intake }

/-- Field experiment, defended tadpoles: salamander survival. The cause of
    death is not part of this value. -/
def R47196232d6f81d24 : Record (ArmSummary PreyDefenceState) :=
  { value :=
      { experiment := tadpoleSalamanderFieldExperiment
        arm := PreyDefenceState.expressed
        quantity := "survival rate of larval salamanders to the end of the experiment, whatever the cause of death"
        measuredIn := "percent"
        mean := 77
        standardError := none
        replicates := some 4 }
    intake := W2161813623_intake }

/-- Field experiment, undefended tadpoles: salamander survival. The cause of
    death is not part of this value. -/
def R07924e097407ac46 : Record (ArmSummary PreyDefenceState) :=
  { value :=
      { experiment := tadpoleSalamanderFieldExperiment
        arm := PreyDefenceState.notExpressed
        quantity := "survival rate of larval salamanders to the end of the experiment, whatever the cause of death"
        measuredIn := "percent"
        mean := 89
        standardError := none
        replicates := some 4 }
    intake := W2161813623_intake }

/-- Field experiment: the test of tadpole phenotype on salamander
    survivorship. The response is a plain description because the cause of
    death was not scored. -/
def R387a2d6285ea1404 : Record (ArmContrast PreyDefenceState String) :=
  { value :=
      { experiment := tadpoleSalamanderFieldExperiment
        subject := "larval salamanders"
        response := "survived to the end of the experiment"
        method := "one-way ANOVA on the proportion surviving, tadpole phenotype as fixed effect"
        lowerArm := PreyDefenceState.expressed
        higherArm := PreyDefenceState.notExpressed
        statisticName := "F"
        degreesOfFreedom := [1, 6]
        statistic := 8.73
        pValue := 0.026
        calledSignificant := true }
    intake := W2161813623_intake }

/-- Laboratory experiment: body width of the defended tadpoles used. -/
def R977c4917fce52e4b : Record (ArmSummary PreyDefenceState) :=
  { value :=
      { experiment := tadpoleSalamanderLabExperiment
        arm := PreyDefenceState.expressed
        quantity := "body width of the tadpoles used"
        measuredIn := "mm"
        mean := 9.07
        standardError := some 0.69
        replicates := none }
    intake := W2161813623_intake }

/-- Laboratory experiment: body width of the undefended tadpoles used. -/
def R78e681ac0429907a : Record (ArmSummary PreyDefenceState) :=
  { value :=
      { experiment := tadpoleSalamanderLabExperiment
        arm := PreyDefenceState.notExpressed
        quantity := "body width of the tadpoles used"
        measuredIn := "mm"
        mean := 6.21
        standardError := some 0.60
        replicates := none }
    intake := W2161813623_intake }

/-- Cited background: the bulgy body is induced by salamander cues. -/
def R3b7ee3f32face33e : Record InducedTraitResponse :=
  { value :=
      { origin := ReportOrigin.cited "Kishida and Nishimura 2004"
        species := "Rana pirica, tadpoles"
        change := "typically a bulgier body, through thickened epithelium tissue"
        inducer := "risk cues of larval salamanders" }
    intake := W2161813623_intake }

/-- The claim: inducible defences in tadpole prey intensify cannibalism in
    predatory larval salamanders. In the randomised laboratory experiment the
    arm with defended tadpoles had cannibalism in a larger share of replicates
    than the arm with undefended tadpoles, and the paper's test finds
    salamander survivorship (surviving or cannibalised) significantly lower
    there. The paper gives no test for "greatly", so no size of the increase
    is asserted. -/
theorem W2161813623_claim :
    R40bb3d9c78ed5a6a.value.arm = PreyDefenceState.expressed ∧
    R32cf0674f9da0af6.value.arm = PreyDefenceState.notExpressed ∧
    RaisesOutcomeFrequency CannibalismFate.cannibalised CannibalismFate.survived
      R40bb3d9c78ed5a6a.value R32cf0674f9da0af6.value R4202334c8721b275.value := by
  unfold RaisesOutcomeFrequency
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_, rfl, rfl, rfl, rfl⟩
  · decide +kernel
  · decide +kernel

end Organum
