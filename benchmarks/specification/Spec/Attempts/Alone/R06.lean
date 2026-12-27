import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R06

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


/-- How selenium was added to the tea. -/
inductive «SeleniumMethod» where
  /-- Soil treatment -/
  | «soilTreatment»
  /-- Leaf spray -/
  | «leafSpray»
  /-- Nutrient solution -/
  | «nutrientSolution»
  /-- Addition during tea processing -/
  | «additionDuringTeaProcessing»
  /-- Other method -/
  | «otherMethod»
  deriving DecidableEq, Repr

/-- How the rats developed high blood pressure. -/
inductive «HypertensionMethod» where
  /-- High-salt diet -/
  | «highSaltDiet»
  /-- Other diet -/
  | «otherDiet»
  /-- Drug treatment -/
  | «drugTreatment»
  /-- Surgery -/
  | «surgery»
  /-- Inherited trait -/
  | «inheritedTrait»
  /-- Other method -/
  | «otherMethod»
  deriving DecidableEq, Repr

/-- The sex of the rats in the study. -/
inductive «RatSex» where
  /-- Male -/
  | «male»
  /-- Female -/
  | «female»
  /-- Both -/
  | «both»
  deriving DecidableEq, Repr

/-- How the rats received the tea. -/
inductive «TeaDelivery» where
  /-- Drinking water -/
  | «drinkingWater»
  /-- Feeding tube -/
  | «feedingTube»
  /-- Mixed into food -/
  | «mixedIntoFood»
  /-- Other method -/
  | «otherMethod»
  deriving DecidableEq, Repr

/-- What the group received during the treatment period. -/
inductive «StudyGroupsTreatment» where
  /-- Regular black tea -/
  | «regularBlackTea»
  /-- Selenium-enriched black tea -/
  | «seleniumEnrichedBlackTea»
  /-- Selenium alone -/
  | «seleniumAlone»
  /-- Blood pressure medicine -/
  | «bloodPressureMedicine»
  /-- No treatment -/
  | «noTreatment»
  /-- Other treatment -/
  | «otherTreatment»
  deriving DecidableEq, Repr

/-- one of: The treatment and measurements for each group of rats. -/
structure «StudyGroupsItem» where
  /-- What the group received during the treatment period. -/
  «treatment» : «StudyGroupsTreatment»
  /-- The number of rats in the group. -/
  «ratCount» : Option (Rat)
  /-- The group's average systolic blood pressure at the end of treatment, in millimeters of mercury. -/
  «systolicPressure» : Option (Rat)
  /-- The group's average activity of the enzyme eNOS in blood serum at the end of treatment, in units per milliliter. -/
  «enosActivity» : Option (Rat)
  /-- The group's average nitric oxide level in blood serum at the end of treatment, in micromoles per liter. -/
  «nitricOxide» : Option (Rat)
  deriving DecidableEq, Repr

/-- How the researchers looked for proteins that tea compounds might act on. -/
inductive «TargetSearch» where
  /-- Protein databases and networks -/
  | «proteinDatabasesAndNetworks»
  /-- Laboratory binding tests -/
  | «laboratoryBindingTests»
  /-- Both approaches -/
  | «bothApproaches»
  /-- Other method -/
  | «otherMethod»
  /-- No search -/
  | «noSearch»
  deriving DecidableEq, Repr

/-- Where the computer model placed EGCG on the eNOS enzyme relative to the site that binds a molecule called BH4. -/
inductive «ModeledBindingSite» where
  /-- Inside the BH4 site -/
  | «insideTheBh4Site»
  /-- Next to the BH4 site -/
  | «nextToTheBh4Site»
  /-- Elsewhere on the enzyme -/
  | «elsewhereOnTheEnzyme»
  /-- No binding site found -/
  | «noBindingSiteFound»
  deriving DecidableEq, Repr

