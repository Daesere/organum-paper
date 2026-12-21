import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4239267511_intake : Intake :=
  { source := "sha256:e3b9bd4389f8dec0e97e44beb9eef14c84916b22c4f8307737ea80208853c41e", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4787d4f2795f", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 1, 2, 4 and 5):

Claim 1: The body of shift workers functions with a constant level of stress inregard to regulatory adaptation mechanisms to the circumstances of the industrial and climatic environment.
No theorem. The paper gives no test for a "constant level of stress". Its own stress indices
differ between the start and the end of the shift period, and it states no criterion under
which they would count as constant.

Claim 2: In the study of employees ‘ health, there was a decrease in performance at the end of the 1st month of shiftwork with confirmed Vascular and autonomic dysfunctions within the cardiointervalography.
No theorem. The paper reports no measurement of performance and no cardiointervalography at
the end of the first month. It measures only at the start and at the end of the shift
period. The decline is stated only in a sentence that cites reference seven, with no value.

Claim 4: The studyof cardiointervalography revealed a negative impact of labour conditions on the cardiovascular system.
No theorem. The paper gives no criterion for when a cardiointervalography change counts as a
negative impact. Its stress indices are lower at the end of the shift period than at the
start, and it states no reference range or direction that would mark harm.

Claim 5: Inaccordance with the results of the study, the proposals may increase the workforce productivity.
No theorem. The paper measures no workforce productivity and tests no proposal.
-/

/-- The point of a shift period at which a group of shift workers is examined.
    `startOfShiftPeriod`: before or at the start of shift work (the adaptation and
    warming-up stage). `endOfShiftPeriod`: at the completion of the shift. -/
inductive ShiftPeriodPoint where
  /-- examined at the start of the shift period. -/
  | startOfShiftPeriod
  /-- examined at the end of the shift period. -/
  | endOfShiftPeriod
  deriving DecidableEq, Repr

/-- A group summary of a physiological indicator, printed as a mean followed by a "±"
    spread. The paper does not say whether the spread is a standard deviation or a
    standard error. It differs from the library's `PolicyProfitResult` and
    `UnivariateAnimalModelEstimate`: those hold model outputs, while this holds a measured
    group mean of people. An asterisk flag records only that the table prints one; its
    meaning is kept separately and is `none` when the paper does not explain it. -/
structure GroupMeanWithSpread where
  /-- the people measured. -/
  population : String
  /-- when in the shift period the group was examined. -/
  group : ShiftPeriodPoint
  /-- number of people in the group, as printed. -/
  sampleSize : Nat
  /-- the indicator, by the paper's label. -/
  indicator : String
  /-- how the indicator was measured. -/
  method : String
  /-- body position during the recording, when the paper gives one. -/
  posture : Option String
  /-- unit as printed, when the paper gives one. -/
  unit : Option String
  /-- the printed mean. -/
  mean : Rat
  /-- the printed "±" figure. -/
  spread : Rat
  /-- what the "±" figure is; `none` when not stated. -/
  spreadKind : Option String
  /-- whether the table prints an asterisk on this value. -/
  flaggedWithAsterisk : Bool
  /-- what the asterisk means; `none` when not stated. -/
  asteriskMeaning : Option String
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- Stress index in the first prone recording, group at the start of the shift period. -/
def Rc0f5a615e58b98a5 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .startOfShiftPeriod, sampleSize := 56,
        indicator := "IN1 (stress index)",
        method := "cardiointervalography (heart rate variability recording)",
        posture := some "prone, first prone recording before the upright test",
        unit := none, mean := 93.84, spread := 4.32, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "first prone block of the cardiointerval recording table; the same figures are repeated in the table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Stress index in the first prone recording, group at the end of the shift period. -/
def Rb330f21c845b36e9 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .endOfShiftPeriod, sampleSize := 56,
        indicator := "IN1 (stress index)",
        method := "cardiointervalography (heart rate variability recording)",
        posture := some "prone, first prone recording before the upright test",
        unit := none, mean := 70.2, spread := 1.79, spreadKind := none,
        flaggedWithAsterisk := true, asteriskMeaning := none,
        placement := "first prone block of the cardiointerval recording table; the same figures are repeated in the table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Stress index in the upright recording, group at the start of the shift period. -/
def Rb9652b3ffbdd7dd9 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .startOfShiftPeriod, sampleSize := 56,
        indicator := "IN2 (stress index)",
        method := "cardiointervalography (heart rate variability recording)",
        posture := some "upright",
        unit := none, mean := 171.11, spread := 8.20, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "upright block of the cardiointerval recording table; the same figures are repeated in the table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Stress index in the upright recording, group at the end of the shift period. -/
def R3b607f920e2c818a : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .endOfShiftPeriod, sampleSize := 56,
        indicator := "IN2 (stress index)",
        method := "cardiointervalography (heart rate variability recording)",
        posture := some "upright",
        unit := none, mean := 120.19, spread := 5.53, spreadKind := none,
        flaggedWithAsterisk := true, asteriskMeaning := none,
        placement := "upright block of the cardiointerval recording table; the same figures are repeated in the table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Right hand strength, group at the start of the shift period. -/
def R83c3c92541e4d4f9 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .startOfShiftPeriod, sampleSize := 56,
        indicator := "Right hand strength",
        method := "dynamometry (the text states physical strength was determined by dynamometry; the table row does not name the method)",
        posture := none,
        unit := some "kg/body mass", mean := 47, spread := 0.12, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Right hand strength, group at the end of the shift period. -/
def R60db6521161685b4 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .endOfShiftPeriod, sampleSize := 56,
        indicator := "Right hand strength",
        method := "dynamometry (the text states physical strength was determined by dynamometry; the table row does not name the method)",
        posture := none,
        unit := some "kg/body mass", mean := 50, spread := 0.41, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Left hand strength, group at the start of the shift period. -/
def R6f2d18963a6700fc : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .startOfShiftPeriod, sampleSize := 56,
        indicator := "Left hand strength",
        method := "dynamometry (the text states physical strength was determined by dynamometry; the table row does not name the method)",
        posture := none,
        unit := some "kg/body mass", mean := 45, spread := 0.21, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Left hand strength, group at the end of the shift period. -/
def Re9ce11b13570d934 : Record GroupMeanWithSpread :=
  { value :=
      { population := "shift set-up workers of oilfield equipment at the Sporyshevskoye oil field, summer shift period; whether the two groups are the same workers is not stated",
        group := .endOfShiftPeriod, sampleSize := 56,
        indicator := "Left hand strength",
        method := "dynamometry (the text states physical strength was determined by dynamometry; the table row does not name the method)",
        posture := none,
        unit := some "kg/body mass", mean := 48, spread := 0.28, spreadKind := none,
        flaggedWithAsterisk := false, asteriskMeaning := none,
        placement := "table of vegetative and morpho-functional criteria",
        source := "this paper, measured by the authors" },
    intake := W4239267511_intake }

/-- Claim 3: In accordancewith the cardiointervalography and measured physical strength by the method of dynamometry, there weredynamic indicators in groups at the stage of warming-up and during the completion of works.

    The warming-up stage is read as the group examined at the start of the shift period,
    and the completion of works as the group examined at its end.

    Proved part: the printed group means differ between these two groups for the
    cardiointervalography stress index in both the prone and the upright recording, and for
    right and left hand strength measured by dynamometry.

    not stated: weredynamic: the paper gives no test or threshold for when a difference between the groups counts as a change; the asterisk on some values is not explained, and the dynamometry rows carry no test at all. -/
theorem W4239267511_claim_3 :
    Rc0f5a615e58b98a5.value.group = .startOfShiftPeriod ∧
    Rb330f21c845b36e9.value.group = .endOfShiftPeriod ∧
    Rc0f5a615e58b98a5.value.mean ≠ Rb330f21c845b36e9.value.mean ∧
    Rb9652b3ffbdd7dd9.value.group = .startOfShiftPeriod ∧
    R3b607f920e2c818a.value.group = .endOfShiftPeriod ∧
    Rb9652b3ffbdd7dd9.value.mean ≠ R3b607f920e2c818a.value.mean ∧
    R83c3c92541e4d4f9.value.group = .startOfShiftPeriod ∧
    R60db6521161685b4.value.group = .endOfShiftPeriod ∧
    R83c3c92541e4d4f9.value.mean ≠ R60db6521161685b4.value.mean ∧
    R6f2d18963a6700fc.value.group = .startOfShiftPeriod ∧
    Re9ce11b13570d934.value.group = .endOfShiftPeriod ∧
    R6f2d18963a6700fc.value.mean ≠ Re9ce11b13570d934.value.mean := by
  decide +kernel

end Organum
