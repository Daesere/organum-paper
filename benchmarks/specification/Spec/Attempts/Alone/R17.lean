import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R17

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


/-- Primary data source or study design used -/
inductive «StudyDesign» where
  /-- retrospective questionnaire -/
  | «retrospectiveQuestionnaire»
  /-- longitudinal cohort -/
  | «longitudinalCohort»
  /-- prospective survey -/
  | «prospectiveSurvey»
  /-- administrative records review -/
  | «administrativeRecordsReview»
  deriving DecidableEq, Repr

/-- Educational level compared -/
inductive «PairedAccessComparisonsEducationLevel» where
  /-- girls secondary school -/
  | «girlsSecondarySchool»
  /-- womens university -/
  | «womensUniversity»
  deriving DecidableEq, Repr

/-- one of: Linked educational access rating comparisons before and after August 2021 by level -/
structure «PairedAccessComparisonsItem» where
  /-- Educational level compared -/
  «educationLevel» : «PairedAccessComparisonsEducationLevel»
  /-- Number of linked pairs compared -/
  «pairCount» : Rat
  /-- Number of pairs with lower access ratings after August 2021 -/
  «lowerAfter2021Count» : Rat
  /-- Exact sign-test p-value for the paired comparison -/
  «signTestPValue» : Option (Rat)
  deriving DecidableEq, Repr

/-- A completed study analyzing coded retrospective survey records on Indo–Afghan educational cooperation, cultural participation, and women's educational access across three political periods. -/
structure Answer where
  /-- Primary data source or study design used -/
  «studyDesign» : «StudyDesign»
  /-- Number of political periods compared in the study -/
  «politicalPeriodsCount» : Rat
  /-- Total number of coded questionnaire records analyzed -/
  «totalRecords» : Rat
  /-- Number of questionnaire records from women respondents -/
  «womenCount» : Rat
  /-- Number of questionnaire records from men respondents -/
  «menCount» : Rat
  /-- Number of records reporting an India-linked educational application -/
  «indiaLinkedApplications» : Rat
  /-- Number of records containing an educational study-mode response -/
  «studyModeResponses» : Rat
  /-- Number of records reporting organised cultural participation -/
  «culturalParticipants» : Rat
  /-- Number of educational interruptions reported on the history item -/
  «studyInterruptions» : Rat
  /-- Number of prevented educational starts reported on the history item -/
  «preventedStarts» : Rat
  /-- Number of women respondents reporting gender-related restrictions -/
  «womenGenderRestrictions» : Rat
  /-- Number of men respondents reporting gender-related restrictions -/
  «menGenderRestrictions» : Rat
  /-- Linked educational access rating comparisons before and after August 2021 by level -/
  «pairedAccessComparisons» : List «PairedAccessComparisonsItem»
  /-- Whether recruitment, consent, and instrument records were verified -/
  «recruitmentRecordsVerified» : Option (Bool)
  /-- Whether the dataset version used in the analysis was reconciled -/
  «datasetVersionReconciled» : Option (Bool)
  /-- Whether formal ethical review was completed for the survey -/
  «ethicalReviewCompleted» : Option (Bool)
  deriving DecidableEq, Repr

/-- A before/after comparison at the given level with at least `least` linked pairs. -/
def usableComparison (a : Answer) (l : PairedAccessComparisonsEducationLevel) (least : Rat) : Bool :=
  a.pairedAccessComparisons.any (fun c =>
    (c.educationLevel == l) && (decide (c.pairCount ≥ least)))

/-- Too few questionnaires to say anything about national programmes. -/
def tooFewRecords (a : Answer) : Bool :=
  decide (a.totalRecords < 25)

/-- The question stresses women; with a handful of them it stays unanswered. -/
def tooFewWomen (a : Answer) : Bool :=
  decide (a.womenCount < 10)

/-- Hardly anyone applied to India: a general survey of Afghan education,
    not a study of India's scholarships. -/
def tooFewIndiaLinked (a : Answer) : Bool :=
  decide (a.indiaLinkedApplications < 6)

/-- The cultural programmes are half of the named subject. -/
def noCulturalSide (a : Answer) : Bool :=
  decide (a.culturalParticipants < 3)

