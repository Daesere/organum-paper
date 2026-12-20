import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W7136051770_intake : Intake :=
  { source := "sha256:f513bee755077a4d250443f8eed0fb7a53dfbfd8f17ee154059e661744c0dcab", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+56950a17c932", submitter := "organum-reader" }

/-- the two kinds of factor analysis: exploratory, which looks for a factor
    structure in the data, and confirmatory, which tests one fixed beforehand. -/
inductive FactorAnalysisKind where
  | exploratory
  | confirmatory
  deriving DecidableEq, Repr

/-- what a group of questionnaire items about hiring measures. The word names the
    construct; the name a source prints for it is kept beside it, in
    `ExtractedComponent.label` or `NamedFactor.label`. -/
inductive HiringConstruct where
  /-- soft skills together with basic behavioral traits, such as communication,
      leadership and adaptability -/
  | softSkillsAndBehavior
  /-- fields of education together with the channels through which people are recruited -/
  | educationAndRecruitmentSources
  /-- competence in emerging technologies, such as artificial intelligence and data analytics -/
  | emergingTechnologies
  /-- time required to fill open positions, by level of the position -/
  | timeToFillPositions
  /-- experience required at the senior levels -/
  | seniorExperience
  /-- fields of education other than computing -/
  | alternativeEducation
  /-- behavioral traits taken apart from soft skills, such as initiative and work ethic -/
  | separateBehavioralTraits
  /-- technical competencies not tied to emerging technologies, such as security -/
  | otherTechnicalCompetencies
  /-- experience required at the junior levels -/
  | juniorExperience
  /-- long-established technologies, such as database management -/
  | traditionalTechnologies
  /-- money spent on hiring -/
  | financialMetrics
  deriving DecidableEq, Repr

/-- the loading of one questionnaire item on a component; `item` is the name the
    source prints for the item. -/
structure ItemLoading where
  item    : String
  loading : Rat

/-- one component found by a factor analysis: the construct it stands for, the
    name the source prints for it, and the loadings of its items. -/
structure ExtractedComponent (κ : Type) where
  construct : κ
  label     : String
  loadings  : List ItemLoading

/-- the components a factor analysis found in a set of answers, with how the
    analysis was done and whose answers they were. Unlike `FactorModel`, it holds
    all components listed, retained or not. -/
structure FactorExtraction (κ : Type) where
  analysis    : FactorAnalysisKind
  extraction  : String
  rotation    : String
  software    : String
  instrument  : String
  respondents : Nat
  sampling    : String
  components  : List (ExtractedComponent κ)
  source      : StatedSource

/-- how a source describes the weight of the aspects a model captures. -/
inductive AspectStanding where
  | key
  | main
  | important
  | notDescribed
  deriving DecidableEq, Repr

/-- the descriptions that present aspects as key ones: the words key, main and
    important, but not the absence of a description. -/
def AspectStanding.isKey : AspectStanding → Bool
  | .key          => true
  | .main         => true
  | .important    => true
  | .notDescribed => false

/-- one factor of a factor model: the construct it stands for and the name the
    source prints for it. Unlike `ExtractedComponent`, it carries no loadings. -/
structure NamedFactor (κ : Type) where
  construct : κ
  label     : String

/-- a factor model as a source describes it: the number of factors it states, the
    factors it names, where the model comes from, how the factors were selected,
    and how the aspects they capture are described. Unlike `FactorExtraction`, it
    holds only the factors kept in the model. -/
structure FactorModel (κ : Type) where
  statedNumber : Nat
  factors      : List (NamedFactor κ)
  basis        : String
  selection    : String
  standing     : AspectStanding
  aspectsOf    : String
  source       : StatedSource

/-- the number written out in words as five. -/
def fiveInWords : Nat := 5

/-- the components and loadings found by the exploratory factor analysis of the
    pilot questionnaire, as tabulated. -/
def Rb8341fadf2852aa0 : Record (FactorExtraction HiringConstruct) :=
  { value :=
      { analysis := .exploratory
        extraction := "principal component analysis"
        rotation := "Varimax"
        software := "SPSS"
        instrument := "pilot questionnaire on hiring in the IT industry, answered on a Likert scale"
        respondents := 100
        sampling := "purposive sample of people involved in IT recruitment and of recent IT graduates seeking a job; the paper also says that participants with experience in IT hiring and non-IT professionals were excluded"
        components :=
          [ { construct := .softSkillsAndBehavior
              label := "Soft Skills & Basic Behavioral"
              loadings :=
                [ ⟨"Time Management", 0.889⟩,
                  ⟨"Problem Solving", 0.877⟩,
                  ⟨"Team Collaboration", 0.867⟩,
                  ⟨"Communication", 0.802⟩,
                  ⟨"Leadership", 0.71⟩,
                  ⟨"Adaptability", 0.549⟩ ] },
            { construct := .educationAndRecruitmentSources
              label := "Education & Recruitment Sources"
              loadings :=
                [ ⟨"Information Technology", 0.922⟩,
                  ⟨"Computer Science", 0.906⟩,
                  ⟨"Job portals", 0.787⟩,
                  ⟨"Employee referrals", 0.753⟩,
                  ⟨"LinkedIn/Social media", 0.652⟩ ] },
            { construct := .emergingTechnologies
              label := "Emerging Technologies"
              loadings :=
                [ ⟨"Artificial Intelligence", 0.844⟩,
                  ⟨"Machine Learning", 0.838⟩,
                  ⟨"Generative AI", 0.749⟩,
                  ⟨"Data Analytics", 0.721⟩,
                  ⟨"Python", 0.563⟩ ] },
            { construct := .timeToFillPositions
              label := "Time to Fill Positions"
              loadings :=
                [ ⟨"Senior Level", 0.903⟩,
                  ⟨"Mid Level", 0.89⟩,
                  ⟨"Executive Level", 0.792⟩,
                  ⟨"Entry Level", 0.751⟩ ] },
            { construct := .seniorExperience
              label := "Senior Experience Requirements"
              loadings :=
                [ ⟨"Experience level 4", 0.916⟩,
                  ⟨"Experience level 3", 0.888⟩,
                  ⟨"Experience level 2", 0.604⟩ ] },
            { construct := .alternativeEducation
              label := "Alternative Education"
              loadings :=
                [ ⟨"Mathematics/Statistics", 0.885⟩,
                  ⟨"Others", 0.859⟩,
                  ⟨"Electronics/Electrical Engineering", 0.641⟩ ] },
            { construct := .separateBehavioralTraits
              label := "Behavioral Traits"
              loadings :=
                [ ⟨"Initiative", 0.772⟩,
                  ⟨"Work Ethic", 0.662⟩,
                  ⟨"Cultural Fit", 0.619⟩ ] },
            { construct := .otherTechnicalCompetencies
              label := "Technical Competencies"
              loadings :=
                [ ⟨"Technical Others", 0.793⟩,
                  ⟨"Programming Others", 0.63⟩,
                  ⟨"DevOps", 0.534⟩,
                  ⟨"Security", 0.504⟩ ] },
            { construct := .juniorExperience
              label := "Junior Experience"
              loadings :=
                [ ⟨"Experience level 1", 0.848⟩,
                  ⟨"Experience level 2", 0.637⟩,
                  ⟨"Research findings", 0.542⟩ ] },
            { construct := .traditionalTechnologies
              label := "Traditional Technologies"
              loadings :=
                [ ⟨"Database Management", 0.661⟩,
                  ⟨"Java", 0.621⟩,
                  ⟨"Python (cross-loading)", 0.513⟩ ] },
            { construct := .financialMetrics
              label := "Financial Metrics"
              loadings :=
                [ ⟨"Annual hiring budget", 0.838⟩,
                  ⟨"Average cost per hire", 0.745⟩ ] } ]
        source :=
          { place := "table of component loadings from the exploratory factor analysis"
            cited := []
            obtained := "computed in this study from the answers to the pilot survey" } }
    intake := W7136051770_intake }

/-- the five-component structure retained from the exploratory factor analysis, as
    described in the section on that analysis. Its short names are matched to the
    components of the table of loadings. -/
def R639519e27d89f46f : Record (FactorModel HiringConstruct) :=
  { value :=
      { statedNumber := fiveInWords
        factors :=
          [ ⟨.softSkillsAndBehavior, "soft skills"⟩,
            ⟨.educationAndRecruitmentSources, "education requirements"⟩,
            ⟨.emergingTechnologies, "emerging technologies"⟩,
            ⟨.timeToFillPositions, "position timing"⟩,
            ⟨.seniorExperience, "experience levels"⟩ ]
        basis := "structure retained from the exploratory factor analysis"
        selection := "the components numbered eight to eleven were excluded for weaker loadings and too few items, and single-item components were removed; no specific reason is given for leaving out the components on alternative education and on separate behavioral traits"
        standing := .key
        aspectsOf := "IT hiring practices"
        source :=
          { place := "section on the exploratory factor analysis, paragraphs on exclusion, statistical strength and theoretical coherence"
            cited := [12]
            obtained := "the authors' description of their own result, with a citation at the end of the passage" } }
    intake := W7136051770_intake }

/-- the five-factor model taken from the exploratory analysis into the
    confirmatory factor analysis, as described in the section on the latter. -/
def R4d2ef8580f3f5b56 : Record (FactorModel HiringConstruct) :=
  { value :=
      { statedNumber := fiveInWords
        factors :=
          [ ⟨.softSkillsAndBehavior, "Soft Skills & Basic Behavioral Traits"⟩,
            ⟨.educationAndRecruitmentSources, "Education & Recruitment Sources"⟩,
            ⟨.emergingTechnologies, "Emerging Technologies"⟩,
            ⟨.timeToFillPositions, "Time to Fill Positions"⟩,
            ⟨.seniorExperience, "Senior Experience Requirements"⟩ ]
        basis := "the exploratory factor analysis and the subsequent component analysis"
        selection := "by factor loadings from the exploratory factor analysis and theoretical validity"
        standing := .main
        aspectsOf := "the questionnaire"
        source :=
          { place := "section on the confirmatory factor analysis"
            cited := []
            obtained := "the authors' description of the model they tested in AMOS" } }
    intake := W7136051770_intake }

/-- the five-factor model as described in the discussion. -/
def R313d1abfbdaf8890 : Record (FactorModel HiringConstruct) :=
  { value :=
      { statedNumber := fiveInWords
        factors :=
          [ ⟨.softSkillsAndBehavior, "soft skills"⟩,
            ⟨.educationAndRecruitmentSources, "education and recruitment sources"⟩,
            ⟨.emergingTechnologies, "emerging technologies"⟩,
            ⟨.timeToFillPositions, "time to fill positions"⟩,
            ⟨.seniorExperience, "senior experience requirements"⟩ ]
        basis := "the questionnaire is said to be scaled down on the basis of the exploratory and confirmatory factor analyses"
        selection := "not stated in this passage"
        standing := .important
        aspectsOf := "IT hiring practices"
        source :=
          { place := "discussion"
            cited := []
            obtained := "the authors' summary of their own result" } }
    intake := W7136051770_intake }

/-- an exploratory factor analysis reveals a factor model: every factor of the
    model is one of the components the analysis found. It does not say that every
    component found is in the model. -/
def FactorExtraction.Reveals {κ : Type} [DecidableEq κ]
    (e : FactorExtraction κ) (m : FactorModel κ) : Prop :=
  e.analysis = .exploratory ∧
    m.factors.all (fun f => e.components.any (fun c => decide (c.construct = f.construct))) = true

/-- a factor model has `n` factors: the source states that number and names that many. -/
def FactorModel.HasFactors {κ : Type} (m : FactorModel κ) (n : Nat) : Prop :=
  m.statedNumber = n ∧ m.factors.length = n

/-- a factor model encompasses the given aspects as key ones: each is a factor of
    the model, and the source describes what the factors capture as key. It does
    not say that the model has no other factors. -/
def FactorModel.EncompassesKey {κ : Type} [DecidableEq κ]
    (m : FactorModel κ) (aspects : List κ) : Prop :=
  m.standing.isKey = true ∧
    aspects.all (fun a => m.factors.any (fun f => decide (f.construct = a))) = true

/-- an exploratory factor analysis reveals a model with `n` factors that
    encompasses the given key aspects. -/
def RevealsModelOf {κ : Type} [DecidableEq κ] (e : FactorExtraction κ)
    (m : FactorModel κ) (n : Nat) (aspects : List κ) : Prop :=
  e.Reveals m ∧ m.HasFactors n ∧ m.EncompassesKey aspects

/-- EFA revealed a five-factor model encompassing key aspects of hiring prediction,
    namely soft skills and behavioral traits, education and recruitment sources,
    emerging technologies and competencies, and time required to fill open
    positions. Stated for the model as described in each of the three places. -/
theorem W7136051770_claim :
    RevealsModelOf Rb8341fadf2852aa0.value R639519e27d89f46f.value 5
      [HiringConstruct.softSkillsAndBehavior, HiringConstruct.educationAndRecruitmentSources,
       HiringConstruct.emergingTechnologies, HiringConstruct.timeToFillPositions] ∧
    RevealsModelOf Rb8341fadf2852aa0.value R4d2ef8580f3f5b56.value 5
      [HiringConstruct.softSkillsAndBehavior, HiringConstruct.educationAndRecruitmentSources,
       HiringConstruct.emergingTechnologies, HiringConstruct.timeToFillPositions] ∧
    RevealsModelOf Rb8341fadf2852aa0.value R313d1abfbdaf8890.value 5
      [HiringConstruct.softSkillsAndBehavior, HiringConstruct.educationAndRecruitmentSources,
       HiringConstruct.emergingTechnologies, HiringConstruct.timeToFillPositions] := by
  refine ⟨?_, ?_, ?_⟩
  · unfold RevealsModelOf FactorExtraction.Reveals FactorModel.HasFactors FactorModel.EncompassesKey
    decide +kernel
  · unfold RevealsModelOf FactorExtraction.Reveals FactorModel.HasFactors FactorModel.EncompassesKey
    decide +kernel
  · unfold RevealsModelOf FactorExtraction.Reveals FactorModel.HasFactors FactorModel.EncompassesKey
    decide +kernel

end Organum
