import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R34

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


/-- Where the release rules were tested. -/
inductive «TestSetting» where
  /-- Simulation -/
  | «simulation»
  /-- Working warehouse -/
  | «workingWarehouse»
  /-- Both -/
  | «both»
  deriving DecidableEq, Repr

/-- Where the orders used in the tests came from. -/
inductive «OrderSource» where
  /-- Customer orders -/
  | «customerOrders»
  /-- Generated orders -/
  | «generatedOrders»
  /-- Both -/
  | «both»
  deriving DecidableEq, Repr

/-- Which release rule was used as the starting point for comparisons. -/
inductive «BaselineRule» where
  /-- Fixed box limit -/
  | «fixedBoxLimit»
  /-- Fixed limit on unfinished picks -/
  | «fixedLimitOnUnfinishedPicks»
  /-- Fixed release rate -/
  | «fixedReleaseRate»
  /-- Other rule -/
  | «otherRule»
  deriving DecidableEq, Repr

/-- What the rule put a limit on. -/
inductive «ReleaseRulesQuantityLimited» where
  /-- Boxes in the system -/
  | «boxesInTheSystem»
  /-- Unfinished picks -/
  | «unfinishedPicks»
  /-- Boxes released per minute -/
  | «boxesReleasedPerMinute»
  /-- Other quantity -/
  | «otherQuantity»
  /-- No explicit limit -/
  | «noExplicitLimit»
  deriving DecidableEq, Repr

/-- How the limit was set during operation. -/
inductive «ReleaseRulesLimitSetting» where
  /-- Held fixed -/
  | «heldFixed»
  /-- Changed on a schedule -/
  | «changedOnASchedule»
  /-- Changed by preset rules -/
  | «changedByPresetRules»
  /-- Changed by a trained model -/
  | «changedByATrainedModel»
  /-- No explicit limit -/
  | «noExplicitLimit»
  deriving DecidableEq, Repr

/-- one of: The alternative release rules tested and the results for each. -/
structure «ReleaseRulesItem» where
  /-- What the rule put a limit on. -/
  «quantityLimited» : «ReleaseRulesQuantityLimited»
  /-- How the limit was set during operation. -/
  «limitSetting» : «ReleaseRulesLimitSetting»
  /-- Whether the rule used the current number of pickers to decide when to release boxes. -/
  «staffingInput» : Option (Bool)
  /-- Percentage change in average picks completed per hour compared with the starting rule. -/
  «pickRateChange» : Rat
  /-- Percentage change in the number of extra trips boxes made around the conveyor compared with the starting rule. -/
  «recirculationChange» : Option (Rat)
  deriving DecidableEq, Repr

/-- A study comparing rules for letting new boxes onto the conveyor, with measured results for each rule. -/
structure Answer where
  /-- Where the release rules were tested. -/
  «testSetting» : «TestSetting»
  /-- Number of picking zones in the system studied. -/
  «zoneCount» : Option (Rat)
  /-- Where the orders used in the tests came from. -/
  «orderSource» : Option («OrderSource»)
  /-- Hours of warehouse operation covered by the tests. -/
  «testHours» : Option (Rat)
  /-- Whether the number of pickers changed during the tests. -/
  «staffingVaried» : Option (Bool)
  /-- Whether individual pickers worked at different speeds in the tests. -/
  «speedVaried» : Option (Bool)
  /-- Whether the tests included times when a picking zone ran out of an item. -/
  «stockShortfalls» : Option (Bool)
  /-- Which release rule was used as the starting point for comparisons. -/
  «baselineRule» : «BaselineRule»
  /-- Average number of picks completed per hour under the starting rule. -/
  «baselineRate» : Option (Rat)
  /-- The alternative release rules tested and the results for each. -/
  «releaseRules» : List «ReleaseRulesItem»
  deriving DecidableEq, Repr

/-- The entry is the same kind of rule as the starting rule, so nothing shows what was changed.
    A rule that also looks at the number of pickers does show a change. -/
def sameAsStart (b : BaselineRule) (r : ReleaseRulesItem) : Bool :=
  (r.limitSetting == .heldFixed) &&
  (!(r.staffingInput == some true)) &&
  (((b == .fixedBoxLimit) && (r.quantityLimited == .boxesInTheSystem)) ||
   ((b == .fixedLimitOnUnfinishedPicks) && (r.quantityLimited == .unfinishedPicks)) ||
   ((b == .fixedReleaseRate) && (r.quantityLimited == .boxesReleasedPerMinute)))

