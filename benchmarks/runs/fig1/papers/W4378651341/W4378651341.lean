import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4378651341_intake : Intake :=
  { source := "sha256:b91d6468968709b01e820174d30a3471608915e39cdf3ad8fe578ca08a602bbf", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-- A change in a coal seam's reflected seismic wave where the seam has been
    mined out into a goaf, compared with the reflection of the normal (unmined)
    seam. No library word describes a seismic reflection response. -/
inductive CoalSeamReflectionChange where
  /-- a fault (break) in the reflection wave group -/
  | waveGroupBreak
  /-- the reflected energy is enhanced -/
  | energyEnhanced
  /-- the reflected energy becomes weaker -/
  | energyWeakened
  /-- the frequency of the reflection is reduced -/
  | frequencyReduced
  /-- the reflection shows a concave phase, which the paper calls obvious -/
  | concavePhase
  /-- the continuity of the reflection becomes worse -/
  | continuityWorse
  deriving Repr, DecidableEq

/-- The reflected-wave response of goafs as seen in seismic data. It gives what
    the response is of, the survey that produced the data, which data show it,
    and where the description comes from. `common` lists the changes present in
    every case. `patterns` lists the alternative sets of further changes, one per
    case the paper shows. -/
structure GoafReflectionResponse where
  /-- what the response is of -/
  target : String
  /-- the survey that produced the data -/
  survey : String
  /-- which data show the response -/
  data : String
  /-- changes present in every shown case -/
  common : List CoalSeamReflectionChange
  /-- alternative sets of further changes, one per shown case -/
  patterns : List (List CoalSeamReflectionChange)
  /-- where the description comes from -/
  source : String
  deriving Repr

/-- How a paper words the agreement between its predictions and later
    observations. -/
inductive ReportedAgreementLevel where
  /-- worded as consistent -/
  | consistent
  /-- worded as basically consistent -/
  | basicallyConsistent
  /-- worded as inconsistent -/
  | inconsistent
  deriving Repr, DecidableEq

/-- A paper's own statement of how its predictions agreed with later ground
    truth such as drilling and testing. It gives what was predicted, what the
    prediction was checked against, the agreement level as worded, and who judged
    it. It differs from `ReportedStandardAssessment` (W2289624808), which gives a
    verdict against a mapping precision standard. Here the comparison is between
    predictions and later observations, and agreement is graded by wording. -/
structure ReportedPredictionCheck where
  /-- what was predicted -/
  predicted : String
  /-- what the prediction was checked against -/
  checkedAgainst : String
  /-- the agreement as the paper words it -/
  agreement : ReportedAgreementLevel
  /-- who made the judgement -/
  assessedBy : String
  deriving Repr

/-- The result of a verification borehole drilled into a predicted goaf. It
    gives the hole's name, the number of the predicted goaf it lies in (`none`
    if not stated), what its findings were compared with, the coal seams at whose
    depth section no coal core was found, and the log observations (paraphrased). -/
structure BoreholeCoalCoreCheck where
  /-- the hole's name -/
  hole : String
  /-- number of the predicted goaf the hole lies in -/
  predictedGoafNumber : Option Nat
  /-- what the findings were compared with -/
  comparedWith : String
  /-- coal seams at whose depth section no coal core was found -/
  seamsWithoutCoalCore : List Nat
  /-- log observations, paraphrased -/
  logObservations : List String
  deriving Repr

/-- Goaf reflected-wave response in this study's seismic data, reading A: the
    break in the wave group is common to both shown cases. -/
def R54422d4dc4ed6bc5 : Record GoafReflectionResponse :=
  { value :=
      { target := "coal-seam goafs in the study area"
        survey := "high-density three-dimensional seismic survey of this study"
        data := "seismic profiles of this study, Figure 11a and Figure 11b"
        common := [CoalSeamReflectionChange.waveGroupBreak]
        patterns :=
          [[CoalSeamReflectionChange.energyEnhanced, CoalSeamReflectionChange.frequencyReduced,
            CoalSeamReflectionChange.concavePhase],
           [CoalSeamReflectionChange.energyWeakened, CoalSeamReflectionChange.continuityWorse]]
        source := "this paper" }
    intake := W4378651341_intake }

/-- Goaf reflected-wave response in this study's seismic data, reading B: the
    break in the wave group belongs only to the first shown case (Figure 11a). -/
