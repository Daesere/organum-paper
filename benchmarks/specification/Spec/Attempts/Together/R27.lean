import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R27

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


/-- How the layer of foam was dried. -/
inductive «DryingMethod» where
  /-- Freeze-drying -/
  | «freezeDrying»
  /-- Oven-drying -/
  | «ovenDrying»
  /-- Other -/
  | «other»
  deriving DecidableEq, Repr

/-- A tested recipe for making instant prickly pear powder, with measurements of the foam and the finished powder. -/
structure Answer where
  /-- How the layer of foam was dried. -/
  «dryingMethod» : «DryingMethod»
  /-- The amount of maltodextrin added, in grams per 100 grams of prickly pear extract. -/
  «maltodextrin» : Rat
  /-- How long the mixture was whipped, in minutes. -/
  «whippingTime» : Option (Rat)
  /-- The thickness of the foam layer before drying, in millimeters. -/
  «foamThickness» : Option (Rat)
  /-- The increase in volume during whipping, as a percentage of the starting volume. -/
  «foamExpansion» : Option (Rat)
  /-- The percentage of the initial foam volume remaining after the foam was left to stand. -/
  «foamStability» : Option (Rat)
  /-- The water content of the finished powder, in grams per 100 grams of powder. -/
  «moisture» : Rat
  /-- The percentage of the powder’s dry weight that dissolved in water. -/
  «solubility» : Rat
  /-- The total phenolic content, in milligrams of gallic acid equivalents per 100 grams of powder. -/
  «phenolicContent» : Option (Rat)
  /-- The percentage of DPPH radicals neutralized by the powder sample in the antioxidant test. -/
  «antioxidantActivity» : Rat
  /-- The water absorbed during exposure to humid air, in grams per 100 grams of dry powder. -/
  «moistureUptake» : Option (Rat)
  /-- The percentage of the powder’s mass that formed lumps in the caking test. -/
  «caking» : Option (Rat)
  /-- The mass of loose powder per unit volume, in grams per milliliter. -/
  «bulkDensity» : Option (Rat)
  /-- The powder’s lightness in CIELAB L* units on a scale from 0 to 100. -/
  «lightness» : Option (Rat)
  /-- Whether the powder particles were photographed with a scanning electron microscope. -/
  «microscopy» : Option (Bool)
  deriving DecidableEq, Repr

/-- Rule 1: maltodextrin is from 0 to 60, both included. -/
def maltodextrinOk (a : Answer) : Bool :=
  within 0 60 a.maltodextrin

/-- Rule 2: whipping time, if given, is from 0.5 to 60 minutes, both included. -/
def whippingTimeOk (a : Answer) : Bool :=
  missingOr a.whippingTime (fun t => within (1/2 : Rat) 60 t)

/-- Rule 3: foam expansion, if given, is at least 10 percent. -/
def foamExpansionOk (a : Answer) : Bool :=
  missingOr a.foamExpansion (fun e => decide ((10 : Rat) ≤ e))

/-- Rule 4: foam thickness, if given, is from 0.5 to 30 mm, both included, for any dryer. -/
def foamThicknessOk (a : Answer) : Bool :=
  missingOr a.foamThickness (fun t => within (1/2 : Rat) 30 t)

/-- Rule 5: with oven-drying, foam thickness, if given, is at most 15 mm. -/
def ovenLayerOk (a : Answer) : Bool :=
  match a.dryingMethod with
  | DryingMethod.ovenDrying => missingOr a.foamThickness (fun t => decide (t ≤ (15 : Rat)))
  | DryingMethod.freezeDrying => true
  | DryingMethod.other => true

/-- Rule 6: at least one of whipping time and foam thickness is given. -/
def hasFoamMatSetting (a : Answer) : Bool :=
  a.whippingTime.isSome || a.foamThickness.isSome

/-- Rule 7: at least one of whipping time and foam expansion is given. -/
def hasWhippingTarget (a : Answer) : Bool :=
  a.whippingTime.isSome || a.foamExpansion.isSome

/-- Rule 8: with another drying method, foam thickness is given. -/
def otherDryerHasLayer (a : Answer) : Bool :=
  match a.dryingMethod with
  | DryingMethod.other => a.foamThickness.isSome
  | DryingMethod.freezeDrying => true
  | DryingMethod.ovenDrying => true

/-- Rule 9: moisture is at most 20 g per 100 g of powder, with no lower limit. -/
def moistureOk (a : Answer) : Bool :=
  decide (a.moisture ≤ (20 : Rat))

