import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R01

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


/-- The type of review conducted. -/
inductive «ReviewType» where
  /-- Narrative review -/
  | «narrativeReview»
  /-- Systematic review -/
  | «systematicReview»
  /-- Scoping review -/
  | «scopingReview»
  /-- Rapid review -/
  | «rapidReview»
  deriving DecidableEq, Repr

/-- How the time to antibiotics in the emergency department compared between patients with and without documented prehospital suspicion of sepsis. -/
inductive «AntibioticTiming» where
  /-- Shorter with suspicion -/
  | «shorterWithSuspicion»
  /-- Longer with suspicion -/
  | «longerWithSuspicion»
  /-- Same in both groups -/
  | «sameInBothGroups»
  deriving DecidableEq, Repr

/-- The event from which elapsed time was measured. -/
inductive «TimingComparisonsClockStart» where
  /-- Symptom onset -/
  | «symptomOnset»
  /-- First professional contact -/
  | «firstProfessionalContact»
  /-- Hospital presentation -/
  | «hospitalPresentation»
  /-- Hospital admission -/
  | «hospitalAdmission»
  /-- Diagnosis -/
  | «diagnosis»
  /-- Surgical consultation -/
  | «surgicalConsultation»
  deriving DecidableEq, Repr

/-- The event that ended the measured interval. -/
inductive «TimingComparisonsMilestone» where
  /-- Diagnosis -/
  | «diagnosis»
  /-- First antibiotic dose -/
  | «firstAntibioticDose»
  /-- Surgical consultation -/
  | «surgicalConsultation»
  /-- First operation -/
  | «firstOperation»
  deriving DecidableEq, Repr

/-- one of: Comparisons of mortality between patients who reached a care milestone earlier and those who reached it later. -/
structure «TimingComparisonsItem» where
  /-- The event from which elapsed time was measured. -/
  «clockStart» : «TimingComparisonsClockStart»
  /-- The event that ended the measured interval. -/
  «milestone» : «TimingComparisonsMilestone»
  /-- The upper time limit for the earlier group, in hours. -/
  «earlyLimit» : Rat
  /-- The lower time limit for the later group, in hours. -/
  «lateLimit» : Rat
  /-- The odds of death in the earlier group divided by the odds of death in the later group, expressed as an odds ratio. -/
  «mortalityOddsRatio» : Option (Rat)
  deriving DecidableEq, Repr

/-- A review of published studies reporting when adults with necrotizing soft tissue infections were diagnosed and treated and how survival varied with those delays. -/
structure Answer where
  /-- The type of review conducted. -/
  «reviewType» : «ReviewType»
  /-- The first publication year covered by the search, in calendar years. -/
  «startYear» : Option (Rat)
  /-- The last publication year covered by the search, in calendar years. -/
  «endYear» : Rat
  /-- The number of literature databases searched. -/
  «databaseCount» : Option (Rat)
  /-- Whether the reviewers searched conference abstracts. -/
  «conferenceAbstracts» : Option (Bool)
  /-- The number of sources included in the review. -/
  «sourceCount» : Rat
  /-- The percentage of patients who died during their hospital stay. -/
  «hospitalMortality» : Option (Rat)
  /-- The percentage of cases in which ambulance crews documented suspected sepsis. -/
  «prehospitalSepsisSuspicion» : Option (Rat)
  /-- How the time to antibiotics in the emergency department compared between patients with and without documented prehospital suspicion of sepsis. -/
  «antibioticTiming» : Option («AntibioticTiming»)
  /-- The percentage of patients with early-stage infection who initially received a different diagnosis. -/
  «initialMisdiagnosis» : Option (Rat)
  /-- The death rate among initially misdiagnosed patients divided by the death rate among correctly diagnosed patients, expressed as a ratio. -/
  «misdiagnosisMortalityRatio» : Option (Rat)
  /-- Comparisons of mortality between patients who reached a care milestone earlier and those who reached it later. -/
  «timingComparisons» : List «TimingComparisonsItem»
  /-- Whether an analysis of diagnostic delay and mortality accounted for the time from diagnosis to surgery. -/
  «operativeDelayAdjustment» : Option (Bool)
  deriving DecidableEq, Repr