/-- A completed study comparing the chemical makeup of the two teas and their effects on rats with high blood pressure, with results from computer models of how tea compounds interact with proteins. -/
structure Answer where
  /-- How selenium was added to the tea. -/
  «seleniumMethod» : Option («SeleniumMethod»)
  /-- Whether both teas came from the same variety of tea plant. -/
  «sameVariety» : Option (Bool)
  /-- The difference in EGCG content between enriched and regular tea, as a percentage of the regular tea's content. -/
  «egcgChange» : Option (Rat)
  /-- The difference in ECG content between enriched and regular tea, as a percentage of the regular tea's content. -/
  «ecgChange» : Option (Rat)
  /-- The difference in GCG content between enriched and regular tea, as a percentage of the regular tea's content. -/
  «gcgChange» : Option (Rat)
  /-- How the rats developed high blood pressure. -/
  «hypertensionMethod» : «HypertensionMethod»
  /-- The sex of the rats in the study. -/
  «ratSex» : Option («RatSex»)
  /-- How many days the rats received tea. -/
  «treatmentDuration» : Option (Rat)
  /-- How the rats received the tea. -/
  «teaDelivery» : Option («TeaDelivery»)
  /-- The treatment and measurements for each group of rats. -/
  «studyGroups» : List «StudyGroupsItem»
  /-- Whether the researchers measured markers of inflammation in the rats. -/
  «inflammationMeasured» : Bool
  /-- Whether the researchers measured markers of oxidative stress in the rats. -/
  «oxidativeStressMeasured» : Bool
  /-- How the researchers looked for proteins that tea compounds might act on. -/
  «targetSearch» : «TargetSearch»
  /-- Where the computer model placed EGCG on the eNOS enzyme relative to the site that binds a molecule called BH4. -/
  «modeledBindingSite» : Option («ModeledBindingSite»)
  /-- How many nanoseconds of molecular motion the researchers simulated for EGCG and eNOS together. -/
  «simulationDuration» : Option (Rat)
  /-- Whether EGCG left its starting binding pocket on eNOS during the simulation. -/
  «egcgLeftPocket» : Option (Bool)
  deriving DecidableEq, Repr

/-- the groups of a given treatment arm. -/
def groupsOf (a : Answer) (t : StudyGroupsTreatment) : List StudyGroupsItem :=
  a.studyGroups.filter (fun g => g.treatment == t)

/-- a list of groups contains at least one usable end-of-treatment systolic reading. -/
def hasBp (gs : List StudyGroupsItem) : Bool :=
  gs.any (fun g => stated g.systolicPressure (fun p => within (90 : Rat) (260 : Rat) p))

/-- a list of groups contains at least one in-vivo mechanistic readout (eNOS or NO). -/
def hasMech (gs : List StudyGroupsItem) : Bool :=
  gs.any (fun g =>
    (stated g.enosActivity (fun e => decide (e > (0 : Rat)))) ||
    (stated g.nitricOxide (fun n => decide (n > (0 : Rat)))))

/-- a catechin difference, if stated, is inside the physically possible range. -/
def catechinOk (o : Option Rat) : Bool :=
  ifStated o (fun x => within (-99 : Rat) (1500 : Rat) x)

/-- none of the three catechin differences is given. -/
def chemUnknown (a : Answer) : Bool :=
  (missing a.egcgChange) && (missing a.ecgChange) && (missing a.gcgChange)

/-- SPOILER: no selenium-enriched black tea arm, so the product asked about was never given to rats. -/
def noEnrichedArm (a : Answer) : Bool :=
  (groupsOf a .seleniumEnrichedBlackTea).length == 0

/-- SPOILER: no regular black tea arm, so the head-to-head comparison the question is about is absent. -/
def noRegularArm (a : Answer) : Bool :=
  (groupsOf a .regularBlackTea).length == 0

/-- SPOILER: blood pressure, the outcome of the question, is not reported for both tea arms. -/
def bpMissing (a : Answer) : Bool :=
  (!(hasBp (groupsOf a .regularBlackTea))) || (!(hasBp (groupsOf a .seleniumEnrichedBlackTea)))

/-- SPOILER: a reported systolic pressure lies outside anything a rat can show. -/
def bpImplausible (a : Answer) : Bool :=
  a.studyGroups.any (fun g =>
    !(ifStated g.systolicPressure (fun p => within (90 : Rat) (260 : Rat) p)))

/-- SPOILER: a group of one or two rats (or an impossible crowd) makes the between-group difference uninterpretable. -/
def groupSizeBroken (a : Answer) : Bool :=
  a.studyGroups.any (fun g =>
    !(ifStated g.ratCount (fun n => within (3 : Rat) (60 : Rat) n)))

/-- SPOILER: a dosing period far too short to produce or detect a chronic pressure change (or absurdly long). -/
def durationBroken (a : Answer) : Bool :=
  !(ifStated a.treatmentDuration (fun d => within (7 : Rat) (400 : Rat) d))

