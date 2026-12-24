import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_25803_intake : Intake :=
  { source := "sha256:b6603a56ebd75a0992de476bf9de9424d26e4594628764d8bbc570e7097f40d5", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- whether a simulated atmosphere carries radiatively active clouds, and with
    which reference particle radius (micrometres) of their size distribution.
    No library word describes the cloud setup of a circulation model. -/
inductive GCMCloudSetup where
  /-- no clouds. -/
  | cloudFree
  /-- clouds with the given reference particle radius in micrometres. -/
  | cloudy (referenceRadiusMicron : Nat)
  deriving DecidableEq, Repr

/-- how a general-circulation model damps its large-scale horizontal winds. -/
inductive GCMWindDrag where
  /-- no explicit drag on the large-scale winds. -/
  | dragFree
  /-- a linear Rayleigh drag with one timescale (seconds), fixed in space and time. -/
  | uniformRayleigh (timescaleSeconds : Nat)
  /-- a linear drag whose local timescale follows a magnetic (Ohmic)
      prescription, floored at the given minimum timescale (seconds). -/
  | magnetic (floorSeconds : Nat)
  deriving DecidableEq, Repr

/-- one model sequence of a circulation-model grid: its cloud setup and its drag. -/
structure GCMSequenceSetup where
  /-- the cloud setup. -/
  cloud : GCMCloudSetup
  /-- the wind drag. -/
  drag : GCMWindDrag
  deriving DecidableEq, Repr

/-- the direction of a change in a simulated quantity that a paper reports when
    one ingredient is added to its models, against the same models without it,
    in the paper's qualitative words rather than as a number. -/
inductive SimulatedChange where
  /-- the quantity becomes larger. -/
  | increases
  /-- the quantity becomes smaller. -/
  | decreases
  deriving DecidableEq, Repr

/-- a qualitative effect a paper reports from its own simulations: adding an
    ingredient changes a quantity in a stated direction. Unlike the library's
    `ModelExperimentComparison`, it compares models with models, not with
    measurements, and it carries no number. -/
structure SimulatedEffect where
  /-- what is added to the models. -/
  ingredient : String
  /-- the models it is compared against. -/
  baseline : String
  /-- the simulated quantity that changes. -/
  quantity : String
  /-- the models and conditions the effect is reported for. -/
  scope : String
  /-- the model output it is read from. -/
  basis : String
  /-- how general the paper says the effect is. -/
  generality : String
  /-- the reported direction of the change. -/
  change : SimulatedChange

/-- a qualitative effect a paper reports for adding wind drag to its models,
    with the drag prescriptions it is stated for. Unlike `SimulatedEffect`,
    the added ingredient is a list of drag prescriptions rather than words. -/
structure DragEffect where
  /-- the drag prescriptions the effect is stated for. -/
  drags : List GCMWindDrag
  /-- the models it is compared against. -/
  baseline : String
  /-- the simulated quantity that changes. -/
  quantity : String
  /-- the models it is reported for. -/
  scope : String
  /-- qualifications and the reason given. -/
  note : String
  /-- the reported direction of the change. -/
  change : SimulatedChange

/-- how the size of a reported effect varies as a model parameter rises. -/
inductive EffectAlongParameter where
  /-- the effect becomes smaller as the parameter rises. -/
  | weakensAsItRises
  /-- the effect becomes larger as the parameter rises. -/
  | strengthensAsItRises
  deriving DecidableEq, Repr

/-- a reported variation of the size of a simulated effect along a model
    parameter, with the reason the paper gives for it. -/
structure SimulatedEffectTrend where
  /-- the effect whose size varies. -/
  effect : String
  /-- the parameter it varies along. -/
  parameter : String
  /-- the models it is reported for. -/
  scope : String
  /-- the reason the paper gives. -/
  reasonGiven : String
  /-- how the effect varies. -/
  trend : EffectAlongParameter

/-- the state of the equatorial (zonal) jet a paper reports for some of its
    simulations. -/
inductive EquatorialJetState where
  /-- a superrotating equatorial jet forms. -/
  | developed
  /-- the jet is suppressed. -/
  | suppressed
  deriving DecidableEq, Repr

/-- a paper's report of the equatorial jet in a set of its simulations. -/
structure EquatorialJetReport where
  /-- the drag of the models. -/
  drag : GCMWindDrag
  /-- which models. -/
  models : String
  /-- the reported jet state. -/
  state : EquatorialJetState
  /-- the upper jet speed as printed (km/s), if printed. -/
  speedUpToKmPerS : Option Rat
  /-- the lower end of the speeds, as worded, if worded. -/
  speedLowWording : String

/-- a qualitative cloud amount a paper reports for a region of a simulated
    nightside. -/
inductive NightsideCloudAmount where
  /-- clouds are depleted (the region is relatively clear). -/
  | depleted
  /-- clouds have significant coverage. -/
  | substantial
  deriving DecidableEq, Repr

/-- how firmly a paper states a finding or an attribution. -/
inductive FindingHedge where
  /-- stated without hedge. -/
  | asserted
  /-- stated as likely. -/
  | likely
  deriving DecidableEq, Repr

/-- the latitudinal pattern of nightside clouds a paper reports for a set of
    its simulations. -/
structure NightsideCloudPattern where
  /-- the drag of the models. -/
  drag : GCMWindDrag
  /-- which models. -/
  models : String
  /-- the approximate lower bound of equilibrium temperature (K) the pattern
      is stated for, if one is given. -/
  teqAtLeastApprox : Option Nat
  /-- how the temperature condition is worded. -/
  teqWording : String
  /-- the reported cloud amount near the nightside equator. -/
  equatorialCloud : NightsideCloudAmount
  /-- whether the nightside equatorial region is reported warm (hot). -/
  equatorialWarm : Bool
  /-- the reported cloud amount at mid-to-high latitudes, if reported. -/
  midToHighLatitudeCloud : Option NightsideCloudAmount
  /-- what the paper attributes the equatorial state to. -/
  equatorialStateAttributedTo : String
  /-- how firmly the attribution is stated. -/
  attributionHedge : FindingHedge

/-- how a simulated quantity compares with observed values, in a paper's words. -/
inductive ModelVersusObserved where
  /-- the models exceed the observed values. -/
  | overestimates
  /-- the models are low enough to explain the observed values. -/
  | lowEnoughToExplain
  deriving DecidableEq, Repr

/-- a paper's qualitative verdict on simulated against observed values over a
    range of equilibrium temperature. -/
structure ModelObservationVerdict where
  /-- the drag of the models. -/
  drag : GCMWindDrag
  /-- which models. -/
  models : String
  /-- whether the verdict is stated for every cloud setup of these models. -/
  allCloudSetups : Bool
  /-- the quantity compared. -/
  quantity : String
  /-- the observed values compared with. -/
  observedBy : String
  /-- the approximate lower bound of equilibrium temperature (K). -/
  teqAtLeastApprox : Nat
  /-- the verdict. -/
  verdict : ModelVersusObserved

/-- how a printed pair of values over a span of equilibrium temperature is read. -/
inductive PrintedSpanReading where
  /-- the first value at the lowest temperature of the span, the second at the highest. -/
  | endValues
  /-- every value over the span lies between the first and the second. -/
  | bounds
  deriving DecidableEq, Repr

/-- a printed pair of simulated nightside brightness temperatures (K) of one
    model sequence over a span of equilibrium temperature. -/
structure NightsideTbSpan where
  /-- the model sequence. -/
  run : GCMSequenceSetup
  /-- the photometric band. -/
  band : String
  /-- lowest equilibrium temperature of the span (K). -/
  teqLowK : Nat
  /-- highest equilibrium temperature of the span (K). -/
  teqHighK : Nat
  /-- first printed value (K). -/
  firstK : Nat
  /-- second printed value (K). -/
  secondK : Nat
  /-- how the pair is read. -/
  reading : PrintedSpanReading
  /-- whether the paper marks the values approximate. -/
  approximate : Bool

/-- whether a spectral band of a thermal spectrum appears in emission or in
    absorption against its continuum. -/
inductive SpectralBandFeatureKind where
  /-- the band rises above its continuum. -/
  | emission
  /-- the band falls below its continuum. -/
  | absorption
  deriving DecidableEq, Repr

/-- the feature a spectral band shows in a simulated disk-integrated nightside
    spectrum. -/
structure NightsideBandFeature where
  /-- the model sequence. -/
  run : GCMSequenceSetup
  /-- equilibrium temperature (K). -/
  teqK : Nat
  /-- which band. -/
  band : String
  /-- whether cloud opacity is kept in the post-processed spectrum. -/
  cloudOpacityInPostProcessing : Bool
  /-- the feature shown. -/
  kind : SpectralBandFeatureKind

/-- the equilibrium temperatures a value is stated for. -/
inductive EquilibriumTemperatureCondition where
  /-- at and above the given temperature (K). -/
  | atLeast (kelvin : Nat)
  /-- at the given temperature (K). -/
  | exactly (kelvin : Nat)
  deriving DecidableEq, Repr

/-- a printed upper bound on Bond albedos of simulated planets. -/
structure BondAlbedoBound where
  /-- which models. -/
  models : String
  /-- how the albedo is obtained. -/
  method : String
  /-- the equilibrium temperatures it holds for. -/
  teq : EquilibriumTemperatureCondition
  /-- the bound. -/
  below : Rat
  /-- whether the bound is strict. -/
  strict : Bool

/-- the extent of cloud cover a paper reports for a region of its simulated planets. -/
inductive CloudCoverExtent where
  /-- limited coverage. -/
  | limited
  /-- extensive coverage. -/
  | extensive
  deriving DecidableEq, Repr

/-- a reported dayside cloud cover of simulated planets over a span of
    equilibrium temperature. -/
structure DaysideCloudCover where
  /-- which models. -/
  models : String
  /-- lowest equilibrium temperature (K). -/
  teqLowK : Nat
  /-- highest equilibrium temperature (K). -/
  teqHighK : Nat
  /-- the reported extent. -/
  extent : CloudCoverExtent

/-- a printed range of Bond albedos inferred from simulated thermal emission
    with an energy-balance model. -/
structure InferredBondAlbedoRange where
  /-- which models. -/
  models : String
  /-- equilibrium temperature (K). -/
  teqK : Nat
  /-- which filters feed the inference. -/
  filters : String
  /-- the inference method. -/
  method : String
  /-- lowest inferred albedo. -/
  low : Rat
  /-- highest inferred albedo. -/
  high : Rat

/-- the reported effect of clouds on thermal phase-curve amplitudes in the drag-free models. -/
def R8c8f67fc06be88b5 : Record SimulatedEffect :=
  { value :=
      { ingredient := "radiatively active clouds, with either reference particle radius of the grid",
        baseline := "the cloud-free models of the same grid",
        quantity := "thermal phase-curve amplitude, one minus the ratio of minimum to maximum flux, as a function of wavelength",
        scope := "drag-free models of this paper over its equilibrium-temperature grid",
        basis := "thermal phase curves post-processed from the GCMs, compared in this paper",
        generality := "in general, without a stated count or threshold",
        change := SimulatedChange.increases },
    intake := arXiv_2611_25803_intake }

/-- the reported effect of clouds on eastward thermal phase-curve offsets in the drag-free models. -/
def R80674bc9903b4f46 : Record SimulatedEffect :=
  { value :=
      { ingredient := "radiatively active clouds, with either reference particle radius of the grid",
        baseline := "the cloud-free models of the same grid",
        quantity := "eastward thermal phase-curve offset as a function of wavelength",
        scope := "drag-free models of this paper over its equilibrium-temperature grid",
        basis := "thermal phase curves post-processed from the GCMs, fitted per wavelength with a two-term sinusoid",
        generality := "in general, without a stated count or threshold",
        change := SimulatedChange.decreases },
    intake := arXiv_2611_25803_intake }

/-- how the cloudy to cloud-free phase-curve differences vary with equilibrium temperature. -/
def R54f61d37bf605c34 : Record SimulatedEffectTrend :=
  { value :=
      { effect := "difference in phase-curve amplitudes and offsets between cloudy and cloud-free models",
        parameter := "planetary equilibrium temperature",
        scope := "drag-free models of this paper",
        reasonGiven := "the total cloud mass in the atmosphere decreases with increasing equilibrium temperature",
        trend := EffectAlongParameter.weakensAsItRises },
    intake := arXiv_2611_25803_intake }

/-- the equatorial jet of the drag-free models. -/
def R043e731ea63c4072 : Record EquatorialJetReport :=
  { value :=
      { drag := GCMWindDrag.dragFree,
        models := "all drag-free models of this paper, cloud-free and cloudy",
        state := EquatorialJetState.developed,
        speedUpToKmPerS := some (10 : Rat),
        speedLowWording := "a few km per second; dominant superrotating jet, upper speed worded as about" },
    intake := arXiv_2611_25803_intake }

/-- the nightside equatorial state of the drag-free models at high equilibrium temperature. -/
def R7985474b91dd3daa : Record NightsideCloudPattern :=
  { value :=
      { drag := GCMWindDrag.dragFree,
        models := "drag-free models of this paper",
        teqAtLeastApprox := some 2200,
        teqWording := "approximately at or above, written with a greater-than-or-similar sign",
        equatorialCloud := NightsideCloudAmount.depleted,
        equatorialWarm := true,
        midToHighLatitudeCloud := none,
        equatorialStateAttributedTo := "the equatorial jets, which maintain warm, relatively clear nightside regions",
        attributionHedge := FindingHedge.asserted },
    intake := arXiv_2611_25803_intake }

/-- the latitudinal pattern of nightside clouds of the drag-free cloudy models as temperatures increase. -/
def Rb137b48e9239da72 : Record NightsideCloudPattern :=
  { value :=
      { drag := GCMWindDrag.dragFree,
        models := "drag-free cloudy models of this paper, vertically averaged cloud mass mixing ratio",
        teqAtLeastApprox := none,
        teqWording := "as temperatures increase over the grid; no threshold stated",
        equatorialCloud := NightsideCloudAmount.depleted,
        equatorialWarm := true,
        midToHighLatitudeCloud := some NightsideCloudAmount.substantial,
        equatorialStateAttributedTo := "the hot equator maintained by the strong equatorial jets",
        attributionHedge := FindingHedge.likely },
    intake := arXiv_2611_25803_intake }

/-- the drag-free models against the observed Spitzer nightside brightness temperatures at high equilibrium temperature. -/
def R8aea8d24015dd3d1 : Record ModelObservationVerdict :=
  { value :=
      { drag := GCMWindDrag.dragFree,
        models := "all drag-free models of this paper, cloud-free and cloudy",
        allCloudSetups := true,
        quantity := "nightside brightness temperature in the Spitzer 4.5 μm band",
        observedBy := "observed Spitzer phase-curve nightside brightness temperatures shown with the models",
        teqAtLeastApprox := 2200,
        verdict := ModelVersusObserved.overestimates },
    intake := arXiv_2611_25803_intake }

/-- the reported effect of clouds on how fast the drag-free nightside brightness temperature rises with equilibrium temperature. -/
def R21cce4d08c60e53d : Record SimulatedEffect :=
  { value :=
      { ingredient := "radiatively active clouds",
        baseline := "the cloud-free drag-free models",
        quantity := "rate at which the nightside brightness temperature rises with equilibrium temperature",
        scope := "drag-free models of this paper",
        basis := "post-processed nightside brightness temperatures shown against observations",
        generality := "stated for the cloudy models; attributed to progressing cloud clearing at the nightside equator",
        change := SimulatedChange.increases },
    intake := arXiv_2611_25803_intake }

/-- the equatorial jet of the magnetic-drag models. -/
def R4bd01d03b0055e4c : Record EquatorialJetReport :=
  { value :=
      { drag := GCMWindDrag.magnetic (10^2),
        models := "cloudy magnetic-drag models of the paper's circulation maps",
        state := EquatorialJetState.suppressed,
        speedUpToKmPerS := none,
        speedLowWording := "not stated" },
    intake := arXiv_2611_25803_intake }

/-- the reported effect of drag on nightside cloud coverage. -/
def R991771a629e97aaf : Record DragEffect :=
  { value :=
      { drags := [GCMWindDrag.uniformRayleigh (10^4), GCMWindDrag.magnetic (10^2)],
        baseline := "the drag-free models",
        quantity := "nightside cloud coverage",
        scope := "the drag models of the paper's circulation maps",
        note := "especially obvious with the uniform drag timescale; attributed to the suppression of zonal jet formation and heat transport",
        change := SimulatedChange.increases },
    intake := arXiv_2611_25803_intake }

/-- the cloud-free default magnetic-drag nightside brightness temperatures over the upper part of the grid. -/
def R4a068cb0d19fba18 : Record NightsideTbSpan :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudFree, drag := GCMWindDrag.magnetic (10^2) },
        band := "Spitzer 4.5 μm",
        teqLowK := 1800, teqHighK := 2800,
        firstK := 1190, secondK := 1200,
        reading := PrintedSpanReading.bounds,
        approximate := true },
    intake := arXiv_2611_25803_intake }

