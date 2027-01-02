import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R10

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


/-- type of surgery patients were scheduled for -/
inductive «SurgeryType» where
  /-- gynecological -/
  | «gynecological»
  /-- abdominal -/
  | «abdominal»
  /-- orthopedic -/
  | «orthopedic»
  /-- mixed -/
  | «mixed»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- sex of the patients enrolled in the study -/
inductive «PatientSex» where
  /-- female only -/
  | «femaleOnly»
  /-- male only -/
  | «maleOnly»
  /-- both sexes -/
  | «bothSexes»
  deriving DecidableEq, Repr

/-- instrument used to measure preoperative pain thresholds -/
inductive «MeasurementTool» where
  /-- mechanical algometer -/
  | «mechanicalAlgometer»
  /-- thermal stimulator -/
  | «thermalStimulator»
  /-- electrical stimulator -/
  | «electricalStimulator»
  /-- pressure cuff -/
  | «pressureCuff»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- scale used to assess postoperative pain severity -/
inductive «PostopPainScale» where
  /-- numerical rating scale (NRS) -/
  | «numericalRatingScaleNrs»
  /-- visual analog scale (VAS) -/
  | «visualAnalogScaleVas»
  /-- verbal rating scale (VRS) -/
  | «verbalRatingScaleVrs»
  /-- McGill Pain Questionnaire -/
  | «mcgillPainQuestionnaire»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- statistical method used to assess the relationship between variables -/
inductive «CorrelationMethod» where
  /-- Pearson correlation -/
  | «pearsonCorrelation»
  /-- Spearman correlation -/
  | «spearmanCorrelation»
  /-- linear regression -/
  | «linearRegression»
  /-- other -/
  | «other»
  deriving DecidableEq, Repr

/-- A completed clinical study that measures preoperative pain thresholds and postoperative pain severity in surgical patients and reports the statistical relationships between them. -/
structure Answer where
  /-- number of patients included in the study (patients) -/
  «sampleSize» : Rat
  /-- type of surgery patients were scheduled for -/
  «surgeryType» : «SurgeryType»
  /-- minimum age of patients in the study (years) -/
  «patientAgeMin» : Option (Rat)
  /-- maximum age of patients in the study (years) -/
  «patientAgeMax» : Option (Rat)
  /-- sex of the patients enrolled in the study -/
  «patientSex» : «PatientSex»
  /-- instrument used to measure preoperative pain thresholds -/
  «measurementTool» : «MeasurementTool»
  /-- whether acute superficial pain threshold was measured before surgery -/
  «measuredSuperficialThreshold» : Bool
  /-- whether deep somatic pain threshold was measured before surgery -/
  «measuredDeepThreshold» : Bool
  /-- scale used to assess postoperative pain severity -/
  «postopPainScale» : «PostopPainScale»
  /-- statistical method used to assess the relationship between variables -/
  «correlationMethod» : Option («CorrelationMethod»)
  /-- correlation coefficient between superficial and deep pain thresholds -/
  «thresholdCorrelationR» : Option (Rat)
  /-- p-value for the correlation between superficial and deep pain thresholds -/
  «thresholdCorrelationP» : Option (Rat)
  /-- whether preoperative superficial pain threshold showed a statistically significant correlation with postoperative pain score -/
  «superficialVsPostopSignificant» : Bool
  /-- whether preoperative deep somatic pain threshold showed a statistically significant correlation with postoperative pain score -/
  «deepVsPostopSignificant» : Bool
  deriving DecidableEq, Repr

/-- The person named gynecological surgery; other or pooled operations do not answer it. -/
def wrongSurgery (a : Answer) : Bool :=
  !(a.surgeryType == .gynecological)

/-- Gynecological patients are women; men in the group cast doubt on who was studied. -/
def wrongSex (a : Answer) : Bool :=
  !(a.patientSex == .femaleOnly)

/-- With so few patients a relationship can be neither shown nor excluded;
    a fraction of a patient is nonsense. -/
def uselessSampleSize (a : Answer) : Bool :=
  (decide (a.sampleSize < 15)) || (!(a.sampleSize.den == 1))

/-- No pain threshold was measured before surgery, so the predictor is absent. -/
def noThresholdMeasured (a : Answer) : Bool :=
  (!(a.measuredSuperficialThreshold)) && (!(a.measuredDeepThreshold))

/-- A main finding is claimed for a threshold that was never measured. -/
def findingWithoutMeasurement (a : Answer) : Bool :=
  (a.superficialVsPostopSignificant && (!(a.measuredSuperficialThreshold)))
    || (a.deepVsPostopSignificant && (!(a.measuredDeepThreshold)))

/-- Only children and teenagers, or only very old patients:
    not the usual gynecological surgery population. -/
def wrongAgeGroup (a : Answer) : Bool :=
  (stated a.patientAgeMax (fun x => decide (x < 20)))
    || (stated a.patientAgeMin (fun x => decide (x ≥ 70)))

