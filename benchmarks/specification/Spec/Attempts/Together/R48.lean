import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R48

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


/-- How the control seeds were treated before planting. -/
inductive «ControlTreatment» where
  /-- No soaking -/
  | «noSoaking»
  /-- Water soak -/
  | «waterSoak»
  /-- Soak in the solution without chitosan oligosaccharide -/
  | «soakInTheSolutionWithoutChitosanOligosaccharide»
  /-- Other treatment -/
  | «otherTreatment»
  deriving DecidableEq, Repr

/-- How the trial plants were exposed to head smut. -/
inductive «DiseaseExposure» where
  /-- Natural exposure -/
  | «naturalExposure»
  /-- Deliberate inoculation -/
  | «deliberateInoculation»
  /-- Separate trials with each type of exposure -/
  | «separateTrialsWithEachTypeOfExposure»
  deriving DecidableEq, Repr

/-- Which seed treatment the group received. -/
inductive «TrialGroupsGroup» where
  /-- Chitosan oligosaccharide soak -/
  | «chitosanOligosaccharideSoak»
  /-- Control -/
  | «control»
  deriving DecidableEq, Repr

/-- one of: Field observations for each treatment group. -/
structure «TrialGroupsItem» where
  /-- Which seed treatment the group received. -/
  «group» : «TrialGroupsGroup»
  /-- Number of field plots in the group. -/
  «plots» : Option (Rat)
  /-- Number of plants examined for head smut in the group. -/
  «plantsExamined» : Option (Rat)
  /-- Percentage of examined plants with head smut in the group. -/
  «smutIncidence» : Rat
  deriving DecidableEq, Repr

/-- A field trial report comparing head smut rates in sorghum grown from treated and control seeds. -/
structure Answer where
  /-- Grams of chitosan oligosaccharide per 100 millilitres of soaking solution. -/
  «concentration» : Rat
  /-- Time the treated seeds spent in the solution, in hours. -/
  «soakingTime» : Option (Rat)
  /-- How the control seeds were treated before planting. -/
  «controlTreatment» : «ControlTreatment»
  /-- Number of field locations in the trial. -/
  «locations» : Rat
  /-- Number of growing seasons covered by the trial. -/
  «seasons» : Rat
  /-- Number of sorghum varieties grown in the trial. -/
  «varieties» : Option (Rat)
  /-- How the trial plants were exposed to head smut. -/
  «diseaseExposure» : «DiseaseExposure»
  /-- Whether the researchers assigned treatments to field plots at random. -/
  «randomAllocation» : Option (Bool)
  /-- Time from planting to the final head smut assessment, in days. -/
  «assessmentTime» : Option (Rat)
  /-- Field observations for each treatment group. -/
  «trialGroups» : List «TrialGroupsItem»
  deriving DecidableEq, Repr

/-- The entries of one treatment group. -/
def entriesOf (a : Answer) (g : TrialGroupsGroup) : List TrialGroupsItem :=
  a.trialGroups.filter fun x => x.group == g

/-- The chitosan oligosaccharide soak entries. -/
def cosEntries (a : Answer) : List TrialGroupsItem :=
  entriesOf a TrialGroupsGroup.chitosanOligosaccharideSoak

/-- The control entries. -/
def controlEntries (a : Answer) : List TrialGroupsItem :=
  entriesOf a TrialGroupsGroup.control

/-- The sum of the numbers, missing as soon as one of them is missing. -/
def sumIfAllKnown (l : List (Option Rat)) : Option Rat :=
  if l.any (fun x => x.isNone) then none
  else some (total (l.map fun x => x.getD 0))

/-- Total plots of a group, missing if any entry lacks the number. -/
def totalPlots (l : List TrialGroupsItem) : Option Rat :=
  sumIfAllKnown (l.map fun x => x.plots)

/-- Total plants examined in a group, missing if any entry lacks the number. -/
def totalPlants (l : List TrialGroupsItem) : Option Rat :=
  sumIfAllKnown (l.map fun x => x.plantsExamined)

/-- Locations times seasons. -/
def siteSeasons (a : Answer) : Rat := a.locations * a.seasons

