import Organum.Core
import Organum.W3214805603
import Organum.W4386252415

/-!
# W4236960861

Quick on the draw technique against conventional teaching in two classes of
grade VIII at SMPN 1 Ranah Batahan, Indonesia: final test scores on
understanding of mathematical concepts, the checks made before the t-test, and
the one-sided t-test itself.
-/

namespace Organum

/-- how this file came in. -/
def W4236960861_intake : Intake :=
  { source := "sha256:9f9107debcf64b3e12391ea051f0629fb6e380e5a9d142cae7ff2d5d8167af29", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+b8b20958ec26", submitter := "organum-reader" }

/-- a score on a written test of ability or knowledge: what it measures, the
    form of the test, the number of questions, how answers become the score,
    how the test was checked, and the ends of the scale. Unlike
    `QuestionnaireScore`, answers are marked by an assessor and not chosen from
    a numbered range. -/
structure WrittenTestScore where
  measures  : String
  form      : String
  questions : Nat
  scoring   : String
  checked   : String
  lowest    : Rat
  highest   : Rat

/-- a group of learners in a teaching experiment: its label, its role, how it
    was taught, and its size. Unlike `DosingArm`, what is assigned is a way of
    teaching and not a substance. -/
structure TaughtGroup where
  label    : String
  role     : String
  teaching : String
  size     : Nat

/-- an experiment in which groups of learners are taught in different ways and
    then tested: the learners, the place, the design, the population the groups
    were drawn from, how they were drawn, when it took place as the paper
    states it, the groups, and the score compared. Unlike `SurveyedGroup`, the
    groups are assigned a treatment. -/
structure TeachingExperiment where
  learners   : String
  setting    : String
  design     : String
  population : String
  allocation : String
  timing     : String
  groups     : List TaughtGroup
  outcome    : WrittenTestScore

/-- the summary printed for the test scores of one taught group: number of
    learners, lowest and highest score, sum, mean, standard deviation and
    variance. Unlike `ScoreMeanSD`, it is about a written test in an experiment
    and keeps the range, sum and variance. -/
structure TaughtGroupScoreSummary where
  experiment : TeachingExperiment
  group      : TaughtGroup
  n          : Nat
  lowest     : PrintedNumber
  highest    : PrintedNumber
  sum        : PrintedNumber
  mean       : PrintedNumber
  sd         : PrintedNumber
  variance   : PrintedNumber
  origin     : ValueOrigin

/-- the result of a statistical test printed with its p value: the context, the
    sample, what is tested, the test, the statistic, the degrees of freedom
    printed, the p value, the software and the place. Unlike `AnovaEffectTest`,
    it allows any test in a context of any type. -/
structure PValueTest (σ : Type) where
  context          : σ
  sample           : String
  tested           : String
  test             : String
  statistic        : PrintedNumber
  degreesOfFreedom : Option Nat
  p                : PrintedNumber
  software         : Option String
  origin           : ValueOrigin

/-- a level printed for a statistical test: the number, its unit, the words the
    paper uses for it there (`none`: the words or symbol cannot be read), and
    how it is to be read. -/
structure StatedTestLevel where
  value         : PrintedNumber
  unit          : String
  calledInPaper : Option String
  readAs        : String

/-- on which side of the critical value a test rejects the null hypothesis. It
    does not settle what happens when the two are equal. -/
inductive CriticalValueRule where
  | rejectAbove
  | rejectBelow

/-- the rule rejects the null hypothesis for this statistic and this critical
    value. -/
def CriticalValueRule.Rejects : CriticalValueRule → Rat → Rat → Prop
  | .rejectAbove, statistic, critical => critical < statistic
  | .rejectBelow, statistic, critical => statistic < critical

/-- which hypothesis a paper reports as accepted after a test. -/
inductive TestDecision where
  | alternativeAccepted
  | nullAccepted

/-- a statistical test decided by comparing a statistic with a critical value
    from a table: the context, the test, the hypotheses, the statistic (`none`:
    it cannot be read in the paper's text), the critical value, the levels
    stated, the degrees of freedom (`none`: they cannot be read), the rule, the
    decision reported, and the place. Unlike `PValueTest`, it has no p value. -/
structure CriticalValueTest (σ : Type) where
  context          : σ
  test             : String
  nullHypothesis   : String
  alternative      : String
  statistic        : Option PrintedNumber
  critical         : PrintedNumber
  levels           : List StatedTestLevel
  degreesOfFreedom : Option Nat
  rule             : CriticalValueRule
  decision         : TestDecision
  origin           : ValueOrigin

/-- the test has statistic `s` and critical value `c`, and `s` is higher. -/
def CriticalValueTest.ExceedsCritical {σ : Type} (t : CriticalValueTest σ)
    (s c : Rat) : Prop :=
  t.statistic.map PrintedNumber.value = some s ∧ t.critical.value = c ∧ c < s

/-- the paper states for the test the level `v` in unit `u`, under the name
    `called`. -/
def CriticalValueTest.StatesLevel {σ : Type} (t : CriticalValueTest σ)
    (v : Rat) (u : String) (called : Option String) : Prop :=
  ∃ l : StatedTestLevel,
    l ∈ t.levels ∧ l.value.value = v ∧ l.unit = u ∧ l.calledInPaper = called

/-- the test's own rule rejects the null hypothesis for its statistic and
    critical value, and the alternative is the hypothesis reported as
    accepted. -/
def CriticalValueTest.AcceptsAlternative {σ : Type}
    (t : CriticalValueTest σ) : Prop :=
  ∃ s : PrintedNumber,
    t.statistic = some s ∧ t.rule.Rejects s.value t.critical.value ∧
      t.decision = TestDecision.alternativeAccepted

/-- the final test score of this paper. -/
def conceptUnderstandingScore : WrittenTestScore :=
  { measures := "ability to understand mathematical concepts: restating a concept, classifying objects by properties according to the concept, and applying objects or algorithms in problem solving"
    form := "essay test given at the end of the teaching period"
    questions := 5
    scoring := "marked with an analytic rubric (Iryanti 2004) on indicators of concept understanding, then converted to a scale from 0 to 100"
    checked := "validated by a validator before use"
    lowest := 0
    highest := 100 }

/-- class VIII.2, taught with the quick on the draw technique. -/
def ranahBatahanClassVIII2 : TaughtGroup :=
  { label := "class VIII.2"
    role := "experimental class"
    teaching := "quick on the draw technique: a competition between groups to answer a set of question cards quickly, with steps modified by the researcher"
    size := 21 }

/-- class VIII.3, taught conventionally. -/
def ranahBatahanClassVIII3 : TaughtGroup :=
  { label := "class VIII.3"
    role := "control class"
    teaching := "conventional teaching, which the paper says is here teaching by the 2013 curriculum"
    size := 20 }

/-- the teaching experiment of this paper. -/
def ranahBatahanExperiment : TeachingExperiment :=
  { learners := "students of grade VIII"
    setting := "SMPN 1 Ranah Batahan, Pasaman Barat district, West Sumatra, Indonesia"
    design := "quasi-experiment, Randomized Control Group Only Design"
    population := "all students of grade VIII of the school, in 4 classes"
    allocation := "the experimental class and the control class were determined at random among the classes"
    timing := "stated as March, semester I, school year 2016/2017"
    groups := [ranahBatahanClassVIII2, ranahBatahanClassVIII3]
    outcome := conceptUnderstandingScore }

/-- the level of 95 % that the English abstract states for the t-test. -/
def ranahBatahanLevel95 : StatedTestLevel :=
  { value := ⟨95, 0⟩
    unit := "%"
    calledInPaper := some "degree of freedom"
    readAs := "confidence level: the Indonesian abstract and the Results text use the term for confidence level at this point, with the number missing from the text; a percentage is not a number of degrees of freedom" }

/-- the level of 0.05 stated in the decision criterion of the t-test. -/
def ranahBatahanLevel005 : StatedTestLevel :=
  { value := ⟨0.05, 2⟩
    unit := "none (a proportion)"
    calledInPaper := none
    readAs := "significance level; the symbol before the number is missing from the text" }

/-- Table 2, experimental class: final test scores. -/
def Rbda396bfa981d902 : Record TaughtGroupScoreSummary :=
  { value :=
      { experiment := ranahBatahanExperiment
        group := ranahBatahanClassVIII2
        n := 21
        lowest := ⟨33.33, 2⟩
        highest := ⟨100, 0⟩
        sum := ⟨1488.60, 2⟩
        mean := ⟨70.89, 2⟩
        sd := ⟨19.62, 2⟩
        variance := ⟨385.05, 2⟩
        origin := .thisPaper "Table 2 and Results text; mean also in the abstract" }
    intake := W4236960861_intake }

/-- Table 2, control class: final test scores. -/
def R5c113b10a025ddef : Record TaughtGroupScoreSummary :=
  { value :=
      { experiment := ranahBatahanExperiment
        group := ranahBatahanClassVIII3
        n := 20
        lowest := ⟨30, 0⟩
        highest := ⟨86.67, 2⟩
        sum := ⟨1155.57, 2⟩
        mean := ⟨57.78, 2⟩
        sd := ⟨22.97, 2⟩
        variance := ⟨527.63, 2⟩
        origin := .thisPaper "Table 2 and Results text; mean also in the abstract" }
    intake := W4236960861_intake }

/-- a row of Table 3 of this paper: one normality test on one class. -/
def ranahBatahanNormality (sample test : String) (statistic : PrintedNumber)
    (df : Nat) (p : PrintedNumber) : PValueTest TeachingExperiment :=
  { context := ranahBatahanExperiment
    sample := sample
    tested := "normal distribution of the final test scores"
    test := test
    statistic := statistic
    degreesOfFreedom := some df
    p := p
    software := some "SPSS"
    origin := ValueOrigin.thisPaper "Table 3" }

/-- Table 3, Kolmogorov-Smirnov test, experimental class. -/
def R6bcabde89da72448 : Record (PValueTest TeachingExperiment) :=
  { value := ranahBatahanNormality "experimental class, VIII.2"
      "Kolmogorov-Smirnov with Lilliefors significance correction"
      ⟨0.161, 3⟩ 21 ⟨0.165, 3⟩
    intake := W4236960861_intake }

/-- Table 3, Shapiro-Wilk test, experimental class. -/
def R57531295575611e1 : Record (PValueTest TeachingExperiment) :=
  { value := ranahBatahanNormality "experimental class, VIII.2"
      "Shapiro-Wilk" ⟨0.904, 3⟩ 21 ⟨0.092, 3⟩
    intake := W4236960861_intake }

/-- Table 3, Kolmogorov-Smirnov test, control class. -/
def R23cd64571c0d2cd7 : Record (PValueTest TeachingExperiment) :=
  { value := ranahBatahanNormality "control class, VIII.3"
      "Kolmogorov-Smirnov with Lilliefors significance correction"
      ⟨0.168, 3⟩ 20 ⟨0.143, 3⟩
    intake := W4236960861_intake }

/-- Table 3, Shapiro-Wilk test, control class. -/
def Rc50a26c3f05535f6 : Record (PValueTest TeachingExperiment) :=
  { value := ranahBatahanNormality "control class, VIII.3"
      "Shapiro-Wilk" ⟨0.916, 3⟩ 20 ⟨0.082, 3⟩
    intake := W4236960861_intake }

/-- the Results text gives other Kolmogorov-Smirnov significances than
    Table 3. -/
def R3386aa0ec8b2dadc : Record (FindingIn TeachingExperiment) :=
  { value :=
      { context := ranahBatahanExperiment
        subject := "significance levels of the Kolmogorov-Smirnov test on the final test scores of the experimental and control classes, as the text gives them"
        finding := "greater than 0.05, namely 0.161 and 0.168; Table 3 prints these two numbers as the statistics and gives 0.165 and 0.143 as the significances"
        origin := .thisPaper "Results text, normality test" }
    intake := W4236960861_intake }

/-- the manual Liliefors test on the experimental class. -/
def Rb15e6a1c9ed36b91 : Record (FindingIn TeachingExperiment) :=
  { value :=
      { context := ranahBatahanExperiment
        subject := "final test scores of the experimental class, Liliefors test by hand"
        finding := "normally distributed; the statistic, the critical value and the confidence level are missing from the text"
        origin := .thisPaper "Results text, normality test" }
    intake := W4236960861_intake }

/-- the manual Liliefors test on the control class. -/
def R1416c783629de932 : Record (FindingIn TeachingExperiment) :=
  { value :=
      { context := ranahBatahanExperiment
        subject := "final test scores of the control class, Liliefors test by hand"
        finding := "normally distributed; the statistic, the critical value and the confidence level are missing from the text"
        origin := .thisPaper "Results text, normality test" }
    intake := W4236960861_intake }

/-- the F test for equal variances of the two classes: critical value 2.16,
    variances reported as homogeneous. -/
def R62975fbc7b7a9ec2 : Record (CriticalValueTest TeachingExperiment) :=
  { value :=
      { context := ranahBatahanExperiment
        test := "F test for homogeneity of variance of the final test scores, by hand (Sudjana 2005)"
        nullHypothesis := "the two classes have homogeneous variances"
        alternative := "the two classes do not have homogeneous variances"
        statistic := none
        critical := ⟨2.16, 2⟩
        levels := []
        degreesOfFreedom := none
        rule := .rejectAbove
        decision := .nullAccepted
        origin := .thisPaper "Results text, homogeneity test" }
    intake := W4236960861_intake }

/-- the one-sided t-test on the final test scores: t = 1.97, critical value
    1.68, the research hypothesis reported as accepted. -/
def Rfce44ca21a4ae445 : Record (CriticalValueTest TeachingExperiment) :=
  { value :=
      { context := ranahBatahanExperiment
        test := "one-sided t-test for two groups with normal distributions and homogeneous variances, using the standard deviation of both groups together (Sudjana 2005)"
        nullHypothesis := "the formula is missing from the text; it is the hypothesis opposed to the alternative"
        alternative := "students taught with the quick on the draw technique have a better ability to understand mathematical concepts than students taught conventionally, in grade VIII of the school"
        statistic := some ⟨1.97, 2⟩
        critical := ⟨1.68, 2⟩
        levels := [ranahBatahanLevel95, ranahBatahanLevel005]
        degreesOfFreedom := none
        rule := .rejectAbove
        decision := .alternativeAccepted
        origin := .thisPaper "English abstract (1.97, 1.68 and 95 %); Results text, hypothesis test (1.97, 0.05 and the decision)" }
    intake := W4236960861_intake }

/-- 1.97 is higher than 1.68. -/
private theorem ranahBatahan_critical_lt : (1.68 : Rat) < 1.97 := by
  decide +kernel

/-- the claim: in the t-test the statistic was higher than the critical value
    (1.97 > 1.68), at the 95 % that the paper calls degree of freedom, so by
    the rule of the test the hypothesis is accepted. -/
theorem W4236960861_claim :
    (Rfce44ca21a4ae445.value.ExceedsCritical 1.97 1.68 ∧
    Rfce44ca21a4ae445.value.StatesLevel 95 "%" (some "degree of freedom") ∧
    Rfce44ca21a4ae445.value.AcceptsAlternative) ∧
    conceptUnderstandingScore.form = "essay test given at the end of the teaching period" :=
  ⟨(⟨⟨rfl, rfl, ranahBatahan_critical_lt⟩,
   ⟨ranahBatahanLevel95, List.Mem.head _, rfl, rfl, rfl⟩,
   ⟨⟨1.97, 2⟩, rfl, ranahBatahan_critical_lt, rfl⟩⟩), rfl⟩

end Organum
