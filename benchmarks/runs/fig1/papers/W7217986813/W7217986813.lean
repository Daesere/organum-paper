import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7217986813_intake : Intake :=
  { source := "sha256:fbc594d89a47cb0e493b497ac315ac14e958e28ebea7820b157ea1deaa727c45", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+39cbffa9fbca", submitter := "organum-reader" }

/-- A construct measured by a multi-item questionnaire scale in a survey study of
    online learning. It differs from the library's lamb-survival traits and retail
    pricing terms, which describe animals and markets, not students' responses. -/
inductive OnlineLearningConstruct where
  /-- the respondents' rating of online teaching. -/
  | onlineTeaching
  /-- the respondents' rating of their own achievement. -/
  | studentAchievement
  /-- readiness for online learning. -/
  | readinessForOnlineLearning
  /-- motivation. -/
  | motivation
  /-- perceived ease of use of the technology. -/
  | easeOfUse
  /-- student engagement. -/
  | studentEngagement
  deriving DecidableEq, Repr

/-- The decision a paper prints for a hypothesis it tested. -/
inductive ReportedHypothesisDecision where
  /-- printed as supported or accepted. -/
  | supported
  /-- printed as not supported or rejected. -/
  | notSupported
  deriving DecidableEq, Repr

/-- How a paper interprets a tested mediation. -/
inductive MediationInterpretation where
  /-- the paper reports partial mediation. -/
  | partialMediation
  /-- the paper reports full mediation. -/
  | fullMediation
  /-- the paper reports no mediation. -/
  | noMediation
  deriving DecidableEq, Repr

/-- How a paper reports a tested moderation. -/
inductive ModerationReport where
  /-- the paper reports that the moderator positively moderated the relationship. -/
  | positiveModeration
  /-- the paper reports that the moderator negatively moderated the relationship. -/
  | negativeModeration
  /-- the paper reports no moderation. -/
  | noModeration
  deriving DecidableEq, Repr

/-- One direct path of a partial least squares structural equation model as a paper
    prints it in a table of direct effects: the path coefficient (beta), its standard
    deviation, the bootstrap t value, the p value and the printed decision on the
    hypothesis the path tests. -/
structure PLSDirectPathResult where
  /-- the construct the path starts from. -/
  predictor : OnlineLearningConstruct
  /-- the construct the path ends at. -/
  outcome : OnlineLearningConstruct
  /-- the respondents and how they were selected. -/
  sample : String
  /-- how the figures were computed. -/
  method : String
  /-- the printed path coefficient. -/
  beta : Rat
  /-- the printed standard deviation. -/
  sd : Rat
  /-- the printed t value. -/
  tValue : Rat
  /-- the printed p value. -/
  pValue : Rat
  /-- the printed decision on the hypothesis. -/
  decision : ReportedHypothesisDecision
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A mediation result of a partial least squares structural equation model as a
    paper's text states it: the predictor, mediator and outcome, the paper's
    interpretation, and the p value the sentence attaches to it. -/
structure PLSMediationResult where
  /-- the construct the path starts from. -/
  predictor : OnlineLearningConstruct
  /-- the mediating construct. -/
  mediator : OnlineLearningConstruct
  /-- the construct the path ends at. -/
  outcome : OnlineLearningConstruct
  /-- the respondents and how they were selected. -/
  sample : String
  /-- how the figures were computed. -/
  method : String
  /-- the paper's interpretation of the mediation. -/
  interpretation : MediationInterpretation
  /-- the p value printed in parentheses in the sentence stating the mediation. -/
  pValue : Rat
  /-- where the figure sits in the paper. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A moderation result of a partial least squares structural equation model: the
    coefficient of the interaction term (printed in a column headed Original Sample),
    its t value and p value, and how the text reports the moderation. -/
structure PLSModerationResult where
  /-- the moderating construct. -/
  moderator : OnlineLearningConstruct
  /-- the construct the moderated path starts from. -/
  predictor : OnlineLearningConstruct
  /-- the construct the moderated path ends at. -/
  outcome : OnlineLearningConstruct
  /-- the respondents and how they were selected. -/
  sample : String
  /-- how the figures were computed. -/
  method : String
  /-- the printed coefficient of the interaction term. -/
  interactionCoefficient : Rat
  /-- the printed t value. -/
  tValue : Rat
  /-- the printed p value. -/
  pValue : Rat
  /-- how the text reports the moderation. -/
  reported : ModerationReport
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- Direct effect of online teaching on student achievement, from the direct-effects table. -/
def R4e569c9eac626cd6 : Record PLSDirectPathResult :=
  { value :=
      { predictor := .onlineTeaching, outcome := .studentAchievement,
        sample := "MBA students enrolled in universities in China; complete questionnaires only; simple random sampling as the paper states",
        method := "partial least squares structural equation modelling in Smart PLS, bootstrapping",
        beta := 0.222, sd := 0.042, tValue := 5.328, pValue := 0.000,
        decision := .supported,
        source := "this paper, computed by the authors" },
    intake := W7217986813_intake }

/-- Mediation by readiness for online learning of online teaching on student achievement, as the text states it. -/
def R901fefe6e2225612 : Record PLSMediationResult :=
  { value :=
      { predictor := .onlineTeaching, mediator := .readinessForOnlineLearning,
        outcome := .studentAchievement,
        sample := "MBA students enrolled in universities in China; complete questionnaires only; simple random sampling as the paper states",
        method := "partial least squares structural equation modelling in Smart PLS, bootstrapping",
        interpretation := .partialMediation, pValue := 0.045,
        placement := "text sentence on the indirect-effects table; whether the p value is that of the indirect effect is not stated in the sentence",
        source := "this paper, computed by the authors" },
    intake := W7217986813_intake }

/-- Mediation by motivation of online teaching on student achievement, as the text states it. -/
def Rf5faf8accb98085c : Record PLSMediationResult :=
  { value :=
      { predictor := .onlineTeaching, mediator := .motivation,
        outcome := .studentAchievement,
        sample := "MBA students enrolled in universities in China; complete questionnaires only; simple random sampling as the paper states",
        method := "partial least squares structural equation modelling in Smart PLS, bootstrapping",
        interpretation := .partialMediation, pValue := 0.001,
        placement := "text sentence on the indirect-effects table; whether the p value is that of the indirect effect is not stated in the sentence",
        source := "this paper, computed by the authors" },
    intake := W7217986813_intake }

/-- Mediation by ease of use of online teaching on student achievement, as the text states it. -/
def Rf9614ac861cb5e58 : Record PLSMediationResult :=
  { value :=
      { predictor := .onlineTeaching, mediator := .easeOfUse,
        outcome := .studentAchievement,
        sample := "MBA students enrolled in universities in China; complete questionnaires only; simple random sampling as the paper states",
        method := "partial least squares structural equation modelling in Smart PLS, bootstrapping",
        interpretation := .partialMediation, pValue := 0.015,
        placement := "text sentence on the indirect-effects table; whether the p value is that of the indirect effect is not stated in the sentence",
        source := "this paper, computed by the authors" },
    intake := W7217986813_intake }

/-- Moderation by student engagement of online teaching on student achievement. -/
def R50e9bf38c32878c6 : Record PLSModerationResult :=
  { value :=
      { moderator := .studentEngagement, predictor := .onlineTeaching,
        outcome := .studentAchievement,
        sample := "MBA students enrolled in universities in China; complete questionnaires only; simple random sampling as the paper states",
        method := "partial least squares structural equation modelling in Smart PLS, interaction term of online teaching and student engagement, bootstrapping",
        interactionCoefficient := 0.082, tValue := 2.901, pValue := 0.002,
        reported := .positiveModeration,
        source := "this paper, computed by the authors" },
    intake := W7217986813_intake }

/-- Claim 1: The findings of data showed that online teaching has a significant effect on student achievement.

    The paper's test of significance is its decision from the bootstrap t and p values
    ("This study looked at “T” and “p” values to determine whether or not to accept or
    reject the hypotheses"). The direct path from online teaching to student
    achievement is printed with the decision Supported. -/
theorem W7217986813_claim_1 :
    R4e569c9eac626cd6.value.predictor = .onlineTeaching ∧
    R4e569c9eac626cd6.value.outcome = .studentAchievement ∧
    R4e569c9eac626cd6.value.decision = .supported := by
  decide +kernel

/-- Claim 2: Furthermore, readiness for online learning, motivation and ease of use significantly mediates the relationship between online teaching and student achievement.

    For each of the three mediators, the path runs from online teaching to student
    achievement and the paper's interpretation, stated with its p value, is a
    mediation (it reports partial mediation in each case). -/
theorem W7217986813_claim_2 :
    R901fefe6e2225612.value.mediator = .readinessForOnlineLearning ∧
    R901fefe6e2225612.value.predictor = .onlineTeaching ∧
    R901fefe6e2225612.value.outcome = .studentAchievement ∧
    R901fefe6e2225612.value.interpretation ≠ .noMediation ∧
    Rf5faf8accb98085c.value.mediator = .motivation ∧
    Rf5faf8accb98085c.value.predictor = .onlineTeaching ∧
    Rf5faf8accb98085c.value.outcome = .studentAchievement ∧
    Rf5faf8accb98085c.value.interpretation ≠ .noMediation ∧
    Rf9614ac861cb5e58.value.mediator = .easeOfUse ∧
    Rf9614ac861cb5e58.value.predictor = .onlineTeaching ∧
    Rf9614ac861cb5e58.value.outcome = .studentAchievement ∧
    Rf9614ac861cb5e58.value.interpretation ≠ .noMediation := by
  decide +kernel

/-- Claim 3: Student engagement also moderated the relationship between online teaching and student achievement.

    The moderation result for student engagement on the path from online teaching to
    student achievement is reported, from its t and p values, as a moderation. -/
theorem W7217986813_claim_3 :
    R50e9bf38c32878c6.value.moderator = .studentEngagement ∧
    R50e9bf38c32878c6.value.predictor = .onlineTeaching ∧
    R50e9bf38c32878c6.value.outcome = .studentAchievement ∧
    R50e9bf38c32878c6.value.reported ≠ .noModeration := by
  decide +kernel

end Organum
