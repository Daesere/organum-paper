import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2757694498_intake : Intake :=
  { source := "sha256:9d9659d3a496bc9beeeab6bd7460daa02016dba3c6ce8108fd73bf7968257ce2", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+1457bd620cf7", submitter := "organum-reader" }

/-!
Claim 3 of this paper has no theorem:

Claim 3: The algorithm is validated by the software Ambiens v1.0, whose purpose is to manage the waste control information, showing relevant results in the comparison of models.
The paper only says that the algorithm was implemented and tested in that software. It reports
no validation result from it and no criterion for validation, so the claim cannot be stated
over records.
not stated: validated: the paper gives no validation procedure, measure or acceptance criterion.
not stated: relevant: the paper gives no test of relevance for the results.
-/

/-- An algorithm that orders a set of candidate models (or documents) described by
    indicator values. Its cases name the algorithms compared in one paper's feature table.
    No library word names ranking algorithms; the closest library words describe lamb
    survival traits and are unrelated. -/
inductive ModelRankingAlgorithm where
  /-- comparison for ordering models based on indicators and user value: models are
      scored by summing user values assigned by position in priority-ordered indicator rows. -/
  | comiuv
  /-- the vector space model of information retrieval: entries are ranked by their
      similarity to a query vector. -/
  | vectorSpaceModel
  deriving DecidableEq, Repr

/-- One row of a table in which authors assess an algorithm's features with yes/no
    entries and a stated calculation error. It is a qualitative assessment, not a
    measurement: the table gives no procedure by which the entries were obtained.
    Unlike `PairwiseGeneticCorrelationEstimate` and other estimate words in the library,
    it holds categorical judgements about an algorithm, not an estimated quantity. -/
structure AlgorithmFeatureAssessment where
  /-- the algorithm the row is about. -/
  algorithm : ModelRankingAlgorithm
  /-- the label printed for the row. -/
  labelInTable : String
  /-- entry in the column asking whether the algorithm sets a ranking. -/
  setsRanking : Bool
  /-- entry in the column asking whether the implementation complexity is low. -/
  lowImplementationComplexity : Bool
  /-- entry in the column asking whether the algorithm works with indicator priority. -/
  worksWithIndicatorPriority : Bool
  /-- entry in the column asking whether the algorithm gives a ranking value. -/
  givesRankingValue : Bool
  /-- entry in the column headed error in calculation; `none` when the printed entry is
      not legible in the text. -/
  calculationError : Option Rat
  /-- the programming language(s) the error entry is stated for. -/
  errorLanguage : String
  /-- how the entries were obtained. -/
  basis : String
  /-- where the row comes from. -/
  source : String
  deriving Repr

/-- The authors' feature assessment of the COMIUV algorithm. -/
def R28d8f224ac370ed1 : Record AlgorithmFeatureAssessment :=
  { value :=
      { algorithm := .comiuv,
        labelInTable := "COMIUV",
        setsRanking := true,
        lowImplementationComplexity := true,
        worksWithIndicatorPriority := true,
        givesRankingValue := true,
        calculationError := some (0 : Rat),
        errorLanguage := "all languages, as printed in parentheses after the error entry",
        basis := "authors' assessment in the comparison table of the two algorithms; no procedure for obtaining the entries is given; the text states that the algorithm only works with sums depending on the entry data",
        source := "this paper" },
    intake := W2757694498_intake }

/-- The authors' feature assessment of the vector space model, labelled MVS in the table. -/
def Rdba33685b60b9004 : Record AlgorithmFeatureAssessment :=
  { value :=
      { algorithm := .vectorSpaceModel,
        labelInTable := "MVS",
        setsRanking := true,
        lowImplementationComplexity := true,
        worksWithIndicatorPriority := false,
        givesRankingValue := true,
        calculationError := none,
        errorLanguage := "Python",
        basis := "authors' assessment in the comparison table of the two algorithms; no procedure for obtaining the entries is given; the error entry's symbol is not legible in the text",
        source := "this paper" },
    intake := W2757694498_intake }

/-- Claim 1: The proposed algorithm allows to rank the models as other known algorithms do, such as the vector space model; however, it takes into account user comparison priorities.

    Read against the authors' comparison table: both COMIUV and the vector space model
    are marked as setting a ranking, and COMIUV is marked as working with indicator
    priority. -/
theorem W2757694498_claim_1 :
    R28d8f224ac370ed1.value.algorithm = .comiuv ∧
    Rdba33685b60b9004.value.algorithm = .vectorSpaceModel ∧
    R28d8f224ac370ed1.value.setsRanking = true ∧
    Rdba33685b60b9004.value.setsRanking = true ∧
    R28d8f224ac370ed1.value.worksWithIndicatorPriority = true := by
  decide +kernel

/-- Claim 2: When working with lineal functions, the margin of error in the algorithm calculations is null.

    Read against the authors' comparison table, where the error in calculation of COMIUV
    is printed as zero, stated for all languages. -/
theorem W2757694498_claim_2 :
    R28d8f224ac370ed1.value.algorithm = .comiuv ∧
    R28d8f224ac370ed1.value.calculationError = some (0 : Rat) := by
  decide +kernel

end Organum
