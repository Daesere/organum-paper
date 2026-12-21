import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4399513379_intake : Intake :=
  { source := "sha256:e38b0ffc4c1cc2e0b9f908861f1746e4f4189844c7f1b5d597c5069d30f3c422", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+b6628dce1afc", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 1, 6, 8 and 10), and the words in them
for which the paper gives no test:

Claim 6: Estimated genetic parameters based on Bayes method was more accurately than REML method.
not stated: more accurately: the paper gives no accuracy measure for the REML estimates (no standard errors) and no criterion comparing accuracy between methods.

Claim 8: Low to medium direct heritability show the slow genetic progress of survival traits, therefore-paying attention to non-genetic factors along with genetic factors will increase survival of lambs.
not stated: Low to medium: the paper gives no cut-offs for low or medium heritability.
not stated: slow genetic progress: no genetic progress is measured or predicted numerically in the paper.
not stated: will increase survival: a recommendation with no test in the paper.

Claim 10: the genetic improvement of survival is of particular importance and can be included in the breeding goals of Sanjabi sheep.
not stated: of particular importance: no economic weight or other criterion for importance is given.
-/

/-- Cumulative survival of a lamb from birth up to a given age, scored per lamb as
    alive or dead at that age. It differs from a survival time or a longevity measure
    because only being alive at the given age counts. No library word covers lamb
    survival traits; the closest library words describe retail pricing studies. -/
inductive LambCumulativeSurvival where
  /-- alive from birth to one month of age. -/
  | birthToOneMonth
  /-- alive from birth to two months of age. -/
  | birthToTwoMonths
  /-- alive from birth to three months of age. -/
  | birthToThreeMonths
  /-- alive from birth to six months of age. -/
  | birthToSixMonths
  deriving DecidableEq, Repr

/-- One row of a univariate (one trait at a time) linear animal-model analysis by
    restricted maximum likelihood: the variance components and ratios printed for the
    model the authors retained. `none` stands where the table prints a dash, because
    the retained model has no such effect. Unlike a threshold analysis, the trait is
    treated as a continuous (linear) response. -/
structure UnivariateAnimalModelEstimate where
  /-- the trait analysed. -/
  trait : LambCumulativeSurvival
  /-- the animals and data the analysis uses. -/
  population : String
  /-- how the figures were computed. -/
  method : String
  /-- number of the retained animal model as numbered in the paper's methods
      (model 1: direct additive genetic effect only; model 4: direct and maternal
      additive genetic effects with their covariance). -/
  retainedModel : Nat
  /-- direct additive genetic variance. -/
  directGeneticVariance : Rat
  /-- maternal additive genetic variance. -/
  maternalGeneticVariance : Option Rat
  /-- maternal permanent environmental variance. -/
  permanentEnvironmentalVariance : Option Rat
  /-- residual variance. -/
  residualVariance : Rat
  /-- phenotypic variance. -/
  phenotypicVariance : Rat
  /-- covariance between direct and maternal additive genetic effects. -/
  directMaternalCovariance : Option Rat
  /-- direct heritability as printed. -/
  directHeritability : Rat
  /-- maternal heritability as printed. -/
  maternalHeritability : Option Rat
  /-- ratio of maternal permanent environmental variance to phenotypic variance. -/
  permanentEnvironmentalRatio : Option Rat
  /-- the value printed in the column headed LogL; its scale is not stated. -/
  logLikelihood : Rat
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- One trait's posterior estimates under a univariate threshold animal model fitted
    by Bayesian Gibbs sampling, with the residual variance fixed by assumption to one
    rather than estimated. Differs from `UnivariateAnimalModelEstimate`, which treats
    the trait as a linear response and estimates the residual variance. -/
structure ThresholdAnimalModelEstimate where
  /-- the trait analysed. -/
  trait : LambCumulativeSurvival
  /-- the animals and data the analysis uses. -/
  population : String
  /-- how the figures were computed. -/
  method : String
  /-- direct additive genetic variance. -/
  directGeneticVariance : Rat
  /-- residual variance, fixed by assumption. -/
  residualVarianceFixed : Rat
  /-- phenotypic variance. -/
  phenotypicVariance : Rat
  /-- direct heritability as printed. -/
  directHeritability : Rat
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A point estimate of the additive genetic correlation between two traits from a
    multivariate analysis, as printed in a table. Unlike
    `PosteriorPairwiseGeneticCorrelation`, it carries one estimate and no posterior
    summary. -/
structure PairwiseGeneticCorrelationEstimate where
  /-- the first trait of the pair. -/
  firstTrait : LambCumulativeSurvival
  /-- the second trait of the pair. -/
  secondTrait : LambCumulativeSurvival
  /-- the animals and data the analysis uses. -/
  population : String
  /-- how the estimate was computed. -/
  method : String
  /-- the printed genetic correlation. -/
  correlation : Rat
  /-- where in the table the figure sits and how it is labelled. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- The posterior summary of an additive genetic correlation between two traits from
    a Bayesian analysis: mean, median and the two limits printed in columns headed
    High and Low (the kind of interval is not stated). `secondTrait` is `none` when the
    table does not print which trait the row pairs with. -/
structure PosteriorPairwiseGeneticCorrelation where
  /-- the first trait of the pair. -/
  firstTrait : LambCumulativeSurvival
  /-- the second trait of the pair, when printed. -/
  secondTrait : Option LambCumulativeSurvival
  /-- the animals and data the analysis uses. -/
  population : String
  /-- how the estimate was computed. -/
  method : String
  /-- posterior mean. -/
  posteriorMean : Rat
  /-- posterior median. -/
  posteriorMedian : Rat
  /-- the limit in the column headed High. -/
  upperLimit : Rat
  /-- the limit in the column headed Low. -/
  lowerLimit : Rat
  /-- where in the table the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- Half a unit in the `d`-th decimal place: 0.5, 0.05, 0.005, ... -/
def halfDecimalUnit : Nat → Rat
  | 0 => 0.5
  | n + 1 => halfDecimalUnit n * 0.1

/-- `x` agrees with a figure `s` stated to `d` decimal places: `x` lies within half a
    unit of the last stated decimal of `s` (ends included). Written with `<` only. -/
abbrev MatchesStatedDecimal (x s : Rat) (d : Nat) : Prop :=
  ¬ (halfDecimalUnit d < x - s) ∧ ¬ (halfDecimalUnit d < s - x)

/-- An optional number is present and satisfies the test `p`. -/
abbrev OptionValueSatisfies (o : Option Rat) (p : Rat → Bool) : Prop :=
  o.map p = some true

/-- `c` lies between `lo` and `hi`, both included. Written with `<` only. -/
abbrev LiesBetween (lo hi c : Rat) : Prop := ¬ (c < lo) ∧ ¬ (hi < c)

/-- Univariate linear REML estimates, survival from birth to one month. -/
def R485e59e50b98ae4f : Record UnivariateAnimalModelEstimate :=
  { value :=
      { trait := .birthToOneMonth,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, univariate linear animal model, retained among six animal models with and without maternal genetic and permanent environmental effects",
        retainedModel := 4,
        directGeneticVariance := 0.008, maternalGeneticVariance := some 0.009,
        permanentEnvironmentalVariance := none, residualVariance := 0.016,
        phenotypicVariance := 0.021, directMaternalCovariance := some (-0.012),
        directHeritability := 0.380, maternalHeritability := some 0.428,
        permanentEnvironmentalRatio := none, logLikelihood := 1205.30,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Univariate linear REML estimates, survival from birth to two months. -/
def Ra05608263142a34c : Record UnivariateAnimalModelEstimate :=
  { value :=
      { trait := .birthToTwoMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, univariate linear animal model, retained among six animal models with and without maternal genetic and permanent environmental effects",
        retainedModel := 4,
        directGeneticVariance := 0.041, maternalGeneticVariance := some 0.009,
        permanentEnvironmentalVariance := none, residualVariance := 0.019,
        phenotypicVariance := 0.050, directMaternalCovariance := some (-0.019),
        directHeritability := 0.810, maternalHeritability := some 0.180,
        permanentEnvironmentalRatio := none, logLikelihood := 898.63,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Univariate linear REML estimates, survival from birth to three months. -/
def R9e7428d1193718d6 : Record UnivariateAnimalModelEstimate :=
  { value :=
      { trait := .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, univariate linear animal model, retained among six animal models with and without maternal genetic and permanent environmental effects",
        retainedModel := 1,
        directGeneticVariance := 0.001, maternalGeneticVariance := none,
        permanentEnvironmentalVariance := none, residualVariance := 0.085,
        phenotypicVariance := 0.086, directMaternalCovariance := none,
        directHeritability := 0.017, maternalHeritability := none,
        permanentEnvironmentalRatio := none, logLikelihood := 611.29,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Univariate linear REML estimates, survival from birth to six months. -/
def Ra97951b4d8108590 : Record UnivariateAnimalModelEstimate :=
  { value :=
      { trait := .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, univariate linear animal model, retained among six animal models with and without maternal genetic and permanent environmental effects",
        retainedModel := 1,
        directGeneticVariance := 0.004, maternalGeneticVariance := none,
        permanentEnvironmentalVariance := none, residualVariance := 0.098,
        phenotypicVariance := 0.102, directMaternalCovariance := none,
        directHeritability := 0.043, maternalHeritability := none,
        permanentEnvironmentalRatio := none, logLikelihood := 537.49,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Threshold-model Bayesian estimates, survival from birth to one month. -/
def Raf2ea5033a273d00 : Record ThresholdAnimalModelEstimate :=
  { value :=
      { trait := .birthToOneMonth,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling under a univariate threshold animal model, software TM, residual variance fixed to one",
        directGeneticVariance := 0.049, residualVarianceFixed := 1,
        phenotypicVariance := 1.049, directHeritability := 0.045,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Threshold-model Bayesian estimates, survival from birth to two months. -/
def R7ed9a098063e19ee : Record ThresholdAnimalModelEstimate :=
  { value :=
      { trait := .birthToTwoMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling under a univariate threshold animal model, software TM, residual variance fixed to one",
        directGeneticVariance := 0.021, residualVarianceFixed := 1,
        phenotypicVariance := 1.021, directHeritability := 0.020,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Threshold-model Bayesian estimates, survival from birth to three months. -/
def R5abd076c27c0cacf : Record ThresholdAnimalModelEstimate :=
  { value :=
      { trait := .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling under a univariate threshold animal model, software TM, residual variance fixed to one",
        directGeneticVariance := 0.033, residualVarianceFixed := 1,
        phenotypicVariance := 1.033, directHeritability := 0.035,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Threshold-model Bayesian estimates, survival from birth to six months. -/
def R398b899d626c103d : Record ThresholdAnimalModelEstimate :=
  { value :=
      { trait := .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling under a univariate threshold animal model, software TM, residual variance fixed to one",
        directGeneticVariance := 0.049, residualVarianceFixed := 1,
        phenotypicVariance := 1.049, directHeritability := 0.046,
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to one month with survival to two months. -/
def R6043e14c6acdbdcd : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := .birthToTwoMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.433,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to one month with survival to three months. -/
def Rc1998da4b512908a : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.671,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to one month with survival to six months. -/
def R91b04094a073ed66 : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.752,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to two months with survival to three months. -/
def R8167120157bf77c3 : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToTwoMonths, secondTrait := .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.918,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to two months with survival to six months. -/
def R46e758df98592eb1 : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToTwoMonths, secondTrait := .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.882,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Multivariate REML genetic correlation, survival to three months with survival to six months. -/
def Ra408c95598d98ea3 : Record PairwiseGeneticCorrelationEstimate :=
  { value :=
      { firstTrait := .birthToThreeMonths, secondTrait := .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "restricted maximum likelihood, multivariate animal model, software DMU",
        correlation := 0.993,
        placement := "above the diagonal of the multivariate REML table; the caption labels the region above the diagonal as direct heritability and the diagonal as genetic correlation, while the diagonal holds one value per trait and the text reports the off-diagonal entries as genetic correlations",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to one month with survival to two months. -/
def R7553fd559399af6a : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := some .birthToTwoMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.427, posteriorMedian := 0.414, upperLimit := 0.774, lowerLimit := 0.277,
        placement := "genetic correlation row in the one-month block of the posterior table",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to one month with survival to three months. -/
def Rfdab6cdbf559b315 : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := some .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.790, posteriorMedian := 0.804, upperLimit := 0.862, lowerLimit := 0.429,
        placement := "genetic correlation row in the one-month block of the posterior table",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to one month with a trait whose age is not printed. -/
def Rcf3a00f395456141 : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToOneMonth, secondTrait := none,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.769, posteriorMedian := 0.784, upperLimit := 0.898, lowerLimit := 0.459,
        placement := "last genetic correlation row in the one-month block of the posterior table; its second-trait label prints only the Persian word for months, without the age",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to two months with survival to three months. -/
def R8692d510dce2e514 : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToTwoMonths, secondTrait := some .birthToThreeMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.858, posteriorMedian := 0.857, upperLimit := 0.946, lowerLimit := 0.612,
        placement := "genetic correlation row in the two-month block of the posterior table",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to two months with survival to six months. -/
def R529f9035059374a0 : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToTwoMonths, secondTrait := some .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.867, posteriorMedian := 0.864, upperLimit := 0.957, lowerLimit := 0.705,
        placement := "genetic correlation row in the two-month block of the posterior table",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Bayesian posterior genetic correlation, survival to three months with survival to six months. -/
def R1fe70a4b504528ff : Record PosteriorPairwiseGeneticCorrelation :=
  { value :=
      { firstTrait := .birthToThreeMonths, secondTrait := some .birthToSixMonths,
        population := "Sanjabi lambs, survival records supplied by Mehrgan station; birth year fitted as the only fixed effect",
        method := "Bayesian analysis by Gibbs sampling, multivariate animal model, software TM",
        posteriorMean := 0.989, posteriorMedian := 0.994, upperLimit := 0.996, lowerLimit := 0.901,
        placement := "genetic correlation row in the three-month block of the posterior table",
        source := "this paper, computed by the authors" },
    intake := W4399513379_intake }

/-- Claim 2: Maternal heritability for survival from birth to one and two months of age was 0.43 and 0.18, respectively.

    Read against the maternal heritabilities printed for the univariate linear REML
    analysis (0.428 and 0.180), each agreeing with the stated figure to two decimals. -/
theorem W4399513379_claim_2 :
    R485e59e50b98ae4f.value.trait = .birthToOneMonth ∧
    Ra05608263142a34c.value.trait = .birthToTwoMonths ∧
    OptionValueSatisfies R485e59e50b98ae4f.value.maternalHeritability
      (fun x => decide (MatchesStatedDecimal x 0.43 2)) ∧
    OptionValueSatisfies Ra05608263142a34c.value.maternalHeritability
      (fun x => decide (MatchesStatedDecimal x 0.18 2)) := by
  decide +kernel

/-- Claim 3: Based on univariate analysis, direct heritability for survival traits from birth to one, two, three and six months of age based on the linear model was 0.38, 0.82, 0.017 and 0.043, and based on threshold model was 0.045, 0.020, 0.033 and 0.049, respectively.

    Negation proved. The univariate tables print direct heritability 0.810 (linear,
    two months), 0.035 (threshold, three months) and 0.046 (threshold, six months).
    None of these agrees with the stated figure at its stated precision, so the eight
    stated values do not all match the printed estimates. -/
theorem W4399513379_claim_3 :
    R485e59e50b98ae4f.value.trait = .birthToOneMonth ∧
    Ra05608263142a34c.value.trait = .birthToTwoMonths ∧
    R9e7428d1193718d6.value.trait = .birthToThreeMonths ∧
    Ra97951b4d8108590.value.trait = .birthToSixMonths ∧
    Raf2ea5033a273d00.value.trait = .birthToOneMonth ∧
    R7ed9a098063e19ee.value.trait = .birthToTwoMonths ∧
    R5abd076c27c0cacf.value.trait = .birthToThreeMonths ∧
    R398b899d626c103d.value.trait = .birthToSixMonths ∧
    ¬ (MatchesStatedDecimal R485e59e50b98ae4f.value.directHeritability 0.38 2 ∧
       MatchesStatedDecimal Ra05608263142a34c.value.directHeritability 0.82 2 ∧
       MatchesStatedDecimal R9e7428d1193718d6.value.directHeritability 0.017 3 ∧
       MatchesStatedDecimal Ra97951b4d8108590.value.directHeritability 0.043 3 ∧
       MatchesStatedDecimal Raf2ea5033a273d00.value.directHeritability 0.045 3 ∧
       MatchesStatedDecimal R7ed9a098063e19ee.value.directHeritability 0.020 3 ∧
       MatchesStatedDecimal R5abd076c27c0cacf.value.directHeritability 0.033 3 ∧
       MatchesStatedDecimal R398b899d626c103d.value.directHeritability 0.049 3) := by
  decide +kernel

/-- Claim 4: Based on the REML method, genetic correlation ranged from 0.433 (between traits of survival from birth to one month and survival from birth to two months) to 0.993 (between traits of survival from birth to three months and survival from birth to six months).

    Over the six genetic correlations of the multivariate REML table: the one-to-two
    month value is 0.433, the three-to-six month value is 0.993, and every one of the
    six lies between them. -/
theorem W4399513379_claim_4 :
    R6043e14c6acdbdcd.value.firstTrait = .birthToOneMonth ∧
    R6043e14c6acdbdcd.value.secondTrait = .birthToTwoMonths ∧
    Ra408c95598d98ea3.value.firstTrait = .birthToThreeMonths ∧
    Ra408c95598d98ea3.value.secondTrait = .birthToSixMonths ∧
    MatchesStatedDecimal R6043e14c6acdbdcd.value.correlation 0.433 3 ∧
    MatchesStatedDecimal Ra408c95598d98ea3.value.correlation 0.993 3 ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      R6043e14c6acdbdcd.value.correlation ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      Rc1998da4b512908a.value.correlation ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      R91b04094a073ed66.value.correlation ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      R8167120157bf77c3.value.correlation ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      R46e758df98592eb1.value.correlation ∧
    LiesBetween R6043e14c6acdbdcd.value.correlation Ra408c95598d98ea3.value.correlation
      Ra408c95598d98ea3.value.correlation := by
  decide +kernel

/-- Claim 5: Also based on the Bayesian method via Gibbs sampling ranged from 0.427 (between survival from birth to one month and survival from birth to two months) to 0.989 (between survival from birth to three months with survival from birth to six months).

    Over the posterior means of the six genetic correlations in the Bayesian table:
    the one-to-two month mean is 0.427, the three-to-six month mean is 0.989, and every
    one of the six means lies between them. -/
theorem W4399513379_claim_5 :
    R7553fd559399af6a.value.firstTrait = .birthToOneMonth ∧
    R7553fd559399af6a.value.secondTrait = some .birthToTwoMonths ∧
    R1fe70a4b504528ff.value.firstTrait = .birthToThreeMonths ∧
    R1fe70a4b504528ff.value.secondTrait = some .birthToSixMonths ∧
    MatchesStatedDecimal R7553fd559399af6a.value.posteriorMean 0.427 3 ∧
    MatchesStatedDecimal R1fe70a4b504528ff.value.posteriorMean 0.989 3 ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      R7553fd559399af6a.value.posteriorMean ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      Rfdab6cdbf559b315.value.posteriorMean ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      Rcf3a00f395456141.value.posteriorMean ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      R8692d510dce2e514.value.posteriorMean ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      R529f9035059374a0.value.posteriorMean ∧
    LiesBetween R7553fd559399af6a.value.posteriorMean R1fe70a4b504528ff.value.posteriorMean
      R1fe70a4b504528ff.value.posteriorMean := by
  decide +kernel

/-- Claim 7: The negative covariance between direct and maternal genetic effects made the high value of direct heritability for survival from birth to two months of age.

    Proved part: in the univariate linear REML analysis of survival from birth to two
    months, the printed covariance between direct and maternal additive genetic effects
    is negative.
    not stated: made: the paper prints no analysis without the covariance, or other test, that shows the covariance causes the heritability value.
    not stated: high: the paper gives no threshold for a high heritability. -/
theorem W4399513379_claim_7 :
    Ra05608263142a34c.value.trait = .birthToTwoMonths ∧
    OptionValueSatisfies Ra05608263142a34c.value.directMaternalCovariance
      (fun x => decide (x < (0.0 : Rat))) := by
  decide +kernel

/-- Claim 9: The genetic correlation between survival traits was positive and high in such a way that the selection for survival at a certain age will cause the correlated response for survival at other ages.

    Proved part: every genetic correlation between the survival traits is positive,
    both in the multivariate REML table and as posterior means in the Bayesian table.
    not stated: high: the paper gives no threshold for a high genetic correlation.
    not stated: will cause the correlated response: the paper reports no selection or correlated response; it is a prediction with no test in the paper. -/
theorem W4399513379_claim_9 :
    (0.0 : Rat) < R6043e14c6acdbdcd.value.correlation ∧
    (0.0 : Rat) < Rc1998da4b512908a.value.correlation ∧
    (0.0 : Rat) < R91b04094a073ed66.value.correlation ∧
    (0.0 : Rat) < R8167120157bf77c3.value.correlation ∧
    (0.0 : Rat) < R46e758df98592eb1.value.correlation ∧
    (0.0 : Rat) < Ra408c95598d98ea3.value.correlation ∧
    (0.0 : Rat) < R7553fd559399af6a.value.posteriorMean ∧
    (0.0 : Rat) < Rfdab6cdbf559b315.value.posteriorMean ∧
    (0.0 : Rat) < Rcf3a00f395456141.value.posteriorMean ∧
    (0.0 : Rat) < R8692d510dce2e514.value.posteriorMean ∧
    (0.0 : Rat) < R529f9035059374a0.value.posteriorMean ∧
    (0.0 : Rat) < R1fe70a4b504528ff.value.posteriorMean := by
  decide +kernel

end Organum