/-- The clock starts before the milestone, so that there is an interval to measure. -/
def clockBeforeMilestone (t : TimingComparisonsItem) : Bool :=
  !((t.clockStart == .diagnosis && t.milestone == .diagnosis)
    || (t.clockStart == .surgicalConsultation && t.milestone == .surgicalConsultation))

/-- The early limit can be reached in practice: nobody is operated on within minutes. -/
def earlyLimitRealistic (t : TimingComparisonsItem) : Bool :=
  if t.milestone == .firstOperation then decide (t.earlyLimit ≥ 1)
  else decide (t.earlyLimit ≥ (1/4 : Rat))

/-- The limits are not so loose that "early" means nothing. Symptom onset gets more room. -/
def limitsTightEnough (t : TimingComparisonsItem) : Bool :=
  if t.clockStart == .symptomOnset then
    decide (t.earlyLimit ≤ 120) && decide (t.lateLimit ≤ 168)
  else
    decide (t.earlyLimit < 72) && decide (t.lateLimit ≤ 96)

/-- Early and late groups are distinct, realistic and measured over a real interval. -/
def soundTiming (t : TimingComparisonsItem) : Bool :=
  clockBeforeMilestone t
    && earlyLimitRealistic t
    && limitsTightEnough t
    && decide (t.earlyLimit ≤ t.lateLimit)

/-- A sound comparison that also reports a mortality result, whatever its direction. -/
def usableTiming (t : TimingComparisonsItem) : Bool :=
  soundTiming t && stated t.mortalityOddsRatio (fun r => decide (r > 0))

/-- The clock starts before the infection has been recognised. -/
def startsBeforeRecognition (t : TimingComparisonsItem) : Bool :=
  !(t.clockStart == .diagnosis || t.clockStart == .surgicalConsultation)

