import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_06750_intake : Intake :=
  { source := "sha256:2dc46a988385bebba0deffce943a0f30db5a796169f011a398127c171c4d4a67", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- The kind of charge carrier a transport quantity refers to. No library word names
    carrier kinds; this one only separates holes from electrons. -/
inductive ChargeCarrierKind where
  /-- holes, i.e. transport in the valence band -/
  | hole
  /-- electrons, i.e. transport in the conduction band -/
  | electron
  deriving DecidableEq, Repr

/-- How a phonon-limited carrier mobility is obtained from the linearized Boltzmann
    transport equation. No library word covers transport solvers. -/
inductive MobilitySolver where
  /-- iterative solution of the linearized Boltzmann transport equation with mode-resolved
      first-principles electron-phonon scattering rates, started from the self-energy
      relaxation time approximation solution (IBTE) -/
  | iterativeBoltzmann
  /-- constant relaxation time approximation: every electron state is given the same
      relaxation time (CRTA) -/
  | constantRelaxationTime
  deriving DecidableEq, Repr

/-- The direction in which a quantity changes as temperature rises over a stated range. -/
inductive TemperatureTrend where
  /-- the quantity grows as temperature rises -/
  | increasing
  /-- the quantity falls as temperature rises -/
  | decreasing
  deriving DecidableEq, Repr

/-- A reported temperature coefficient of a carrier mobility, as a bare number. Its exact
    definition is kept as the paper gives it (`none` when the paper does not define it).
    Differs from `MobilityTemperatureTrend` in carrying a number rather than a direction. -/
structure MobilityTemperatureCoefficient where
  /-- the material -/
  material          : String
  /-- the carrier whose mobility it is -/
  carrier           : ChargeCarrierKind
  /-- how the mobility was computed -/
  solver            : MobilitySolver
  /-- the coefficient as stated (dimensionless as printed) -/
  coefficient       : Rat
  /-- the definition of the coefficient, if the paper gives one -/
  definition        : Option String
  /-- the temperature range, in K, over which it holds, if the paper says -/
  temperatureRangeK : Option (Rat × Rat)
  /-- how it was obtained and where it comes from -/
  provenance        : String

/-- The direction of change of a carrier mobility with temperature over a range in K. -/
structure MobilityTemperatureTrend where
  /-- the material -/
  material   : String
  /-- the carrier whose mobility it is -/
  carrier    : ChargeCarrierKind
  /-- how the mobility was computed -/
  solver     : MobilitySolver
  /-- lower end of the temperature range, in K -/
  lowK       : Rat
  /-- upper end of the temperature range, in K -/
  highK      : Rat
  /-- direction of change as temperature rises -/
  trend      : TemperatureTrend
  /-- how it was obtained and where it comes from -/
  provenance : String

/-- A relative change of a carrier mobility at one temperature against a reference value,
    in percent (positive: larger than the reference). -/
structure MobilityRelativeChange where
  /-- the material -/
  material      : String
  /-- the carrier whose mobility it is -/
  carrier       : ChargeCarrierKind
  /-- how the mobility was computed -/
  solver        : MobilitySolver
  /-- the temperature of the changed value, in K -/
  temperatureK  : Rat
  /-- the reference value as the paper names it -/
  reference     : String
  /-- the reference temperature, in K, if the paper states it numerically -/
  referenceK    : Option Rat
  /-- the change in percent of the reference value -/
  changePercent : Rat
  /-- how it was obtained and where it comes from -/
  provenance    : String

/-- An electronic band of a semiconductor. -/
inductive ElectronicBand where
  /-- the highest valence band -/
  | valence
  /-- the lowest conduction band -/
  | conduction
  deriving DecidableEq, Repr

/-- A qualitative shape of a band dispersion near a high-symmetry point. -/
inductive BandDispersionShape where
  /-- inverted Mexican-hat: the band maximum lies on a ring around the zone center, with a
      local minimum at the center -/
  | invertedMexicanHat
  deriving DecidableEq, Repr

/-- A computed band dispersion shape of a material. -/
structure BandShapeObservation where
  /-- the material -/
  material   : String
  /-- which band -/
  band       : ElectronicBand
  /-- the shape -/
  shape      : BandDispersionShape
  /-- where in the Brillouin zone -/
  location   : String
  /-- how it was obtained and where it comes from -/
  provenance : String

/-- A qualitative feature of an electronic density of states. -/
inductive DensityOfStatesFeatureKind where
  /-- a Van Hove singularity: a divergence or sharp peak of the density of states -/
  | vanHoveSingularity
  deriving DecidableEq, Repr

/-- A computed feature of a material's electronic density of states at a band edge. -/
structure DensityOfStatesObservation where
  /-- the material -/
  material   : String
  /-- the band at whose edge the feature lies -/
  band       : ElectronicBand
  /-- the feature -/
  feature    : DensityOfStatesFeatureKind
  /-- how it was obtained and where it comes from -/
  provenance : String

/-- The described shape of a carrier scattering rate as a function of state energy, measured
    as depth below the valence-band maximum in eV: a range over which the rate rises with
    depth, whether it then decays, and where a dip lies. -/
structure ScatteringRateEnergyProfile where
  /-- the material -/
  material        : String
  /-- the carrier whose states are scattered -/
  carrier         : ChargeCarrierKind
  /-- what rate it is -/
  quantity        : String
  /-- start of the range over which the rate rises with depth, in eV below the band edge -/
  riseStartEV     : Rat
  /-- end of that range, in eV below the band edge -/
  riseEndEV       : Rat
  /-- whether the paper says the rate decays after that range -/
  decaysAfterRise : Bool
  /-- depth of the dip, in eV below the band edge -/
  dipEV           : Rat
  /-- whether the paper gives the dip position only approximately ("near") -/
  dipApproximate  : Bool
  /-- how it was obtained and where it comes from -/
  provenance      : String

/-- A profile is non-monotonic with a dip after a rise: the rate rises over a non-empty
    range, then decays, and the dip lies deeper than the rise. -/
def RisesThenDips (p : ScatteringRateEnergyProfile) : Prop :=
  p.riseStartEV < p.riseEndEV ∧ p.decaysAfterRise = true ∧ p.riseEndEV < p.dipEV

/-- The energy window over which a transport integrand has weight. -/
inductive TransportIntegrandWindow where
  /-- confined to a narrow window near the band edge -/
  | narrowNearBandEdge
  /-- thermally broadened, with states of lower valence-band energy contributing -/
  | broadenedToLowerEnergies
  deriving DecidableEq, Repr

/-- A described energy distribution of a mobility transport integrand over a temperature
    range in K, and whether states of relatively low scattering rate are said to take part. -/
structure TransportIntegrandObservation where
  /-- the material -/
  material                    : String
  /-- the carrier -/
  carrier                     : ChargeCarrierKind
  /-- lower end of the temperature range, in K -/
  lowK                        : Rat
  /-- upper end of the temperature range, in K -/
  highK                       : Rat
  /-- the energy window of the integrand -/
  window                      : TransportIntegrandWindow
  /-- whether states with relatively low scattering rates are involved; `none` if not said -/
  lowScatteringStatesInvolved : Option Bool
  /-- how it was obtained and where it comes from -/
  provenance                  : String

/-- Temperature coefficient of the hole mobility of InSe. -/
def R3294ea461dc7f8b2 : Record MobilityTemperatureCoefficient :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole, solver := .iterativeBoltzmann,
        coefficient := 0.33, definition := none, temperatureRangeK := none,
        provenance := "this paper: mode-resolved first-principles hole mobility (PBE, spin-orbit coupling, Wannier-interpolated electron-phonon coupling, iterative Boltzmann solution); the paper does not define the coefficient nor state the temperature range of this number" },
    intake := arXiv_2612_06750_intake }