/-- Ages that cannot exist, or a minimum above the maximum. -/
def impossibleAges (a : Answer) : Bool :=
  (stated a.patientAgeMin (fun x => decide (x < 0)))
    || (stated a.patientAgeMax (fun x => decide (x > 120)))
    || (stated a.patientAgeMin (fun lo =>
          stated a.patientAgeMax (fun hi => decide (lo > hi))))

/-- A coefficient outside -1 to 1 or a p-value outside 0 to 1 discredits the report. -/
def impossibleStatistics (a : Answer) : Bool :=
  (!(ifStated a.thresholdCorrelationR (fun r => within (-1) 1 r)))
    || (!(ifStated a.thresholdCorrelationP (fun p => within 0 1 p)))

/-- Neither end of the age range is given. -/
def agesUnknown (a : Answer) : Bool :=
  (missing a.patientAgeMin) && (missing a.patientAgeMax)

/-- Both thresholds were measured, but nothing is said about how they relate.
    With only one threshold measured there is nothing to report here. -/
def thresholdRelationUnknown (a : Answer) : Bool :=
  (a.measuredSuperficialThreshold && a.measuredDeepThreshold)
    && ((missing a.thresholdCorrelationR) && (missing a.thresholdCorrelationP))

/-- Nearly everything that describes the study is missing or unnamed. -/
def tooLittleDescribed (a : Answer) : Bool :=
  decide (howMany [
    agesUnknown a,
    missing a.correlationMethod,
    thresholdRelationUnknown a,
    a.measurementTool == .other,
    a.postopPainScale == .other
  ] ≥ 4)

/-- Unusual age range: young children included, only older women, or a very narrow band. -/
def oddAges (a : Answer) : Bool :=
  (stated a.patientAgeMin (fun x => (decide (x < 12)) || (decide (x ≥ 60))))
    || (stated a.patientAgeMin (fun lo =>
          stated a.patientAgeMax (fun hi => decide (hi - lo < 5))))

/-- The two thresholds are correlated with each other although one was not measured. -/
def correlationWithUnmeasured (a : Answer) : Bool :=
  (!(a.measuredSuperficialThreshold && a.measuredDeepThreshold))
    && ((!(missing a.thresholdCorrelationR)) || (!(missing a.thresholdCorrelationP)))

/-- Coefficient, p-value and sample size are grossly at odds. -/
def grossMismatch (a : Answer) : Bool :=
  stated a.thresholdCorrelationR (fun r =>
    stated a.thresholdCorrelationP (fun p =>
      ((decide (p ≤ (1/100 : Rat))) && (decide (r * r * a.sampleSize < 2)))
        || ((decide (p ≥ (1/5 : Rat))) && (decide (r * r * a.sampleSize > 10)))))

/-- The only threshold measured does not suit the only instrument named. -/
def toolDoesNotFit (a : Answer) : Bool :=
  ((a.measurementTool == .thermalStimulator) && (!(a.measuredSuperficialThreshold)))
    || ((a.measurementTool == .pressureCuff) && (!(a.measuredDeepThreshold)))

