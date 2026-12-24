import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2611_02183_intake : Intake :=
  { source := "sha256:8402db823384b1ecbf5d3994692cd9d50968a519df38ec4bcc7277d7aeb7b43c", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A simplified supersymmetric model spectrum (SMS) used to interpret a
    collider search, named by what is pair-produced and how it decays.
    No library word names supersymmetric simplified models. -/
inductive SusySimplifiedModelSpectrum where
  /-- chargino pair production, each chargino decaying to a lepton, a neutrino
      and the lightest neutralino through an intermediate charged slepton or
      sneutrino (each chain with half the branching fraction), with degenerate
      sleptons at the average of the chargino and neutralino masses -/
  | charginoPairViaSleptons
  /-- chargino pair production, each chargino decaying to a W boson and the
      lightest neutralino -/
  | charginoPairToWNeutralino
  /-- top squark pair production, each top squark decaying to a top quark and
      the lightest neutralino -/
  | topSquarkPairToTopNeutralino
  /-- top squark pair production, each top squark decaying to a bottom quark and
      a chargino that decays to a W boson and the lightest neutralino -/
  | topSquarkPairToBottomChargino
  /-- charged slepton pair production, each slepton decaying to a charged lepton
      and the lightest neutralino -/
  | sleptonPairToLeptonNeutralino

/-- The kind of supersymmetric particle whose mass an exclusion refers to. -/
inductive SupersymmetricParticleKind where
  /-- the lightest chargino -/
  | chargino
  /-- the lightest neutralino -/
  | neutralino
  /-- the lighter top squark -/
  | topSquark
  /-- a charged slepton -/
  | slepton

/-- The part of a two-mass exclusion plane at which a stated mass reach holds. -/
inductive SMSExclusionReachCondition where
  /-- for a massless lightest neutralino -/
  | lightestNeutralinoMassless
  /-- for a chargino mass around the given value, in GeV -/
  | charginoMassAround (massGeV : Rat)
  /-- in the compressed region where the top squark–neutralino mass splitting
      lies between the W boson mass and the top quark mass -/
  | stopNeutralinoSplittingBetweenWAndTopMass
  /-- the text states no condition -/
  | noneStated

/-- The reach of an exclusion region in the plane of two sparticle masses of a
    simplified supersymmetric model: up to which mass of one particle the
    region extends, as a single value (`reachLow = reachHigh`) or as a range
    when the reach varies across the stated part of the plane.
    Differs from `MSSMTanBetaExclusion` (tan β excluded above a threshold at a
    fixed m_A) and from `ObservedExpectedLowerMassLimits` (an observed and an
    expected lower limit on one particle's mass for a leptoquark hypothesis):
    here the reach is read off a two-mass exclusion region, may be a range, and
    whether it is the observed or expected region is kept unknown when the
    text does not say. -/
structure SMSMassExclusionReach where
  /-- the simplified model -/
  model : SusySimplifiedModelSpectrum
  /-- the particle whose mass the reach is in -/
  particle : SupersymmetricParticleKind
  /-- lower end of the stated reach (equal to `reachHigh` for a single value) -/
  reachLow : StatedQuantity
  /-- upper end of the stated reach -/
  reachHigh : StatedQuantity
  /-- the part of the mass plane where the reach holds -/
  condition : SMSExclusionReachCondition
  /-- confidence level of the exclusion, in percent -/
  confidenceLevelPercent : Rat
  /-- `some true` if the text says the observed region, `some false` if the
      expected region, `none` if it does not say -/
  observed : Option Bool
  /-- proton-proton centre-of-mass energy, in TeV -/
  sqrtS_TeV : Rat
  /-- integrated luminosity of the data, in inverse femtobarns -/
  integratedLuminosityInvFb : Rat
  /-- further conditions of the interpretation -/
  conditions : String
  /-- how the exclusion was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A search's reported finding on whether the observed data show an excess
    over a background prediction, as the authors state it, with the test used
    when the text gives one. Differs from `LargestLocalExcessInMassScan`, which
    holds a local significance: here no significance is given, only the stated
    finding. -/
structure StatedExcessFinding where
  /-- the data compared -/
  data : String
  /-- the prediction the data are compared with -/
  comparedWith : String
  /-- where the comparison is made -/
  regions : String
  /-- true when the authors report an excess -/
  excessReported : Bool
  /-- the stated criterion for an excess, if the text gives one -/
  criterion : Option String
  /-- proton-proton centre-of-mass energy, in TeV -/
  sqrtS_TeV : Rat
  /-- integrated luminosity of the data, in inverse femtobarns -/
  integratedLuminosityInvFb : Rat
  /-- how the comparison was made -/
  method : String
  /-- where the finding comes from -/
  provenance : String

/-- The authors' finding on an excess over the standard model in the search regions. -/
def R4300a2cb57c75905 : Record StatedExcessFinding :=
  { value :=
      { data := "proton-proton collision data recorded with the CMS detector at the LHC, events with two oppositely charged leptons and large missing transverse momentum"
        comparedWith := "standard model predictions"
        regions := "the search regions of the chargino, slepton and top squark searches"
        excessReported := false
        criterion := none
        sqrtS_TeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        method := "simultaneous binned maximum likelihood fit to the stransverse mass of the lepton pair in all search and control regions; observed yields compared with the expected yields after the background-only fit"
        provenance := "this paper, CMS Collaboration" },
    intake := arXiv_2611_02183_intake }

/-- Reach in chargino mass of the exclusion region for chargino pair production
    with decays through sleptons. -/
def R7179e1eab6b9a227 : Record SMSMassExclusionReach :=
  { value :=
      { model := SusySimplifiedModelSpectrum.charginoPairViaSleptons
        particle := SupersymmetricParticleKind.chargino
        reachLow := { value := (1120 : Rat), unit := "GeV", approximate := true }
        reachHigh := { value := (1120 : Rat), unit := "GeV", approximate := true }
        condition := SMSExclusionReachCondition.lightestNeutralinoMassless
        confidenceLevelPercent := (95 : Rat)
        observed := none
        sqrtS_TeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        conditions := "decay chains through a charged slepton or a sneutrino each given a branching fraction of 50 percent; sleptons degenerate with a mass equal to the average of the chargino and neutralino masses; region in the chargino-neutralino mass plane"
        method := "upper limits on the chargino pair production cross section with the CLs criterion and the profile likelihood ratio test statistic in the asymptotic approximation, compared with the chargino pair production cross sections"
        provenance := "this paper, CMS Collaboration" },
    intake := arXiv_2611_02183_intake }

/-- Reach in neutralino mass of the exclusion region for chargino pair
    production with decays through sleptons. -/
def Rdfa3128b32c7933b : Record SMSMassExclusionReach :=
  { value :=
      { model := SusySimplifiedModelSpectrum.charginoPairViaSleptons
        particle := SupersymmetricParticleKind.neutralino
        reachLow := { value := (490 : Rat), unit := "GeV", approximate := true }
        reachHigh := { value := (490 : Rat), unit := "GeV", approximate := true }
        condition := SMSExclusionReachCondition.charginoMassAround (820 : Rat)
        confidenceLevelPercent := (95 : Rat)
        observed := none
        sqrtS_TeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        conditions := "decay chains through a charged slepton or a sneutrino each given a branching fraction of 50 percent; sleptons degenerate with a mass equal to the average of the chargino and neutralino masses; region in the chargino-neutralino mass plane"
        method := "upper limits on the chargino pair production cross section with the CLs criterion and the profile likelihood ratio test statistic in the asymptotic approximation, compared with the chargino pair production cross sections"
        provenance := "this paper, CMS Collaboration" },
    intake := arXiv_2611_02183_intake }

/-- Reach in top squark mass of the exclusion region for top squark pair
    production with decays to a top quark and a neutralino, compressed region. -/
def R2c38eec66a809324 : Record SMSMassExclusionReach :=
  { value :=
      { model := SusySimplifiedModelSpectrum.topSquarkPairToTopNeutralino
        particle := SupersymmetricParticleKind.topSquark
        reachLow := { value := (500 : Rat), unit := "GeV", approximate := true }
        reachHigh := { value := (540 : Rat), unit := "GeV", approximate := true }
        condition := SMSExclusionReachCondition.stopNeutralinoSplittingBetweenWAndTopMass
        confidenceLevelPercent := (95 : Rat)
        observed := none
        sqrtS_TeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        conditions := "the reach varies across the compressed region from about 500 to 540 GeV; no result is presented when the top squark mass minus the neutralino mass is within 25 GeV of the top quark mass and the neutralino mass is below 100 GeV"
        method := "upper limits on the top squark pair production cross section with the CLs criterion and the profile likelihood ratio test statistic in the asymptotic approximation, compared with the top squark pair production cross sections"
        provenance := "this paper, CMS Collaboration" },
    intake := arXiv_2611_02183_intake }

/-- Reach in slepton mass of the exclusion region for slepton pair production. -/
def R665b28bd55d696b1 : Record SMSMassExclusionReach :=
  { value :=
      { model := SusySimplifiedModelSpectrum.sleptonPairToLeptonNeutralino
        particle := SupersymmetricParticleKind.slepton
        reachLow := { value := (700 : Rat), unit := "GeV", approximate := true }
        reachHigh := { value := (700 : Rat), unit := "GeV", approximate := true }
        condition := SMSExclusionReachCondition.lightestNeutralinoMassless
        confidenceLevelPercent := (95 : Rat)
        observed := none
        sqrtS_TeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        conditions := "region in the slepton-neutralino mass plane"
        method := "upper limits on the slepton pair production cross section with the CLs criterion and the profile likelihood ratio test statistic in the asymptotic approximation, compared with the slepton pair production cross sections"
        provenance := "this paper, CMS Collaboration" },
    intake := arXiv_2611_02183_intake }

/-- Claim 1: The observed data do not exhibit any excess over the standard model predictions.
    Stated over the record of the authors' finding: they report no excess over
    the standard model predictions in the search regions.
    not stated: excess: the paper gives no significance, p-value or threshold
    above which a difference between observed and predicted yields would count
    as an excess; the proved part is the authors' reported finding. -/
theorem arXiv_2611_02183_claim_1 :
    R4300a2cb57c75905.value.excessReported = false := rfl

/-- Claim 2: For chargino production, an exclusion region in the chargino-neutralino mass plane is determined, which extends to chargino masses of 1120 GeV and neutralino masses of 490 GeV.
    The paper reports this extent for chargino pair production with decays
    through intermediate sleptons, at 95% confidence level. -/
theorem arXiv_2611_02183_claim_2 :
    R7179e1eab6b9a227.value.model = SusySimplifiedModelSpectrum.charginoPairViaSleptons ∧
    R7179e1eab6b9a227.value.particle = SupersymmetricParticleKind.chargino ∧
    R7179e1eab6b9a227.value.reachHigh.value = (1120 : Rat) ∧
    R7179e1eab6b9a227.value.reachHigh.unit = "GeV" ∧
    R7179e1eab6b9a227.value.confidenceLevelPercent = (95 : Rat) ∧
    Rdfa3128b32c7933b.value.model = SusySimplifiedModelSpectrum.charginoPairViaSleptons ∧
    Rdfa3128b32c7933b.value.particle = SupersymmetricParticleKind.neutralino ∧
    Rdfa3128b32c7933b.value.reachHigh.value = (490 : Rat) ∧
    Rdfa3128b32c7933b.value.reachHigh.unit = "GeV" ∧
    Rdfa3128b32c7933b.value.confidenceLevelPercent = (95 : Rat) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: For mass splittings between the lighter top squark and the neutralino ranging from the W boson mass to the top quark mass, top squark masses up to 500$-$540 GeV are excluded.
    Stated over the reach record for top squarks decaying to a top quark and a
    neutralino: in the region where the splitting lies between the W boson and
    top quark masses the reach runs from 500 to 540 GeV, at 95% confidence level. -/
theorem arXiv_2611_02183_claim_3 :
    R2c38eec66a809324.value.model = SusySimplifiedModelSpectrum.topSquarkPairToTopNeutralino ∧
    R2c38eec66a809324.value.particle = SupersymmetricParticleKind.topSquark ∧
    R2c38eec66a809324.value.condition = SMSExclusionReachCondition.stopNeutralinoSplittingBetweenWAndTopMass ∧
    R2c38eec66a809324.value.reachLow.value = (500 : Rat) ∧
    R2c38eec66a809324.value.reachHigh.value = (540 : Rat) ∧
    R2c38eec66a809324.value.reachHigh.unit = "GeV" ∧
    R2c38eec66a809324.value.confidenceLevelPercent = (95 : Rat) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 4: Slepton masses are excluded up to 700 GeV for a massless neutralino. -/
theorem arXiv_2611_02183_claim_4 :
    R665b28bd55d696b1.value.model = SusySimplifiedModelSpectrum.sleptonPairToLeptonNeutralino ∧
    R665b28bd55d696b1.value.particle = SupersymmetricParticleKind.slepton ∧
    R665b28bd55d696b1.value.condition = SMSExclusionReachCondition.lightestNeutralinoMassless ∧
    R665b28bd55d696b1.value.reachHigh.value = (700 : Rat) ∧
    R665b28bd55d696b1.value.reachHigh.unit = "GeV" ∧
    R665b28bd55d696b1.value.confidenceLevelPercent = (95 : Rat) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

end Organum
