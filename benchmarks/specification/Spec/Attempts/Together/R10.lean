import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R10

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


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

/-- Rule 1: at least one of the two pain thresholds was measured before surgery. -/
def thresholdMeasured (a : Answer) : Bool :=
  a.measuredSuperficialThreshold || a.measuredDeepThreshold

/-- Rule 2: the surgery is labelled gynecological. -/
def rightSurgery (a : Answer) : Bool :=
  a.surgeryType == SurgeryType.gynecological

/-- Rule 3: only female patients were enrolled. -/
def rightPatients (a : Answer) : Bool :=
  a.patientSex == PatientSex.femaleOnly

/-- Rule 4: at least 15 patients. -/
def enoughPatients (a : Answer) : Bool :=
  decide ((15 : Rat) ≤ a.sampleSize)

/-- Rule 5: at most 3000 patients. -/
def believablePatients (a : Answer) : Bool :=
  decide (a.sampleSize ≤ (3000 : Rat))

/-- Rule 6: the lowest age, if given, is from 12 to 65. -/
def lowestAgeFits (a : Answer) : Bool :=
  missingOr a.patientAgeMin (fun lo => within 12 65 lo)

/-- Rule 7: the highest age, if given, is from 30 to 120. -/
def highestAgeFits (a : Answer) : Bool :=
  missingOr a.patientAgeMax (fun hi => within 30 120 hi)

/-- Rule 8: if both ages are given, the highest is at least 5 years above the lowest. -/
def ageRangeWideEnough (a : Answer) : Bool :=
  missingOr a.patientAgeMin (fun lo =>
    missingOr a.patientAgeMax (fun hi => decide ((5 : Rat) ≤ hi - lo)))

/-- Rule 9, first refused case: a thermal stimulator with only the deep threshold measured. -/
def thermalForDeepOnly (a : Answer) : Bool :=
  (a.measurementTool == MeasurementTool.thermalStimulator)
    && (!a.measuredSuperficialThreshold)
    && a.measuredDeepThreshold

/-- Rule 9, second refused case: a pressure cuff with only the superficial threshold measured. -/
def cuffForSuperficialOnly (a : Answer) : Bool :=
  (a.measurementTool == MeasurementTool.pressureCuff)
    && a.measuredSuperficialThreshold
    && (!a.measuredDeepThreshold)

/-- Rule 9: the instrument can test the only threshold measured (neither refused case holds). -/
def instrumentFits (a : Answer) : Bool :=
  (!(thermalForDeepOnly a)) && (!(cuffForSuperficialOnly a))

/-- Rule 10, refused case: tool is other, pain scale is other, and the method is missing. -/
def nothingIdentified (a : Answer) : Bool :=
  (a.measurementTool == MeasurementTool.other)
    && (a.postopPainScale == PostopPainScale.other)
    && a.correlationMethod.isNone

/-- Rule 10: at least one of instrument, pain scale and analysis is identified or given. -/
def canTellWhatWasDone (a : Answer) : Bool :=
  !(nothingIdentified a)

/-- An answer is accepted if it meets all ten rules. -/
def accepts (a : Answer) : Bool :=
  thresholdMeasured a
    && rightSurgery a
    && rightPatients a
    && enoughPatients a
    && believablePatients a
    && lowestAgeFits a
    && highestAgeFits a
    && ageRangeWideEnough a
    && instrumentFits a
    && canTellWhatWasDone a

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
  ⟨"Can measuring a patient's pain thresholds before gynecological surgery predict how severe their pain will be afterward?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R10.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R10
