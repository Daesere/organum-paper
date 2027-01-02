import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R09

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


/-- Sex of the mice enrolled. -/
inductive «MouseSex» where
  /-- Male -/
  | «male»
  /-- Female -/
  | «female»
  /-- Both -/
  | «both»
  deriving DecidableEq, Repr

/-- Type of training used in the exercise program. -/
inductive «ExerciseType» where
  /-- Endurance -/
  | «endurance»
  /-- Resistance -/
  | «resistance»
  /-- Both endurance and resistance -/
  | «bothEnduranceAndResistance»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- How the mice received the supplement. -/
inductive «SupplementDelivery» where
  /-- Mixed into food -/
  | «mixedIntoFood»
  /-- Mixed into drinking water -/
  | «mixedIntoDrinkingWater»
  /-- Given directly by mouth -/
  | «givenDirectlyByMouth»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- Conditions assigned to the group. -/
inductive «GroupsTreatment» where
  /-- Normal weight bearing -/
  | «normalWeightBearing»
  /-- Unloading alone -/
  | «unloadingAlone»
  /-- Unloading with intermittent weight bearing -/
  | «unloadingWithIntermittentWeightBearing»
  /-- Unloading with exercise -/
  | «unloadingWithExercise»
  /-- Unloading with exercise and supplements -/
  | «unloadingWithExerciseAndSupplements»
  /-- Unloading with supplements alone -/
  | «unloadingWithSupplementsAlone»
  deriving DecidableEq, Repr

/-- one of: Treatment and measurements for each study group. -/
structure «GroupsItem» where
  /-- Conditions assigned to the group. -/
  «treatment» : «GroupsTreatment»
  /-- Average mass of the soleus calf muscle at the end of the study, in milligrams. -/
  «soleusMass» : Rat
  /-- Change in the group's average physical performance test score from before to after unloading, in percent. -/
  «performanceChange» : Rat
  /-- Average cross-sectional area of soleus muscle fibers at the end of the study, in square micrometers. -/
  «fiberArea» : Option (Rat)
  /-- Share of the sampled muscle tissue area occupied by collagen at the end of the study, in percent. -/
  «collagenArea» : Option (Rat)
  deriving DecidableEq, Repr

/-- A completed mouse study comparing muscle and physical performance measurements across groups given different exercise and supplement regimens during hindlimb unloading. -/
structure Answer where
  /-- Number of mice enrolled in the study. -/
  «mouseCount» : Rat
  /-- Sex of the mice enrolled. -/
  «mouseSex» : «MouseSex»
  /-- Average age of the mice at the start of the study, in weeks. -/
  «startingAge» : Option (Rat)
  /-- Length of the hindlimb unloading period, in days. -/
  «unloadingDuration» : Rat
  /-- Type of training used in the exercise program. -/
  «exerciseType» : «ExerciseType»
  /-- Length of exercise training before unloading began, in days. -/
  «advanceTraining» : Rat
  /-- Number of exercise sessions per week during unloading. -/
  «weeklySessions» : Option (Rat)
  /-- Whether the supplement contained ergothioneine. -/
  «ergothioneine» : Bool
  /-- Whether the supplement contained beta-hydroxy-beta-methylbutyrate (HMB). -/
  «hmb» : Bool
  /-- Whether the supplement contained nacre powder. -/
  «nacre» : Bool
  /-- How the mice received the supplement. -/
  «supplementDelivery» : Option («SupplementDelivery»)
  /-- Treatment and measurements for each study group. -/
  «groups» : List «GroupsItem»
  deriving DecidableEq, Repr

/-- Rule 1 and 2: expects at least one group with the given treatment. -/
def hasArm (a : Answer) (t : GroupsTreatment) : Bool :=
  a.groups.any fun g => g.treatment == t

/-- Rule 1: expects an exercise arm and an exercise plus supplements arm. -/
def hasSupplementComparison (a : Answer) : Bool :=
  hasArm a GroupsTreatment.unloadingWithExercise &&
  hasArm a GroupsTreatment.unloadingWithExerciseAndSupplements

