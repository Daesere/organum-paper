import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W2552238753_intake : Intake :=
  { source := "sha256:69cfbd3de507ba412dbf54ceeaee6eb00c62264b139d1d0a11d8e73650a79669", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+71d2a0fe90bf", submitter := "organum-reader" }

/-- the part of the large bowel in which a lesion lies, in four classes. `flexure`
    covers the bends and junctions (hepatic, splenic, sigmoid-descending and
    rectosigmoid), which are then not counted under the other three. -/
inductive ColorectalSite where
  | rectum
  | leftColon
  | rightColon
  | flexure
  deriving DecidableEq, Repr

/-- outcomes of an endoscopic resection by which its difficulty can be measured.
    `nonEnBlocResection` is failure to remove the lesion in one piece.
    `dissectionSpeed` names the quantity only; whether a larger value means slower
    or faster is given by a source (see `CoefficientSignReading`). -/
inductive ResectionOutcome where
  | perforation
  | nonEnBlocResection
  | dissectionSpeed
  deriving DecidableEq, Repr

/-- the scale on which a regression reports the effect of a factor level against
    the reference level. -/
inductive RegressionEffectScale where
  | oddsRatio
  | linearCoefficient
  deriving DecidableEq, Repr

/-- the value that means no difference from the reference level: one for an odds
    ratio, zero for a linear coefficient. -/
def RegressionEffectScale.noEffect : RegressionEffectScale → Rat
  | .oddsRatio         => 1
  | .linearCoefficient => 0

/-- how the uncertainty of an estimate is printed: a confidence interval with its
    level in percent, or a standard error. Bounds are kept as printed, even if they
    do not fit the estimate. -/
inductive EffectUncertainty where
  | confidenceInterval (level lower upper : Rat)
  | standardError (se : Rat)

/-- one effect estimate of a regression as printed, with its uncertainty and p value.
    Unlike `StatedAmount`, it is an estimate against a reference level. -/
structure RegressionEffect where
  estimate    : Rat
  uncertainty : EffectUncertainty
  pValue      : Rat

/-- whether a regression considers one factor alone or several together. -/
inductive RegressionAdjustment where
  | univariate
  | multivariate
  deriving DecidableEq, Repr

/-- the effects of the levels of one factor on one outcome, as reported from a
    regression. `levels` lists the levels other than the reference; a level is paired
    with `none` when the source prints no estimate for it. Unlike `BatteryComparison`,
    every entry is relative to the reference level. -/
structure FactorRegression (ω α : Type) where
  outcome    : ω
  factor     : String
  reference  : α
  scale      : RegressionEffectScale
  adjustment : RegressionAdjustment
  levels     : List (α × Option RegressionEffect)
  method     : String
  sample     : String
  source     : StatedSource

/-- the outcomes a study chose as its measures of something, with what it counts as
    the favourable result on them. -/
structure OutcomeMeasureChoice (ω : Type) where
  purpose    : String
  measures   : List ω
  favourable : List String
  source     : StatedSource

/-- the two ways a pace of work on an area can be expressed. -/
inductive PaceQuantity where
  | timePerArea
  | areaPerTime
  deriving DecidableEq, Repr

/-- what a source says a reported pace is, with the unit it prints. -/
structure PaceDefinition where
  subject  : String
  quantity : PaceQuantity
  unit     : String
  source   : StatedSource

/-- direction of a change of pace. -/
inductive PaceDirection where
  | slower
  | faster
  deriving DecidableEq, Repr

/-- how a source itself words positive regression coefficients for a pace, with the
    coefficients it words so. Unlike `PaceDefinition`, it is about the reading of the
    coefficients and not about the definition of the quantity. -/
structure CoefficientSignReading where
  outcome       : ResectionOutcome
  positiveMeans : PaceDirection
  wordedFor     : List (String × Rat)
  source        : StatedSource

/-- how many members of a sample fall in each class, with the printed percentage. -/
structure ClassCounts (α : Type) where
  total   : Nat
  classes : List (α × Nat × Rat)
  sample  : String
  source  : StatedSource

/-- the outcomes chosen as variables of technical difficulty. -/
def Re5ad7d3431c75645 : Record (OutcomeMeasureChoice ResectionOutcome) :=
  { value :=
      { purpose := "technical difficulty of endoscopic submucosal dissection of large colorectal tumors"
        measures := [.dissectionSpeed, .perforation, .nonEnBlocResection]
        favourable := ["a quicker procedure", "removal in one piece", "absence of perforation"]
        source :=
          { place := "Materials and Methods, variables for technical difficulty"
            cited := [9]
            obtained := "chosen by the authors, following the cited method with slight modification" } }
    intake := W2552238753_intake }

/-- where the resected tumors lay. -/
def R8fb6d7120780dbae : Record (ClassCounts ColorectalSite) :=
  { value :=
      { total := 36
        classes :=
          [ (.rectum, 21, 58.3),
            (.leftColon, 1, 2.8),
            (.rightColon, 6, 16.7),
            (.flexure, 8, 22.2) ]
        sample := "consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital; retrospective"
        source :=
          { place := "table of characteristics of the colorectal tumors"
            cited := []
            obtained := "counted from the hospital database; percentages as printed" } }
    intake := W2552238753_intake }

/-- tumor location and perforation, multivariate analysis. -/
def R1a63bf0a98404165 : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .perforation
        factor := "tumor location"
        reference := .rectum
        scale := .oddsRatio
        adjustment := .multivariate
        levels :=
          [ (.leftColon, some { estimate := 2.66, uncertainty := .confidenceInterval 95 0.5 20.18, pValue := 0.12 }),
            (.rightColon, some { estimate := 0.207, uncertainty := .confidenceInterval 95 0.02 1.88, pValue := 0.33 }),
            (.flexure, some { estimate := 4.55, uncertainty := .confidenceInterval 95 0.09 6.25, pValue := 0.02 }) ]
        method := "logistic regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for perforation"
            cited := []
            obtained := "computed by the authors; tumor size and histology also have multivariate values in the table" } }
    intake := W2552238753_intake }