def accepts (a : Answer) : Bool :=
  -- No usable early-versus-late comparison with mortality for time to operation:
  -- the key treatment and the named end point is not covered.
  let noSurgeryComparison : Bool :=
    !(a.timingComparisons.any (fun t => t.milestone == .firstOperation && usableTiming t))
  -- Survival is linked only to the last step, after recognition; the effect of
  -- earlier delay on survival is nowhere to be found.
  let onlyLastStep : Bool :=
    !(a.timingComparisons.any (fun t => startsBeforeRecognition t && usableTiming t))
      && missing a.misdiagnosisMortalityRatio
  -- Nothing on the paramedic stage, which the request names.
  let noPrehospital : Bool :=
    missing a.prehospitalSepsisSuspicion
      && missing a.antibioticTiming
      && !(a.timingComparisons.any (fun t =>
            t.clockStart == .firstProfessionalContact && soundTiming t))
  -- Nothing on missed or late recognition, the "spotting" half of the question.
  let noSpotting : Bool :=
    missing a.initialMisdiagnosis
      && missing a.misdiagnosisMortalityRatio
      && !(a.timingComparisons.any (fun t => t.milestone == .diagnosis && soundTiming t))
  -- The search stops too early to be the recent evidence.
  let notRecent : Bool := decide (a.endYear < 2019)
  -- The search ends in the future.
  let impossibleYear : Bool := decide (a.endYear > 2026)
  -- The search period runs backwards.
  let reversedPeriod : Bool :=
    stated a.startYear (fun y => decide (y > a.endYear))
  -- A handful of papers from a single year is a snapshot, not a review.
  let snapshot : Bool :=
    stated a.startYear (fun y => decide (a.endYear - y < 1))
      && decide (a.sourceCount < 15)
  -- Too few sources to cover the whole pathway.
  let tooFewSources : Bool := decide (a.sourceCount < 5)
  -- Far more sources than this rare disease could give a real review.
  let absurdlyManySources : Bool := decide (a.sourceCount > 1500)
  -- No database searched at all.
  let noDatabase : Bool :=
    stated a.databaseCount (fun n => decide (n < 1))
  -- Nobody or everybody died, so survival cannot vary with delay.
  let mortalityAtLimit : Bool :=
    stated a.hospitalMortality (fun m => decide (m ≤ (1/4 : Rat)) || decide (m ≥ 99))
  -- Too many of the main facts are missing to know what was reviewed and found.
  let tooMuchMissing : Bool :=
    decide (howMany [
      missing a.startYear,
      missing a.databaseCount,
      missing a.hospitalMortality,
      missing a.prehospitalSepsisSuspicion,
      missing a.antibioticTiming,
      missing a.initialMisdiagnosis,
      missing a.misdiagnosisMortalityRatio] ≥ 4)
  -- Weaknesses that are forgiven alone.
  let sourceWeight : Nat := if decide (a.sourceCount < 8) then 2 else 1
  let tooManyWeaknesses : Bool :=
    decide (weight [
      -- few sources, graver when very few
      (decide (a.sourceCount < 10), sourceWeight),
      -- a search period that is short or somewhat dated
      ((decide (a.endYear < 2021)
        || stated a.startYear (fun y => decide (a.endYear - y ≤ 2))), 1),
      -- a search that is not described, or thin for a systematic review
      (((missing a.startYear && missing a.databaseCount)
        || (a.reviewType == .systematicReview
            && stated a.databaseCount (fun n => decide (n ≤ 1)))), 1),
      -- only one usable comparison
      (decide ((a.timingComparisons.filter usableTiming).length ≤ 1), 1),
      -- some comparison has groups that overlap or limits that mean nothing
      (a.timingComparisons.any (fun t => !(soundTiming t)), 1)] ≥ 4)
  !(noSurgeryComparison
    || onlyLastStep
    || noPrehospital
    || noSpotting
    || notRecent
    || impossibleYear
    || reversedPeriod
    || snapshot
    || tooFewSources
    || absurdlyManySources
    || noDatabase
    || mortalityAtLimit
    || tooMuchMissing
    || tooManyWeaknesses)

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «reviewType» := «ReviewType».«scopingReview», «startYear» := some ((2012 : Rat)), «endYear» := (2024 : Rat), «databaseCount» := some ((6 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (63 : Rat), «hospitalMortality» := some ((201 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((192 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«sameInBothGroups»), «initialMisdiagnosis» := some ((249 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((36 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((22 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (18 : Rat), «mortalityOddsRatio» := some ((18 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (2 : Rat), «lateLimit» := (4 : Rat), «mortalityOddsRatio» := some ((19 / 20 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«surgicalConsultation», «earlyLimit» := (4 : Rat), «lateLimit» := (8 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((63 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (3 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((29 / 50 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2014 : Rat)), «endYear» := (2024 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (29 : Rat), «hospitalMortality» := some ((263 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((206 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«longerWithSuspicion»), «initialMisdiagnosis» := some ((44 : Rat)), «misdiagnosisMortalityRatio» := some ((21 / 20 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((31 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((59 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((109 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2019 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((3 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (11 : Rat), «hospitalMortality» := some ((147 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((52 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((79 / 2 : Rat)), «misdiagnosisMortalityRatio» := some ((69 / 50 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (1 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((33 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((13 / 25 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«narrativeReview», «startYear» := some ((2005 : Rat)), «endYear» := (2026 : Rat), «databaseCount» := some ((3 : Rat)), «conferenceAbstracts» := none, «sourceCount» := (41 : Rat), «hospitalMortality» := some ((126 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((169 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((627 / 10 : Rat)), «misdiagnosisMortalityRatio» := some ((223 / 100 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (24 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((19 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((27 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((22 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«surgicalConsultation», «earlyLimit» := (1 : Rat), «lateLimit» := (1 : Rat), «mortalityOddsRatio» := some ((79 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«surgicalConsultation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((59 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((12 / 25 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2005 : Rat)), «endYear» := (2024 : Rat), «databaseCount» := some ((7 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (48 : Rat), «hospitalMortality» := some ((189 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((367 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((268 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((24 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (24 : Rat), «lateLimit» := (48 : Rat), «mortalityOddsRatio» := some ((93 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (2 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((21 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«surgicalConsultation», «earlyLimit» := (3 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((89 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((19 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((18 / 25 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2015 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((5 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (41 : Rat), «hospitalMortality» := some ((107 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((34 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((291 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((37 / 20 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((31 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (1 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((71 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((27 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((12 / 25 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«rapidReview», «startYear» := some ((2021 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((2 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (9 : Rat), «hospitalMortality» := some ((189 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((293 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((246 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((37 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((73 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((11 / 20 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := none } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := none, «endYear» := (2025 : Rat), «databaseCount» := some ((6 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (52 : Rat), «hospitalMortality» := some ((102 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((221 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((282 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((43 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((29 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((11 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((21 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (24 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((79 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((37 / 50 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2019 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (15 : Rat), «hospitalMortality» := some ((271 / 10 : Rat)), «prehospitalSepsisSuspicion» := some ((97 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((553 / 10 : Rat)), «misdiagnosisMortalityRatio» := some ((79 / 50 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (72 : Rat), «mortalityOddsRatio» := some ((39 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (1 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((12 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (96 : Rat), «mortalityOddsRatio» := some ((31 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer),
   ({ «reviewType» := «ReviewType».«narrativeReview», «startYear» := some ((2013 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((2 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (22 : Rat), «hospitalMortality» := some ((156 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((112 / 5 : Rat)), «antibioticTiming» := none, «initialMisdiagnosis» := some ((71 : Rat)), «misdiagnosisMortalityRatio» := some ((47 / 20 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (48 : Rat), «mortalityOddsRatio» := some ((11 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (2 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((39 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((57 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «reviewType» := «ReviewType».«narrativeReview», «startYear» := some ((2017 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((2 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (24 : Rat), «hospitalMortality» := some ((263 / 10 : Rat)), «prehospitalSepsisSuspicion» := none, «antibioticTiming» := none, «initialMisdiagnosis» := some ((529 / 10 : Rat)), «misdiagnosisMortalityRatio» := some ((44 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (24 : Rat), «lateLimit» := (48 : Rat), «mortalityOddsRatio» := some ((17 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (48 : Rat), «lateLimit» := (72 : Rat), «mortalityOddsRatio» := some ((57 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«symptomOnset», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (48 : Rat), «lateLimit» := (96 : Rat), «mortalityOddsRatio» := some ((49 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer),
   ({ «reviewType» := «ReviewType».«rapidReview», «startYear» := some ((2022 : Rat)), «endYear» := (2026 : Rat), «databaseCount» := some ((1 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (1 : Rat), «hospitalMortality» := some ((117 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((151 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((254 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((41 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((31 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((79 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((53 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((1985 : Rat)), «endYear» := (2002 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (21 : Rat), «hospitalMortality» := some ((163 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((56 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((319 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((217 / 100 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((14 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((18 / 25 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (24 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((23 / 50 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«rapidReview», «startYear» := some ((2018 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((2 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (1 : Rat), «hospitalMortality» := some ((18 : Rat)), «prehospitalSepsisSuspicion» := some ((35 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((50 : Rat)), «misdiagnosisMortalityRatio» := some ((3 / 2 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((13 / 20 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((11 / 20 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer),
   ({ «reviewType» := «ReviewType».«scopingReview», «startYear» := some ((2014 : Rat)), «endYear» := (2026 : Rat), «databaseCount» := some ((6 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (43 : Rat), «hospitalMortality» := some ((112 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((257 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((274 / 5 : Rat)), «misdiagnosisMortalityRatio» := none, «timingComparisons» := [], «operativeDelayAdjustment» := none } : Answer),
   ({ «reviewType» := «ReviewType».«rapidReview», «startYear» := some ((2020 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((3 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (16 : Rat), «hospitalMortality» := some ((91 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((289 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((97 / 2 : Rat)), «misdiagnosisMortalityRatio» := none, «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2015 : Rat)), «endYear» := (2024 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (27 : Rat), «hospitalMortality» := some ((102 / 5 : Rat)), «prehospitalSepsisSuspicion» := none, «antibioticTiming» := none, «initialMisdiagnosis» := some ((49 : Rat)), «misdiagnosisMortalityRatio» := some ((8 / 5 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((33 / 50 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((53 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«diagnosis», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((49 / 100 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((2015 : Rat)), «endYear» := (2024 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (24 : Rat), «hospitalMortality» := none, «prehospitalSepsisSuspicion» := some ((166 / 5 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((273 / 5 : Rat)), «misdiagnosisMortalityRatio» := none, «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (2 : Rat), «lateLimit» := (4 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := none } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := none } : Answer),
   ({ «reviewType» := «ReviewType».«systematicReview», «startYear» := some ((1995 : Rat)), «endYear» := (2012 : Rat), «databaseCount» := some ((4 : Rat)), «conferenceAbstracts» := some (true), «sourceCount» := (28 : Rat), «hospitalMortality» := some ((127 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((26 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((61 : Rat)), «misdiagnosisMortalityRatio» := some ((48 / 25 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((61 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«firstAntibioticDose», «earlyLimit» := (2 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((73 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalAdmission», «milestone» := «TimingComparisonsMilestone».«firstOperation», «earlyLimit» := (6 : Rat), «lateLimit» := (24 : Rat), «mortalityOddsRatio» := some ((13 / 25 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (true) } : Answer),
   ({ «reviewType» := «ReviewType».«scopingReview», «startYear» := some ((2013 : Rat)), «endYear» := (2025 : Rat), «databaseCount» := some ((5 : Rat)), «conferenceAbstracts» := some (false), «sourceCount» := (29 : Rat), «hospitalMortality» := some ((124 / 5 : Rat)), «prehospitalSepsisSuspicion» := some ((213 / 10 : Rat)), «antibioticTiming» := some («AntibioticTiming».«shorterWithSuspicion»), «initialMisdiagnosis» := some ((298 / 5 : Rat)), «misdiagnosisMortalityRatio» := some ((189 / 100 : Rat)), «timingComparisons» := [({ «clockStart» := «TimingComparisonsClockStart».«firstProfessionalContact», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (3 : Rat), «lateLimit» := (3 : Rat), «mortalityOddsRatio» := some ((71 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (6 : Rat), «lateLimit» := (6 : Rat), «mortalityOddsRatio» := some ((63 / 100 : Rat)) } : «TimingComparisonsItem»), ({ «clockStart» := «TimingComparisonsClockStart».«hospitalPresentation», «milestone» := «TimingComparisonsMilestone».«diagnosis», «earlyLimit» := (12 : Rat), «lateLimit» := (12 : Rat), «mortalityOddsRatio» := some ((27 / 50 : Rat)) } : «TimingComparisonsItem»)], «operativeDelayAdjustment» := some (false) } : Answer)]

/-- Can you review the recent evidence on how delays in spotting and treating necrotizing soft tissue infections affect survival in adults, from first contact with paramedics through surgery? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you review the recent evidence on how delays in spotting and treating necrotizing soft tissue infections affect survival in adults, from first contact with paramedics through surgery?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R01.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R01