/-- the cloud-free default magnetic-drag nightside brightness temperatures across the grid, read as bounds. -/
def R924cb41fec60a8dd : Record NightsideTbSpan :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudFree, drag := GCMWindDrag.magnetic (10^2) },
        band := "Spitzer 4.5 μm",
        teqLowK := 1600, teqHighK := 2800,
        firstK := 1150, secondK := 1200,
        reading := PrintedSpanReading.bounds,
        approximate := true },
    intake := arXiv_2611_25803_intake }

/-- the cloud-free default magnetic-drag nightside brightness temperatures across the grid, read as end values. -/
def R0555c769dfb49e9b : Record NightsideTbSpan :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudFree, drag := GCMWindDrag.magnetic (10^2) },
        band := "Spitzer 4.5 μm",
        teqLowK := 1600, teqHighK := 2800,
        firstK := 1150, secondK := 1200,
        reading := PrintedSpanReading.endValues,
        approximate := true },
    intake := arXiv_2611_25803_intake }

/-- the default magnetic-drag nightside brightness temperatures across the grid for the larger cloud particles. -/
def Rc756c22ea4823e03 : Record NightsideTbSpan :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudy 5, drag := GCMWindDrag.magnetic (10^2) },
        band := "Spitzer 4.5 μm",
        teqLowK := 1600, teqHighK := 2800,
        firstK := 890, secondK := 1020,
        reading := PrintedSpanReading.endValues,
        approximate := true },
    intake := arXiv_2611_25803_intake }