/-- The entry says what to control and how, so that the person could try it. -/
def tellsWhatToDo (r : ReleaseRulesItem) : Bool :=
  (!(r.quantityLimited == .otherQuantity)) &&
  (!(r.limitSetting == .noExplicitLimit)) &&
  (!((r.quantityLimited == .noExplicitLimit) && (r.limitSetting == .heldFixed)))

/-- A real alternative to the starting rule. -/
def realAlternative (b : BaselineRule) (r : ReleaseRulesItem) : Bool :=
  (tellsWhatToDo r) && (!(sameAsStart b r))

/-- Two entries are described identically. -/
def sameDescription (r s : ReleaseRulesItem) : Bool :=
  (r.quantityLimited == s.quantityLimited) &&
  (r.limitSetting == s.limitSetting) &&
  (r.staffingInput == s.staffingInput)

/-- The results of two entries clearly differ. -/
def resultsDiffer (r s : ReleaseRulesItem) : Bool :=
  (decide (r.pickRateChange - s.pickRateChange > 3)) ||
  (decide (s.pickRateChange - r.pickRateChange > 3))

/-- No other entry has the same description but a clearly different result. -/
def canBeToldApart (rs : List ReleaseRulesItem) (r : ReleaseRulesItem) : Bool :=
  !(rs.any (fun s => (sameDescription r s) && (resultsDiffer r s)))

/-- Several zones are asked for: one zone has nothing to balance, and far more than
    a hundred is another kind of system. -/
def badZoneCount (a : Answer) : Bool :=
  !(ifStated a.zoneCount (fun z => within 2 110 z))

/-- An hour or two is mostly the conveyor filling up. -/
def testFarTooShort (a : Answer) : Bool :=
  !(ifStated a.testHours (fun h => decide (h > 2)))

/-- How many rules share the test hours, the starting rule included. -/
def rulesCompared (a : Answer) : Rat :=
  ((a.releaseRules.length + 1 : Nat) : Rat)

/-- Live hours are shared by all rules: each needs a fair part of a shift.
    Many years of live trial are not believable either. -/
def badLiveTrial (a : Answer) : Bool :=
  (a.testSetting == .workingWarehouse) &&
  (!(ifStated a.testHours (fun h =>
      (decide (h ≥ 8)) &&
      (decide (h ≥ 4 * (rulesCompared a))) &&
      (decide (h ≤ 50000)))))

/-- The whole system is practically idle, or faster than any real warehouse. -/
def badBaselineRate (a : Answer) : Bool :=
  !(ifStated a.baselineRate (fun p => within 50 70000 p))

/-- Picks per hour for each zone are beyond belief. -/
def badRatePerZone (a : Answer) : Bool :=
  !(ifStated a.baselineRate (fun p =>
      ifStated a.zoneCount (fun z =>
        (decide (p ≥ 10 * z)) && (decide (p ≤ 5000 * z)))))

/-- A pick rate can't fall by 100 percent or more in a working system. -/
def impossibleChange (a : Answer) : Bool :=
  a.releaseRules.any (fun r => decide (r.pickRateChange ≤ -100))

/-- No alternative that differs from the starting rule and says what to control.
    This also covers an empty list. -/
def noRealAlternative (a : Answer) : Bool :=
  !(a.releaseRules.any (fun r => realAlternative a.baselineRule r))

/-- Every real alternative has a twin with the same description and another result,
    so the person can't tell which one to use. -/
def onlyIndistinctRules (a : Answer) : Bool :=
  !(a.releaseRules.any (fun r =>
      (realAlternative a.baselineRule r) && (canBeToldApart a.releaseRules r)))

/-- Too many facts about what was tested are missing. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.zoneCount,
    missing a.orderSource,
    missing a.testHours,
    missing a.staffingVaried,
    missing a.speedVaried,
    missing a.stockShortfalls,
    missing a.baselineRate] ≥ 4)

