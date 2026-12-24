import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_40499_intake : Intake :=
  { source := "sha256:953884ef7a6721665e3829921a19f5fedbc350e93f7f06a2e512b546a6db277d", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- a root-mean-square error of one predictor of a quantity against reference
    values of that quantity. `evaluationSet` names the objects the error was
    computed over, and is `none` when the source does not say which objects
    (e.g. a held-out test set or cross-validation folds) were used. -/
structure PredictionRmse where
  /-- the quantity being predicted -/
  quantity      : String
  /-- the predictor whose error this is -/
  predictor     : String
  /-- the reference values the predictions are compared against -/
  reference     : String
  /-- the objects the error was computed over, if stated -/
  evaluationSet : Option String
  /-- the root-mean-square error, in `unit` -/
  rmse          : Rat
  /-- the unit of `rmse` -/
  unit          : String

/-- the CPU time a computation took or is estimated to take, for a stated
    task, method and set of objects, with how the figure was obtained and on
    what hardware (if stated). -/
structure CpuTimeCost where
  /-- what is computed -/
  task       : String
  /-- the method used to compute it -/
  method     : String
  /-- the objects the computation covers -/
  objects    : String
  /-- the CPU time, in CPU hours -/
  cpuHours   : Rat
  /-- how the CPU time figure was obtained (measured, estimated, summed) -/
  obtainedBy : String
  /-- the hardware the time refers to, if stated -/
  hardware   : Option String

/-- the factor by which a computation of cost `fast` is quicker than one of
    cost `slow`: the ratio of their CPU hours. -/
def cpuSpeedupFactor (slow fast : CpuTimeCost) : Rat :=
  slow.cpuHours / fast.cpuHours

/-- the percentage of a sample of objects that a classification procedure
    assigned correctly, with what counts as correct for that sample, how the
    sample was drawn, and the conditions of the procedure. `conditions` may hold
    several readings when the source describes the procedure in more than one way. -/
structure ClassificationSuccessRate where
  /-- the classification procedure -/
  procedure      : String
  /-- how the sample was drawn -/
  sample         : String
  /-- the number of objects in the sample, if stated -/
  sampleSize     : Option Nat
  /-- what counts as a correct assignment -/
  correctMeans   : String
  /-- conditions and selection rules of the procedure (with alternative readings) -/
  conditions     : List String
  /-- the percentage of the sample assigned correctly -/
  percentCorrect : Rat

/-- RMSE of the XGBoost proper-eccentricity predictions against the N-body proper eccentricities. -/
def Rbf015372cd8e5675 : Record PredictionRmse :=
  { value :=
      { quantity := "proper eccentricity of main-belt asteroids"
        predictor := "XGBoost model with optimal hyperparameters, predicting the difference between osculating and proper eccentricity"
        reference := "N-body proper eccentricities of the Nesvorny catalogue"
        evaluationSet := none
        rmse := (0.013 : Rat)
        unit := "dimensionless" }
    intake := arXiv_2611_40499_intake }

/-- RMSE of the XGBoost proper sin(inclination) predictions against the N-body proper values. -/
def Re69f746d7af3e1ee : Record PredictionRmse :=
  { value :=
      { quantity := "sine of the proper inclination of main-belt asteroids"
        predictor := "XGBoost model with optimal hyperparameters, predicting the difference between osculating and proper sin(inclination)"
        reference := "N-body proper sin(inclination) of the Nesvorny catalogue"
        evaluationSet := none
        rmse := (0.0056 : Rat)
        unit := "dimensionless" }
    intake := arXiv_2611_40499_intake }

/-- CPU time of the N-body proper element computation for the middle-belt slice. -/
def R79b07029bdb5d4ce : Record CpuTimeCost :=
  { value :=
      { task := "computing proper elements of the asteroids in a slice of the middle main belt"
        method := "state-of-the-art N-body methods"
        objects := "asteroids with 2.5 < a < 2.825 AU"
        cpuHours := (43522 : Rat)
        obtainedBy := "calculated estimating 0.5 CPU hours per asteroid"
        hardware := none }
    intake := arXiv_2611_40499_intake }

/-- CPU time of the machine-learning proper element prediction for the middle-belt slice. -/
def Rd5760c6e48cd48a7 : Record CpuTimeCost :=
  { value :=
      { task := "computing proper elements of the asteroids in a slice of the middle main belt"
        method := "machine learning (XGBoost) predicted proper elements"
        objects := "asteroids with 2.5 < a < 2.825 AU"
        cpuHours := (0.28 : Rat)
        obtainedBy := "sum of time to integrate to JD2460200.5, linear theory time and model prediction time; linear theory and model prediction times measured on average over all 1.25 million catalogue asteroids; integration time measured for 258 asteroids"
        hardware := some "AMD Ryzen Threadripper PRO 3975WX" }
    intake := arXiv_2611_40499_intake }

/-- Share of the family-member pipeline sample assigned to its correct family. -/
def R8e82eeeac8010e33 : Record ClassificationSuccessRate :=
  { value :=
      { procedure := "full pipeline: query osculating elements through NASA Horizons, integrate to the catalogue epoch, compute linear and machine learning predicted proper elements, find the five closest families, measure the minimum d distance to members of each, assign to the closest family or to no family"
        sample := "a random asteroid from each of the 129 families with members in the test set"
        sampleSize := some 129
        correctMeans := "assigned to its known family"
        conditions :=
          [ "sampled asteroid's designator must start with K and have exactly 7 characters",
            "reading 1 (Section 3.3): the asteroid is family-less unless it lies within the 95% d cutoff of some family",
            "reading 2 (Appendix A): membership is tested against the Nesvorny published d cutoff" ]
        percentCorrect := (92 : Rat) }
    intake := arXiv_2611_40499_intake }

/-- Share of the family-less pipeline sample classified as belonging to no family. -/
def R44cfdce72b94a976 : Record ClassificationSuccessRate :=
  { value :=
      { procedure := "full pipeline: query osculating elements through NASA Horizons, integrate to the catalogue epoch, compute linear and machine learning predicted proper elements, find the five closest families, measure the minimum d distance to members of each, assign to the closest family or to no family"
        sample := "family-less asteroids, equal in number to the one random asteroid from each of the 129 families with members in the test set"
        sampleSize := some 129
        correctMeans := "classified as belonging to no family"
        conditions :=
          [ "sampled asteroid's designator must start with K and have exactly 7 characters",
            "reading 1 (Section 3.3): the asteroid is family-less unless it lies within the 95% d cutoff of some family",
            "reading 2 (Appendix A): membership is tested against the Nesvorny published d cutoff" ]
        percentCorrect := (98 : Rat) }
    intake := arXiv_2611_40499_intake }

/-- Overall share of both pipeline test samples classified correctly. -/
def Rc2cd4d6724b0a0e2 : Record ClassificationSuccessRate :=
  { value :=
      { procedure := "full pipeline: query osculating elements through NASA Horizons, integrate to the catalogue epoch, compute linear and machine learning predicted proper elements, find the five closest families, measure the minimum d distance to members of each, assign to the closest family or to no family"
        sample := "both test sets together: the family-member sample and the equally large family-less sample"
        sampleSize := none
        correctMeans := "family members assigned to their known family and family-less asteroids classified as belonging to no family"
        conditions :=
          [ "sampled asteroid's designator must start with K and have exactly 7 characters",
            "reading 1 (Section 3.3): the asteroid is family-less unless it lies within the 95% d cutoff of some family",
            "reading 2 (Appendix A): membership is tested against the Nesvorny published d cutoff" ]
        percentCorrect := (95 : Rat) }
    intake := arXiv_2611_40499_intake }

/-- Claim 1: The resulting predictions achieve Root Mean Square (RMS) error of 0.013 for proper eccentricity predictions and 0.0056 for sin(inclination). -/
theorem arXiv_2611_40499_claim_1 :
    Rbf015372cd8e5675.value.rmse = 0.013 ∧ Re69f746d7af3e1ee.value.rmse = 0.0056 := by
  decide +kernel

/-- Claim 2: We obtain an over 150,000-fold speedup in estimating proper elements relative to traditional N-body methods -/
theorem arXiv_2611_40499_claim_2 :
    cpuSpeedupFactor R79b07029bdb5d4ce.value Rd5760c6e48cd48a7.value > 150000 := by
  decide +kernel

/-- Claim 3: We find that using our predicted proper elements, 95% of a sample of held out asteroids are correctly assigned to their known family (or to no family for asteroids with no known family). -/
theorem arXiv_2611_40499_claim_3 :
    Rc2cd4d6724b0a0e2.value.percentCorrect = 95 := by
  decide +kernel

end Organum