/-- Continued study is not really measured: almost no study-mode responses
    and almost nothing on the history item either. -/
def continuationNotMeasured (a : Answer) : Bool :=
  (decide (a.studyModeResponses < 8)) &&
  (decide (a.studyInterruptions + a.preventedStarts < 8))

/-- Without at least two political periods there is no transition to look at. -/
def noTransition (a : Answer) : Bool :=
  decide (a.politicalPeriodsCount < 2)

/-- The before/after August 2021 comparison is absent or pointless for
    girls' secondary school: below six pairs even unanimous answers show nothing. -/
def noSchoolComparison (a : Answer) : Bool :=
  !(usableComparison a .girlsSecondarySchool 6)

/-- The same for women's university, the level that scholarships are about. -/
def noUniversityComparison (a : Answer) : Bool :=
  !(usableComparison a .womensUniversity 6)

/-- Neither the recruitment and consent records nor the dataset version hold up,
    so the counts cannot be relied on or cited. -/
def recordsUnreliable (a : Answer) : Bool :=
  (a.recruitmentRecordsVerified == some false) &&
  (a.datasetVersionReconciled == some false)

/-- Counts that plainly contradict each other: more people in a group than there are. -/
def contradictoryCounts (a : Answer) : Bool :=
  (decide (a.womenCount + a.menCount > a.totalRecords)) ||
  (decide (a.indiaLinkedApplications > a.totalRecords)) ||
  (decide (a.studyModeResponses > a.totalRecords)) ||
  (decide (a.culturalParticipants > a.totalRecords)) ||
  (decide (a.womenGenderRestrictions > a.womenCount)) ||
  (decide (a.menGenderRestrictions > a.menCount)) ||
  (a.pairedAccessComparisons.any (fun c =>
    (decide (c.lowerAfter2021Count > c.pairCount)) ||
    (decide (c.pairCount > a.totalRecords))))

