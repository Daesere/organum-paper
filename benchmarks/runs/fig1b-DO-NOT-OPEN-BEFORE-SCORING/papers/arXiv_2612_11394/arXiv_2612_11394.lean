import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_11394_intake : Intake :=
  { source := "sha256:5fc99281e33146d7a74073a8d5204a40ef5193915aa4e8a446f749b8f02860ef", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- unit in which a particle mass is written, in natural units (c = 1). -/
inductive ParticleMassUnit where
  /-- giga-electronvolt. -/
  | GeV
  /-- tera-electronvolt. -/
  | TeV
  deriving Repr, DecidableEq

/-- a particle mass as a paper writes it: an amount with its unit, not converted. -/
structure StatedParticleMass where
  /-- the number as written. -/
  amount : Rat
  /-- the unit it is written in. -/
  unit   : ParticleMassUnit
  deriving Repr, DecidableEq

/-- benchmark signal processes of searches for heavy, singly charged long-lived particles
    in proton–proton collisions. -/
inductive SMPSignalModel where
  /-- Drell–Yan pair production of the lighter stau mass eigenstate (mostly right-handed). -/
  | stauOnePair
  /-- Drell–Yan pair production of the heavier stau mass eigenstate (mostly left-handed). -/
  | stauTwoPair
  /-- Drell–Yan pair production of mass-degenerate, chirally pure left- and right-handed staus
      (diagonal mixing matrix). -/
  | stauLRPair
  /-- Drell–Yan pair production of the lightest chargino in a pure-wino AMSB scenario. -/
  | charginoPair
  /-- pair production of long-lived gluinos that hadronise into R-hadrons
      (split-SUSY-inspired simplified model). -/
  | gluinoRHadronPair
  deriving Repr, DecidableEq

/-- what a search assumes about the lifetime of its signal particles. -/
inductive SMPLifetimeAssumption where
  /-- the particle lives long enough to traverse the entire detector volume without decaying. -/
  | traversesDetectorWithoutDecaying
  /-- some other lifetime, described in words. -/
  | other (description : String)
  deriving Repr, DecidableEq

/-- a lower limit on the mass of a pair-produced signal particle, as a search reports it:
    pair production is excluded for masses below `observed`, at `confidenceLevelPercent` CL. -/
structure MassExclusionLimit where
  /-- the signal process. -/
  model : SMPSignalModel
  /-- the lifetime assumed for the signal particles. -/
  lifetime : SMPLifetimeAssumption
  /-- the observed lower mass limit. -/
  observed : StatedParticleMass
  /-- the expected lower mass limit, if given. -/
  expected : Option StatedParticleMass
  /-- confidence level of the exclusion, in percent. -/
  confidenceLevelPercent : Rat
  /-- how the limit was obtained. -/
  method : String
  /-- the data the limit comes from. -/
  dataset : String
  deriving Repr

/-- a lower mass limit from an earlier search, as a later paper reports it when comparing.
    Differs from `MassExclusionLimit`: it names the cited analysis and its luminosity, and has
    no expected limit or method, since the citing paper gives only the observed value. -/
structure PriorMassExclusionLimit where
  /-- the signal process. -/
  model : SMPSignalModel
  /-- the earlier observed lower mass limit. -/
  limit : StatedParticleMass
  /-- the earlier analysis, in words. -/
  analysis : String
  /-- its integrated luminosity in inverse femtobarns, if the citing paper gives it. -/
  integratedLuminosityInvFb : Option Rat
  /-- conditions under which the earlier limit holds, as the citing paper states them. -/
  conditions : String
  /-- the citation. -/
  reference : String
  deriving Repr

/-- a paper's report on whether any earlier search interpreted its results in a given signal model. -/
structure PriorInterpretationReport where
  /-- the signal process. -/
  model : SMPSignalModel
  /-- whether the paper reports an earlier interpretation in this model. -/
  earlierInterpretationReported : Bool
  /-- what the report rests on. -/
  basis : String
  deriving Repr

/-- the observed mass limit `now` is strictly higher than the earlier limit `before`,
    for the same signal model and written in the same unit. -/
def ImprovesMassLimit (now : MassExclusionLimit) (before : PriorMassExclusionLimit) : Prop :=
  before.model = now.model ∧ before.limit.unit = now.observed.unit ∧
    before.limit.amount < now.observed.amount

/-- how this paper obtains its mass limits. -/
private def thisSearchMethod : String :=
  "lower mass limit at the intersection of the cross-section upper limit with the predicted theoretical cross-section (NLO+NLL); CLs prescription with pseudo-experiments, a signal point is excluded when CLs falls below 5%; TRExFitter; all three signal regions (two slow tracks; one slow track and one muon; one slow track and no muon) and their low-mass control regions fitted simultaneously"

/-- the data this paper's limits come from. -/
private def thisSearchDataset : String :=
  "ATLAS, sqrt(s) = 13 TeV pp collisions recorded 2015-2018, 140 fb^-1; slow-track candidates in the muon-spectrometer barrel with velocity from RPC time-of-flight, mass m = p/(beta gamma); signal from MadGraph5_aMC@NLO + Pythia 8 simulation"

/-- the earlier ATLAS analysis cited for the lighter stau. -/
private def priorAtlasSmpAnalysis : String :=
  "previous ATLAS SMP analysis at sqrt(s) = 13 TeV"

/-- citation of the earlier ATLAS SMP analysis. -/
private def priorAtlasSmpRef : String := "SUSY-2016-32"

/-- the earlier CMS analysis cited for chirally pure staus. -/
private def priorCmsAnalysis : String :=
  "CMS heavy stable charged particle (dE/dx-based) search at sqrt(s) = 13 TeV"

/-- citation of the earlier CMS analysis. -/
private def priorCmsRef : String := "CMS-EXO-18-002"

/-- the earlier ATLAS pixel dE/dx and calorimeter time-of-flight analysis. -/
private def priorAtlasPixelAnalysis : String :=
  "latest Run 2 ATLAS search using large specific ionisation in the pixel detector and time-of-flight in the hadronic calorimeter"

/-- citation of the earlier ATLAS pixel dE/dx analysis. -/
private def priorAtlasPixelRef : String := "HMBS-2024-68"

/-- this paper's observed (expected) lower mass limit for pair production of the lighter stau
    mass eigenstate, assumed to traverse the detector without decaying. -/
def Ref5612737cd05f6c : Record MassExclusionLimit :=
  { value :=
      { model := .stauOnePair
        lifetime := .traversesDetectorWithoutDecaying
        observed := { amount := 615, unit := .GeV }
        expected := some { amount := 620, unit := .GeV }
        confidenceLevelPercent := 95
        method := thisSearchMethod
        dataset := thisSearchDataset }
    intake := arXiv_2612_11394_intake }

/-- this paper's observed (expected) lower mass limit for pair production of the heavier stau
    mass eigenstate, assumed to traverse the detector without decaying. -/
def R2c161a09a7ec0567 : Record MassExclusionLimit :=
  { value :=
      { model := .stauTwoPair
        lifetime := .traversesDetectorWithoutDecaying
        observed := { amount := 725, unit := .GeV }
        expected := some { amount := 730, unit := .GeV }
        confidenceLevelPercent := 95
        method := thisSearchMethod
        dataset := thisSearchDataset }
    intake := arXiv_2612_11394_intake }

/-- this paper's observed (expected) lower mass limit for pair production of chirally pure,
    mass-degenerate left- and right-handed staus, assumed to traverse the detector without decaying. -/
def R7b4d97b0ee2a4552 : Record MassExclusionLimit :=
  { value :=
      { model := .stauLRPair
        lifetime := .traversesDetectorWithoutDecaying
        observed := { amount := 790, unit := .GeV }
        expected := some { amount := 800, unit := .GeV }
        confidenceLevelPercent := 95
        method := thisSearchMethod
        dataset := thisSearchDataset }
    intake := arXiv_2612_11394_intake }

/-- this paper's observed (expected) lower mass limit for pair production of the lightest
    chargino, assumed to traverse the detector without decaying. -/
def Ra12d4f7726e1ed86 : Record MassExclusionLimit :=
  { value :=
      { model := .charginoPair
        lifetime := .traversesDetectorWithoutDecaying
        observed := { amount := 1230, unit := .GeV }
        expected := some { amount := 1280, unit := .GeV }
        confidenceLevelPercent := 95
        method := thisSearchMethod
        dataset := thisSearchDataset }
    intake := arXiv_2612_11394_intake }

/-- this paper's observed (expected) lower mass limit for pair production of gluinos forming
    R-hadrons, assumed to traverse the detector without decaying. -/
def R8d2e012195601479 : Record MassExclusionLimit :=
  { value :=
      { model := .gluinoRHadronPair
        lifetime := .traversesDetectorWithoutDecaying
        observed := { amount := 2.1, unit := .TeV }
        expected := some { amount := 2.13, unit := .TeV }
        confidenceLevelPercent := 95
        method := thisSearchMethod
        dataset := thisSearchDataset }
    intake := arXiv_2612_11394_intake }

/-- the previous ATLAS lower mass limit for the lighter stau, as this paper cites it. -/
def R99b71ac0713f1cc1 : Record PriorMassExclusionLimit :=
  { value :=
      { model := .stauOnePair
        limit := { amount := 430, unit := .GeV }
        analysis := priorAtlasSmpAnalysis
        integratedLuminosityInvFb := some 36.1
        conditions := "reported by this paper as the previous limit; not re-derived here"
        reference := priorAtlasSmpRef }
    intake := arXiv_2612_11394_intake }

/-- the previous CMS lower mass limit for chirally pure staus, as this paper cites it. -/
def Rd4d5cd71e4c035c1 : Record PriorMassExclusionLimit :=
  { value :=
      { model := .stauLRPair
        limit := { amount := 690, unit := .GeV }
        analysis := priorCmsAnalysis
        integratedLuminosityInvFb := some 101
        conditions := "detector-stable staus; reported by this paper, not re-derived here"
        reference := priorCmsRef }
    intake := arXiv_2612_11394_intake }

/-- the previous ATLAS pixel dE/dx search's lower mass limit for chirally pure staus,
    at the longest lifetime it considered, as this paper cites it. -/
def Rc5b7d1cc2c7d76dc : Record PriorMassExclusionLimit :=
  { value :=
      { model := .stauLRPair
        limit := { amount := 460, unit := .GeV }
        analysis := priorAtlasPixelAnalysis
        integratedLuminosityInvFb := none
        conditions := "at the longest lifetime considered in that search; reported by this paper, not re-derived here"
        reference := priorAtlasPixelRef }
    intake := arXiv_2612_11394_intake }

/-- this paper's report that no earlier search interpreted its results for heavier-stau pair production. -/
def R557b17a133221aef : Record PriorInterpretationReport :=
  { value :=
      { model := .stauTwoPair
        earlierInterpretationReported := false
        basis := "the paper's comparison table lists no previous limit, analysis or reference for this model and the text calls its result the first interpretation" }
    intake := arXiv_2612_11394_intake }

/-- Claim 1: No significant deviations from the expected Standard Model background are observed
    No theorem is written for this claim: without a test for its key word it cannot be stated
    over the yield records without changing its meaning.
    not stated: significant: the paper gives no significance test or threshold for comparing observed and expected signal-region yields; its CLs 5% criterion is for excluding signal points and its p-value test is for the low-mass validation regions -/
def arXiv_2612_11394_claim_1_note : String :=
  "claim 1 has no theorem: the key word has no test in the paper"

/-- Claim 2: Pair production of detector-stable $\tildeτ_{1}$ and $\tildeτ_{2}$ particles is excluded for masses below 615 GeV and 725 GeV, respectively -/
theorem arXiv_2612_11394_claim_2 :
    Ref5612737cd05f6c.value.model = .stauOnePair ∧
    Ref5612737cd05f6c.value.lifetime = .traversesDetectorWithoutDecaying ∧
    Ref5612737cd05f6c.value.observed = { amount := 615, unit := .GeV } ∧
    R2c161a09a7ec0567.value.model = .stauTwoPair ∧
    R2c161a09a7ec0567.value.lifetime = .traversesDetectorWithoutDecaying ∧
    R2c161a09a7ec0567.value.observed = { amount := 725, unit := .GeV } :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: production of meta-stable chirally pure $\tildeτ_\mathrm{L+R}$ pairs is excluded for $\tildeτ_\mathrm{L+R}$ masses below 790 GeV -/
theorem arXiv_2612_11394_claim_3 :
    R7b4d97b0ee2a4552.value.model = .stauLRPair ∧
    R7b4d97b0ee2a4552.value.lifetime = .traversesDetectorWithoutDecaying ∧
    R7b4d97b0ee2a4552.value.observed = { amount := 790, unit := .GeV } :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 4: Pair production of detector-stable charginos $\tildeχ_{1}^{\pm}$ is excluded for masses below 1230 GeV -/
theorem arXiv_2612_11394_claim_4 :
    Ra12d4f7726e1ed86.value.model = .charginoPair ∧
    Ra12d4f7726e1ed86.value.lifetime = .traversesDetectorWithoutDecaying ∧
    Ra12d4f7726e1ed86.value.observed = { amount := 1230, unit := .GeV } :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 5: pair production of gluinos $\tilde{g}$ that form $R$-hadrons is excluded for masses below 2.1 TeV -/
theorem arXiv_2612_11394_claim_5 :
    R8d2e012195601479.value.model = .gluinoRHadronPair ∧
    R8d2e012195601479.value.observed = { amount := 2.1, unit := .TeV } :=
  ⟨rfl, rfl⟩

/-- Claim 6: The sensitivity to $\tildeτ$-sleptons is significantly better than in previous searches for $\tildeτ_{1}$ and $\tildeτ_\mathrm{L+R}$
    Sensitivity is compared through the observed mass limits, as the paper does ("improving the
    mass bounds"): the lighter-stau limit exceeds the previous ATLAS limit, and the chirally pure
    stau limit exceeds both the previous CMS limit and the previous ATLAS pixel dE/dx limit.
    not stated: significantly: the paper gives the improvements but no criterion for when an improvement in sensitivity is significant -/
theorem arXiv_2612_11394_claim_6 :
    ImprovesMassLimit Ref5612737cd05f6c.value R99b71ac0713f1cc1.value ∧
    ImprovesMassLimit R7b4d97b0ee2a4552.value Rd4d5cd71e4c035c1.value ∧
    ImprovesMassLimit R7b4d97b0ee2a4552.value Rc5b7d1cc2c7d76dc.value :=
  ⟨(by unfold ImprovesMassLimit; exact ⟨rfl, rfl, by decide +kernel⟩),
   (by unfold ImprovesMassLimit; exact ⟨rfl, rfl, by decide +kernel⟩),
   (by unfold ImprovesMassLimit; exact ⟨rfl, rfl, by decide +kernel⟩)⟩

/-- Claim 7: an interpretation for $\tildeτ_{2}$ production is presented for the first time
    The paper presents a mass limit for heavier-stau pair production, and reports that no earlier
    search interpreted its results in that model. -/
theorem arXiv_2612_11394_claim_7 :
    R2c161a09a7ec0567.value.model = .stauTwoPair ∧
    R557b17a133221aef.value.model = .stauTwoPair ∧
    R557b17a133221aef.value.earlierInterpretationReported = false :=
  ⟨rfl, rfl, rfl⟩

end Organum
