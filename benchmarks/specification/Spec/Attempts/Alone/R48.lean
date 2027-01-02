import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R48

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

/-- The entry is the group soaked in chitosan oligosaccharide. -/
def isTreated (g : TrialGroupsItem) : Bool :=
  g.group == .chitosanOligosaccharideSoak

/-- The entry is the control group. -/
def isControlGroup (g : TrialGroupsItem) : Bool :=
  g.group == .control

/-- Some treated entry and some control entry both pass the test. -/
def somePair (a : Answer) (p : TrialGroupsItem → Bool) : Bool :=
  (a.trialGroups.any (fun g => (isTreated g) && (p g)))
    && (a.trialGroups.any (fun g => (isControlGroup g) && (p g)))

/-- The group really exists and is big enough for a percentage to mean something:
    at least one plot, about 30 plants, no fewer plants than plots, a possible percentage. -/
def usableGroup (g : TrialGroupsItem) : Bool :=
  (ifStated g.plots (fun p => decide (p ≥ 1)))
    && (ifStated g.plantsExamined (fun n => decide (n ≥ 30)))
    && (ifStated g.plantsExamined (fun n => ifStated g.plots (fun p => decide (n ≥ p))))
    && (within 0 100 g.smutIncidence)

/-- The control had real disease: otherwise there was nothing to reduce.
    At least about 1 percent, and at least about three smutted plants. -/
def diseasedControl (g : TrialGroupsItem) : Bool :=
  (decide (g.smutIncidence ≥ 1))
    && (ifStated g.plantsExamined (fun n => decide (n * g.smutIncidence ≥ 300)))

/-- Both groups are at the ceiling, so no difference could show. -/
def bothAtCeiling (t c : TrialGroupsItem) : Bool :=
  (decide (t.smutIncidence ≥ 98)) && (decide (c.smutIncidence ≥ 98))

/-- The core of the request: smut after the soak against smut in a control with real disease. -/
def comparisonPresent (a : Answer) : Bool :=
  a.trialGroups.any (fun t =>
    (isTreated t) && (usableGroup t)
      && (a.trialGroups.any (fun c =>
        (isControlGroup c) && (usableGroup c) && (diseasedControl c)
          && (!(bothAtCeiling t c)))))

/-- The soak holds a real but realistic amount of chitosan oligosaccharide:
    below this it is plain water, above it a costly syrup nobody would use. -/
def realisticDose (a : Answer) : Bool :=
  within (1/2000 : Rat) 5 a.concentration

/-- A real soak: not a quick dip, and not so long that the seeds sprout or rot. -/
def realisticSoak (a : Answer) : Bool :=
  ifStated a.soakingTime (fun h => within (1/12 : Rat) 72 h)

/-- The baseline is untreated or blank-soaked seed, not some other unnamed treatment. -/
def meaningfulControl (a : Answer) : Bool :=
  !(a.controlTreatment == .otherTreatment)

/-- The trial took place in at least one field, one season and with one variety. -/
def realFieldTrial (a : Answer) : Bool :=
  (decide (a.locations ≥ 1))
    && (decide (a.seasons ≥ 1))
    && (ifStated a.varieties (fun v => decide (v ≥ 1)))

/-- Head smut shows only once the heads emerge, and the crop is gone after some months. -/
def assessedAtRightTime (a : Answer) : Bool :=
  ifStated a.assessmentTime (fun d => within 50 220 d)

/-- The number of plots is not known for both groups. -/
def plotsUnknown (a : Answer) : Bool :=
  !(somePair a (fun g => !(missing g.plots)))

/-- The number of plants is not known for both groups. -/
def plantsUnknown (a : Answer) : Bool :=
  !(somePair a (fun g => !(missing g.plantsExamined)))

/-- Too many of the facts that say what was done, and on how much, are missing.
    If plots and plants are both missing, the size is wholly unknown, which counts extra. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.soakingTime,
    missing a.varieties,
    missing a.randomAllocation,
    missing a.assessmentTime,
    plotsUnknown a,
    plantsUnknown a,
    (plotsUnknown a) && (plantsUnknown a)
  ] ≥ 4)

/-- Both groups have at least this many plots, as far as stated. -/
def plotsAtLeast (a : Answer) (k : Rat) : Bool :=
  somePair a (fun g => ifStated g.plots (fun p => decide (p ≥ k)))

/-- Both groups have a comfortable number of plants, and the control about five
    smutted plants or more, as far as stated. -/
def enoughPlants (a : Answer) : Bool :=
  (somePair a (fun g => ifStated g.plantsExamined (fun n => decide (n ≥ 100))))
    && (a.trialGroups.any (fun g =>
      (isControlGroup g)
        && (ifStated g.plantsExamined (fun n => decide (n * g.smutIncidence ≥ 500)))))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- treatments were not allotted at random
    (a.randomAllocation == some false, 1),
    -- hardly any replication, or fewer plots than sites; a single plot is grave
    ((!(plotsAtLeast a 3)) || (!(plotsAtLeast a a.locations)),
      if plotsAtLeast a 2 then 1 else 2),
    -- few plants, or only a handful of smutted ones in the control
    (!(enoughPlants a), 1),
    -- a single site in a single season
    ((decide (a.locations ≤ 1)) && (decide (a.seasons ≤ 1)), 1),
    -- a dose or soaking time at the limit of what is practical
    ((!(within (1/500 : Rat) 3 a.concentration))
      || (!(ifStated a.soakingTime (fun h => within (1/4 : Rat) 48 h))), 1),
    -- assessed rather early or rather late
    (!(ifStated a.assessmentTime (fun d => within 60 180 d)), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (comparisonPresent a)
    && (realisticDose a)
    && (realisticSoak a)
    && (meaningfulControl a)
    && (realFieldTrial a)
    && (assessedAtRightTime a)
    && (!(tooMuchMissing a))
    && (!(tooManyWeaknesses a))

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
  ⟨"How much does soaking sorghum seeds in chitosan oligosaccharide before planting reduce head smut in the field?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R48.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R48