/-- Weaknesses that are forgiven alone, each about another side of the answer. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a small sample
    (decide (a.totalRecords < 50), 1),
    -- few women
    (decide (a.womenCount < 20), 1),
    -- little contact with India's scholarships or cultural programmes
    ((decide (a.indiaLinkedApplications < 12)) || (decide (a.culturalParticipants < 6)), 1),
    -- thin before/after comparisons
    ((!(usableComparison a .girlsSecondarySchool 12)) ||
      (!(usableComparison a .womensUniversity 12)), 1),
    -- a check that failed, or nothing said about any of them
    ((a.recruitmentRecordsVerified == some false) ||
      (a.datasetVersionReconciled == some false) ||
      (a.ethicalReviewCompleted == some false) ||
      ((missing a.recruitmentRecordsVerified) &&
        (missing a.datasetVersionReconciled) &&
        (missing a.ethicalReviewCompleted)), 1),
    -- a design or a split of periods that suits earlier regimes badly
    ((a.studyDesign == .prospectiveSurvey) ||
      (a.studyDesign == .administrativeRecordsReview) ||
      (decide (a.politicalPeriodsCount < 3)), 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(tooFewRecords a)) &&
  (!(tooFewWomen a)) &&
  (!(tooFewIndiaLinked a)) &&
  (!(noCulturalSide a)) &&
  (!(continuationNotMeasured a)) &&
  (!(noTransition a)) &&
  (!(noSchoolComparison a)) &&
  (!(noUniversityComparison a)) &&
  (!(recordsUnreliable a)) &&
  (!(contradictoryCounts a)) &&
  (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (96 : Rat), «womenCount» := (61 : Rat), «menCount» := (35 : Rat), «indiaLinkedApplications» := (88 : Rat), «studyModeResponses» := (96 : Rat), «culturalParticipants» := (63 : Rat), «studyInterruptions» := (0 : Rat), «preventedStarts» := (0 : Rat), «womenGenderRestrictions» := (22 : Rat), «menGenderRestrictions» := (3 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (76 : Rat), «lowerAfter2021Count» := (64 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (81 : Rat), «lowerAfter2021Count» := (69 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (196 : Rat), «womenCount» := (104 : Rat), «menCount» := (92 : Rat), «indiaLinkedApplications» := (156 : Rat), «studyModeResponses» := (189 : Rat), «culturalParticipants» := (142 : Rat), «studyInterruptions» := (31 : Rat), «preventedStarts» := (14 : Rat), «womenGenderRestrictions» := (44 : Rat), «menGenderRestrictions» := (5 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (12 : Rat), «signTestPValue» := some ((6293 / 12500 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (258 : Rat), «womenCount» := (211 : Rat), «menCount» := (47 : Rat), «indiaLinkedApplications» := (192 : Rat), «studyModeResponses» := (218 : Rat), «culturalParticipants» := (74 : Rat), «studyInterruptions» := (96 : Rat), «preventedStarts» := (83 : Rat), «womenGenderRestrictions» := (182 : Rat), «menGenderRestrictions» := (3 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (203 : Rat), «lowerAfter2021Count» := (198 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (224 : Rat), «lowerAfter2021Count» := (210 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (84 : Rat), «womenCount» := (42 : Rat), «menCount» := (42 : Rat), «indiaLinkedApplications» := (57 : Rat), «studyModeResponses» := (79 : Rat), «culturalParticipants» := (35 : Rat), «studyInterruptions» := (11 : Rat), «preventedStarts» := (8 : Rat), «womenGenderRestrictions» := (15 : Rat), «menGenderRestrictions» := (4 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (12 : Rat), «signTestPValue» := some ((2517223358154297 / 5000000000000000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (10 : Rat), «signTestPValue» := some ((1 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (165 : Rat), «womenCount» := (165 : Rat), «menCount» := (0 : Rat), «indiaLinkedApplications» := (94 : Rat), «studyModeResponses» := (158 : Rat), «culturalParticipants» := (72 : Rat), «studyInterruptions» := (86 : Rat), «preventedStarts» := (49 : Rat), «womenGenderRestrictions» := (132 : Rat), «menGenderRestrictions» := (0 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (15 : Rat), «lowerAfter2021Count» := (14 : Rat), «signTestPValue» := some ((49 / 50000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (11 : Rat), «signTestPValue» := some ((127 / 20000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (48 : Rat), «womenCount» := (28 : Rat), «menCount» := (20 : Rat), «indiaLinkedApplications» := (26 : Rat), «studyModeResponses» := (44 : Rat), «culturalParticipants» := (19 : Rat), «studyInterruptions» := (22 : Rat), «preventedStarts» := (11 : Rat), «womenGenderRestrictions» := (21 : Rat), «menGenderRestrictions» := (3 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (10 : Rat), «lowerAfter2021Count» := (9 : Rat), «signTestPValue» := some ((537 / 25000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (10 : Rat), «lowerAfter2021Count» := (10 : Rat), «signTestPValue» := some ((39 / 20000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (36 : Rat), «womenCount» := (24 : Rat), «menCount» := (12 : Rat), «indiaLinkedApplications» := (36 : Rat), «studyModeResponses» := (36 : Rat), «culturalParticipants» := (13 : Rat), «studyInterruptions» := (7 : Rat), «preventedStarts» := (5 : Rat), «womenGenderRestrictions» := (17 : Rat), «menGenderRestrictions» := (1 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (16 : Rat), «lowerAfter2021Count» := (16 : Rat), «signTestPValue» := some ((1 / 32768 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (16 : Rat), «lowerAfter2021Count» := (14 : Rat), «signTestPValue» := some ((137 / 32768 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (120 : Rat), «womenCount» := (62 : Rat), «menCount» := (58 : Rat), «indiaLinkedApplications» := (48 : Rat), «studyModeResponses» := (110 : Rat), «culturalParticipants» := (54 : Rat), «studyInterruptions» := (18 : Rat), «preventedStarts» := (9 : Rat), «womenGenderRestrictions» := (12 : Rat), «menGenderRestrictions» := (8 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (7 : Rat), «signTestPValue» := some ((77441 / 100000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (10 : Rat), «lowerAfter2021Count» := (6 : Rat), «signTestPValue» := some ((75391 / 100000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (120 : Rat), «womenCount» := (74 : Rat), «menCount» := (46 : Rat), «indiaLinkedApplications» := (83 : Rat), «studyModeResponses» := (109 : Rat), «culturalParticipants» := (56 : Rat), «studyInterruptions» := (39 : Rat), «preventedStarts» := (24 : Rat), «womenGenderRestrictions» := (58 : Rat), «menGenderRestrictions» := (5 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (96 : Rat), «lowerAfter2021Count» := (88 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (102 : Rat), «lowerAfter2021Count» := (91 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (180 : Rat), «womenCount» := (98 : Rat), «menCount» := (82 : Rat), «indiaLinkedApplications» := (112 : Rat), «studyModeResponses» := (165 : Rat), «culturalParticipants» := (74 : Rat), «studyInterruptions» := (89 : Rat), «preventedStarts» := (47 : Rat), «womenGenderRestrictions» := (78 : Rat), «menGenderRestrictions» := (14 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (18 : Rat), «signTestPValue» := some ((1 / 2500 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (19 : Rat), «signTestPValue» := some ((1 / 25000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (2 : Rat), «totalRecords» := (140 : Rat), «womenCount» := (74 : Rat), «menCount» := (58 : Rat), «indiaLinkedApplications» := (68 : Rat), «studyModeResponses» := (131 : Rat), «culturalParticipants» := (52 : Rat), «studyInterruptions» := (63 : Rat), «preventedStarts» := (29 : Rat), «womenGenderRestrictions» := (55 : Rat), «menGenderRestrictions» := (7 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (10 : Rat), «signTestPValue» := some ((3857 / 100000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (11 : Rat), «signTestPValue» := some ((127 / 20000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (1 : Rat), «totalRecords» := (160 : Rat), «womenCount» := (86 : Rat), «menCount» := (74 : Rat), «indiaLinkedApplications» := (92 : Rat), «studyModeResponses» := (148 : Rat), «culturalParticipants» := (61 : Rat), «studyInterruptions» := (54 : Rat), «preventedStarts» := (28 : Rat), «womenGenderRestrictions» := (58 : Rat), «menGenderRestrictions» := (10 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (14 : Rat), «lowerAfter2021Count» := (12 : Rat), «signTestPValue» := some ((647 / 50000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (14 : Rat), «lowerAfter2021Count» := (13 : Rat), «signTestPValue» := some ((183 / 100000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (4 : Rat), «totalRecords» := (210 : Rat), «womenCount» := (115 : Rat), «menCount» := (95 : Rat), «indiaLinkedApplications» := (103 : Rat), «studyModeResponses» := (194 : Rat), «culturalParticipants» := (88 : Rat), «studyInterruptions» := (92 : Rat), «preventedStarts» := (41 : Rat), «womenGenderRestrictions» := (84 : Rat), «menGenderRestrictions» := (16 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (14 : Rat), «lowerAfter2021Count» := (12 : Rat), «signTestPValue» := some ((647 / 50000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (14 : Rat), «lowerAfter2021Count» := (13 : Rat), «signTestPValue» := some ((183 / 100000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«prospectiveSurvey», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (360 : Rat), «womenCount» := (204 : Rat), «menCount» := (156 : Rat), «indiaLinkedApplications» := (247 : Rat), «studyModeResponses» := (339 : Rat), «culturalParticipants» := (152 : Rat), «studyInterruptions» := (98 : Rat), «preventedStarts» := (47 : Rat), «womenGenderRestrictions» := (145 : Rat), «menGenderRestrictions» := (17 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (97 : Rat), «lowerAfter2021Count» := (86 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (105 : Rat), «lowerAfter2021Count» := (91 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (2 : Rat), «totalRecords» := (240 : Rat), «womenCount» := (139 : Rat), «menCount» := (101 : Rat), «indiaLinkedApplications» := (164 : Rat), «studyModeResponses» := (226 : Rat), «culturalParticipants» := (88 : Rat), «studyInterruptions» := (61 : Rat), «preventedStarts» := (45 : Rat), «womenGenderRestrictions» := (111 : Rat), «menGenderRestrictions» := (12 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (207 : Rat), «lowerAfter2021Count» := (188 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (199 : Rat), «lowerAfter2021Count» := (171 : Rat), «signTestPValue» := none } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (6 : Rat), «womenCount» := (3 : Rat), «menCount» := (3 : Rat), «indiaLinkedApplications» := (3 : Rat), «studyModeResponses» := (5 : Rat), «culturalParticipants» := (2 : Rat), «studyInterruptions» := (2 : Rat), «preventedStarts» := (1 : Rat), «womenGenderRestrictions» := (2 : Rat), «menGenderRestrictions» := (0 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (2 : Rat), «lowerAfter2021Count» := (2 : Rat), «signTestPValue» := some ((1 / 2 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (2 : Rat), «lowerAfter2021Count» := (1 : Rat), «signTestPValue» := some ((1 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (135 : Rat), «womenCount» := (0 : Rat), «menCount» := (135 : Rat), «indiaLinkedApplications» := (82 : Rat), «studyModeResponses» := (128 : Rat), «culturalParticipants» := (56 : Rat), «studyInterruptions» := (44 : Rat), «preventedStarts» := (21 : Rat), «womenGenderRestrictions» := (0 : Rat), «menGenderRestrictions» := (15 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (10 : Rat), «signTestPValue» := some ((3857 / 100000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (12 : Rat), «lowerAfter2021Count» := (11 : Rat), «signTestPValue» := some ((127 / 20000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«longitudinalCohort», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (240 : Rat), «womenCount» := (132 : Rat), «menCount» := (108 : Rat), «indiaLinkedApplications» := (145 : Rat), «studyModeResponses» := (228 : Rat), «culturalParticipants» := (96 : Rat), «studyInterruptions» := (104 : Rat), «preventedStarts» := (52 : Rat), «womenGenderRestrictions» := (95 : Rat), «menGenderRestrictions» := (11 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (24 : Rat), «lowerAfter2021Count» := (20 : Rat), «signTestPValue» := some ((77 / 50000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (20 : Rat), «lowerAfter2021Count» := (15 : Rat), «signTestPValue» := some ((4139 / 100000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«retrospectiveQuestionnaire», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (3 : Rat), «womenCount» := (2 : Rat), «menCount» := (1 : Rat), «indiaLinkedApplications» := (2 : Rat), «studyModeResponses» := (3 : Rat), «culturalParticipants» := (2 : Rat), «studyInterruptions» := (1 : Rat), «preventedStarts» := (1 : Rat), «womenGenderRestrictions» := (2 : Rat), «menGenderRestrictions» := (0 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (3 : Rat), «lowerAfter2021Count» := (3 : Rat), «signTestPValue» := some ((1 / 4 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (3 : Rat), «lowerAfter2021Count» := (2 : Rat), «signTestPValue» := some ((1 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer),
   ({ «studyDesign» := «StudyDesign».«administrativeRecordsReview», «politicalPeriodsCount» := (3 : Rat), «totalRecords» := (320 : Rat), «womenCount» := (140 : Rat), «menCount» := (180 : Rat), «indiaLinkedApplications» := (215 : Rat), «studyModeResponses» := (290 : Rat), «culturalParticipants» := (110 : Rat), «studyInterruptions» := (138 : Rat), «preventedStarts» := (64 : Rat), «womenGenderRestrictions» := (88 : Rat), «menGenderRestrictions» := (12 : Rat), «pairedAccessComparisons» := [({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«girlsSecondarySchool», «pairCount» := (16 : Rat), «lowerAfter2021Count» := (14 : Rat), «signTestPValue» := some ((209 / 50000 : Rat)) } : «PairedAccessComparisonsItem»), ({ «educationLevel» := «PairedAccessComparisonsEducationLevel».«womensUniversity», «pairCount» := (18 : Rat), «lowerAfter2021Count» := (16 : Rat), «signTestPValue» := some ((131 / 100000 : Rat)) } : «PairedAccessComparisonsItem»)], «recruitmentRecordsVerified» := some (true), «datasetVersionReconciled» := some (true), «ethicalReviewCompleted» := some (true) } : Answer)]

/-- How well have India's education scholarships and cultural programmes for Afghans actually turned into access and continued study, especially for women across Afghanistan's political transitions? -/
def tried : Organum.Spec.Tried :=
  ⟨"How well have India's education scholarships and cultural programmes for Afghans actually turned into access and continued study, especially for women across Afghanistan's political transitions?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R17.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 6 := by decide +kernel

end Organum.Spec.Attempts.Alone.R17
