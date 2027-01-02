import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R06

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

/-- the arm received regular black tea. -/
def isRegularArm (g : StudyGroupsItem) : Bool :=
  g.treatment == StudyGroupsTreatment.regularBlackTea

/-- the arm received selenium-enriched black tea. -/
def isEnrichedArm (g : StudyGroupsItem) : Bool :=
  g.treatment == StudyGroupsTreatment.seleniumEnrichedBlackTea

/-- the arm received one of the two teas. -/
def isTeaArm (g : StudyGroupsItem) : Bool :=
  isRegularArm g || isEnrichedArm g

/-- Rule 1: expects at least one regular tea arm and at least one enriched tea arm. -/
def bothTeasGiven (a : Answer) : Bool :=
  (a.studyGroups.any fun g => isRegularArm g) &&
  (a.studyGroups.any fun g => isEnrichedArm g)

/-- Rule 2: expects systolic pressure reported for at least one arm of each tea. -/
def pressureOnBothTeas (a : Answer) : Bool :=
  (a.studyGroups.any fun g => isRegularArm g && g.systolicPressure.isSome) &&
  (a.studyGroups.any fun g => isEnrichedArm g && g.systolicPressure.isSome)

/-- Rule 3: expects at least one reported systolic pressure of 140 mmHg or more. -/
def someHighPressure (a : Answer) : Bool :=
  a.studyGroups.any fun g =>
    knownAnd g.systolicPressure (fun (x : Rat) => decide ((140 : Rat) ≤ x))

/-- Rule 4: expects every reported systolic pressure to be between 85 and 240 mmHg. -/
def pressuresReadable (a : Answer) : Bool :=
  a.studyGroups.all fun g =>
    missingOr g.systolicPressure (fun (x : Rat) => within 85 240 x)

/-- Rule 5 (a): eNOS activity or nitric oxide is reported for at least one tea arm. -/
def pathwayReadoutOnTea (a : Answer) : Bool :=
  a.studyGroups.any fun g =>
    isTeaArm g && (g.enosActivity.isSome || g.nitricOxide.isSome)

/-- Rule 5 (c): a modelled binding site is present and is not "no binding site found". -/
def bindingSiteModelled (a : Answer) : Bool :=
  knownAnd a.modeledBindingSite
    (fun (s : ModeledBindingSite) => !(s == ModeledBindingSite.noBindingSiteFound))

/-- Rule 5: expects at least one measured or modelled step of a mechanism. -/
def hasMechanism (a : Answer) : Bool :=
  pathwayReadoutOnTea a || a.oxidativeStressMeasured || bindingSiteModelled a

/-- Rule 6, eNOS: expects it reported for both teas or for neither. -/
def enosOnBothOrNeither (a : Answer) : Bool :=
  (a.studyGroups.any fun g => isRegularArm g && g.enosActivity.isSome) ==
  (a.studyGroups.any fun g => isEnrichedArm g && g.enosActivity.isSome)

/-- Rule 6, nitric oxide: expects it reported for both teas or for neither. -/
def nitricOxideOnBothOrNeither (a : Answer) : Bool :=
  (a.studyGroups.any fun g => isRegularArm g && g.nitricOxide.isSome) ==
  (a.studyGroups.any fun g => isEnrichedArm g && g.nitricOxide.isSome)

/-- Rule 7: expects the same plant variety, or nothing said about it. -/
def varietyNotDifferent (a : Answer) : Bool :=
  missingOr a.sameVariety (fun (b : Bool) => b)

/-- Rule 8: expects an ingested route, or nothing said about it. -/
def teaWasIngested (a : Answer) : Bool :=
  missingOr a.teaDelivery (fun (d : TeaDelivery) =>
    d == TeaDelivery.drinkingWater ||
    d == TeaDelivery.feedingTube ||
    d == TeaDelivery.mixedIntoFood)

/-- Rule 9: expects every reported rat count to be a whole number from 3 to 80. -/
def ratCountsPlausible (a : Answer) : Bool :=
  a.studyGroups.all fun g =>
    missingOr g.ratCount (fun (n : Rat) => within 3 80 n && decide (n.den = 1))

/-- Rule 10: expects every reported eNOS activity to be between 0.2 and 500 U/mL. -/
def enosReadable (a : Answer) : Bool :=
  a.studyGroups.all fun g =>
    missingOr g.enosActivity (fun (x : Rat) => within (1/5 : Rat) 500 x)

/-- Rule 10: expects every reported nitric oxide level to be between 1 and 400 µmol/L. -/
def nitricOxideReadable (a : Answer) : Bool :=
  a.studyGroups.all fun g =>
    missingOr g.nitricOxide (fun (x : Rat) => within 1 400 x)

/-- Rule 11: expects a treatment duration of 4 to 300 days, or missing. -/
def treatmentDurationPlausible (a : Answer) : Bool :=
  missingOr a.treatmentDuration (fun (x : Rat) => within 4 300 x)

/-- a catechin change is missing, or greater than -100 and at most 300 percent. -/
def catechinChangeOk (c : Option Rat) : Bool :=
  missingOr c (fun (x : Rat) => decide ((-100 : Rat) < x) && decide (x ≤ (300 : Rat)))

/-- Rule 11: expects each of the three catechin changes to be possible, or missing. -/
def catechinChangesPlausible (a : Answer) : Bool :=
  catechinChangeOk a.egcgChange &&
  catechinChangeOk a.ecgChange &&
  catechinChangeOk a.gcgChange

/-- Rule 11: expects a simulation of 1 to 20000 nanoseconds, or missing. -/
def simulationDurationPlausible (a : Answer) : Bool :=
  missingOr a.simulationDuration (fun (x : Rat) => within 1 20000 x)

/-- accepts exactly the answers that meet all eleven rules. -/
def accepts (a : Answer) : Bool :=
  bothTeasGiven a &&
  pressureOnBothTeas a &&
  someHighPressure a &&
  pressuresReadable a &&
  hasMechanism a &&
  enosOnBothOrNeither a &&
  nitricOxideOnBothOrNeither a &&
  varietyNotDifferent a &&
  teaWasIngested a &&
  ratCountsPlausible a &&
  enosReadable a &&
  nitricOxideReadable a &&
  treatmentDurationPlausible a &&
  catechinChangesPlausible a &&
  simulationDurationPlausible a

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
  ⟨"Why might selenium-enriched black tea lower blood pressure more than regular black tea?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R06.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Together.R06
