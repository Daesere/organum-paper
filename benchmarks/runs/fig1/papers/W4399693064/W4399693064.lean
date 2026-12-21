import Organum.Core
import Organum.W4323670390

namespace Organum

/-- how this file came in. -/
def W4399693064_intake : Intake :=
  { source := "sha256:934c20d4245f927114d164fc2c753680f2804a8dc01818839b0cb7f3c1cf7242", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 3 and 4):

Claim 3: The study's findings suggest that the oil and gas industry should foster relationships with service providers staffed by knowledgeable personnel capable of efficiently implementing lean procurement practices.
No theorem. This is a recommendation. The paper measures no service providers or their
staff, and it tests no relationship with them.

Claim 4: By doing so, the industry can effectively address the challenges associated with timely material delivery and optimize its supply chain performance.
No theorem. This predicts the effect of following the recommendation. The paper tests no
intervention, measures no timely material delivery, and gives no test for "optimize".
-/

/-- A composite score that a questionnaire survey of procurement practice forms for
    each respondent, used as a variable in a regression across respondents. No library
    word covers survey constructs. The paper does not say how either score is formed
    from the questionnaire items. -/
inductive ProcurementSurveyConstruct where
  /-- the respondent's lean procurement score. -/
  | leanProcurement
  /-- the respondent's supply chain performance score. -/
  | supplyChainPerformance
  deriving DecidableEq, Repr

/-- A least-squares regression of one survey construct on one other construct, with a
    constant, as an SPSS-style output prints it: the model summary, the ANOVA table and
    the coefficient. Figures whose printed characters are not a clean number are kept as
    printed text. It differs from the library's `BodyWeightAdjustedGroupRegression`,
    which has two predictors and is about species-level blink measures. -/
structure SinglePredictorRegressionFit where
  /-- the dependent variable. -/
  response : ProcurementSurveyConstruct
  /-- the single predictor. -/
  predictor : ProcurementSurveyConstruct
  /-- who the observations are. -/
  population : String
  /-- number of respondents whose answers enter the analysis. -/
  respondents : Nat
  /-- how the fit was computed. -/
  method : String
  /-- the printed R. -/
  multipleR : Rat
  /-- the printed R square. -/
  rSquared : Rat
  /-- the printed adjusted R square. -/
  adjustedRSquared : Rat
  /-- the printed standard error of the estimate. -/
  seOfEstimate : Rat
  /-- the printed regression sum of squares. -/
  regressionSumOfSquares : Rat
  /-- the printed regression degrees of freedom. -/
  regressionDf : Nat
  /-- the printed regression mean square. -/
  regressionMeanSquare : Rat
  /-- the printed residual sum of squares. -/
  residualSumOfSquares : Rat
  /-- the printed residual degrees of freedom. -/
  residualDf : Nat
  /-- the residual mean square, exactly as printed. -/
  residualMeanSquareAsPrinted : String
  /-- the printed total sum of squares. -/
  totalSumOfSquares : Rat
  /-- the printed total degrees of freedom. -/
  totalDf : Nat
  /-- the printed F statistic. -/
  fStatistic : Rat
  /-- the significance of the model, exactly as printed in the ANOVA table. -/
  modelSigAsPrinted : String
  /-- the printed constant. -/
  constant : Rat
  /-- the printed coefficient of the predictor. -/
  slope : Rat
  /-- whether the coefficient is standardized; `none` when not stated. -/
  slopeKind : Option String
  /-- the P value of the coefficient, exactly as printed. -/
  slopePAsPrinted : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A lean procurement practice whose use the survey asked respondents to rate. -/
inductive LeanProcurementPractice where
  /-- employee engagement in the lean process. -/
  | employeeEngagement
  /-- buyer and supplier-firm relationship (contract management). -/
  | buyerSupplierRelationship
  /-- pull system methodology. -/
  | pullSystem
  /-- total quality management. -/
  | totalQualityManagement
  /-- continuous improvement. -/
  | continuousImprovement
  /-- use of electronic procurement. -/
  | eProcurement
  deriving DecidableEq, Repr

/-- The mean and spread of respondents' ratings of how far their organisation uses one
    practice, on a rating scale defined in the paper. Unlike the library's
    `GroupMeanWithSpread`, which holds a measured physiological indicator of a group
    examined at a point of a shift period, this holds a summary of self-reported ratings
    of one questionnaire item. -/
structure PracticeExtentRating where
  /-- the practice rated. -/
  practice : LeanProcurementPractice
  /-- the item's wording as printed in the table. -/
  itemWording : String
  /-- who answered. -/
  respondents : String
  /-- the question asked. -/
  question : String
  /-- the rating scale, as the paper describes it. -/
  scale : String
  /-- the printed mean rating. -/
  mean : Rat
  /-- the printed spread. -/
  spread : PrintedValue
  /-- what the spread is. -/
  spreadKind : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- the respondents of the survey. -/
private def leanSurveyRespondents : String :=
  "survey respondents who returned questionnaires: leaders of oil and gas companies in India and the Middle East working in procurement, supply chain, engineering and logistics departments (the methods elsewhere describe the target population as Middle Eastern companies only); the number answering each item is not stated"

/-- the question behind the practice ratings. -/
private def leanSurveyQuestion : String :=
  "how much the respondent's organisation employs each listed lean procurement strategy"

/-- the rating scale as the paper describes it. -/
private def leanSurveyScale : String :=
  "one indicated absolutely no extent, two a moderate amount, four a significant amount, five an extremely huge extent; the meaning of three is not stated"