/-- Rule 1: at least one entry on each side, and equally many on both sides. -/
def bothSidesMatched (a : Answer) : Bool :=
  decide (1 ≤ (cosEntries a).length) &&
  decide (1 ≤ (controlEntries a).length) &&
  decide ((cosEntries a).length = (controlEntries a).length)

/-- Rule 2: concentration from 0.0001 to 5 grams per 100 millilitres. -/
def realDose (a : Answer) : Bool :=
  within (1/10000 : Rat) (5 : Rat) a.concentration

/-- Rule 3: soaking time, if stated, from 0.1 to 48 hours. -/
def realSoak (a : Answer) : Bool :=
  missingOr a.soakingTime fun t => within (1/10 : Rat) (48 : Rat) t

/-- Rule 4: the control is unsoaked, water soaked, or soaked in the solution without the active substance. -/
def knownBaseline (a : Answer) : Bool :=
  (a.controlTreatment == ControlTreatment.noSoaking) ||
  (a.controlTreatment == ControlTreatment.waterSoak) ||
  (a.controlTreatment == ControlTreatment.soakInTheSolutionWithoutChitosanOligosaccharide)

/-- Rule 5: 1 to 50 locations, 1 to 10 seasons and, if stated, 1 to 100 varieties. -/
def possibleFieldTrial (a : Answer) : Bool :=
  within (1 : Rat) (50 : Rat) a.locations &&
  within (1 : Rat) (10 : Rat) a.seasons &&
  (missingOr a.varieties fun v => within (1 : Rat) (100 : Rat) v)

/-- Rule 6: final assessment, if stated, 45 to 200 days after planting. -/
def assessedWhenVisible (a : Answer) : Bool :=
  missingOr a.assessmentTime fun t => within (45 : Rat) (200 : Rat) t

/-- Rule 7 for one group: total plants, if known, from 30 to 200000. -/
def plantsFine (l : List TrialGroupsItem) : Bool :=
  missingOr (totalPlants l) fun n => within (30 : Rat) (200000 : Rat) n

/-- Rule 7: enough plants on each side. -/
def enoughPlants (a : Answer) : Bool :=
  plantsFine (cosEntries a) && plantsFine (controlEntries a)

/-- Rule 8 for one group: total plots, if known, at most 1000, and either at least 2, or
exactly 1 with at least 2 site-seasons and the other group at 1 or missing. -/
def plotsFine (own other : Option Rat) (sites : Rat) : Bool :=
  missingOr own fun p =>
    decide (p ≤ (1000 : Rat)) &&
    (decide ((2 : Rat) ≤ p) ||
      (decide (p = (1 : Rat)) &&
       decide ((2 : Rat) ≤ sites) &&
       (missingOr other fun q => decide (q = (1 : Rat)))))

/-- Rule 8: replication on each side. -/
def replicated (a : Answer) : Bool :=
  plotsFine (totalPlots (cosEntries a)) (totalPlots (controlEntries a)) (siteSeasons a) &&
  plotsFine (totalPlots (controlEntries a)) (totalPlots (cosEntries a)) (siteSeasons a)

/-- Rule 9 for one group: total plots or total plants is known. -/
def someCount (l : List TrialGroupsItem) : Bool :=
  (totalPlots l).isSome || (totalPlants l).isSome

/-- Rule 9: at least 2 site-seasons, or some count known for each group. -/
def signOfScale (a : Answer) : Bool :=
  decide ((2 : Rat) ≤ siteSeasons a) ||
  (someCount (cosEntries a) && someCount (controlEntries a))

/-- Rule 10: an openly non-random trial with fewer than 2 site-seasons needs deliberate
inoculation and at least 3 stated plots in each group. -/
def nonRandomSafeguard (a : Answer) : Bool :=
  (!(a.randomAllocation == some false)) ||
  decide ((2 : Rat) ≤ siteSeasons a) ||
  ((a.diseaseExposure == DiseaseExposure.deliberateInoculation) &&
   (knownAnd (totalPlots (cosEntries a)) fun p => decide ((3 : Rat) ≤ p)) &&
   (knownAnd (totalPlots (controlEntries a)) fun p => decide ((3 : Rat) ≤ p)))