/-- the default magnetic-drag nightside brightness temperatures across the grid for the smaller cloud particles. -/
def R18ede045c91f40e0 : Record NightsideTbSpan :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudy 1, drag := GCMWindDrag.magnetic (10^2) },
        band := "Spitzer 4.5 μm",
        teqLowK := 1600, teqHighK := 2800,
        firstK := 750, secondK := 1050,
        reading := PrintedSpanReading.endValues,
        approximate := true },
    intake := arXiv_2611_25803_intake }

/-- the reported effect of clouds on nightside spectral amplitudes in the degeneracy comparison. -/
def Rf517ebdc475b54d1 : Record SimulatedEffect :=
  { value :=
      { ingredient := "clouds of reference radius 5 μm in a drag-free model",
        baseline := "cloud-free models with drag, uniform drag and magnetic drag with floor 10^4 s, of comparable Spitzer 4.5 μm nightside brightness",
        quantity := "nightside thermal spectral amplitudes",
        scope := "equilibrium temperature 2000 K",
        basis := "nightside emission spectra post-processed from the GCMs",
        generality := "substantially weaker, for the compared models",
        change := SimulatedChange.decreases },
    intake := arXiv_2611_25803_intake }

/-- the near-infrared water feature of the drag-free small-particle cloudy model, with cloud opacity. -/
def Rdff53d37ac370671 : Record NightsideBandFeature :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudy 1, drag := GCMWindDrag.dragFree },
        teqK := 2000,
        band := "near-IR water bands",
        cloudOpacityInPostProcessing := true,
        kind := SpectralBandFeatureKind.emission },
    intake := arXiv_2611_25803_intake }