/-- the source of the survey data. -/
private def leanSurveySource : String :=
  "this paper, questionnaire survey analysed by the author"

/-- the regression of supply chain performance on lean procurement. -/
def Rafba7d0ed6ad0d83 : Record SinglePredictorRegressionFit :=
  { value :=
      { response := .supplyChainPerformance, predictor := .leanProcurement,
        population := leanSurveyRespondents,
        respondents := 35,
        method := "least-squares linear regression with a constant and lean procurement as the only predictor (the text calls it multivariate regression); how the two scores are formed is not stated",
        multipleR := 0.823, rSquared := 0.678, adjustedRSquared := 0.668,
        seOfEstimate := 0.65698,
        regressionSumOfSquares := 29.980, regressionDf := 1, regressionMeanSquare := 29.980,
        residualSumOfSquares := 14.244, residualDf := 33, residualMeanSquareAsPrinted := "432",
        totalSumOfSquares := 44.224, totalDf := 34,
        fStatistic := 69.459, modelSigAsPrinted := "000b",
        constant := 2.228, slope := 1.539, slopeKind := none,
        slopePAsPrinted := "0.000",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of employee engagement in the lean process. -/
def R22c6a4967cccd405 : Record PracticeExtentRating :=
  { value :=
      { practice := .employeeEngagement, itemWording := "Employee engagement in lean process",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.314, spread := .num 0.852,
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of the buyer and supplier-firm relationship. -/
def Rf48da1a413505f7c : Record PracticeExtentRating :=
  { value :=
      { practice := .buyerSupplierRelationship,
        itemWording := "Buyer Supplier-firm relationship contract management",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.142, spread := .num 0.915,
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of the pull system methodology. -/
def R0ae4f2a2cb8e445d : Record PracticeExtentRating :=
  { value :=
      { practice := .pullSystem, itemWording := "Pull system methodology",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.157, spread := .asPrinted "1. 210",
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of total quality management. -/
def R02a44b3189e8134f : Record PracticeExtentRating :=
  { value :=
      { practice := .totalQualityManagement, itemWording := "Total Quality management",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.328, spread := .num 0.952,
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of continuous improvement. -/
def Rbce49be95245417d : Record PracticeExtentRating :=
  { value :=
      { practice := .continuousImprovement, itemWording := "Continuous improvement",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.300, spread := .num 0.819,
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- Rating of the use of e-procurement. -/
def Rb51763253826bca4 : Record PracticeExtentRating :=
  { value :=
      { practice := .eProcurement, itemWording := "Use of e-procurement",
        respondents := leanSurveyRespondents, question := leanSurveyQuestion,
        scale := leanSurveyScale, mean := 4.342, spread := .num 1.491,
        spreadKind := "standard deviation (column headed Std. Deviation)",
        source := leanSurveySource },
    intake := W4399693064_intake }

/-- The score that the paper's rating scale labels "absolutely no extent" (a score of one). -/
def ratingNoExtentScore : Rat := 1

/-- Claim 1: The study results demonstrated the existence of a positive and significant correlation between lean procurement and supply chain performance.

    Proved part: in the regression of supply chain performance on lean procurement, the
    printed coefficient of lean procurement (1.539) is positive.
    not stated: significant: the paper prints a P value of 0.000 for the coefficient and a model Sig of 000b, but it states no significance level anywhere, so it gives no test for "significant". -/
theorem W4399693064_claim_1 :
    Rafba7d0ed6ad0d83.value.response = .supplyChainPerformance ∧
    Rafba7d0ed6ad0d83.value.predictor = .leanProcurement ∧
    (0 : Rat) < Rafba7d0ed6ad0d83.value.slope := by
  decide +kernel

/-- Claim 2: the study indicated that the oil and gas industry utilized lean procurement strategies such as electronic procurement, 5S, comprehensive quality management, continuous improvement, supplier-firm collaboration, the pull system, and employee involvement and empowerment.

    "Utilized" is read against the paper's rating scale, on which a score of one means
    "absolutely no extent". The proved part is that the mean rating of each of these
    practices lies above that score: e-procurement, total quality management (for
    comprehensive quality management), continuous improvement, the buyer and
    supplier-firm relationship (for supplier-firm collaboration), the pull system, and
    employee engagement in the lean process (for employee involvement and empowerment).
    not stated: 5S: the paper names 5S only in its discussion text and reports no rating or other measurement of 5S, so the records give no test for it. -/
theorem W4399693064_claim_2 :
    Rb51763253826bca4.value.practice = .eProcurement ∧
    ratingNoExtentScore < Rb51763253826bca4.value.mean ∧
    R02a44b3189e8134f.value.practice = .totalQualityManagement ∧
    ratingNoExtentScore < R02a44b3189e8134f.value.mean ∧
    Rbce49be95245417d.value.practice = .continuousImprovement ∧
    ratingNoExtentScore < Rbce49be95245417d.value.mean ∧
    Rf48da1a413505f7c.value.practice = .buyerSupplierRelationship ∧
    ratingNoExtentScore < Rf48da1a413505f7c.value.mean ∧
    R0ae4f2a2cb8e445d.value.practice = .pullSystem ∧
    ratingNoExtentScore < R0ae4f2a2cb8e445d.value.mean ∧
    R22c6a4967cccd405.value.practice = .employeeEngagement ∧
    ratingNoExtentScore < R22c6a4967cccd405.value.mean := by
  decide +kernel

end Organum
