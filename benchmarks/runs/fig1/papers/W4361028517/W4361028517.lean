import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4361028517_intake : Intake :=
  { source := "sha256:6c197e5d668e37fd8593ee33f671d5f69a72e9e4be752f10bb67285e2d15c4e4", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+39cbffa9fbca", submitter := "organum-reader" }

/-!
Claim of this paper with no theorem (claim 3):

Claim 3: The model substantially explains 89.75% of the various competencies that must be
mastered by architectural engineering graduates and suitable for use in Indonesia and other
countries.
The paper names no quantity of which 89.75% is the value. It reports no explained variance,
no R-squared and no computation that gives the figure. The figure is printed next to the two
NFI values, but the paper does not say it is derived from them, and it gives no test for
"suitable for use in Indonesia and other countries". The survey covers Indonesia only.
-/

/-- The mark a table prints in place of a p-value. No library word covers printed
    significance marks. The closest words, the library's profit and heritability records,
    hold numbers rather than marks. `tripleStar` is the mark `***`. -/
inductive SignificanceStars where
  /-- the mark `***`. -/
  | tripleStar
  deriving DecidableEq, Repr

/-- What a paper states that a significance mark means: the p-value is below a bound.
    It differs from a printed p-value because only the bound is given. -/
structure SignificanceStarsLegend where
  /-- the mark. -/
  mark : SignificanceStars
  /-- the bound the p-value is stated to be below. -/
  pValueBelow : Rat
  /-- where the legend comes from. -/
  source : String
  deriving Repr

/-- One item row of a confirmatory factor analysis validity table that reports a first-order
    and a second-order measurement model. No library word covers factor-analysis item
    statistics. The nearest library word, `UnivariateAnimalModelEstimate`, holds variance
    components, not loadings and t-values. `none` stands where the table prints nothing. -/
structure CfaItemValidityRow where
  /-- the item code as printed. -/
  item : String
  /-- the value printed in the column headed Estimate under construct validity.
      It is printed only for the item whose t-value and p-value are blank. -/
  referenceEstimate : Option Rat
  /-- first-order model t-value. -/
  firstOrderT : Option Rat
  /-- first-order model p-value mark. -/
  firstOrderP : Option SignificanceStars
  /-- second-order model t-value. -/
  secondOrderT : Option Rat
  /-- second-order model p-value mark. -/
  secondOrderP : Option SignificanceStars
  /-- first-order standard loading estimate (gamma), in the convergent validity columns. -/
  firstOrderLoading : Rat
  /-- second-order standard loading estimate (gamma), in the convergent validity columns. -/
  secondOrderLoading : Rat
  /-- the study and analysis the row comes from. -/
  study : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The family under which a goodness-of-fit index is listed in a structural equation
    model fit table. -/
inductive FitMeasureFamily where
  /-- absolute fit measures. -/
  | absolute
  /-- incremental fit measures. -/
  | incremental
  /-- parsimonious fit measures. -/
  | parsimonious
  deriving DecidableEq, Repr

/-- The threshold a fit table prints for a goodness-of-fit index. -/
inductive FitIndexThreshold where
  /-- the index should be at least the value. -/
  | atLeast (v : Rat)
  /-- the index should be at most the value. -/
  | atMost (v : Rat)
  /-- the index should be above the value. -/
  | above (v : Rat)
  deriving DecidableEq, Repr

/-- The grade a fit table prints for an index output. The table codes good fit as 1 and
    marginal fit as 2. The grade is kept as printed, separately from the threshold. -/
inductive FitIndexGrade where
  /-- printed code 1, good fit. -/
  | goodFit
  /-- printed code 2, marginal fit. -/
  | marginalFit
  deriving DecidableEq, Repr

/-- One row of a goodness-of-fit table for a first-order and a second-order CFA model:
    the index, its threshold, and each model's output and printed grade. No library word
    covers model-fit indices. -/
structure CfaFitIndexRow where
  /-- the family the index is listed under. -/
  family : FitMeasureFamily
  /-- the index name as printed. -/
  index : String
  /-- the threshold printed for the index. -/
  threshold : FitIndexThreshold
  /-- first-order model output. -/
  firstOrderOutput : Rat
  /-- grade printed for the first-order output. -/
  firstOrderGrade : FitIndexGrade
  /-- second-order model output. -/
  secondOrderOutput : Rat
  /-- grade printed for the second-order output. -/
  secondOrderGrade : FitIndexGrade
  /-- the study and analysis the row comes from. -/
  study : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The study behind the validity table. -/
def W4361028517_table2Study : String :=
  "validity test of the first-order and second-order CFA evaluation models of architectural engineering competency, CB-SEM in Amos, survey of vocational education teachers and construction industry practitioners and trainers in Indonesia"

/-- The study behind the fit table. -/
def W4361028517_table1Study : String :=
  "goodness of fit of the first-order and second-order CFA evaluation models of architectural engineering competency, CB-SEM in Amos, survey of vocational education teachers and construction industry practitioners and trainers in Indonesia"

/-- Where this paper's figures come from. -/
def W4361028517_source : String := "this paper, computed by the authors"

/-- Legend of the significance mark. -/
def Rde2bbb85ff20dbb4 : Record SignificanceStarsLegend :=
  { value :=
      { mark := .tripleStar, pValueBelow := 0.001, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KU1. -/
def R187328ce53c6cb05 : Record CfaItemValidityRow :=
  { value :=
      { item := "KU1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.521,
        secondOrderLoading := 0.500, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KU2. -/
def R943ab4abe08ed71d : Record CfaItemValidityRow :=
  { value :=
      { item := "KU2", referenceEstimate := none, firstOrderT := some 5.902,
        firstOrderP := some .tripleStar, secondOrderT := some 5.543,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.500,
        secondOrderLoading := 0.529, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KU3. -/
def Reb16e32ca669bf0f : Record CfaItemValidityRow :=
  { value :=
      { item := "KU3", referenceEstimate := none, firstOrderT := some 4.109,
        firstOrderP := some .tripleStar, secondOrderT := some 5.922,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.574,
        secondOrderLoading := 0.603, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row GT1. -/
def Ra4fb6d0743e720ab : Record CfaItemValidityRow :=
  { value :=
      { item := "GT1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.736,
        secondOrderLoading := 0.763, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row GT2. -/
def R357a1eb76cece930 : Record CfaItemValidityRow :=
  { value :=
      { item := "GT2", referenceEstimate := none, firstOrderT := some 6.880,
        firstOrderP := some .tripleStar, secondOrderT := some 8.191,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.816,
        secondOrderLoading := 0.785, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row MT1. -/
def Re1497f9f5905ef33 : Record CfaItemValidityRow :=
  { value :=
      { item := "MT1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.500,
        secondOrderLoading := 0.613, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row MT2. -/
def Rafa33b11d7f983f6 : Record CfaItemValidityRow :=
  { value :=
      { item := "MT2", referenceEstimate := none, firstOrderT := some 5.544,
        firstOrderP := some .tripleStar, secondOrderT := some 8.372,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.665,
        secondOrderLoading := 0.660, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row MT3. -/
def R48564c1f00087515 : Record CfaItemValidityRow :=
  { value :=
      { item := "MT3", referenceEstimate := none, firstOrderT := some 5.765,
        firstOrderP := some .tripleStar, secondOrderT := some 9.608,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.781,
        secondOrderLoading := 0.766, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row DKB1. -/
def Rf6e7472cb807a988 : Record CfaItemValidityRow :=
  { value :=
      { item := "DKB1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.890,
        secondOrderLoading := 0.977, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row DKB2. -/
def Rde981e1938ee8217 : Record CfaItemValidityRow :=
  { value :=
      { item := "DKB2", referenceEstimate := none, firstOrderT := some 13.767,
        firstOrderP := some .tripleStar, secondOrderT := some 14.018,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.865,
        secondOrderLoading := 0.886, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row DKB3. -/
def Rb6ca3c074ae8fdc4 : Record CfaItemValidityRow :=
  { value :=
      { item := "DKB3", referenceEstimate := none, firstOrderT := some 10.069,
        firstOrderP := some .tripleStar, secondOrderT := some 13.459,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.658,
        secondOrderLoading := 0.826, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row TPTP1. -/
def Rf6c9ca91b5eedf14 : Record CfaItemValidityRow :=
  { value :=
      { item := "TPTP1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.560,
        secondOrderLoading := 0.500, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row TPTP2. -/
def R5cc2a8370355f920 : Record CfaItemValidityRow :=
  { value :=
      { item := "TPTP2", referenceEstimate := none, firstOrderT := some 7.731,
        firstOrderP := some .tripleStar, secondOrderT := some 10.602,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.854,
        secondOrderLoading := 0.783, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row TPTP3. -/
def R86260ad78e4e60de : Record CfaItemValidityRow :=
  { value :=
      { item := "TPTP3", referenceEstimate := none, firstOrderT := some 7.960,
        firstOrderP := some .tripleStar, secondOrderT := some 10.414,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.760,
        secondOrderLoading := 0.762, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row APLPIG1. -/
def R0c7126ee6aa3a79f : Record CfaItemValidityRow :=
  { value :=
      { item := "APLPIG1", referenceEstimate := some 1.000, firstOrderT := none,
        firstOrderP := none, secondOrderT := none, secondOrderP := none,
        firstOrderLoading := 0.755, secondOrderLoading := 0.752,
        study := W4361028517_table2Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row APLPIG2. -/
def R4ded3500d060a745 : Record CfaItemValidityRow :=
  { value :=
      { item := "APLPIG2", referenceEstimate := none, firstOrderT := some 7.626,
        firstOrderP := some .tripleStar, secondOrderT := some 9.805,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.784,
        secondOrderLoading := 0.693, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row APLPIG3. -/
def Rea58f49e20430da9 : Record CfaItemValidityRow :=
  { value :=
      { item := "APLPIG3", referenceEstimate := none, firstOrderT := some 9.858,
        firstOrderP := some .tripleStar, secondOrderT := some 10.324,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.727,
        secondOrderLoading := 0.730, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row APLPIG4. -/
def R520aa56a9585d3a8 : Record CfaItemValidityRow :=
  { value :=
      { item := "APLPIG4", referenceEstimate := none, firstOrderT := some 10.426,
        firstOrderP := some .tripleStar, secondOrderT := some 10.907,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.767,
        secondOrderLoading := 0.763, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KJJ2. -/
def Rc5e0351528c739b1 : Record CfaItemValidityRow :=
  { value :=
      { item := "KJJ2", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.813,
        secondOrderLoading := 0.516, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KJJ3. -/
def R20ab57e81e516624 : Record CfaItemValidityRow :=
  { value :=
      { item := "KJJ3", referenceEstimate := none, firstOrderT := some 10.256,
        firstOrderP := some .tripleStar, secondOrderT := some 9.719,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.754,
        secondOrderLoading := 0.777, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KJJ4. -/
def Rb815d9ad4525f181 : Record CfaItemValidityRow :=
  { value :=
      { item := "KJJ4", referenceEstimate := none, firstOrderT := some 10.073,
        firstOrderP := some .tripleStar, secondOrderT := some 8.607,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.751,
        secondOrderLoading := 0.818, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row EBK2. -/
def R434ebc2797cd0aec : Record CfaItemValidityRow :=
  { value :=
      { item := "EBK2", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.636,
        secondOrderLoading := 0.500, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row EBK3. -/
def Re4e7cacbbf43a2a0 : Record CfaItemValidityRow :=
  { value :=
      { item := "EBK3", referenceEstimate := none, firstOrderT := some 10.498,
        firstOrderP := some .tripleStar, secondOrderT := some 7.578,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.577,
        secondOrderLoading := 1.000, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row EBK4. -/
def Rd1cc411411a29b3f : Record CfaItemValidityRow :=
  { value :=
      { item := "EBK4", referenceEstimate := none, firstOrderT := some 10.119,
        firstOrderP := some .tripleStar, secondOrderT := some 7.630,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.798,
        secondOrderLoading := 0.629, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KUG1. -/
def Rf076265720261984 : Record CfaItemValidityRow :=
  { value :=
      { item := "KUG1", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.713,
        secondOrderLoading := 0.229, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KUG2. -/
def R91fe67977aa9e6c3 : Record CfaItemValidityRow :=
  { value :=
      { item := "KUG2", referenceEstimate := none, firstOrderT := some 6.181,
        firstOrderP := some .tripleStar, secondOrderT := some 4.910,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.831,
        secondOrderLoading := 0.701, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row KUG3. -/
def R1558ce904910ae7b : Record CfaItemValidityRow :=
  { value :=
      { item := "KUG3", referenceEstimate := none, firstOrderT := some 7.536,
        firstOrderP := some .tripleStar, secondOrderT := some 4.981,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.824,
        secondOrderLoading := 0.815, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row PKK2. -/
def Rca11ae01a4aeee7d : Record CfaItemValidityRow :=
  { value :=
      { item := "PKK2", referenceEstimate := some 1.000, firstOrderT := none, firstOrderP := none,
        secondOrderT := none, secondOrderP := none, firstOrderLoading := 0.808,
        secondOrderLoading := 0.500, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row PKK3. -/
def Rd084b33499c83e43 : Record CfaItemValidityRow :=
  { value :=
      { item := "PKK3", referenceEstimate := none, firstOrderT := some 10.867,
        firstOrderP := some .tripleStar, secondOrderT := some 10.050,
        secondOrderP := some .tripleStar, firstOrderLoading := 1.000,
        secondOrderLoading := 0.814, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Validity row PKK4. -/
def R765c432659319203 : Record CfaItemValidityRow :=
  { value :=
      { item := "PKK4", referenceEstimate := none, firstOrderT := some 10.283,
        firstOrderP := some .tripleStar, secondOrderT := some 9.938,
        secondOrderP := some .tripleStar, firstOrderLoading := 0.723,
        secondOrderLoading := 0.840, study := W4361028517_table2Study,
        source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row GFI. -/
def R1c55219dd0ca6616 : Record CfaFitIndexRow :=
  { value :=
      { family := .absolute, index := "GFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.896, firstOrderGrade := .marginalFit,
        secondOrderOutput := 0.901, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row AGFI. -/
def R5f13509da4d8062f : Record CfaFitIndexRow :=
  { value :=
      { family := .absolute, index := "AGFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.859, firstOrderGrade := .marginalFit,
        secondOrderOutput := 0.860, secondOrderGrade := .marginalFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row RMSEA. -/
def R587ac0e76cc29403 : Record CfaFitIndexRow :=
  { value :=
      { family := .absolute, index := "RMSEA", threshold := .atMost 0.08,
        firstOrderOutput := 0.014, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.011, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row RMR. -/
def R928b8effa0b4b718 : Record CfaFitIndexRow :=
  { value :=
      { family := .absolute, index := "RMR", threshold := .atMost 0.10,
        firstOrderOutput := 0.015, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.014, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row IFI. -/
def Rd6f2d4b8d299fecb : Record CfaFitIndexRow :=
  { value :=
      { family := .incremental, index := "IFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.996, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.998, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row TLI. -/
def R37329b46d3c59357 : Record CfaFitIndexRow :=
  { value :=
      { family := .incremental, index := "TLI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.994, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.997, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row CFI. -/
def R13817a0a018f1780 : Record CfaFitIndexRow :=
  { value :=
      { family := .incremental, index := "CFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.995, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.997, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row NFI. -/
def R1844d70d7416e1b0 : Record CfaFitIndexRow :=
  { value :=
      { family := .incremental, index := "NFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.894, firstOrderGrade := .marginalFit,
        secondOrderOutput := 0.901, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row RFI. -/
def R066e46100ca43e05 : Record CfaFitIndexRow :=
  { value :=
      { family := .incremental, index := "RFI", threshold := .atLeast 0.90,
        firstOrderOutput := 0.867, firstOrderGrade := .marginalFit,
        secondOrderOutput := 0.870, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row PGFI. -/
def Rf48d86965e0ea5b6 : Record CfaFitIndexRow :=
  { value :=
      { family := .parsimonious, index := "PGFI", threshold := .above 0.50,
        firstOrderOutput := 0.668, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.639, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row PNFI. -/
def R3e20c5b787ef77bb : Record CfaFitIndexRow :=
  { value :=
      { family := .parsimonious, index := "PNFI", threshold := .above 0.50,
        firstOrderOutput := 0.713, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.684, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- Fit row PCFI. -/
def R8aad3fba5c738de8 : Record CfaFitIndexRow :=
  { value :=
      { family := .parsimonious, index := "PCFI", threshold := .above 0.50,
        firstOrderOutput := 0.794, firstOrderGrade := .goodFit,
        secondOrderOutput := 0.757, secondOrderGrade := .goodFit,
        study := W4361028517_table1Study, source := W4361028517_source },
    intake := W4361028517_intake }

/-- The item rows of the validity table. -/
def W4361028517_table2Rows : List CfaItemValidityRow :=
  [R187328ce53c6cb05.value, R943ab4abe08ed71d.value, Reb16e32ca669bf0f.value,
   Ra4fb6d0743e720ab.value, R357a1eb76cece930.value, Re1497f9f5905ef33.value,
   Rafa33b11d7f983f6.value, R48564c1f00087515.value, Rf6e7472cb807a988.value,
   Rde981e1938ee8217.value, Rb6ca3c074ae8fdc4.value, Rf6c9ca91b5eedf14.value,
   R5cc2a8370355f920.value, R86260ad78e4e60de.value, R0c7126ee6aa3a79f.value,
   R4ded3500d060a745.value, Rea58f49e20430da9.value, R520aa56a9585d3a8.value,
   Rc5e0351528c739b1.value, R20ab57e81e516624.value, Rb815d9ad4525f181.value,
   R434ebc2797cd0aec.value, Re4e7cacbbf43a2a0.value, Rd1cc411411a29b3f.value,
   Rf076265720261984.value, R91fe67977aa9e6c3.value, R1558ce904910ae7b.value,
   Rca11ae01a4aeee7d.value, Rd084b33499c83e43.value, R765c432659319203.value]

/-- The index rows of the fit table. -/
def W4361028517_table1Rows : List CfaFitIndexRow :=
  [R1c55219dd0ca6616.value, R5f13509da4d8062f.value, R587ac0e76cc29403.value,
   R928b8effa0b4b718.value, Rd6f2d4b8d299fecb.value, R37329b46d3c59357.value,
   R13817a0a018f1780.value, R1844d70d7416e1b0.value, R066e46100ca43e05.value,
   Rf48d86965e0ea5b6.value, R3e20c5b787ef77bb.value, R8aad3fba5c738de8.value]

/-- A printed t-value, if any, exceeds `tMin`. A blank cell passes. -/
private def printedTAbove (tMin : Rat) : Option Rat → Bool
  | none => true
  | some t => decide (tMin < t)

/-- An index output meets its printed threshold. Written with `<` only. -/
def FitIndexThreshold.meets : FitIndexThreshold → Rat → Bool
  | .atLeast v, x => !(decide (x < v))
  | .atMost v, x => !(decide (v < x))
  | .above v, x => decide (v < x)

/-- Claim 1: The results of the analysis test using Confirmatory Factor Analysis (CFA) show that the construct validity of the evaluation model is in a good category.

    The paper's test for construct validity is "t-value >1.96 and p-value <0.05".
    Proved part, in both the first-order and the second-order model of the validity table:
    every printed t-value exceeds 1.96, and a p-value mark is printed exactly where a
    t-value is printed. The mark is `***`, which the paper states means a p-value below
    0.001, and 0.001 is below 0.05.
    not stated: good category: the paper gives criteria for significance and acceptability but no grading of construct validity into categories such as good. -/
theorem W4361028517_claim_1 :
    (W4361028517_table2Rows.all fun r =>
        printedTAbove 1.96 r.firstOrderT && printedTAbove 1.96 r.secondOrderT) = true ∧
    (W4361028517_table2Rows.all fun r =>
        (r.firstOrderT.isSome == r.firstOrderP.isSome) &&
        (r.secondOrderT.isSome == r.secondOrderP.isSome)) = true ∧
    Rde2bbb85ff20dbb4.value.mark = .tripleStar ∧
    Rde2bbb85ff20dbb4.value.pValueBelow < (0.05 : Rat) := by
  decide +kernel

/-- Claim 2: The evaluation model testing met the statistical criteria of goodness of fit.

    Negation proved. The criteria are the goodness-of-fit thresholds printed in the fit
    table. The paper states that "All model fit criteria from the goodness of fit
    parameter used for the assessment determination have met all existing threshold
    values". Not all of the twelve index outputs meet their printed thresholds, in the
    first-order model or in the second-order model. For example, AGFI is 0.859 and 0.860,
    both below 0.90. -/
theorem W4361028517_claim_2 :
    (W4361028517_table1Rows.all fun r => r.threshold.meets r.firstOrderOutput) = false ∧
    (W4361028517_table1Rows.all fun r => r.threshold.meets r.secondOrderOutput) = false := by
  decide +kernel

end Organum