/-- the same water feature with cloud opacity removed in post-processing at fixed temperature structure. -/
def Rec55bd794264adc6 : Record NightsideBandFeature :=
  { value :=
      { run := { cloud := GCMCloudSetup.cloudy 1, drag := GCMWindDrag.dragFree },
        teqK := 2000,
        band := "the near-IR water band of the emission feature, disk-integrated",
        cloudOpacityInPostProcessing := false,
        kind := SpectralBandFeatureKind.absorption },
    intake := arXiv_2611_25803_intake }

/-- the directly diagnosed Bond albedos of the GCMs at high equilibrium temperature. -/
def R3979e6c41fd55174 : Record BondAlbedoBound :=
  { value :=
      { models := "cloud-free and cloudy GCMs with reference radii 5 and 1 μm; the figure places them in the drag-free sequences",
        method := "top-of-atmosphere reflected flux over incoming stellar flux, diagnosed in the GCMs",
        teq := EquilibriumTemperatureCondition.atLeast 2000,
        below := (0.01 : Rat),
        strict := true },
    intake := arXiv_2611_25803_intake }

/-- the dayside cloud cover of the GCMs over the grid. -/
def R15be5f3c75958320 : Record DaysideCloudCover :=
  { value :=
      { models := "the cloudy GCMs of this paper",
        teqLowK := 1600, teqHighK := 2800,
        extent := CloudCoverExtent.limited },
    intake := arXiv_2611_25803_intake }