/-- Rule 2: expects an unloaded, untreated arm. -/
def hasAtrophyBaseline (a : Answer) : Bool :=
  hasArm a GroupsTreatment.unloadingAlone

/-- Rule 3, first part: expects every treatment to occur at most once. -/
def treatmentsAreDistinct (a : Answer) : Bool :=
  howManyDifferent (a.groups.map fun g => g.treatment) == a.groups.length

/-- Rule 3, second part: expects the exercise arm and the exercise plus supplements arm
to differ in soleus mass or in performance change. -/
def comparedArmsDiffer (a : Answer) : Bool :=
  a.groups.all fun x =>
    a.groups.all fun y =>
      (!(x.treatment == GroupsTreatment.unloadingWithExercise)) ||
      (!(y.treatment == GroupsTreatment.unloadingWithExerciseAndSupplements)) ||
      (!(x.soleusMass == y.soleusMass)) ||
      (!(x.performanceChange == y.performanceChange))

/-- Rule 4: expects at least one of the three supplements. -/
def hasSupplement (a : Answer) : Bool :=
  a.ergothioneine || a.hmb || a.nacre

/-- Rule 5: expects 12 to 42 days of unloading. -/
def unloadingDurationOk (a : Answer) : Bool :=
  within 12 42 a.unloadingDuration

/-- Rule 6: expects every soleus mass to be 1.5 to 20 mg. -/
def soleusMassesOk (a : Answer) : Bool :=
  a.groups.all fun g => within (3/2 : Rat) 20 g.soleusMass

/-- Rule 7, first part: expects every performance change to be -85 to +60 percent. -/
def performanceChangesOk (a : Answer) : Bool :=
  a.groups.all fun g => within (-85 : Rat) 60 g.performanceChange

/-- Rule 7, second part: expects at least one performance change that is not exactly 0. -/
def performanceNotAllZero (a : Answer) : Bool :=
  a.groups.any fun g => !(g.performanceChange == (0 : Rat))

/-- Rule 8: expects fiber area 300 to 3500 square micrometers and collagen area
0 to 40 percent, each only where present. -/
def histologyOk (a : Answer) : Bool :=
  a.groups.all fun g =>
    (missingOr g.fiberArea fun v => within 300 3500 v) &&
    (missingOr g.collagenArea fun v => within 0 40 v)

/-- Three mice for every entry of `groups`, summed as a `Rat`. -/
def threeMicePerArm (a : Answer) : Rat :=
  total (a.groups.map fun _ => (3 : Rat))

/-- Rule 9: expects 16 to 600 mice, and at least 3 times the number of groups. -/
def mouseCountOk (a : Answer) : Bool :=
  within 16 600 a.mouseCount && decide (threeMicePerArm a ≤ a.mouseCount)

/-- Rule 10: expects 1 to 14 weekly sessions if present; if absent, at least 1 day of
advance training. -/
def trainingOnRecord (a : Answer) : Bool :=
  (missingOr a.weeklySessions fun s => within 1 14 s) &&
  ((knownAnd a.weeklySessions fun _ => true) || decide (1 ≤ a.advanceTraining))

/-- Rule 11: expects 0 to 90 days of advance training. -/
def advanceTrainingOk (a : Answer) : Bool :=
  within 0 90 a.advanceTraining

/-- Rule 12: expects a starting age of 5 to 130 weeks where present. -/
def startingAgeOk (a : Answer) : Bool :=
  missingOr a.startingAge fun w => within 5 130 w

