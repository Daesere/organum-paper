import Organum.Core

/-!
# W3214805603

Satisfaction (FS-ICU-24) and ways of coping with stress among 245 relatives of
intensive care patients: the six reported score means with their standard
deviations.
-/

namespace Organum

/-- how this file came in. -/
def W3214805603_intake : Intake :=
  { source := "sha256:c36bfed27a6ef8cb82fc318a39b18c07f8260f12f12eb31884c9a2a87fcc18b1", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0", submitter := "organum-reader" }

/-- a day of the calendar, as a paper gives it: year, month, day. -/
structure CalendarDay where
  year  : Nat
  month : Nat
  day   : Nat

/-- one phase of collecting data from participants: how it was done, its first
    and last day, how many participants it gave, and the reason stated for
    doing it this way. `none` means the paper does not say. -/
structure CollectionPhase where
  mode         : String
  first        : Option CalendarDay
  last         : Option CalendarDay
  participants : Option Nat
  reason       : Option String

/-- the people a survey collected data from: who they are, where, the study
    design, the period, how many took part, the criteria for taking part, how
    those asked were picked among the eligible (`none`: not stated), and the
    phases of data collection. Unlike a population, it is only the people
    who were actually surveyed. -/
structure SurveyedGroup where
  people      : String
  setting     : String
  design      : String
  first       : CalendarDay
  last        : CalendarDay
  size        : Nat
  criteria    : List String
  howSelected : Option String
  phases      : List CollectionPhase

/-- the numbered answers a questionnaire item allows: the lowest and highest
    number, each with the meaning of its label. -/
structure AnswerRange where
  lowest         : Nat
  lowestMeaning  : String
  highest        : Nat
  highestMeaning : String

/-- a score obtained from a questionnaire: the questionnaire, the version used,
    the subscale (`none`: the questionnaire as a whole), the numbers of the
    items that belong to it, the answers allowed, how answers are turned into
    the score (`none`: not stated), the lowest and highest score possible
    (`none`: not stated), and what a higher score is said to mean. It describes
    the score itself, not any value observed for it. -/
structure QuestionnaireScore where
  questionnaire : String
  version       : String
  subscale      : Option String
  items         : List Nat
  answers       : AnswerRange
  scoring       : Option String
  possible      : Option (Rat × Rat)
  higherMeans   : String

/-- a number as printed: its value and how many decimals were printed.
    Unlike a bare `Rat`, it keeps 2.1 apart from 2.10. -/
structure PrintedNumber where
  value    : Rat
  decimals : Nat

/-- where a reported value comes from: the paper's own data, with the place in
    the paper, or a work the paper cites. -/
inductive ValueOrigin where
  | thisPaper (place : String)
  | citedWork (reference : String)

/-- the mean and standard deviation of a questionnaire score over a surveyed
    group, in points of that score. `analysed` is the number of people whose
    scores entered the mean and `software` the program used; `none` means the
    paper does not say. It describes the group surveyed and is not an estimate
    for a wider population. -/
structure ScoreMeanSD where
  group    : SurveyedGroup
  score    : QuestionnaireScore
  mean     : PrintedNumber
  sd       : PrintedNumber
  analysed : Option Nat
  software : Option String
  origin   : ValueOrigin

/-- the summary `s` is about the score `q` in the group `g`, and gives mean `m`
    and standard deviation `d`. -/
def ScoreMeanSD.Gives (s : ScoreMeanSD) (g : SurveyedGroup)
    (q : QuestionnaireScore) (m d : Rat) : Prop :=
  s.group = g ∧ s.score = q ∧ s.mean.value = m ∧ s.sd.value = d

/-- the 245 relatives of intensive care patients surveyed in this paper. -/
def icuRelativesTekirdag2020 : SurveyedGroup :=
  { people := "relatives of patients admitted to intensive care units"
    setting := "third-level intensive care units (anaesthesia and reanimation, isolation, coronary, cardiovascular surgery and general) of a district state hospital in Tekirdağ province, Türkiye"
    design := "descriptive and cross-sectional"
    first := ⟨2020, 2, 10⟩
    last := ⟨2020, 9, 30⟩
    size := 245
    criteria :=
      [ "aged 18 or over",
        "cognitively able to answer the data collection tools",
        "has a patient who has been in the intensive care unit for 48 hours or more",
        "has visited the patient at least twice",
        "no visual, hearing or cognitive impairment",
        "volunteers to take part",
        "has not received a psychiatric diagnosis" ]
    howSelected := none
    phases :=
      [ { mode := "face-to-face interview"
          first := some ⟨2020, 2, 10⟩
          last := some ⟨2020, 3, 10⟩
          participants := some 90
          reason := none },
        { mode := "online questionnaire form sent to the relatives to fill in"
          first := none
          last := none
          participants := none
          reason := some "visitors were restricted because of the COVID-19 pandemic" } ] }

/-- the answers allowed by the items of the FS-ICU-24, as the paper gives them. -/
def fsIcu24Answers : AnswerRange :=
  { lowest := 1, lowestMeaning := "poor", highest := 5, highestMeaning := "not stated" }

/-- the total score of the 24-item Family Satisfaction in the Intensive Care
    Unit questionnaire, as this paper describes it. The paper does not say how
    answers from 1 to 5 become a score from 0 to 100. -/
def fsIcu24Total : QuestionnaireScore :=
  { questionnaire := "Family Satisfaction in the Intensive Care Unit (FS-ICU-24)"
    version := "developed by Heyland and Tranmer (2001) with 34 items, shortened to 24 items by Wall et al. (2007), Turkish validity and reliability by Taştan et al. (2014)"
    subscale := none
    items := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]
    answers := fsIcu24Answers
    scoring := none
    possible := some (0, 100)
    higherMeans := "a higher level of satisfaction" }

