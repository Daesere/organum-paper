import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4323670390_intake : Intake :=
  { source := "sha256:0d651f1f92a6325de8972c6be2af95fd20a73818a265943e9a842f498beffd29", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8d33999d9099", submitter := "organum-reader" }

/-- The sales channel a retail model describes. `offline`: consumers pick up and buy
    products on site, so the model has no return loss and no logistics, holding or
    shortage cost terms. `online`: consumers cannot inspect products, so the profit
    function also carries logistics, return, holding and shortage costs. -/
inductive RetailChannel where
  /-- on-site sales, no returns. -/
  | offline
  /-- online sales with returns, logistics, holding and shortage costs. -/
  | online
  deriving DecidableEq, Repr

/-- A pricing policy compared in a numerical study of a periodic retail model in which
    every period is a discount stage (leftover stock) followed by a regular-sales stage
    (fresh stock). `twoStageDynamic` sets a discount price and a regular price, plus the
    order quantity, period by period. `commonSinglePricing` is the static benchmark with
    one order quantity and one regular price held over all periods. -/
inductive StagePricingPolicy where
  /-- per-period order quantity, regular price and discount price. -/
  | twoStageDynamic
  /-- fixed order quantity and a single regular price in every period. -/
  | commonSinglePricing
  deriving DecidableEq, Repr

/-- A parameter value as a source gives it. `num` is a number read cleanly from the
    source. `asPrinted` keeps the source's own characters when the numeral as it reaches
    us is not a clean decimal (for example a decimal point rendered as another symbol in
    the source text). The text is kept as printed and not reinterpreted. -/
inductive PrintedValue where
  /-- a cleanly stated number. -/
  | num (v : Rat)
  /-- the value's characters exactly as the source text gives them. -/
  | asPrinted (text : String)
  deriving DecidableEq, Repr

/-- The setting of one numerical experiment on a multi-period two-stage retail model
    (discount stage followed by regular stage in each period). It records the
    parameter values the paper states. `none` means the paper gives no value. -/
structure PeriodicRetailExperiment where
  /-- the channel the model describes. -/
  channel : RetailChannel
  /-- number of periods in the planning horizon. -/
  periods : Nat
  /-- portion of strategic (forward-buying) consumers (the paper's q). -/
  strategicPortion : PrintedValue
  /-- the demand-split portion between the two stages (the paper's a). -/
  demandSplitPortion : PrintedValue
  /-- discount factor of the dynamic programme. -/
  discountFactor : Rat
  /-- inventory at the start of the horizon. -/
  initialInventory : Rat
  /-- unit logistics cost. For the offline model this is not a term of the profit. -/
  unitLogisticsCost : Option Rat
  /-- unit holding cost. For the offline model this is not a term of the profit. -/
  unitHoldingCost : Option PrintedValue
  /-- unit shortage cost. For the offline model this is not a term of the profit. -/
  unitShortageCost : Option PrintedValue
  /-- ratio of returned products. In the online model it is a random variable on [0,1] whose value or distribution in the study is not given. -/
  returnRatio : Option Rat
  /-- whether returned goods may be resold in the discount stage. -/
  returnsResoldInDiscountStage : Bool
  /-- upper bound of the uniform demand distribution. -/
  demandUpperBound : Option Rat
  /-- unit purchase cost. -/
  unitPurchaseCost : Option Rat
  /-- unit disposal cost of inventory left after the last period. -/
  unitDisposalCost : Option Rat
  /-- the tool used to compute the solution. -/
  solver : String
  deriving DecidableEq, Repr

/-- A profit figure that a numerical study reports for one pricing policy in one
    experiment, computed from the model. It is not observed in a market. -/
structure PolicyProfitResult where
  /-- the experiment's setting. -/
  experiment : PeriodicRetailExperiment
  /-- the policy whose profit this is. -/
  policy : StagePricingPolicy
  /-- the profit as printed. -/
  profit : Rat
  /-- the unit of the profit. The paper states none. -/
  profitUnit : Option String
  /-- where the figure sits in the paper's table and what it covers. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A percentage increase in profit of one policy over another that a paper states in
    its text for a numerical experiment. -/
structure ReportedProfitIncrease where
  /-- the experiment's setting. -/
  experiment : PeriodicRetailExperiment
  /-- the policy whose profit is higher. -/
  improved : StagePricingPolicy
  /-- the policy it is compared to. -/
  baseline : StagePricingPolicy
  /-- the increase, in percent. -/
  increasePercent : Rat
  /-- whether the paper qualifies the figure as approximate ("about"). -/
  approximate : Bool
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- Offline study, two-stage dynamic pricing: the reported profit. -/
def Rf43edabec7f83451 : Record PolicyProfitResult :=
  { value :=
      { experiment :=
          { channel := .offline, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := none, unitHoldingCost := none, unitShortageCost := none,
            returnRatio := none, returnsResoldInDiscountStage := false,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox of Matlab software" },
        policy := .twoStageDynamic, profit := 303.21, profitUnit := none,
        placement := "column Profit a of the offline results table, printed once on the last period's row; whether it is the discounted total over the horizon is not stated",
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Offline study, common single pricing: the reported profit. -/
def R2ff01017d36fcbf3 : Record PolicyProfitResult :=
  { value :=
      { experiment :=
          { channel := .offline, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := none, unitHoldingCost := none, unitShortageCost := none,
            returnRatio := none, returnsResoldInDiscountStage := false,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox of Matlab software" },
        policy := .commonSinglePricing, profit := 283.62, profitUnit := none,
        placement := "column Profit b of the offline results table, printed once on the last period's row; whether it is the discounted total over the horizon is not stated",
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Online study (returns resold in the discount stage), two-stage dynamic pricing: the reported profit. -/
def Rcf7f3a69c2afde8a : Record PolicyProfitResult :=
  { value :=
      { experiment :=
          { channel := .online, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := some 1, unitHoldingCost := some (.asPrinted "0:5"),
            unitShortageCost := some (.asPrinted "0:5"),
            returnRatio := none, returnsResoldInDiscountStage := true,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox using Matlab software" },
        policy := .twoStageDynamic, profit := 695.52, profitUnit := none,
        placement := "column Profit a of the online results table, printed once on the last period's row; whether it is the discounted total over the horizon is not stated",
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Online study (returns resold in the discount stage), common single pricing: the reported profit. -/
def R31374228bea37cbc : Record PolicyProfitResult :=
  { value :=
      { experiment :=
          { channel := .online, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := some 1, unitHoldingCost := some (.asPrinted "0:5"),
            unitShortageCost := some (.asPrinted "0:5"),
            returnRatio := none, returnsResoldInDiscountStage := true,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox using Matlab software" },
        policy := .commonSinglePricing, profit := 604.14, profitUnit := none,
        placement := "column Profit b of the online results table, printed once on the last period's row; whether it is the discounted total over the horizon is not stated",
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Offline study: the profit increase of dynamic over single pricing as stated in the text. -/
def R1c8a34b1cdabd813 : Record ReportedProfitIncrease :=
  { value :=
      { experiment :=
          { channel := .offline, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := none, unitHoldingCost := none, unitShortageCost := none,
            returnRatio := none, returnsResoldInDiscountStage := false,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox of Matlab software" },
        improved := .twoStageDynamic, baseline := .commonSinglePricing,
        increasePercent := 6.9, approximate := false,
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Online study: the profit increase of dynamic pricing and inventory control over single pricing as stated in the text. -/
def R8939429b01b8596b : Record ReportedProfitIncrease :=
  { value :=
      { experiment :=
          { channel := .online, periods := 10, strategicPortion := .asPrinted "0:5",
            demandSplitPortion := .asPrinted "0:5", discountFactor := 0.9, initialInventory := 0,
            unitLogisticsCost := some 1, unitHoldingCost := some (.asPrinted "0:5"),
            unitShortageCost := some (.asPrinted "0:5"),
            returnRatio := none, returnsResoldInDiscountStage := true,
            demandUpperBound := none, unitPurchaseCost := none, unitDisposalCost := none,
            solver := "optimization toolbox using Matlab software" },
        improved := .twoStageDynamic, baseline := .commonSinglePricing,
        increasePercent := 15.13, approximate := true,
        source := "this paper, numerical study computed by the authors" },
    intake := W4323670390_intake }

/-- Claim 1: which is comparatively analyzed to dominate the related static strategy

    The paper's test for "better" is the profit comparison it states: "According to the
    final profit margin of the two decision-making strategies". The comparison is made in
    the two numerical studies the paper reports, offline and online. In each, the profit
    of the two-stage dynamic policy exceeds the profit of common single pricing. -/
theorem W4323670390_claim_1 :
    (Rf43edabec7f83451.value.experiment.channel = .offline ∧
     R2ff01017d36fcbf3.value.experiment.channel = .offline ∧
     Rf43edabec7f83451.value.policy = .twoStageDynamic ∧
     R2ff01017d36fcbf3.value.policy = .commonSinglePricing ∧
     Rf43edabec7f83451.value.profit > R2ff01017d36fcbf3.value.profit) ∧
    (Rcf7f3a69c2afde8a.value.experiment.channel = .online ∧
     R31374228bea37cbc.value.experiment.channel = .online ∧
     Rcf7f3a69c2afde8a.value.policy = .twoStageDynamic ∧
     R31374228bea37cbc.value.policy = .commonSinglePricing ∧
     Rcf7f3a69c2afde8a.value.profit > R31374228bea37cbc.value.profit) := by
  decide +kernel

end Organum
