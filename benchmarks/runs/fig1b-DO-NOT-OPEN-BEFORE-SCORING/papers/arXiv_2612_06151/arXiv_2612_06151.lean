import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_06151_intake : Intake :=
  { source := "sha256:f0af02b4ac67ee504846dd2bdf1374fca118e999d6dca2825109f9a5bcc03def", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+fd508ae78ae9", submitter := "organum-reader" }

/-- a rocky body of the Solar System whose mantle is modelled. -/
inductive SolarSystemRockyBody where
  /-- the Earth. -/
  | earth
  /-- Mars. -/
  | mars
  /-- the Moon. -/
  | moon
  deriving DecidableEq, Repr

/-- where in a rocky body's mantle an oxygen-fugacity value is taken. -/
inductive MantleFO2Location where
  /-- at the core-mantle boundary, the base of the mantle. -/
  | coreMantleBoundary
  /-- at the surface of the mantle, its interface with the atmosphere. -/
  | mantleSurface
  deriving DecidableEq, Repr

/-- the base-of-mantle conditions of one rocky body in a mantle
    oxygen-fugacity benchmark, as a paper adopts them. Unlike
    `ModelExperimentComparison`, which describes a set of paired predicted and
    measured values, this holds only the inputs a benchmark calculation starts
    from. -/
structure MantleBenchmarkCase where
  /-- the body. -/
  body : SolarSystemRockyBody
  /-- the pressure at the base of the mantle, in GPa. -/
  basalPressureGPa : Rat
  /-- the oxygen fugacity at the base of the mantle, as the base-ten logarithm
      of the oxygen fugacity minus that of the iron–wüstite buffer. -/
  basalLogFO2MinusIW : Rat
  /-- the iron content of the silicate melt assumed for the equation of state,
      in mole percent. -/
  meltIronMolPercent : Rat
  /-- where these inputs come from. -/
  source : String

/-- which thermal profile a mantle oxygen-fugacity benchmark uses. -/
inductive FO2BenchmarkThermalProfile where
  /-- the reference study's own thermal profile, digitized from its figure. -/
  | digitizedFromReference
  /-- an adiabat computed by the paper itself. -/
  | computedInThisPaper
  deriving DecidableEq, Repr

/-- how a paper words the agreement between its profiles and a reference
    study's profiles, when it gives no numerical metric. -/
inductive ProfileAgreementWording where
  /-- the profiles are said to be identical. -/
  | identical
  /-- the agreement is said to be essentially exact. -/
  | essentiallyExact
  deriving DecidableEq, Repr

/-- a reported recalculation of a reference study's mantle model profiles with
    the paper's own model, and how the paper words the agreement. Differs from
    `ModelExperimentComparison` in that both sides are model results and the
    agreement is qualitative, not a count or statistic. -/
structure MantleProfileReproduction where
  /-- the model used for the recalculation. -/
  model : String
  /-- the published profiles being reproduced. -/
  reference : String
  /-- the quantity profiled. -/
  quantity : String
  /-- the bodies whose profiles are recalculated. -/
  bodies : List SolarSystemRockyBody
  /-- which thermal profile is used. -/
  thermalProfile : FO2BenchmarkThermalProfile
  /-- the inputs of the recalculation. -/
  inputs : String
  /-- how the comparison is made. -/
  howCompared : String
  /-- how the paper words the agreement. -/
  agreement : ProfileAgreementWording

/-- a reported sensitivity of a computed mantle oxygen-fugacity quantity to the
    choice of thermal profile, as the paper words it. -/
structure FO2ThermalProfileSensitivity where
  /-- the bodies concerned. -/
  bodies : List SolarSystemRockyBody
  /-- the quantity whose sensitivity is reported. -/
  quantity : String
  /-- which thermal profiles are compared. -/
  profilesCompared : String
  /-- the effect as the paper words it. -/
  effectStated : String

/-- a sub-selection of a synthetic planet population used as model input:
    where it comes from, the cuts applied, its size, and the parameters the
    paper adds to it. -/
structure SyntheticPlanetSubselection where
  /-- where the population comes from. -/
  origin : String
  /-- lower bound of the planetary-mass cut, in Earth masses (strict). -/
  minMassEarth : Rat
  /-- upper bound of the planetary-mass cut, in Earth masses (strict). -/
  maxMassEarth : Rat
  /-- upper bound of the planetary-radius cut, in Earth radii (strict). -/
  maxPlanetRadiusEarth : Rat
  /-- upper bound of the mantle-surface-temperature cut, in K (strict). -/
  maxSurfaceTemperatureK : Rat
  /-- why the temperature cut is applied. -/
  temperatureCutReason : String
  /-- the number of planets after the cuts. -/
  count : Nat
  /-- lower end of the core-mass-fraction sampling range. -/
  coreMassFractionMin : Rat
  /-- upper end of the core-mass-fraction sampling range. -/
  coreMassFractionMax : Rat
  /-- how the core mass fraction is sampled. -/
  coreMassFractionSampling : String
  /-- the assumed core mass density, in g cm⁻³. -/
  coreDensityGramPerCm3 : Rat

/-- a variable of a planet interior model. -/
inductive PlanetInteriorModelVariable where
  /-- the temperature at the surface of the mantle. -/
  | surfaceTemperature
  /-- the pressure at the surface of the mantle. -/
  | surfacePressure
  /-- the core mass fraction. -/
  | coreMassFraction
  /-- the planetary mass. -/
  | planetaryMass
  /-- the ratio of ferric to ferrous iron abundances in the mantle. -/
  | ferricToFerrousRatio
  deriving DecidableEq, Repr

/-- the direction of a reported oxygen-fugacity trend or change. -/
inductive FO2TrendDirection where
  /-- the quantity rises as the variable rises (or from start to end). -/
  | increasing
  /-- the quantity falls as the variable rises (or from start to end). -/
  | decreasing
  deriving DecidableEq, Repr

/-- a reported trend of a model's oxygen fugacity relative to the iron–wüstite
    buffer with one model variable, over a population. -/
structure ModelFO2Trend where
  /-- the population over which the trend is reported. -/
  population : String
  /-- where the oxygen fugacity minus the buffer is taken. -/
  deltaIWAt : MantleFO2Location
  /-- the variable the trend is with. -/
  trendVariable : PlanetInteriorModelVariable
  /-- variables held fixed when reading the trend. -/
  heldFixed : List PlanetInteriorModelVariable
  /-- the direction. -/
  direction : FO2TrendDirection
  /-- the strength as the paper words it. -/
  strengthStated : String
  /-- how the trend was obtained. -/
  how : String

/-- a reported masking of one variable's effect on a model's oxygen fugacity
    by another variable's effect, over a population. -/
structure MaskedFO2Dependence where
  /-- the population. -/
  population : String
  /-- where the oxygen fugacity is taken. -/
  deltaIWAt : MantleFO2Location
  /-- the variable whose effect is masked. -/
  masked : PlanetInteriorModelVariable
  /-- the variable whose effect masks it. -/
  maskedBy : PlanetInteriorModelVariable
  /-- the wording. -/
  wording : String
  /-- how it was obtained. -/
  how : String

/-- the sources a paper names for scatter in a model's oxygen fugacity. -/
structure FO2ScatterSources where
  /-- where the oxygen fugacity is taken. -/
  deltaIWAt : MantleFO2Location
  /-- the variables whose variations cause the scatter. -/
  sources : List PlanetInteriorModelVariable
  /-- the variables whose scatter this is in addition to. -/
  inAdditionTo : List PlanetInteriorModelVariable
  /-- how this was obtained. -/
  how : String

/-- a reported change of the oxygen fugacity between two places in a mantle,
    in orders of magnitude (base-ten logarithm units). -/
structure FO2OrdersOfMagnitudeChange where
  /-- the planets the statement covers. -/
  population : String
  /-- the starting place. -/
  fromLocation : MantleFO2Location
  /-- the ending place. -/
  toLocation : MantleFO2Location
  /-- the direction from start to end. -/
  direction : FO2TrendDirection
  /-- the change, in orders of magnitude. -/
  orders : Rat
  /-- whether the paper words the value as approximate ("about"). -/
  approximate : Bool
  /-- the core mass fraction assumed. -/
  coreMassFraction : Rat
  /-- how it was obtained. -/
  how : String

/-- a ratio of outgassed gas fugacities. -/
inductive OutgassedFugacityRatio where
  /-- water to hydrogen. -/
  | waterToHydrogen
  /-- carbon dioxide to carbon monoxide. -/
  | carbonDioxideToCarbonMonoxide
  deriving DecidableEq, Repr

/-- a reported misestimate of an outgassed fugacity ratio when the oxygen
    fugacity of one place in the mantle is used instead of another, as a range
    in orders of magnitude. -/
structure OutgassingRatioMisestimate where
  /-- the ratio. -/
  ratio : OutgassedFugacityRatio
  /-- where the oxygen fugacity is assumed to hold throughout the mantle. -/
  assumedFugacityAt : MantleFO2Location
  /-- where the oxygen fugacity the paper takes as correct is taken. -/
  correctFugacityAt : MantleFO2Location
  /-- whether the ratio is under-estimated (true) or over-estimated (false). -/
  underEstimated : Bool
  /-- low end of the misestimate, in orders of magnitude. -/
  lowOrders : Rat
  /-- high end of the misestimate, in orders of magnitude. -/
  highOrders : Rat
  /-- whether the paper words the range as approximate ("about"). -/
  approximate : Bool
  /-- the planets concerned. -/
  population : String
  /-- how it was obtained. -/
  how : String

/-- the basal inputs of the Earth, Mars and Moon benchmarks. -/
def Raef6edecbc1d7f4c : Record (List MantleBenchmarkCase) :=
  { value :=
      [ { body := SolarSystemRockyBody.earth,
          basalPressureGPa := (55 : Rat),
          basalLogFO2MinusIW := (-2 : Rat),
          meltIronMolPercent := (12.5 : Rat),
          source := "basal pressure and basal oxygen fugacity adopted from Deng et al.; melt iron content chosen in this paper from estimates compiled by Deng et al." },
        { body := SolarSystemRockyBody.mars,
          basalPressureGPa := (14 : Rat),
          basalLogFO2MinusIW := (-1.5 : Rat),
          meltIronMolPercent := (25 : Rat),
          source := "basal pressure and basal oxygen fugacity adopted from Deng et al.; melt iron content chosen in this paper from estimates compiled by Deng et al." },
        { body := SolarSystemRockyBody.moon,
          basalPressureGPa := (5 : Rat),
          basalLogFO2MinusIW := (-2 : Rat),
          meltIronMolPercent := (12.5 : Rat),
          source := "basal pressure and basal oxygen fugacity adopted from Deng et al.; melt iron content chosen in this paper from estimates compiled by Deng et al." } ],
    intake := arXiv_2612_06151_intake }

/-- the recalculation of the Deng et al. mantle profiles with their digitized
    thermal profile, as worded in the main text. -/
def R371b7e0fb54c0951 : Record MantleProfileReproduction :=
  { value :=
      { model := "thermodynamic model of this paper: iron and oxygen chemistry, with a non-ideal mixing term added for the benchmarks, the solid iron–wüstite buffer of Campbell et al., and the equation-of-state parameters of Deng et al.",
        reference := "mantle oxygen fugacity profiles published by Deng et al.",
        quantity := "oxygen fugacity relative to the iron–wüstite buffer across the mantle, along the adiabat",
        bodies := [SolarSystemRockyBody.earth, SolarSystemRockyBody.mars, SolarSystemRockyBody.moon],
        thermalProfile := FO2BenchmarkThermalProfile.digitizedFromReference,
        inputs := "thermal profile of Deng et al. digitized; basal pressures and basal oxygen fugacities adopted from Deng et al.; ferric-to-ferrous ratio solved at the base",
        howCompared := "plotted profiles compared with the published ones; no numerical metric reported",
        agreement := ProfileAgreementWording.essentiallyExact },
    intake := arXiv_2612_06151_intake }

/-- the same recalculation, as worded in the appendix. -/
def R500012257f316932 : Record MantleProfileReproduction :=
  { value :=
      { model := "thermodynamic model of this paper: iron and oxygen chemistry, with a non-ideal mixing term added for the benchmarks, the solid iron–wüstite buffer of Campbell et al., and the equation-of-state parameters of Deng et al.",
        reference := "mantle oxygen fugacity profiles published by Deng et al.",
        quantity := "oxygen fugacity relative to the iron–wüstite buffer across the mantle, along the adiabat",
        bodies := [SolarSystemRockyBody.earth, SolarSystemRockyBody.mars, SolarSystemRockyBody.moon],
        thermalProfile := FO2BenchmarkThermalProfile.digitizedFromReference,
        inputs := "thermal profile of Deng et al. digitized; basal pressures and basal oxygen fugacities adopted from Deng et al.; ferric-to-ferrous ratio solved at the base",
        howCompared := "plotted profiles compared with the published ones; no numerical metric reported",
        agreement := ProfileAgreementWording.identical },
    intake := arXiv_2612_06151_intake }

/-- the sensitivity of Earth's computed surface oxygen fugacity to the two
    cold thermal profiles computed in this paper. -/
def Ra5cf865a57377ea3 : Record FO2ThermalProfileSensitivity :=
  { value :=
      { bodies := [SolarSystemRockyBody.earth],
        quantity := "surface oxygen fugacity computed with this paper's thermodynamic model",
        profilesCompared := "the two cold adiabats computed in this paper with BurnMan for the two magnesium silicate melt compositions",
        effectStated := "differs by about half an order of magnitude" },
    intake := arXiv_2612_06151_intake }

/-- the sensitivity of Earth's computed surface oxygen fugacity to the choice
    of temperature-pressure profile, as worded in the methods section. -/
def R1c20e2acca5ac642 : Record FO2ThermalProfileSensitivity :=
  { value :=
      { bodies := [SolarSystemRockyBody.earth],
        quantity := "oxygen fugacity at the surface of the mantle",
        profilesCompared := "the choice of temperature-pressure profile, not further specified in the passage",
        effectStated := "about an order of magnitude" },
    intake := arXiv_2612_06151_intake }

/-- the insensitivity of the computed Mars and Moon profiles to the thermal
    profile. -/
def R83d2c09a3b32a8fe : Record FO2ThermalProfileSensitivity :=
  { value :=
      { bodies := [SolarSystemRockyBody.mars, SolarSystemRockyBody.moon],
        quantity := "computed mantle oxygen fugacity profiles",
        profilesCompared := "the adiabatic thermal profiles computed in this paper",
        effectStated := "insensitive to the choice of adiabatic thermal profile" },
    intake := arXiv_2612_06151_intake }

/-- the paper's sub-selection of the synthetic sub-Neptune population. -/
def R90073183b7668785 : Record SyntheticPlanetSubselection :=
  { value :=
      { origin := "synthetic sub-Neptune population of Rogers and Owen, generated with photo-evaporation and retained for consistency with the observed radius distribution",
        minMassEarth := (2 : Rat),
        maxMassEarth := (5 : Rat),
        maxPlanetRadiusEarth := (4 : Rat),
        maxSurfaceTemperatureK := (4000 : Rat),
        temperatureCutReason := "to avoid planets whose mantle-atmosphere interface becomes supercritical",
        count := 1555,
        coreMassFractionMin := (0.3 : Rat),
        coreMassFractionMax := (0.7 : Rat),
        coreMassFractionSampling := "uniformly and randomly sampled by this paper",
        coreDensityGramPerCm3 := (10 : Rat) },
    intake := arXiv_2612_06151_intake }

/-- the trend of the mantle-surface oxygen fugacity with surface temperature
    in the synthetic sub-Neptune population. -/
def Rc5bbb567601aca5a : Record ModelFO2Trend :=
  { value :=
      { population := "the paper's sub-selection of the synthetic sub-Neptune population of Rogers and Owen, each planet with a randomly drawn core mass fraction",
        deltaIWAt := MantleFO2Location.mantleSurface,
        trendVariable := PlanetInteriorModelVariable.surfaceTemperature,
        heldFixed := [PlanetInteriorModelVariable.planetaryMass],
        direction := FO2TrendDirection.decreasing,
        strengthStated := "strongly influenced",
        how := "computed in this paper with its structure and thermodynamic models, the mantle adiabat of Korenaga, and the surface conditions of the synthetic population" },
    intake := arXiv_2612_06151_intake }

/-- the masking of the core-mass-fraction effect by the temperature effect at
    the mantle surface. -/
def R5082399ace370ecf : Record MaskedFO2Dependence :=
  { value :=
      { population := "the paper's sub-selection of the synthetic sub-Neptune population of Rogers and Owen, each planet with a randomly drawn core mass fraction",
        deltaIWAt := MantleFO2Location.mantleSurface,
        masked := PlanetInteriorModelVariable.coreMassFraction,
        maskedBy := PlanetInteriorModelVariable.surfaceTemperature,
        wording := "masked by this temperature effect",
        how := "read from the paper's computed population; no measure of the relative effects is reported" },
    intake := arXiv_2612_06151_intake }

/-- the sources of scatter in the mantle-surface oxygen fugacity named by the
    paper's model. -/
def R1e1036ec7b2f1534 : Record FO2ScatterSources :=
  { value :=
      { deltaIWAt := MantleFO2Location.mantleSurface,
        sources := [PlanetInteriorModelVariable.surfaceTemperature, PlanetInteriorModelVariable.surfacePressure],
        inAdditionTo := [PlanetInteriorModelVariable.ferricToFerrousRatio],
        how := "derived in this paper from its model equation for the surface oxygen fugacity, in which the equilibrium constant is evaluated at the surface temperature and pressure" },
    intake := arXiv_2612_06151_intake }

/-- the change of oxygen fugacity from core-mantle boundary to mantle surface
    in the paper's sub-Neptune profiles. -/
def R3d1efb8096069f82 : Record FO2OrdersOfMagnitudeChange :=
  { value :=
      { population := "example mantle profiles of planets from the paper's synthetic sub-Neptune sub-selection, the statement being worded as general",
        fromLocation := MantleFO2Location.coreMantleBoundary,
        toLocation := MantleFO2Location.mantleSurface,
        direction := FO2TrendDirection.increasing,
        orders := (6 : Rat),
        approximate := true,
        coreMassFraction := (0.3 : Rat),
        how := "computed in this paper with its structure and thermodynamic models along the mantle adiabat" },
    intake := arXiv_2612_06151_intake }

/-- the under-estimate of the outgassed water-to-hydrogen fugacity ratio when
    the core-mantle-boundary oxygen fugacity is assumed throughout the mantle. -/
def R39c938ddb9947818 : Record OutgassingRatioMisestimate :=
  { value :=
      { ratio := OutgassedFugacityRatio.waterToHydrogen,
        assumedFugacityAt := MantleFO2Location.coreMantleBoundary,
        correctFugacityAt := MantleFO2Location.mantleSurface,
        underEstimated := true,
        lowOrders := (2 : Rat),
        highOrders := (3 : Rat),
        approximate := true,
        population := "the paper's synthetic sub-Neptune sub-selection; outgassed hydrogen only, not the primordial hydrogen atmosphere",
        how := "computed in this paper; how the fugacity ratios were computed is not described" },
    intake := arXiv_2612_06151_intake }

/-- the under-estimate of the outgassed carbon dioxide to carbon monoxide
    fugacity ratio under the same assumption. -/
def Ra34eb5a81adc8060 : Record OutgassingRatioMisestimate :=
  { value :=
      { ratio := OutgassedFugacityRatio.carbonDioxideToCarbonMonoxide,
        assumedFugacityAt := MantleFO2Location.coreMantleBoundary,
        correctFugacityAt := MantleFO2Location.mantleSurface,
        underEstimated := true,
        lowOrders := (2 : Rat),
        highOrders := (4 : Rat),
        approximate := true,
        population := "the paper's synthetic sub-Neptune sub-selection",
        how := "computed in this paper; how the fugacity ratios were computed is not described" },
    intake := arXiv_2612_06151_intake }

/-!
Claim 1: Since the partitioning of oxygen between ferrous and ferric iron depends on temperature and pressure, a gradient of oxygen fugacity must exist across any mantle.

No theorem: the sentence is a theoretical inference about every mantle from a
thermodynamic premise (and the footnoted assumption of a uniform ferric to
ferrous ratio); the paper reports no observation of it, so it cannot be stated
over records without changing its meaning.
-/

/-- Claim 2: Our fast, semi-analytical thermodynamic model is able to reproduce the oxygen fugacity gradients across the mantles of Earth, Mars and the Moon.

    Stated over the paper's recalculation of the Deng et al. profiles for
    Earth, Mars and the Moon using their digitized thermal profile, whose
    agreement the paper words as essentially exact (main text) and identical
    (appendix).
    not stated: fast: the paper describes its volume integral as needing only two numerical solves but reports no computation time or comparison of cost. -/
theorem arXiv_2612_06151_claim_2 :
    R371b7e0fb54c0951.value.bodies = [SolarSystemRockyBody.earth, SolarSystemRockyBody.mars, SolarSystemRockyBody.moon] ∧
    R371b7e0fb54c0951.value.thermalProfile = FO2BenchmarkThermalProfile.digitizedFromReference ∧
    R371b7e0fb54c0951.value.agreement = ProfileAgreementWording.essentiallyExact ∧
    R500012257f316932.value.bodies = [SolarSystemRockyBody.earth, SolarSystemRockyBody.mars, SolarSystemRockyBody.moon] ∧
    R500012257f316932.value.thermalProfile = FO2BenchmarkThermalProfile.digitizedFromReference ∧
    R500012257f316932.value.agreement = ProfileAgreementWording.identical := by
  decide +kernel

/-- Claim 3: The oxygen fugacities of sub-Neptunian mantle surfaces are predicted to exhibit considerable scatter primarily due to temperature variations.

    Stated over the model: surface temperature is among the named sources of
    scatter in the mantle-surface oxygen fugacity, the surface oxygen fugacity
    is reported to vary with surface temperature, and the effect of the core
    mass fraction is reported masked by the temperature effect (the only
    comparison the paper makes for "primarily").
    not stated: considerable: the paper does not quantify the size of the scatter or give a criterion for it being considerable. -/
theorem arXiv_2612_06151_claim_3 :
    R1e1036ec7b2f1534.value.deltaIWAt = MantleFO2Location.mantleSurface ∧
    R1e1036ec7b2f1534.value.sources.contains PlanetInteriorModelVariable.surfaceTemperature = true ∧
    Rc5bbb567601aca5a.value.deltaIWAt = MantleFO2Location.mantleSurface ∧
    Rc5bbb567601aca5a.value.trendVariable = PlanetInteriorModelVariable.surfaceTemperature ∧
    R5082399ace370ecf.value.deltaIWAt = MantleFO2Location.mantleSurface ∧
    R5082399ace370ecf.value.masked = PlanetInteriorModelVariable.coreMassFraction ∧
    R5082399ace370ecf.value.maskedBy = PlanetInteriorModelVariable.surfaceTemperature := by
  decide +kernel

/-- Claim 4: Generally, the oxygen fugacity between the core-mantle boundary and the surface of the mantle varies by about 6 orders of magnitude for sub-Neptunes, which has major consequences for predicting the outgassing chemistry correctly.

    Stated as: the reported change from core-mantle boundary to mantle surface
    is about 6 orders of magnitude, and using the core-mantle-boundary value
    instead of the mantle-surface value under-estimates the outgassed
    water-to-hydrogen and carbon dioxide to carbon monoxide fugacity ratios by
    a positive number of orders of magnitude.
    not stated: major: the paper gives no threshold for a consequence to count as major. -/
theorem arXiv_2612_06151_claim_4 :
    R3d1efb8096069f82.value.fromLocation = MantleFO2Location.coreMantleBoundary ∧
    R3d1efb8096069f82.value.toLocation = MantleFO2Location.mantleSurface ∧
    R3d1efb8096069f82.value.orders = (6 : Rat) ∧
    R3d1efb8096069f82.value.approximate = true ∧
    R39c938ddb9947818.value.ratio = OutgassedFugacityRatio.waterToHydrogen ∧
    R39c938ddb9947818.value.assumedFugacityAt = MantleFO2Location.coreMantleBoundary ∧
    R39c938ddb9947818.value.underEstimated = true ∧
    (0 : Rat) < R39c938ddb9947818.value.lowOrders ∧
    Ra34eb5a81adc8060.value.ratio = OutgassedFugacityRatio.carbonDioxideToCarbonMonoxide ∧
    Ra34eb5a81adc8060.value.assumedFugacityAt = MantleFO2Location.coreMantleBoundary ∧
    Ra34eb5a81adc8060.value.underEstimated = true ∧
    (0 : Rat) < Ra34eb5a81adc8060.value.lowOrders := by
  decide +kernel

end Organum