/-- a subscale score of the 30-item Ways of Coping with Stress Inventory in
    Turkish, as this paper describes it, given the subscale's name, its items
    and its possible range. The paper does not say how answers are combined. -/
def copingInventorySubscale (name : String) (items : List Nat)
    (possible : Option (Rat × Rat)) : QuestionnaireScore :=
  { questionnaire := "Ways of Coping with Stress Inventory (WCSI), 30 items"
    version := "developed by Folkman and Lazarus (1980), Turkish validity and reliability by Şahin and Durak (1995)"
    subscale := some name
    items := items
    answers :=
      { lowest := 1, lowestMeaning := "not suitable at all",
        highest := 4, highestMeaning := "very suitable" }
    scoring := none
    possible := possible
    higherMeans := "the person uses this way of coping with stress more" }

/-- the self-confident approach subscale of the coping inventory. -/
def copingSelfConfident : QuestionnaireScore :=
  copingInventorySubscale "self-confident approach" [8, 10, 14, 16, 20, 23, 26] (some (7, 28))

/-- the optimistic approach subscale of the coping inventory. -/
def copingOptimistic : QuestionnaireScore :=
  copingInventorySubscale "optimistic approach" [2, 4, 6, 12, 18] (some (5, 20))

/-- the helpless approach subscale of the coping inventory. -/
def copingHelpless : QuestionnaireScore :=
  copingInventorySubscale "helpless approach" [3, 7, 11, 19, 22, 25, 27, 28] (some (8, 32))

/-- the submissive approach subscale of the coping inventory. -/
def copingSubmissive : QuestionnaireScore :=
  copingInventorySubscale "submissive approach" [5, 13, 15, 17, 21, 24] (some (6, 24))

/-- the seeking social support subscale of the coping inventory. The paper
    gives no possible range for it. -/
def copingSocialSupport : QuestionnaireScore :=
  copingInventorySubscale "seeking social support" [1, 9, 29, 30] none

/-- FS-ICU-24 total score of the surveyed relatives: 60.75 ± 18.98. -/
def R932392b2c13d60b4 : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := fsIcu24Total
        mean := ⟨60.75, 2⟩
        sd := ⟨18.98, 2⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract, Results text and Table 3" }
    intake := W3214805603_intake }

/-- self-confident approach score of the surveyed relatives: 22.89 ± 3.47. -/
def R3291fdce1e1268c6 : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := copingSelfConfident
        mean := ⟨22.89, 2⟩
        sd := ⟨3.47, 2⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract, Results text and Table 3" }
    intake := W3214805603_intake }

/-- optimistic approach score of the surveyed relatives: 16.13 ± 2.67. -/
def R383284a788e1c2cc : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := copingOptimistic
        mean := ⟨16.13, 2⟩
        sd := ⟨2.67, 2⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract, Results text and Table 3" }
    intake := W3214805603_intake }

/-- helpless approach score of the surveyed relatives: 22.36 ± 5.92. -/
def R7e96c31235488a41 : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := copingHelpless
        mean := ⟨22.36, 2⟩
        sd := ⟨5.92, 2⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract, Results text and Table 3" }
    intake := W3214805603_intake }

/-- submissive approach score of the surveyed relatives: 16.59 ± 4.83. -/
def R86fef4ad2c112db6 : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := copingSubmissive
        mean := ⟨16.59, 2⟩
        sd := ⟨4.83, 2⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract, Results text and Table 3" }
    intake := W3214805603_intake }

/-- seeking social support score of the surveyed relatives: 12.56 ± 2.1. -/
def Re5a4323f1cc52bd4 : Record ScoreMeanSD :=
  { value :=
      { group := icuRelativesTekirdag2020
        score := copingSocialSupport
        mean := ⟨12.56, 2⟩
        sd := ⟨2.1, 1⟩
        analysed := none
        software := some "SPSS 25"
        origin := .thisPaper "abstract and Results text; the Results text points to Table 3, whose text has no row for this subscale" }
    intake := W3214805603_intake }

/-- the paper's highestMeaning. -/
def paperHighestMeaning : String := "excellent"

/-- the claim: among the participants the mean ± standard deviation was
    60.75 ± 18.98 for the FS-ICU-24, 22.89 ± 3.47 for the self-confident
    approach, 16.13 ± 2.67 for the optimistic approach, 22.36 ± 5.92 for the
    helpless approach, 16.59 ± 4.83 for the submissive approach and
    12.56 ± 2.1 for seeking social support. -/
theorem W3214805603_claim :
    (R932392b2c13d60b4.value.Gives icuRelativesTekirdag2020 fsIcu24Total 60.75 18.98 ∧
    R3291fdce1e1268c6.value.Gives icuRelativesTekirdag2020 copingSelfConfident 22.89 3.47 ∧
    R383284a788e1c2cc.value.Gives icuRelativesTekirdag2020 copingOptimistic 16.13 2.67 ∧
    R7e96c31235488a41.value.Gives icuRelativesTekirdag2020 copingHelpless 22.36 5.92 ∧
    R86fef4ad2c112db6.value.Gives icuRelativesTekirdag2020 copingSubmissive 16.59 4.83 ∧
    Re5a4323f1cc52bd4.value.Gives icuRelativesTekirdag2020 copingSocialSupport 12.56 2.1) ∧
    paperHighestMeaning = "excellent" :=
  ⟨(⟨⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩,
   ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩⟩), rfl⟩

end Organum