/-- Direction of change of the hole mobility of InSe with temperature. -/
def R4dc92620b4c89b78 : Record MobilityTemperatureTrend :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole, solver := .iterativeBoltzmann,
        lowK := 300, highK := 600, trend := .increasing,
        provenance := "this paper: mode-resolved first-principles hole mobility from the iterative Boltzmann solution" },
    intake := arXiv_2612_06750_intake }

/-- Enhancement of the hole mobility of InSe at high temperature against room temperature. -/
def R182256eda62b1c45 : Record MobilityRelativeChange :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole, solver := .iterativeBoltzmann,
        temperatureK := 600, reference := "the room-temperature value", referenceK := none,
        changePercent := 16.8,
        provenance := "this paper (abstract): mode-resolved first-principles hole mobility" },
    intake := arXiv_2612_06750_intake }

/-- Computed valence band shape of InSe. -/
def R015a6b0039ed8932 : Record BandShapeObservation :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        band := .valence, shape := .invertedMexicanHat,
        location := "vicinity of the Brillouin zone center (Gamma point)",
        provenance := "this paper: first-principles band structure, PBE with spin-orbit coupling" },
    intake := arXiv_2612_06750_intake }

/-- Van Hove singularity in the band-edge density of states of InSe. -/
def Re2c34f2e3ad69f53 : Record DensityOfStatesObservation :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        band := .valence, feature := .vanHoveSingularity,
        provenance := "this paper: first-principles density of states at the valence band edge" },
    intake := arXiv_2612_06750_intake }