/-- the Bond albedos inferred with the energy-balance model from the four Spitzer channels at the hottest grid point. -/
def R558624f3e92b02c6 : Record InferredBondAlbedoRange :=
  { value :=
      { models := "the model sequences of the paper's energy-balance comparison, cloud-free and cloudy, with and without drag",
        teqK := 2800,
        filters := "the four Spitzer IRAC channels, power-weighted mean brightness temperatures",
        method := "energy balance model of Cowan and Agol applied in this paper to the simulated dayside and nightside thermal emission",
        low := (0.13 : Rat),
        high := (0.24 : Rat) },
    intake := arXiv_2611_25803_intake }

/-- the Bond albedo from reflected stellar flux that the paper compares the inferred albedos with, at the hottest grid point. -/
def R3b9f0868c19dae3d : Record BondAlbedoBound :=
  { value :=
      { models := "the model sequences of the same comparison, as the paper words it",
        method := "from reflected stellar flux diagnosed in the GCMs",
        teq := EquilibriumTemperatureCondition.exactly 2800,
        below := (0.01 : Rat),
        strict := true },
    intake := arXiv_2611_25803_intake }

/-- Claim 1: We found that clouds generally increase phase-curve amplitudes and reduce eastward offsets, and these effects are most pronounced at relatively low T_eq and gradually weaken as T_eq increases.

    Stated over the drag-free models: adding clouds increases the thermal
    phase-curve amplitudes and decreases the eastward offsets, and the
    cloudy–cloud-free difference weakens as the equilibrium temperature rises,
    so it is largest at the low end of the grid.
    not stated: generally: the paper says "in general" but gives no count or share of wavelengths or cases.
    not stated: gradually: the paper gives no rate of weakening. -/
