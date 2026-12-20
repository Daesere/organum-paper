import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7136051770_intake : Intake :=
  { source := "sha256:f513bee755077a4d250443f8eed0fb7a53dfbfd8f17ee154059e661744c0dcab", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0", submitter := "organum-reader" }

/-- A subject that a factor, or a survey question, of a study of hiring is about,
    as its printed name says. It says only what the name is about, not how the
    subject was measured. -/
inductive HiringTopic where
  /-- soft skills -/
  | softSkills
  /-- behavioral traits or qualities -/
  | behavioralTraits
  /-- educational background -/
  | education
  /-- sources or channels of recruitment -/
  | recruitmentSources
  /-- emerging (upcoming) technologies -/
  | emergingTechnologies
  /-- technical competencies -/
  | technicalCompetencies
  /-- time required to fill open positions -/
  | timeToFill
  /-- senior experience requirements -/
  | seniorExperience
  /-- junior experience -/
  | juniorExperience
  /-- alternative education -/
  | alternativeEducation
  /-- traditional technologies -/
  | traditionalTechnologies
  /-- financial metrics of hiring -/
  | financialMetrics
  deriving DecidableEq

/-- The respondents of a questionnaire study: how many, which groups were sought,
    how they were chosen, who was excluded, and how the answers were collected. -/
structure QuestionnaireSample where
  /-- number of respondents -/
  respondents : Nat
  /-- the groups the study sought -/
  groups : List String
  /-- how respondents were selected -/
  sampling : String
  /-- who the paper says was excluded -/
  excluded : List String
  /-- how the answers were collected -/
  collectedWith : String

/-- One item's loading on one component, as printed in a loading table. -/
structure PrintedLoading where
  /-- the item's name as printed -/
  item : String
  /-- the loading as printed (no unit) -/
  loading : Rat

/-- One component of a factor solution: its printed name, the topics that name
    states, and the items printed under it with their loadings. -/
structure LoadingComponent where
  /-- the component's printed name -/
  label : String
  /-- the topics the printed name states -/
  topics : List HiringTopic
  /-- the items printed under it -/
  items : List PrintedLoading

/-- The rotated solution of an exploratory factor analysis: how it was obtained,
    from which respondents, and the components its loading table prints. -/
structure RotatedFactorSolution where
  /-- extraction method -/
  extraction : String
  /-- rotation method -/
  rotation : String
  /-- software used -/
  software : String
  /-- the respondents analysed -/
  sample : QuestionnaireSample
  /-- number of items entered for the printed solution; `none` if not said -/
  itemsEntered : Option Nat
  /-- the printed components, in table order -/
  components : List LoadingComponent

/-- A factor given by name only. Unlike `LoadingComponent` it carries no items
    or loadings. -/
structure NamedFactor where
  /-- the factor's printed name -/
  label : String
  /-- the topics the printed name states -/
  topics : List HiringTopic

/-- A factor model as a paper lists it: the named factors, and what the paper
    says the model is based on. Unlike `RotatedFactorSolution` it holds only the
    factors kept in the model. -/
structure NamedFactorModel where
  /-- the factors of the model, in the order listed -/
  factors : List NamedFactor
  /-- what the paper says the model is based on -/
  basis : String

/-- A survey question answered on a numbered rating scale: the topics the
    question asks about, the subjects it has rated, and the ends of the scale. -/
structure RatingScaleQuestion where
  /-- the topics the question's wording states -/
  topics : List HiringTopic
  /-- the subjects rated -/
  subjects : List String
  /-- lowest point of the scale -/
  scaleMin : Nat
  /-- what the lowest point means -/
  minMeans : String
  /-- highest point of the scale -/
  scaleMax : Nat
  /-- what the highest point means -/
  maxMeans : String

/-- What a paper reports about the suitability of its data for factor analysis
    and the variance the extracted components explain. -/
structure FactorabilityReport where
  /-- Kaiser-Meyer-Olkin value -/
  kmo : Rat
  /-- the bound printed in "p < bound" for Bartlett's test -/
  bartlettPBelow : Rat
  /-- total variance explained, in percent -/
  varianceExplainedPercent : Rat
  /-- number of components that variance refers to; `none` if not said -/
  varianceComponents : Option Nat
  /-- the respondents analysed -/
  sample : QuestionnaireSample

/-- A range of numbered components a paper excludes from its factor solution,
    with the range of loadings it gives for them and its reasons. -/
structure ComponentExclusion where
  /-- first excluded component number -/
  first : Nat
  /-- last excluded component number -/
  last : Nat
  /-- lowest loading stated for them -/
  loadingLow : Rat
  /-- highest loading stated for them -/
  loadingHigh : Rat
  /-- the reasons given -/
  reasons : List String

/-- The respondents of the pilot study. The paper says both that people involved
    in IT recruitment were sought and that participants with experience in IT
    hiring were excluded; both are kept as stated. -/
def R468bb15b865e7843 : Record QuestionnaireSample :=
  { value :=
      { respondents := 100
        groups :=
          ["IT professionals and recruiters responsible for hiring decisions in their organizations",
           "recent IT graduates actively seeking a job"]
        sampling := "purposive"
        excluded := ["participants with experience in IT hiring", "non-IT professionals"]
        collectedWith := "online questionnaire (Google Forms)" }
    intake := W7136051770_intake }

/-- Table 3: the components of the exploratory factor analysis, with the items
    and loadings printed under each. The paper does not say how many items were
    entered for this printed solution. -/
def R1e7d3f36890ed95d : Record RotatedFactorSolution :=
  { value :=
      { extraction := "Principal Component Analysis (PCA)"
        rotation := "Varimax"
        software := "SPSS"
        sample :=
          { respondents := 100
            groups :=
              ["IT professionals and recruiters responsible for hiring decisions in their organizations",
               "recent IT graduates actively seeking a job"]
            sampling := "purposive"
            excluded := ["participants with experience in IT hiring", "non-IT professionals"]
            collectedWith := "online questionnaire (Google Forms)" }
        itemsEntered := none
        components :=
          [ { label := "Soft Skills & Basic Behavioral"
              topics := [.softSkills, .behavioralTraits]
              items :=
                [ ⟨"Time Management", 0.889⟩,
                  ⟨"Problem Solving", 0.877⟩,
                  ⟨"Team Collaboration", 0.867⟩,
                  ⟨"Communication", 0.802⟩,
                  ⟨"Leadership", 0.71⟩,
                  ⟨"Adaptability", 0.549⟩ ] },
            { label := "Education & Recruitment Sources"
              topics := [.education, .recruitmentSources]
              items :=
                [ ⟨"Information Technology", 0.922⟩,
                  ⟨"Computer Science", 0.906⟩,
                  ⟨"Job portals", 0.787⟩,
                  ⟨"Employee referrals", 0.753⟩,
                  ⟨"LinkedIn/Social media", 0.652⟩ ] },
            { label := "Emerging Technologies"
              topics := [.emergingTechnologies]
              items :=
                [ ⟨"Artificial Intelligence", 0.844⟩,
                  ⟨"Machine Learning", 0.838⟩,
                  ⟨"Generative AI", 0.749⟩,
                  ⟨"Data Analytics", 0.721⟩,
                  ⟨"Python", 0.563⟩ ] },
            { label := "Time to Fill Positions"
              topics := [.timeToFill]
              items :=
                [ ⟨"Senior Level", 0.903⟩,
                  ⟨"Mid Level", 0.89⟩,
                  ⟨"Executive Level", 0.792⟩,
                  ⟨"Entry Level", 0.751⟩ ] },
            { label := "Senior Experience Requirements"
              topics := [.seniorExperience]
              items :=
                [ ⟨"Experience level 4", 0.916⟩,
                  ⟨"Experience level 3", 0.888⟩,
                  ⟨"Experience level 2", 0.604⟩ ] },
            { label := "Alternative Education"
              topics := [.alternativeEducation]
              items :=
                [ ⟨"Mathematics/Statistics", 0.885⟩,
                  ⟨"Others", 0.859⟩,
                  ⟨"Electronics/Electrical Engineering", 0.641⟩ ] },
            { label := "Behavioral Traits"
              topics := [.behavioralTraits]
              items :=
                [ ⟨"Initiative", 0.772⟩,
                  ⟨"Work Ethic", 0.662⟩,
                  ⟨"Cultural Fit", 0.619⟩ ] },
            { label := "Technical Competencies"
              topics := [.technicalCompetencies]
              items :=
                [ ⟨"Technical Others", 0.793⟩,
                  ⟨"Programming Others", 0.63⟩,
                  ⟨"DevOps", 0.534⟩,
                  ⟨"Security", 0.504⟩ ] },
            { label := "Junior Experience"
              topics := [.juniorExperience]
              items :=
                [ ⟨"Experience level 1", 0.848⟩,
                  ⟨"Experience level 2", 0.637⟩,
                  ⟨"Research findings", 0.542⟩ ] },
            { label := "Traditional Technologies"
              topics := [.traditionalTechnologies]
              items :=
                [ ⟨"Database Management", 0.661⟩,
                  ⟨"Java", 0.621⟩,
                  ⟨"Python (cross-loading)", 0.513⟩ ] },
            { label := "Financial Metrics"
              topics := [.financialMetrics]
              items :=
                [ ⟨"Annual hiring budget", 0.838⟩,
                  ⟨"Average cost per hire", 0.745⟩ ] } ] }
    intake := W7136051770_intake }

/-- The factor model the paper lists as resulting from the exploratory factor
    analysis and the component analysis that followed it. -/
def R0af7a678fa198795 : Record NamedFactorModel :=
  { value :=
      { factors :=
          [ { label := "Soft Skills & Basic Behavioral Traits"
              topics := [.softSkills, .behavioralTraits] },
            { label := "Education & Recruitment Sources"
              topics := [.education, .recruitmentSources] },
            { label := "Emerging Technologies"
              topics := [.emergingTechnologies] },
            { label := "Time to Fill Positions"
              topics := [.timeToFill] },
            { label := "Senior Experience Requirements"
              topics := [.seniorExperience] } ]
        basis := "the exploratory factor analysis and the subsequent component analysis" }
    intake := W7136051770_intake }

/-- The questionnaire's question on artificial intelligence and machine learning
    (Table 2), which asks for their importance as technical competencies. -/
def Ra45d5e6f475ddd19 : Record RatingScaleQuestion :=
  { value :=
      { topics := [.technicalCompetencies]
        subjects := ["Artificial Intelligence", "Machine Learning"]
        scaleMin := 1
        minMeans := "Not Important"
        scaleMax := 5
        maxMeans := "Crucial" }
    intake := W7136051770_intake }

/-- Sampling adequacy, Bartlett's test and total variance explained, as printed.
    The bound on p is printed as .000, and the paper does not say how many
    components the variance refers to. -/
def R1d6cefa4ddd68e7b : Record FactorabilityReport :=
  { value :=
      { kmo := 0.767
        bartlettPBelow := 0.000
        varianceExplainedPercent := 75.875
        varianceComponents := none
        sample :=
          { respondents := 100
            groups :=
              ["IT professionals and recruiters responsible for hiring decisions in their organizations",
               "recent IT graduates actively seeking a job"]
            sampling := "purposive"
            excluded := ["participants with experience in IT hiring", "non-IT professionals"]
            collectedWith := "online questionnaire (Google Forms)" } }
    intake := W7136051770_intake }

/-- The components the paper says its analysis supports excluding, with the
    loading range as the paper states it. -/
def R0a6f8427724191ac : Record ComponentExclusion :=
  { value :=
      { first := 8
        last := 11
        loadingLow := 0.504
        loadingHigh := 0.838
        reasons :=
          ["loadings consistently weaker", "too few items per component"] }
    intake := W7136051770_intake }

/-- A component covers a topic if its printed name states the topic, or if one of
    its items was rated in a question that asks about the topic. -/
def LoadingComponent.Covers (c : LoadingComponent) (qs : List RatingScaleQuestion)
    (t : HiringTopic) : Prop :=
  t ∈ c.topics ∨ ∃ i ∈ c.items, ∃ q ∈ qs, i.item ∈ q.subjects ∧ t ∈ q.topics

/-- A factor model is revealed by a factor solution if every factor of the model
    is one of the solution's components, matched by the topics their names state. -/
def NamedFactorModel.RevealedBy (m : NamedFactorModel) (s : RotatedFactorSolution) : Prop :=
  ∀ f ∈ m.factors, ∃ c ∈ s.components, c.topics = f.topics

/-- A factor model encompasses an aspect, given as the list of topics the aspect
    names, if one factor of the model is a component of the solution that covers
    all of those topics. -/
def NamedFactorModel.Encompasses (m : NamedFactorModel) (s : RotatedFactorSolution)
    (qs : List RatingScaleQuestion) (ts : List HiringTopic) : Prop :=
  ∃ f ∈ m.factors, ∃ c ∈ s.components, c.topics = f.topics ∧ ∀ t ∈ ts, c.Covers qs t

/-- An aspect is encompassed as soon as one factor's printed name states all its
    topics. -/
private theorem encompasses_of_names {m : NamedFactorModel} {s : RotatedFactorSolution}
    {qs : List RatingScaleQuestion} {ts : List HiringTopic}
    (h : ∃ f ∈ m.factors, ∃ c ∈ s.components,
      c.topics = f.topics ∧ ∀ t ∈ ts, t ∈ c.topics) :
    m.Encompasses s qs ts := by
  unfold NamedFactorModel.Encompasses
  obtain ⟨f, hf, c, hc, he, ht⟩ := h
  exact ⟨f, hf, c, hc, he, fun t h => Or.inl (ht t h)⟩

/-- What holds of two things holds of every member of the list of the two. -/
private theorem forall_mem_two {α : Type} {P : α → Prop} {a b : α}
    (ha : P a) (hb : P b) : ∀ t ∈ [a, b], P t := by
  intro t ht
  cases ht with
  | head => exact ha
  | tail _ h =>
    cases h with
    | head => exact hb
    | tail _ h' => cases h'

/-- The factor named for emerging technologies also covers technical
    competencies: its item on artificial intelligence was rated as one. -/
private theorem encompasses_emerging :
    R0af7a678fa198795.value.Encompasses R1e7d3f36890ed95d.value
      [Ra45d5e6f475ddd19.value] [.emergingTechnologies, .technicalCompetencies] := by
  unfold NamedFactorModel.Encompasses
  refine ⟨_, List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)),
    _, List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)), rfl, ?_⟩
  refine forall_mem_two ?_ ?_
  · exact Or.inl (List.Mem.head _)
  · exact Or.inr ⟨_, List.Mem.head _, _, List.Mem.head _, List.Mem.head _, List.Mem.head _⟩

