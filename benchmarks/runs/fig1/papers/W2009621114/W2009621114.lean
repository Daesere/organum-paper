import Organum.Core
import Organum.W2025910005
import Organum.W4399513379

namespace Organum

/-- how this file came in. -/
def W2009621114_intake : Intake :=
  { source := "sha256:c9084e0775c057292a6caa692778c877055711d9e54de2f52bf282b83698d77d", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+1578976d35c6", submitter := "organum-reader" }

/-- A count of patients in a clinical case series who had a stated finding or underwent a
    stated procedure. It also says which patients the count is taken among and gives the
    percentage as printed. It differs from `ConditionEventCount`, which counts encounters
    under a study condition out of a stated number of encounters. Here the patients counted
    among are named in words, and the base of a printed percentage is `none` when the paper
    does not state it. -/
structure CaseSeriesPatientCount where
  /-- the finding or procedure counted. -/
  finding : String
  /-- number of patients with it. -/
  patients : Nat
  /-- the patients the count is taken among. -/
  amongPatients : String
  /-- the percentage as printed, if any. -/
  percentAsPrinted : Option Rat
  /-- what the percentage is a percentage of, when stated. -/
  percentBase : Option String
  /-- the patients of the series. -/
  population : String
  /-- how the finding was obtained. -/
  method : String
  /-- where the data come from. -/
  source : String

/-- The histological outcome of biopsies taken from lesions seen at endoscopy. It gives the
    patients with carcinoma and with dysplasia, each with its printed percentage, and the
    finding the paper states for the remaining patients. -/
structure LesionBiopsyOutcomeBreakdown where
  /-- the lesions biopsied. -/
  biopsiedLesion : String
  /-- the patients whose lesions were biopsied. -/
  biopsiedPatients : String
  /-- patients with carcinoma. -/
  carcinomaPatients : Nat
  /-- its percentage as printed. -/
  carcinomaPercentAsPrinted : Rat
  /-- what that percentage is of, when stated. -/
  carcinomaPercentBase : Option String
  /-- patients with dysplasia. -/
  dysplasiaPatients : Nat
  /-- its percentage as printed. -/
  dysplasiaPercentAsPrinted : Rat
  /-- what that percentage is of, when stated. -/
  dysplasiaPercentBase : Option String
  /-- the finding the paper states for all other biopsied patients. -/
  remainderFinding : String
  /-- the patients of the series. -/
  population : String
  /-- how the findings were obtained. -/
  method : String
  /-- where the data come from. -/
  source : String

/-- The histological types of a set of carcinomas: the number of carcinomas, how many are
    squamous cell carcinomas, and one list entry naming the type of each other tumour. -/
structure CarcinomaHistotypeBreakdown where
  /-- the carcinomas classified. -/
  tumours : String
  /-- number of carcinomas. -/
  carcinomas : Nat
  /-- of these, squamous cell carcinomas. -/
  squamousCellCarcinomas : Nat
  /-- the type of each other carcinoma, one entry per tumour. -/
  otherHistologies : List String
  /-- how the types were obtained. -/
  method : String
  /-- where the data come from. -/
  source : String

/-- The number of tumours whose deepest invasion reaches the mucosa, the submucosa, or the
    proper muscle layer or deeper. -/
structure TumourInvasionDepthBreakdown where
  /-- the tumours classified. -/
  tumours : String
  /-- invasion limited to the mucosal layer. -/
  mucosa : Nat
  /-- invasion reaching the submucosal layer. -/
  submucosa : Nat
  /-- invasion reaching the proper muscle layer or deeper. -/
  properMuscleOrDeeper : Nat
  /-- how the depth was obtained. -/
  method : String
  /-- where the data come from. -/
  source : String

/-- An exposure whose categories are compared for the odds of a disease in a case-control
    analysis of drinking and smoking habits. -/
inductive CaseControlExposure where
  /-- daily amount of alcohol, in grams per day. -/
  | dailyAlcoholAmount
  /-- type of alcoholic beverage drunk. -/
  | alcoholBeverageType
  /-- daily number of cigarettes smoked. -/
  | dailyCigaretteSmoking
  deriving DecidableEq, Repr

/-- Whether a logistic regression has one exposure only or several exposures together. -/
inductive LogisticRegressionScope where
  /-- one exposure at a time. -/
  | univariate
  /-- several exposures in one model. -/
  | multivariate
  deriving DecidableEq, Repr

/-- The odds ratio of one exposure category against a reference category from a logistic
    regression in a case-control study, with its printed confidence interval and P value.
    It differs from `PairedAbsoluteReductionEstimate`, which holds a difference in
    percentages, and from `ReportedSignificanceOutcome`, which holds only a verbal
    significance statement. -/
structure CategoryOddsRatio where
  /-- the outcome whose odds are compared. -/
  outcome : String
  /-- the exposure. -/
  exposure : CaseControlExposure
  /-- the category, labelled as printed. -/
  categoryAsPrinted : String
  /-- the reference category, labelled as printed. -/
  referenceCategoryAsPrinted : String
  /-- univariate or multivariate. -/
  scope : LogisticRegressionScope
  /-- the model, as far as the paper states it. -/
  model : String
  /-- the printed odds ratio. -/
  oddsRatio : Rat
  /-- confidence level of the interval, in percent. -/
  ciLevelPercent : Rat
  /-- lower limit of the interval. -/
  ciLower : Rat
  /-- upper limit of the interval. -/
  ciUpper : Rat
  /-- the printed P value. -/
  p : PValueAsReported
  /-- how the printed figures were matched to this category, when the table layout needs it. -/
  alignment : Option String
  /-- who was analysed. -/
  population : String
  /-- where the data come from. -/
  source : String

/-- The printed P value of a test for trend across the ordered categories of an exposure in
    a logistic regression. -/
structure CategoryTrendTestOutcome where
  /-- the exposure. -/
  exposure : CaseControlExposure
  /-- univariate or multivariate. -/
  scope : LogisticRegressionScope
  /-- the model, as far as the paper states it. -/
  model : String
  /-- the printed P value. -/
  p : PValueAsReported
  /-- where the data come from. -/
  source : String

/-- A range of incidences of a condition that a paper takes from cited work. It records
    whether the paper describes incidences in this range as high. -/
structure CitedIncidenceRange where
  /-- the condition. -/
  condition : String
  /-- the patients. -/
  population : String
  /-- lower end, in percent. -/
  lowerPercent : Rat
  /-- upper end, in percent. -/
  upperPercent : Rat
  /-- whether the paper calls an incidence in this range high. -/
  describedAsHigh : Bool
  /-- where the range comes from. -/
  source : String

/-- The odds ratio of no association, which means equal odds in a category and in the
    reference. The paper's tables print the reference category with this value. -/
def oddsRatioOfNoAssociation : Rat := 1

/-- The whole printed confidence interval of an odds ratio lies above the odds ratio of no
    association. -/
abbrev OddsRatioIntervalAboveNoAssociation (e : CategoryOddsRatio) : Prop :=
  oddsRatioOfNoAssociation < e.ciLower

/-- the patients of the series. -/
private def hncSeriesPopulation : String :=
  "consecutive patients with head and neck cancer (squamous cell carcinoma in each case) staying in the otolaryngology or oral surgery unit of Asahikawa Medical College Hospital, referred for upper gastrointestinal endoscopy before treatment of the head and neck cancer"

/-- the source of the series data. -/
private def hncSeriesSource : String :=
  "this paper, examined by the authors"

/-- the outcome of the case-control analysis. -/
private def hncCaseControlOutcome : String :=
  "esophageal cancer; cases: patients of the series with esophageal cancer; controls: patients of the series without esophageal cancer"

/-- the source of the case-control analysis. -/
private def hncCaseControlSource : String :=
  "this paper: case-control analysis by the authors (StatView J software); drinking and smoking habits taken by questionnaire interview at the first medical examination"

/-- the univariate model. -/
private def hncUnivariateModel : String :=
  "unconditional univariate logistic regression"

/-- the multivariate model. -/
private def hncMultivariateModel : String :=
  "unconditional multivariate logistic regression with daily alcohol consumption and daily cigarette smoking as categorical exposures; whether other variables are in the model is not stated"

/-- the layout note for the multivariate cigarette rows. -/
private def hncMultivariateAlignment : String :=
  "the multivariate table prints the odds ratios, intervals and P values of the cigarette categories in separate runs; they are matched to the categories in printed order"

/-- Patients of the series who underwent upper gastrointestinal endoscopy. -/
def R7c28679a29f14b86 : Record CaseSeriesPatientCount :=
  { value :=
      { finding := "underwent upper gastrointestinal endoscopy",
        patients := 134, amongPatients := "all patients of the series",
        percentAsPrinted := none, percentBase := none,
        population := hncSeriesPopulation,
        method := "upper gastrointestinal endoscopy with careful attention to the esophageal mucosa",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Patients in whom the Lugol staining procedure was conducted. -/
def R933cb64e71113116 : Record CaseSeriesPatientCount :=
  { value :=
      { finding := "Lugol staining procedure conducted (used in patients who accepted it)",
        patients := 109,
        amongPatients := "patients of the series who underwent endoscopic examination",
        percentAsPrinted := some 81.3,
        percentBase := some "patients of the series who underwent endoscopic examination",
        population := hncSeriesPopulation,
        method := "Lugol solution (0.8%) applied at endoscopy",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Patients in whom a Lugol unstained area was detected. -/
def Rb909f39855810d26 : Record CaseSeriesPatientCount :=
  { value :=
      { finding := "Lugol unstained area detected in the esophagus",
        patients := 42,
        amongPatients := "patients in whom the Lugol staining procedure was conducted",
        percentAsPrinted := none, percentBase := none,
        population := hncSeriesPopulation,
        method := "endoscopy with Lugol solution (0.8%) staining",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Histological outcome of biopsies from the Lugol unstained areas. -/
def Rdebd3bb4a677f94c : Record LesionBiopsyOutcomeBreakdown :=
  { value :=
      { biopsiedLesion := "Lugol unstained areas of greater than 5 mm in the esophagus",
        biopsiedPatients := "patients in whom a Lugol unstained area was detected",
        carcinomaPatients := 17, carcinomaPercentAsPrinted := 12.7,
        carcinomaPercentBase := some "patients with head and neck cancer (stated in the summary)",
        dysplasiaPatients := 9, dysplasiaPercentAsPrinted := 6.6,
        dysplasiaPercentBase := none,
        remainderFinding := "normal tissue",
        population := hncSeriesPopulation,
        method := "histological examination of biopsy specimens taken from Lugol unstained areas of greater than 5 mm",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Histological types of the esophageal carcinomas found. -/
def Rd334f73d963c3071 : Record CarcinomaHistotypeBreakdown :=
  { value :=
      { tumours := "esophageal carcinomas found by biopsy of Lugol unstained areas",
        carcinomas := 17, squamousCellCarcinomas := 16,
        otherHistologies := ["adenosquamous cell carcinoma"],
        method := "histopathological diagnosis",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Patients in whom gastric carcinoma was detected. -/
def Rd93242c80610a5cb : Record CaseSeriesPatientCount :=
  { value :=
      { finding := "gastric carcinoma detected",
        patients := 7,
        amongPatients := "patients of the series, each screened in the stomach and duodenum at the same endoscopy",
        percentAsPrinted := some 5.2, percentBase := none,
        population := hncSeriesPopulation,
        method := "upper gastrointestinal endoscopy; how the gastric carcinomas were confirmed is not stated",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Estimated depth of invasion of the esophageal carcinomas. -/
def Rbb358df79102ef97 : Record TumourInvasionDepthBreakdown :=
  { value :=
      { tumours := "esophageal carcinomas found in the series",
        mucosa := 9, submucosa := 5, properMuscleOrDeeper := 3,
        method := "estimated; how the depth was estimated is not stated",
        source := hncSeriesSource },
    intake := W2009621114_intake }

/-- Univariate odds ratio of daily alcohol over the top category against none. -/
def R8fd0539fe8262467 : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .dailyAlcoholAmount,
        categoryAsPrinted := "75<", referenceCategoryAsPrinted := "0",
        scope := .univariate, model := hncUnivariateModel,
        oddsRatio := 20.2, ciLevelPercent := 95, ciLower := 2.5, ciUpper := 166.0,
        p := .below 0.01, alignment := none,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Univariate odds ratio of drinking shochu against no alcohol beverage. -/
def Ree86e955582f2d42 : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .alcoholBeverageType,
        categoryAsPrinted := "Shochu", referenceCategoryAsPrinted := "no",
        scope := .univariate, model := hncUnivariateModel,
        oddsRatio := 12.7, ciLevelPercent := 95, ciLower := 1.5, ciUpper := 107.6,
        p := .below 0.05, alignment := none,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Univariate odds ratio of drinking whisky against no alcohol beverage. -/
def R3ec235aa1d1b24de : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .alcoholBeverageType,
        categoryAsPrinted := "whisky", referenceCategoryAsPrinted := "no",
        scope := .univariate, model := hncUnivariateModel,
        oddsRatio := 28.7, ciLevelPercent := 95, ciLower := 2.0, ciUpper := 414.3,
        p := .below 0.05, alignment := none,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Multivariate odds ratio of daily alcohol over the top category against none. -/
def R320e7bdc60745a18 : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .dailyAlcoholAmount,
        categoryAsPrinted := "75<", referenceCategoryAsPrinted := "0",
        scope := .multivariate, model := hncMultivariateModel,
        oddsRatio := 17.7, ciLevelPercent := 95, ciLower := 1.9, ciUpper := 162.2,
        p := .below 0.05, alignment := none,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Multivariate odds ratio of the lowest daily cigarette category against none. -/
def Raa9a84dee5c89650 : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .dailyCigaretteSmoking,
        categoryAsPrinted := "<20", referenceCategoryAsPrinted := "0",
        scope := .multivariate, model := hncMultivariateModel,
        oddsRatio := 1.6, ciLevelPercent := 95, ciLower := 0.1, ciUpper := 19.1,
        p := .equals 0.71, alignment := some hncMultivariateAlignment,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Multivariate odds ratio of the middle daily cigarette category against none. -/
def R54d859aff02ece0d : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .dailyCigaretteSmoking,
        categoryAsPrinted := "20<, <40", referenceCategoryAsPrinted := "0",
        scope := .multivariate, model := hncMultivariateModel,
        oddsRatio := 2.6, ciLevelPercent := 95, ciLower := 0.3, ciUpper := 24.8,
        p := .equals 0.42, alignment := some hncMultivariateAlignment,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Multivariate odds ratio of the top daily cigarette category against none. -/
def R816209d173542d9b : Record CategoryOddsRatio :=
  { value :=
      { outcome := hncCaseControlOutcome, exposure := .dailyCigaretteSmoking,
        categoryAsPrinted := "40<", referenceCategoryAsPrinted := "0",
        scope := .multivariate, model := hncMultivariateModel,
        oddsRatio := 0.4, ciLevelPercent := 95, ciLower := 0.0, ciUpper := 8.4,
        p := .equals 0.57, alignment := some hncMultivariateAlignment,
        population := hncSeriesPopulation, source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- Multivariate test for trend across daily cigarette categories. -/
def R18d3a6f497066948 : Record CategoryTrendTestOutcome :=
  { value :=
      { exposure := .dailyCigaretteSmoking, scope := .multivariate,
        model := hncMultivariateModel, p := .equals 0.24,
        source := hncCaseControlSource },
    intake := W2009621114_intake }

/-- The cited incidence range of a second primary esophageal cancer in head and neck cancer. -/
def Rc50513bd558268f0 : Record CitedIncidenceRange :=
  { value :=
      { condition := "second primary cancer of the esophagus",
        population := "patients with head and neck cancer",
        lowerPercent := 3.7, upperPercent := 12.5, describedAsHigh := true,
        source := "cited works (the paper's references seven to eleven), quoted in the introduction" },
    intake := W2009621114_intake }

/-- Claim 1: Out of 134 patients with HNC, Lugol unstained area was detected in 42 patients.

    The 42 patients with a Lugol unstained area are among the patients in whom Lugol
    staining was done. Those patients are themselves among the 134 who underwent endoscopy. -/
theorem W2009621114_claim_1 :
    R7c28679a29f14b86.value.patients = 134 ∧
    R933cb64e71113116.value.patients ≤ R7c28679a29f14b86.value.patients ∧
    Rb909f39855810d26.value.patients = 42 ∧
    Rb909f39855810d26.value.patients ≤ R933cb64e71113116.value.patients := by
  decide +kernel

/-- Claim 2: Biopsy specimens revealed squamous cell carcinoma in 17 (12.7%), dysplasia in 9 patients (6.6%), and normal in the others.

    Negation proved. The Results give 17 esophageal carcinomas (12.7%), 9 dysplasias (6.6%)
    and normal tissue in the others. By the paper's histopathological diagnosis, the 17
    carcinomas are 16 squamous cell carcinomas and one adenosquamous cell carcinoma, so
    squamous cell carcinoma was found in 16, not 17. Under the other reading, where
    "squamous cell carcinoma" stands for every esophageal carcinoma found, the counts and
    percentages agree with the records. -/
theorem W2009621114_claim_2 :
    Rdebd3bb4a677f94c.value.carcinomaPatients = Rd334f73d963c3071.value.carcinomas ∧
    Rd334f73d963c3071.value.squamousCellCarcinomas +
      Rd334f73d963c3071.value.otherHistologies.length = Rd334f73d963c3071.value.carcinomas ∧
    ¬ (Rd334f73d963c3071.value.squamousCellCarcinomas = 17 ∧
       Rdebd3bb4a677f94c.value.carcinomaPercentAsPrinted = 12.7 ∧
       Rdebd3bb4a677f94c.value.dysplasiaPatients = 9 ∧
       Rdebd3bb4a677f94c.value.dysplasiaPercentAsPrinted = 6.6 ∧
       Rdebd3bb4a677f94c.value.carcinomaPatients + Rdebd3bb4a677f94c.value.dysplasiaPatients
         ≤ Rb909f39855810d26.value.patients ∧
       Rdebd3bb4a677f94c.value.remainderFinding = "normal tissue") := by
  decide +kernel

/-- Claim 3: Gastric carcinoma was also detected in 7 patients (5.2%). -/
theorem W2009621114_claim_3 :
    Rd93242c80610a5cb.value.finding = "gastric carcinoma detected" ∧
    Rd93242c80610a5cb.value.patients = 7 ∧
    Rd93242c80610a5cb.value.percentAsPrinted = some (5.2 : Rat) := by
  decide +kernel

/-- Claim 4: The estimated depth of cancer invasion was mucosa in 9 patients, submucosa in 5 patients, and proper muscle or deeper in 3 patients. -/
theorem W2009621114_claim_4 :
    Rbb358df79102ef97.value.mucosa = 9 ∧
    Rbb358df79102ef97.value.submucosa = 5 ∧
    Rbb358df79102ef97.value.properMuscleOrDeeper = 3 := by
  decide +kernel

/-- Claim 5: high alcohol consumption of more than 75 g per day increased the risk of esophageal cancer (odds ratio: 20.2, p<0.01).

    In the univariate analysis, the category above 75 g per day is compared with no alcohol.
    Its odds ratio is 20.2, which is above the odds ratio of no association, with P < 0.01. -/
theorem W2009621114_claim_5 :
    R8fd0539fe8262467.value.exposure = .dailyAlcoholAmount ∧
    R8fd0539fe8262467.value.categoryAsPrinted = "75<" ∧
    R8fd0539fe8262467.value.referenceCategoryAsPrinted = "0" ∧
    R8fd0539fe8262467.value.oddsRatio = 20.2 ∧
    oddsRatioOfNoAssociation < R8fd0539fe8262467.value.oddsRatio ∧
    R8fd0539fe8262467.value.p = PValueAsReported.below 0.01 := by
  decide +kernel

/-- Claim 6: Intake of hard liquor showed a high odds ratio (whisky: 28.7, p<0.05, shochu: 12.7, p<0.05).

    Proved part: in the univariate analysis against no alcohol beverage, whisky has odds
    ratio 28.7 and shochu 12.7, both above the odds ratio of no association, each with
    P < 0.05. The paper counts whisky and shochu among hard liquors.
    not stated: high: the paper calls these odds ratios high but gives no threshold for a high odds ratio. -/
theorem W2009621114_claim_6 :
    R3ec235aa1d1b24de.value.exposure = .alcoholBeverageType ∧
    R3ec235aa1d1b24de.value.categoryAsPrinted = "whisky" ∧
    R3ec235aa1d1b24de.value.oddsRatio = 28.7 ∧
    oddsRatioOfNoAssociation < R3ec235aa1d1b24de.value.oddsRatio ∧
    R3ec235aa1d1b24de.value.p = PValueAsReported.below 0.05 ∧
    Ree86e955582f2d42.value.exposure = .alcoholBeverageType ∧
    Ree86e955582f2d42.value.categoryAsPrinted = "Shochu" ∧
    Ree86e955582f2d42.value.oddsRatio = 12.7 ∧
    oddsRatioOfNoAssociation < Ree86e955582f2d42.value.oddsRatio ∧
    Ree86e955582f2d42.value.p = PValueAsReported.below 0.05 := by
  decide +kernel

/-- Claim 7: The amount of cigarette smoking was not related to this association.

    Read with the paper's 95% confidence intervals: an odds ratio whose interval contains
    the odds ratio of no association shows no association at that level. The amount of
    smoking is read as the daily number of cigarettes. Each daily cigarette category in the
    multivariate analysis has an interval containing one. The paper uses this analysis to
    confirm that cigarettes are not a risk factor. -/
theorem W2009621114_claim_7 :
    Raa9a84dee5c89650.value.exposure = .dailyCigaretteSmoking ∧
    Raa9a84dee5c89650.value.scope = .multivariate ∧
    LiesBetween Raa9a84dee5c89650.value.ciLower Raa9a84dee5c89650.value.ciUpper
      oddsRatioOfNoAssociation ∧
    R54d859aff02ece0d.value.exposure = .dailyCigaretteSmoking ∧
    R54d859aff02ece0d.value.scope = .multivariate ∧
    LiesBetween R54d859aff02ece0d.value.ciLower R54d859aff02ece0d.value.ciUpper
      oddsRatioOfNoAssociation ∧
    R816209d173542d9b.value.exposure = .dailyCigaretteSmoking ∧
    R816209d173542d9b.value.scope = .multivariate ∧
    LiesBetween R816209d173542d9b.value.ciLower R816209d173542d9b.value.ciUpper
      oddsRatioOfNoAssociation := by
  decide +kernel

/-- Claim 8: High incidence of esophageal cancer was found in the patients with HNC.

    The paper calls an incidence of a second primary esophageal cancer in head and neck
    cancer of 3.7 to 12.5% (from cited work) high. The incidence found here, 12.7% of
    patients with head and neck cancer, is not below the lower end of that range. -/
theorem W2009621114_claim_8 :
    Rc50513bd558268f0.value.describedAsHigh = true ∧
    ¬ (Rdebd3bb4a677f94c.value.carcinomaPercentAsPrinted < Rc50513bd558268f0.value.lowerPercent) := by
  decide +kernel

/-- Claim 9: A high alcohol consumption level, and in particular hard liquor, participated in the development of esophageal cancer in the patients with HNC.

    Proved part: a high alcohol level, which the paper defines as more than 75 g per day,
    has a 95% interval above one. This holds in both the univariate and the multivariate
    analysis. Whisky and shochu each have a 95% interval above one in the univariate
    analysis.
    not stated: participated in the development: the case-control odds ratios show association; the paper gives no test of causal participation.
    not stated: in particular: the paper gives no criterion for singling out hard liquor among the beverages. -/
theorem W2009621114_claim_9 :
    R8fd0539fe8262467.value.categoryAsPrinted = "75<" ∧
    R8fd0539fe8262467.value.scope = .univariate ∧
    OddsRatioIntervalAboveNoAssociation R8fd0539fe8262467.value ∧
    R320e7bdc60745a18.value.categoryAsPrinted = "75<" ∧
    R320e7bdc60745a18.value.scope = .multivariate ∧
    OddsRatioIntervalAboveNoAssociation R320e7bdc60745a18.value ∧
    R3ec235aa1d1b24de.value.categoryAsPrinted = "whisky" ∧
    OddsRatioIntervalAboveNoAssociation R3ec235aa1d1b24de.value ∧
    Ree86e955582f2d42.value.categoryAsPrinted = "Shochu" ∧
    OddsRatioIntervalAboveNoAssociation Ree86e955582f2d42.value := by
  decide +kernel

/-- Claim 10: But cigarette smoking was not related to this association.

    Read with the paper's 95% confidence intervals, over the multivariate analysis the
    paper uses to confirm that cigarettes are not a risk factor. Each daily cigarette
    category has an interval containing the odds ratio of no association. Under another
    reading, which counts the unadjusted univariate Brinkman index rows, the category
    below 500 has a printed interval (1.3-117.5) above one. -/
theorem W2009621114_claim_10 :
    Raa9a84dee5c89650.value.exposure = .dailyCigaretteSmoking ∧
    Raa9a84dee5c89650.value.scope = .multivariate ∧
    LiesBetween Raa9a84dee5c89650.value.ciLower Raa9a84dee5c89650.value.ciUpper
      oddsRatioOfNoAssociation ∧
    R54d859aff02ece0d.value.exposure = .dailyCigaretteSmoking ∧
    R54d859aff02ece0d.value.scope = .multivariate ∧
    LiesBetween R54d859aff02ece0d.value.ciLower R54d859aff02ece0d.value.ciUpper
      oddsRatioOfNoAssociation ∧
    R816209d173542d9b.value.exposure = .dailyCigaretteSmoking ∧
    R816209d173542d9b.value.scope = .multivariate ∧
    LiesBetween R816209d173542d9b.value.ciLower R816209d173542d9b.value.ciUpper
      oddsRatioOfNoAssociation := by
  decide +kernel

end Organum
