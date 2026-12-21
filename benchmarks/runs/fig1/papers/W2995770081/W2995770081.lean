import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2995770081_intake : Intake :=
  { source := "sha256:e63d70a0145858a9d793c5d3d2c07edc81a136ba3f820002b76fcfdfbedf4e5e", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+18538653772d", submitter := "organum-reader" }

/-- whether a clinical finding was present or absent in one patient over a stated
    period, as a case report states it. It holds the report's own verdict, not a
    value measured against a threshold. -/
inductive CaseFindingPresence where
  /-- the report states the finding was present -/
  | present
  /-- the report states the finding was absent -/
  | absent
  deriving DecidableEq

/-- a clinical sign of a hypertensive disorder of pregnancy that a case report
    tracks across a period of the pregnancy. -/
inductive PregnancyClinicalSign where
  /-- raised blood pressure -/
  | hypertension
  /-- protein in the urine -/
  | proteinuria
  deriving DecidableEq

/-- a case report's statement that a sign of a hypertensive disorder of pregnancy
    was present or absent in its patient over a named period, with how it was
    found. -/
structure CaseSignOverPeriod where
  /-- the sign -/
  sign       : PregnancyClinicalSign
  /-- the period the statement covers -/
  period     : String
  /-- present or absent, as the report states it -/
  presence   : CaseFindingPresence
  /-- how the finding was obtained, as far as the report says -/
  method     : String
  /-- where the statement comes from -/
  provenance : String

/-- one blood pressure observation in a case report, with the values the report
    gives (none when it gives none) and whether the report says it reached
    hypertension (none when it does not say). -/
structure CaseBloodPressureObservation where
  /-- when it was observed -/
  timing            : String
  /-- what was observed, as described -/
  observation       : String
  /-- systolic pressure in mmHg, if reported -/
  systolicMmHg      : Option Nat
  /-- diastolic pressure in mmHg, if reported -/
  diastolicMmHg     : Option Nat
  /-- whether the report says this was hypertension -/
  meetsHypertension : Option Bool
  /-- where it comes from -/
  provenance        : String

/-- the patient of an obstetric case report as the report describes her at
    admission. -/
structure ObstetricCasePatient where
  /-- age in completed years -/
  ageYears            : Nat
  /-- whether she is described as primigravida (pregnant for the first time) -/
  primigravida        : Bool
  /-- whether she was pregnant when admitted -/
  pregnantAtAdmission : Bool
  /-- the stage of pregnancy at admission, as stated -/
  gestationAtAdmission : String
  /-- where and why she was admitted -/
  admission           : String
  /-- where it comes from -/
  provenance          : String

/-- a complication of preeclampsia that a case report diagnoses. -/
inductive PreeclampsiaComplication where
  /-- eclampsia: seizures in a woman with preeclampsia -/
  | eclampsia
  /-- HELLP syndrome: haemolysis, elevated liver enzymes and low platelet count -/
  | hellpSyndrome
  deriving DecidableEq

/-- when around delivery a complication began, as a case report places it. -/
inductive PeripartumOnset where
  /-- right after the caesarean section by which the patient was delivered -/
  | immediatelyAfterCaesareanDelivery
  /-- present by the given postpartum day (day 0 being the day of delivery);
      the report gives no earlier bound -/
  | byPostpartumDay (n : Nat)
  deriving DecidableEq

/-- a complication diagnosed in a case report, with how it presented and when it
    began relative to delivery. -/
structure ReportedComplicationOnset where
  /-- the complication -/
  complication : PreeclampsiaComplication
  /-- who diagnosed it and how -/
  diagnosedBy  : String
  /-- how it presented -/
  presentation : String
  /-- when it began relative to delivery -/
  onset        : PeripartumOnset
  /-- how the patient was delivered -/
  delivery     : String
  /-- where it comes from -/
  provenance   : String

/-- a classical presentation of preeclampsia in the sense of the paper's clinical
    definition: hypertension developing after 20 weeks of gestation together with
    proteinuria. Takes the presence of each sign over the pregnancy after 20 weeks. -/
abbrev classicalPreeclampsiaPresentation (hypertension proteinuria : CaseFindingPresence) : Prop :=
  hypertension = CaseFindingPresence.present ∧ proteinuria = CaseFindingPresence.present

/-- the patient of this case report: 21 years old, primigravida, admitted to the
    antenatal ward for a routine check up 5 days past her documented expected
    date of delivery. -/
def Re40bbf33bf025b47 : Record ObstetricCasePatient :=
  { value :=
      { ageYears := 21
        primigravida := true
        pregnantAtAdmission := true
        gestationAtAdmission := "5 days past her documented expected date of delivery"
        admission := "antenatal ward of obstetrics and gynaecology, for a routine check up"
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- blood pressure over the antenatal period of this case report's patient:
    normotensive throughout, as the report states it. -/
def R9c095c3c4ead038d : Record CaseSignOverPeriod :=
  { value :=
      { sign := .hypertension
        period := "the whole antenatal period"
        presence := .absent
        method := "antenatal course as followed by the treating team; no readings given"
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- proteinuria over the antenatal period of this case report's patient: absent,
    by urine analysis during antenatal visits. -/
def Raef23ba19807b8cc : Record CaseSignOverPeriod :=
  { value :=
      { sign := .proteinuria
        period := "the whole antenatal period"
        presence := .absent
        method := "urine analysis during antenatal visits; no values given"
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- a marginal rise of blood pressure with severe headache and epigastric pain
    2 to 3 days before admission. The report gives no values and does not say
    whether it reached hypertension. -/
def R9c22e4d9561b1b82 : Record CaseBloodPressureObservation :=
  { value :=
      { timing := "2 to 3 days prior to hospital admission"
        observation := "marginal rise of blood pressure, with severe headache and epigastric pain"
        systolicMmHg := none
        diastolicMmHg := none
        meetsHypertension := none
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- eclampsia in this case report's patient: a generalized tonic-clonic seizure
    right after the emergency caesarean section, following a sudden rise of blood
    pressure up to 170/110 mmHg; diagnosed by the authors as postpartum eclampsia.
    The paper calls this time, when vasopressors were given, the immediate
    postpartum period. -/
def R8657b6f8b4f435a0 : Record ReportedComplicationOnset :=
  { value :=
      { complication := .eclampsia
        diagnosedBy := "the authors, as postpartum eclampsia"
        presentation := "generalized tonic-clonic seizure following a sudden rise of blood pressure up to 170/110mmHg"
        onset := .immediatelyAfterCaesareanDelivery
        delivery := "emergency lower segment caesarean section under spinal anaesthesia"
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- HELLP syndrome in this case report's patient: features of HELLP syndrome,
    with acute kidney injury and pulmonary oedema, present by postpartum day 1,
    when she was intubated; diagnosed by the authors as HELLP syndrome. -/
def R7911880f55fc80e1 : Record ReportedComplicationOnset :=
  { value :=
      { complication := .hellpSyndrome
        diagnosedBy := "the authors, as HELLP syndrome"
        presentation := "features of HELLP syndrome with acute kidney injury, pulmonary oedema and falling saturation, leading to intubation"
        onset := .byPostpartumDay 1
        delivery := "emergency lower segment caesarean section under spinal anaesthesia"
        provenance := "this case report" }
    intake := W2995770081_intake }

/-- Claim 1: a 21 yr old pregnant female who was not a classical case of preeclampsia i.e.without the presence of gestational hypertension and proteinuria

    Read as: the patient was 21 years old and pregnant; over her antenatal period
    hypertension and proteinuria were both absent; so her presentation was not the
    classical one of the paper's clinical definition (hypertension after 20 weeks
    with proteinuria). -/
theorem W2995770081_claim_1 :
    Re40bbf33bf025b47.value.ageYears = 21 ∧
    Re40bbf33bf025b47.value.pregnantAtAdmission = true ∧
    R9c095c3c4ead038d.value.sign = PregnancyClinicalSign.hypertension ∧
    R9c095c3c4ead038d.value.presence = CaseFindingPresence.absent ∧
    Raef23ba19807b8cc.value.sign = PregnancyClinicalSign.proteinuria ∧
    Raef23ba19807b8cc.value.presence = CaseFindingPresence.absent ∧
    ¬ classicalPreeclampsiaPresentation R9c095c3c4ead038d.value.presence
        Raef23ba19807b8cc.value.presence := by
  decide

/-- Claim 2: But this patient developed eclampsia and HELLP syndrome in immediate post-partum period.

    Proved part: eclampsia began right after the caesarean delivery, which the
    paper calls the immediate postpartum period; HELLP syndrome was present by
    postpartum day 1.
    not stated: immediate: the paper gives no time limit for the immediate post-partum period; it uses the phrase for the time right after the caesarean section, and gives no test of whether postpartum day 1, when HELLP features are reported, falls within it. -/
theorem W2995770081_claim_2 :
    R8657b6f8b4f435a0.value.complication = PreeclampsiaComplication.eclampsia ∧
    R8657b6f8b4f435a0.value.onset = PeripartumOnset.immediatelyAfterCaesareanDelivery ∧
    R7911880f55fc80e1.value.complication = PreeclampsiaComplication.hellpSyndrome ∧
    R7911880f55fc80e1.value.onset = PeripartumOnset.byPostpartumDay 1 := by
  decide

end Organum
