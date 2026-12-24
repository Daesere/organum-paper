import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_35318_intake : Intake :=
  { source := "sha256:576ef815fa12aed9f3f96da14e6bc1d1dbc9168bee5fd78d66bed9119f3dfb02", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- which quantity of a pressure–composition–temperature (PCT) diagram a
    model–experiment comparison is about. -/
inductive PCTQuantity where
  /-- the hydrogen equilibrium pressure of a plateau. -/
  | plateauEquilibriumPressure
  /-- the hydrogen-to-metal composition width of a plateau (the extent of
      two-phase coexistence). -/
  | plateauCompositionWidth
  deriving DecidableEq, Repr

/-- a set of paired model-predicted and measured values over a list of
    conditions, as a paper describes it: what is compared, how each side was
    obtained, and how the conditions were chosen. -/
structure ModelExperimentComparison where
  /-- the model whose predictions are compared. -/
  model : String
  /-- the material systems compared. -/
  systems : String
  /-- the quantity compared. -/
  quantity : PCTQuantity
  /-- which plateau (phase transformation) the quantity belongs to. -/
  plateau : String
  /-- how the predicted values were obtained, and by whom. -/
  predictedBy : String
  /-- how the measured values were obtained, and where they come from. -/
  measuredBy : String
  /-- how the conditions were selected, and whether the model was fitted to them. -/
  selection : String
  /-- the number of paired conditions in the comparison. -/
  conditionCount : Nat

/-- the reported number of conditions of a comparison whose predicted value
    lies within a multiplicative factor `factor` of the measured value, as the
    paper words it, with the percentage as the paper prints it. Whether the
    bound is inclusive is not stated. -/
structure WithinFactorCount where
  /-- the comparison counted over. -/
  comparison : ModelExperimentComparison
  /-- the multiplicative factor of the criterion. -/
  factor : Rat
  /-- the number of conditions meeting the criterion. -/
  count : Nat
  /-- the percentage of conditions meeting it, as printed (percent). -/
  percentStated : Rat

/-- a summary statistic of a model–experiment comparison. -/
inductive ComparisonStatistic where
  /-- the mean over conditions of the absolute relative error, the relative
      error being (predicted − measured) / measured. -/
  | meanAbsoluteRelativeError
  deriving DecidableEq, Repr

/-- a reported summary statistic of a comparison, expressed in percent. -/
structure ComparisonPercentStatistic where
  /-- the comparison summarised. -/
  comparison : ModelExperimentComparison
  /-- which statistic. -/
  statistic : ComparisonStatistic
  /-- its value as printed, in percent. -/
  percent : Rat

/-- `count` out of `total`, as a percentage, rounds to `tenths` tenths of a
    percent: (tenths − ½)/10 ≤ 100·count/total < (tenths + ½)/10, written in
    whole numbers. -/
abbrev RoundsToTenthsPercent (count total tenths : Nat) : Prop :=
  (2 * tenths - 1) * total ≤ 2000 * count ∧ 2000 * count < (2 * tenths + 1) * total

/-- the comparison of second-plateau widths over the paper's full dataset. -/
private def widthComparison : ModelExperimentComparison :=
  { model := "single-global-parameter Gibbs free-energy model of this paper, built on CPA–KKR DFT formation enthalpies, a NIST molecular hydrogen reference and configurational entropy, with BCC, BCT and FCC branches",
    systems := "seven Ti–V–Nb-based random multicomponent alloys with Cr or Cr and Al additions",
    quantity := PCTQuantity.plateauCompositionWidth,
    plateau := "second plateau (BCT–FCC transformation)",
    predictedBy := "difference between the hydrogen-to-metal ratios at the two contact points of the BCT–FCC common tangent, computed in this paper",
    measuredBy := "estimated in this paper from experimental PCT data of the cited studies (Ferreira et al., Silva et al., Nygård et al., Strozi et al.) as the difference between the higher and lower hydrogen concentrations where the horizontal line at the experimental second-plateau pressure intersects absorption and/or desorption data points; an approximate estimate",
    selection := "all alloy–temperature conditions of the dataset; the model's single global parameter was fitted to these same conditions using pressures and widths jointly, so this is a global assessment, not an independent validation",
    conditionCount := 22 }

/-- the share of the paper's conditions whose calculated second-plateau width
    lies within a factor of 1.5 of the experimental estimate. -/
def R2dd0a0d4e89887b7 : Record WithinFactorCount :=
  { value :=
      { comparison := widthComparison,
        factor := (1.5 : Rat),
        count := 21,
        percentStated := (95.5 : Rat) },
    intake := arXiv_2611_35318_intake }

/-- the mean absolute relative error of the calculated second-plateau widths
    against the experimental estimates over the paper's conditions. -/
def R217e07aef18fb9cb : Record ComparisonPercentStatistic :=
  { value :=
      { comparison := widthComparison,
        statistic := ComparisonStatistic.meanAbsoluteRelativeError,
        percent := (26.1 : Rat) },
    intake := arXiv_2611_35318_intake }

/-- the share of the paper's conditions whose calculated second-plateau
    equilibrium pressure lies within a factor of 10 of the experimental value. -/
def R612e6592bf59e19c : Record WithinFactorCount :=
  { value :=
      { comparison :=
          { model := "single-global-parameter Gibbs free-energy model of this paper, built on CPA–KKR DFT formation enthalpies, a NIST molecular hydrogen reference and configurational entropy, with BCC, BCT and FCC branches",
            systems := "seven Ti–V–Nb-based random multicomponent alloys with Cr or Cr and Al additions",
            quantity := PCTQuantity.plateauEquilibriumPressure,
            plateau := "second plateau (BCT–FCC transformation)",
            predictedBy := "from the slope of the BCT–FCC common tangent (the common hydrogen chemical potential) converted to a hydrogen pressure, computed in this paper",
            measuredBy := "experimental second-plateau equilibrium pressures from PCT measurements of the cited studies (Ferreira et al., Silva et al., Nygård et al., Strozi et al.), taken as the average between absorption and desorption data",
            selection := "all alloy–temperature conditions of the dataset; the model's single global parameter was fitted to these same conditions using pressures and widths jointly, so this is a global assessment, not an independent validation",
            conditionCount := 22 },
        factor := (10 : Rat),
        count := 19,
        percentStated := (86.4 : Rat) },
    intake := arXiv_2611_35318_intake }

/-- Claim 1: Predicted plateau widths agree well with experiment: 95.5 percent are within a factor of 1.5, with a mean absolute relative error of 26.1 percent.

    Stated over the second-plateau width comparison: the share within a factor
    of 1.5 is printed as 95.5 percent and is 21 of 22 conditions rounded to one
    decimal, and the mean absolute relative error is 26.1 percent.
    not stated: agree well: the paper calls the width agreement good but gives no threshold or reference against which agreement counts as good. -/
theorem arXiv_2611_35318_claim_1 :
    R2dd0a0d4e89887b7.value.comparison.quantity = PCTQuantity.plateauCompositionWidth ∧
    R2dd0a0d4e89887b7.value.factor = (1.5 : Rat) ∧
    R2dd0a0d4e89887b7.value.percentStated = (95.5 : Rat) ∧
    RoundsToTenthsPercent R2dd0a0d4e89887b7.value.count
      R2dd0a0d4e89887b7.value.comparison.conditionCount 955 ∧
    R217e07aef18fb9cb.value.comparison.quantity = PCTQuantity.plateauCompositionWidth ∧
    R217e07aef18fb9cb.value.statistic = ComparisonStatistic.meanAbsoluteRelativeError ∧
    R217e07aef18fb9cb.value.percent = (26.1 : Rat) := by
  decide +kernel

/-- Claim 2: For equilibrium pressures, 86.4 percent of predictions lie within one order of magnitude of experimental values.

    One order of magnitude is the factor of 10 of the paper's criterion; the
    share is printed as 86.4 percent and is 19 of 22 conditions rounded to one
    decimal. -/
theorem arXiv_2611_35318_claim_2 :
    R612e6592bf59e19c.value.comparison.quantity = PCTQuantity.plateauEquilibriumPressure ∧
    R612e6592bf59e19c.value.factor = (10 : Rat) ∧
    R612e6592bf59e19c.value.percentStated = (86.4 : Rat) ∧
    RoundsToTenthsPercent R612e6592bf59e19c.value.count
      R612e6592bf59e19c.value.comparison.conditionCount 864 := by
  decide +kernel

/-!
Claim 3: This computationally efficient and physically transparent framework captures key PCT features and provides a baseline for broader alloy-space exploration.

No theorem: every part of the sentence is evaluative or programmatic, with no
measured quantity or stated criterion in the paper.
not stated: computationally efficient: no computational cost (time, CPU hours, scaling) is measured or compared in the paper.
not stated: physically transparent: the paper gives no test for transparency.
not stated: key PCT features: the paper does not list which features count as key or give a criterion for capturing them.
not stated: provides a baseline: a framing of the model's role, not an observable; the paper gives no test.
-/

end Organum