/-- tumor location and perforation, univariate analysis. -/
def R1e524f94c4139b5f : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .perforation
        factor := "tumor location"
        reference := .rectum
        scale := .oddsRatio
        adjustment := .univariate
        levels :=
          [ (.leftColon, some { estimate := 0.911, uncertainty := .confidenceInterval 95 0.93 1.16, pValue := 0.57 }),
            (.rightColon, some { estimate := 0.143, uncertainty := .confidenceInterval 95 0.02 1.16, pValue := 0.07 }),
            (.flexure, some { estimate := 1.76, uncertainty := .confidenceInterval 95 0.05 2.60, pValue := 0.01 }) ]
        method := "logistic regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for perforation"
            cited := []
            obtained := "computed by the authors" } }
    intake := W2552238753_intake }

/-- tumor location and failure of en bloc resection, multivariate analysis. -/
def Rc0244f67962af2bb : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .nonEnBlocResection
        factor := "tumor location"
        reference := .rectum
        scale := .oddsRatio
        adjustment := .multivariate
        levels :=
          [ (.leftColon, none),
            (.rightColon, some { estimate := 0.97, uncertainty := .confidenceInterval 95 0.06 36.19, pValue := 0.98 }),
            (.flexure, some { estimate := 4.94, uncertainty := .confidenceInterval 95 0.10 9.45, pValue := 0.04 }) ]
        method := "logistic regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for en bloc resection"
            cited := []
            obtained := "computed by the authors; the table title names en bloc resection and the text gives the odds ratio as one for non en bloc resection; the reference value is printed in the univariate column only; tumor size and histology also have multivariate values" } }
    intake := W2552238753_intake }

/-- tumor location and failure of en bloc resection, univariate analysis. -/
def R1c8b819466a7c9df : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .nonEnBlocResection
        factor := "tumor location"
        reference := .rectum
        scale := .oddsRatio
        adjustment := .univariate
        levels :=
          [ (.leftColon, some { estimate := 7, uncertainty := .confidenceInterval 95 0.82 56.89, pValue := 0.07 }),
            (.rightColon, some { estimate := 2, uncertainty := .confidenceInterval 95 0.37 10.91, pValue := 0.42 }),
            (.flexure, some { estimate := 4, uncertainty := .confidenceInterval 95 1.34 11.96, pValue := 0.01 }) ]
        method := "logistic regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for en bloc resection"
            cited := []
            obtained := "computed by the authors; the table title names en bloc resection and the text gives the multivariate odds ratio from this table as one for non en bloc resection" } }
    intake := W2552238753_intake }

/-- tumor location and dissection speed, multivariate analysis. -/
def R28a8050a1b315231 : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .dissectionSpeed
        factor := "tumor location"
        reference := .rectum
        scale := .linearCoefficient
        adjustment := .multivariate
        levels :=
          [ (.leftColon, some { estimate := -0.291, uncertainty := .standardError 0.132, pValue := 0.200 }),
            (.rightColon, some { estimate := -0.031, uncertainty := .standardError 0.060, pValue := 0.616 }),
            (.flexure, some { estimate := 1.753, uncertainty := .standardError 0.054, pValue := 0.008 }) ]
        method := "linear regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for procedure speed"
            cited := []
            obtained := "computed by the authors; the table gives no unit for the coefficients; tumor size and histology also have multivariate values" } }
    intake := W2552238753_intake }

/-- tumor location and dissection speed, univariate analysis. -/
def R7529d6b822b3ca69 : Record (FactorRegression ResectionOutcome ColorectalSite) :=
  { value :=
      { outcome := .dissectionSpeed
        factor := "tumor location"
        reference := .rectum
        scale := .linearCoefficient
        adjustment := .univariate
        levels :=
          [ (.leftColon, some { estimate := -0.094, uncertainty := .standardError 0.168, pValue := 0.580 }),
            (.rightColon, some { estimate := -0.149, uncertainty := .standardError 0.07, pValue := 0.039 }),
            (.flexure, some { estimate := 1.081, uncertainty := .standardError 0.062, pValue := 0.036 }) ]
        method := "linear regression"
        sample := "36 consecutive colorectal tumors larger than 10 cm2 resected by endoscopic submucosal dissection at one hospital, October 2012 to January 2015; retrospective"
        source :=
          { place := "table on prediction of technical difficulty for procedure speed"
            cited := []
            obtained := "computed by the authors; the table gives no unit for the coefficients" } }
    intake := W2552238753_intake }