/-- SPOILER: every reported pressure is in the normotensive range, so no rat was hypertensive and the comparison is void. -/
def noHypertensiveGroup (a : Answer) : Bool :=
  (a.studyGroups.any (fun g => stated g.systolicPressure (fun _ => true))) &&
  (a.studyGroups.all (fun g => ifStated g.systolicPressure (fun p => decide (p < (135 : Rat)))))

/-- SPOILER: a catechin difference that cannot be real (a whole class absent, or a multi-thousand-percent jump). -/
def catechinAbsurd (a : Answer) : Bool :=
  (!(catechinOk a.egcgChange)) || (!(catechinOk a.ecgChange)) || (!(catechinOk a.gcgChange))

/-- SPOILER: no catechin data at all, together with an unknown enrichment route, a spiked product or a
    different cultivar: nothing says what the tested material actually was. -/
def materialUnidentified (a : Answer) : Bool :=
  (chemUnknown a) &&
  ((missing a.seleniumMethod) ||
   (a.sameVariety == some false) ||
   (a.seleniumMethod == some .additionDuringTeaProcessing))

/-- SPOILER: selenium merely spiked in during processing and the two teas are different cultivars as well,
    so the compared material is not identifiable. -/
def spikedAndConfounded (a : Answer) : Bool :=
  (a.seleniumMethod == some .additionDuringTeaProcessing) && (a.sameVariety == some false)

/-- SPOILER: the promised computational half (target search, docking pose, simulation) is entirely absent. -/
def computationAbsent (a : Answer) : Bool :=
  (a.targetSearch == .noSearch) && (missing a.modeledBindingSite) && (missing a.simulationDuration)

/-- SPOILER: a serum readout reported as a negative or impossible value is not a measurement. -/
def mechImplausible (a : Answer) : Bool :=
  a.studyGroups.any (fun g =>
    (!(ifStated g.enosActivity (fun e => within (0 : Rat) (10000 : Rat) e))) ||
    (!(ifStated g.nitricOxide (fun n => within (0 : Rat) (500 : Rat) n))))

/-- SPOILER: every mechanistic readout in the study is exactly zero, which is not a real measurement. -/
def mechAllZero (a : Answer) : Bool :=
  (a.studyGroups.any (fun g =>
    (stated g.enosActivity (fun _ => true)) || (stated g.nitricOxide (fun _ => true)))) &&
  (a.studyGroups.all (fun g =>
    (ifStated g.enosActivity (fun e => e == (0 : Rat))) &&
    (ifStated g.nitricOxide (fun n => n == (0 : Rat)))))

/-- missing facts that say what the tea was, how it was made and how much was given. -/
def missingCount (a : Answer) : Nat :=
  howMany [
    missing a.seleniumMethod,
    missing a.egcgChange,
    (missing a.ecgChange) && (missing a.gcgChange),
    missing a.treatmentDuration,
    missing a.teaDelivery,
    a.studyGroups.all (fun g => missing g.ratCount)
  ]

