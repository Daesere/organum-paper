import Organum.Core
import Organum.W2100622689

namespace Organum

/-- how this file came in. -/
def W4390395739_intake : Intake :=
  { source := "sha256:9d45aaeaadcefefa9f4e582817a61b1cf6c6295ede96883350978b55c0415053", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9702ba8aab39+organum@v0.2.0+74bd20978b0c", submitter := "organum-reader" }

/-- the share of a surveyed group reported to have a problem. Unlike `ScenarioOutcome`, which
    gives the outcome of a management action, this is about a problem people report, named by
    the label the source prints. -/
structure ReportedProblemShare where
  /-- the problem, as the source labels it -/
  problem : String
  /-- the share reported to have it, in percent -/
  percent : Rat

/-- what a problem met in education is a problem of. It sorts problems by what they concern and
    says nothing about how common they are; for that see `ReportedProblemShare`. -/
inductive EducationProblemAspect where
  /-- too little interaction or communication between those who teach and those who learn -/
  | teacherLearnerInteraction
  /-- the way teaching is carried out by those who teach -/
  | teachingMethod
  /-- the learner's personal situation, not the learning process itself -/
  | learnerCircumstance
  deriving DecidableEq

/-- what a source says in its text about a problem it lists by a label. Unlike
    `ReportedProblemShare`, it holds the source's explanation of the problem, not its frequency. -/
structure EducationProblemAccount where
  /-- the problem, by the label the source lists it under -/
  problem : String
  /-- what the source says the problem is a problem of -/
  aspect : EducationProblemAspect
  /-- the source's own words -/
  wording : String

/-- according to the accounts given, the problem with this label concerns one of the aspects. -/
abbrev ProblemConcerns (accounts : List EducationProblemAccount) (problem : String)
    (aspects : List EducationProblemAspect) : Prop :=
  ∃ x ∈ accounts, x.problem = problem ∧ x.aspect ∈ aspects

/-- the aspects are the main barriers among the problems listed: each of them is the aspect of
    some problem that people report; there are other problems listed besides; every problem
    of these aspects is reported by a larger share than every other problem listed; and the
    problems of these aspects together outweigh all the other problems listed together. "Main" is
    thus relative to the list, and needs no threshold on the shares. -/
abbrev AreMainBarriers (shares : List ReportedProblemShare)
    (accounts : List EducationProblemAccount) (aspects : List EducationProblemAspect) : Prop :=
  (∀ a ∈ aspects, ∃ s ∈ shares, 0 < s.percent ∧ ProblemConcerns accounts s.problem [a]) ∧
  (∃ t ∈ shares, ¬ ProblemConcerns accounts t.problem aspects) ∧
  (∀ s ∈ shares, ∀ t ∈ shares,
    ProblemConcerns accounts s.problem aspects →
    ¬ ProblemConcerns accounts t.problem aspects →
    t.percent < s.percent) ∧
  ((shares.filter (fun t => decide (¬ ProblemConcerns accounts t.problem aspects))).foldl
      (fun acc t => acc + t.percent) (0 : Rat) <
    (shares.filter (fun s => decide (ProblemConcerns accounts s.problem aspects))).foldl
      (fun acc s => acc + s.percent) (0 : Rat))

/-- whom the records of this file are about. -/
private def assamStudents : String :=
  "students of higher education in Assam, India, pursuing graduation and post-graduation courses, \
   who responded to the authors' survey on e-learning"

/-- what the survey results hold for. -/
private def assamConditions : String :=
  "e-learning in place of regular classes during the COVID-19 lockdown period; institutions \
   grouped by the authors as central university, state university, private university, government \
   college and private college; premier institutions such as IITs, AIIMS and other highly rated \
   institutes not included"

/-- how the survey data were generated and selected. -/
private def assamData : String :=
  "self-reported answers to a structured questionnaire distributed through electronic means; \
   snowball sampling; 160 correctly filled-out questionnaires analysed"

/-- Table 2: the share of respondents for each problem encountered in the e-learning process. -/
def R241de9212b11d593 : Record (ReportedFinding (List ReportedProblemShare)) :=
  { value :=
      { subject := assamStudents
        quantity := "issues/problems encountered by learners in the e-learning process: percentage \
          for each problem listed"
        unit := "percent"
        method := "structured questionnaire seeking information on e-learning experiences; \
          percentages tabulated by the authors"
        conditions := assamConditions
        data := assamData
        origin := .thisPaper "Table 2, section 4.1.5"
        unknowns :=
          ["the base of the percentages is not printed; the text says the table shows the problems \
            encountered by the respondents",
           "how the question was put, whether the problems were offered as a fixed list, and \
            whether a respondent could name several (the percentages add up to more than 100)",
           "the sampling error of the percentages",
           "when the survey was carried out"]
        value :=
          [ ⟨"Lack of interaction with teacher", 61⟩,
            ⟨"Issues with learning Process", 45⟩,
            ⟨"High cost of data", 36⟩,
            ⟨"Network problem", 30⟩,
            ⟨"Electricity issues", 15⟩ ] }
    intake := W4390395739_intake }

/-- section 4.1.5: what the paper says each problem of its Table 2 is about. -/
def R7182cfc6746a74c8 : Record (ReportedFinding (List EducationProblemAccount)) :=
  { value :=
      { subject := assamStudents
        quantity := "what each of the problems encountered in the e-learning process is a problem of"
        unit := "none (description)"
        method := "the authors' description, in the text, of the problems listed in their Table 2; \
          for the learning process they add that it is as reported by the respondents"
        conditions := assamConditions
        data := assamData
        origin := .thisPaper "section 4.1.5, text below Table 2"
        unknowns :=
          ["the text does not repeat the labels of Table 2 word for word; each description is \
            placed under the label it matches",
           "how the respondents' reports on the learning process were collected and summarised"]
        value :=
          [ { problem := "Lack of interaction with teacher"
              aspect := .teacherLearnerInteraction
              wording := "the main issue is the communication gap between teachers and students" },
            { problem := "Issues with learning Process"
              aspect := .teachingMethod
              wording := "Another problem is the learning process adopted by the teachers, where \
                more emphasis is placed on the completion of the syllabus than concept clearance, \
                as reported by the respondents" },
            { problem := "High cost of data"
              aspect := .learnerCircumstance
              wording := "Certain personal issues that are not related to the learning process are \
                encountered by students, like [...] the high cost of data" },
            { problem := "Network problem"
              aspect := .learnerCircumstance
              wording := "Certain personal issues that are not related to the learning process are \
                encountered by students, like poor network connections" },
            { problem := "Electricity issues"
              aspect := .learnerCircumstance
              wording := "Certain personal issues that are not related to the learning process are \
                encountered by students, like [...] electricity issues" } ] }
    intake := W4390395739_intake }

/-- "The main barriers, as per our study, are the paucity of interactivity between the parties and
    drawbacks in the method adopted for teaching."

    Among the problems the study lists, those concerning teacher-learner interaction and the
    teaching method are the main ones: both are reported, each is reported by a larger share
    than every other problem listed, and the two together outweigh all the other problems
    together. The theorem is about the problems listed in the study and the shares it reports,
    as the claim's "as per our study" says. -/
theorem W4390395739_claim :
    AreMainBarriers R241de9212b11d593.value.value R7182cfc6746a74c8.value.value
      [.teacherLearnerInteraction, .teachingMethod] := by
  decide +kernel

end Organum