theorem arXiv_2611_25803_claim_1 :
    R8c8f67fc06be88b5.value.change = SimulatedChange.increases ∧
    R80674bc9903b4f46.value.change = SimulatedChange.decreases ∧
    R54f61d37bf605c34.value.trend = EffectAlongParameter.weakensAsItRises := by
  decide +kernel

/-- Claim 2: Without explicit dissipation of large-scale winds, strong equatorial jets develop, maintaining a hot equatorial region and clearing clouds near the nightside equator at T_eq >= 2200 K, with thick clouds instead forming mainly at mid-to-high latitudes.

    The drag-free models develop a superrotating equatorial jet; at
    T_eq ≳ 2200 K the jets maintain warm, relatively clear nightside
    equatorial regions; and the nightside clouds keep significant coverage at
    mid-to-high latitudes.
    not stated: strong: the paper gives no jet-speed threshold for strong.
    not stated: thick: the paper gives no optical-depth or mass threshold for thick clouds. -/
theorem arXiv_2611_25803_claim_2 :
    R043e731ea63c4072.value.drag = GCMWindDrag.dragFree ∧
    R043e731ea63c4072.value.state = EquatorialJetState.developed ∧
    R7985474b91dd3daa.value.drag = GCMWindDrag.dragFree ∧
    R7985474b91dd3daa.value.teqAtLeastApprox = some 2200 ∧
    R7985474b91dd3daa.value.equatorialWarm = true ∧
    R7985474b91dd3daa.value.equatorialCloud = NightsideCloudAmount.depleted ∧
    R7985474b91dd3daa.value.attributionHedge = FindingHedge.asserted ∧
    Rb137b48e9239da72.value.drag = GCMWindDrag.dragFree ∧
    Rb137b48e9239da72.value.midToHighLatitudeCloud = some NightsideCloudAmount.substantial := by
  decide +kernel