/-- Accepts an answer exactly when it meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  hasSupplementComparison a &&
  hasAtrophyBaseline a &&
  treatmentsAreDistinct a &&
  comparedArmsDiffer a &&
  hasSupplement a &&
  unloadingDurationOk a &&
  soleusMassesOk a &&
  performanceChangesOk a &&
  performanceNotAllZero a &&
  histologyOk a &&
  mouseCountOk a &&
  trainingOnRecord a &&
  advanceTrainingOk a &&
  startingAgeOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «mouseCount» := (30 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((20 : Rat)), «unloadingDuration» := (56 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (7 : Rat), «weeklySessions» := some ((2 : Rat)), «ergothioneine» := true, «hmb» := false, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«other»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (21 / 5 : Rat), «performanceChange» := (-567 / 10 : Rat), «fiberArea» := some ((710 : Rat)), «collagenArea» := some ((57 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (29 / 5 : Rat), «performanceChange» := (-191 / 5 : Rat), «fiberArea» := some ((980 : Rat)), «collagenArea» := some ((44 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (32 / 5 : Rat), «performanceChange» := (-421 / 10 : Rat), «fiberArea» := some ((1080 : Rat)), «collagenArea» := some ((81 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (60 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((12 : Rat)), «unloadingDuration» := (21 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (0 : Rat), «weeklySessions» := some ((3 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (91 / 10 : Rat), «performanceChange» := (13 / 10 : Rat), «fiberArea» := some ((1880 : Rat)), «collagenArea» := some ((17 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (24 / 5 : Rat), «performanceChange» := (-34 : Rat), «fiberArea» := some ((980 : Rat)), «collagenArea» := some ((46 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithIntermittentWeightBearing», «soleusMass» := (61 / 10 : Rat), «performanceChange» := (-47 / 2 : Rat), «fiberArea» := some ((1260 : Rat)), «collagenArea» := some ((71 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (5 : Rat), «performanceChange» := (-164 / 5 : Rat), «fiberArea» := some ((1020 : Rat)), «collagenArea» := some ((89 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (36 / 5 : Rat), «performanceChange» := (-73 / 5 : Rat), «fiberArea» := some ((1490 : Rat)), «collagenArea» := some ((57 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (71 / 10 : Rat), «performanceChange» := (-151 / 10 : Rat), «fiberArea» := some ((1470 : Rat)), «collagenArea» := some ((59 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (50 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((10 : Rat)), «unloadingDuration» := (21 : Rat), «exerciseType» := «ExerciseType».«bothEnduranceAndResistance», «advanceTraining» := (21 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := true, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (21 / 2 : Rat), «performanceChange» := (43 / 5 : Rat), «fiberArea» := some ((1810 : Rat)), «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (31 / 5 : Rat), «performanceChange» := (-177 / 5 : Rat), «fiberArea» := some ((1040 : Rat)), «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (44 / 5 : Rat), «performanceChange» := (-93 / 10 : Rat), «fiberArea» := some ((1510 : Rat)), «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (103 / 10 : Rat), «performanceChange» := (47 / 10 : Rat), «fiberArea» := some ((1770 : Rat)), «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (69 / 10 : Rat), «performanceChange» := (-146 / 5 : Rat), «fiberArea» := some ((1160 : Rat)), «collagenArea» := none } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (24 : Rat), «mouseSex» := «MouseSex».«both», «startingAge» := some ((16 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (7 : Rat), «weeklySessions» := some ((4 : Rat)), «ergothioneine» := true, «hmb» := false, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«givenDirectlyByMouth»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (15 / 2 : Rat), «performanceChange» := (-89 / 5 : Rat), «fiberArea» := some ((1440 : Rat)), «collagenArea» := some ((13 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (89 / 10 : Rat), «performanceChange» := (-47 / 5 : Rat), «fiberArea» := some ((1730 : Rat)), «collagenArea» := some ((49 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (32 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := none, «unloadingDuration» := (14 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (21 : Rat), «weeklySessions» := some ((6 : Rat)), «ergothioneine» := false, «hmb» := false, «nacre» := true, «supplementDelivery» := none, «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (109 / 10 : Rat), «performanceChange» := (3 : Rat), «fiberArea» := none, «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (32 / 5 : Rat), «performanceChange» := (-53 / 2 : Rat), «fiberArea» := none, «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (41 / 5 : Rat), «performanceChange» := (-66 / 5 : Rat), «fiberArea» := none, «collagenArea» := none } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (87 / 10 : Rat), «performanceChange» := (-54 / 5 : Rat), «fiberArea» := none, «collagenArea» := none } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (32 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((12 : Rat)), «unloadingDuration» := (21 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (0 : Rat), «weeklySessions» := some ((3 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«givenDirectlyByMouth»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (37 / 5 : Rat), «performanceChange» := (-84 / 5 : Rat), «fiberArea» := some ((1320 : Rat)), «collagenArea» := some ((51 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (15 / 2 : Rat), «performanceChange» := (-86 / 5 : Rat), «fiberArea» := some ((1335 : Rat)), «collagenArea» := some ((26 / 5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (20 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((24 : Rat)), «unloadingDuration» := (18 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (5 : Rat), «weeklySessions» := some ((3 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (111 / 10 : Rat), «performanceChange» := (1 / 2 : Rat), «fiberArea» := some ((2080 : Rat)), «collagenArea» := some ((19 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (6 : Rat), «performanceChange» := (-147 / 5 : Rat), «fiberArea» := some ((1170 : Rat)), «collagenArea» := some ((87 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (81 / 10 : Rat), «performanceChange» := (-81 / 5 : Rat), «fiberArea» := some ((1570 : Rat)), «collagenArea» := some ((31 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (9 : Rat), «performanceChange» := (-21 / 2 : Rat), «fiberArea» := some ((1760 : Rat)), «collagenArea» := some ((5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (72 : Rat), «mouseSex» := «MouseSex».«both», «startingAge» := some ((36 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«bothEnduranceAndResistance», «advanceTraining» := (42 : Rat), «weeklySessions» := some ((3 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (53 / 5 : Rat), «performanceChange» := (7 / 5 : Rat), «fiberArea» := some ((1790 : Rat)), «collagenArea» := some ((47 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (61 / 10 : Rat), «performanceChange» := (-199 / 5 : Rat), «fiberArea» := some ((1020 : Rat)), «collagenArea» := some ((17 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithIntermittentWeightBearing», «soleusMass» := (73 / 10 : Rat), «performanceChange» := (-55 / 2 : Rat), «fiberArea» := some ((1230 : Rat)), «collagenArea» := some ((37 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (46 / 5 : Rat), «performanceChange» := (-56 / 5 : Rat), «fiberArea» := some ((1550 : Rat)), «collagenArea» := some ((57 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (46 / 5 : Rat), «performanceChange» := (-56 / 5 : Rat), «fiberArea» := some ((1560 : Rat)), «collagenArea» := some ((11 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (34 / 5 : Rat), «performanceChange» := (-339 / 10 : Rat), «fiberArea» := some ((1140 : Rat)), «collagenArea» := some ((39 / 5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (48 : Rat), «mouseSex» := «MouseSex».«both», «startingAge» := some ((24 : Rat)), «unloadingDuration» := (35 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (7 : Rat), «weeklySessions» := some ((6 : Rat)), «ergothioneine» := true, «hmb» := false, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (51 / 5 : Rat), «performanceChange» := (5 / 2 : Rat), «fiberArea» := some ((1760 : Rat)), «collagenArea» := some ((21 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (53 / 10 : Rat), «performanceChange» := (-241 / 5 : Rat), «fiberArea» := some ((890 : Rat)), «collagenArea» := some ((91 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (79 / 10 : Rat), «performanceChange» := (-39 / 2 : Rat), «fiberArea» := some ((1340 : Rat)), «collagenArea» := some ((61 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (71 / 10 : Rat), «performanceChange» := (-132 / 5 : Rat), «fiberArea» := some ((1210 : Rat)), «collagenArea» := some ((34 / 5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (36 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((9 : Rat)), «unloadingDuration» := (42 : Rat), «exerciseType» := «ExerciseType».«other», «advanceTraining» := (0 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«givenDirectlyByMouth»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (22 / 5 : Rat), «performanceChange» := (-216 / 5 : Rat), «fiberArea» := some ((860 : Rat)), «collagenArea» := some ((119 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithIntermittentWeightBearing», «soleusMass» := (29 / 5 : Rat), «performanceChange» := (-148 / 5 : Rat), «fiberArea» := some ((1150 : Rat)), «collagenArea» := some ((17 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (67 / 10 : Rat), «performanceChange» := (-41 / 2 : Rat), «fiberArea» := some ((1340 : Rat)), «collagenArea» := some ((7 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (79 / 10 : Rat), «performanceChange» := (-113 / 10 : Rat), «fiberArea» := some ((1590 : Rat)), «collagenArea» := some ((26 / 5 : Rat)) } : «GroupsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «mouseCount» := (36 : Rat), «mouseSex» := «MouseSex».«both», «startingAge» := some ((14 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (14 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (26 / 5 : Rat), «performanceChange» := (-361 / 10 : Rat), «fiberArea» := some ((1030 : Rat)), «collagenArea» := some ((99 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (32 / 5 : Rat), «performanceChange» := (-134 / 5 : Rat), «fiberArea» := some ((1280 : Rat)), «collagenArea» := some ((81 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (87 / 10 : Rat), «performanceChange» := (-51 / 5 : Rat), «fiberArea» := some ((1710 : Rat)), «collagenArea» := some ((51 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (28 : Rat), «mouseSex» := «MouseSex».«both», «startingAge» := some ((48 : Rat)), «unloadingDuration» := (42 : Rat), «exerciseType» := «ExerciseType».«bothEnduranceAndResistance», «advanceTraining» := (28 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := true, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (52 / 5 : Rat), «performanceChange» := (13 / 10 : Rat), «fiberArea» := some ((1750 : Rat)), «collagenArea» := some ((26 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (89 / 10 : Rat), «performanceChange» := (-68 / 5 : Rat), «fiberArea» := some ((1490 : Rat)), «collagenArea» := some ((63 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (24 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((14 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (21 : Rat), «weeklySessions» := some ((3 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithIntermittentWeightBearing», «soleusMass» := (37 / 5 : Rat), «performanceChange» := (-149 / 5 : Rat), «fiberArea» := some ((1250 : Rat)), «collagenArea» := some ((71 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (91 / 10 : Rat), «performanceChange» := (-73 / 5 : Rat), «fiberArea» := some ((1540 : Rat)), «collagenArea» := some ((27 / 5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (36 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((26 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«bothEnduranceAndResistance», «advanceTraining» := (14 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := true, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«givenDirectlyByMouth»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (42 / 5 : Rat), «performanceChange» := (-98 / 5 : Rat), «fiberArea» := some ((1420 : Rat)), «collagenArea» := some ((61 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (91 / 10 : Rat), «performanceChange» := (-66 / 5 : Rat), «fiberArea» := some ((1530 : Rat)), «collagenArea» := some ((11 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (19 / 2 : Rat), «performanceChange» := (-49 / 5 : Rat), «fiberArea» := some ((1610 : Rat)), «collagenArea» := some ((49 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (40 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((18 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (42 : Rat), «weeklySessions» := some ((0 : Rat)), «ergothioneine» := true, «hmb» := false, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (93 / 10 : Rat), «performanceChange» := (8 / 5 : Rat), «fiberArea» := some ((1590 : Rat)), «collagenArea» := some ((21 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (27 / 5 : Rat), «performanceChange» := (-204 / 5 : Rat), «fiberArea» := some ((910 : Rat)), «collagenArea» := some ((43 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (61 / 10 : Rat), «performanceChange» := (-69 / 2 : Rat), «fiberArea» := some ((1030 : Rat)), «collagenArea» := some ((38 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (34 / 5 : Rat), «performanceChange» := (-279 / 10 : Rat), «fiberArea» := some ((1140 : Rat)), «collagenArea» := some ((34 / 5 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (2 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((18 : Rat)), «unloadingDuration» := (21 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (14 : Rat), «weeklySessions» := some ((4 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«givenDirectlyByMouth»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (17 / 2 : Rat), «performanceChange» := (-91 / 5 : Rat), «fiberArea» := some ((1430 : Rat)), «collagenArea» := some ((29 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (47 / 5 : Rat), «performanceChange» := (-21 / 2 : Rat), «fiberArea» := some ((1590 : Rat)), «collagenArea» := some ((51 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (48 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((16 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (7 : Rat), «weeklySessions» := some ((6 : Rat)), «ergothioneine» := false, «hmb» := false, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (46 / 5 : Rat), «performanceChange» := (29 / 10 : Rat), «fiberArea» := some ((1560 : Rat)), «collagenArea» := some ((41 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (51 / 10 : Rat), «performanceChange» := (-443 / 10 : Rat), «fiberArea» := some ((860 : Rat)), «collagenArea» := some ((89 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithIntermittentWeightBearing», «soleusMass» := (63 / 10 : Rat), «performanceChange» := (-317 / 10 : Rat), «fiberArea» := some ((1070 : Rat)), «collagenArea» := some ((73 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (36 / 5 : Rat), «performanceChange» := (-108 / 5 : Rat), «fiberArea» := some ((1220 : Rat)), «collagenArea» := some ((31 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (61 / 10 : Rat), «performanceChange» := (-171 / 5 : Rat), «fiberArea» := some ((1030 : Rat)), «collagenArea» := some ((15 / 2 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (30 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((12 : Rat)), «unloadingDuration» := (28 : Rat), «exerciseType» := «ExerciseType».«endurance», «advanceTraining» := (0 : Rat), «weeklySessions» := some ((0 : Rat)), «ergothioneine» := true, «hmb» := true, «nacre» := false, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (11 : Rat), «performanceChange» := (2 / 5 : Rat), «fiberArea» := some ((2090 : Rat)), «collagenArea» := some ((17 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (27 / 5 : Rat), «performanceChange» := (-379 / 10 : Rat), «fiberArea» := some ((1050 : Rat)), «collagenArea» := some ((52 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithSupplementsAlone», «soleusMass» := (67 / 10 : Rat), «performanceChange» := (-53 / 2 : Rat), «fiberArea» := some ((1310 : Rat)), «collagenArea» := some ((8 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (36 : Rat), «mouseSex» := «MouseSex».«female», «startingAge» := some ((12 : Rat)), «unloadingDuration» := (7 : Rat), «exerciseType» := «ExerciseType».«bothEnduranceAndResistance», «advanceTraining» := (10 : Rat), «weeklySessions» := some ((4 : Rat)), «ergothioneine» := false, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoDrinkingWater»), «groups» := [({ «treatment» := «GroupsTreatment».«normalWeightBearing», «soleusMass» := (46 / 5 : Rat), «performanceChange» := (9 / 10 : Rat), «fiberArea» := some ((1900 : Rat)), «collagenArea» := some ((7 / 2 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingAlone», «soleusMass» := (37 / 5 : Rat), «performanceChange» := (-88 / 5 : Rat), «fiberArea» := some ((1490 : Rat)), «collagenArea» := some ((53 / 10 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExercise», «soleusMass» := (81 / 10 : Rat), «performanceChange» := (-52 / 5 : Rat), «fiberArea» := some ((1650 : Rat)), «collagenArea» := some ((23 / 5 : Rat)) } : «GroupsItem»), ({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (17 / 2 : Rat), «performanceChange» := (-39 / 5 : Rat), «fiberArea» := some ((1740 : Rat)), «collagenArea» := some ((41 / 10 : Rat)) } : «GroupsItem»)] } : Answer),
   ({ «mouseCount» := (12 : Rat), «mouseSex» := «MouseSex».«male», «startingAge» := some ((10 : Rat)), «unloadingDuration» := (21 : Rat), «exerciseType» := «ExerciseType».«resistance», «advanceTraining» := (14 : Rat), «weeklySessions» := some ((5 : Rat)), «ergothioneine» := true, «hmb» := true, «nacre» := true, «supplementDelivery» := some («SupplementDelivery».«mixedIntoFood»), «groups» := [({ «treatment» := «GroupsTreatment».«unloadingWithExerciseAndSupplements», «soleusMass» := (93 / 10 : Rat), «performanceChange» := (-42 / 5 : Rat), «fiberArea» := some ((1820 : Rat)), «collagenArea» := some ((47 / 10 : Rat)) } : «GroupsItem»)] } : Answer)]

/-- Does adding nutritional supplements to an exercise program help mice keep their muscle mass and physical performance when their hind legs go weeks without bearing weight? -/
def tried : Organum.Spec.Tried :=
  ⟨"Does adding nutritional supplements to an exercise program help mice keep their muscle mass and physical performance when their hind legs go weeks without bearing weight?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R09.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Together.R09
