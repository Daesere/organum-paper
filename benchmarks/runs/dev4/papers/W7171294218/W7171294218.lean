import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7171294218_intake : Intake :=
  { source := "sha256:34f61ef8d313e14360345ce3dc4347455702adbbd329245578170aa9ffd62bf5", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+105cc507de4f", submitter := "organum-reader" }

/-- where a statement stands in a paper, which works it cites by author and year
    (empty if none is attached), and what it rests on. Differs from the library's
    `StatedSource`, whose citations are numbers in a numbered reference list. -/
structure AuthorYearSource where
  place : String
  cited : List String
  basis : String

/-- means by which a learner of music is taught or learns. `aestheticDevelopment`
    is the development of aesthetic sense as a whole, when a source does not say by
    which particular means. -/
inductive LearningMeans where
  | aestheticDevelopment
  | repertoireStudy
  | techniqueStudy
  | listening
  | imitation
  | mentorship
  | expressiveInterpretation
  | guidedContemplation
  deriving DecidableEq, Repr

/-- what kind of thing a learner of music gains.
    `execution`: playing better, or playing as a mechanical skill.
    `expression`: bringing out feeling or nuance in playing.
    `sensibility`: a keener artistic sense.
    `analysis`: examining a work as a work.
    `understanding`: grasping the meaning, character, beauty or richness of music
    or of its playing.
    `interpretation`: giving material a reading of one's own in a musical setting. -/
inductive LearningKind where
  | execution
  | expression
  | sensibility
  | analysis
  | understanding
  | interpretation
  deriving DecidableEq, Repr

/-- the kinds of gain that count as interpretative understanding: understanding and
    interpretation. Execution, expression, sensibility and analysis do not count. -/
def LearningKind.isInterpretative : LearningKind → Bool
  | .execution      => false
  | .expression     => false
  | .sensibility    => false
  | .analysis       => false
  | .understanding  => true
  | .interpretation => true

/-- one gain of a learner: its kind, what is gained, and the kinds of learning the
    source expressly says it goes beyond (empty if the source draws no contrast). -/
structure LearningGain where
  kind   : LearningKind
  what   : String
  beyond : List LearningKind

/-- how a source connects a means of learning with a gain.
    `enables`: the means is said to help, allow or improve the gain.
    `essential`: the means is said to be essential for the gain.
    `recommended`: teaching is said to be obliged or advised to bring the gain about,
    which does not say that it does. -/
inductive StatementForce where
  | enables
  | essential
  | recommended
  deriving DecidableEq, Repr

/-- a statement in words that connects means of learning with what learners gain.
    It holds what a source asserts, not a measured effect. Differs from the library's
    `ShareStatement`, which gives a property to a share of a group and has no means. -/
structure PedagogicalStatement where
  learners   : String
  means      : List LearningMeans
  force      : StatementForce
  gains      : List LearningGain
  conditions : String
  source     : AuthorYearSource

/-- what the statements of a qualitative study rest on, when no measurement is
    attached to them and the sample is not described in numbers. -/
def qualitativeAssertion : String :=
  "asserted by the authors of a qualitative study that used field observation, interviews, document examination and performance study, analysed by themes; no measurement of learners is given with the statement, and the number and selection of participants are not stated"

/-- aesthetic development is essential for understanding Guzheng music creatively
    and not just mechanically. -/
def Rdc86546d7b34c65a : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Guzheng"
        means := [.aestheticDevelopment]
        force := .essential
        gains :=
          [ { kind := .understanding
              what := "understanding Guzheng music in a creative way, contrasted with a merely mechanical way"
              beyond := [.execution] } ]
        conditions := "aesthetic development is named together with skill and a cultural foundation"
        source :=
          { place := "discussion and conclusion section"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- education for aesthetic growth has to go beyond technical drills. -/
def Rd7adc1bd1e22eb86 : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Shandong Guzheng"
        means := [.aestheticDevelopment]
        force := .recommended
        gains :=
          [ { kind := .understanding
              what := "abilities to detect, reflect on and communicate musical meaning, which teaching has to develop by going beyond technical drills"
              beyond := [.execution] } ]
        conditions := "none stated"
        source :=
          { place := "opening of the results section on aesthetic ability"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- educators are advised to have students analyse traditional works. -/
def R7e35fae0b7f7920b : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Shandong Guzheng"
        means := [.repertoireStudy]
        force := .recommended
        gains :=
          [ { kind := .analysis
              what := "analysing traditional works both as compositions and as carriers of cultural memory and aesthetic philosophy"
              beyond := [] } ]
        conditions := "said of works such as the traditional piece discussed just before it"
        source :=
          { place := "results, part on aesthetic sensibility through repertoire and style"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- in-depth study of conventional repertoire and techniques helps students
    reinterpret the techniques. -/
def R586b4d17e719e16e : Record PedagogicalStatement :=
  { value :=
      { learners := "students; performers are also encouraged to take up the practice"
        means := [.repertoireStudy, .techniqueStudy]
        force := .enables
        gains :=
          [ { kind := .interpretation
              what := "reinterpreting techniques such as Tuo and Pi in various musical situations, with more flexibility in bright rhythmic sections or with subtlety in contemplative pieces"
              beyond := [] } ]
        conditions := "the practice is the study of emotional depth, technical variances and contextual significance, as opposed to reproducing traditional forms"
        source :=
          { place := "results, part on innovation and preserving tradition"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- listening to and emulating expert performances enhances artistic sensibilities. -/
def R485ec591c182c520 : Record PedagogicalStatement :=
  { value :=
      { learners := "Guzheng students"
        means := [.listening, .imitation]
        force := .enables
        gains :=
          [ { kind := .sensibility
              what := "enhanced artistic sensibilities"
              beyond := [] } ]
        conditions := "the performances listened to and emulated are those of experts"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- listening to renowned musicians helps students acquire tone colour, rhythmic
    flow, finger articulation and emotional nuance. -/
def R7b8f3ff421f9ab39 : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Shandong Guzheng"
        means := [.listening]
        force := .enables
        gains :=
          [ { kind := .execution
              what := "tone colour, rhythmic flow and finger articulation"
              beyond := [] },
            { kind := .expression
              what := "emotional nuance"
              beyond := [] } ]
        conditions := "the performances are those of renowned musicians, of whom the paper names examples"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- concentrated imitation can improve accuracy, contrast and emotional authenticity. -/
def Re9478e541715778e : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Shandong Guzheng"
        means := [.imitation]
        force := .enables
        gains :=
          [ { kind := .execution
              what := "rhythmic accuracy and dynamic contrast"
              beyond := [] },
            { kind := .expression
              what := "emotional authenticity"
              beyond := [] } ]
        conditions := "the imitation is concentrated; the improvement is stated as possible"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- emulating expressive features enhances technique and helps in understanding
    the emotional meaning. -/
def R3af6aadba3338f12 : Record PedagogicalStatement :=
  { value :=
      { learners := "the player, whom the paper addresses directly"
        means := [.imitation]
        force := .enables
        gains :=
          [ { kind := .execution
              what := "enhanced technical performance"
              beyond := [] },
            { kind := .understanding
              what := "the emotional meaning"
              beyond := [] } ]
        conditions := "the features emulated are ones like Hua Zhi, vibrato, glissando and articulation"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- face-to-face tuition, demonstration and feedback help learners understand what
    scores and recordings cannot fully express. -/
def R4f8e389b22d553e4 : Record PedagogicalStatement :=
  { value :=
      { learners := "learners of Shandong Guzheng"
        means := [.mentorship]
        force := .enables
        gains :=
          [ { kind := .understanding
              what := "the characteristics of tone control, finger strength and rhythmic breathing that scores or recordings cannot fully express"
              beyond := [] } ]
        conditions := "mentorship in the form of face-to-face tuition, guided demonstrations and real-time feedback"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- teachers have to help students understand the emotional logic of music and
    connect technical execution with creative expression. -/
def Re55dba85059a65ee : Record PedagogicalStatement :=
  { value :=
      { learners := "students of Shandong Guzheng"
        means := [.mentorship]
        force := .recommended
        gains :=
          [ { kind := .understanding
              what := "the emotional logic of music"
              beyond := [] },
            { kind := .expression
              what := "a connection between technical execution and creative expression"
              beyond := [] } ]
        conditions := "stated as a duty of teachers"
        source :=
          { place := "results, part on listening, imitation and mentorship"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- cultivating aesthetic awareness by listening, imitation and expressive
    interpretation allows pupils to understand the richness of the repertoire. -/
def R4b11da4833bbb6b8 : Record PedagogicalStatement :=
  { value :=
      { learners := "pupils"
        means := [.listening, .imitation, .expressiveInterpretation]
        force := .enables
        gains :=
          [ { kind := .understanding
              what := "the creative richness of the classical repertoire"
              beyond := [] } ]
        conditions := "the means serve to cultivate aesthetic awareness"
        source :=
          { place := "closing paragraph of the discussion and conclusion section"
            cited := []
            basis := qualitativeAssertion } }
    intake := W7171294218_intake }

/-- listening, imitation and guided contemplation allow students to comprehend
    musical beauty. -/
def R4daedcec0fff903e : Record PedagogicalStatement :=
  { value :=
      { learners := "students"
        means := [.listening, .imitation, .guidedContemplation]
        force := .enables
        gains :=
          [ { kind := .understanding
              what := "a sophisticated comprehension of musical beauty"
              beyond := [] } ]
        conditions := "said of educational methodologies, which the paper says should emphasise these means"
        source :=
          { place := "discussion and conclusion section"
            cited := ["Chen & Seekhunlio, 2024", "Liu, 2014"]
            basis := "stated by the paper with works cited at the end of the sentence; what the cited works did is not described" } }
    intake := W7171294218_intake }

/-- some statement in the list says that the means enables learners to gain
    interpretative understanding. A statement that only recommends it does not count. -/
def developsInterpretativeUnderstanding (m : LearningMeans)
    (l : List PedagogicalStatement) : Bool :=
  l.any fun s =>
    decide (s.force = .enables) && s.means.contains m &&
      s.gains.any fun g => g.kind.isInterpretative

/-- some statement in the list says that the means is essential for an interpretative
    understanding that goes beyond technical execution. Differs from
    `developsInterpretativeUnderstanding` in asking for the contrast with execution. -/
def essentialForGoingBeyondExecution (m : LearningMeans)
    (l : List PedagogicalStatement) : Bool :=
  l.any fun s =>
    decide (s.force = .essential) && s.means.contains m &&
      s.gains.any fun g => g.kind.isInterpretative && g.beyond.contains .execution

/-- the recorded statements of the paper on aesthetic development and its means. -/
def W7171294218_statements : List PedagogicalStatement :=
  [ Rdc86546d7b34c65a.value,
    Rd7adc1bd1e22eb86.value,
    R7e35fae0b7f7920b.value,
    R586b4d17e719e16e.value,
    R485ec591c182c520.value,
    R7b8f3ff421f9ab39.value,
    Re9478e541715778e.value,
    R3af6aadba3338f12.value,
    R4f8e389b22d553e4.value,
    Re55dba85059a65ee.value,
    R4b11da4833bbb6b8.value,
    R4daedcec0fff903e.value ]

/-- Students develop interpretative understanding beyond technical execution when
    aesthetic cultivation is encouraged via repertoire study, listening, imitation and
    mentorship. Stated over what the paper asserts: each of the four means is said to
    enable interpretative understanding, and aesthetic development is said to be
    essential for an understanding that goes beyond technical execution. The paper
    gives no measurement of students for this. -/
theorem W7171294218_claim :
    developsInterpretativeUnderstanding .repertoireStudy W7171294218_statements = true ∧
    developsInterpretativeUnderstanding .listening W7171294218_statements = true ∧
    developsInterpretativeUnderstanding .imitation W7171294218_statements = true ∧
    developsInterpretativeUnderstanding .mentorship W7171294218_statements = true ∧
    essentialForGoingBeyondExecution .aestheticDevelopment W7171294218_statements = true := by
  decide +kernel

end Organum