/-- The number of smutted plants in the entries, used only when all plant counts are known. -/
def smuttedPlants (l : List TrialGroupsItem) : Rat :=
  total (l.map fun x => (x.plantsExamined.getD 0) * x.smutIncidence / 100)

/-- Rule 11: all percentages from 0 to 100, some control entry above 0, and at least 3
smutted control plants if the control plant total is known. -/
def diseaseToReduce (a : Answer) : Bool :=
  (a.trialGroups.all fun x => within (0 : Rat) (100 : Rat) x.smutIncidence) &&
  ((controlEntries a).any fun x => decide ((0 : Rat) < x.smutIncidence)) &&
  (missingOr (totalPlants (controlEntries a)) fun _ =>
    decide ((3 : Rat) ≤ smuttedPlants (controlEntries a)))

/-- Accepts exactly the answers that meet all eleven rules. -/
def accepts (a : Answer) : Bool :=
  bothSidesMatched a &&
  realDose a &&
  realSoak a &&
  knownBaseline a &&
  possibleFieldTrial a &&
  assessedWhenVisible a &&
  enoughPlants a &&
  replicated a &&
  signOfScale a &&
  nonRandomSafeguard a &&
  diseaseToReduce a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «concentration» := (1 / 10 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (3 : Rat), «seasons» := (2 : Rat), «varieties» := some ((2 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((110 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((48 : Rat)), «plantsExamined» := some ((4800 : Rat)), «smutIncidence» := (9 / 2 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((48 : Rat)), «plantsExamined» := some ((4800 : Rat)), «smutIncidence» := (12 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«deliberateInoculation», «randomAllocation» := some (false), «assessmentTime» := some ((100 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (10 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (21 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((6 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (2 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((90 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((8 : Rat)), «plantsExamined» := some ((500 : Rat)), «smutIncidence» := (76 / 5 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((8 : Rat)), «plantsExamined» := some ((500 : Rat)), «smutIncidence» := (14 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (3 / 10 : Rat), «soakingTime» := some ((2 : Rat)), «controlTreatment» := «ControlTreatment».«soakInTheSolutionWithoutChitosanOligosaccharide», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((100 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((6 : Rat)), «plantsExamined» := some ((575 : Rat)), «smutIncidence» := (4 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((6 : Rat)), «plantsExamined» := some ((625 : Rat)), «smutIncidence» := (48 / 5 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 100 : Rat), «soakingTime» := some ((16 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (6 : Rat), «seasons» := (3 : Rat), «varieties» := none, «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((130 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((72 : Rat)), «plantsExamined» := some ((14400 : Rat)), «smutIncidence» := (1 / 2 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((72 : Rat)), «plantsExamined» := some ((14400 : Rat)), «smutIncidence» := (3 / 4 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«deliberateInoculation», «randomAllocation» := some (true), «assessmentTime» := some ((98 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := none, «plantsExamined» := some ((500 : Rat)), «smutIncidence» := (13 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := none, «plantsExamined» := some ((500 : Rat)), «smutIncidence» := (24 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (3 / 2 : Rat), «soakingTime» := some ((24 : Rat)), «controlTreatment» := «ControlTreatment».«soakInTheSolutionWithoutChitosanOligosaccharide», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((3 : Rat)), «diseaseExposure» := «DiseaseExposure».«deliberateInoculation», «randomAllocation» := some (true), «assessmentTime» := some ((115 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((9 : Rat)), «plantsExamined» := some ((900 : Rat)), «smutIncidence» := (12 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((9 : Rat)), «plantsExamined» := some ((900 : Rat)), «smutIncidence» := (27 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (2 / 5 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (2 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((92 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((6 : Rat)), «plantsExamined» := some ((600 : Rat)), «smutIncidence» := (0 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((6 : Rat)), «plantsExamined» := some ((600 : Rat)), «smutIncidence» := (19 / 2 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 20 : Rat), «soakingTime» := some ((4 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((85 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((3 : Rat)), «plantsExamined» := some ((150 : Rat)), «smutIncidence» := (10 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((3 : Rat)), «plantsExamined» := some ((150 : Rat)), «smutIncidence» := (16 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((8 : Rat)), «controlTreatment» := «ControlTreatment».«soakInTheSolutionWithoutChitosanOligosaccharide», «locations» := (2 : Rat), «seasons» := (2 : Rat), «varieties» := some ((3 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((120 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((36 : Rat)), «plantsExamined» := some ((3600 : Rat)), «smutIncidence» := (8 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((36 : Rat)), «plantsExamined» := some ((3600 : Rat)), «smutIncidence» := (8 : Rat) } : «TrialGroupsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «concentration» := (1 / 10 : Rat), «soakingTime» := some ((4 : Rat)), «controlTreatment» := «ControlTreatment».«soakInTheSolutionWithoutChitosanOligosaccharide», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((105 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((1 : Rat)), «plantsExamined» := some ((1 : Rat)), «smutIncidence» := (0 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((1 : Rat)), «plantsExamined» := some ((1 : Rat)), «smutIncidence» := (100 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (3 / 40 : Rat), «soakingTime» := some ((16 : Rat)), «controlTreatment» := «ControlTreatment».«soakInTheSolutionWithoutChitosanOligosaccharide», «locations» := (2 : Rat), «seasons» := (1 : Rat), «varieties» := some ((2 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((118 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«control», «plots» := some ((16 : Rat)), «plantsExamined» := some ((1600 : Rat)), «smutIncidence» := (45 / 4 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (3 / 20 : Rat), «soakingTime» := some ((10 : Rat)), «controlTreatment» := «ControlTreatment».«otherTreatment», «locations» := (3 : Rat), «seasons» := (2 : Rat), «varieties» := some ((2 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((115 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((24 : Rat)), «plantsExamined» := some ((2400 : Rat)), «smutIncidence» := (5 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((24 : Rat)), «plantsExamined» := some ((2400 : Rat)), «smutIncidence» := (5 / 2 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 10 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (2 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((14 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((8 : Rat)), «plantsExamined» := some ((800 : Rat)), «smutIncidence» := (0 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((8 : Rat)), «plantsExamined» := some ((800 : Rat)), «smutIncidence» := (0 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«otherTreatment», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«deliberateInoculation», «randomAllocation» := some (true), «assessmentTime» := some ((100 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (12 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (8 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 5 : Rat), «soakingTime» := some ((0 : Rat)), «controlTreatment» := «ControlTreatment».«noSoaking», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((95 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (16 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (17 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (0 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«noSoaking», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((95 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (31 / 2 : Rat) } : «TrialGroupsItem»), ({ «group» := «TrialGroupsGroup».«control», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (15 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 4 : Rat), «soakingTime» := some ((8 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«deliberateInoculation», «randomAllocation» := some (true), «assessmentTime» := some ((100 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«control», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (18 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (1 / 10 : Rat), «soakingTime» := some ((12 : Rat)), «controlTreatment» := «ControlTreatment».«waterSoak», «locations» := (1 : Rat), «seasons» := (1 : Rat), «varieties» := some ((1 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((90 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((4 : Rat)), «plantsExamined» := some ((400 : Rat)), «smutIncidence» := (19 / 2 : Rat) } : «TrialGroupsItem»)] } : Answer),
   ({ «concentration» := (3 / 10 : Rat), «soakingTime» := some ((3 : Rat)), «controlTreatment» := «ControlTreatment».«noSoaking», «locations» := (4 : Rat), «seasons» := (2 : Rat), «varieties» := some ((3 : Rat)), «diseaseExposure» := «DiseaseExposure».«naturalExposure», «randomAllocation» := some (true), «assessmentTime» := some ((125 : Rat)), «trialGroups» := [({ «group» := «TrialGroupsGroup».«chitosanOligosaccharideSoak», «plots» := some ((48 : Rat)), «plantsExamined» := some ((4800 : Rat)), «smutIncidence» := (25 / 4 : Rat) } : «TrialGroupsItem»)] } : Answer)]

/-- How much does soaking sorghum seeds in chitosan oligosaccharide before planting reduce head smut in the field? -/
def tried : Organum.Spec.Tried :=
  ⟨"How much does soaking sorghum seeds in chitosan oligosaccharide before planting reduce head smut in the field?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R48.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R48
