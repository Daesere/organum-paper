import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_17320_intake : Intake :=
  { source := "sha256:61ff759bda77b22012a3338ef7d4ace648c5b7b097fd08c5b5c5512f9c287c10", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-- The leptoquark hypothesis a mass limit is set for: a scalar leptoquark, or a
    vector leptoquark with a given value of its anomalous coupling `kappa` to the
    gluon field. In the convention used by CMS, `kappa = 0` is the minimal coupling
    scenario and `kappa = 1` is the Yang–Mills coupling. No library word names
    leptoquark spin or coupling scenarios. -/
inductive LeptoquarkSpinScenario where
  /-- a scalar (spin-zero) leptoquark -/
  | scalar
  /-- a vector leptoquark whose anomalous gluon coupling is `kappa` -/
  | vector (kappa : Rat)

/-- The observed and median-expected lower mass limits that a collider search for a
    hypothetical particle sets at one confidence level, for one production and decay
    hypothesis and one assumed branching fraction. The observed limit comes from data.
    The median expected limit is the median under the background-only hypothesis.
    No library word holds a pair of search mass limits. -/
structure ObservedExpectedLowerMassLimits where
  /-- the production and decay hypothesis the limits are about -/
  hypothesis : String
  /-- scalar, or vector with its gluon coupling -/
  scenario : LeptoquarkSpinScenario
  /-- assumed branching fraction β of the particle to the searched decay -/
  branchingFraction : Rat
  /-- confidence level of the exclusion, in percent -/
  confidenceLevelPercent : Rat
  /-- lower mass limit observed in data, in GeV -/
  observedLowerLimitGeV : Rat
  /-- median expected lower mass limit under the background-only hypothesis, in GeV -/
  medianExpectedLowerLimitGeV : Rat
  /-- proton-proton centre-of-mass energy of the data, in TeV -/
  collisionEnergyTeV : Rat
  /-- integrated luminosity of the data, in inverse femtobarns -/
  integratedLuminosityInvFb : Rat
  /-- how the events were selected and how the limits were obtained -/
  method : String
  /-- where the values come from -/
  provenance : String

/-- Scalar leptoquark lower mass limits (observed and median expected) for the
    light-quark decay channel, as reported in the results of this paper. -/
def R8f34f23251dd05f8 : Record ObservedExpectedLowerMassLimits :=
  { value :=
      { hypothesis := "pair-produced scalar leptoquarks, each decaying promptly to an electron and a light quark; the limit was obtained assuming the electron plus d quark decay"
        scenario := .scalar
        branchingFraction := (1 : Rat)
        confidenceLevelPercent := (95 : Rat)
        observedLowerLimitGeV := (1710 : Rat)
        medianExpectedLowerLimitGeV := (1760 : Rat)
        collisionEnergyTeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        method := "events with two electrons and two jets, final selections from optimized thresholds on boosted decision tree outputs per mass hypothesis; fully frequentist CLs upper limits on the pair production cross section times beta squared from toy experiments with the LHC profile likelihood ratio test statistic, systematic uncertainties as log-normal nuisance parameters; compared with scalar leptoquark pair production cross sections at next-to-leading order neglecting Yukawa-coupling-dependent contributions"
        provenance := "this paper, CMS Collaboration, data recorded with the CMS detector at the LHC" }
    intake := arXiv_2612_17320_intake }

/-- Vector leptoquark lower mass limits (observed and median expected) in the
    minimal coupling scenario, as reported in the results of this paper. -/
def R6bb3fdfe4abba206 : Record ObservedExpectedLowerMassLimits :=
  { value :=
      { hypothesis := "pair-produced vector leptoquarks decaying to an electron and a light quark, minimal coupling scenario"
        scenario := .vector (0 : Rat)
        branchingFraction := (1 : Rat)
        confidenceLevelPercent := (95 : Rat)
        observedLowerLimitGeV := (2110 : Rat)
        medianExpectedLowerLimitGeV := (2170 : Rat)
        collisionEnergyTeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        method := "the cross section upper limits on pair production times beta squared, obtained with scalar leptoquark signal samples for acceptance and efficiency, are compared with vector leptoquark pair production cross sections calculated at leading order"
        provenance := "this paper, CMS Collaboration, data recorded with the CMS detector at the LHC" }
    intake := arXiv_2612_17320_intake }

/-- Vector leptoquark lower mass limits (observed and median expected) in the
    Yang–Mills coupling scenario, as reported in the results of this paper. -/
def R51916a053f3c3482 : Record ObservedExpectedLowerMassLimits :=
  { value :=
      { hypothesis := "pair-produced vector leptoquarks decaying to an electron and a light quark, Yang--Mills coupling scenario"
        scenario := .vector (1 : Rat)
        branchingFraction := (1 : Rat)
        confidenceLevelPercent := (95 : Rat)
        observedLowerLimitGeV := (2530 : Rat)
        medianExpectedLowerLimitGeV := (2530 : Rat)
        collisionEnergyTeV := (13 : Rat)
        integratedLuminosityInvFb := (138 : Rat)
        method := "the cross section upper limits on pair production times beta squared, obtained with scalar leptoquark signal samples for acceptance and efficiency, are compared with vector leptoquark pair production cross sections calculated at leading order"
        provenance := "this paper, CMS Collaboration, data recorded with the CMS detector at the LHC" }
    intake := arXiv_2612_17320_intake }

/-- Claim 2: Scalar LQs with $β=1$ are (expected to be) excluded at 95% confidence level for masses below 1710 (1760) GeV. -/
theorem arXiv_2612_17320_claim_2 :
    R8f34f23251dd05f8.value.scenario = .scalar ∧
    R8f34f23251dd05f8.value.branchingFraction = 1 ∧
    R8f34f23251dd05f8.value.confidenceLevelPercent = 95 ∧
    R8f34f23251dd05f8.value.observedLowerLimitGeV = 1710 ∧
    R8f34f23251dd05f8.value.medianExpectedLowerLimitGeV = 1760 :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: Vector LQs are (expected to be) excluded at 95% confidence level for $β=1$ below masses of 2110 (2170) GeV and below 2530 (2530) GeV for the minimal and Yang$-$Mills coupling scenarios, respectively. -/
theorem arXiv_2612_17320_claim_3 :
    (R6bb3fdfe4abba206.value.scenario = .vector 0 ∧
     R6bb3fdfe4abba206.value.branchingFraction = 1 ∧
     R6bb3fdfe4abba206.value.confidenceLevelPercent = 95 ∧
     R6bb3fdfe4abba206.value.observedLowerLimitGeV = 2110 ∧
     R6bb3fdfe4abba206.value.medianExpectedLowerLimitGeV = 2170) ∧
    (R51916a053f3c3482.value.scenario = .vector 1 ∧
     R51916a053f3c3482.value.branchingFraction = 1 ∧
     R51916a053f3c3482.value.confidenceLevelPercent = 95 ∧
     R51916a053f3c3482.value.observedLowerLimitGeV = 2530 ∧
     R51916a053f3c3482.value.medianExpectedLowerLimitGeV = 2530) :=
  ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl, rfl⟩⟩

end Organum
