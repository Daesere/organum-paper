import Organum.Core
import Organum.W2161813623

/-!
# W2552238753

What a retrospective series of large colorectal tumours reports about how
technically difficult endoscopic submucosal dissection (ESD) was at the
flexures, using the three measures of difficulty the paper chooses:
perforation, resection that is not en bloc, and dissection speed.
-/

namespace Organum

/-- how this file came in. -/
def W2552238753_intake : Intake :=
  { source := "sha256:69cfbd3de507ba412dbf54ceeaee6eb00c62264b139d1d0a11d8e73650a79669", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+4377b24f64e5", submitter := "organum-reader" }

/-- A series of lesions that were all treated with one procedure. Differs from
    `ArmedExperiment`, which has treatment arms allotted to units: here nothing
    is allotted, and groups are compared as they occurred. -/
structure TreatedLesionSeries where
  /-- where the series is reported. -/
  origin : ReportOrigin
  /-- where the lesions were treated. -/
  setting : String
  /-- the procedure all lesions received. -/
  procedure : String
  /-- which lesions the series holds. -/
  lesions : String
  /-- how the lesions were selected and the data gathered. -/
  selection : String
  /-- who performed the procedure. -/
  operators : String
  deriving Repr, DecidableEq

/-- The period over which a series was gathered and how many lesions it holds. -/
structure LesionSeriesAccrual where
  /-- the series. -/
  series : TreatedLesionSeries
  /-- the period, in words. -/
  period : String
  /-- the number of lesions. -/
  lesionCount : Nat

/-- How many lesions of a series have some feature. Differs from
    `ArmOutcomeCount`, which counts units of one arm of an experiment. -/
structure LesionFeatureCount where
  /-- the series. -/
  series : TreatedLesionSeries
  /-- the feature counted. -/
  feature : String
  /-- the number of lesions with the feature. -/
  withFeature : Nat
  /-- the number of lesions in the series. -/
  total : Nat

/-- Location of a colorectal tumour in four parts, where the flexures (the
    hepatic, splenic, sigmoid-descending and rectosigmoid junctions) are a part
    of their own. -/
inductive ColorectalTumourSite where
  /-- the rectum. -/
  | rectum
  /-- the left colon outside the flexures. -/
  | leftColon
  /-- the right colon outside the flexures. -/
  | rightColon
  /-- a flexure (junction). -/
  | flexure
  deriving Repr, DecidableEq

/-- Unfavourable yes-or-no outcomes of an endoscopic resection. -/
inductive UnfavourableResectionOutcome where
  /-- the wall was perforated. -/
  | perforation
  /-- the lesion was not removed in one piece. -/
  | notEnBloc
  deriving Repr, DecidableEq

/-- Whether a regression estimate comes from a model with one variable or with
    several. -/
inductive RegressionAdjustment where
  /-- one explanatory variable. -/
  | univariate
  /-- several variables; `others` names the other variables for which the
      source prints estimates in the same multivariate column. -/
  | multivariate (others : List String)
  deriving Repr, DecidableEq

/-- A reported odds ratio of an outcome in one group of a series relative to a
    reference group, with its confidence interval and P value as printed.
    Differs from `ArmContrast`, which holds a test statistic between arms of an
    experiment and no effect estimate. -/
structure GroupOddsRatio (A O : Type) where
  /-- the series. -/
  series : TreatedLesionSeries
  /-- the outcome whose odds are compared. -/
  outcome : O
  /-- the group. -/
  group : A
  /-- the reference group, whose odds ratio is one by definition. -/
  reference : A
  /-- whether other variables were in the model. -/
  adjustment : RegressionAdjustment
  /-- the statistical method. -/
  method : String
  /-- the odds ratio. -/
  oddsRatio : Rat
  /-- the confidence level of the interval, in percent. -/
  confidencePercent : Rat
  /-- the lower limit of the interval as printed. -/
  intervalLow : Rat
  /-- the upper limit of the interval as printed. -/
  intervalHigh : Rat
  /-- the P value. -/
  pValue : Rat

/-- The unit in which a source expresses how fast an area is dissected. The two
    run in opposite directions: more minutes per area is slower, more area per
    minute is faster. -/
inductive DissectionRateUnit where
  /-- minutes per square centimetre. -/
  | minutesPerSquareCm
  /-- square centimetres per minute. -/
  | squareCmPerMinute
  deriving Repr, DecidableEq

/-- A reported linear regression coefficient for the dissection speed in one
    group of a series relative to a reference group. Differs from
    `GroupOddsRatio`, which is for yes-or-no outcomes. -/
structure GroupDissectionRateSlope (A : Type) where
  /-- the series. -/
  series : TreatedLesionSeries
  /-- the unit of the speed the coefficient is for. -/
  unit : DissectionRateUnit
  /-- the group. -/
  group : A
  /-- the reference group. -/
  reference : A
  /-- whether other variables were in the model. -/
  adjustment : RegressionAdjustment
  /-- the statistical method. -/
  method : String
  /-- the coefficient (beta). -/
  slope : Rat
  /-- the standard error of the coefficient. -/
  standardError : Rat
  /-- the P value. -/
  pValue : Rat

/-- The coefficient puts the group on the slow side of its reference: more
    minutes per area, or less area per minute. -/
def GroupDissectionRateSlope.IsSlower {A : Type}
    (s : GroupDissectionRateSlope A) : Prop :=
  (s.unit = DissectionRateUnit.minutesPerSquareCm ∧ 0 < s.slope) ∨
  (s.unit = DissectionRateUnit.squareCmPerMinute ∧ s.slope < 0)

/-- In the series, resection was estimated to be technically more difficult in
    `group` than in `reference` on each of three measures: higher odds of
    perforation, higher odds of a resection that is not en bloc, and slower
    dissection. It speaks of the direction of the reported estimates only and
    sets no size and no significance level. -/
def EstimatedMoreDifficultResection {A : Type} (series : TreatedLesionSeries)
    (group reference : A)
    (perforation notEnBloc : GroupOddsRatio A UnfavourableResectionOutcome)
    (speed : GroupDissectionRateSlope A) : Prop :=
  (perforation.series = series ∧
    perforation.outcome = UnfavourableResectionOutcome.perforation ∧
    perforation.group = group ∧
    perforation.reference = reference ∧
    1 < perforation.oddsRatio) ∧
  (notEnBloc.series = series ∧
    notEnBloc.outcome = UnfavourableResectionOutcome.notEnBloc ∧
    notEnBloc.group = group ∧
    notEnBloc.reference = reference ∧
    1 < notEnBloc.oddsRatio) ∧
  (speed.series = series ∧
    speed.group = group ∧
    speed.reference = reference ∧
    speed.IsSlower)

/-- The paper's series of large colorectal tumours resected by ESD. -/
def largeColorectalEsdSeries : TreatedLesionSeries :=
  { origin := ReportOrigin.thisPaper
    setting := "endoscopic center of PLA Army General Hospital, Beijing, China"
    procedure := "endoscopic submucosal dissection (ESD)"
    lesions := "large colorectal tumours: elevated type, granular-type and nongranular-type laterally spreading tumours with a size above ten square centimetres according to the methods; the table comparing them with smaller tumours heads the same group with a size of at least four centimetres"
    selection := "consecutive tumours of patients referred for ESD, studied retrospectively from a database; lesions suggestive of deep submucosal invasion by magnification chromoendoscopy were excluded"
    operators := "two endoscopists experienced in colorectal ESD" }

/-- When the series was gathered and how many tumours it holds. -/
def R8f7992ff0d2a8be7 : Record LesionSeriesAccrual :=
  { value :=
      { series := largeColorectalEsdSeries
        period := "between October 2012 and January 2015"
        lesionCount := 36 }
    intake := W2552238753_intake }

/-- Tumours of the series located in a flexure. -/
def R2b1b9f7224601a79 : Record LesionFeatureCount :=
  { value :=
      { series := largeColorectalEsdSeries
        feature := "located in a flexure"
        withFeature := 8
        total := 36 }
    intake := W2552238753_intake }

/-- Tumours of the series located in the rectum, the reference location. -/
def R026636da0d8cb351 : Record LesionFeatureCount :=
  { value :=
      { series := largeColorectalEsdSeries
        feature := "located in the rectum"
        withFeature := 21
        total := 36 }
    intake := W2552238753_intake }

/-- Perforations in the whole series, over all locations. -/
def R098795f1044454bd : Record LesionFeatureCount :=
  { value :=
      { series := largeColorectalEsdSeries
        feature := "perforation"
        withFeature := 4
        total := 36 }
    intake := W2552238753_intake }

/-- En bloc resections in the whole series, over all locations. -/
def Rb75ea55a77306f44 : Record LesionFeatureCount :=
  { value :=
      { series := largeColorectalEsdSeries
        feature := "en bloc resection, the lesion dissected in one piece"
        withFeature := 30
        total := 36 }
    intake := W2552238753_intake }

/-- Perforation, flexure relative to rectum, univariate. -/
def R45bc728242b0c053 : Record (GroupOddsRatio ColorectalTumourSite UnfavourableResectionOutcome) :=
  { value :=
      { series := largeColorectalEsdSeries
        outcome := UnfavourableResectionOutcome.perforation
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.univariate
        method := "logistic regression"
        oddsRatio := 1.76
        confidencePercent := 95
        intervalLow := 0.05
        intervalHigh := 2.60
        pValue := 0.01 }
    intake := W2552238753_intake }

/-- Perforation, flexure relative to rectum, multivariate. The printed interval
    contains one although the printed P value is small; both are kept as
    printed. -/
def Re363289bde56f845 : Record (GroupOddsRatio ColorectalTumourSite UnfavourableResectionOutcome) :=
  { value :=
      { series := largeColorectalEsdSeries
        outcome := UnfavourableResectionOutcome.perforation
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.multivariate ["tumour size", "histology"]
        method := "logistic regression"
        oddsRatio := 4.55
        confidencePercent := 95
        intervalLow := 0.09
        intervalHigh := 6.25
        pValue := 0.02 }
    intake := W2552238753_intake }

/-- Resection that is not en bloc, flexure relative to rectum, univariate. The
    table is titled for en bloc resection; the text says the odds ratios for
    the flexure are for resection that is not en bloc. -/
def Rb1c21e3ec4af2a66 : Record (GroupOddsRatio ColorectalTumourSite UnfavourableResectionOutcome) :=
  { value :=
      { series := largeColorectalEsdSeries
        outcome := UnfavourableResectionOutcome.notEnBloc
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.univariate
        method := "logistic regression"
        oddsRatio := 4
        confidencePercent := 95
        intervalLow := 1.34
        intervalHigh := 11.96
        pValue := 0.01 }
    intake := W2552238753_intake }

/-- Resection that is not en bloc, flexure relative to rectum, multivariate.
    The rectum is printed as the reference in the univariate column only. The
    printed interval contains one although the printed P value is small; both
    are kept as printed. -/
def Rf26119f2a0000f2a : Record (GroupOddsRatio ColorectalTumourSite UnfavourableResectionOutcome) :=
  { value :=
      { series := largeColorectalEsdSeries
        outcome := UnfavourableResectionOutcome.notEnBloc
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.multivariate ["tumour size", "histology"]
        method := "logistic regression"
        oddsRatio := 4.94
        confidencePercent := 95
        intervalLow := 0.10
        intervalHigh := 9.45
        pValue := 0.04 }
    intake := W2552238753_intake }

/-- Dissection speed, flexure relative to rectum, univariate, read in minutes
    per area, the unit the methods give for dissection speed. -/
def R1f9de0aa1a851923 : Record (GroupDissectionRateSlope ColorectalTumourSite) :=
  { value :=
      { series := largeColorectalEsdSeries
        unit := DissectionRateUnit.minutesPerSquareCm
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.univariate
        method := "linear regression"
        slope := 1.081
        standardError := 0.062
        pValue := 0.036 }
    intake := W2552238753_intake }

/-- Dissection speed, flexure relative to rectum, multivariate, read in minutes
    per area, the unit the methods give for dissection speed. The paper reads
    positive coefficients this way, as slow dissection. -/
def R3a17b60dce287833 : Record (GroupDissectionRateSlope ColorectalTumourSite) :=
  { value :=
      { series := largeColorectalEsdSeries
        unit := DissectionRateUnit.minutesPerSquareCm
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.multivariate ["tumour size", "histology"]
        method := "linear regression"
        slope := 1.753
        standardError := 0.054
        pValue := 0.008 }
    intake := W2552238753_intake }

/-- The same univariate coefficient in the other reading: area per minute, as
    the methods' calculation and one table heading have it. -/
def R1f25b5b28ff59390 : Record (GroupDissectionRateSlope ColorectalTumourSite) :=
  { value :=
      { series := largeColorectalEsdSeries
        unit := DissectionRateUnit.squareCmPerMinute
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.univariate
        method := "linear regression"
        slope := 1.081
        standardError := 0.062
        pValue := 0.036 }
    intake := W2552238753_intake }

/-- The same multivariate coefficient in the other reading: area per minute, as
    the methods' calculation and one table heading have it. In this reading a
    positive coefficient would mean faster dissection. -/
def Rd3c64a0b1d320a31 : Record (GroupDissectionRateSlope ColorectalTumourSite) :=
  { value :=
      { series := largeColorectalEsdSeries
        unit := DissectionRateUnit.squareCmPerMinute
        group := ColorectalTumourSite.flexure
        reference := ColorectalTumourSite.rectum
        adjustment := RegressionAdjustment.multivariate ["tumour size", "histology"]
        method := "linear regression"
        slope := 1.753
        standardError := 0.054
        pValue := 0.008 }
    intake := W2552238753_intake }

/-- The claim: for resecting large colorectal tumours, ESD was technically more
    demanding in flexures. The paper measures technical difficulty by
    perforation, en bloc resection and dissection speed, and compares locations
    with the rectum. Its multivariate estimates for the flexures point to more
    difficulty on all three. The speed is taken in minutes per area, the unit
    the methods give and the direction in which the paper reads its
    coefficients; in the other recorded reading, area per minute, the speed
    coefficient would point the other way. Only the direction of the estimates
    is asserted: the paper states no significance level, and the printed
    intervals of both odds ratios contain one. -/
theorem W2552238753_claim :
    EstimatedMoreDifficultResection largeColorectalEsdSeries
      ColorectalTumourSite.flexure ColorectalTumourSite.rectum
      Re363289bde56f845.value Rf26119f2a0000f2a.value R3a17b60dce287833.value := by
  unfold EstimatedMoreDifficultResection
  refine ⟨⟨rfl, rfl, rfl, rfl, ?_⟩, ⟨rfl, rfl, rfl, rfl, ?_⟩,
    ⟨rfl, rfl, rfl, Or.inl ⟨rfl, ?_⟩⟩⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel

end Organum
