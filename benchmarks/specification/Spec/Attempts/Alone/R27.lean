import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R27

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

/-- No real carrier: the sugary extract dries to a sticky mass, not to a loose instant powder. -/
def noCarrier (a : Answer) : Bool :=
  decide (a.maltodextrin < 1)

/-- More carrier than extract: this is flavoured maltodextrin, not a prickly pear drink. -/
def mostlyCarrier (a : Answer) : Bool :=
  decide (a.maltodextrin > 100)

/-- Whipping for a few seconds makes no foam; whipping far beyond an hour is not practical. -/
def whippingPointless (a : Answer) : Bool :=
  !(ifStated a.whippingTime (fun t => within (1/2 : Rat) 75 t))

/-- A film too thin to spread as a foam, or a slab too thick to dry as a mat. -/
def layerNotAMat (a : Answer) : Bool :=
  !(ifStated a.foamThickness (fun t => within (1/2 : Rat) 30 t))

/-- The volume hardly rose, so a liquid was dried and not a foam (or the figure is impossible). -/
def noFoamFormed (a : Answer) : Bool :=
  !(ifStated a.foamExpansion (fun x => decide (x > 10) && decide (x ≤ 2000)))

/-- The foam collapsed before it could dry as a mat (or more than all of it remained). -/
def foamCollapsed (a : Answer) : Bool :=
  !(ifStated a.foamStability (fun x => within 15 100 x))

/-- Too wet to be a powder, or an impossible water content. -/
def notADryPowder (a : Answer) : Bool :=
  decide (a.moisture > 17) || decide (a.moisture < 0)

/-- Most of it stays undissolved, so it is no instant drink powder; above 100 is impossible. -/
def notAnInstantPowder (a : Answer) : Bool :=
  !(within 30 100 a.solubility)

/-- The antioxidant test is at its floor or gives an impossible figure, so it shows nothing. -/
def antioxidantTestEmpty (a : Answer) : Bool :=
  !(within 3 100 a.antioxidantActivity)

/-- A phenolic content that no fruit powder can have. -/
def phenolicsImpossible (a : Answer) : Bool :=
  !(ifStated a.phenolicContent (fun x => decide (x > 0) && decide (x ≤ 20000)))

/-- Side measurements that are physically impossible for a loose powder. -/
def sideFigureImpossible (a : Answer) : Bool :=
  (!(ifStated a.bulkDensity (fun x => decide (x > 0) && decide (x ≤ (3/2 : Rat))))) ||
  (!(ifStated a.lightness (fun x => within 0 100 x))) ||
  (!(ifStated a.caking (fun x => within 0 100 x))) ||
  (!(ifStated a.moistureUptake (fun x => decide (x ≥ 0))))

/-- Most of what describes making and spreading the foam is missing: the key step is blank. -/
def foamStepBlank (a : Answer) : Bool :=
  decide (howMany [
    missing a.whippingTime,
    missing a.foamThickness,
    missing a.foamExpansion,
    missing a.foamStability] ≥ 3)

/-- Drying route unnamed, and neither whipping time nor layer thickness given: nothing to follow. -/
def noMethodToFollow (a : Answer) : Bool :=
  (a.dryingMethod == .other) && (missing a.whippingTime) && (missing a.foamThickness)

/-- Weaknesses that are forgiven alone, but not when many come together. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- the fruit is strongly diluted, or there is hardly any carrier
    ((decide (a.maltodextrin > 60)) || (decide (a.maltodextrin < 3)), 1),
    -- a damp product
    (decide (a.moisture ≥ 12), 1),
    -- a poor foam
    ((stated a.foamExpansion (fun x => decide (x < 50))) ||
      (stated a.foamStability (fun x => decide (x < 40))), 1),
    -- a layer that dries slowly without a freeze-dryer
    ((!(a.dryingMethod == .freezeDrying)) &&
      (stated a.foamThickness (fun t => decide (t > 15))), 1),
    -- awkward whipping
    (stated a.whippingTime (fun t => (decide (t ≥ 40)) || (decide (t < 1))), 1),
    -- both working instructions are missing
    ((missing a.whippingTime) && (missing a.foamThickness), 2)]

def accepts (a : Answer) : Bool :=
  (!(noCarrier a)) &&
  (!(mostlyCarrier a)) &&
  (!(whippingPointless a)) &&
  (!(layerNotAMat a)) &&
  (!(noFoamFormed a)) &&
  (!(foamCollapsed a)) &&
  (!(notADryPowder a)) &&
  (!(notAnInstantPowder a)) &&
  (!(antioxidantTestEmpty a)) &&
  (!(phenolicsImpossible a)) &&
  (!(sideFigureImpossible a)) &&
  (!(foamStepBlank a)) &&
  (!(noMethodToFollow a)) &&
  (decide (weaknesses a < 4))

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
  ⟨"How should I foam-mat dry prickly pear extract to make an instant drink powder that dissolves easily and keeps much of the fruit’s antioxidant activity?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R27.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 8 := by decide +kernel

end Organum.Spec.Attempts.Alone.R27