/-- Claim 3: These patchy nightside clouds do not sustain low nightside fluxes as temperatures rise, suggesting that clouds alone cannot explain the observed nightside brightness for ultra-hot Jupiters.

    The paper's test of explaining is that the model nightside brightness
    temperature is low enough against the observed Spitzer values. At
    T_eq ≳ 2200 K (the paper's ultra-hot Jupiter range) every drag-free model,
    whatever its clouds, overestimates it, and clouds make the nightside
    brightness temperature rise faster with T_eq than without them.
    not stated: patchy: the paper gives no measure of cloud patchiness. -/
theorem arXiv_2611_25803_claim_3 :
    R8aea8d24015dd3d1.value.drag = GCMWindDrag.dragFree ∧
    R8aea8d24015dd3d1.value.allCloudSetups = true ∧
    R8aea8d24015dd3d1.value.teqAtLeastApprox = 2200 ∧
    R8aea8d24015dd3d1.value.verdict = ModelVersusObserved.overestimates ∧
    R21cce4d08c60e53d.value.change = SimulatedChange.increases := by
  decide +kernel

/-- Claim 4: Strong dissipation, parameterized as magnetic drags, suppresses equatorial jets and promotes nightside cloud coverage.

    With the magnetic drag (floor 10^2 s) the zonal jets are suppressed, and
    drag, magnetic drag included, gives larger nightside cloud coverage.
    not stated: Strong: the paper gives no threshold of drag timescale or damping rate for strong dissipation. -/
theorem arXiv_2611_25803_claim_4 :
    R4bd01d03b0055e4c.value.drag = GCMWindDrag.magnetic (10^2) ∧
    R4bd01d03b0055e4c.value.state = EquatorialJetState.suppressed ∧
    R991771a629e97aaf.value.drags.contains (GCMWindDrag.magnetic (10^2)) = true ∧
    R991771a629e97aaf.value.change = SimulatedChange.increases := by
  decide +kernel

/-!
Claim 5: In both clear and cloudy models, drag weakens the dependence of Spitzer nightside brightness temperature on equilibrium temperature

No theorem: the claim compares drag models with drag-free models, and the
drag-free Spitzer nightside brightness temperatures and their dependence on
equilibrium temperature are shown only in the paper's figures; the text prints
no drag-free value or slope, so the comparison cannot be stated over records.
-/

/-- Claim 6: clouds further lower the nightside brightness temperature with the same drag prescription.

    Stated over the comparisons the paper prints, all in the Spitzer 4.5 μm
    band with the default magnetic drag (floor 10^2 s): at both ends of the
    grid (1600 and 2800 K) the cloudy sequences lie below the cloud-free one,
    whether the cloud-free pair 1150–1200 K is read as end values or as bounds,
    and at 2800 K also below the cloud-free band 1190–1200 K over 1800–2800 K.
    The paper prints no cloudy levels for its other drag prescriptions nor
    cloudy values at intermediate grid points. -/
theorem arXiv_2611_25803_claim_6 :
    R0555c769dfb49e9b.value.run.cloud = GCMCloudSetup.cloudFree ∧
    R0555c769dfb49e9b.value.reading = PrintedSpanReading.endValues ∧
    R924cb41fec60a8dd.value.reading = PrintedSpanReading.bounds ∧
    R4a068cb0d19fba18.value.reading = PrintedSpanReading.bounds ∧
    Rc756c22ea4823e03.value.run.cloud = GCMCloudSetup.cloudy 5 ∧
    R18ede045c91f40e0.value.run.cloud = GCMCloudSetup.cloudy 1 ∧
    Rc756c22ea4823e03.value.run.drag = R0555c769dfb49e9b.value.run.drag ∧
    R18ede045c91f40e0.value.run.drag = R0555c769dfb49e9b.value.run.drag ∧
    R924cb41fec60a8dd.value.run.drag = R0555c769dfb49e9b.value.run.drag ∧
    R4a068cb0d19fba18.value.run.drag = R0555c769dfb49e9b.value.run.drag ∧
    Rc756c22ea4823e03.value.teqLowK = R0555c769dfb49e9b.value.teqLowK ∧
    Rc756c22ea4823e03.value.teqHighK = R0555c769dfb49e9b.value.teqHighK ∧
    R18ede045c91f40e0.value.teqLowK = R0555c769dfb49e9b.value.teqLowK ∧
    R18ede045c91f40e0.value.teqHighK = R0555c769dfb49e9b.value.teqHighK ∧
    R924cb41fec60a8dd.value.teqLowK = R0555c769dfb49e9b.value.teqLowK ∧
    R924cb41fec60a8dd.value.teqHighK = R0555c769dfb49e9b.value.teqHighK ∧
    R4a068cb0d19fba18.value.teqHighK = R0555c769dfb49e9b.value.teqHighK ∧
    -- end-values reading of the cloud-free pair
    Rc756c22ea4823e03.value.firstK < R0555c769dfb49e9b.value.firstK ∧
    R18ede045c91f40e0.value.firstK < R0555c769dfb49e9b.value.firstK ∧
    Rc756c22ea4823e03.value.secondK < R0555c769dfb49e9b.value.secondK ∧
    R18ede045c91f40e0.value.secondK < R0555c769dfb49e9b.value.secondK ∧
    -- bounds reading: every cloud-free value is at least the lower bound
    Rc756c22ea4823e03.value.firstK < R924cb41fec60a8dd.value.firstK ∧
    R18ede045c91f40e0.value.firstK < R924cb41fec60a8dd.value.firstK ∧
    Rc756c22ea4823e03.value.secondK < R924cb41fec60a8dd.value.firstK ∧
    R18ede045c91f40e0.value.secondK < R924cb41fec60a8dd.value.firstK ∧
    -- at the hot end, below the cloud-free band over the upper grid
    Rc756c22ea4823e03.value.secondK < R4a068cb0d19fba18.value.firstK ∧
    R18ede045c91f40e0.value.secondK < R4a068cb0d19fba18.value.firstK := by
  decide +kernel

/-- Claim 7: Clouds also dampen amplitudes of thermal spectra on the nightside and, under small-particle conditions, can even produce emission features.

    At T_eq = 2000 K the drag-free 5 μm cloudy model has weaker nightside
    spectral amplitudes than the cloud-free drag models of comparable Spitzer
    brightness; the drag-free model with the smaller particles (1 μm) shows
    its near-IR water band in emission, and removing cloud opacity in
    post-processing at fixed temperature structure turns it to absorption. -/
theorem arXiv_2611_25803_claim_7 :
    Rf517ebdc475b54d1.value.change = SimulatedChange.decreases ∧
    Rdff53d37ac370671.value.run.cloud = GCMCloudSetup.cloudy 1 ∧
    Rdff53d37ac370671.value.cloudOpacityInPostProcessing = true ∧
    Rdff53d37ac370671.value.kind = SpectralBandFeatureKind.emission ∧
    Rec55bd794264adc6.value.run = Rdff53d37ac370671.value.run ∧
    Rec55bd794264adc6.value.teqK = Rdff53d37ac370671.value.teqK ∧
    Rec55bd794264adc6.value.cloudOpacityInPostProcessing = false ∧
    Rec55bd794264adc6.value.kind = SpectralBandFeatureKind.absorption := by
  decide +kernel

/-- Claim 8: Due to limited dayside cloud cover, our models yield negligible Bond albedos.

    Negligible is the paper's own test, below 0.01, which it prints for
    T_eq ≥ 2000 K; for 1600 and 1800 K it prints no value. Dayside cloud
    coverage is limited over 1600–2800 K.
    not stated: due to: the paper offers the limited dayside cloud cover as the explanation without a test that separates it from other causes. -/
theorem arXiv_2611_25803_claim_8 :
    R3979e6c41fd55174.value.teq = EquilibriumTemperatureCondition.atLeast 2000 ∧
    R3979e6c41fd55174.value.strict = true ∧
    R3979e6c41fd55174.value.below = (0.01 : Rat) ∧
    R15be5f3c75958320.value.extent = CloudCoverExtent.limited := by
  decide +kernel

/-- Claim 9: Finally, interpreting simulated thermal phase curves with energy balance models in near-IR and IR bands tends to overestimate the Bond albedos of ultra-hot Jupiters by an order of magnitude or more.

    An order of magnitude is a factor of 10. At T_eq = 2800 K (an ultra-hot
    Jupiter in the paper's range T_eq ≳ 2200 K) the lowest albedo inferred
    from the four Spitzer channels is at least ten times the strict bound on
    the albedo from reflected stellar flux. The text prints this only for the
    Spitzer channels; other filter combinations are shown only in a figure.
    not stated: tends to: the paper gives no share of cases or filter sets for which the overestimate must hold. -/
theorem arXiv_2611_25803_claim_9 :
    R558624f3e92b02c6.value.teqK = 2800 ∧
    R3b9f0868c19dae3d.value.teq = EquilibriumTemperatureCondition.exactly 2800 ∧
    R3b9f0868c19dae3d.value.strict = true ∧
    (10 : Rat) * R3b9f0868c19dae3d.value.below ≤ R558624f3e92b02c6.value.low := by
  decide +kernel

end Organum
