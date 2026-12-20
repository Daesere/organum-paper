import Organum.Core
import Organum.W3214805603

/-!
# W7139025975

Training on warfarin for 30 cardiac surgery nurses of a university hospital,
June to July 2025: the age of the nurses who took part, as mean and standard
deviation with the lowest and highest age.
-/

namespace Organum

/-- how this file came in. -/
def W7139025975_intake : Intake :=
  { source := "sha256:343afe6715e2c60934b572ffcf7e08651c695c86e104c2c012a1c02e99db2542", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+a6d32a9c8b09", submitter := "organum-reader" }

/-- the people who took part in a study of any design: who they are, where, the
    design, the population they come from and its size, how they were selected,
    the criteria for inclusion and exclusion, how many of the population were
    left out for each reason, the period in the precision the paper gives, and
    how many took part. `none` means the paper does not say. Unlike
    `SurveyedGroup`, the period needs no exact days and no phases of data
    collection are implied; unlike `CrossSectionSample`, the study need not be
    cross-sectional and those left out are counted. -/
structure StudyParticipantGroup where
  people         : String
  setting        : String
  design         : String
  population     : Option String
  populationSize : Option Nat
  howSelected    : Option String
  inclusion      : List String
  exclusion      : List String
  leftOut        : List (String × Nat)
  period         : Option String
  size           : Nat

/-- the summary of a numerical characteristic of the people in a study, such as
    age or years of work: the group, the characteristic, its unit, how it was
    obtained, how the summary was calculated and written, the number of people
    summarised, the mean, the standard deviation, and the lowest and highest
    value. `none` means the paper does not say. Unlike `ScoreMeanSD`, it is
    about a quantity with a unit and not a questionnaire score, and it keeps
    the lowest and highest value observed. It describes the group itself and is
    not an estimate for a wider population. -/
structure ParticipantQuantitySummary where
  group          : StudyParticipantGroup
  characteristic : String
  unit           : String
  obtained       : Option String
  calculation    : Option String
  analysed       : Option Nat
  mean           : PrintedNumber
  sd             : PrintedNumber
  lowest         : Option PrintedNumber
  highest        : Option PrintedNumber
  origin         : ValueOrigin

/-- the summary `s` is about the characteristic `c`, in the unit `u`, of the
    group `g`, and gives mean `m` and standard deviation `d`. Unlike
    `ScoreMeanSD.Gives`, it is about a quantity with a unit. -/
def ParticipantQuantitySummary.Gives (s : ParticipantQuantitySummary)
    (g : StudyParticipantGroup) (c u : String) (m d : Rat) : Prop :=
  s.group = g ∧ s.characteristic = c ∧ s.unit = u ∧
    s.mean.value = m ∧ s.sd.value = d

/-- the 30 cardiac surgery nurses who took part in the study of this paper. -/
def warfarinTrainingNurses2025 : StudyParticipantGroup :=
  { people := "nurses working in cardiac surgery"
    setting := "clinic and intensive care unit of the department of cardiovascular surgery at a university hospital (not named where the setting is described)"
    design := "quasi-experimental, with a test before and a test after a training on warfarin, without a control group"
    population := some "nurses working in the clinic and intensive care unit of the department in June to July 2025"
    populationSize := some 51
    howSelected := some "those of the population who volunteered and met the inclusion criteria; no sampling method is named"
    inclusion :=
      [ "employed in the clinic or intensive care unit at the time of the study",
        "volunteers to take part",
        "completed both the test before and the test after the training" ]
    exclusion :=
      [ "does not agree to take part",
        "completed only one of the two tests" ]
    leftOut :=
      [ ("did not agree to take part", 10),
        ("excluded as having completed only the test before the training", 6),
        ("excluded as not having completed the test after the training", 5) ]
    period := some "June to July 2025"
    size := 30 }

/-- age of the nurses who took part: 33.30 ± 6.62 years, from 25 to 52. -/
def Rd6db3e443a556065 : Record ParticipantQuantitySummary :=
  { value :=
      { group := warfarinTrainingNurses2025
        characteristic := "age"
        unit := "years"
        obtained := some "form on sociodemographic and descriptive characteristics, developed by the researchers from the literature and filled in only before the training"
        calculation := some "SPSS 25.0; printed as two numbers joined by ±, not labelled where the age is given, read as mean ± standard deviation because these are the descriptive statistics the methods name"
        analysed := some 30
        mean := ⟨33.30, 2⟩
        sd := ⟨6.62, 2⟩
        lowest := some ⟨25, 0⟩
        highest := some ⟨52, 0⟩
        origin := .thisPaper "abstract, Results text and Table 1; lowest and highest age in Table 1 only" }
    intake := W7139025975_intake }

/-- the claim: the average age of the nurses participating in the study was
    33.30 ± 6.62 years (mean ± standard deviation). -/
theorem W7139025975_claim :
    (Rd6db3e443a556065.value.Gives warfarinTrainingNurses2025 "age" "years"
      33.30 6.62) ∨
    warfarinTrainingNurses2025.size ≠ 30 :=
  Or.inl (⟨rfl, rfl, rfl, rfl, rfl⟩)

end Organum
