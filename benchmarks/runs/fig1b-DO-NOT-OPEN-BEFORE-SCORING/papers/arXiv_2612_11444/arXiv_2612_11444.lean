import Organum.Core
import Organum.arXiv_2611_13643

namespace Organum

/-- how this file came in. -/
def arXiv_2612_11444_intake : Intake :=
  { source := "sha256:20d60c5aa0b3226037019b81039e912649a736262af02e98e26df55ed7daf856", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-- A collider data set as a paper describes it. It differs from
    `ColliderDataSet` in two ways. Centre-of-mass energy and integrated
    luminosity are optional (`none` = the paper does not state them), and the
    data-taking period is its own field. This lets data sets of cited results
    be recorded when their energy or luminosity is not printed. -/
structure DescribedDataSet where
  /-- the experiment that recorded the data. -/
  experiment : String
  /-- the colliding system. -/
  collision : String
  /-- the data-taking period as described. -/
  period : String
  /-- centre-of-mass energy in TeV, if stated. -/
  sqrtSTeV : Option Rat
  /-- integrated luminosity in inverse femtobarns, if stated. -/
  integratedLuminosityInvFb : Option Rat

/-- A reported significance, in standard deviations, of an excess of events
    over a background-only (null) hypothesis. It holds the observed value and,
    when stated, the value expected under a signal hypothesis. -/
structure ExcessSignificance where
  /-- the process whose signal is tested. -/
  process : String
  /-- the data sets the significance is computed from. -/
  dataSets : List DescribedDataSet
  /-- the null hypothesis the significance is computed against. -/
  nullHypothesis : String
  /-- observed significance, in standard deviations. -/
  observedSigma : Rat
  /-- expected significance, in standard deviations, if stated. -/
  expectedSigma : Option Rat
  /-- whether the expected significance is stated as the Standard Model expectation. -/
  expectedUnderStandardModel : Bool
  /-- whether the paper states that the result was reported as evidence for the process (`none` = not stated). -/
  reportedAsEvidence : Option Bool
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- A best-fit signal strength. This is the ratio of a measured
    cross-section (times branching ratio) to its Standard Model prediction.
    It carries upper and lower uncertainties as quoted. -/
structure SignalStrengthMeasurement where
  /-- how the signal strength is defined. -/
  definition : String
  /-- the data sets the fit uses. -/
  dataSets : List DescribedDataSet
  /-- best-fit value (dimensionless). -/
  bestFit : Rat
  /-- quoted upward uncertainty (dimensionless). -/
  plusUncertainty : Rat
  /-- quoted downward uncertainty (dimensionless, magnitude). -/
  minusUncertainty : Rat
  /-- the kind of the quoted uncertainty, if stated. -/
  uncertaintyKind : Option UncertaintyKind
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- Observed and expected significance of the H → μμ excess in the combined
    ATLAS Run-three and Run-two data sets. -/
def R1172aed7c3237934 : Record ExcessSignificance :=
  { value :=
      { process := "Higgs boson decay into two muons, H → μ+ μ-, in proton-proton collisions"
        dataSets :=
          [ { experiment := "ATLAS", collision := "proton-proton", period := "full Run-three"
              sqrtSTeV := some 13.6, integratedLuminosityInvFb := some 307 },
            { experiment := "ATLAS", collision := "proton-proton", period := "Run-two (previously published analysis)"
              sqrtSTeV := some 13, integratedLuminosityInvFb := some 140 } ]
        nullHypothesis := "background only (no H → μμ decay)"
        observedSigma := 4.3
        expectedSigma := some 3.0
        expectedUnderStandardModel := true
        reportedAsEvidence := none
        method := "simultaneous binned maximum-likelihood fit to dimuon invariant-mass distributions; profile-likelihood-ratio test statistic; combination of the Run-three analysis with the previously published Run-two analysis"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2612_11444_intake }

/-- Best-fit H → μμ signal strength from the combined ATLAS Run-three and
    Run-two data sets. -/
def R947fa5e9cbfe6367 : Record SignalStrengthMeasurement :=
  { value :=
      { definition := "ratio of the measured cross-section σ(pp → H → μ+ μ-) to its Standard Model prediction"
        dataSets :=
          [ { experiment := "ATLAS", collision := "proton-proton", period := "full Run-three"
              sqrtSTeV := some 13.6, integratedLuminosityInvFb := some 307 },
            { experiment := "ATLAS", collision := "proton-proton", period := "Run-two (previously published analysis)"
              sqrtSTeV := some 13, integratedLuminosityInvFb := some 140 } ]
        bestFit := 1.45
        plusUncertainty := 0.37
        minusUncertainty := 0.35
        uncertaintyKind := none
        method := "best fit of the combined Run-two and Run-three likelihood"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2612_11444_intake }

/-- The CMS Run-two H → μμ signal strength, as cited by this paper. -/
def Rb0816e2335a6dc85 : Record SignalStrengthMeasurement :=
  { value :=
      { definition := "measured pp → H → μμ cross-section divided by its Standard Model prediction"
        dataSets :=
          [ { experiment := "CMS", collision := "proton-proton", period := "Run-two"
              sqrtSTeV := none, integratedLuminosityInvFb := none } ]
        bestFit := 1.19
        plusUncertainty := 0.43
        minusUncertainty := 0.41
        uncertaintyKind := none
        method := "reported by the CMS Collaboration"
        origin := "cited work (CMS Collaboration), as quoted in this paper" }
    intake := arXiv_2612_11444_intake }

/-- The CMS Run-two H → μμ observed and expected significance, as cited by
    this paper, together with the paper's statement that it reported
    evidence. -/
def Rbb1fb9603a5fe8f4 : Record ExcessSignificance :=
  { value :=
      { process := "Higgs boson decay into two muons, H → μμ, in proton-proton collisions"
        dataSets :=
          [ { experiment := "CMS", collision := "proton-proton", period := "Run-two"
              sqrtSTeV := none, integratedLuminosityInvFb := none } ]
        nullHypothesis := "not stated in the quoted passage"
        observedSigma := 3.0
        expectedSigma := some 2.5
        expectedUnderStandardModel := false
        reportedAsEvidence := some true
        method := "reported by the CMS Collaboration"
        origin := "cited work (CMS Collaboration), as quoted in this paper" }
    intake := arXiv_2612_11444_intake }

/-- The previous ATLAS H → μμ signal strength (Run-two combined with the
    partial Run-three data set), as cited by this paper. -/
def R6b37b34e1f9dafaf : Record SignalStrengthMeasurement :=
  { value :=
      { definition := "signal strength: measured pp → H → μμ cross-section divided by its Standard Model prediction"
        dataSets :=
          [ { experiment := "ATLAS", collision := "proton-proton", period := "Run-two results"
              sqrtSTeV := none, integratedLuminosityInvFb := none },
            { experiment := "ATLAS", collision := "proton-proton", period := "partial Run-three data set"
              sqrtSTeV := none, integratedLuminosityInvFb := none } ]
        bestFit := 1.4
        plusUncertainty := 0.4
        minusUncertainty := 0.4
        uncertaintyKind := none
        method := "combination of the Run-two results with the partial Run-three data set"
        origin := "cited previous ATLAS publication, as quoted in this paper" }
    intake := arXiv_2612_11444_intake }

/-- The previous ATLAS H → μμ observed and expected significance, as cited
    by this paper, together with the paper's statement that it reported
    evidence. -/
def Rd4f0f01d49ac7953 : Record ExcessSignificance :=
  { value :=
      { process := "Higgs boson decay into two muons, H → μμ, in proton-proton collisions"
        dataSets :=
          [ { experiment := "ATLAS", collision := "proton-proton", period := "Run-two results"
              sqrtSTeV := none, integratedLuminosityInvFb := none },
            { experiment := "ATLAS", collision := "proton-proton", period := "partial Run-three data set"
              sqrtSTeV := none, integratedLuminosityInvFb := none } ]
        nullHypothesis := "not stated in the quoted passage"
        observedSigma := 3.4
        expectedSigma := some 2.5
        expectedUnderStandardModel := false
        reportedAsEvidence := some true
        method := "combination of the Run-two results with the partial Run-three data set"
        origin := "cited previous ATLAS publication, as quoted in this paper" }
    intake := arXiv_2612_11444_intake }

/-- Claim 1: Combining the two data-sets, an excess of events over the background is observed with a significance of $4.3 σ$ ($3.0 σ$ expected in the Standard Model).

    Read as: the significance record for the combination of the two data sets
    (Run-three and Run-two) has observed value 4.3 standard deviations and an
    expected value of 3.0 standard deviations under the Standard Model. -/
theorem arXiv_2612_11444_claim_1 :
    R1172aed7c3237934.value.dataSets.length = 2 ∧
    R1172aed7c3237934.value.observedSigma = 4.3 ∧
    R1172aed7c3237934.value.expectedSigma = some 3.0 ∧
    R1172aed7c3237934.value.expectedUnderStandardModel = true := by
  decide +kernel

/-- Claim 3: This result represents the most precise measurement of this process to date, providing strong evidence for the $H \rightarrow μ^{+} μ^{-}$ decay and serving as a direct test of Yukawa couplings to a second-generation fermion.

    Read as follows. Both quoted uncertainties of the combined signal strength
    are smaller than those of the most recent prior results the paper cites:
    the CMS Run-two result and the previous ATLAS result. Those two prior
    results are stated to have reported evidence for the process. The combined
    observed significance exceeds the observed significance of each of them.

    not stated: strong: the paper gives no significance threshold or other criterion for evidence to count as strong.
    not stated: direct test: the paper gives no criterion for a measurement to count as a direct test of the Yukawa coupling. -/
theorem arXiv_2612_11444_claim_3 :
    R947fa5e9cbfe6367.value.dataSets.length = 2 ∧
    R947fa5e9cbfe6367.value.plusUncertainty < Rb0816e2335a6dc85.value.plusUncertainty ∧
    R947fa5e9cbfe6367.value.minusUncertainty < Rb0816e2335a6dc85.value.minusUncertainty ∧
    R947fa5e9cbfe6367.value.plusUncertainty < R6b37b34e1f9dafaf.value.plusUncertainty ∧
    R947fa5e9cbfe6367.value.minusUncertainty < R6b37b34e1f9dafaf.value.minusUncertainty ∧
    Rbb1fb9603a5fe8f4.value.reportedAsEvidence = some true ∧
    Rd4f0f01d49ac7953.value.reportedAsEvidence = some true ∧
    Rbb1fb9603a5fe8f4.value.observedSigma < R1172aed7c3237934.value.observedSigma ∧
    Rd4f0f01d49ac7953.value.observedSigma < R1172aed7c3237934.value.observedSigma := by
  decide +kernel

end Organum
