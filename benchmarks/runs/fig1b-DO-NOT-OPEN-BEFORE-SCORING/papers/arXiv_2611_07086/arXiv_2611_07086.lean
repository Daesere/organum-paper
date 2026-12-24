import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_07086_intake : Intake :=
  { source := "sha256:2f539ade743c70a723f724de84a707f8efca58a1b67fb2dd36cfc62a05e8746b", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- a hadronic resonance, named by its conventional Particle Data Group label. -/
inductive HadronResonance where
  /-- the broad scalar f0(500) (σ). -/
  | f0_500
  /-- the vector ρ0(770). -/
  | rho0_770
  /-- the scalar f0(980). -/
  | f0_980
  /-- the tensor f2(1270). -/
  | f2_1270
  /-- the scalar f0(1500). -/
  | f0_1500
  /-- the tensor f2′(1525). -/
  | f2prime_1525
  /-- the scalar f0(1710). -/
  | f0_1710
  deriving DecidableEq, Repr

/-- a two-meson final state into which a centrally produced system decays. -/
inductive TwoMesonFinalState where
  /-- a π⁺π⁻ pair. -/
  | piPlusPiMinus
  /-- a K⁺K⁻ pair. -/
  | kPlusKMinus
  deriving DecidableEq, Repr

/-- an amplitude fit to a measured two-meson invariant-mass spectrum, as a
    paper reports it: the final state, the collision energy, the data, the
    resonances in each production mechanism, how the fit was done, and its
    quality as χ² and number of degrees of freedom. Unlike
    `ModelExperimentComparison`, which pairs predictions with measurements at
    discrete conditions, this is one fit of a model with free parameters to a
    whole binned spectrum. -/
structure MassSpectrumFit where
  /-- the decay channel of the spectrum. -/
  channel : TwoMesonFinalState
  /-- the proton–proton centre-of-mass energy √s, in GeV. -/
  sqrtsGeV : Rat
  /-- what data were fitted and how they were selected. -/
  data : String
  /-- resonances whose amplitudes enter the double-Pomeron-exchange (DPE) coherent sum. -/
  dpeResonances : List HadronResonance
  /-- resonances whose amplitudes enter the vector-meson-photoproduction (VMP) coherent sum. -/
  vmpResonances : List HadronResonance
  /-- whether a nonresonant continuum amplitude is included. -/
  nonresonantContinuum : Bool
  /-- how the fit was done: amplitude model, fixed and free parameters, uncertainties used. -/
  method : String
  /-- the fit's χ². -/
  chiSquare : Rat
  /-- the fit's number of degrees of freedom. -/
  ndf : Nat
  /-- χ²/ndf as printed. -/
  chiSquarePerNdfStated : Rat

/-- all resonances of a fit, in either production mechanism. -/
def MassSpectrumFit.resonances (f : MassSpectrumFit) : List HadronResonance :=
  f.dpeResonances ++ f.vmpResonances

/-- the fitted mass and width of a resonance line shape, as a paper prints
    them, with statistical uncertainties where printed. -/
structure FittedResonanceParameters where
  /-- the resonance. -/
  resonance : HadronResonance
  /-- which fit the values come from. -/
  fit : String
  /-- the line shape whose parameters are fitted. -/
  lineShape : String
  /-- the fitted mass, in GeV. -/
  massGeV : Rat
  /-- its statistical uncertainty, in GeV, if printed. -/
  massStatUncGeV : Option Rat
  /-- the fitted width, in GeV. -/
  widthGeV : Rat
  /-- its statistical uncertainty, in GeV, if printed. -/
  widthStatUncGeV : Option Rat
  /-- how the width is defined, as far as the paper says. -/
  widthDefinition : String

/-- the self term of one resonance's integrated fiducial cross section as a
    fraction of the integrated total fitted fiducial cross section of a
    channel, in percent, with its uncertainties. -/
structure FiducialCrossSectionFraction where
  /-- the decay channel. -/
  channel : TwoMesonFinalState
  /-- the resonance whose self term is the numerator. -/
  component : HadronResonance
  /-- the fraction, in percent. -/
  percent : Rat
  /-- its statistical uncertainty, in percent. -/
  statUncPercent : Rat
  /-- its model uncertainty, in percent. -/
  modelUncPercent : Rat
  /-- lower limit of the invariant-mass integration range, in GeV. -/
  massLowGeV : Rat
  /-- upper limit of the invariant-mass integration range, in GeV. -/
  massHighGeV : Rat
  /-- how the fraction and its uncertainties were obtained. -/
  obtainedBy : String

/-- a ratio of a resonance's branching fractions into two charged final
    states, as a paper gives it, approximate or not. -/
structure ChargedModeBranchingRatio where
  /-- the decaying resonance. -/
  resonance : HadronResonance
  /-- the final state of the numerator. -/
  numerator : TwoMesonFinalState
  /-- the final state of the denominator. -/
  denominator : TwoMesonFinalState
  /-- the ratio as printed. -/
  ratio : Rat
  /-- whether the paper prints it as approximate. -/
  approximate : Bool
  /-- how it was obtained and where it comes from. -/
  obtainedBy : String

/-- the data fitted in both channels. -/
private def cepSpectrumData : String :=
  "background-subtracted differential cross section versus invariant mass of centrally exclusively produced pairs from the published STAR measurement in proton–proton collisions, both forward protons tagged in the Roman Pot detectors, exclusivity by a missing-transverse-momentum cut, the two scattered-proton azimuthal regions combined"

/-- the final π⁺π⁻ fit of this paper. -/
def R1c2aff3953e106e8 : Record MassSpectrumFit :=
  { value :=
      { channel := TwoMesonFinalState.piPlusPiMinus,
        sqrtsGeV := (510 : Rat),
        data := cepSpectrumData,
        dpeResonances := [HadronResonance.f0_500, HadronResonance.f0_980, HadronResonance.f2_1270,
                          HadronResonance.f0_1500, HadronResonance.f0_1710],
        vmpResonances := [HadronResonance.rho0_770],
        nonresonantContinuum := true,
        method := "chi-square fit with Minuit in ROOT: incoherent sum of the VMP intensity and the DPE intensity, each a coherent amplitude sum; DPE nonresonant continuum shape from GRANIITTI with free normalization; relativistic Breit–Wigner resonances with masses and widths fixed to PDG values, the f0(500) mass and width fixed to García-Martín et al., the f0(980) a Flatté line shape with mass and pion coupling free; convolved with the detector mass resolution from STAR embedding; f0(1500) and then f0(1710) added successively to the baseline; bin-independent normalization systematics not included in the chi-square",
        chiSquare := (121.712 : Rat),
        ndf := 57,
        chiSquarePerNdfStated := (2.135 : Rat) },
    intake := arXiv_2611_07086_intake }

/-- the final K⁺K⁻ fit of this paper. -/
def Rc982ac01bea7506e : Record MassSpectrumFit :=
  { value :=
      { channel := TwoMesonFinalState.kPlusKMinus,
        sqrtsGeV := (510 : Rat),
        data := cepSpectrumData,
        dpeResonances := [HadronResonance.f0_980, HadronResonance.f2_1270,
                          HadronResonance.f2prime_1525, HadronResonance.f0_1710],
        vmpResonances := [],
        nonresonantContinuum := true,
        method := "chi-square fit with Minuit in ROOT of the coherent DPE amplitude sum: nonresonant continuum shape from GRANIITTI with free normalization; relativistic Breit–Wigner resonances with masses and widths fixed to PDG values; the f0(980) a Flatté line shape with parameters fixed to the values from the π+π− fit; convolved with the detector mass resolution from STAR embedding; f0(1710) added to the baseline; bin-independent normalization systematics not included in the chi-square",
        chiSquare := (14.662 : Rat),
        ndf := 15,
        chiSquarePerNdfStated := (0.977 : Rat) },
    intake := arXiv_2611_07086_intake }

/-- the fitted f0(980) Flatté mass and width as printed in the body of the paper. -/
def Re4a3c3ad1cad92ea : Record FittedResonanceParameters :=
  { value :=
      { resonance := HadronResonance.f0_980,
        fit := "final π+π− fit of this paper",
        lineShape := "Flatté coupled-channel amplitude with the kaon-to-pion coupling ratio fixed",
        massGeV := (0.989 : Rat),
        massStatUncGeV := some (0.002 : Rat),
        widthGeV := (0.092 : Rat),
        widthStatUncGeV := some (0.005 : Rat),
        widthDefinition := "the effective width of the Flatté line shape (pion coupling times the pion breakup momentum plus the coupling-ratio-weighted kaon breakup momentum); the mass at which it is evaluated is not stated" },
    intake := arXiv_2611_07086_intake }

/-- the fitted f0(980) mass and width as printed in the abstract. -/
def Rd836beb2abb8ddde : Record FittedResonanceParameters :=
  { value :=
      { resonance := HadronResonance.f0_980,
        fit := "the fit summarised in the abstract (the π+π− fit)",
        lineShape := "not stated in the abstract",
        massGeV := (0.989 : Rat),
        massStatUncGeV := none,
        widthGeV := (0.091 : Rat),
        widthStatUncGeV := none,
        widthDefinition := "not stated in the abstract" },
    intake := arXiv_2611_07086_intake }

/-- how the fiducial cross-section fractions were obtained. -/
private def fractionMethod : String :=
  "self term of the resonance's fitted contribution integrated numerically by the trapezoidal rule over the invariant-mass range, divided by the integrated total fitted distribution, which keeps all interference terms with their signs; within the fiducial acceptance of the published STAR measurement; statistical uncertainty by propagating fit-parameter uncertainties and correlations, model uncertainty from varying the Orear continuum parameters"

/-- the f0(1710) self-term fraction of the total fitted fiducial cross section, π⁺π⁻ channel. -/
def R0c0976c393ae7fdc : Record FiducialCrossSectionFraction :=
  { value :=
      { channel := TwoMesonFinalState.piPlusPiMinus,
        component := HadronResonance.f0_1710,
        percent := (0.10 : Rat),
        statUncPercent := (0.04 : Rat),
        modelUncPercent := (0.00 : Rat),
        massLowGeV := (0 : Rat),
        massHighGeV := (3.0 : Rat),
        obtainedBy := fractionMethod },
    intake := arXiv_2611_07086_intake }

/-- the f0(1710) self-term fraction of the total fitted fiducial cross section, K⁺K⁻ channel. -/
def R3c3b5b2808ef4d68 : Record FiducialCrossSectionFraction :=
  { value :=
      { channel := TwoMesonFinalState.kPlusKMinus,
        component := HadronResonance.f0_1710,
        percent := (6.61 : Rat),
        statUncPercent := (2.10 : Rat),
        modelUncPercent := (0.25 : Rat),
        massLowGeV := (0 : Rat),
        massHighGeV := (3.0 : Rat),
        obtainedBy := fractionMethod },
    intake := arXiv_2611_07086_intake }

/-- the WA102 f0(1500) charged-mode branching ratio K⁺K⁻ / π⁺π⁻. -/
def R32a91a61fe75ecb8 : Record ChargedModeBranchingRatio :=
  { value :=
      { resonance := HadronResonance.f0_1500,
        numerator := TwoMesonFinalState.kPlusKMinus,
        denominator := TwoMesonFinalState.piPlusPiMinus,
        ratio := (0.25 : Rat),
        approximate := true,
        obtainedBy := "branching fraction ratios measured by the WA102 fixed-target central-exclusive-production experiment (cited), converted in this paper to the charged modes assuming isospin symmetry" },
    intake := arXiv_2611_07086_intake }

/-- the WA102 f0(1710) charged-mode branching ratio K⁺K⁻ / π⁺π⁻. -/
def R7846dc3e263a0c9e : Record ChargedModeBranchingRatio :=
  { value :=
      { resonance := HadronResonance.f0_1710,
        numerator := TwoMesonFinalState.kPlusKMinus,
        denominator := TwoMesonFinalState.piPlusPiMinus,
        ratio := (3.75 : Rat),
        approximate := true,
        obtainedBy := "branching fraction ratios measured by the WA102 fixed-target central-exclusive-production experiment (cited), converted in this paper to the charged modes assuming isospin symmetry" },
    intake := arXiv_2611_07086_intake }

/-- Claim 1: The $π^{+}π^{-}$ channel is described with $f_{0}(500)$, $ρ^{0}(770)$, $f_{0}(980)$, $f_{2}(1270)$, $f_{0}(1500)$ and $f_{0}(1710)$ resonances with $χ^{2}/\mathrm{ndf}=121.712/57$.

    Stated over the final π⁺π⁻ fit: each of the six resonances is in its
    model, and its χ² is 121.712 for 57 degrees of freedom. -/
theorem arXiv_2611_07086_claim_1 :
    R1c2aff3953e106e8.value.channel = TwoMesonFinalState.piPlusPiMinus ∧
    HadronResonance.f0_500 ∈ R1c2aff3953e106e8.value.resonances ∧
    HadronResonance.rho0_770 ∈ R1c2aff3953e106e8.value.resonances ∧
    HadronResonance.f0_980 ∈ R1c2aff3953e106e8.value.resonances ∧
    HadronResonance.f2_1270 ∈ R1c2aff3953e106e8.value.resonances ∧
    HadronResonance.f0_1500 ∈ R1c2aff3953e106e8.value.resonances ∧
    HadronResonance.f0_1710 ∈ R1c2aff3953e106e8.value.resonances ∧
    R1c2aff3953e106e8.value.chiSquare = (121.712 : Rat) ∧
    R1c2aff3953e106e8.value.ndf = 57 := by
  decide +kernel

/-- Claim 2: The fit also yields $m_{f_{0}(980)}=0.989$ GeV and $Γ=0.090$ GeV.

    Negation proved: the mass is 0.989 GeV in both readings, but the width is
    printed as 0.092 GeV in the body and as 0.091 GeV in the abstract, never
    as 0.090 GeV, so the stated pair is not what the fit yields in either
    reading. -/
theorem arXiv_2611_07086_claim_2 :
    ¬ (Re4a3c3ad1cad92ea.value.massGeV = (0.989 : Rat) ∧
       Re4a3c3ad1cad92ea.value.widthGeV = (0.090 : Rat)) ∧
    ¬ (Rd836beb2abb8ddde.value.massGeV = (0.989 : Rat) ∧
       Rd836beb2abb8ddde.value.widthGeV = (0.090 : Rat)) := by
  decide +kernel

/-- Claim 3: The $K^{+}K^{-}$ channel is described with $f_{0}(980)$, $f_{2}(1270)$, $f_{2}^{\prime}(1525)$ and $f_{0}(1710)$ resonances with $χ^{2}/\mathrm{ndf}=14.662/15$.

    Stated over the final K⁺K⁻ fit: each of the four resonances is in its
    model, and its χ² is 14.662 for 15 degrees of freedom. -/
theorem arXiv_2611_07086_claim_3 :
    Rc982ac01bea7506e.value.channel = TwoMesonFinalState.kPlusKMinus ∧
    HadronResonance.f0_980 ∈ Rc982ac01bea7506e.value.resonances ∧
    HadronResonance.f2_1270 ∈ Rc982ac01bea7506e.value.resonances ∧
    HadronResonance.f2prime_1525 ∈ Rc982ac01bea7506e.value.resonances ∧
    HadronResonance.f0_1710 ∈ Rc982ac01bea7506e.value.resonances ∧
    Rc982ac01bea7506e.value.chiSquare = (14.662 : Rat) ∧
    Rc982ac01bea7506e.value.ndf = 15 := by
  decide +kernel

/-- Claim 4: A consistent flavor dependence of $f_{0}(1500)$ and $f_{0}(1710)$ has been derived for the highest RHIC collision energies, which is in agreement with low energy data.

    The paper's test of agreement is the direction of the pattern: f0(1500)
    favouring π⁺π⁻ and f0(1710) favouring K⁺K⁻. Stated over the records: both
    fits are at √s = 510 GeV; f0(1500) is in the final π⁺π⁻ fit and not in
    the final K⁺K⁻ fit; the f0(1710) fraction of the total fitted fiducial
    cross section is larger in K⁺K⁻ than in π⁺π⁻; and the WA102 charged-mode
    ratio K⁺K⁻/π⁺π⁻ is below one for f0(1500) and above one for f0(1710).
    not stated: highest: the paper asserts that 510 GeV is the highest energy but records no set of RHIC collision energies against which to compare it.
    not stated: low energy: the paper gives no centre-of-mass energy for the WA102 data, so no comparison of energies can be made over the records. -/
theorem arXiv_2611_07086_claim_4 :
    R1c2aff3953e106e8.value.sqrtsGeV = 510 ∧
    Rc982ac01bea7506e.value.sqrtsGeV = 510 ∧
    R1c2aff3953e106e8.value.channel = TwoMesonFinalState.piPlusPiMinus ∧
    Rc982ac01bea7506e.value.channel = TwoMesonFinalState.kPlusKMinus ∧
    HadronResonance.f0_1500 ∈ R1c2aff3953e106e8.value.resonances ∧
    ¬ (HadronResonance.f0_1500 ∈ Rc982ac01bea7506e.value.resonances) ∧
    R0c0976c393ae7fdc.value.channel = TwoMesonFinalState.piPlusPiMinus ∧
    R0c0976c393ae7fdc.value.component = HadronResonance.f0_1710 ∧
    R3c3b5b2808ef4d68.value.channel = TwoMesonFinalState.kPlusKMinus ∧
    R3c3b5b2808ef4d68.value.component = HadronResonance.f0_1710 ∧
    R0c0976c393ae7fdc.value.percent < R3c3b5b2808ef4d68.value.percent ∧
    R32a91a61fe75ecb8.value.resonance = HadronResonance.f0_1500 ∧
    R32a91a61fe75ecb8.value.numerator = TwoMesonFinalState.kPlusKMinus ∧
    R32a91a61fe75ecb8.value.denominator = TwoMesonFinalState.piPlusPiMinus ∧
    R32a91a61fe75ecb8.value.ratio < 1 ∧
    R7846dc3e263a0c9e.value.resonance = HadronResonance.f0_1710 ∧
    R7846dc3e263a0c9e.value.numerator = TwoMesonFinalState.kPlusKMinus ∧
    R7846dc3e263a0c9e.value.denominator = TwoMesonFinalState.piPlusPiMinus ∧
    1 < R7846dc3e263a0c9e.value.ratio := by
  decide +kernel

/-!
Claim 5: The results in this work is also qualitative consistent with Close-Kirk-Zhao glueball-quarkonium mixing model in which $f_0(1500)$ has larger glueball component than $f_0(1710)$.

No theorem: the paper gives no prediction of the Close–Kirk–Zhao model for any
quantity it measures and no glueball-component values for either state; the
consistency is argued in words, and the paper itself says the K⁺K⁻ pattern is
compatible with both mixing scenarios and does not discriminate between them.
-/

end Organum
