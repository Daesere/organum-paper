import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7251066638_intake : Intake :=
  { source := "sha256:c3be902ac99733e5c0c8a029a7e14f4d255c0e592b35aaf0030382971e107d1a", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+1457bd620cf7", submitter := "organum-reader" }

/-!
Claim with no theorem (claim 6):

Claim 6: This study emphasizes the need to strengthen scientific literacy skills across all indicators through learning that provides equal learning opportunities for male and female students.
No theorem. This is a recommendation. The paper tests no teaching or learning intervention and
gives no criterion for when such a need exists, so the sentence cannot be stated over the
records without changing its meaning.
-/

/-- The gender of a student as recorded by a study. -/
inductive LearnerGender where
  /-- recorded as male. -/
  | male
  /-- recorded as female. -/
  | female
  deriving DecidableEq, Repr

/-- What a scientific literacy score covers. `overall` is the total over all test items. Each
    indicator is the score over the items of that indicator only. These are the three indicators
    of the instrument adapted from Nasir et al.: explaining and predicting scientific phenomena
    (1st), understanding scientific investigations (2nd), and interpreting scientific evidence and
    conclusions (3rd). -/
inductive ScientificLiteracyMeasure where
  /-- total score over all test items. -/
  | overall
  /-- explaining and predicting scientific phenomena (the 1st indicator). -/
  | explainingPredictingPhenomena
  /-- understanding scientific investigations (the 2nd indicator). -/
  | understandingInvestigations
  /-- interpreting scientific evidence and conclusions (the 3rd indicator). -/
  | interpretingEvidenceConclusions
  deriving DecidableEq, Repr

/-- A category label that a paper prints for a mean score under an interpretation scheme.
    `veryLow` is the label printed as "Very low". `other` holds any other printed label
    word for word. -/
inductive ScoreCategoryLabel where
  /-- printed as "Very low". -/
  | veryLow
  /-- any other label, as printed. -/
  | other (printed : String)
  deriving DecidableEq, Repr

/-- A group summary of test scores of students: a mean, the standard deviation as printed (when
    printed), and the category label the paper assigns (when it assigns one). The group is either
    the whole sample (`gender = none`) or one gender. It differs from the library's
    `GroupMeanWithSpread`, whose groups are points of a shift period and whose spread kind is
    unknown. Here the groups are students, the spread is a printed standard deviation kept as
    printed text, and the summary can carry a category label. -/
structure ScientificLiteracyScoreSummary where
  /-- the students measured. -/
  population : String
  /-- the gender group, or `none` for all students together. -/
  gender : Option LearnerGender
  /-- number of students in the group. -/
  sampleSize : Nat
  /-- what the score covers. -/
  measure : ScientificLiteracyMeasure
  /-- the test used. -/
  instrument : String
  /-- how the score was computed, and its scale when stated. -/
  scoring : String
  /-- the printed mean. -/
  mean : Rat
  /-- the standard deviation exactly as printed (decimal comma kept), when printed. -/
  standardDeviationAsPrinted : Option String
  /-- the category label printed for the mean, when printed. -/
  printedCategory : Option ScoreCategoryLabel
  /-- the criterion behind the category label, when stated. -/
  categoryCriterion : Option String
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- The result of a two-group rank test (such as the Mann–Whitney U test) comparing gender
    groups on one score, with the significance level that the paper fixes for the test. -/
structure TwoGroupRankTestResult where
  /-- the students measured. -/
  population : String
  /-- the score compared. -/
  measure : ScientificLiteracyMeasure
  /-- the groups compared. -/
  groupsCompared : List LearnerGender
  /-- the test, by name. -/
  test : String
  /-- the printed Z statistic. -/
  zStatistic : Rat
  /-- how the sign of Z relates to the groups, when stated. -/
  zSignConvention : Option String
  /-- the printed p value. -/
  pValue : Rat
  /-- whether the test is one- or two-sided, when stated. -/
  sidedness : Option String
  /-- the significance level the paper sets for the test. -/
  significanceLevel : Rat
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A rank test counts as showing a significant difference under the paper's decision rule when
    its p value is below its significance level. A p value at or above that level means
    insufficient statistical evidence for a difference, not that the groups are equal. -/
abbrev RankTestSignificant (r : TwoGroupRankTestResult) : Prop :=
  r.pValue < r.significanceLevel

private def popText : String :=
  "fifth-grade students of two Islamic primary schools in Manokwari, West Papua, Indonesia, selected by purposive sampling; measured once without any special treatment"

private def instrumentText : String :=
  "scientific literacy multiple-choice test adapted from Nasir et al., completed with paper and pencil in class"

private def scoringText : String :=
  "total score over all test items, or the score over the items of one indicator; the scale is not stated"

private def categoryText : String :=
  "interpretation criteria adapted from Damopolii et al.; the cut-offs are not printed"

/-- Overall scientific literacy, all students. -/
def R6fac31d83a9d445b : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := none, sampleSize := 139, measure := .overall,
        instrument := instrumentText, scoring := scoringText, mean := 31.80,
        standardDeviationAsPrinted := none, printedCategory := some .veryLow,
        categoryCriterion := some categoryText,
        placement := "table of scientific literacy achievements of fifth grade students",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Explaining and predicting scientific phenomena, all students. -/
def Rc7b39a8e177567be : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := none, sampleSize := 139,
        measure := .explainingPredictingPhenomena,
        instrument := instrumentText, scoring := scoringText, mean := 34.17,
        standardDeviationAsPrinted := none, printedCategory := some .veryLow,
        categoryCriterion := some categoryText,
        placement := "table of scientific literacy achievements of fifth grade students",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Understanding scientific investigations, all students. -/
def Rb213566c94de2f9a : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := none, sampleSize := 139,
        measure := .understandingInvestigations,
        instrument := instrumentText, scoring := scoringText, mean := 29.14,
        standardDeviationAsPrinted := none, printedCategory := some .veryLow,
        categoryCriterion := some categoryText,
        placement := "table of scientific literacy achievements of fifth grade students",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Interpreting scientific evidence and conclusions, all students. -/
def R7c72d077a83eb9a4 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := none, sampleSize := 139,
        measure := .interpretingEvidenceConclusions,
        instrument := instrumentText, scoring := scoringText, mean := 30.76,
        standardDeviationAsPrinted := none, printedCategory := some .veryLow,
        categoryCriterion := some categoryText,
        placement := "table of scientific literacy achievements of fifth grade students",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Overall scientific literacy, male students. -/
def R06e174b45e88fc6e : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .male, sampleSize := 72, measure := .overall,
        instrument := instrumentText, scoring := scoringText, mean := 29.72,
        standardDeviationAsPrinted := some "17,92", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the text on the violin plots",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Overall scientific literacy, female students. -/
def Rf6eefa7188287bf9 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .female, sampleSize := 67, measure := .overall,
        instrument := instrumentText, scoring := scoringText, mean := 34.03,
        standardDeviationAsPrinted := some "18,91", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the text on the violin plots",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Explaining and predicting scientific phenomena, male students. -/
def Rf5a13bbc66fe2a3a : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .male, sampleSize := 72,
        measure := .explainingPredictingPhenomena,
        instrument := instrumentText, scoring := scoringText, mean := 29.86,
        standardDeviationAsPrinted := some "27,08", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Explaining and predicting scientific phenomena, female students. -/
def R009f1be6464b2b18 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .female, sampleSize := 67,
        measure := .explainingPredictingPhenomena,
        instrument := instrumentText, scoring := scoringText, mean := 38.81,
        standardDeviationAsPrinted := some "25,11", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Understanding scientific investigations, male students. -/
def R258d7090aa342500 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .male, sampleSize := 72,
        measure := .understandingInvestigations,
        instrument := instrumentText, scoring := scoringText, mean := 31.25,
        standardDeviationAsPrinted := some "32,97", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Understanding scientific investigations, female students. -/
def R819a2790d79279d3 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .female, sampleSize := 67,
        measure := .understandingInvestigations,
        instrument := instrumentText, scoring := scoringText, mean := 26.87,
        standardDeviationAsPrinted := some "31,78", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Interpreting scientific evidence and conclusions, male students. -/
def Rb10e9c0e613e5f5a : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .male, sampleSize := 72,
        measure := .interpretingEvidenceConclusions,
        instrument := instrumentText, scoring := scoringText, mean := 28.82,
        standardDeviationAsPrinted := some "24,70", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Interpreting scientific evidence and conclusions, female students. -/
def R6687691d5654d3f8 : Record ScientificLiteracyScoreSummary :=
  { value :=
      { population := popText, gender := some .female, sampleSize := 67,
        measure := .interpretingEvidenceConclusions,
        instrument := instrumentText, scoring := scoringText, mean := 32.84,
        standardDeviationAsPrinted := some "27,60", printedCategory := none,
        categoryCriterion := none,
        placement := "table of scientific literacy scores of female and male students, and the discussion",
        source := "this paper, measured by the authors" },
    intake := W7251066638_intake }

/-- Mann–Whitney U test between male and female students, overall scientific literacy. -/
def Ra6834677d78b34e1 : Record TwoGroupRankTestResult :=
  { value :=
      { population := popText, measure := .overall, groupsCompared := [.male, .female],
        test := "Mann–Whitney U test", zStatistic := -1.204, zSignConvention := none,
        pValue := 0.228, sidedness := none, significanceLevel := 0.05,
        placement := "table of results of calculating the differences in male and female scientific literacy",
        source := "this paper, computed by the authors" },
    intake := W7251066638_intake }

/-- Mann–Whitney U test between male and female students, explaining and predicting phenomena. -/
def Rcd13add47ee390a3 : Record TwoGroupRankTestResult :=
  { value :=
      { population := popText, measure := .explainingPredictingPhenomena,
        groupsCompared := [.male, .female],
        test := "Mann–Whitney U test", zStatistic := -2.323, zSignConvention := none,
        pValue := 0.020, sidedness := none, significanceLevel := 0.05,
        placement := "table of results of calculating the differences in male and female scientific literacy",
        source := "this paper, computed by the authors" },
    intake := W7251066638_intake }

/-- Mann–Whitney U test between male and female students, understanding investigations. -/
def Rb5be93809cbf6f3e : Record TwoGroupRankTestResult :=
  { value :=
      { population := popText, measure := .understandingInvestigations,
        groupsCompared := [.male, .female],
        test := "Mann–Whitney U test", zStatistic := -0.802, zSignConvention := none,
        pValue := 0.422, sidedness := none, significanceLevel := 0.05,
        placement := "table of results of calculating the differences in male and female scientific literacy",
        source := "this paper, computed by the authors" },
    intake := W7251066638_intake }

/-- Mann–Whitney U test between male and female students, interpreting evidence and conclusions. -/
def R9053cfcc674685ca : Record TwoGroupRankTestResult :=
  { value :=
      { population := popText, measure := .interpretingEvidenceConclusions,
        groupsCompared := [.male, .female],
        test := "Mann–Whitney U test", zStatistic := -0.677, zSignConvention := none,
        pValue := 0.499, sidedness := none, significanceLevel := 0.05,
        placement := "table of results of calculating the differences in male and female scientific literacy",
        source := "this paper, computed by the authors" },
    intake := W7251066638_intake }

/-- Claim 1: The findings showed that students' overall scientific literacy was in the very low category with an average of 31.80.

    The category is the label the paper prints for the overall mean. The paper takes it from
    criteria adapted from Damopolii et al. and does not print their cut-offs. -/
theorem W7251066638_claim_1 :
    R6fac31d83a9d445b.value.measure = .overall ∧
    R6fac31d83a9d445b.value.gender = none ∧
    R6fac31d83a9d445b.value.mean = (31.80 : Rat) ∧
    R6fac31d83a9d445b.value.printedCategory = some .veryLow := by
  decide +kernel

/-- Claim 2: All indicators were also in the very low category, with the highest achievement in the ability to explain and predict scientific phenomena and the lowest in the ability to understand scientific investigations.

    Over the whole-sample indicator means: each of the three carries the printed label
    "Very low". The mean for explaining and predicting phenomena exceeds the other two, and the
    mean for understanding investigations is below the other two. -/
theorem W7251066638_claim_2 :
    Rc7b39a8e177567be.value.measure = .explainingPredictingPhenomena ∧
    Rb213566c94de2f9a.value.measure = .understandingInvestigations ∧
    R7c72d077a83eb9a4.value.measure = .interpretingEvidenceConclusions ∧
    Rc7b39a8e177567be.value.gender = none ∧
    Rb213566c94de2f9a.value.gender = none ∧
    R7c72d077a83eb9a4.value.gender = none ∧
    Rc7b39a8e177567be.value.printedCategory = some .veryLow ∧
    Rb213566c94de2f9a.value.printedCategory = some .veryLow ∧
    R7c72d077a83eb9a4.value.printedCategory = some .veryLow ∧
    Rb213566c94de2f9a.value.mean < Rc7b39a8e177567be.value.mean ∧
    R7c72d077a83eb9a4.value.mean < Rc7b39a8e177567be.value.mean ∧
    Rb213566c94de2f9a.value.mean < R7c72d077a83eb9a4.value.mean := by
  decide +kernel

/-- Claim 3: Female students obtained a higher average scientific literacy score (34.03) than male students (29.72). -/
theorem W7251066638_claim_3 :
    Rf6eefa7188287bf9.value.measure = .overall ∧
    Rf6eefa7188287bf9.value.gender = some .female ∧
    R06e174b45e88fc6e.value.measure = .overall ∧
    R06e174b45e88fc6e.value.gender = some .male ∧
    Rf6eefa7188287bf9.value.mean = (34.03 : Rat) ∧
    R06e174b45e88fc6e.value.mean = (29.72 : Rat) ∧
    R06e174b45e88fc6e.value.mean < Rf6eefa7188287bf9.value.mean := by
  decide +kernel

/-- Claim 4: However, the test results showed no significant difference in overall scientific literacy (p = 0.228).

    "No significant difference" uses the paper's rule: p at or above the significance level of
    0.05 means insufficient evidence for a difference. -/
theorem W7251066638_claim_4 :
    Ra6834677d78b34e1.value.measure = .overall ∧
    Ra6834677d78b34e1.value.pValue = (0.228 : Rat) ∧
    ¬ RankTestSignificant Ra6834677d78b34e1.value := by
  decide +kernel

/-- Claim 5: A significant difference was found only in the indicator explaining and predicting scientific phenomena (p = 0.020), with female students achieving higher results.

    Under the paper's rule (p below 0.05): the test for explaining and predicting phenomena is
    significant with p = 0.020. The tests for the other two indicators are not significant. The
    female mean for this indicator exceeds the male mean. -/
theorem W7251066638_claim_5 :
    Rcd13add47ee390a3.value.measure = .explainingPredictingPhenomena ∧
    Rcd13add47ee390a3.value.pValue = (0.020 : Rat) ∧
    RankTestSignificant Rcd13add47ee390a3.value ∧
    Rb5be93809cbf6f3e.value.measure = .understandingInvestigations ∧
    ¬ RankTestSignificant Rb5be93809cbf6f3e.value ∧
    R9053cfcc674685ca.value.measure = .interpretingEvidenceConclusions ∧
    ¬ RankTestSignificant R9053cfcc674685ca.value ∧
    R009f1be6464b2b18.value.measure = .explainingPredictingPhenomena ∧
    R009f1be6464b2b18.value.gender = some .female ∧
    Rf5a13bbc66fe2a3a.value.measure = .explainingPredictingPhenomena ∧
    Rf5a13bbc66fe2a3a.value.gender = some .male ∧
    Rf5a13bbc66fe2a3a.value.mean < R009f1be6464b2b18.value.mean := by
  decide +kernel

end Organum
