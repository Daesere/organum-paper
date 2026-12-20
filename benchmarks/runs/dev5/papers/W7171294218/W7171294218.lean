import Organum.Core
import Organum.W4414615355

/-!
# W7171294218

What the paper reports about how learners of Shandong Guzheng gain from listening,
imitation and mentorship, and how the study was done. There is no theorem here:
the paper asserts that students come to an interpretative understanding beyond
technical execution, but reports no observation of students' understanding and
gives no test for it.
-/

namespace Organum

/-- how this file came in. -/
def W7171294218_intake : Intake :=
  { source := "sha256:34f61ef8d313e14360345ce3dc4347455702adbbd329245578170aa9ffd62bf5", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+43932e0ad565", submitter := "organum-reader" }

/-- how strongly a source states that a learning activity leads to a gain.
    Differs from `ReportedSolvability`, which grades whether a class of problems
    can be solved, not what an activity does for learners. -/
inductive LearningGainStrength where
  /-- stated as something the activity does. -/
  | brings
  /-- stated as something the activity can do, allows, or is a way to reach. -/
  | makesPossible
  /-- stated as what would follow from a recommended way of teaching. -/
  | followsFromRecommendation
  deriving Repr, DecidableEq

/-- a statement in a source that a learning activity brings learners some gain.
    It holds what is asserted, not a measurement: unlike `ArmSummary` or
    `ArmOutcomeCount` it has no arm, count or mean, and it keeps as unknown the
    evidence and the comparison when the source gives none. -/
structure LearningGainStatement where
  /-- who is said to gain. -/
  learners : String
  /-- what is being learned. -/
  subjectMatter : String
  /-- the activities said to lead to the gain. -/
  activities : List String
  /-- what the learners are said to gain. -/
  gains : List String
  /-- how strongly the gain is stated. -/
  strength : LearningGainStrength
  /-- the evidence given with the statement; `none` if the source gives none. -/
  obtainedBy : Option String
  /-- what learners without the activity were compared; `none` if not said. -/
  comparedWith : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- how a qualitative study was done: its approach, its sources of data and its
    analysis. Differs from `ArmedExperiment`, which describes treatments allotted
    to experimental units; here there are no treatments. -/
structure QualitativeStudyDesign where
  /-- the research approach. -/
  approach : String
  /-- the sources of data. -/
  dataSources : List String
  /-- how the data were analysed. -/
  analysis : List String
  /-- how many people took part; `none` if the source does not say. -/
  participants : Option Nat
  /-- how participants, courses and works were selected; `none` if not said. -/
  selection : Option String
  /-- how learners' understanding was assessed; `none` if not said. -/
  understandingAssessedBy : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- how the paper's own study was done. The number of participants, their
    selection and any assessment of students' understanding are not given. -/
def R9ab8a0be4294ac0f : Record QualitativeStudyDesign :=
  { value :=
      { approach := "qualitative, based on ethnomusicological theory"
        dataSources :=
          [ "field observations of Guzheng courses and rehearsals at universities and private studios",
            "in-depth interviews with Guzheng instructors, performers and students from Shandong and other provinces",
            "examination of historical scores, instructional texts and cultural literature about Shandong Qinshu and local languages",
            "performance study of traditional Shandong Guzheng compositions and comparison recordings from other schools" ]
        analysis :=
          [ "theme analysis",
            "cross-validation by comparing teaching methods to performance interpretations" ]
        participants := none
        selection := none
        understandingAssessedBy := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's statement that listening to and emulating expert performances is
    a way for students to enhance their artistic sensibilities. -/
def R8d32962712cf4be8 : Record LearningGainStatement :=
  { value :=
      { learners := "Guzheng students"
        subjectMatter := "Guzheng performance"
        activities := ["listening to expert performances", "emulating expert performances"]
        gains := ["enhanced artistic sensibilities"]
        strength := .makesPossible
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's statement of what listening to renowned musicians helps students
    acquire. -/
def R206d4b1449e63b83 : Record LearningGainStatement :=
  { value :=
      { learners := "students"
        subjectMatter := "Shandong Guzheng performance"
        activities :=
          ["listening to performances by renowned musicians, such as Zhao Yuzhai, Gao Zicheng and Han Tinggui"]
        gains := ["tone color", "rhythmic flow", "finger articulation", "emotional nuance"]
        strength := .brings
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's statement of what students can improve by concentrated
    imitation. -/
def R415bad844e047e0c : Record LearningGainStatement :=
  { value :=
      { learners := "students"
        subjectMatter := "Shandong Guzheng performance"
        activities := ["practicing concentrated imitation"]
        gains :=
          [ "improved rhythmic accuracy", "improved dynamic contrast",
            "improved emotional authenticity" ]
        strength := .makesPossible
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's statement of what emulating particular playing features does:
    one gain is technical, the other is understanding of emotional meaning. -/
def R6c09a69be4db18df : Record LearningGainStatement :=
  { value :=
      { learners := "the player, addressed directly by the paper"
        subjectMatter := "Shandong Guzheng performance"
        activities := ["emulating features like Hua Zhi, vibrato, glissando and articulation"]
        gains := ["enhanced technical performance", "help in understanding the emotional meaning"]
        strength := .brings
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's statement of what face-to-face teaching helps learners
    understand, beyond what scores or recordings can fully express. -/
def R1198da15aab7e956 : Record LearningGainStatement :=
  { value :=
      { learners := "learners"
        subjectMatter := "Shandong Guzheng performance"
        activities := ["face-to-face tuition", "guided demonstrations", "real-time feedback"]
        gains :=
          [ "help in understanding the characteristics of tone control, finger strength and rhythmic breathing that scores or recordings cannot fully express" ]
        strength := .brings
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the paper's concluding statement of what cultivating aesthetic awareness
    allows pupils to understand. -/
def R70cdb758aea13580 : Record LearningGainStatement :=
  { value :=
      { learners := "pupils"
        subjectMatter := "Shandong Guzheng"
        activities :=
          ["cultivating aesthetic awareness via listening, imitation and expressive interpretation"]
        gains := ["understanding the creative richness of the classical repertoire"]
        strength := .makesPossible
        obtainedBy := none
        comparedWith := none
        origin := .thisPaper }
    intake := W7171294218_intake }

/-- the statement, for which the paper cites two other works, of what students
    would develop if teaching emphasized listening, imitation and guided
    contemplation. -/
def R7e3d28cbc4c193b5 : Record LearningGainStatement :=
  { value :=
      { learners := "students"
        subjectMatter := "music"
        activities := ["listening", "imitation", "guided contemplation"]
        gains := ["a sophisticated comprehension of musical beauty"]
        strength := .followsFromRecommendation
        obtainedBy := none
        comparedWith := none
        origin := .citedWork "Chen & Seekhunlio, 2024; Liu, 2014" }
    intake := W7171294218_intake }

end Organum
