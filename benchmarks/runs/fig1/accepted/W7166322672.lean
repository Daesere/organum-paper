import Organum.Core
import Organum.W2025910005

namespace Organum

/-- how this file came in. -/
def W7166322672_intake : Intake :=
  { source := "sha256:147d2f27ef2cca1fb414f80d8f6219ddf4ae7fd81ee7d80f8721cf54bcce2355", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+009b7bda804a", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem:

Claim 3: These findings indicate that bullying not only creates individual victimization but also constitutes a serious social problem that adversely affects students’ academic achievement, social relationships, and mental well-being.
No theorem. The paper reports no measure of academic achievement, social relationships or
well-being. Its own findings section says only that bullying "may" negatively affect social
adaptation, academic motivation and mental health. It gives no test for "serious".

Claim 9: This finding suggests that school-based legal awareness programs may be effective in preventing bullying.
No theorem. No legal awareness programme was run or evaluated. The sentence is a hedged
recommendation drawn from a reported association, with no observation it can be stated over.

Claim 11: Peer bullying, cyberbullying, and social media use were found to have significant influences on adolescents’ behavioral patterns
No theorem. The study is a descriptive survey, and no test statistic is printed. The paper
reports no behavioural effect of cyberbullying. It gives no test for "significant influences".
-/

/-- A form that a bullying behaviour takes, either face to face at school or on digital
    platforms. No library word covers bullying behaviour. -/
inductive BullyingBehaviourForm where
  /-- verbal bullying (insults, demeaning words) at school. -/
  | verbal
  /-- teasing at school. -/
  | teasing
  /-- social exclusion at school. -/
  | socialExclusion
  /-- physical bullying at school. -/
  | physical
  /-- insults on digital platforms. -/
  | onlineInsult
  /-- humiliation on digital platforms. -/
  | onlineHumiliation
  /-- social exclusion on digital platforms. -/
  | onlineSocialExclusion
  deriving DecidableEq, Repr

/-- Where bullying takes place. -/
inductive BullyingSetting where
  /-- face to face. -/
  | faceToFace
  /-- online, on digital platforms. -/
  | online
  deriving DecidableEq, Repr

/-- An ordering of how common some behaviours are, as a paper states it in words without
    printing any frequencies. Every item of `moreCommon` is stated to be more common than
    `lessCommon`. It differs from `ActivityRhythmMeanComparison`, which holds printed means
    and a test. -/
structure CommonnessOrderInWords (α : Type) where
  /-- what is compared. -/
  domain : String
  /-- the items stated to be more common. -/
  moreCommon : List α
  /-- the item they are stated to be more common than. -/
  lessCommon : α
  /-- who was studied. -/
  population : String
  /-- how the data were obtained. -/
  instrument : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- How large a share of students a paper says a finding holds for, in its own unquantified
    words. `unqualified`: the paper names no share. -/
inductive StatedShareOfStudents where
  /-- no share named. -/
  | unqualified
  /-- "some students". -/
  | someStudents
  /-- "most students". -/
  | mostStudents
  /-- "a significant proportion", with no figure. -/
  | significantProportion
  deriving DecidableEq, Repr

/-- A psychological or social outcome a paper reports among students exposed to bullying. -/
inductive BullyingExposureOutcome where
  /-- loss of or decrease in self-confidence. -/
  | lossOfSelfConfidence
  /-- higher anxiety. -/
  | increasedAnxiety
  /-- withdrawal from social interaction. -/
  | socialWithdrawal
  /-- social isolation. -/
  | socialIsolation
  /-- accumulation of anger. -/
  | accumulatedAnger
  /-- possible aggressive behaviour. -/
  | potentialAggressiveBehaviour
  deriving DecidableEq, Repr

/-- Outcomes a paper states in words that it observed among students exposed to bullying.
    No values are printed. -/
structure ReportedExposureOutcome where
  /-- the exposure. -/
  exposure : String
  /-- the outcomes stated. -/
  outcomes : List BullyingExposureOutcome
  /-- for how many of the exposed students the paper says it holds. -/
  share : StatedShareOfStudents
  /-- whether the paper's words call the change significant. The paper prints no test. -/
  calledSignificant : Bool
  /-- how the outcome was measured; `none` when the paper does not say. -/
  measurement : Option String
  /-- who was studied. -/
  population : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- A variable of a survey of youth violence, bullying and social media use. -/
inductive YouthViolenceVariable where
  /-- amount of social media use. The scale's sub-dimension is named frequency of social
      media use. The findings speak of usage, daily usage and usage duration. -/
  | socialMediaUse
  /-- general violence tendency. -/
  | violenceTendency
  /-- experience of cyberbullying. -/
  | cyberbullyingExperience
  /-- perception of digital conflict. -/
  | perceivedDigitalConflict
  /-- exposure to violent content. -/
  | exposureToViolentContent
  /-- the perception that digital content normalizes violence. -/
  | perceivedNormalizationOfViolence
  /-- perception of violence. -/
  | perceptionOfViolence
  /-- legal awareness, the level of knowledge of the legal consequences of bullying. -/
  | legalAwareness
  /-- negative attitude toward violent behaviour. -/
  | negativeAttitudeTowardViolentBehaviour
  /-- negative attitude toward bullying. -/
  | negativeAttitudeTowardBullying
  deriving DecidableEq, Repr

/-- An association a paper states in words between a predictor and some outcomes of a survey,
    with its direction. No coefficient or test is printed. `predictor = none` means the sentence
    names no predictor. It differs from `ReportedTrendOfBlinkMeasure`, which is tied to blink
    measures and species factors. -/
structure AssociationInWords where
  /-- the variable the outcomes are stated to move with; `none` if the sentence names none. -/
  predictor : Option YouthViolenceVariable
  /-- the outcomes. -/
  outcomes : List YouthViolenceVariable
  /-- the stated direction. -/
  direction : ReportedTrendDirection
  /-- how the sentence is read here. -/
  reading : String
  /-- whether a test statistic for it is printed. -/
  statisticPrinted : Bool
  /-- who was studied. -/
  population : String
  /-- how the data were obtained. -/
  instrument : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- Forms of cyberbullying a paper says students reported being exposed to, with the stated
    share and no figures. -/
structure CyberbullyingFormsReport where
  /-- the forms stated. -/
  forms : List BullyingBehaviourForm
  /-- the share of students stated. -/
  share : StatedShareOfStudents
  /-- who was studied. -/
  population : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- A comparison stated in words: more than, as much as, or less than. -/
inductive ComparativeRelationInWords where
  /-- stated as more. -/
  | moreThan
  /-- stated as equal ("as ... as"). -/
  | asMuchAs
  /-- stated as less. -/
  | lessThan
  deriving DecidableEq, Repr

/-- How seriously a group perceives bullying in one setting compared with another, as stated
    in words. -/
structure PerceivedSeverityComparison where
  /-- who does the perceiving. -/
  perceivers : String
  /-- the setting of the bullying compared. -/
  subject : BullyingSetting
  /-- the setting it is compared with. -/
  reference : BullyingSetting
  /-- the stated relation of perceived seriousness. -/
  relation : ComparativeRelationInWords
  /-- who was studied. -/
  population : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- A topic of students' legal knowledge about bullying. -/
inductive LegalKnowledgeTopic where
  /-- the legal consequences of bullying in general. -/
  | legalConsequencesOfBullyingInGeneral
  /-- the legal sanctions of cyberbullying. -/
  | legalSanctionsOfCyberbullying
  /-- the legal sanctions of digital crimes. -/
  | legalSanctionsOfDigitalCrimes
  deriving DecidableEq, Repr

/-- A level of knowledge as a paper words it. -/
inductive LegalKnowledgeLevelWord where
  /-- "a basic awareness". -/
  | basicAwareness
  /-- "more limited". -/
  | moreLimited
  /-- "a lack of knowledge". -/
  | lacking
  deriving DecidableEq, Repr

/-- The level of legal knowledge a paper states that students have on some topics. -/
structure ReportedLegalKnowledge where
  /-- the topics. -/
  topics : List LegalKnowledgeTopic
  /-- the share of students stated to hold it. -/
  holders : StatedShareOfStudents
  /-- the stated level. -/
  level : LegalKnowledgeLevelWord
  /-- who was studied. -/
  population : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- A contrast a paper states in words: knowledge of some topics is lower than knowledge of a
    reference topic. `reference = none` means the sentence names no reference. -/
structure ReportedLegalKnowledgeContrast where
  /-- the topic knowledge is compared with, if the sentence names one. -/
  reference : Option LegalKnowledgeTopic
  /-- the topics with lower knowledge. -/
  lowerTopics : List LegalKnowledgeTopic
  /-- how the lower knowledge is worded. -/
  lowerLevel : LegalKnowledgeLevelWord
  /-- who was studied. -/
  population : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- A component of students' general violence tendency. -/
inductive ViolenceTendencyComponent where
  /-- direct physical aggression or violence. -/
  | physicalAggression
  /-- verbal aggression. -/
  | verbalAggression
  /-- difficulty in anger control. -/
  | angerControlDifficulty
  /-- threatening behaviour. -/
  | threateningBehaviour
  /-- exerting pressure on peers. -/
  | exertingPressure
  /-- viewing violence as a way to solve problems. -/
  | violenceAsProblemSolving
  deriving DecidableEq, Repr

/-- Which components of violence tendency a paper states are low in most students, and in which
    it identifies risks, in words with no values. -/
structure ViolenceTendencyProfileInWords where
  /-- components stated to be low in the majority. -/
  lowInMajority : List ViolenceTendencyComponent
  /-- components in which risks are stated to be identified. -/
  riskAreas : List ViolenceTendencyComponent
  /-- who was studied. -/
  population : String
  /-- how the data were obtained. -/
  instrument : String
  /-- what the statement rests on in the paper. -/
  basis : String
  /-- where the data come from. -/
  source : String

/-- the study's sample. -/
private def kayseriSample : String :=
  "high school students in Kayseri Province, grades nine to twelve, selected by simple random sampling and taking part voluntarily; the method section gives the sample as seventy students, the abstract and findings as approximately seventy"

/-- the study's instrument. -/
private def kayseriInstrument : String :=
  "the researcher-developed Peer Bullying, Cyberbullying, and Violence Tendency Scale, five-point Likert items from strongly disagree to strongly agree; its Cronbach's alpha value is not printed"

/-- what the findings rest on. -/
private def kayseriBasis : String :=
  "stated in words in the findings; the paper's tables print no values and no test statistic is printed"

/-- what the discussion statements rest on. -/
private def kayseriDiscussionBasis : String :=
  "stated in words in the discussion; no values or test statistics are printed"

/-- where the data come from. -/
private def kayseriSource : String :=
  "this paper: survey data collected by the authors"

/-- Bullying forms at school: verbal, exclusion and teasing more prevalent than physical. -/
def Rd27fad5957773669 : Record (CommonnessOrderInWords BullyingBehaviourForm) :=
  { value :=
      { domain := "types of bullying students experienced in school environments, compared by prevalence",
        moreCommon := [.verbal, .socialExclusion, .teasing], lessCommon := .physical,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Exposed students: a decrease in self-confidence, called significant. -/
def R5057324726d21fbf : Record ReportedExposureOutcome :=
  { value :=
      { exposure := "exposure to peer bullying", outcomes := [.lossOfSelfConfidence],
        share := .unqualified, calledSignificant := true, measurement := none,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Exposed students: anxiety levels increase. -/
def R58acfe39694f4608 : Record ReportedExposureOutcome :=
  { value :=
      { exposure := "exposure to peer bullying", outcomes := [.increasedAnxiety],
        share := .unqualified, calledSignificant := false, measurement := none,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Exposed students: social withdrawal and isolation tendencies rise. -/
def Rdfc23e24339b522c : Record ReportedExposureOutcome :=
  { value :=
      { exposure := "exposure to peer bullying", outcomes := [.socialWithdrawal, .socialIsolation],
        share := .unqualified, calledSignificant := false, measurement := none,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Exposed students: anger accumulation and potential aggressive behaviour in some students. -/
def R4ca77b4e777ae788 : Record ReportedExposureOutcome :=
  { value :=
      { exposure := "exposure to peer bullying",
        outcomes := [.accumulatedAnger, .potentialAggressiveBehaviour],
        share := .someStudents, calledSignificant := false, measurement := none,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Positive relationship between social media usage duration and violence tendency. -/
def Rd33fb6d74f10fa85 : Record AssociationInWords :=
  { value :=
      { predictor := some .socialMediaUse, outcomes := [.violenceTendency],
        direction := .increasing,
        reading := "stated as a positive relationship with social media usage duration",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriDiscussionBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Cyberbullying and perception of violence intensify as social media usage increases. -/
def Rb2851ce3d364660e : Record AssociationInWords :=
  { value :=
      { predictor := some .socialMediaUse,
        outcomes := [.cyberbullyingExperience, .perceptionOfViolence],
        direction := .increasing,
        reading := "stated as intensifying as social media usage increases",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := "stated in words in the general evaluation of the findings; no values or test statistics are printed",
        source := kayseriSource },
    intake := W7166322672_intake }

/-- Digital conflict perception, violent-content exposure and cyberbullying rise with daily usage. -/
def R19011e4738f0459f : Record AssociationInWords :=
  { value :=
      { predictor := some .socialMediaUse,
        outcomes := [.perceivedDigitalConflict, .exposureToViolentContent, .cyberbullyingExperience],
        direction := .increasing,
        reading := "stated as increasing as daily social media usage increases",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriDiscussionBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Normalization perception, first reading: increasing with social media usage duration,
    the subject of the findings section in which the sentence stands. -/
def R3d1823f81328476d : Record AssociationInWords :=
  { value :=
      { predictor := some .socialMediaUse, outcomes := [.perceivedNormalizationOfViolence],
        direction := .increasing,
        reading := "read as increasing with social media usage duration, the subject of the findings section the sentence stands in",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Normalization perception, second reading: stated as increasing with no predictor named. -/
def Rce07346ffd1fc1cf : Record AssociationInWords :=
  { value :=
      { predictor := none, outcomes := [.perceivedNormalizationOfViolence],
        direction := .increasing,
        reading := "read literally: the sentence names no variable the perception increases with",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Cyberbullying forms reported by a significant proportion of students. -/
def R30e5900f84917b2a : Record CyberbullyingFormsReport :=
  { value :=
      { forms := [.onlineInsult, .onlineHumiliation, .onlineSocialExclusion],
        share := .significantProportion,
        population := kayseriSample, basis := kayseriDiscussionBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Cyberbullying victims perceive online violence as seriously as face-to-face bullying. -/
def R7c837073604e4853 : Record PerceivedSeverityComparison :=
  { value :=
      { perceivers := "students who are victims of cyberbullying",
        subject := .online, reference := .faceToFace, relation := .asMuchAs,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Most students have a basic awareness of the legal consequences of bullying. -/
def Rd3f34c6719f963a8 : Record ReportedLegalKnowledge :=
  { value :=
      { topics := [.legalConsequencesOfBullyingInGeneral], holders := .mostStudents,
        level := .basicAwareness,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Knowledge of the legal sanctions of cyberbullying is more limited (no reference named in the sentence). -/
def R4e00aeb42f9ac1d9 : Record ReportedLegalKnowledgeContrast :=
  { value :=
      { reference := none, lowerTopics := [.legalSanctionsOfCyberbullying],
        lowerLevel := .moreLimited,
        population := kayseriSample, basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Awareness of general legal consequences, against a lack of knowledge of cyberbullying and
    digital-crime sanctions. -/
def Rbde9e9bea8a2c495 : Record ReportedLegalKnowledgeContrast :=
  { value :=
      { reference := some .legalConsequencesOfBullyingInGeneral,
        lowerTopics := [.legalSanctionsOfCyberbullying, .legalSanctionsOfDigitalCrimes],
        lowerLevel := .lacking,
        population := kayseriSample, basis := kayseriDiscussionBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Negative attitudes toward violent behaviour grow stronger with knowledge level. -/
def R5ae3dfb236aaa12a : Record AssociationInWords :=
  { value :=
      { predictor := some .legalAwareness, outcomes := [.negativeAttitudeTowardViolentBehaviour],
        direction := .increasing,
        reading := "the knowledge level is read as legal awareness, the subject of the findings section the sentence stands in",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Relationship between increased legal awareness and negative attitudes toward bullying. -/
def R70f3e085f52c82d9 : Record AssociationInWords :=
  { value :=
      { predictor := some .legalAwareness, outcomes := [.negativeAttitudeTowardBullying],
        direction := .increasing,
        reading := "the sentence pairs increased legal awareness with negative attitudes toward bullying, read as negative attitudes rising with legal awareness",
        statisticPrinted := false,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriDiscussionBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Violence tendency: physical low in the majority; risks in anger control, threatening, pressure. -/
def R74c8963df2b6688d : Record ViolenceTendencyProfileInWords :=
  { value :=
      { lowInMajority := [.physicalAggression],
        riskAreas := [.angerControlDifficulty, .threateningBehaviour, .exertingPressure],
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Verbal aggression more common than physical aggression. -/
def R87e48195c4dbb405 : Record (CommonnessOrderInWords ViolenceTendencyComponent) :=
  { value :=
      { domain := "forms of aggression in students' general violence tendency, compared by how common they are",
        moreCommon := [.verbalAggression], lessCommon := .physicalAggression,
        population := kayseriSample, instrument := kayseriInstrument,
        basis := kayseriBasis, source := kayseriSource },
    intake := W7166322672_intake }

/-- Claim 1: The findings revealed that peer bullying is a widespread problem among high school students and that psychologically based forms of bullying, particularly verbal bullying, social exclusion, and ridicule, occur more frequently than physical bullying.

    Proved part: the paper states that verbal bullying, exclusion and teasing are more
    prevalent than physical bullying. Ridicule is read as the findings' "teasing".
    not stated: widespread: the paper prints no prevalence rate (its prevalence table has no values) and gives no criterion for when bullying counts as widespread. -/
theorem W7166322672_claim_1 :
    BullyingBehaviourForm.verbal ∈ Rd27fad5957773669.value.moreCommon ∧
    BullyingBehaviourForm.socialExclusion ∈ Rd27fad5957773669.value.moreCommon ∧
    BullyingBehaviourForm.teasing ∈ Rd27fad5957773669.value.moreCommon ∧
    Rd27fad5957773669.value.lessCommon = .physical := by
  decide +kernel

/-- Claim 2: Negative psychological effects such as loss of self-confidence, increased anxiety, social isolation, withdrawal from social interactions, and accumulated anger were identified among students exposed to bullying.

    Each named effect is stated among students exposed to peer bullying. Anger accumulation
    is stated for some of these students. -/
theorem W7166322672_claim_2 :
    BullyingExposureOutcome.lossOfSelfConfidence ∈ R5057324726d21fbf.value.outcomes ∧
    BullyingExposureOutcome.increasedAnxiety ∈ R58acfe39694f4608.value.outcomes ∧
    BullyingExposureOutcome.socialIsolation ∈ Rdfc23e24339b522c.value.outcomes ∧
    BullyingExposureOutcome.socialWithdrawal ∈ Rdfc23e24339b522c.value.outcomes ∧
    BullyingExposureOutcome.accumulatedAnger ∈ R4ca77b4e777ae788.value.outcomes := by
  decide +kernel

/-- Claim 4: One of the significant findings of the study is the existence of a meaningful relationship between the duration of social media use and both tendencies toward violence and cyberbullying.

    Proved part: the paper states a positive relationship of social media usage duration with
    violence tendency, and that cyberbullying intensifies as social media usage increases.
    not stated: meaningful: no correlation coefficient, test statistic or P value is printed, and the tables print no values.
    not stated: significant: the paper gives no criterion for ranking its findings by importance. -/
theorem W7166322672_claim_4 :
    Rd33fb6d74f10fa85.value.predictor = some .socialMediaUse ∧
    YouthViolenceVariable.violenceTendency ∈ Rd33fb6d74f10fa85.value.outcomes ∧
    Rd33fb6d74f10fa85.value.direction = .increasing ∧
    Rb2851ce3d364660e.value.predictor = some .socialMediaUse ∧
    YouthViolenceVariable.cyberbullyingExperience ∈ Rb2851ce3d364660e.value.outcomes ∧
    Rb2851ce3d364660e.value.direction = .increasing := by
  decide +kernel

/-- Claim 5: As daily social media usage increases, students’ exposure to digital violent content rises, experiences of cyberbullying become more frequent, and perceptions that contribute to the normalization of violence become stronger.

    The rise of violent-content exposure and cyberbullying with daily usage is stated outright.
    The normalization part rests on the first reading of its sentence (the record
    `R3d1823f81328476d`): increasing with social media usage, the subject of its section. Under
    the literal reading (`Rce07346ffd1fc1cf`) the sentence names no predictor. -/
theorem W7166322672_claim_5 :
    R19011e4738f0459f.value.predictor = some .socialMediaUse ∧
    YouthViolenceVariable.exposureToViolentContent ∈ R19011e4738f0459f.value.outcomes ∧
    YouthViolenceVariable.cyberbullyingExperience ∈ R19011e4738f0459f.value.outcomes ∧
    R19011e4738f0459f.value.direction = .increasing ∧
    R3d1823f81328476d.value.predictor = some .socialMediaUse ∧
    YouthViolenceVariable.perceivedNormalizationOfViolence ∈ R3d1823f81328476d.value.outcomes ∧
    R3d1823f81328476d.value.direction = .increasing := by
  decide +kernel

/-- Claim 6: Cyberbullying was found to be particularly prevalent in the forms of insults, humiliation, and digital exclusion, and it was determined to exert psychological pressure on victims at levels comparable to those of traditional bullying.

    Proved part: the paper states that students reported exposure to insults, humiliation and
    social exclusion on digital platforms. It also states that cyberbullying victims perceive
    online violence as seriously as face-to-face bullying. "Comparable psychological pressure"
    is read as this stated equal perceived seriousness.
    not stated: particularly prevalent: the paper prints no rate for any cyberbullying form, only "a significant proportion", and gives no criterion. -/
theorem W7166322672_claim_6 :
    BullyingBehaviourForm.onlineInsult ∈ R30e5900f84917b2a.value.forms ∧
    BullyingBehaviourForm.onlineHumiliation ∈ R30e5900f84917b2a.value.forms ∧
    BullyingBehaviourForm.onlineSocialExclusion ∈ R30e5900f84917b2a.value.forms ∧
    R7c837073604e4853.value.subject = .online ∧
    R7c837073604e4853.value.reference = .faceToFace ∧
    R7c837073604e4853.value.relation = .asMuchAs := by
  decide +kernel

/-- Claim 7: Regarding legal awareness, students were generally knowledgeable about the wrongfulness of bullying; however, they possessed more limited knowledge concerning the legal consequences of cyberbullying and digital crimes.

    Most students have a basic awareness of the legal consequences of bullying in general. Set
    against this, knowledge of the legal sanctions of cyberbullying and digital crimes is stated
    to be lacking. The paper's findings state the first part as awareness of the legal
    consequences of bullying, which is read here as knowledge of its wrongfulness. -/
theorem W7166322672_claim_7 :
    LegalKnowledgeTopic.legalConsequencesOfBullyingInGeneral ∈ Rd3f34c6719f963a8.value.topics ∧
    Rd3f34c6719f963a8.value.holders = .mostStudents ∧
    Rd3f34c6719f963a8.value.level = .basicAwareness ∧
    Rbde9e9bea8a2c495.value.reference = some .legalConsequencesOfBullyingInGeneral ∧
    LegalKnowledgeTopic.legalSanctionsOfCyberbullying ∈ Rbde9e9bea8a2c495.value.lowerTopics ∧
    LegalKnowledgeTopic.legalSanctionsOfDigitalCrimes ∈ Rbde9e9bea8a2c495.value.lowerTopics := by
  decide +kernel

/-- Claim 8: It was observed that as the level of legal awareness increased, students developed stronger negative attitudes toward bullying behaviors.

    The findings state that negative attitudes toward violent behaviour grow stronger as
    knowledge level increases. The discussion states the relationship of increased legal
    awareness with negative attitudes toward bullying. -/
theorem W7166322672_claim_8 :
    R5ae3dfb236aaa12a.value.predictor = some .legalAwareness ∧
    YouthViolenceVariable.negativeAttitudeTowardViolentBehaviour ∈ R5ae3dfb236aaa12a.value.outcomes ∧
    R5ae3dfb236aaa12a.value.direction = .increasing ∧
    R70f3e085f52c82d9.value.predictor = some .legalAwareness ∧
    YouthViolenceVariable.negativeAttitudeTowardBullying ∈ R70f3e085f52c82d9.value.outcomes ∧
    R70f3e085f52c82d9.value.direction = .increasing := by
  decide +kernel

/-- Claim 10: In conclusion, the study demonstrates that tendencies toward violence among young people are not limited solely to physical aggression but rather exhibit a multidimensional structure encompassing psychological, social, digital, and legal dimensions.

    Proved part: physical violence tendency is stated to be low in the majority. Risks are
    identified in anger control, threatening behaviour and exerting pressure, and verbal
    aggression is stated to be more common than physical aggression.
    not stated: multidimensional: the paper reports no analysis of the dimensional structure of violence tendency (no factor analysis or other criterion), and no legal component of violence tendency is measured. -/
theorem W7166322672_claim_10 :
    ViolenceTendencyComponent.physicalAggression ∈ R74c8963df2b6688d.value.lowInMajority ∧
    ViolenceTendencyComponent.angerControlDifficulty ∈ R74c8963df2b6688d.value.riskAreas ∧
    ViolenceTendencyComponent.threateningBehaviour ∈ R74c8963df2b6688d.value.riskAreas ∧
    ViolenceTendencyComponent.exertingPressure ∈ R74c8963df2b6688d.value.riskAreas ∧
    ViolenceTendencyComponent.verbalAggression ∈ R87e48195c4dbb405.value.moreCommon ∧
    R87e48195c4dbb405.value.lessCommon = .physicalAggression := by
  decide +kernel

end Organum
