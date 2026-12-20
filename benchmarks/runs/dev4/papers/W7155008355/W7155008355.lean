import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W7155008355_intake : Intake :=
  { source := "sha256:737a652a6bdaa1634bda1a314e00d7c67d7016f0e30281f7cd070070ce38e163", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+8a0f05590685", submitter := "organum-reader" }

/-- something reported about one patient, with when it holds and where it is stated.
    Unlike `ShareStatement`, it speaks of a single person and not of a share of a group. -/
structure SinglePatientFinding (α : Type) where
  patient : String
  finding : String
  value   : α
  timing  : String
  source  : StatedSource

/-- how a stated number bounds the amount it is given for. -/
inductive StatedBound where
  | equal
  | lessThan
  | moreThan
  deriving DecidableEq, Repr

/-- an amount as a source states it: a number, its unit, and whether the amount is
    said to equal, lie below or lie above that number. Unlike `DurationSpan`, it
    carries a number. -/
structure StatedAmount where
  bound  : StatedBound
  amount : Rat
  unit   : String

/-- how a tumour marker is reported: by sign, or by a score. A score is kept as a
    score, with no sign attached unless the source attaches one. -/
inductive MarkerReading where
  | positive
  | negative
  | score (n : Nat)
  deriving DecidableEq, Repr

/-- the biological profile reported for a breast tumour sample. `erbbReceptor` is the
    marker written Cerb-B2 or HER2, `proliferationPercent` is the Ki-67 index in
    percent, and `molecularSubtype` is `none` when the source names no subtype. -/
structure BreastTumourProfile where
  sample               : String
  histology            : String
  estrogenReceptor     : MarkerReading
  progesteroneReceptor : MarkerReading
  erbbReceptor         : MarkerReading
  proliferationPercent : Rat
  molecularSubtype     : Option String

/-- a course of chemotherapy as actually received; `dose` is `none` when the source
    does not give it. -/
structure ChemotherapyReceived where
  agent  : String
  intent : String
  cycles : Nat
  dose   : Option String

/-- the tumour profile reported from the biopsy of the breast mass. -/
def Rc755db0d5096c0b9 : Record (SinglePatientFinding BreastTumourProfile) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "biological profile of the breast tumour"
        value :=
          { sample := "trucut biopsy"
            histology := "papillary carcinoma"
            estrogenReceptor := .positive
            progesteroneReceptor := .positive
            erbbReceptor := .negative
            proliferationPercent := 10
            molecularSubtype := none }
        timing := "before neoadjuvant chemotherapy"
        source :=
          { place := "Case Presentation"
            cited := []
            obtained := "biopsy report quoted by the authors; assay methods and cut-offs not stated" } }
    intake := W7155008355_intake }

/-- the tumour profile reported from the mastectomy specimen. -/
def Rd805ad0c3e18602c : Record (SinglePatientFinding BreastTumourProfile) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "biological profile of the breast tumour"
        value :=
          { sample := "mastectomy material"
            histology := "invasive breast carcinoma showing focal micropapillary, predominantly papillary features"
            estrogenReceptor := .positive
            progesteroneReceptor := .positive
            erbbReceptor := .score 2
            proliferationPercent := 20
            molecularSubtype := none }
        timing := "after neoadjuvant chemotherapy, at surgery"
        source :=
          { place := "Case Presentation"
            cited := []
            obtained := "postoperative pathology result; assay methods and cut-offs not stated" } }
    intake := W7155008355_intake }

/-- the neoadjuvant chemotherapy the patient received. -/
def R4fc4b211ddd96522 : Record (SinglePatientFinding ChemotherapyReceived) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "chemotherapy received"
        value :=
          { agent := "paclitaxel"
            intent := "neoadjuvant"
            cycles := 6
            dose := none }
        timing := "before surgery"
        source :=
          { place := "Case Presentation"
            cited := []
            obtained := "clinical course reported by the authors" } }
    intake := W7155008355_intake }

/-- the reported size of the tumour response to neoadjuvant chemotherapy. -/
def Rdcf46db3dd525895 : Record (SinglePatientFinding StatedAmount) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "tumour response to neoadjuvant chemotherapy"
        value := { bound := .lessThan, amount := 50, unit := "percent" }
        timing := "after neoadjuvant chemotherapy"
        source :=
          { place := "Case Presentation, following the pathology result of the mastectomy material"
            cited := []
            obtained := "observed; what the percentage is a percentage of, and the method, are not stated" } }
    intake := W7155008355_intake }

/-- the mass was not reduced during neoadjuvant chemotherapy. -/
def R6aa00c1526b8c110 : Record (SinglePatientFinding Bool) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "whether there was a reduction in the breast mass"
        value := false
        timing := "by the time neoadjuvant chemotherapy was terminated"
        source :=
          { place := "Case Presentation"
            cited := []
            obtained := "reported by the authors as a reason to operate; how the mass was assessed is not stated" } }
    intake := W7155008355_intake }

/-- the patient was considered unresponsive to neoadjuvant chemotherapy. -/
def R3b975ce605252226 : Record (SinglePatientFinding Bool) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "whether the patient was considered responsive to treatment"
        value := false
        timing := "during neoadjuvant chemotherapy, before surgery was planned"
        source :=
          { place := "Discussion"
            cited := []
            obtained := "clinical judgement, based on progression of wounds, deepening ulcers and the need for frequent blood transfusions" } }
    intake := W7155008355_intake }

/-- how long the patient had had the breast mass. -/
def R3d22b459c177229d : Record (SinglePatientFinding StatedAmount) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "time for which the breast mass had been present"
        value := { bound := .equal, amount := 10, unit := "years" }
        timing := "before diagnosis"
        source :=
          { place := "Introduction"
            cited := []
            obtained := "stated by the authors; how it was established is not stated there" } }
    intake := W7155008355_intake }

/-- how long the patient said she had had the wounds on the breast. -/
def R7e29464dbf850c38 : Record (SinglePatientFinding StatedAmount) :=
  { value :=
      { patient := "the woman with locally advanced breast carcinoma described in the case report"
        finding := "time for which the ulcerated wounds on the left breast had been present"
        value := { bound := .moreThan, amount := 10, unit := "years" }
        timing := "at presentation"
        source :=
          { place := "Case Presentation"
            cited := []
            obtained := "stated by the patient" } }
    intake := W7155008355_intake }

end Organum
