import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3012239177_intake : Intake :=
  { source := "sha256:0d4f3fb4822444314f3a224deb11a235224608e32ad5d1f2fed121a72e6532ea", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- The number of participants a study reports for its study group, with who they were.
    This is a head count of a sample. It is not a mean or a score. -/
structure StudyGroupSize where
  /-- who the participants were -/
  group : String
  /-- how many there were, as stated -/
  count : Nat
  /-- where the number comes from -/
  source : String

/-- One group's mean score on a test taken at two points of a course, as a study reports it.
    The relative increase is the percentage the paper states. Scale maximum, number of test
    takers and any significance test are left unknown (`none`) when the paper does not state them. -/
structure PrePostMeanScores where
  /-- what the test measured and how it was given -/
  test : String
  /-- who took the test -/
  group : String
  /-- when the first test was taken -/
  firstOccasion : String
  /-- when the second test was taken -/
  secondOccasion : String
  /-- what the group went through between the two tests -/
  intervention : String
  /-- the mean score on the first test -/
  firstMean : Rat
  /-- the mean score on the second test -/
  secondMean : Rat
  /-- the relative increase of the mean as stated, in percent -/
  statedIncreasePercent : Rat
  /-- how many students took both tests, if stated -/
  testTakers : Option Nat
  /-- the maximum possible score, if stated -/
  scaleMaximum : Option Rat
  /-- the statistical test behind any claim of significance, if stated -/
  significanceTest : Option String
  /-- whether the design has a comparison group -/
  comparisonGroup : Option String
  /-- where the numbers come from -/
  source : String

/-- One item of a rating-scale questionnaire with the mean and standard deviation of the
    responses, as reported. -/
structure LikertItemSummary where
  /-- the dimension the item belongs to -/
  dimension : String
  /-- the item's wording as printed -/
  statement : String
  /-- the reported mean rating -/
  mean : Rat
  /-- the reported standard deviation of ratings (whether sample or population is not stated) -/
  standardDeviation : Rat

/-- A rating-scale questionnaire's reported results: who it went to, its scale, and the
    per-item means and standard deviations. The number of actual respondents is unknown
    (`none`) when the paper does not state it. -/
structure LikertQuestionnaireResults where
  /-- what the questionnaire asked about -/
  topic : String
  /-- how many students it was given to -/
  administeredTo : Nat
  /-- how many students answered, if stated -/
  respondents : Option Nat
  /-- the rating scale as described -/
  scale : String
  /-- when it was completed -/
  timing : String
  /-- the per-item results -/
  items : List LikertItemSummary
  /-- where the numbers come from -/
  source : String

/-- The study group of the course "Learning English through News". -/
def R1c680e199db681fd : Record StudyGroupSize :=
  { value :=
      { group := "students of the public elective course Learning English through News at the University of Science and Technology Beijing (research objects)"
        count := 62
        source := "this paper" }
    intake := W3012239177_intake }

/-- The mean news-listening test score, first week versus 16th week of the course. -/
def R664be98eee51e0e9 : Record PrePostMeanScores :=
  { value :=
      { test := "news listening test, mainly medium and short length news listening"
        group := "students of the elective course Learning English through News"
        firstOccasion := "first week of the course, after the introduction to the course"
        secondOccasion := "16th week of the course"
        intervention := "one semester of VR-based blended flipped classroom teaching"
        firstMean := (76.43 : Rat)
        secondMean := (88.12 : Rat)
        statedIncreasePercent := (15.3 : Rat)
        testTakers := none
        scaleMaximum := none
        significanceTest := none
        comparisonGroup := none
        source := "this paper" }
    intake := W3012239177_intake }

/-- The course satisfaction questionnaire (Table I). -/
def Rd32d7a7803c33fb7 : Record LikertQuestionnaireResults :=
  { value :=
      { topic := "course satisfaction with the Learning English through News course"
        administeredTo := 62
        respondents := none
        scale := "five points refer to very satisfied, four points satisfied, three points general satisfied, two points dissatisfied, one point very dissatisfied"
        timing := "16th week of the course"
        items :=
          [ { dimension := "teaching mode", statement := "This model is conducive to acquiring and expanding learning resources", mean := (4.15 : Rat), standardDeviation := (0.61 : Rat) },
            { dimension := "teaching mode", statement := "This model is conducive to personalized learning", mean := (4.24 : Rat), standardDeviation := (0.76 : Rat) },
            { dimension := "teaching mode", statement := "This model is conducive to effective use of time", mean := (4.09 : Rat), standardDeviation := (0.82 : Rat) },
            { dimension := "teaching mode", statement := "This model is conducive to the cultivation of language skills", mean := (4.21 : Rat), standardDeviation := (0.47 : Rat) },
            { dimension := "teaching content", statement := "The difficulty of teaching content is appropriate", mean := (4.22 : Rat), standardDeviation := (0.66 : Rat) },
            { dimension := "teaching content", statement := "The teaching content features high applicability", mean := (4.36 : Rat), standardDeviation := (0.51 : Rat) },
            { dimension := "teaching content", statement := "The teaching content is novel and interesting", mean := (4.45 : Rat), standardDeviation := (0.48 : Rat) },
            { dimension := "teaching content", statement := "The teaching content is thoughtful and humanistic", mean := (4.21 : Rat), standardDeviation := (0.71 : Rat) },
            { dimension := "teaching content", statement := "Teaching activities vary in form", mean := (4.16 : Rat), standardDeviation := (0.59 : Rat) },
            { dimension := "interactive feedback", statement := "Teacher’s feedback is in time; teachers and students have a lot of interaction", mean := (4.01 : Rat), standardDeviation := (0.77 : Rat) },
            { dimension := "interactive feedback", statement := "Have more Interaction with peers", mean := (4.13 : Rat), standardDeviation := (0.65 : Rat) },
            { dimension := "learning effect", statement := "language knowledge has increased", mean := (4.16 : Rat), standardDeviation := (0.54 : Rat) },
            { dimension := "learning effect", statement := "Language skills has enhanced", mean := (4.27 : Rat), standardDeviation := (0.45 : Rat) },
            { dimension := "learning effect", statement := "Self-learning has enhanced", mean := (4.25 : Rat), standardDeviation := (0.79 : Rat) },
            { dimension := "learning effect", statement := "Critical thinking and analytical ability has enhanced", mean := (3.87 : Rat), standardDeviation := (0.83 : Rat) } ]
        source := "this paper, Table I" }
    intake := W3012239177_intake }

/-- Claim 1: The results showed that this model achieved good teaching effects and had a guiding significance in advancing educational informatization both to improve students’ overall cultural accomplishments and to meet the requirements of national, social and personal developments.

    Proved part: the mean news-listening score of the course's students rose from the
    first-week test to the 16th-week test.
    not stated: good: the paper gives no criterion (threshold, comparison group or reference standard) for when a teaching effect counts as good
    not stated: guiding significance: the paper gives no test or measurement of guiding significance for educational informatization
    not stated: overall cultural accomplishments: the paper reports no measurement of students' cultural accomplishments
    not stated: requirements of national, social and personal developments: the paper does not print these requirements or test the model against them -/
theorem W3012239177_claim_1 :
    R664be98eee51e0e9.value.firstMean < R664be98eee51e0e9.value.secondMean := by
  decide +kernel

end Organum
