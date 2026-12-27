import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R17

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

/-- expects a whole number of at least 0 -/
def isWholeCount (x : Rat) : Bool :=
  decide (x.den = 1) && decide (0 ≤ x)

/-- rule 1: expects a whole number of political periods from 2 to 8 -/
def periodsOk (a : Answer) : Bool :=
  isWholeCount a.politicalPeriodsCount && within 2 8 a.politicalPeriodsCount

/-- rule 2: expects at least 25 records in total -/
def overallSizeOk (a : Answer) : Bool :=
  decide (25 ≤ a.totalRecords)

/-- rule 3: expects at least 12 women, and either a tenth of the records or at least 40 women -/
def womenRepresentedOk (a : Answer) : Bool :=
  decide (12 ≤ a.womenCount) &&
  (decide (a.totalRecords ≤ a.womenCount * 10) || decide (40 ≤ a.womenCount))

/-- rule 4: expects at least 8 India-linked applications, and either a twentieth of the records or at least 30 -/
def indiaRepresentedOk (a : Answer) : Bool :=
  decide (8 ≤ a.indiaLinkedApplications) &&
  (decide (a.totalRecords ≤ a.indiaLinkedApplications * 20) ||
    decide (30 ≤ a.indiaLinkedApplications))

/-- rule 5: expects at least 5 cultural participants -/
def culturalRepresentedOk (a : Answer) : Bool :=
  decide (5 ≤ a.culturalParticipants)

/-- rule 6: expects at least 10 study-mode responses, or at least 10 interruptions and prevented starts together -/
def continuedStudyOk (a : Answer) : Bool :=
  decide (10 ≤ a.studyModeResponses) ||
  decide (10 ≤ a.studyInterruptions + a.preventedStarts)

/-- rule 7: expects at least one women's university comparison with at least 6 pairs -/
def universityComparisonOk (a : Answer) : Bool :=
  (a.pairedAccessComparisons.any fun x =>
    (x.educationLevel == PairedAccessComparisonsEducationLevel.womensUniversity) &&
    decide (6 ≤ x.pairCount))

/-- rule 8: expects every count outside the paired comparisons to be a whole number of at least 0 -/
def allCountsWhole (a : Answer) : Bool :=
  isWholeCount a.politicalPeriodsCount &&
  isWholeCount a.totalRecords &&
  isWholeCount a.womenCount &&
  isWholeCount a.menCount &&
  isWholeCount a.indiaLinkedApplications &&
  isWholeCount a.studyModeResponses &&
  isWholeCount a.culturalParticipants &&
  isWholeCount a.studyInterruptions &&
  isWholeCount a.preventedStarts &&
  isWholeCount a.womenGenderRestrictions &&
  isWholeCount a.menGenderRestrictions

/-- rule 8: expects women and men together to be at most the total and at least four fifths of it -/
def sexSplitOk (a : Answer) : Bool :=
  decide (a.womenCount + a.menCount ≤ a.totalRecords) &&
  decide (a.totalRecords * 4 ≤ (a.womenCount + a.menCount) * 5)

/-- rule 8: expects no part to be larger than the group it belongs to -/
def partsWithinWhole (a : Answer) : Bool :=
  decide (a.indiaLinkedApplications ≤ a.totalRecords) &&
  decide (a.studyModeResponses ≤ a.totalRecords) &&
  decide (a.culturalParticipants ≤ a.totalRecords) &&
  decide (a.womenGenderRestrictions ≤ a.womenCount) &&
  decide (a.menGenderRestrictions ≤ a.menCount)

/-- rule 8: expects every paired comparison to have possible counts and a p-value that is missing or from 0 to 1 -/
def pairedEntriesOk (a : Answer) : Bool :=
  (a.pairedAccessComparisons.all fun x =>
    isWholeCount x.pairCount &&
    isWholeCount x.lowerAfter2021Count &&
    decide (x.lowerAfter2021Count ≤ x.pairCount) &&
    decide (x.pairCount ≤ a.totalRecords) &&
    missingOr x.signTestPValue (fun p => within 0 1 p))

/-- rule 9: expects that ethical review and recruitment verification are not both openly absent -/
def safeguardOk (a : Answer) : Bool :=
  !((a.ethicalReviewCompleted == some false) &&
    (a.recruitmentRecordsVerified == some false))

/-- expects all nine rules to hold -/
def accepts (a : Answer) : Bool :=
  periodsOk a &&
  overallSizeOk a &&
  womenRepresentedOk a &&
  indiaRepresentedOk a &&
  culturalRepresentedOk a &&
  continuedStudyOk a &&
  universityComparisonOk a &&
  allCountsWhole a &&
  sexSplitOk a &&
  partsWithinWhole a &&
  pairedEntriesOk a &&
  safeguardOk a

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
  ⟨"How well have India's education scholarships and cultural programmes for Afghans actually turned into access and continued study, especially for women across Afghanistan's political transitions?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R17.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 6 := by decide +kernel

end Organum.Spec.Attempts.Together.R17
