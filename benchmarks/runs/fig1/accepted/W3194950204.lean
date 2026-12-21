import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3194950204_intake : Intake :=
  { source := "sha256:c7a1b856fcd3a6354be97e1b8c7e26b8c8d249bb339c320cb8e7acdf8d1b6724", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+c99188041f72", submitter := "organum-reader" }

/-- The final diagnosis of the tumour found at autopsy in a patient whose disease presented
    as possible pleural mesothelioma. No library word covers tumour diagnoses. -/
inductive PleuralTumorFinalDiagnosis where
  /-- pleural mesothelioma. -/
  | pleuralMesothelioma
  /-- adenocarcinoma of the lung. -/
  | lungAdenocarcinoma
  /-- squamous cell carcinoma of the lung. -/
  | lungSquamousCellCarcinoma
  /-- papillary renal cell carcinoma. -/
  | papillaryRenalCellCarcinoma
  deriving DecidableEq, Repr

/-- The study group a case series assigns a case to by its final diagnosis. `pseudoGroup`:
    a non-mesotheliomatous neoplasm, which the paper groups as pseudo-mesothelioma because it
    mimics pleural mesothelioma. `pleuraGroup`: a true pleural mesothelioma. -/
inductive MesotheliomaCaseGroup where
  /-- pseudo-mesothelioma. -/
  | pseudoGroup
  /-- pleural mesothelioma. -/
  | pleuraGroup
  deriving DecidableEq, Repr

/-- The dust a patient was exposed to at work. -/
inductive OccupationalDustExposure where
  /-- silica (silicic) dust. -/
  | silica
  /-- asbestos dust. -/
  | asbestos
  deriving DecidableEq, Repr

/-- The occupational disease a patient was clinically suspected of before autopsy. -/
inductive SuspectedDustDisease where
  /-- silicosis. -/
  | silicosis
  /-- asbestosis or mesothelioma. -/
  | asbestosisOrMesothelioma
  deriving DecidableEq, Repr

/-- A case table's entry for contact with asbestos. `reportedYesInParentheses`: the table prints
    "(Yes)", and the paper does not say what the parentheses mean. -/
inductive AsbestosContactAsReported where
  /-- printed "No". -/
  | reportedNo
  /-- printed "Yes". -/
  | reportedYes
  /-- printed "(Yes)". -/
  | reportedYesInParentheses
  deriving DecidableEq, Repr

/-- One autopsy case of a pleural tumour case series: the suspicion before autopsy, the
    exposure, the final diagnosis and the study group. -/
structure AutopsyPleuralTumorCase where
  /-- the case number the paper gives it. -/
  caseNumber : Nat
  /-- the disease the patient was suspected of. -/
  suspectedFor : SuspectedDustDisease
  /-- the dust the patient was exposed to at work, as the methods state. -/
  occupationalDust : OccupationalDustExposure
  /-- the case table's entry for contact with asbestos. -/
  asbestosContact : AsbestosContactAsReported
  /-- the final diagnosis. -/
  finalDiagnosis : PleuralTumorFinalDiagnosis
  /-- the final diagnosis in more detail, in words. -/
  finalDiagnosisDetail : String
  /-- a further tumour diagnosis in the same patient, if stated. -/
  otherDiagnosis : Option String
  /-- the study group. -/
  studyGroup : MesotheliomaCaseGroup
  /-- who the patients are. -/
  population : String
  /-- how the diagnosis was made. -/
  method : String
  /-- where it comes from. -/
  source : String

/-- An immunostaining result as a results table prints it. `parenthesizedPositive`: printed
    "(+)", and the table gives no legend for this mark. -/
inductive ImmunostainReading where
  /-- printed "+". -/
  | positive
  /-- printed "-". -/
  | negative
  /-- printed "(+)". -/
  | parenthesizedPositive
  deriving DecidableEq, Repr

/-- One marker's row of an immunohistochemistry results table: the reading for each case,
    keyed by case number. -/
structure ImmunostainMarkerRow where
  /-- the marker. -/
  marker : String
  /-- case number and reading. -/
  readings : List (Nat × ImmunostainReading)
  /-- the tissue stained. -/
  tissue : String
  /-- how it was stained. -/
  method : String
  /-- where it comes from. -/
  source : String

/-- A paper's statement, in words, of whether a set of features separates two groups of cases.
    It differs from the library's `ReportedSignificanceOutcome`, which states the significance
    of a statistical association, not a diagnostic separation. -/
structure StatedFeatureSeparation where
  /-- the features examined. -/
  features : String
  /-- the groups that are compared. -/
  comparedGroups : String
  /-- whether the paper states the features separate the groups. -/
  separates : Bool
  /-- where it is stated. -/
  basis : String
  /-- where it comes from. -/
  source : String

/-- A paper's statement that a set of cases shared comparable features. `wording` is the
    paper's word for the similarity. -/
structure StatedComparablePresentation where
  /-- the cases. -/
  cases : String
  /-- the features. -/
  features : String
  /-- the paper's word for how alike they were. -/
  wording : String
  /-- whether the paper states that the diagnoses nonetheless differed. -/
  diagnosesDiffered : Bool
  /-- where it comes from. -/
  source : String

/-- A paper's statement that a case, or a set of cases, presented as suspicious for a
    diagnosis. `wording` is the paper's words for the strength of the suspicion. -/
structure StatedDiagnosticSuspicion where
  /-- what the statement is about. -/
  subject : String
  /-- the case number, when it is about one case. -/
  caseNumber : Option Nat
  /-- the diagnosis suggested. -/
  suspected : PleuralTumorFinalDiagnosis
  /-- the paper's words for the strength of the suspicion. -/
  wording : String
  /-- the features the suspicion rests on. -/
  basis : String
  /-- where it comes from. -/
  source : String

/-- Which sides of the chest a pleural finding involves. -/
inductive PleuralSideInvolved where
  /-- the left side only. -/
  | left
  /-- the right side only. -/
  | right
  /-- both sides. -/
  | both
  deriving DecidableEq, Repr

/-- The pleural involvement found at autopsy in one case: the sides, the paper's words for its
    appearance and extent, the maximal thickness, and whether the pleural tumour is a metastasis. -/
structure PleuralSpreadFinding where
  /-- the case number. -/
  caseNumber : Nat
  /-- the sides involved. -/
  sides : PleuralSideInvolved
  /-- the paper's words for the appearance. -/
  appearanceWording : String
  /-- the paper's words for how much of the pleura is involved. -/
  extentWording : String
  /-- the stated maximal thickness, in centimetres. -/
  maxThicknessCm : Option Rat
  /-- whether the final diagnosis makes the pleural tumour a metastasis. -/
  metastatic : Bool
  /-- the primary tumour. -/
  primaryTumor : PleuralTumorFinalDiagnosis
  /-- how it was found. -/
  method : String
  /-- where it comes from. -/
  source : String

/-- the patients of the series. -/
private def caseSeriesPopulation : String :=
  "male patients professionally exposed to silica or asbestos dust and clinically suspected of silicosis or asbestosis, autopsied at the Department of Pathology, University Hospital of Cologne as part of an insurance investigation of occupational lung disease"

/-- how the diagnoses were made. -/
private def caseSeriesMethod : String :=
  "full body autopsy with histopathology; tumour diagnosis according to the current WHO classification after immunohistochemical analysis"

/-- the source. -/
private def caseSeriesSource : String :=
  "this paper, autopsy case series of the authors"

/-- Case 1. -/
def R4012f9902bf41826 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 1, suspectedFor := .silicosis, occupationalDust := .silica,
               asbestosContact := .reportedNo, finalDiagnosis := .papillaryRenalCellCarcinoma,
               finalDiagnosisDetail := "papillary renal cell carcinoma with pleural metastases",
               otherDiagnosis := none, studyGroup := .pseudoGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 2. -/
def R3238a62c932b1ec2 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 2, suspectedFor := .silicosis, occupationalDust := .silica,
               asbestosContact := .reportedNo, finalDiagnosis := .lungAdenocarcinoma,
               finalDiagnosisDetail := "adenocarcinoma of the right lung",
               otherDiagnosis := some "neuroendocrine tumour of the left lung",
               studyGroup := .pseudoGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 3. -/
def R3ea3732ba88e5f62 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 3, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYes,
               finalDiagnosis := .lungAdenocarcinoma,
               finalDiagnosisDetail := "adenocarcinoma of the right lung",
               otherDiagnosis := none, studyGroup := .pseudoGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 4. -/
def R76fea353947acdb5 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 4, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYes,
               finalDiagnosis := .lungAdenocarcinoma,
               finalDiagnosisDetail := "non-differentiated adenocarcinoma of the lung with large-cell neuroendocrine differentiation and diffuse pleural metastasis",
               otherDiagnosis := none, studyGroup := .pseudoGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 5. -/
def R27d594f85ef9e8e9 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 5, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYesInParentheses,
               finalDiagnosis := .lungSquamousCellCarcinoma,
               finalDiagnosisDetail := "non-differentiated keratinizing squamous cell carcinoma of the lung",
               otherDiagnosis := none, studyGroup := .pseudoGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 6. -/
def R09e3256bf51ebc2e : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 6, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYes,
               finalDiagnosis := .pleuralMesothelioma,
               finalDiagnosisDetail := "pleural mesothelioma",
               otherDiagnosis := none, studyGroup := .pleuraGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 7. -/
def Rfb130438d3f4acd0 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 7, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYes,
               finalDiagnosis := .pleuralMesothelioma,
               finalDiagnosisDetail := "pleural mesothelioma",
               otherDiagnosis := none, studyGroup := .pleuraGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- Case 8. -/
def Rc044fa43760b5b09 : Record AutopsyPleuralTumorCase :=
  { value := { caseNumber := 8, suspectedFor := .asbestosisOrMesothelioma,
               occupationalDust := .asbestos, asbestosContact := .reportedYes,
               finalDiagnosis := .pleuralMesothelioma,
               finalDiagnosisDetail := "pleural mesothelioma",
               otherDiagnosis := none, studyGroup := .pleuraGroup,
               population := caseSeriesPopulation, method := caseSeriesMethod,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The Calretinin row of the immunohistochemistry results table. -/
def R6f0a8f4416c3ecaa : Record ImmunostainMarkerRow :=
  { value := { marker := "Calretinin",
               readings := [(1, .negative), (2, .negative), (3, .negative), (4, .negative),
                            (5, .negative), (6, .positive), (7, .positive), (8, .positive)],
               tissue := "tumour tissue of each autopsy case",
               method := "immunohistochemistry with a polyclonal Calretinin antibody (ZYMED)",
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The stated finding that macroscopy and asbestos body and fibre assessment do not separate
    pseudo-mesothelioma from pleural mesothelioma. -/
def Rddea6ba8b785f000 : Record StatedFeatureSeparation :=
  { value := { features := "macroscopic features and qualitative and quantitative assessment of asbestos bodies and fibers",
               comparedGroups := "the pseudo-mesothelioma group and the pleural mesothelioma group of the series",
               separates := false, basis := "stated in the results",
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The stated finding that all cases had comparable clinical, macroscopic and histological
    features but differed in diagnoses. -/
def R025cb63ba8c6ae33 : Record StatedComparablePresentation :=
  { value := { cases := "all cases of the series",
               features := "clinical, macroscopic and histological features",
               wording := "comparable", diagnosesDiffered := true,
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The stated suspicion for pleural mesothelioma of all cases of the series. -/
def Ra08a319776ef1f24 : Record StatedDiagnosticSuspicion :=
  { value := { subject := "all cases of the series", caseNumber := none,
               suspected := .pleuralMesothelioma, wording := "highly suspicious",
               basis := "clinical and macroscopic presentation",
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The stated suspicion for malignant pleural mesothelioma of case 1. -/
def Rf989d58fe37ec08c : Record StatedDiagnosticSuspicion :=
  { value := { subject := "the patient M.H.", caseNumber := some 1,
               suspected := .pleuralMesothelioma, wording := "highly suggestive",
               basis := "clinical, macroscopic and microscopic features",
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- The pleural involvement of case 1 at autopsy. -/
def R0a426155a8c26b2b : Record PleuralSpreadFinding :=
  { value := { caseNumber := 1, sides := .both,
               appearanceWording := "unusual white thickening",
               extentWording := "almost the whole",
               maxThicknessCm := some (2 : Rat), metastatic := true,
               primaryTumor := .papillaryRenalCellCarcinoma,
               method := "autopsy macroscopy; the final diagnosis made after immunohistochemistry",
               source := caseSeriesSource },
    intake := W3194950204_intake }

/-- the eight autopsy cases of this series. -/
def W3194950204_cases : List AutopsyPleuralTumorCase :=
  [R4012f9902bf41826.value, R3238a62c932b1ec2.value, R3ea3732ba88e5f62.value,
   R76fea353947acdb5.value, R27d594f85ef9e8e9.value, R09e3256bf51ebc2e.value,
   Rfb130438d3f4acd0.value, Rc044fa43760b5b09.value]

/-- Claim 1: From the eight cases, only three were real pleural mesotheliomas.

    The series has eight distinct cases. Exactly three of them have the final diagnosis
    pleural mesothelioma. -/
theorem W3194950204_claim_1 :
    W3194950204_cases.map (fun c => c.caseNumber) = [1, 2, 3, 4, 5, 6, 7, 8] ∧
    (W3194950204_cases.filter
      (fun c => decide (c.finalDiagnosis = .pleuralMesothelioma))).length = 3 := by
  decide +kernel

/-- Claim 2: Another three were adenocarcinomas of the lung mimicking pleural mesotheliomas.

    Three cases have the final diagnosis adenocarcinoma of the lung. Each of them is in the
    pseudo-mesothelioma group, the paper's group of neoplasms that mimic pleural mesothelioma.
    The paper states that the cases of the series were highly suspicious for pleural
    mesothelioma. -/
theorem W3194950204_claim_2 :
    (W3194950204_cases.filter
      (fun c => decide (c.finalDiagnosis = .lungAdenocarcinoma))).length = 3 ∧
    (∀ c ∈ W3194950204_cases,
      c.finalDiagnosis = .lungAdenocarcinoma → c.studyGroup = .pseudoGroup) ∧
    Ra08a319776ef1f24.value.suspected = .pleuralMesothelioma := by
  decide +kernel

/-- Claim 3: One had squamous cell carcinoma of the lung.

    One case of the series has the final diagnosis squamous cell carcinoma of the lung. -/
theorem W3194950204_claim_3 :
    (W3194950204_cases.filter
      (fun c => decide (c.finalDiagnosis = .lungSquamousCellCarcinoma))).length = 1 := by
  decide +kernel

/-- Claim 4: Lastly, one patient had an extraordinary case of papillary renal cell carcinoma metastasizing universally in both pleura lobes.

    Proved part: one case (case 1) has the final diagnosis papillary renal cell carcinoma.
    Its pleural tumour is a metastasis of that carcinoma, and the pleural involvement found
    at autopsy is on both sides of the chest.
    not stated: extraordinary: the paper calls the case extraordinary and rare but gives no criterion for it.
    not stated: universally: the paper describes the extent only as thickening of almost the whole pleura and gives no criterion for universal involvement. -/
theorem W3194950204_claim_4 :
    (W3194950204_cases.filter
      (fun c => decide (c.finalDiagnosis = .papillaryRenalCellCarcinoma))).length = 1 ∧
    R4012f9902bf41826.value.finalDiagnosis = .papillaryRenalCellCarcinoma ∧
    R0a426155a8c26b2b.value.caseNumber = R4012f9902bf41826.value.caseNumber ∧
    R0a426155a8c26b2b.value.sides = .both ∧
    R0a426155a8c26b2b.value.metastatic = true ∧
    R0a426155a8c26b2b.value.primaryTumor = .papillaryRenalCellCarcinoma := by
  decide +kernel

/-- Claim 5: Due to striking morphological similarities, the exact final diagnosis was only possible after extended immunohistochemical analysis of the tissues.

    Proved part: the paper states that the cases had comparable clinical, macroscopic and
    histological features but differed in diagnoses. It also states that macroscopic
    features and the assessment of asbestos bodies and fibers do not separate
    pseudo-mesothelioma from pleural mesothelioma. Immunohistochemistry does: in every case,
    Calretinin is positive exactly when the case is in the pleural mesothelioma group.
    not stated: striking: the paper gives no criterion for the degree of morphological similarity. -/
theorem W3194950204_claim_5 :
    R025cb63ba8c6ae33.value.diagnosesDiffered = true ∧
    Rddea6ba8b785f000.value.separates = false ∧
    (∀ c ∈ W3194950204_cases, ∃ r ∈ R6f0a8f4416c3ecaa.value.readings,
        r.1 = c.caseNumber ∧
        decide (r.2 = .positive) = decide (c.studyGroup = .pleuraGroup)) := by
  decide +kernel

/-- Claim 6: not only is it difficult to distinguish between real or pseudo pleural mesothelioma in patients having had contact with asbestos.

    Proved part: among cases whose asbestos contact is printed "Yes", some have pleural
    mesothelioma and some have another tumour. The paper states that macroscopic features and
    the assessment of asbestos bodies and fibers do not separate the two groups.
    not stated: difficult: the paper gives no criterion for when a distinction counts as difficult. -/
theorem W3194950204_claim_6 :
    (∃ c ∈ W3194950204_cases,
      c.asbestosContact = .reportedYes ∧ c.finalDiagnosis = .pleuralMesothelioma) ∧
    (∃ c ∈ W3194950204_cases,
      c.asbestosContact = .reportedYes ∧ c.finalDiagnosis ≠ .pleuralMesothelioma) ∧
    Rddea6ba8b785f000.value.separates = false := by
  decide +kernel

/-- Claim 7: Even patients with no evidence of asbestos contact can have clinical and pathological events strongly suggesting asbestosis and mesothelioma, without having it.

    Proved part: case 1 has no asbestos contact and a final diagnosis other than pleural
    mesothelioma. The paper states that this case presents clinical, macroscopic and
    microscopic features highly suggestive for malignant pleural mesothelioma.
    not stated: asbestosis: the paper states case 1's features as suggestive of mesothelioma only, gives no test by which they suggest asbestosis, and records case 1 as suspected of silicosis. -/
theorem W3194950204_claim_7 :
    R4012f9902bf41826.value.asbestosContact = .reportedNo ∧
    R4012f9902bf41826.value.finalDiagnosis ≠ .pleuralMesothelioma ∧
    Rf989d58fe37ec08c.value.caseNumber = some R4012f9902bf41826.value.caseNumber ∧
    Rf989d58fe37ec08c.value.suspected = .pleuralMesothelioma := by
  decide +kernel

end Organum
