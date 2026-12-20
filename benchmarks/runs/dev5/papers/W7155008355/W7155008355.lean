import Organum.Core
import Organum.W2161813623

/-!
# W7155008355

What a single-patient case report says about a breast tumour's biology, how long
it had been present, its size and spread, and how it responded to treatment.
There is no theorem here: the paper asserts that treatment response in breast
cancer is primarily determined by tumour biology, but it describes one patient,
compares no determinants of response, and gives no test for "primarily
determined".
-/

namespace Organum

/-- how this file came in. -/
def W7155008355_intake : Intake :=
  { source := "sha256:737a652a6bdaa1634bda1a314e00d7c67d7016f0e30281f7cd070070ce38e163", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+d2e853ee29a0", submitter := "organum-reader" }

/-- One patient described in a case report. Differs from `ArmedExperiment`,
    which describes an experiment with treatment arms: here there is a single
    subject and no comparison. -/
structure ReportedPatientCase where
  /-- who the patient is, in words. -/
  description : String
  /-- how the patient was chosen for the report; `none` if not said. -/
  selection : Option String
  /-- where the case is reported. -/
  origin : ReportOrigin

/-- The state of a patient of a case report at first presentation. -/
structure PatientBaselineReport where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- age in years. -/
  ageYears : Nat
  /-- whether the patient is reported as postmenopausal. -/
  postmenopausal : Bool
  /-- the ECOG performance status. -/
  ecogStatus : Nat

/-- What a pathology report gives for one receptor: positive, negative, or a
    staining score that the report does not itself call positive or negative. -/
inductive ReceptorStainFinding where
  /-- reported as positive. -/
  | positive
  /-- reported as negative. -/
  | negative
  /-- reported only as a score. -/
  | score (value : Nat)
  deriving Repr, DecidableEq

/-- The receptor findings, proliferation index and histology that a pathology
    report gives for one tissue sample of a patient's tumour. -/
structure TumourReceptorProfile where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the tissue examined and when it was taken. -/
  sample : String
  /-- the oestrogen receptor (ER) finding. -/
  oestrogenReceptor : ReceptorStainFinding
  /-- the progesterone receptor (PR) finding. -/
  progesteroneReceptor : ReceptorStainFinding
  /-- the HER2 (Cerb-B2) finding. -/
  herTwoReceptor : ReceptorStainFinding
  /-- the Ki-67 proliferation index, in percent. -/
  proliferationIndexPercent : Rat
  /-- the histological type reported. -/
  histology : String

/-- The extent of a tumour as given by one method at one time. -/
structure TumourExtentReport where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- how the extent was obtained. -/
  method : String
  /-- when it was obtained, relative to treatment. -/
  timing : String
  /-- the dimensions, in the order reported. -/
  dimensions : List Rat
  /-- the unit of the dimensions. -/
  measuredIn : String
  /-- whether the paper calls the value approximate. -/
  approximate : Bool

/-- Whether a reported duration is given as such or as a lower bound. -/
inductive ReportedDurationBound where
  /-- the duration is given without a qualifier. -/
  | asGiven
  /-- the duration is reported as more than the number given. -/
  | moreThan
  deriving Repr, DecidableEq

/-- How long a sign of disease had been present before diagnosis. -/
structure SignDurationReport where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the sign. -/
  sign : String
  /-- whether the number is the duration or a lower bound. -/
  bound : ReportedDurationBound
  /-- the number of years. -/
  years : Rat
  /-- how the duration is known; `none` if not said. -/
  obtainedBy : Option String

/-- A finding on whether a tumour had spread to some site. -/
structure TumourSpreadFinding where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the site examined. -/
  site : String
  /-- how it was examined. -/
  method : String
  /-- whether spread was found. -/
  spreadFound : Bool
  /-- the number of specimens with spread and the number examined, if given. -/
  involvedOfExamined : Option (Nat × Nat)

/-- A course of chemotherapy that a patient actually received. -/
structure ChemotherapyCourse where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the drug. -/
  drug : String
  /-- the place of the course in the treatment plan. -/
  role : String
  /-- the number of cycles received. -/
  cyclesReceived : Nat

/-- What is reported about a tumour's response to treatment. The cases are kept
    apart because a judgement, a lack of shrinkage and a graded response are
    different observations. -/
inductive TumourResponseFinding where
  /-- the mass did not become smaller. -/
  | noReductionInMass
  /-- the response was below the given percentage. -/
  | responseBelowPercent (percent : Rat)
  /-- the patient was judged unresponsive, on the grounds listed. -/
  | judgedUnresponsive (grounds : List String)

/-- A report of how one patient's tumour responded to a treatment. Differs from
    `ArmOutcomeCount`, which counts outcomes over the units of an arm. -/
structure TumourResponseReport where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the treatment. -/
  treatment : String
  /-- what was found. -/
  finding : TumourResponseFinding
  /-- how the response was assessed; `none` if not said. -/
  assessedBy : Option String
  /-- the scale or definition of response used; `none` if not said. -/
  scale : Option String

/-- What is reported of a patient over a period after surgery. -/
structure PostSurgicalFollowUp where
  /-- the patient. -/
  patient : ReportedPatientCase
  /-- the treatments given after surgery. -/
  treatmentsAfterSurgery : List String
  /-- the length of follow-up in years. -/
  years : Rat
  /-- whether recurrence was reported. -/
  recurrence : Bool

/-- A general statement about how a type of tumour behaves, not an observation
    of one patient. -/
structure TumourTypeCourseReport where
  /-- the type of tumour. -/
  tumourType : String
  /-- the behaviour attributed to it. -/
  behaviour : String
  /-- what the behaviour is attributed to; `none` if not said. -/
  attributedTo : Option String
  /-- where the statement comes from. -/
  origin : ReportOrigin

/-- The patient of this case report. -/
def longstandingBreastMassCase : ReportedPatientCase :=
  { description := "a woman with a longstanding ulcerated mass of the left breast who had avoided medical consultation because of hospital phobia and came to the emergency department with dyspnea"
    selection := none
    origin := ReportOrigin.thisPaper }

/-- The patient's age, menopausal state and performance status at presentation. -/
def R0b8bf1b57b3c0172 : Record PatientBaselineReport :=
  { value :=
      { patient := longstandingBreastMassCase
        ageYears := 77
        postmenopausal := true
        ecogStatus := 2 }
    intake := W7155008355_intake }

/-- Receptors, proliferation index and histology of the biopsy taken before
    treatment. -/
def R0304e3813d453a0a : Record TumourReceptorProfile :=
  { value :=
      { patient := longstandingBreastMassCase
        sample := "trucut biopsy, taken before chemotherapy"
        oestrogenReceptor := ReceptorStainFinding.positive
        progesteroneReceptor := ReceptorStainFinding.positive
        herTwoReceptor := ReceptorStainFinding.negative
        proliferationIndexPercent := 10
        histology := "papillary carcinoma" }
    intake := W7155008355_intake }

/-- Receptors, proliferation index and histology of the mastectomy material,
    taken after chemotherapy. -/
def Re080fdf06cff4115 : Record TumourReceptorProfile :=
  { value :=
      { patient := longstandingBreastMassCase
        sample := "mastectomy material, taken after neoadjuvant chemotherapy"
        oestrogenReceptor := ReceptorStainFinding.positive
        progesteroneReceptor := ReceptorStainFinding.positive
        herTwoReceptor := ReceptorStainFinding.score 2
        proliferationIndexPercent := 20
        histology := "invasive breast carcinoma showing focal micropapillary, predominantly papillary features, with lymphatic invasion and no perineural or vascular invasion" }
    intake := W7155008355_intake }

/-- Extent of the mass on ultrasound before treatment. -/
def R5ea34a53d092a662 : Record TumourExtentReport :=
  { value :=
      { patient := longstandingBreastMassCase
        method := "ultrasound, as far as the breast could be evaluated"
        timing := "before chemotherapy"
        dimensions := [110, 50]
        measuredIn := "mm"
        approximate := true }
    intake := W7155008355_intake }

/-- Widest diameter of the mass on MRI before treatment. -/
def R956b2fcaff48773a : Record TumourExtentReport :=
  { value :=
      { patient := longstandingBreastMassCase
        method := "MRI, diameter at the widest point"
        timing := "before chemotherapy"
        dimensions := [10]
        measuredIn := "cm"
        approximate := true }
    intake := W7155008355_intake }

/-- Extent of the carcinoma in the mastectomy material. -/
def Rb638302a809b74c2 : Record TumourExtentReport :=
  { value :=
      { patient := longstandingBreastMassCase
        method := "pathology of the mastectomy material"
        timing := "after neoadjuvant chemotherapy"
        dimensions := [10.5, 0.5]
        measuredIn := "cm"
        approximate := false }
    intake := W7155008355_intake }

/-- How long the breast mass had been present, as the introduction gives it. -/
def R8a3a02a7a6af8340 : Record SignDurationReport :=
  { value :=
      { patient := longstandingBreastMassCase
        sign := "breast mass"
        bound := ReportedDurationBound.asGiven
        years := 10
        obtainedBy := none }
    intake := W7155008355_intake }

/-- How long the ulcerated wounds had been present, as the patient stated. -/
def R510da504ea6c0dbe : Record SignDurationReport :=
  { value :=
      { patient := longstandingBreastMassCase
        sign := "deep ulcerated wounds on the left breast"
        bound := ReportedDurationBound.moreThan
        years := 10
        obtainedBy := some "the patient's own statement" }
    intake := W7155008355_intake }

/-- Staging by CT before treatment found no metastasis. -/
def Rdfe9bd903a38024b : Record TumourSpreadFinding :=
  { value :=
      { patient := longstandingBreastMassCase
        site := "thorax, abdomen and pelvis"
        method := "contrast-enhanced CT for staging, before chemotherapy"
        spreadFound := false
        involvedOfExamined := none }
    intake := W7155008355_intake }

/-- The biopsied axillary lymph node was compatible with metastasis. -/
def R1695b36101c20f20 : Record TumourSpreadFinding :=
  { value :=
      { patient := longstandingBreastMassCase
        site := "axillary lymph node"
        method := "biopsy before chemotherapy, reported as compatible with metastasis"
        spreadFound := true
        involvedOfExamined := none }
    intake := W7155008355_intake }

/-- Axillary lymph nodes with carcinoma metastasis among those dissected. -/
def Ra63ec5713190ab74 : Record TumourSpreadFinding :=
  { value :=
      { patient := longstandingBreastMassCase
        site := "axillary lymph nodes"
        method := "pathology of the nodes dissected at surgery, after chemotherapy"
        spreadFound := true
        involvedOfExamined := some (6, 40) }
    intake := W7155008355_intake }

/-- The chemotherapy the patient received before surgery. -/
def R1529c43746a18dc7 : Record ChemotherapyCourse :=
  { value :=
      { patient := longstandingBreastMassCase
        drug := "paclitaxel"
        role := "neoadjuvant"
        cyclesReceived := 6 }
    intake := W7155008355_intake }

/-- The mass did not shrink under neoadjuvant chemotherapy. -/
def Ra51bf8fa5f02cf1e : Record TumourResponseReport :=
  { value :=
      { patient := longstandingBreastMassCase
        treatment := "neoadjuvant paclitaxel chemotherapy"
        finding := TumourResponseFinding.noReductionInMass
        assessedBy := none
        scale := none }
    intake := W7155008355_intake }

/-- The degree of tumour response to neoadjuvant chemotherapy reported with the
    surgical pathology. The paper does not say what the percentage is of. -/
def Rb5b8366439e6e103 : Record TumourResponseReport :=
  { value :=
      { patient := longstandingBreastMassCase
        treatment := "neoadjuvant chemotherapy"
        finding := TumourResponseFinding.responseBelowPercent 50
        assessedBy := some "reported with the pathology of the surgical specimen"
        scale := none }
    intake := W7155008355_intake }

/-- The patient was considered unresponsive to neoadjuvant chemotherapy, with
    the grounds the paper gives. -/
def R268ecff903bc0fc1 : Record TumourResponseReport :=
  { value :=
      { patient := longstandingBreastMassCase
        treatment := "neoadjuvant chemotherapy"
        finding := TumourResponseFinding.judgedUnresponsive
          ["progression of wounds", "deepening ulcers",
           "need for frequent blood transfusions during chemotherapy"]
        assessedBy := none
        scale := none }
    intake := W7155008355_intake }

/-- Follow-up after surgery, with the postoperative treatment as the case
    presentation gives it: radiotherapy and hormone therapy. -/
def R71fb78eb2972fdd4 : Record PostSurgicalFollowUp :=
  { value :=
      { patient := longstandingBreastMassCase
        treatmentsAfterSurgery := ["radiotherapy", "hormone therapy"]
        years := 1
        recurrence := false }
    intake := W7155008355_intake }

/-- The same follow-up, with the postoperative treatment as the discussion gives
    it: radiotherapy alone. -/
def R4e99e57191067869 : Record PostSurgicalFollowUp :=
  { value :=
      { patient := longstandingBreastMassCase
        treatmentsAfterSurgery := ["radiotherapy"]
        years := 1
        recurrence := false }
    intake := W7155008355_intake }

/-- Cited background: papillary carcinoma of the breast progresses slowly. -/
def R257848804acb1f6c : Record TumourTypeCourseReport :=
  { value :=
      { tumourType := "papillary carcinoma of the breast"
        behaviour := "progresses slowly"
        attributedTo := some "its biology"
        origin := ReportOrigin.cited
          "Rehman et al., Papillary carcinoma of breast: Clinicopathological characteristics, management, and survival" }
    intake := W7155008355_intake }

end Organum