def Rd66584dff7c8fe12 : Record GoafReflectionResponse :=
  { value :=
      { target := "coal-seam goafs in the study area"
        survey := "high-density three-dimensional seismic survey of this study"
        data := "seismic profiles of this study, Figure 11a and Figure 11b"
        common := []
        patterns :=
          [[CoalSeamReflectionChange.waveGroupBreak, CoalSeamReflectionChange.energyEnhanced,
            CoalSeamReflectionChange.frequencyReduced, CoalSeamReflectionChange.concavePhase],
           [CoalSeamReflectionChange.energyWeakened, CoalSeamReflectionChange.continuityWorse]]
        source := "this paper" }
    intake := W4378651341_intake }

/-- The paper's statement of how its integrated predictions agreed with the
    drilling and testing carried out afterwards. -/
def Rf47ab563e81ec52e : Record ReportedPredictionCheck :=
  { value :=
      { predicted := "scope of goaf and water accumulation, collapse column and fault water-rich anomaly, delineated on the plane from the integrated seismic and transient electromagnetic interpretation"
        checkedAgainst := "drilling and testing carried out after the prediction"
        agreement := ReportedAgreementLevel.basicallyConsistent
        assessedBy := "the authors of this paper" }
    intake := W4378651341_intake }

/-- The verification hole DLT-18-6, drilled in predicted goaf number 4. -/
def R21d634d2eb5150b4 : Record BoreholeCoalCoreCheck :=
  { value :=
      { hole := "DLT-18-6"
        predictedGoafNumber := some 4
        comparedWith := "information of the adjacent well"
        seamsWithoutCoalCore := [4, 9]
        logObservations :=
          ["caliper (diameter) value of the coal-seam section fluctuates significantly",
           "gamma-gamma value is significantly lower than in the No.3 coal seam"] }
    intake := W4378651341_intake }

/-- The seismic data show reflected-wave variation at goafs: at least one shown
    case has at least one change of the reflection. -/
def W4378651341_showsReflectedWaveVariation (r : GoafReflectionResponse) : Prop :=
  r.patterns.any (fun p => !(r.common ++ p).isEmpty) = true

/-- The reflection features vary between the normal seam and the goaf: there is
    at least one shown case, and every shown case has at least one change from
    the normal-seam reflection. -/
def W4378651341_junctionFeaturesVary (r : GoafReflectionResponse) : Prop :=
  r.patterns.isEmpty = false ∧ r.patterns.all (fun p => !(r.common ++ p).isEmpty) = true

/-- The goaf prediction agrees with the actual situation as the paper checks it.
    The paper's reported agreement with later drilling and testing is not
    "inconsistent", and a verification hole in a predicted goaf found no coal
    core at the depth section of at least one coal seam. -/
def W4378651341_predictionInLineWithDrilling
    (c : ReportedPredictionCheck) (h : BoreholeCoalCoreCheck) : Prop :=
  c.agreement ≠ ReportedAgreementLevel.inconsistent ∧
    h.predictedGoafNumber.isSome = true ∧ h.seamsWithoutCoalCore.isEmpty = false

/-- Claim 1: The results show that the shallow seismic method could clearly reflect the reflected-wave variation features of the goaf.
    Proved under both readings of the reflected-wave record.
    not stated: clearly: the paper gives no measure or threshold of how clearly the seismic data show the features. -/
theorem W4378651341_claim_1 :
    W4378651341_showsReflectedWaveVariation R54422d4dc4ed6bc5.value ∧
      W4378651341_showsReflectedWaveVariation Rd66584dff7c8fe12.value := by
  unfold W4378651341_showsReflectedWaveVariation
  decide

/-- Claim 2: The features of a junction between a normal seam and goaf vary obviously
    Proved under both readings of the reflected-wave record.
    not stated: obviously: the paper gives no measure or threshold for how obvious the variation is. -/
theorem W4378651341_claim_2 :
    W4378651341_junctionFeaturesVary R54422d4dc4ed6bc5.value ∧
      W4378651341_junctionFeaturesVary Rd66584dff7c8fe12.value := by
  unfold W4378651341_junctionFeaturesVary
  decide

/-- Claim 3: the prediction effect of the goaf boundary with high resolution is in line with the actual situation
    The actual situation is the later drilling and testing the paper reports.
    not stated: high resolution: the paper reports no resolution value or criterion for the goaf boundary prediction. -/
theorem W4378651341_claim_3 :
    W4378651341_predictionInLineWithDrilling Rf47ab563e81ec52e.value R21d634d2eb5150b4.value := by
  unfold W4378651341_predictionInLineWithDrilling
  decide

end Organum