/-- Weaknesses that are forgiven alone but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (decide (a.sampleSize < 25), 2),
    (oddAges a, 1),
    (correlationWithUnmeasured a, 2),
    (grossMismatch a, 1),
    (toolDoesNotFit a, 1),
    ((agesUnknown a) && (missing a.correlationMethod), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(wrongSurgery a))
    && (!(wrongSex a))
    && (!(uselessSampleSize a))
    && (!(noThresholdMeasured a))
    && (!(findingWithoutMeasurement a))
    && (!(wrongAgeGroup a))
    && (!(impossibleAges a))
    && (!(impossibleStatistics a))
    && (!(tooLittleDescribed a))
    && (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «sampleSize» := (80 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((26 : Rat)), «patientAgeMax» := some ((68 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«verbalRatingScaleVrs», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := some ((7 / 50 : Rat)), «thresholdCorrelationP» := some ((11 / 50 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (62 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((28 : Rat)), «patientAgeMax» := some ((54 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«thermalStimulator», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := false, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (64 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((45 : Rat)), «patientAgeMax» := some ((83 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((1 / 4 : Rat)), «thresholdCorrelationP» := some ((23 / 500 : Rat)), «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (94 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((52 : Rat)), «patientAgeMax» := some ((84 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«thermalStimulator», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((7 / 20 : Rat)), «thresholdCorrelationP» := some ((3 / 5000 : Rat)), «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (110 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((30 : Rat)), «patientAgeMax» := some ((72 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«pressureCuff», «measuredSuperficialThreshold» := false, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«verbalRatingScaleVrs», «correlationMethod» := some («CorrelationMethod».«linearRegression»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (60 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((24 : Rat)), «patientAgeMax» := some ((62 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«visualAnalogScaleVas», «correlationMethod» := none, «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (70 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((25 : Rat)), «patientAgeMax» := some ((60 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := none, «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (76 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((21 : Rat)), «patientAgeMax» := some ((60 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«other», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«other», «correlationMethod» := some («CorrelationMethod».«other»), «thresholdCorrelationR» := some ((49 / 100 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (240 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((18 : Rat)), «patientAgeMax» := some ((78 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«pressureCuff», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«linearRegression»), «thresholdCorrelationR» := some ((63 / 100 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (30 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((23 : Rat)), «patientAgeMax» := some ((46 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«other», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«visualAnalogScaleVas», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((1 / 2 : Rat)), «thresholdCorrelationP» := some ((1 / 200 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := false } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «sampleSize» := (180 : Rat), «surgeryType» := «SurgeryType».«orthopedic», «patientAgeMin» := some ((8 : Rat)), «patientAgeMax» := some ((16 : Rat)), «patientSex» := «PatientSex».«bothSexes», «measurementTool» := «MeasurementTool».«thermalStimulator», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := false, «postopPainScale» := «PostopPainScale».«other», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (64 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((24 : Rat)), «patientAgeMax» := some ((62 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := false, «measuredDeepThreshold» := false, «postopPainScale» := «PostopPainScale».«visualAnalogScaleVas», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (92 : Rat), «surgeryType» := «SurgeryType».«orthopedic», «patientAgeMin» := some ((40 : Rat)), «patientAgeMax» := some ((76 : Rat)), «patientSex» := «PatientSex».«bothSexes», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((51 / 100 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (160 : Rat), «surgeryType» := «SurgeryType».«mixed», «patientAgeMin» := some ((22 : Rat)), «patientAgeMax» := some ((74 : Rat)), «patientSex» := «PatientSex».«bothSexes», «measurementTool» := «MeasurementTool».«thermalStimulator», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«linearRegression»), «thresholdCorrelationR» := some ((39 / 100 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (115 : Rat), «surgeryType» := «SurgeryType».«abdominal», «patientAgeMin» := some ((28 : Rat)), «patientAgeMax» := some ((70 : Rat)), «patientSex» := «PatientSex».«bothSexes», «measurementTool» := «MeasurementTool».«pressureCuff», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«visualAnalogScaleVas», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := some ((23 / 50 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (94 : Rat), «surgeryType» := «SurgeryType».«gynecological», «patientAgeMin» := some ((20 : Rat)), «patientAgeMax» := some ((71 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«other», «measuredSuperficialThreshold» := false, «measuredDeepThreshold» := false, «postopPainScale» := «PostopPainScale».«numericalRatingScaleNrs», «correlationMethod» := some («CorrelationMethod».«spearmanCorrelation»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (36 : Rat), «surgeryType» := «SurgeryType».«other», «patientAgeMin» := some ((19 : Rat)), «patientAgeMax» := some ((35 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«mcgillPainQuestionnaire», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((2 / 5 : Rat)), «thresholdCorrelationP» := some ((2 / 125 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (78 : Rat), «surgeryType» := «SurgeryType».«other», «patientAgeMin» := some ((50 : Rat)), «patientAgeMax» := some ((78 : Rat)), «patientSex» := «PatientSex».«maleOnly», «measurementTool» := «MeasurementTool».«electricalStimulator», «measuredSuperficialThreshold» := false, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«verbalRatingScaleVrs», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := none, «thresholdCorrelationP» := none, «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer),
   ({ «sampleSize» := (88 : Rat), «surgeryType» := «SurgeryType».«abdominal», «patientAgeMin» := some ((34 : Rat)), «patientAgeMax» := some ((75 : Rat)), «patientSex» := «PatientSex».«maleOnly», «measurementTool» := «MeasurementTool».«thermalStimulator», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«mcgillPainQuestionnaire», «correlationMethod» := some («CorrelationMethod».«linearRegression»), «thresholdCorrelationR» := some ((21 / 50 : Rat)), «thresholdCorrelationP» := some ((1 / 10000 : Rat)), «superficialVsPostopSignificant» := true, «deepVsPostopSignificant» := false } : Answer),
   ({ «sampleSize» := (80 : Rat), «surgeryType» := «SurgeryType».«orthopedic», «patientAgeMin» := some ((42 : Rat)), «patientAgeMax» := some ((79 : Rat)), «patientSex» := «PatientSex».«femaleOnly», «measurementTool» := «MeasurementTool».«mechanicalAlgometer», «measuredSuperficialThreshold» := true, «measuredDeepThreshold» := true, «postopPainScale» := «PostopPainScale».«visualAnalogScaleVas», «correlationMethod» := some («CorrelationMethod».«pearsonCorrelation»), «thresholdCorrelationR» := some ((3 / 10 : Rat)), «thresholdCorrelationP» := some ((7 / 1000 : Rat)), «superficialVsPostopSignificant» := false, «deepVsPostopSignificant» := true } : Answer)]

/-- Can measuring a patient's pain thresholds before gynecological surgery predict how severe their pain will be afterward? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can measuring a patient's pain thresholds before gynecological surgery predict how severe their pain will be afterward?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R10.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R10
