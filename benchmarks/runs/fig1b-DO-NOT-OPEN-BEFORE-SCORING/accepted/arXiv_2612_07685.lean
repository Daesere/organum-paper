import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_07685_intake : Intake :=
  { source := "sha256:519e352fa7b2f505215e61397533fffa368887a8f5ba9ed5782778f76e66cb74", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- production mechanism of a hypothetical heavy neutral spin-zero boson in
    proton–proton collisions. -/
inductive SpinZeroProductionMode where
  /-- gluon–gluon fusion (ggF). -/
  | gluonGluonFusion
  /-- production in association with b-quarks (bbφ, bbA/H). -/
  | bQuarkAssociated
  deriving DecidableEq

/-- the largest local excess found when a resonance search is scanned over mass
    hypotheses: the local significance (in Gaussian standard deviations) that
    corresponds to the smallest local p-value of the background-only hypothesis,
    and the mass hypothesis where it occurs. It is a local significance: no
    correction for the number of mass hypotheses tried is applied. -/
structure LargestLocalExcessInMassScan where
  /-- the signal hypothesis that was scanned. -/
  signal : String
  /-- the production mode of the signal hypothesis. -/
  production : SpinZeroProductionMode
  /-- centre-of-mass energy of the proton–proton collision data, in TeV. -/
  sqrtS_TeV : Rat
  /-- local significance of the largest excess, in standard deviations. -/
  localSignificance_sigma : Rat
  /-- mass hypothesis at which the smallest local p-value occurs, in GeV. -/
  atMass_GeV : Rat
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- benchmark scenarios of the MSSM Higgs sector used to interpret searches for
    heavy neutral Higgs bosons. -/
inductive MSSMHiggsBenchmark where
  /-- the M_h^125 scenario (Bahl et al.), with comparatively heavy superpartners
      and a light CP-even Higgs mass close to 125 GeV. -/
  | mhOneTwentyFive
  deriving DecidableEq

/-- an exclusion of tan β values in an MSSM benchmark scenario at one value of
    the CP-odd Higgs-boson mass m_A: all values of tan β above the threshold are
    excluded at the given confidence level. -/
structure MSSMTanBetaExclusion where
  /-- the benchmark scenario. -/
  scenario : MSSMHiggsBenchmark
  /-- the CP-odd Higgs-boson mass m_A at which the exclusion holds, in TeV. -/
  mA_TeV : Rat
  /-- values of tan β above this are excluded. -/
  excludedAbove : Rat
  /-- confidence level of the exclusion, in percent. -/
  confidenceLevel_percent : Rat
  /-- the data the exclusion is derived from. -/
  dataUsed : String
  /-- where the value comes from. -/
  origin : String

/-- largest local excess in the gluon–gluon-fusion search, Run-two data. -/
def R26b5648fd3b4498f : Record LargestLocalExcessInMassScan :=
  { value :=
      { signal := "narrow-width neutral spin-zero resonance decaying into a pair of tau leptons"
        production := .gluonGluonFusion
        sqrtS_TeV := 13
        localSignificance_sigma := 2.1
        atMass_GeV := 300
        method := "local significance corresponding to the smallest local p-value of the background-only hypothesis over the scanned mass hypotheses"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- largest local excess in the b-associated search, Run-two data. -/
def Rdae1376152ea74c1 : Record LargestLocalExcessInMassScan :=
  { value :=
      { signal := "narrow-width neutral spin-zero resonance decaying into a pair of tau leptons"
        production := .bQuarkAssociated
        sqrtS_TeV := 13
        localSignificance_sigma := 2.1
        atMass_GeV := 350
        method := "local significance corresponding to the smallest local p-value of the background-only hypothesis over the scanned mass hypotheses"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- largest local excess in the gluon–gluon-fusion search, Run-three data. -/
def Radb1079ce8387bca : Record LargestLocalExcessInMassScan :=
  { value :=
      { signal := "narrow-width neutral spin-zero resonance decaying into a pair of tau leptons"
        production := .gluonGluonFusion
        sqrtS_TeV := 13.6
        localSignificance_sigma := 0.7
        atMass_GeV := 350
        method := "local significance corresponding to the smallest local p-value of the background-only hypothesis over the scanned mass hypotheses"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- largest local excess in the b-associated search, Run-three data. -/
def Rc174350e4a78f8f5 : Record LargestLocalExcessInMassScan :=
  { value :=
      { signal := "narrow-width neutral spin-zero resonance decaying into a pair of tau leptons"
        production := .bQuarkAssociated
        sqrtS_TeV := 13.6
        localSignificance_sigma := 1.3
        atMass_GeV := 350
        method := "local significance corresponding to the smallest local p-value of the background-only hypothesis over the scanned mass hypotheses"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- tan β exclusion in the M_h^125 scenario at the lower m_A point of the claim. -/
def R41d5d71c055247ee : Record MSSMTanBetaExclusion :=
  { value :=
      { scenario := .mhOneTwentyFive
        mA_TeV := 1
        excludedAbove := 8
        confidenceLevel_percent := 95
        dataUsed := "Run-two and Run-three proton–proton data combined"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- tan β exclusion in the M_h^125 scenario at the higher m_A point of the claim. -/
def R0b538a90fd4b515d : Record MSSMTanBetaExclusion :=
  { value :=
      { scenario := .mhOneTwentyFive
        mA_TeV := 1.5
        excludedAbove := 19
        confidenceLevel_percent := 95
        dataUsed := "Run-two and Run-three proton–proton data combined"
        origin := "this paper" }
    intake := arXiv_2612_07685_intake }

/-- Claim 1: No significant excess over the Standard Model background expectation is observed.

    Proved part: in every one of the four reported searches (ggF and bbφ, at
    13 TeV and at 13.6 TeV), the largest local excess has a local significance
    of at most 2.1 standard deviations.
    not stated: significant: the paper gives no threshold (number of standard deviations or p-value) above which an excess would count as significant, and reports no global significance. -/
theorem arXiv_2612_07685_claim_1 :
    ∀ r ∈ [R26b5648fd3b4498f.value, Rdae1376152ea74c1.value,
           Radb1079ce8387bca.value, Rc174350e4a78f8f5.value],
      r.localSignificance_sigma ≤ (2.1 : Rat) := by
  decide +kernel

/-- Claim 2: Values of $\tanβ>8$ ($>19$) are excluded at the 95% confidence level for neutral Higgs boson masses of $1.0$ ($1.5$) TeV.

    The paper reports these exclusions in the M_h^125 scenario as functions of the
    CP-odd Higgs-boson mass m_A, so "neutral Higgs boson masses" is read as m_A. -/
theorem arXiv_2612_07685_claim_2 :
    (R41d5d71c055247ee.value.scenario = .mhOneTwentyFive ∧
      R41d5d71c055247ee.value.mA_TeV = 1 ∧
      R41d5d71c055247ee.value.excludedAbove = 8 ∧
      R41d5d71c055247ee.value.confidenceLevel_percent = 95) ∧
    (R0b538a90fd4b515d.value.scenario = .mhOneTwentyFive ∧
      R0b538a90fd4b515d.value.mA_TeV = 1.5 ∧
      R0b538a90fd4b515d.value.excludedAbove = 19 ∧
      R0b538a90fd4b515d.value.confidenceLevel_percent = 95) :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩⟩

end Organum