/-- An answer is accepted exactly when it meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  maltodextrinOk a &&
  whippingTimeOk a &&
  foamExpansionOk a &&
  foamThicknessOk a &&
  ovenLayerOk a &&
  hasFoamMatSetting a &&
  hasWhippingTarget a &&
  otherDryerHasLayer a &&
  moistureOk a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «dryingMethod» := «DryingMethod».«freezeDrying», «maltodextrin» := (10 : Rat), «whippingTime» := some ((12 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((204 : Rat)), «foamStability» := some ((967 / 10 : Rat)), «moisture» := (29 / 10 : Rat), «solubility» := (951 / 10 : Rat), «phenolicContent» := some ((477 : Rat)), «antioxidantActivity» := (853 / 10 : Rat), «moistureUptake» := some ((63 / 5 : Rat)), «caking» := some ((34 / 5 : Rat)), «bulkDensity» := some ((1 / 4 : Rat)), «lightness» := some ((579 / 10 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (15 : Rat), «whippingTime» := some ((5 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((120 : Rat)), «foamStability» := some ((88 : Rat)), «moisture» := (21 / 5 : Rat), «solubility» := (185 / 2 : Rat), «phenolicContent» := some ((620 : Rat)), «antioxidantActivity» := (392 / 5 : Rat), «moistureUptake» := some ((81 / 10 : Rat)), «caking» := some ((16 / 5 : Rat)), «bulkDensity» := some ((12 / 25 : Rat)), «lightness» := some ((563 / 10 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«freezeDrying», «maltodextrin» := (15 / 2 : Rat), «whippingTime» := some ((11 : Rat)), «foamThickness» := some ((6 : Rat)), «foamExpansion» := some ((168 : Rat)), «foamStability» := some ((959 / 10 : Rat)), «moisture» := (13 / 5 : Rat), «solubility» := (469 / 5 : Rat), «phenolicContent» := some ((539 : Rat)), «antioxidantActivity» := (441 / 5 : Rat), «moistureUptake» := none, «caking» := none, «bulkDensity» := some ((11 / 50 : Rat)), «lightness» := some ((256 / 5 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (12 : Rat), «whippingTime» := some ((12 : Rat)), «foamThickness» := some ((4 : Rat)), «foamExpansion» := some ((152 : Rat)), «foamStability» := some ((464 / 5 : Rat)), «moisture» := (43 / 10 : Rat), «solubility» := (458 / 5 : Rat), «phenolicContent» := some ((376 : Rat)), «antioxidantActivity» := (359 / 5 : Rat), «moistureUptake» := some ((131 / 10 : Rat)), «caking» := some ((17 / 2 : Rat)), «bulkDensity» := some ((39 / 100 : Rat)), «lightness» := some ((617 / 10 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«freezeDrying», «maltodextrin» := (15 : Rat), «whippingTime» := some ((3 / 2 : Rat)), «foamThickness» := some ((3 : Rat)), «foamExpansion» := some ((135 : Rat)), «foamStability» := some ((89 : Rat)), «moisture» := (16 / 5 : Rat), «solubility» := (953 / 10 : Rat), «phenolicContent» := some ((760 : Rat)), «antioxidantActivity» := (431 / 5 : Rat), «moistureUptake» := some ((44 / 5 : Rat)), «caking» := some ((29 / 10 : Rat)), «bulkDensity» := some ((17 / 50 : Rat)), «lightness» := some ((123 / 2 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«freezeDrying», «maltodextrin» := (15 : Rat), «whippingTime» := some ((8 : Rat)), «foamThickness» := some ((6 : Rat)), «foamExpansion» := some ((177 : Rat)), «foamStability» := some ((476 / 5 : Rat)), «moisture» := (27 / 10 : Rat), «solubility» := (484 / 5 : Rat), «phenolicContent» := some ((354 : Rat)), «antioxidantActivity» := (473 / 5 : Rat), «moistureUptake» := some ((51 / 5 : Rat)), «caking» := some ((51 / 10 : Rat)), «bulkDensity» := some ((27 / 100 : Rat)), «lightness» := some ((643 / 10 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (18 : Rat), «whippingTime» := some ((7 : Rat)), «foamThickness» := some ((3 : Rat)), «foamExpansion» := some ((121 : Rat)), «foamStability» := some ((442 / 5 : Rat)), «moisture» := (16 / 5 : Rat), «solubility» := (967 / 10 : Rat), «phenolicContent» := none, «antioxidantActivity» := (125 / 2 : Rat), «moistureUptake» := some ((83 / 10 : Rat)), «caking» := some ((41 / 10 : Rat)), «bulkDensity» := some ((21 / 50 : Rat)), «lightness» := some ((667 / 10 : Rat)), «microscopy» := none } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (8 : Rat), «whippingTime» := some ((9 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((164 : Rat)), «foamStability» := some ((468 / 5 : Rat)), «moisture» := (23 / 5 : Rat), «solubility» := (489 / 5 : Rat), «phenolicContent» := some ((421 : Rat)), «antioxidantActivity» := (773 / 10 : Rat), «moistureUptake» := some ((143 / 10 : Rat)), «caking» := some ((46 / 5 : Rat)), «bulkDensity» := some ((37 / 100 : Rat)), «lightness» := some ((266 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (0 : Rat), «whippingTime» := some ((8 : Rat)), «foamThickness» := some ((4 : Rat)), «foamExpansion» := some ((180 : Rat)), «foamStability» := some ((90 : Rat)), «moisture» := (24 / 5 : Rat), «solubility» := (436 / 5 : Rat), «phenolicContent» := some ((910 : Rat)), «antioxidantActivity» := (853 / 10 : Rat), «moistureUptake» := some ((62 / 5 : Rat)), «caking» := some ((29 / 2 : Rat)), «bulkDensity» := some ((41 / 100 : Rat)), «lightness» := some ((256 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (25 : Rat), «whippingTime» := some ((3 : Rat)), «foamThickness» := some ((8 : Rat)), «foamExpansion» := some ((65 : Rat)), «foamStability» := some ((62 : Rat)), «moisture» := (34 / 5 : Rat), «solubility» := (357 / 5 : Rat), «phenolicContent» := some ((310 : Rat)), «antioxidantActivity» := (77 / 2 : Rat), «moistureUptake» := some ((91 / 5 : Rat)), «caking» := some ((142 / 5 : Rat)), «bulkDensity» := some ((16 / 25 : Rat)), «lightness» := some ((421 / 10 : Rat)), «microscopy» := some (false) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (15 : Rat), «whippingTime» := some ((0 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((0 : Rat)), «foamStability» := some ((0 : Rat)), «moisture» := (23 / 5 : Rat), «solubility» := (159 / 2 : Rat), «phenolicContent» := some ((590 : Rat)), «antioxidantActivity» := (721 / 10 : Rat), «moistureUptake» := some ((49 / 5 : Rat)), «caking» := some ((32 / 5 : Rat)), «bulkDensity» := some ((18 / 25 : Rat)), «lightness» := some ((95 / 2 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«other», «maltodextrin» := (12 : Rat), «whippingTime» := some ((12 : Rat)), «foamThickness» := some ((4 : Rat)), «foamExpansion» := some ((174 : Rat)), «foamStability» := some ((477 / 5 : Rat)), «moisture» := (33 / 10 : Rat), «solubility» := (476 / 5 : Rat), «phenolicContent» := some ((411 : Rat)), «antioxidantActivity» := (801 / 10 : Rat), «moistureUptake» := some ((53 / 5 : Rat)), «caking» := some ((59 / 10 : Rat)), «bulkDensity» := some ((8 / 25 : Rat)), «lightness» := some ((571 / 10 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«other», «maltodextrin» := (8 : Rat), «whippingTime» := some ((9 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((143 : Rat)), «foamStability» := some ((927 / 10 : Rat)), «moisture» := (9 / 2 : Rat), «solubility» := (463 / 5 : Rat), «phenolicContent» := some ((438 : Rat)), «antioxidantActivity» := (377 / 5 : Rat), «moistureUptake» := some ((68 / 5 : Rat)), «caking» := some ((81 / 10 : Rat)), «bulkDensity» := some ((19 / 50 : Rat)), «lightness» := some ((272 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«other», «maltodextrin» := (5 : Rat), «whippingTime» := some ((7 : Rat)), «foamThickness» := some ((5 / 2 : Rat)), «foamExpansion» := some ((140 : Rat)), «foamStability» := some ((86 : Rat)), «moisture» := (9 / 2 : Rat), «solubility» := (456 / 5 : Rat), «phenolicContent» := some ((795 : Rat)), «antioxidantActivity» := (407 / 5 : Rat), «moistureUptake» := some ((111 / 10 : Rat)), «caking» := none, «bulkDensity» := some ((11 / 25 : Rat)), «lightness» := some ((184 / 5 : Rat)), «microscopy» := none } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (15 : Rat), «whippingTime» := none, «foamThickness» := none, «foamExpansion» := some ((151 : Rat)), «foamStability» := some ((919 / 10 : Rat)), «moisture» := (21 / 5 : Rat), «solubility» := (468 / 5 : Rat), «phenolicContent» := some ((338 : Rat)), «antioxidantActivity» := (727 / 10 : Rat), «moistureUptake» := some ((101 / 10 : Rat)), «caking» := some ((63 / 10 : Rat)), «bulkDensity» := some ((19 / 50 : Rat)), «lightness» := some ((631 / 10 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«other», «maltodextrin» := (20 : Rat), «whippingTime» := some ((4 : Rat)), «foamThickness» := some ((3 : Rat)), «foamExpansion» := some ((95 : Rat)), «foamStability» := some ((82 : Rat)), «moisture» := (51 / 10 : Rat), «solubility» := (454 / 5 : Rat), «phenolicContent» := some ((540 : Rat)), «antioxidantActivity» := (356 / 5 : Rat), «moistureUptake» := some ((38 / 5 : Rat)), «caking» := some ((24 / 5 : Rat)), «bulkDensity» := some ((11 / 20 : Rat)), «lightness» := some ((248 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«freezeDrying», «maltodextrin» := (12 : Rat), «whippingTime» := some ((5 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := none, «foamStability» := none, «moisture» := (31 / 10 : Rat), «solubility» := (476 / 5 : Rat), «phenolicContent» := some ((810 : Rat)), «antioxidantActivity» := (873 / 10 : Rat), «moistureUptake» := some ((91 / 10 : Rat)), «caking» := some ((12 / 5 : Rat)), «bulkDensity» := some ((33 / 100 : Rat)), «lightness» := some ((312 / 5 : Rat)), «microscopy» := some (true) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«other», «maltodextrin» := (10 : Rat), «whippingTime» := some ((10 : Rat)), «foamThickness» := some ((3 : Rat)), «foamExpansion» := some ((181 : Rat)), «foamStability» := some ((941 / 10 : Rat)), «moisture» := (39 / 10 : Rat), «solubility» := (943 / 10 : Rat), «phenolicContent» := some ((397 : Rat)), «antioxidantActivity» := (381 / 5 : Rat), «moistureUptake» := some ((59 / 5 : Rat)), «caking» := some ((37 / 5 : Rat)), «bulkDensity» := some ((7 / 20 : Rat)), «lightness» := some ((284 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (180 : Rat), «whippingTime» := some ((5 : Rat)), «foamThickness» := some ((5 : Rat)), «foamExpansion» := some ((90 : Rat)), «foamStability» := some ((94 : Rat)), «moisture» := (13 / 5 : Rat), «solubility» := (491 / 5 : Rat), «phenolicContent» := some ((115 : Rat)), «antioxidantActivity» := (93 / 5 : Rat), «moistureUptake» := some ((31 / 10 : Rat)), «caking» := some ((9 / 10 : Rat)), «bulkDensity» := some ((67 / 100 : Rat)), «lightness» := some ((421 / 5 : Rat)), «microscopy» := some (false) } : Answer),
   ({ «dryingMethod» := «DryingMethod».«ovenDrying», «maltodextrin» := (15 : Rat), «whippingTime» := none, «foamThickness» := none, «foamExpansion» := some ((125 : Rat)), «foamStability» := some ((87 : Rat)), «moisture» := (41 / 10 : Rat), «solubility» := (459 / 5 : Rat), «phenolicContent» := some ((605 : Rat)), «antioxidantActivity» := (769 / 10 : Rat), «moistureUptake» := some ((42 / 5 : Rat)), «caking» := some ((19 / 5 : Rat)), «bulkDensity» := some ((23 / 50 : Rat)), «lightness» := some ((276 / 5 : Rat)), «microscopy» := some (false) } : Answer)]

/-- How should I foam-mat dry prickly pear extract to make an instant drink powder that dissolves easily and keeps much of the fruit’s antioxidant activity? -/
def tried : Organum.Spec.Tried :=
  ⟨"How should I foam-mat dry prickly pear extract to make an instant drink powder that dissolves easily and keeps much of the fruit’s antioxidant activity?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R27.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 6 := by decide +kernel

end Organum.Spec.Attempts.Together.R27