/-- the paper words positive coefficients for dissection speed as slowness. -/
def Rb24a04fc39ba6237 : Record CoefficientSignReading :=
  { value :=
      { outcome := .dissectionSpeed
        positiveMeans := .slower
        wordedFor :=
          [ ("adenocarcinoma with submucosal invasion", 0.605),
            ("tumor size", 0.003) ]
        source :=
          { place := "Results, factors for technical difficulty"
            cited := []
            obtained := "the authors' wording of their linear regression results" } }
    intake := W2552238753_intake }

/-- first reading of dissection speed: time per area. -/
def R4a19ff800a3b83a3 : Record PaceDefinition :=
  { value :=
      { subject := "dissection speed, also called procedure speed"
        quantity := .timePerArea
        unit := "min/cm2"
        source :=
          { place := "Materials and Methods, variables for technical difficulty, and the table of outcomes"
            cited := []
            obtained := "unit printed with the quantity; conflicts with the calculation stated in the same section" } }
    intake := W2552238753_intake }

/-- second reading of dissection speed: area per time. -/
def Rca1452eef7ab15d6 : Record PaceDefinition :=
  { value :=
      { subject := "dissection speed, also called procedure speed"
        quantity := .areaPerTime
        unit := "cm2/min"
        source :=
          { place := "Materials and Methods, variables for technical difficulty, and the table comparing large size and conventional dissection"
            cited := []
            obtained := "calculation stated in the methods and unit printed in the comparison table; conflicts with the unit printed elsewhere" } }
    intake := W2552238753_intake }

/-- the estimate reported for a level other than the reference, if there is one. -/
def FactorRegression.estimateAt {ω α : Type} [DecidableEq α]
    (r : FactorRegression ω α) (a : α) : Option Rat :=
  match r.levels.find? (fun e => decide (e.1 = a)) with
  | some (_, some x) => some x.estimate
  | _ => none

/-- `x` lies beyond `y` in the given direction: above it if `up`, below it if not. -/
def liesBeyond (up : Bool) (x y : Rat) : Bool :=
  if up then decide (y < x) else decide (x < y)

/-- the estimate for a level lies, in the given direction, beyond the reference level
    and beyond every other level for which the regression reports an estimate. It
    compares estimates and is not a test of significance. -/
def FactorRegression.exceedsOthersAt {ω α : Type} [DecidableEq α]
    (r : FactorRegression ω α) (up : Bool) (a : α) : Bool :=
  match r.estimateAt a with
  | none => false
  | some x =>
    liesBeyond up x r.scale.noEffect &&
      r.levels.all (fun e =>
        decide (e.1 = a) ||
          (match e.2 with
           | none => true
           | some y => liesBeyond up x y.estimate))

/-- whether a larger effect on an outcome means a harder resection. Perforation and
    failure of en bloc resection are themselves the unfavourable results; for
    dissection speed it depends on the source's reading of a positive coefficient. -/
def ResectionOutcome.largerIsHarder (reading : CoefficientSignReading) :
    ResectionOutcome → Bool
  | .perforation        => true
  | .nonEnBlocResection => true
  | .dissectionSpeed    => decide (reading.positiveMeans = .slower)

/-- resection is more technically demanding at a site than at the other sites: on
    every outcome chosen as a measure of difficulty, one of the given regressions
    puts the site on the harder side of the reference site and of every other site
    with a reported estimate. -/
def MoreDemandingAt (site : ColorectalSite)
    (choice : OutcomeMeasureChoice ResectionOutcome)
    (reading : CoefficientSignReading)
    (regressions : List (FactorRegression ResectionOutcome ColorectalSite)) : Prop :=
  choice.measures.all (fun m =>
    regressions.any (fun r =>
      decide (r.outcome = m) &&
        r.exceedsOthersAt (m.largerIsHarder reading) site)) = true

/-- ESD was more technically demanding in flexures for resecting large colorectal
    tumors: on each of the paper's three measures of difficulty, its multivariate
    estimate for flexures is on the harder side of the rectum and of every other
    location with a multivariate estimate (none is printed for the left colon in the
    analysis of en bloc resection). The direction for dissection speed follows the
    paper's own wording of positive coefficients as slowness; its two conflicting
    definitions of that speed are both recorded. The theorem compares the reported
    estimates and asserts nothing about their significance, for which the paper
    states no level. -/
theorem W2552238753_claim :
    MoreDemandingAt .flexure Re5ad7d3431c75645.value Rb24a04fc39ba6237.value
      [R1a63bf0a98404165.value, Rc0244f67962af2bb.value, R28a8050a1b315231.value] := by
  unfold MoreDemandingAt
  decide +kernel

end Organum