/-- weaknesses that are forgiven alone but add up. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- the in-vivo "why" was never measured in the two tea arms: the mechanism rests on docking alone
    ((!(hasMech (groupsOf a .regularBlackTea))) ||
      (!(hasMech (groupsOf a .seleniumEnrichedBlackTea))), 2),
    -- a simulation far too short to say whether EGCG stays in the pocket
    (stated a.simulationDuration (fun s => decide (s < (1 : Rat))), 2),
    -- the two teas come from different cultivars: the chemical contrast is confounded with variety
    (a.sameVariety == some false, 1),
    -- no untreated hypertensive baseline
    ((groupsOf a .noTreatment).length == 0, 1),
    -- thin groups
    (a.studyGroups.any (fun g => stated g.ratCount (fun n => decide (n < (6 : Rat)))), 1),
    -- a dosing period at the short edge for a blood-pressure endpoint
    (stated a.treatmentDuration (fun d => decide (d < (14 : Rat))), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(noEnrichedArm a)) &&
  (!(noRegularArm a)) &&
  (!(bpMissing a)) &&
  (!(bpImplausible a)) &&
  (!(groupSizeBroken a)) &&
  (!(durationBroken a)) &&
  (!(noHypertensiveGroup a)) &&
  (!(catechinAbsurd a)) &&
  (!(materialUnidentified a)) &&
  (!(spikedAndConfounded a)) &&
  (!(computationAbsent a)) &&
  (!(mechImplausible a)) &&
  (!(mechAllZero a)) &&
  (decide (missingCount a < 4)) &&
  (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «seleniumMethod» := some («SeleniumMethod».«leafSpray»), «sameVariety» := some (false), «egcgChange» := some ((431 / 5 : Rat)), «ecgChange» := some ((587 / 10 : Rat)), «gcgChange» := some ((473 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((903 / 5 : Rat)), «enosActivity» := some ((81 / 10 : Rat)), «nitricOxide» := some ((117 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((841 / 5 : Rat)), «enosActivity» := some ((103 / 10 : Rat)), «nitricOxide» := some ((148 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((297 / 2 : Rat)), «enosActivity» := some ((78 / 5 : Rat)), «nitricOxide» := some ((449 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((300 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((31 / 5 : Rat)), «ecgChange» := none, «gcgChange» := some ((97 / 2 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((56 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((923 / 5 : Rat)), «enosActivity» := some ((58 / 5 : Rat)), «nitricOxide» := some ((181 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((797 / 5 : Rat)), «enosActivity» := some ((37 / 2 : Rat)), «nitricOxide» := some ((297 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((1451 / 10 : Rat)), «enosActivity» := some ((243 / 10 : Rat)), «nitricOxide» := some ((199 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«otherTreatment», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((1389 / 10 : Rat)), «enosActivity» := some ((131 / 5 : Rat)), «nitricOxide» := some ((429 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := false, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«otherMethod», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((20 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((-64 / 5 : Rat)), «ecgChange» := some ((-32 / 5 : Rat)), «gcgChange» := some ((39 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((35 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((1801 / 10 : Rat)), «enosActivity» := some ((119 / 10 : Rat)), «nitricOxide» := some ((94 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((757 / 5 : Rat)), «enosActivity» := some ((103 / 5 : Rat)), «nitricOxide» := some ((331 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((771 / 5 : Rat)), «enosActivity» := some ((197 / 10 : Rat)), «nitricOxide» := some ((159 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((1723 / 10 : Rat)), «enosActivity» := some ((27 / 2 : Rat)), «nitricOxide» := some ((22 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«elsewhereOnTheEnzyme»), «simulationDuration» := some ((60 : Rat)), «egcgLeftPocket» := some (true) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«leafSpray»), «sameVariety» := some (true), «egcgChange» := some ((547 / 10 : Rat)), «ecgChange» := some ((363 / 10 : Rat)), «gcgChange» := some ((119 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«both»), «treatmentDuration» := some ((49 : Rat)), «teaDelivery» := some («TeaDelivery».«mixedIntoFood»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((898 / 5 : Rat)), «enosActivity» := some ((17 / 2 : Rat)), «nitricOxide» := some ((126 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((819 / 5 : Rat)), «enosActivity» := some ((58 / 5 : Rat)), «nitricOxide» := some ((341 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((1507 / 10 : Rat)), «enosActivity» := some ((153 / 10 : Rat)), «nitricOxide» := some ((224 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((866 / 5 : Rat)), «enosActivity» := some ((97 / 10 : Rat)), «nitricOxide» := some ((143 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((18 : Rat)), «systolicPressure» := some ((283 / 2 : Rat)), «enosActivity» := some ((81 / 5 : Rat)), «nitricOxide» := some ((238 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«noBindingSiteFound»), «simulationDuration» := none, «egcgLeftPocket» := none } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((206 / 5 : Rat)), «ecgChange» := some ((158 / 5 : Rat)), «gcgChange» := none, «hypertensionMethod» := «HypertensionMethod».«otherDiet», «ratSex» := some («RatSex».«female»), «treatmentDuration» := some ((63 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((6 : Rat)), «systolicPressure» := some ((842 / 5 : Rat)), «enosActivity» := some ((71 / 5 : Rat)), «nitricOxide» := some ((223 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((6 : Rat)), «systolicPressure» := some ((749 / 5 : Rat)), «enosActivity» := some ((211 / 10 : Rat)), «nitricOxide» := some ((34 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((6 : Rat)), «systolicPressure» := some ((687 / 5 : Rat)), «enosActivity» := some ((27 : Rat)), «nitricOxide» := some ((89 / 2 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((6 : Rat)), «systolicPressure» := some ((801 / 5 : Rat)), «enosActivity» := some ((82 / 5 : Rat)), «nitricOxide» := some ((261 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((6 : Rat)), «systolicPressure» := some ((648 / 5 : Rat)), «enosActivity» := some ((151 / 5 : Rat)), «nitricOxide» := some ((493 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := false, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((200 : Rat)), «egcgLeftPocket» := some (true) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((213 / 10 : Rat)), «ecgChange» := some ((157 / 10 : Rat)), «gcgChange» := some ((46 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«both»), «treatmentDuration» := some ((56 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((20 : Rat)), «systolicPressure» := some ((963 / 5 : Rat)), «enosActivity» := some ((39 / 5 : Rat)), «nitricOxide» := some ((221 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((20 : Rat)), «systolicPressure» := some ((1789 / 10 : Rat)), «enosActivity» := some ((103 / 10 : Rat)), «nitricOxide» := some ((59 / 2 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((20 : Rat)), «systolicPressure» := some ((812 / 5 : Rat)), «enosActivity» := some ((73 / 5 : Rat)), «nitricOxide» := some ((407 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((20 : Rat)), «systolicPressure» := some ((921 / 5 : Rat)), «enosActivity» := some ((47 / 5 : Rat)), «nitricOxide» := some ((134 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((250 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((37 / 5 : Rat)), «ecgChange» := some ((51 / 10 : Rat)), «gcgChange» := some ((-9 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«both»), «treatmentDuration» := some ((84 : Rat)), «teaDelivery» := some («TeaDelivery».«mixedIntoFood»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((15 : Rat)), «systolicPressure» := some ((188 : Rat)), «enosActivity» := some ((54 / 5 : Rat)), «nitricOxide» := some ((169 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((15 : Rat)), «systolicPressure» := some ((782 / 5 : Rat)), «enosActivity» := some ((193 / 10 : Rat)), «nitricOxide» := some ((154 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((15 : Rat)), «systolicPressure» := some ((746 / 5 : Rat)), «enosActivity» := some ((221 / 10 : Rat)), «nitricOxide» := some ((357 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((15 : Rat)), «systolicPressure» := some ((674 / 5 : Rat)), «enosActivity» := some ((138 / 5 : Rat)), «nitricOxide» := some ((227 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((150 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((55 / 2 : Rat)), «ecgChange» := some ((156 / 5 : Rat)), «gcgChange» := some ((161 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((21 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((24 : Rat)), «systolicPressure» := some ((876 / 5 : Rat)), «enosActivity» := some ((101 / 10 : Rat)), «nitricOxide» := some ((289 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((24 : Rat)), «systolicPressure» := some ((798 / 5 : Rat)), «enosActivity» := some ((74 / 5 : Rat)), «nitricOxide» := some ((413 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := false, «oxidativeStressMeasured» := false, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((1000 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((179 / 10 : Rat)), «ecgChange» := some ((25 / 2 : Rat)), «gcgChange» := some ((83 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«surgery», «ratSex» := some («RatSex».«female»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((889 / 5 : Rat)), «enosActivity» := none, «nitricOxide» := some ((237 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((826 / 5 : Rat)), «enosActivity» := none, «nitricOxide» := some ((309 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((768 / 5 : Rat)), «enosActivity» := none, «nitricOxide» := some ((192 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«elsewhereOnTheEnzyme»), «simulationDuration» := some ((120 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«leafSpray»), «sameVariety» := some (true), «egcgChange» := some ((28 : Rat)), «ecgChange» := some ((123 / 10 : Rat)), «gcgChange» := none, «hypertensionMethod» := «HypertensionMethod».«surgery», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((49 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((349 / 2 : Rat)), «enosActivity» := some ((129 / 10 : Rat)), «nitricOxide» := some ((102 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((1581 / 10 : Rat)), «enosActivity» := some ((35 / 2 : Rat)), «nitricOxide» := some ((138 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((1449 / 10 : Rat)), «enosActivity» := some ((114 / 5 : Rat)), «nitricOxide» := some ((369 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((8 : Rat)), «systolicPressure» := some ((666 / 5 : Rat)), «enosActivity» := some ((53 / 2 : Rat)), «nitricOxide» := some ((219 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := false, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«noBindingSiteFound»), «simulationDuration» := none, «egcgLeftPocket» := none } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := none, «ecgChange» := none, «gcgChange» := none, «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((884 / 5 : Rat)), «enosActivity» := some ((63 / 5 : Rat)), «nitricOxide» := some ((201 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((766 / 5 : Rat)), «enosActivity» := some ((39 / 2 : Rat)), «nitricOxide» := some ((31 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((283 / 2 : Rat)), «enosActivity» := some ((249 / 10 : Rat)), «nitricOxide» := some ((203 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((659 / 5 : Rat)), «enosActivity» := some ((57 / 2 : Rat)), «nitricOxide» := some ((469 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((100 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«leafSpray»), «sameVariety» := some (true), «egcgChange» := some ((221 / 10 : Rat)), «ecgChange» := some ((143 / 10 : Rat)), «gcgChange» := some ((67 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((49 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((185 : Rat)), «enosActivity» := some ((56 / 5 : Rat)), «nitricOxide» := some ((89 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((778 / 5 : Rat)), «enosActivity» := some ((97 / 5 : Rat)), «nitricOxide» := some ((311 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((1663 / 10 : Rat)), «enosActivity» := some ((151 / 10 : Rat)), «nitricOxide» := some ((121 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((1337 / 10 : Rat)), «enosActivity» := some ((279 / 10 : Rat)), «nitricOxide» := some ((459 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((100 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((147 / 5 : Rat)), «ecgChange» := some ((88 / 5 : Rat)), «gcgChange» := some ((64 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«both»), «treatmentDuration» := some ((56 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((956 / 5 : Rat)), «enosActivity» := some ((37 / 5 : Rat)), «nitricOxide» := some ((43 / 2 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((1763 / 10 : Rat)), «enosActivity» := some ((53 / 5 : Rat)), «nitricOxide» := some ((307 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((1621 / 10 : Rat)), «enosActivity» := some ((71 / 5 : Rat)), «nitricOxide» := some ((409 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«noSearch», «modeledBindingSite» := none, «simulationDuration» := none, «egcgLeftPocket» := none } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«leafSpray»), «sameVariety» := some (true), «egcgChange» := some ((369 / 10 : Rat)), «ecgChange» := some ((227 / 10 : Rat)), «gcgChange» := some ((89 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«drugTreatment», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((353 / 2 : Rat)), «enosActivity» := some ((32 / 5 : Rat)), «nitricOxide» := some ((197 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((809 / 5 : Rat)), «enosActivity» := some ((46 / 5 : Rat)), «nitricOxide» := some ((55 / 2 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((1 : Rat)), «systolicPressure» := some ((145 : Rat)), «enosActivity» := some ((131 / 10 : Rat)), «nitricOxide» := some ((389 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((847 / 5 : Rat)), «enosActivity» := some ((39 / 5 : Rat)), «nitricOxide» := some ((231 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((16 : Rat)), «systolicPressure» := some ((698 / 5 : Rat)), «enosActivity» := some ((29 / 2 : Rat)), «nitricOxide» := some ((427 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((500 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((127 / 5 : Rat)), «ecgChange» := some ((169 / 10 : Rat)), «gcgChange» := some ((137 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«both»), «treatmentDuration» := some ((35 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((1831 / 10 : Rat)), «enosActivity» := some ((79 / 10 : Rat)), «nitricOxide» := some ((113 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((842 / 5 : Rat)), «enosActivity» := some ((52 / 5 : Rat)), «nitricOxide» := some ((151 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((12 : Rat)), «systolicPressure» := some ((774 / 5 : Rat)), «enosActivity» := some ((139 / 10 : Rat)), «nitricOxide» := some ((401 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«laboratoryBindingTests», «modeledBindingSite» := none, «simulationDuration» := none, «egcgLeftPocket» := none } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((67 / 2 : Rat)), «ecgChange» := some ((108 / 5 : Rat)), «gcgChange» := some ((71 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«inheritedTrait», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((28 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((1 : Rat)), «systolicPressure» := some ((189 : Rat)), «enosActivity» := some ((79 / 10 : Rat)), «nitricOxide» := some ((114 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((1 : Rat)), «systolicPressure» := some ((174 : Rat)), «enosActivity» := some ((107 / 10 : Rat)), «nitricOxide» := some ((156 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((1 : Rat)), «systolicPressure» := some ((157 : Rat)), «enosActivity» := some ((143 / 10 : Rat)), «nitricOxide» := some ((208 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((200 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((128 / 5 : Rat)), «ecgChange» := some ((86 / 5 : Rat)), «gcgChange» := some ((52 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«drugTreatment», «ratSex» := some («RatSex».«female»), «treatmentDuration» := some ((35 : Rat)), «teaDelivery» := some («TeaDelivery».«drinkingWater»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := none, «enosActivity» := some ((13 : Rat)), «nitricOxide» := some ((104 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := none, «enosActivity» := some ((187 / 10 : Rat)), «nitricOxide» := some ((149 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := none, «enosActivity» := some ((49 / 2 : Rat)), «nitricOxide» := some ((201 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((10 : Rat)), «systolicPressure» := none, «enosActivity» := some ((139 / 5 : Rat)), «nitricOxide» := some ((228 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((80 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((301 / 10 : Rat)), «ecgChange» := some ((97 / 5 : Rat)), «gcgChange» := some ((63 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((898 / 5 : Rat)), «enosActivity» := some ((119 / 10 : Rat)), «nitricOxide» := some ((19 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((769 / 5 : Rat)), «enosActivity» := some ((98 / 5 : Rat)), «nitricOxide» := some ((313 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((697 / 5 : Rat)), «enosActivity» := some ((259 / 10 : Rat)), «nitricOxide» := some ((423 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((656 / 5 : Rat)), «enosActivity» := some ((144 / 5 : Rat)), «nitricOxide» := some ((237 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«noSearch», «modeledBindingSite» := none, «simulationDuration» := none, «egcgLeftPocket» := none } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«nutrientSolution»), «sameVariety» := some (true), «egcgChange» := some ((381 / 10 : Rat)), «ecgChange» := some ((249 / 10 : Rat)), «gcgChange» := some ((153 / 10 : Rat)), «hypertensionMethod» := «HypertensionMethod».«drugTreatment», «ratSex» := some («RatSex».«female»), «treatmentDuration» := some ((28 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((14 : Rat)), «systolicPressure» := none, «enosActivity» := some ((61 / 10 : Rat)), «nitricOxide» := some ((96 / 5 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«regularBlackTea», «ratCount» := some ((14 : Rat)), «systolicPressure» := none, «enosActivity» := some ((87 / 10 : Rat)), «nitricOxide» := some ((263 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((14 : Rat)), «systolicPressure» := none, «enosActivity» := some ((62 / 5 : Rat)), «nitricOxide» := some ((371 / 10 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«proteinDatabasesAndNetworks», «modeledBindingSite» := some («ModeledBindingSite».«nextToTheBh4Site»), «simulationDuration» := some ((100 : Rat)), «egcgLeftPocket» := some (false) } : Answer),
   ({ «seleniumMethod» := some («SeleniumMethod».«soilTreatment»), «sameVariety» := some (true), «egcgChange» := some ((147 / 5 : Rat)), «ecgChange» := some ((79 / 5 : Rat)), «gcgChange» := some ((46 / 5 : Rat)), «hypertensionMethod» := «HypertensionMethod».«highSaltDiet», «ratSex» := some («RatSex».«male»), «treatmentDuration» := some ((42 : Rat)), «teaDelivery» := some («TeaDelivery».«feedingTube»), «studyGroups» := [({ «treatment» := «StudyGroupsTreatment».«noTreatment», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((886 / 5 : Rat)), «enosActivity» := some ((62 / 5 : Rat)), «nitricOxide» := some ((199 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumEnrichedBlackTea», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((1401 / 10 : Rat)), «enosActivity» := some ((129 / 5 : Rat)), «nitricOxide» := some ((42 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«seleniumAlone», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((812 / 5 : Rat)), «enosActivity» := some ((81 / 5 : Rat)), «nitricOxide» := some ((257 / 10 : Rat)) } : «StudyGroupsItem»), ({ «treatment» := «StudyGroupsTreatment».«bloodPressureMedicine», «ratCount» := some ((10 : Rat)), «systolicPressure» := some ((132 : Rat)), «enosActivity» := some ((142 / 5 : Rat)), «nitricOxide» := some ((234 / 5 : Rat)) } : «StudyGroupsItem»)], «inflammationMeasured» := true, «oxidativeStressMeasured» := true, «targetSearch» := «TargetSearch».«bothApproaches», «modeledBindingSite» := some («ModeledBindingSite».«insideTheBh4Site»), «simulationDuration» := some ((100 : Rat)), «egcgLeftPocket» := some (false) } : Answer)]

/-- Why might selenium-enriched black tea lower blood pressure more than regular black tea? -/
def tried : Organum.Spec.Tried :=
  ⟨"Why might selenium-enriched black tea lower blood pressure more than regular black tea?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R06.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R06