/-- Energy profile of the total hole electron-phonon scattering rate of InSe. -/
def Rfd153136120ba2a9 : Record ScatteringRateEnergyProfile :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole,
        quantity := "total electron-phonon scattering rate of states near the valence band maximum, self-energy relaxation time approximation",
        riseStartEV := 0, riseEndEV := 0.016, decaysAfterRise := true,
        dipEV := 0.023, dipApproximate := true,
        provenance := "this paper: mode-resolved first-principles scattering rates at the temperatures shown in the paper's scattering-rate panels" },
    intake := arXiv_2612_06750_intake }

/-- Transport integrand of InSe holes at room temperature. -/
def R9a80b82a49fdb165 : Record TransportIntegrandObservation :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole, lowK := 300, highK := 300,
        window := .narrowNearBandEdge, lowScatteringStatesInvolved := none,
        provenance := "this paper: energy-resolved transport integrand of the hole mobility" },
    intake := arXiv_2612_06750_intake }

/-- Transport integrand of InSe holes at higher temperatures. -/
def Rc92f85345961ea32 : Record TransportIntegrandObservation :=
  { value :=
      { material := "two-dimensional indium selenide (InSe)",
        carrier := .hole, lowK := 400, highK := 500,
        window := .broadenedToLowerEnergies, lowScatteringStatesInvolved := some true,
        provenance := "this paper: energy-resolved transport integrand of the hole mobility" },
    intake := arXiv_2612_06750_intake }

/-- Claim 1: using mode-resolved first-principles calculations, we demonstrate that the hole mobility in two-dimensional indium selenide (2D-InSe) can exhibit an anomalous positive temperature coefficient
    The paper's criterion for "anomalous" is the sign: it states that carrier mobility in
    semiconductors typically has a negative temperature coefficient, so a positive one is
    anomalous by that criterion. The computed hole coefficient is positive and the computed
    hole mobility increases with temperature. -/
theorem arXiv_2612_06750_claim_1 :
    R3294ea461dc7f8b2.value.carrier = .hole ∧
    R3294ea461dc7f8b2.value.solver = .iterativeBoltzmann ∧
    0 < R3294ea461dc7f8b2.value.coefficient ∧
    R4dc92620b4c89b78.value.carrier = .hole ∧
    R4dc92620b4c89b78.value.solver = .iterativeBoltzmann ∧
    R4dc92620b4c89b78.value.trend = .increasing := by
  decide +kernel

/-- Claim 2: This counterintuitive feature is attributed to the Van Hove singularity in the electronic density of state originating from the inverted Mexican-hat valence band structure, which induces a non-monotonic scattering rate profile with a distinct dip in the electron-phonon scattering rate
    Proved: the valence band has an inverted Mexican-hat shape, the valence band-edge density
    of states has a Van Hove singularity, and the hole scattering rate rises with depth, then
    decays, with a dip deeper than the rise.
    not stated: attributed: the paper gives no test of the causal attribution of the positive coefficient to the singularity.
    not stated: originating: the paper gives no test that the singularity originates from the band shape.
    not stated: induces: the paper gives no test that the singularity causes the scattering profile.
    not stated: distinct: the paper gives no criterion for when a dip is distinct. -/
theorem arXiv_2612_06750_claim_2 :
    R015a6b0039ed8932.value.band = .valence ∧
    R015a6b0039ed8932.value.shape = .invertedMexicanHat ∧
    Re2c34f2e3ad69f53.value.band = .valence ∧
    Re2c34f2e3ad69f53.value.feature = .vanHoveSingularity ∧
    Rfd153136120ba2a9.value.carrier = .hole ∧
    RisesThenDips Rfd153136120ba2a9.value := by
  unfold RisesThenDips; decide +kernel

/-- Claim 3: Thermal activation enables the low-energy electron states with relatively low electron-phonon scattering rates to contribute to hole transport at elevated temperatures
    Proved: at temperatures above the room-temperature record, the hole transport integrand
    is broadened to states of lower valence-band energy and states with relatively low
    scattering rates are involved in hole transport.
    not stated: enables: the paper attributes the broadening to thermal activation but gives no test of that causal role. -/
theorem arXiv_2612_06750_claim_3 :
    R9a80b82a49fdb165.value.highK < Rc92f85345961ea32.value.lowK ∧
    Rc92f85345961ea32.value.carrier = .hole ∧
    Rc92f85345961ea32.value.window = .broadenedToLowerEnergies ∧
    Rc92f85345961ea32.value.lowScatteringStatesInvolved = some true := by
  decide +kernel

/-- Claim 4: the hole mobility of 2D-InSe is enhanced by 16.8% at 600 K compared to the room-temperature value -/
theorem arXiv_2612_06750_claim_4 :
    R182256eda62b1c45.value.carrier = .hole ∧
    R182256eda62b1c45.value.temperatureK = 600 ∧
    R182256eda62b1c45.value.reference = "the room-temperature value" ∧
    R182256eda62b1c45.value.changePercent = 16.8 := by
  decide +kernel

end Organum
