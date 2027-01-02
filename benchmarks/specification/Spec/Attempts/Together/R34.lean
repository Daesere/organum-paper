import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R34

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

/-- The rule used the current number of pickers (missing is treated like `false`). -/
def usesStaffing (e : ReleaseRulesItem) : Bool :=
  e.staffingInput == some true

/-- Rule 1(a), first way: the limit is changed by a trained model, whatever it limits. -/
def governedByModel (e : ReleaseRulesItem) : Bool :=
  e.limitSetting == ReleaseRulesLimitSetting.changedByATrainedModel

/-- The rule limits one of the three named quantities. -/
def namedQuantity (e : ReleaseRulesItem) : Bool :=
  (e.quantityLimited == ReleaseRulesQuantityLimited.boxesInTheSystem) ||
  (e.quantityLimited == ReleaseRulesQuantityLimited.unfinishedPicks) ||
  (e.quantityLimited == ReleaseRulesQuantityLimited.boxesReleasedPerMinute)

/-- The limit is held fixed, changed on a schedule or changed by preset rules. -/
def namedSetting (e : ReleaseRulesItem) : Bool :=
  (e.limitSetting == ReleaseRulesLimitSetting.heldFixed) ||
  (e.limitSetting == ReleaseRulesLimitSetting.changedOnASchedule) ||
  (e.limitSetting == ReleaseRulesLimitSetting.changedByPresetRules)

/-- Rule 1(a): the entry says what governs release. -/
def saysWhatGoverns (e : ReleaseRulesItem) : Bool :=
  governedByModel e || (namedQuantity e && namedSetting e)

/-- The entry limits the same quantity as the starting rule (never so for `otherRule`). -/
def sameQuantityAsBaseline (b : BaselineRule) (e : ReleaseRulesItem) : Bool :=
  ((b == BaselineRule.fixedBoxLimit) &&
    (e.quantityLimited == ReleaseRulesQuantityLimited.boxesInTheSystem)) ||
  ((b == BaselineRule.fixedLimitOnUnfinishedPicks) &&
    (e.quantityLimited == ReleaseRulesQuantityLimited.unfinishedPicks)) ||
  ((b == BaselineRule.fixedReleaseRate) &&
    (e.quantityLimited == ReleaseRulesQuantityLimited.boxesReleasedPerMinute))

/-- Rule 1(b), negated: the entry is only the starting rule again. -/
def isBaselineAgain (b : BaselineRule) (e : ReleaseRulesItem) : Bool :=
  (e.limitSetting == ReleaseRulesLimitSetting.heldFixed) &&
  (!(usesStaffing e)) &&
  (sameQuantityAsBaseline b e)

/-- The entry counts under rule 1: both (a) and (b) hold. -/
def isCountingEntry (b : BaselineRule) (e : ReleaseRulesItem) : Bool :=
  (saysWhatGoverns e) && (!(isBaselineAgain b e))

/-- All entries that count under rule 1. -/
def countingEntries (a : Answer) : List ReleaseRulesItem :=
  a.releaseRules.filter (fun e => isCountingEntry a.baselineRule e)

/-- Two entries differ in quantity, in setting or in the use of staffing. -/
def entriesDiffer (x y : ReleaseRulesItem) : Bool :=
  (!(x.quantityLimited == y.quantityLimited)) ||
  (!(x.limitSetting == y.limitSetting)) ||
  (!(usesStaffing x == usesStaffing y))

/-- Rule 1: expects at least one counting entry. -/
def realAlternativeTested (a : Answer) : Bool :=
  a.releaseRules.any (fun e => isCountingEntry a.baselineRule e)

/-- Rule 2: with two or more counting entries, expects at least two that differ. -/
def alternativesToldApart (a : Answer) : Bool :=
  (decide ((countingEntries a).length ≤ 1)) ||
  ((countingEntries a).any (fun x => (countingEntries a).any (fun y => entriesDiffer x y)))

/-- Rule 3: expects 2 to 100 zones, if given. -/
def severalZones (a : Answer) : Bool :=
  missingOr a.zoneCount (fun z => within 2 100 z)

/-- Rule 4: expects at least 4 hours, and at most 10,000 live or 1,000,000 otherwise, if given. -/
def possibleTestTime (a : Answer) : Bool :=
  missingOr a.testHours (fun h =>
    (decide ((4 : Rat) ≤ h)) &&
    (((a.testSetting == TestSetting.workingWarehouse) && (decide (h ≤ (10000 : Rat)))) ||
     ((!(a.testSetting == TestSetting.workingWarehouse)) && (decide (h ≤ (1000000 : Rat))))))

/-- 4 hours for each entry in `releaseRules`, plus 4 hours for the starting rule. -/
def liveHoursNeeded (a : Answer) : Rat :=
  total (a.releaseRules.map (fun _ => (4 : Rat))) + (4 : Rat)

/-- Rule 5: in a working warehouse, expects at least 4 × (entries + 1) hours, if given. -/
def enoughLiveTimePerRule (a : Answer) : Bool :=
  (!(a.testSetting == TestSetting.workingWarehouse)) ||
  (missingOr a.testHours (fun h => decide (liveHoursNeeded a ≤ h)))

/-- Rule 6: expects real orders or a known disturbance, unless tested in both settings. -/
def someRealVariation (a : Answer) : Bool :=
  (a.testSetting == TestSetting.both) ||
  (a.orderSource == some OrderSource.customerOrders) ||
  (a.orderSource == some OrderSource.both) ||
  (a.staffingVaried == some true) ||
  (a.speedVaried == some true) ||
  (a.stockShortfalls == some true)

/-- Rule 7: expects at most two of the four describing facts to be missing. -/
def systemRecognisable (a : Answer) : Bool :=
  decide (howMany [a.zoneCount.isNone, a.orderSource.isNone,
    a.testHours.isNone, a.baselineRate.isNone] ≤ 2)

/-- Rule 8: if staffing never varied, expects a counting entry that does not use staffing. -/
def staffingRulesExercised (a : Answer) : Bool :=
  (!(a.staffingVaried == some false)) ||
  ((countingEntries a).any (fun e => !(usesStaffing e)))

/-- Rule 9: if the starting rule is `otherRule`, expects its rate to be given. -/
def vagueBaselineHasRate (a : Answer) : Bool :=
  (!(a.baselineRule == BaselineRule.otherRule)) || (a.baselineRate.isSome)

/-- Rule 10: expects a starting rate from 40 to 100,000 picks per hour, if given. -/
def lineReallyWorking (a : Answer) : Bool :=
  missingOr a.baselineRate (fun r => within 40 100000 r)

/-- The answer is one that the person would want: all ten rules hold. -/
def accepts (a : Answer) : Bool :=
  (realAlternativeTested a) &&
  (alternativesToldApart a) &&
  (severalZones a) &&
  (possibleTestTime a) &&
  (enoughLiveTimePerRule a) &&
  (someRealVariation a) &&
  (systemRecognisable a) &&
  (staffingRulesExercised a) &&
  (vagueBaselineHasRate a) &&
  (lineReallyWorking a)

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
  ⟨"How can we get more picks done per hour by changing when we let new boxes onto a conveyor that runs through several picking zones?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R34.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R34
