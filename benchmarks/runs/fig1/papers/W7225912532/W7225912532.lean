import Organum.Core
import Organum.W4391943925

namespace Organum

/-- how this file came in. -/
def W7225912532_intake : Intake :=
  { source := "sha256:f3584778485b82e420b7b71c5c91e4dc22dc110e64aa6b8441b1542d16f5e499", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5a41bc10c68b", submitter := "organum-reader" }

/-- who a paper says a statement it makes comes from. It can be the paper itself,
    a cited work from its reference list, or a body of studies the paper mentions
    without citing any one of them. It differs from `ResultProvenance` (W4406221861)
    in two ways: it has the third case, and it names cited works as `CitedWork`
    rather than by a citation key. -/
inductive PassageAttribution where
  /-- the paper's own statement -/
  | thisPaper
  /-- a work in the paper's reference list, as the paper names it -/
  | citedWork (work : CitedWork)
  /-- studies the paper mentions as a group, without a citation -/
  | unnamedStudies (description : String)

/-- a component of the psycholinguistic competence of a forensic psychologist-expert,
    as named in a competence model. Each constructor gives the content the model
    assigns to the component. -/
inductive PsycholinguisticCompetenceComponent where
  /-- linguistic-analytic: analysing lexical, grammatical, semantic and pragmatic features of speech -/
  | linguisticAnalytic
  /-- psychological: relating speech material to memory, attention, emotion and individual experience -/
  | psychological
  /-- discursive: dialogue structure, sequence of turns, communicative function of statements -/
  | discursive
  /-- narrative: story structure, temporal and causal links, event context -/
  | narrative
  /-- cognitive-reflexive: awareness of uncertainty and of one's own cognitive errors -/
  | cognitiveReflexive
  /-- diagnostic: integrating speech data with other reliable sources of information -/
  | diagnostic
  /-- communicative: open questions, active listening, impartiality during the interview -/
  | communicative
  /-- digital: critical use of NLP tools and assessment of their limits -/
  | digital
  /-- ethical-legal: confidentiality, limits of professional authority, impartiality, transparency of the conclusion -/
  | ethicalLegal
  deriving DecidableEq

/-- a model of a professional competence that a paper proposes, as the paper describes it. -/
structure ProposedCompetenceModel where
  /-- the professional whose competence is modelled -/
  holder : String
  /-- the competence modelled -/
  competence : String
  /-- the components the model distinguishes -/
  components : List PsycholinguisticCompetenceComponent
  /-- whether the model is described as integrating its components with one another -/
  integratesComponents : Bool
  /-- whether the paper reports the model as already empirically tested -/
  empiricallyTested : Bool
  /-- whose model it is -/
  attribution : PassageAttribution

/-- an activity carried out in a stage of a mechanism for developing a professional competence. -/
inductive CompetenceDevelopmentActivity where
  /-- diagnosing the specialist's professional needs: existing knowledge, practical skills, difficulties -/
  | diagnoseProfessionalNeeds
  /-- assessing the initial level of the competence components -/
  | assessBaselineCompetence
  /-- setting an individual training and development program from the diagnosis -/
  | developIndividualProgram
  /-- theoretical preparation (forensic psycholinguistics, discourse, narrative, cognitive interview) -/
  | theoreticalPreparation
  /-- work on practical cases close to real professional situations -/
  | caseTraining
  /-- simulated interviews (simulated conversations) -/
  | simulationInterviews
  /-- use of natural language processing tools only as an auxiliary means. Their
      capabilities and limits are taken into account. The paper calls this critical
      use. -/
  | auxiliaryNlpToolUse
  /-- supervision -/
  | supervision
  /-- reflexive analysis of decisions taken, cognitive errors and alternative explanations -/
  | reflexiveAnalysis
  /-- repeated assessment of development results -/
  | repeatedAssessment
  /-- revising the individual program when needed -/
  | programRevision
  deriving DecidableEq

/-- a mechanism for developing a professional competence that a paper proposes. It is
    given as its sequence of stages, and each stage is listed by the activities it
    covers. -/
structure ProposedDevelopmentMechanism where
  /-- the competence the mechanism develops -/
  developedCompetence : String
  /-- the stages in order, each as its activities -/
  stages : List (List CompetenceDevelopmentActivity)
  /-- whose mechanism it is -/
  attribution : PassageAttribution

/-- a behavioural cue in a person's communication that might be read as diagnostic. -/
inductive CommunicativeCue where
  /-- pauses in speech -/
  | pause
  /-- repeated expressions in speech -/
  | repeatedExpression
  /-- emotional reactions in speech -/
  | emotionalReaction
  /-- hesitations in speech -/
  | hesitation
  /-- details given in speech -/
  | speechDetail
  /-- nonverbal features -/
  | nonverbalFeature
  /-- peculiarity of a person's speech -/
  | speechPeculiarity
  /-- a person's style of answering -/
  | responseStyle
  deriving DecidableEq

/-- whether a cue is a feature of speech (as opposed to nonverbal behaviour). -/
def CommunicativeCue.inSpeech : CommunicativeCue → Bool
  | .nonverbalFeature => false
  | _ => true

/-- the judgement about a person that a cue might be taken to settle. -/
inductive CueJudgementTarget where
  /-- whether the person is lying -/
  | lying
  /-- whether a confession is true or false -/
  | confessionGenuineness
  deriving DecidableEq

/-- how a source limits the diagnostic value of cues. -/
inductive CueLimitKind where
  /-- the cues are not, on their own, a reliable and universal sign of the target -/
  | notReliableUniversalSign
  /-- the cues are not a universal sign of the target -/
  | notUniversalSign
  /-- the cues are not to be read as an independent sign proving the target either way -/
  | notIndependentProof
  deriving DecidableEq

/-- a statement, as a paper reports it, that certain cues cannot settle a judgement about
    a person. The field `attributionReadings` holds every attribution the text supports. -/
structure CueDiagnosticLimit where
  /-- the cues concerned -/
  cues : List CommunicativeCue
  /-- the judgement the cues cannot settle -/
  target : CueJudgementTarget
  /-- how the limit is stated -/
  limit : CueLimitKind
  /-- the attributions the text supports -/
  attributionReadings : List PassageAttribution

/-- This paper's proposed nine-component model of the psycholinguistic competence of a
    forensic psychologist-expert. The paper describes it as integrating the components
    with one another. It also calls the model conceptual and says it still has to be
    empirically tested. -/
def Rd85390a2d2ae7e3e : Record ProposedCompetenceModel :=
  { value :=
      { holder := "forensic psychologist-expert"
        competence := "psycholinguistic competence"
        components := [.linguisticAnalytic, .psychological, .discursive, .narrative,
                       .cognitiveReflexive, .diagnostic, .communicative, .digital, .ethicalLegal]
        integratesComponents := true
        empiricallyTested := false
        attribution := .thisPaper }
    intake := W7225912532_intake }

/-- This paper's proposed mechanism for improving the psycholinguistic competence of a
    forensic psychologist-expert, in its eight stages. -/
def R00d2111af0e54903 : Record ProposedDevelopmentMechanism :=
  { value :=
      { developedCompetence := "psycholinguistic competence of a forensic psychologist-expert"
        stages := [[.diagnoseProfessionalNeeds],
                   [.assessBaselineCompetence],
                   [.developIndividualProgram],
                   [.theoreticalPreparation],
                   [.caseTraining, .simulationInterviews],
                   [.auxiliaryNlpToolUse],
                   [.supervision, .reflexiveAnalysis],
                   [.repeatedAssessment, .programRevision]]
        attribution := .thisPaper }
    intake := W7225912532_intake }

/-- Pauses, repeated expressions or emotional reactions in speech are not, by themselves,
    a reliable and universal sign of lying. The text supports two readings of who says
    this: the international studies on forensic linguistics and expert decisions named
    in the preceding sentence, or the author. -/
def Ra79c77456a9f5601 : Record CueDiagnosticLimit :=
  { value :=
      { cues := [.pause, .repeatedExpression, .emotionalReaction]
        target := .lying
        limit := .notReliableUniversalSign
        attributionReadings :=
          [.unnamedStudies "international studies on forensic linguistics and on the analysis of expert decisions",
           .thisPaper] }
    intake := W7225912532_intake }

/-- Vrij (2008), as this paper summarises it. His views substantiate that hesitations,
    pauses, speech details or nonverbal features should not be accepted as a universal
    sign of lying. The paper states this as what Vrij's views ground, so it can be read
    as Vrij's or as the author's. -/
def R9372024aac8e9d70 : Record CueDiagnosticLimit :=
  { value :=
      { cues := [.hesitation, .pause, .speechDetail, .nonverbalFeature]
        target := .lying
        limit := .notUniversalSign
        attributionReadings :=
          [.citedWork { authors := "A. Vrij", year := 2008 }, .thisPaper] }
    intake := W7225912532_intake }

/-- The paper draws this from Kassin and coauthors (2010) on police-induced confessions.
    In such situations, the peculiarity of speech or the style of answering must not be
    read as an independent sign proving that a confession is true or false. The text
    gives it as the author's conclusion from the cited study. -/
def R348e312c649b6357 : Record CueDiagnosticLimit :=
  { value :=
      { cues := [.speechPeculiarity, .responseStyle]
        target := .confessionGenuineness
        limit := .notIndependentProof
        attributionReadings :=
          [.thisPaper, .citedWork { authors := "S. M. Kassin va hammualliflar", year := 2010 }] }
    intake := W7225912532_intake }

/-- the components named in claim 1: analysis of language tools (linguistic-analytic),
    psychological interpretation of speech content (psychological), discursive and
    narrative analysis, communicative skills, reflexive control (cognitive-reflexive),
    responsible use of digital tools (digital). -/
def W7225912532_claim1Components : List PsycholinguisticCompetenceComponent :=
  [.linguisticAnalytic, .psychological, .discursive, .narrative, .communicative,
   .cognitiveReflexive, .digital]

/-- the stages named in claim 2, as activities. -/
def W7225912532_claim2Activities : List CompetenceDevelopmentActivity :=
  [.diagnoseProfessionalNeeds, .developIndividualProgram, .theoreticalPreparation,
   .caseTraining, .simulationInterviews, .auxiliaryNlpToolUse, .supervision,
   .repeatedAssessment]

/-- Claim 1: The study considers psycholinguistic competence as an integral professional quality that combines the analysis of language tools, psychological interpretation of speech content, discursive and narrative analysis, communicative skills, reflexive control, and responsible use of digital tools.

Read as follows. The competence model is the paper's own. It is described as
integrating its components. Its components include each of the parts the claim
names, mapped to the paper's components as in `W7225912532_claim1Components`. -/
theorem W7225912532_claim_1 :
    Rd85390a2d2ae7e3e.value.attribution = PassageAttribution.thisPaper ∧
    Rd85390a2d2ae7e3e.value.integratesComponents = true ∧
    ∀ c ∈ W7225912532_claim1Components, c ∈ Rd85390a2d2ae7e3e.value.components :=
  ⟨rfl, rfl, by decide⟩

/-- Claim 2: The mechanism for improving psycholinguistic competence includes the stages of diagnosing professional needs, developing an individual training program, theoretical preparation, case training, simulation interviews, controlled use of natural language processing tools, supervision, and repeated assessment.

Read as follows. Each named stage is an activity of some stage of the paper's
mechanism. Case training and simulation interviews both fall in the stage of practical
cases and simulations. "Controlled use" of NLP tools is read as the paper's stage of
critical use of them only as an auxiliary means. -/
theorem W7225912532_claim_2 :
    R00d2111af0e54903.value.attribution = PassageAttribution.thisPaper ∧
    ∀ a ∈ W7225912532_claim2Activities, ∃ s ∈ R00d2111af0e54903.value.stages, a ∈ s :=
  ⟨rfl, by decide⟩

/-- Claim 3: some signs in speech are not enough to reliably determine whether a person is lying or guilty.

Read as follows. For lying, some speech cues are reported as not, on their own, a
reliable sign of lying. For guilt, some speech cues are reported as not an independent
sign proving whether a confession is true or false. The confession finding is the only
guilt-related finding the paper reports, so "guilty" is read through it. -/
theorem W7225912532_claim_3 :
    (Ra79c77456a9f5601.value.target = CueJudgementTarget.lying ∧
     Ra79c77456a9f5601.value.limit = CueLimitKind.notReliableUniversalSign ∧
     ∃ c ∈ Ra79c77456a9f5601.value.cues, c.inSpeech = true) ∧
    (R348e312c649b6357.value.target = CueJudgementTarget.confessionGenuineness ∧
     R348e312c649b6357.value.limit = CueLimitKind.notIndependentProof ∧
     ∃ c ∈ R348e312c649b6357.value.cues, c.inSpeech = true) := by
  decide

end Organum
