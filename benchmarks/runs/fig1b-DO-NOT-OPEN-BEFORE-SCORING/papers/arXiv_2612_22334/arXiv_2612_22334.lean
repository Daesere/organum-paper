import Organum.Core
import Organum.arXiv_2611_13643

namespace Organum

/-- how this file came in. -/
def arXiv_2612_22334_intake : Intake :=
  { source := "sha256:ae7323493ad70e3af000026673a151cf1e75582f815737e116924a61fbd570de", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+86bd79120805", submitter := "organum-reader" }

/-- An electron-positron data sample collected at a B factory. It is identified
    by experiment, collider, the kind of collisions, the resonance the beams are
    tuned to, and the integrated luminosity. It differs from `ColliderDataSet`,
    which gives the collision energy as a centre-of-mass energy in TeV. Here the
    energy is named only by the resonance, as B-factory papers state it. -/
structure BFactoryDataSet where
  /-- the experiment (detector collaboration). -/
  experiment : String
  /-- the collider. -/
  collider : String
  /-- the colliding beams, as described. -/
  collisions : String
  /-- the resonance at which the collisions take place. -/
  resonance : String
  /-- integrated luminosity in inverse femtobarns. -/
  integratedLuminosityInvFb : Rat
  deriving DecidableEq

/-- A determination of a parameter computed by combining several measured
    inputs. It holds the central value and the quoted uncertainties, in the
    order the paper gives them and each with its kind if stated. It also holds
    the data the inputs come from, whether they come from one data set, the
    analyses that produce them, and whether correlations between the inputs'
    uncertainties are taken into account (`none` = not stated). It differs from
    per-quantity measurement words such as `UpsilonTaggedMeanMultiplicity`,
    which describe one directly measured quantity rather than a combination of
    inputs. -/
structure CombinedParameterDetermination where
  /-- the parameter determined. -/
  parameter : String
  /-- the inputs combined. -/
  inputs : String
  /-- the central value (dimensionless here). -/
  value : Rat
  /-- the plus-or-minus uncertainties, in the order quoted, with their kind if stated. -/
  uncertainties : List (Rat × Option UncertaintyKind)
  /-- the data sets the inputs come from (`none` = not stated). -/
  dataSets : Option (List BFactoryDataSet)
  /-- whether all inputs come from a single data set (`none` = not stated). -/
  inputsFromSingleDataSet : Option Bool
  /-- the analyses that yield the inputs. -/
  analyses : List String
  /-- whether correlations between the input uncertainties are accounted for (`none` = not stated). -/
  accountsForInputCorrelations : Option Bool
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- What a paper reports about earlier work on determining a quantity. It says
    whether measurements of all needed inputs exist, which ones are cited, and
    whether any earlier determination of the quantity takes into account the
    correlations between the uncertainties of its inputs. -/
structure PriorDeterminationSurvey where
  /-- the quantity concerned. -/
  parameter : String
  /-- whether all inputs needed are stated to have been measured before. -/
  allInputsPreviouslyMeasured : Bool
  /-- the cited earlier measurements of the inputs. -/
  inputMeasurementsCited : List String
  /-- whether an earlier determination accounting for input correlations is stated to exist. -/
  correlationAwareDeterminationExists : Bool
  /-- where the statement comes from. -/
  origin : String

/-- The statistical significance, in standard deviations, reported for a decay
    mode's branching fraction in a given data set, with how it was obtained
    where stated. -/
structure DecayModeSignificance where
  /-- the decay mode. -/
  decay : String
  /-- the quantity whose significance is stated. -/
  quantity : String
  /-- the significance in standard deviations. -/
  significanceSigma : Rat
  /-- the data set. -/
  dataSet : BFactoryDataSet
  /-- how the significance was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- What a reported result's precision is compared with. -/
inductive PrecisionReference where
  /-- the current average of the Review of Particle Physics. -/
  | rppAverage
  /-- an earlier single measurement. -/
  | previousResult
  deriving DecidableEq, Repr

/-- A qualitative comparison, reported by a paper, between the precision of one
    of its results and that of a reference value the paper does not print. -/
structure PrecisionComparison where
  /-- the result compared. -/
  result : String
  /-- the quantity of that result. -/
  quantity : String
  /-- the kind of reference. -/
  reference : PrecisionReference
  /-- the source of the reference value. -/
  referenceSource : String
  /-- whether the result is stated to be more precise than the reference. -/
  morePrecise : Bool
  /-- where the comparison comes from. -/
  origin : String

/-- A result counts as world leading, as this file reads it, when the paper
    reports it as more precise than the current Review of Particle Physics
    average. -/
def PrecisionComparison.worldLeading (c : PrecisionComparison) : Bool :=
  match c.reference with
  | .rppAverage => c.morePrecise
  | .previousResult => false

/-- A theory's stated expectation that a quantity vanishes, with the stated
    size of the corrections to that expectation. -/
structure VanishingPrediction where
  /-- the quantity. -/
  quantity : String
  /-- the theory making the prediction. -/
  theory : String
  /-- whether the quantity is predicted to vanish. -/
  predictedToVanish : Bool
  /-- the size of corrections, as stated. -/
  correctionsStated : String
  /-- where the prediction comes from. -/
  origin : String

/-- The reported distance, in standard deviations, between a measured result
    and a reference value. -/
structure DeviationInSigma where
  /-- the measured quantity. -/
  result : String
  /-- the reference value, as described. -/
  reference : String
  /-- whether the reference is the Standard Model prediction. -/
  referenceIsStandardModelPrediction : Bool
  /-- the distance in standard deviations. -/
  nSigma : Rat
  /-- how the distance was computed. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- The Belle II data sample analysed. -/
def R06dcbd2dca227ce3 : Record BFactoryDataSet :=
  { value :=
      { experiment := "Belle II"
        collider := "SuperKEKB"
        collisions := "energy-asymmetric electron-positron collisions"
        resonance := "Upsilon(4S)"
        integratedLuminosityInvFb := 365 }
    intake := arXiv_2612_22334_intake }

/-- The isospin sum-rule parameter determined in this paper from the K*
    resonance results of its two Dalitz plot analyses. -/
def R33e7c6af938f552d : Record CombinedParameterDetermination :=
  { value :=
      { parameter := "isospin sum-rule parameter I_{K*pi}"
        inputs := "branching fractions and CP asymmetries of the K* resonances measured in this analysis"
        value := 0.50
        uncertainties := [(0.34, some .statistical), (0.11, some .systematic)]
        dataSets := some [{ experiment := "Belle II"
                            collider := "SuperKEKB"
                            collisions := "energy-asymmetric electron-positron collisions"
                            resonance := "Upsilon(4S)"
                            integratedLuminosityInvFb := 365 }]
        inputsFromSingleDataSet := some true
        analyses := ["Dalitz plot analysis of B-plus to K-zero pi-plus pi-zero",
                     "Dalitz plot analysis of B-zero to K-plus pi-minus pi-zero"]
        accountsForInputCorrelations := some true
        method := "measured; extended unbinned maximum-likelihood fits of both flavour samples in each channel; parameter calculated directly from the fit results; statistical uncertainty by bootstrap resampling of the data; systematic uncertainty from varied fits"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- The value of the isospin sum-rule parameter obtained from world-average
    inputs with no correlations assumed, as stated in this paper. -/
def R7c5b885218aa66dc : Record CombinedParameterDetermination :=
  { value :=
      { parameter := "isospin sum-rule parameter I_{K*pi}"
        inputs := "world averages of all inputs"
        value := 0.47
        uncertainties := [(0.40, none)]
        dataSets := none
        inputsFromSingleDataSet := some false
        analyses := []
        accountsForInputCorrelations := some false
        method := "combination of world-average inputs assuming no correlations; who performed the combination is not stated"
        origin := "stated in this paper; inputs from Review of Particle Physics world averages" }
    intake := arXiv_2612_22334_intake }

/-- The paper's account of earlier work toward determining the isospin
    sum-rule parameter. -/
def R365a4c67781f3ac7 : Record PriorDeterminationSurvey :=
  { value :=
      { parameter := "isospin sum-rule parameter I_{K*pi}"
        allInputsPreviouslyMeasured := true
        inputMeasurementsCited := ["PhysRevD.96.072001", "PhysRevD.83.112010"]
        correlationAwareDeterminationExists := false
        origin := "this paper's account of earlier work" }
    intake := arXiv_2612_22334_intake }

/-- Significance of the non-resonant B-plus to K-zero pi-plus pi-zero decay. -/
def R5d3f0b7064803487 : Record DecayModeSignificance :=
  { value :=
      { decay := "B-plus to K-zero pi-plus pi-zero, non-resonant"
        quantity := "branching fraction"
        significanceSigma := 3.2
        dataSet := { experiment := "Belle II"
                     collider := "SuperKEKB"
                     collisions := "energy-asymmetric electron-positron collisions"
                     resonance := "Upsilon(4S)"
                     integratedLuminosityInvFb := 365 }
        method := "not stated"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Significance of the B-zero to K2*(1980)-zero [to K-plus pi-minus] pi-zero branching fraction. -/
def R1f9fae4a35bb08d5 : Record DecayModeSignificance :=
  { value :=
      { decay := "B-zero to K2*(1980)-zero [to K-plus pi-minus] pi-zero"
        quantity := "branching fraction"
        significanceSigma := 2.2
        dataSet := { experiment := "Belle II"
                     collider := "SuperKEKB"
                     collisions := "energy-asymmetric electron-positron collisions"
                     resonance := "Upsilon(4S)"
                     integratedLuminosityInvFb := 365 }
        method := "not stated"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Significance of the B-zero to K3*(1780)-plus pi-minus branching fraction. -/
def Rec4212a688d7dfd9 : Record DecayModeSignificance :=
  { value :=
      { decay := "B-zero to K3*(1780)-plus pi-minus"
        quantity := "branching fraction"
        significanceSigma := 1.7
        dataSet := { experiment := "Belle II"
                     collider := "SuperKEKB"
                     collisions := "energy-asymmetric electron-positron collisions"
                     resonance := "Upsilon(4S)"
                     integratedLuminosityInvFb := 365 }
        method := "not stated"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Significance of the B-zero to rho3(1690)-minus K-plus branching fraction. -/
def Rb8d74819752ae44f : Record DecayModeSignificance :=
  { value :=
      { decay := "B-zero to rho3(1690)-minus K-plus"
        quantity := "branching fraction"
        significanceSigma := 0.9
        dataSet := { experiment := "Belle II"
                     collider := "SuperKEKB"
                     collisions := "energy-asymmetric electron-positron collisions"
                     resonance := "Upsilon(4S)"
                     integratedLuminosityInvFb := 365 }
        method := "not stated"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Precision of the inclusive B-zero to K-plus pi-minus pi-zero branching
    fraction compared with the current RPP average. -/
def R5e0a5ade5b1fc856 : Record PrecisionComparison :=
  { value :=
      { result := "inclusive B-zero to K-plus pi-minus pi-zero"
        quantity := "branching fraction"
        reference := .rppAverage
        referenceSource := "Review of Particle Physics, current average"
        morePrecise := true
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Precision of the inclusive B-zero to K-plus pi-minus pi-zero CP asymmetry
    compared with the current RPP average. -/
def Rf490406491f6a7ea : Record PrecisionComparison :=
  { value :=
      { result := "inclusive B-zero to K-plus pi-minus pi-zero"
        quantity := "direct CP asymmetry"
        reference := .rppAverage
        referenceSource := "Review of Particle Physics, current average"
        morePrecise := true
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- The Standard Model expectation for the isospin sum-rule parameter. -/
def Rc0d8a2f6fceed498 : Record VanishingPrediction :=
  { value :=
      { quantity := "isospin sum-rule parameter I_{K*pi}"
        theory := "Standard Model"
        predictedToVanish := true
        correctionsStated := "a few percent"
        origin := "cited: Bell:2015koa and K*_sum_rule" }
    intake := arXiv_2612_22334_intake }

/-- Distance of the measured isospin sum-rule parameter from the Standard Model
    prediction of zero. -/
def Racbf9a8a62a471c8 : Record DeviationInSigma :=
  { value :=
      { result := "isospin sum-rule parameter I_{K*pi}"
        reference := "zero, the Standard Model prediction"
        referenceIsStandardModelPrediction := true
        nSigma := 1.4
        method := "not stated"
        origin := "this paper (Belle II Collaboration)" }
    intake := arXiv_2612_22334_intake }

/-- Claim 1: We report the first determination of $I_{K^*π}$ extracted from a single dataset via Dalitz plot analyses of $B^+ \to K^0 π^+ π^0$ and $B^0 \to K^+ π^- π^0$ decays.

    Read as: this paper's determination of the parameter takes all its inputs
    from one data set, through Dalitz plot analyses of the two decays. "First"
    is tested against the paper's own account of earlier work. That account
    says no earlier determination takes the input correlations into account,
    and the only earlier value it states (from world averages) does not come
    from a single data set. -/
theorem arXiv_2612_22334_claim_1 :
    R33e7c6af938f552d.value.parameter = "isospin sum-rule parameter I_{K*pi}" ∧
    R33e7c6af938f552d.value.inputsFromSingleDataSet = some true ∧
    R33e7c6af938f552d.value.analyses =
      ["Dalitz plot analysis of B-plus to K-zero pi-plus pi-zero",
       "Dalitz plot analysis of B-zero to K-plus pi-minus pi-zero"] ∧
    R365a4c67781f3ac7.value.parameter = R33e7c6af938f552d.value.parameter ∧
    R365a4c67781f3ac7.value.correlationAwareDeterminationExists = false ∧
    R7c5b885218aa66dc.value.parameter = R33e7c6af938f552d.value.parameter ∧
    R7c5b885218aa66dc.value.inputsFromSingleDataSet = some false := by
  decide +kernel

/-- Claim 2: The analysis provides the first evidence for the non-resonant $B^+ \to K^0 π^+ π^0$ decay, the first determination of $B^0 \to K_2^*(1980)^0[\to K^+ π^-] π^0$, $B^0 \to K_3^*(1780)^+ π^-$ and $B^0 \to ρ_3(1690)^- K^+$ decays, as well as multiple world leading results.

    Proved part: the non-resonant decay's branching fraction is measured at
    3.2 sigma. The three named decays' branching fractions are determined, at
    2.2, 1.7 and 0.9 sigma. Two distinct results (the inclusive B-zero to
    K-plus pi-minus pi-zero branching fraction and CP asymmetry) are reported
    more precise than the current RPP average.

    not stated: first: the paper lists no earlier measurements of these decay modes against which priority could be checked.
    not stated: evidence: the paper gives no significance threshold for a result to count as evidence. -/
theorem arXiv_2612_22334_claim_2 :
    R5d3f0b7064803487.value.decay = "B-plus to K-zero pi-plus pi-zero, non-resonant" ∧
    R5d3f0b7064803487.value.significanceSigma = 3.2 ∧
    R1f9fae4a35bb08d5.value.decay = "B-zero to K2*(1980)-zero [to K-plus pi-minus] pi-zero" ∧
    R1f9fae4a35bb08d5.value.quantity = "branching fraction" ∧
    R1f9fae4a35bb08d5.value.significanceSigma = 2.2 ∧
    Rec4212a688d7dfd9.value.decay = "B-zero to K3*(1780)-plus pi-minus" ∧
    Rec4212a688d7dfd9.value.quantity = "branching fraction" ∧
    Rec4212a688d7dfd9.value.significanceSigma = 1.7 ∧
    Rb8d74819752ae44f.value.decay = "B-zero to rho3(1690)-minus K-plus" ∧
    Rb8d74819752ae44f.value.quantity = "branching fraction" ∧
    Rb8d74819752ae44f.value.significanceSigma = 0.9 ∧
    R5e0a5ade5b1fc856.value.worldLeading = true ∧
    Rf490406491f6a7ea.value.worldLeading = true ∧
    R5e0a5ade5b1fc856.value.quantity ≠ Rf490406491f6a7ea.value.quantity := by
  decide +kernel

/-- Claim 3: Combining our results for the $K^*$ resonances, we obtain $I_{K^*π} = 0.50 \pm 0.34 \pm 0.11$, where the first uncertainty is statistical and the second systematic. -/
theorem arXiv_2612_22334_claim_3 :
    R33e7c6af938f552d.value.parameter = "isospin sum-rule parameter I_{K*pi}" ∧
    R33e7c6af938f552d.value.inputs =
      "branching fractions and CP asymmetries of the K* resonances measured in this analysis" ∧
    R33e7c6af938f552d.value.value = 0.50 ∧
    R33e7c6af938f552d.value.uncertainties =
      [(0.34, some .statistical), (0.11, some .systematic)] := by
  decide +kernel

/-- Claim 4: The result is consistent with the Standard Model prediction at $1.4σ$ level.

    Proved part: the Standard Model predicts the parameter to vanish, and the
    measured parameter is reported 1.4 standard deviations from that
    prediction.

    not stated: consistent: the paper gives no threshold in standard deviations below which a result counts as consistent with a prediction. -/
theorem arXiv_2612_22334_claim_4 :
    Rc0d8a2f6fceed498.value.theory = "Standard Model" ∧
    Rc0d8a2f6fceed498.value.predictedToVanish = true ∧
    Rc0d8a2f6fceed498.value.quantity = R33e7c6af938f552d.value.parameter ∧
    Racbf9a8a62a471c8.value.result = R33e7c6af938f552d.value.parameter ∧
    Racbf9a8a62a471c8.value.referenceIsStandardModelPrediction = true ∧
    Racbf9a8a62a471c8.value.nSigma = 1.4 := by
  decide +kernel

end Organum
