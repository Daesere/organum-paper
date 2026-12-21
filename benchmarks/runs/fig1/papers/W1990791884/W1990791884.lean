import Organum.Core
import Organum.W7164815919

namespace Organum

/-- how this file came in. -/
def W1990791884_intake : Intake :=
  { source := "sha256:6bd213a15f2742f0a1d310fa08f1a7bfc32766a28a20edfaffe632909590cf89", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+08d351e09490", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 3):

Claim 3: There is paramagnetic mineralization deposition in brain gray nuclei of WD patients
No theorem. The paper measures no mineral or iron content. It measures only phase values on
SWI-filtered phase images. Deposition is the authors' interpretation of reduced phase values.
The paper itself says that the contribution of copper to the susceptibility effect has not
been determined, and that the exact nature of the hypointense lesions is still obscure.
-/

/-- A deep gray-matter nucleus of the brain in which a regional MRI measure is taken.
    No library word names brain nuclei. -/
inductive BrainGrayNucleus where
  /-- head of the caudate nucleus (HCN). -/
  | headOfCaudateNucleus
  /-- globus pallidus (GP). -/
  | globusPallidus
  /-- putamen (PUT). -/
  | putamen
  /-- thalamus (THA). -/
  | thalamus
  /-- substantia nigra (SN). -/
  | substantiaNigra
  /-- red nucleus (RN). -/
  | redNucleus
  deriving DecidableEq, Repr

/-- A comparison between patients and healthy controls of a regional MRI measure taken in a
    set of brain nuclei, as a paper states it in words: the direction, whether the difference
    is significant, the test, and the printed P bound. The group means are not printed.
    It differs from `ReportedSignificanceOutcome`, which is the association of a blink
    measure with a species factor across species, not a patient-control comparison of a
    measure within subjects' brains. -/
structure RegionalGroupComparisonStatement where
  /-- the nuclei the statement covers. -/
  nuclei : List BrainGrayNucleus
  /-- which hemispheres, and how they enter the test. -/
  sides : String
  /-- the measure compared and how it was taken. -/
  measure : String
  /-- the patients. -/
  patientGroup : String
  /-- number of patients. -/
  patientCount : Nat
  /-- the controls. -/
  controlGroup : String
  /-- number of controls. -/
  controlCount : Nat
  /-- whether the paper states the measure is lower in patients than in controls. -/
  patientsStatedLower : Bool
  /-- whether the paper states the difference is significant. -/
  statedSignificant : Bool
  /-- the test. -/
  test : String
  /-- the P value as printed with this statement. -/
  p : PValueAsReported
  /-- where in the paper the statement sits and where the group means are shown. -/
  placement : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A paper's statement of the nucleus in which a patient-control difference is largest,
    among a set of nuclei. The size of the differences is not printed. -/
structure LargestGroupDifferenceStatement where
  /-- the measure whose difference is compared. -/
  measure : String
  /-- the patients. -/
  patientGroup : String
  /-- the controls. -/
  controlGroup : String
  /-- the nuclei compared. -/
  among : List BrainGrayNucleus
  /-- the nucleus with the largest difference, as stated. -/
  largestAt : BrainGrayNucleus
  /-- which hemispheres. -/
  sides : String
  /-- what the statement rests on. -/
  basis : String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- A paper's statement of whether the acquired images of a study were judged acceptable
    for analysis. `judgedBy` and `criterion` are `none` when the paper does not say who
    judged or by what criterion. -/
structure ImageAcceptabilityJudgement where
  /-- the images judged. -/
  images : String
  /-- whose images. -/
  groups : String
  /-- whether all images were stated to be acceptable. -/
  allJudgedAcceptable : Bool
  /-- who judged, when stated. -/
  judgedBy : Option String
  /-- by what criterion, when stated. -/
  criterion : Option String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- the measure compared. -/
private def wdPhaseMeasure : String :=
  "mean phase value on SWI-filtered (high-pass filtered) phase images, from regions of interest traced manually on the largest area of each nucleus, each measured three times and averaged; unit not stated"

/-- the patients. -/
private def wdPatients : String :=
  "patients with Wilson's disease enrolled at the First Affiliated Hospital of Anhui Medical University, diagnosed by clinical symptoms, abnormal copper metabolism and the Kayser-Fleischer ring"

/-- the controls. -/
private def wdControls : String :=
  "age- and sex-matched healthy individuals free from any neurological or medical conditions"

/-- which sides. -/
private def wdSides : String :=
  "bilateral; the text does not say whether left and right nuclei were tested separately or pooled"

/-- the test. -/
private def wdTest : String :=
  "two-sample (Student's) t-test of mean phase values between patients and controls, computed in IBM SPSS"

/-- the source. -/
private def wdSource : String :=
  "this paper, measured by the authors"

/-- Patient-control comparison of phase values in the six nuclei, as stated in the abstract. -/
def R64f5c9dfc8fe9bd1 : Record RegionalGroupComparisonStatement :=
  { value :=
      { nuclei := [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
                   .substantiaNigra, .redNucleus],
        sides := wdSides, measure := wdPhaseMeasure,
        patientGroup := wdPatients, patientCount := 33,
        controlGroup := wdControls, controlCount := 18,
        patientsStatedLower := true, statedSignificant := true,
        test := wdTest, p := .below (0.001 : Rat),
        placement := "abstract, Results; group means shown only in plots, not printed in the text",
        source := wdSource },
    intake := W1990791884_intake }

/-- Patient-control comparison of phase values in the six nuclei, as stated in the Results
    section, which prints a different P bound from the abstract. -/
def Rf60a4caf684f7bbc : Record RegionalGroupComparisonStatement :=
  { value :=
      { nuclei := [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
                   .substantiaNigra, .redNucleus],
        sides := wdSides, measure := wdPhaseMeasure,
        patientGroup := wdPatients, patientCount := 33,
        controlGroup := wdControls, controlCount := 18,
        patientsStatedLower := true, statedSignificant := true,
        test := wdTest, p := .below (0.005 : Rat),
        placement := "Results section; the Discussion repeats this P bound; group means shown only in plots, not printed in the text",
        source := wdSource },
    intake := W1990791884_intake }

/-- The study's stated significance criterion. -/
def R3bc89012bcedcde4 : Record StatedSignificanceLevel :=
  { value :=
      { test := "two-sample t-tests comparing mean phase values of gray matter nuclei between patients and controls",
        alpha := (0.05 : Rat), source := "this paper, methods" },
    intake := W1990791884_intake }

/-- The nucleus with the largest patient-control difference, as stated in the Results. -/
def R5d5568fd28360cf2 : Record LargestGroupDifferenceStatement :=
  { value :=
      { measure := "signal intensity (the Results speak of signal intensity; the abstract of phase values)",
        patientGroup := wdPatients, controlGroup := wdControls,
        among := [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
                  .substantiaNigra, .redNucleus],
        largestAt := .putamen, sides := "bilateral",
        basis := "stated in the text; the differences themselves are shown only in plots",
        source := wdSource },
    intake := W1990791884_intake }

/-- Whether the acquired images were acceptable for analysis. -/
def R23cf343f476a7c08 : Record ImageAcceptabilityJudgement :=
  { value :=
      { images := "conventional MRI and SWI images of the study",
        groups := "Wilson's disease patients and healthy controls",
        allJudgedAcceptable := true, judgedBy := none, criterion := none,
        source := wdSource },
    intake := W1990791884_intake }

/-- Claim 1: The mean phase values for the bilateral head of the caudate nuclei, globus pallidus, putamen, thalamus, substantia nigra, and red nucleus were significantly lower than those in the control group (P < 0.001)

    Both readings of the text (abstract and Results) state that the phase values of all six
    nuclei are lower in patients than in controls, and their P bounds meet the paper's
    criterion P < 0.05. The bound P < 0.001 is printed only in the abstract reading; the
    Results reading prints P < 0.005. -/
theorem W1990791884_claim_1 :
    R64f5c9dfc8fe9bd1.value.nuclei =
      [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
       .substantiaNigra, .redNucleus] ∧
    R64f5c9dfc8fe9bd1.value.patientsStatedLower = true ∧
    R64f5c9dfc8fe9bd1.value.p = .below (0.001 : Rat) ∧
    ReportedPValueBelowLevel R64f5c9dfc8fe9bd1.value.p R3bc89012bcedcde4.value.alpha = true ∧
    Rf60a4caf684f7bbc.value.nuclei =
      [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
       .substantiaNigra, .redNucleus] ∧
    Rf60a4caf684f7bbc.value.patientsStatedLower = true ∧
    ReportedPValueBelowLevel Rf60a4caf684f7bbc.value.p R3bc89012bcedcde4.value.alpha = true := by
  decide +kernel

/-- Claim 2: bilateral putamen was most strongly affected

    Read as the paper's own statement that the patient-control difference was largest in
    bilateral putamen, among the six nuclei measured. -/
theorem W1990791884_claim_2 :
    R5d5568fd28360cf2.value.among =
      [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
       .substantiaNigra, .redNucleus] ∧
    R5d5568fd28360cf2.value.largestAt = .putamen := by
  decide +kernel

/-- Claim 4: SWI is an effective method to evaluate these structures

    Proved part: all images were judged acceptable for analysis, and phase values measured
    on SWI-filtered phase images in all six gray nuclei differed between patients and
    controls, with a P bound that meets the paper's criterion P < 0.05.
    not stated: effective: the paper gives no criterion for when an imaging method counts as effective (no sensitivity, specificity or comparison with a reference standard). -/
theorem W1990791884_claim_4 :
    R23cf343f476a7c08.value.allJudgedAcceptable = true ∧
    R64f5c9dfc8fe9bd1.value.nuclei =
      [.headOfCaudateNucleus, .globusPallidus, .putamen, .thalamus,
       .substantiaNigra, .redNucleus] ∧
    R64f5c9dfc8fe9bd1.value.patientsStatedLower = true ∧
    ReportedPValueBelowLevel R64f5c9dfc8fe9bd1.value.p R3bc89012bcedcde4.value.alpha = true := by
  decide +kernel

end Organum