/-- Weaknesses that are forgiven alone. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- hardly "several zones", or a very large system
    (stated a.zoneCount (fun z => (decide (z < 3)) || (decide (z > 70))), 1),
    -- a short test
    (stated a.testHours (fun h => decide (h < 24)), 1),
    -- fully idealised conditions
    ((a.staffingVaried == some false) && (a.speedVaried == some false) &&
      (a.stockShortfalls == some false), 1),
    -- only one alternative to choose from
    (decide (a.releaseRules.length ≤ 1), 1),
    -- neither the size of the system nor the length of the test is known
    ((missing a.zoneCount) && (missing a.testHours), 2),
    -- an impossible side measure casts doubt on the results
    (a.releaseRules.any (fun r =>
      stated r.recirculationChange (fun c => decide (c < -100))), 1)]

def accepts (a : Answer) : Bool :=
  (!(badZoneCount a)) &&
  (!(testFarTooShort a)) &&
  (!(badLiveTrial a)) &&
  (!(badBaselineRate a)) &&
  (!(badRatePerZone a)) &&
  (!(impossibleChange a)) &&
  (!(noRealAlternative a)) &&
  (!(onlyIndistinctRules a)) &&
  (!(tooMuchMissing a)) &&
  (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «testSetting» := «TestSetting».«both», «zoneCount» := some ((9 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((1800 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := none, «baselineRule» := «BaselineRule».«fixedLimitOnUnfinishedPicks», «baselineRate» := some ((1100 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (0 : Rat), «recirculationChange» := some ((-7 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (0 : Rat), «recirculationChange» := some ((-14 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((6 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((160 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((420 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (24 / 5 : Rat), «recirculationChange» := some ((-12 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (41 / 5 : Rat), «recirculationChange» := some ((-37 / 2 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByATrainedModel», «staffingInput» := some (true), «pickRateChange» := (23 / 2 : Rat), «recirculationChange» := some ((-24 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((8 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((2400 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((840 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (5 : Rat), «recirculationChange» := some ((-12 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (14 : Rat), «recirculationChange» := some ((-32 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (9 : Rat), «recirculationChange» := some ((-21 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((7 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((720 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((900 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (-6 : Rat), «recirculationChange» := some ((-35 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (-2 : Rat), «recirculationChange» := some ((-22 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (-1 : Rat), «recirculationChange» := some ((-8 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«both», «zoneCount» := some ((12 : Rat)), «orderSource» := some («OrderSource».«both»), «testHours» := some ((3600 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedLimitOnUnfinishedPicks», «baselineRate» := some ((1500 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (16 / 5 : Rat), «recirculationChange» := some ((-5 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (38 / 5 : Rat), «recirculationChange» := some ((-18 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByATrainedModel», «staffingInput» := some (true), «pickRateChange» := (57 / 5 : Rat), «recirculationChange» := some ((-25 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((10 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((960 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((1250 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (12 / 5 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (32 / 5 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (44 / 5 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((6 : Rat)), «orderSource» := some («OrderSource».«generatedOrders»), «testHours» := some ((40 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((450 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (41 / 10 : Rat), «recirculationChange» := some ((-46 / 5 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (38 / 5 : Rat), «recirculationChange» := some ((-35 / 2 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((3 : Rat)), «orderSource» := some («OrderSource».«generatedOrders»), «testHours» := some ((100 : Rat)), «staffingVaried» := some (false), «speedVaried» := some (false), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedLimitOnUnfinishedPicks», «baselineRate» := none, «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (31 / 10 : Rat), «recirculationChange» := some ((-5 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByATrainedModel», «staffingInput» := some (false), «pickRateChange» := (37 / 5 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((16 : Rat)), «orderSource» := some («OrderSource».«both»), «testHours» := some ((12000 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((2000 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (9 / 2 : Rat), «recirculationChange» := some ((-14 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (34 / 5 : Rat), «recirculationChange» := some ((-19 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (26 / 5 : Rat), «recirculationChange» := some ((-10 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (93 / 10 : Rat), «recirculationChange» := some ((-23 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByATrainedModel», «staffingInput» := some (true), «pickRateChange» := (101 / 10 : Rat), «recirculationChange» := some ((-26 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«noExplicitLimit», «limitSetting» := «ReleaseRulesLimitSetting».«noExplicitLimit», «staffingInput» := some (false), «pickRateChange» := (-23 / 2 : Rat), «recirculationChange» := some ((85 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((4 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((160 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((480 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (25 / 2 : Rat), «recirculationChange» := some ((10 : Rat)) } : «ReleaseRulesItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((8 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((1 / 10 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedLimitOnUnfinishedPicks», «baselineRate» := some ((600 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (10 : Rat), «recirculationChange» := some ((-50 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (-10 : Rat), «recirculationChange» := some ((50 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (20 : Rat), «recirculationChange» := some ((0 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (0 : Rat), «recirculationChange» := some ((-50 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (-20 : Rat), «recirculationChange» := some ((100 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((8 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((320 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((920 : Rat)), «releaseRules» := [] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((2 : Rat)), «orderSource» := some («OrderSource».«generatedOrders»), «testHours» := some ((2 : Rat)), «staffingVaried» := some (false), «speedVaried» := some (false), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((150 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (4 : Rat), «recirculationChange» := some ((-81 / 10 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (false), «pickRateChange» := (11 / 2 : Rat), «recirculationChange» := some ((-54 / 5 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((5 : Rat)), «orderSource» := some («OrderSource».«generatedOrders»), «testHours» := some ((1 / 40 : Rat)), «staffingVaried» := some (false), «speedVaried» := some (false), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((480 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (25 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«changedOnASchedule», «staffingInput» := some (false), «pickRateChange» := (-25 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((1 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((640 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((180 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (10 : Rat), «recirculationChange» := some ((-15 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesReleasedPerMinute», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := some (true), «pickRateChange» := (15 : Rat), «recirculationChange» := some ((-20 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«both», «zoneCount» := some ((6 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((1200 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((720 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«otherQuantity», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := none, «pickRateChange» := (11 : Rat), «recirculationChange» := some ((-19 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«otherQuantity», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := none, «pickRateChange» := (-4 : Rat), «recirculationChange» := some ((8 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := none, «orderSource» := none, «testHours» := none, «staffingVaried» := none, «speedVaried» := none, «stockShortfalls» := none, «baselineRule» := «BaselineRule».«otherRule», «baselineRate» := none, «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«unfinishedPicks», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (13 : Rat), «recirculationChange» := some ((-20 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((4 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((120 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«otherRule», «baselineRate» := some ((380 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«otherQuantity», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := none, «pickRateChange» := (19 / 5 : Rat), «recirculationChange» := some ((-36 / 5 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«otherQuantity», «limitSetting» := «ReleaseRulesLimitSetting».«changedByPresetRules», «staffingInput» := none, «pickRateChange» := (32 / 5 : Rat), «recirculationChange» := some ((-139 / 10 : Rat)) } : «ReleaseRulesItem»), ({ «quantityLimited» := «ReleaseRulesQuantityLimited».«otherQuantity», «limitSetting» := «ReleaseRulesLimitSetting».«changedByATrainedModel», «staffingInput» := none, «pickRateChange» := (89 / 10 : Rat), «recirculationChange» := some ((-39 / 2 : Rat)) } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«simulation», «zoneCount» := some ((6 : Rat)), «orderSource» := some («OrderSource».«generatedOrders»), «testHours» := some ((1 : Rat)), «staffingVaried» := some (false), «speedVaried» := some (false), «stockShortfalls» := some (false), «baselineRule» := «BaselineRule».«fixedReleaseRate», «baselineRate» := some ((2 : Rat)), «releaseRules» := [({ «quantityLimited» := «ReleaseRulesQuantityLimited».«boxesInTheSystem», «limitSetting» := «ReleaseRulesLimitSetting».«heldFixed», «staffingInput» := some (false), «pickRateChange» := (100 : Rat), «recirculationChange» := none } : «ReleaseRulesItem»)] } : Answer),
   ({ «testSetting» := «TestSetting».«workingWarehouse», «zoneCount» := some ((6 : Rat)), «orderSource» := some («OrderSource».«customerOrders»), «testHours» := some ((80 : Rat)), «staffingVaried» := some (true), «speedVaried» := some (true), «stockShortfalls» := some (true), «baselineRule» := «BaselineRule».«fixedBoxLimit», «baselineRate» := some ((410 : Rat)), «releaseRules» := [] } : Answer)]

/-- How can we get more picks done per hour by changing when we let new boxes onto a conveyor that runs through several picking zones? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can we get more picks done per hour by changing when we let new boxes onto a conveyor that runs through several picking zones?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R34.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R34