/-- The claim: the exploratory factor analysis revealed a model of five factors,
    which encompasses soft skills and behavioral traits, education and recruitment
    sources, emerging technologies and competencies, and time to fill positions.
    The sentence names four aspects for five factors; the remaining factor of the
    recorded model is senior experience requirements. "Competencies" is read from
    the questionnaire, which had artificial intelligence and machine learning
    rated as technical competencies. "Key" has no test in the paper, so nothing
    is stated for it. -/
theorem W7136051770_claim :
    R0af7a678fa198795.value.factors.length = 5 ∧
    R0af7a678fa198795.value.RevealedBy R1e7d3f36890ed95d.value ∧
    R0af7a678fa198795.value.Encompasses R1e7d3f36890ed95d.value
      [Ra45d5e6f475ddd19.value] [.softSkills, .behavioralTraits] ∧
    R0af7a678fa198795.value.Encompasses R1e7d3f36890ed95d.value
      [Ra45d5e6f475ddd19.value] [.education, .recruitmentSources] ∧
    R0af7a678fa198795.value.Encompasses R1e7d3f36890ed95d.value
      [Ra45d5e6f475ddd19.value] [.emergingTechnologies, .technicalCompetencies] ∧
    R0af7a678fa198795.value.Encompasses R1e7d3f36890ed95d.value
      [Ra45d5e6f475ddd19.value] [.timeToFill] := by
  refine ⟨rfl, ?_, ?_, ?_, encompasses_emerging, ?_⟩
  · unfold NamedFactorModel.RevealedBy
    decide +kernel
  · exact encompasses_of_names (by decide +kernel)
  · exact encompasses_of_names (by decide +kernel)
  · exact encompasses_of_names (by decide +kernel)

end Organum
