import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_17651_intake : Intake :=
  { source := "sha256:81f51be4e944c753dcf87aad1eb6d1b0c0f9f1b867d43a9ae3f64c3eaa592940", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A published solar model used as the reference for the predicted solar-neutrino
    production profile and solar electron-density profile of an analysis. The cases
    are the B16 Standard Solar Model with high-metallicity (GS98) or low-metallicity
    (AGSS09) composition, and the K2 solar model, which includes the protosolar
    accretion phase and a twelve percent opacity increase, with variable or constant
    metallicity during accretion. -/
inductive ReferenceSolarModel where
  /-- B16 Standard Solar Model, high-metallicity GS98 composition. -/
  | b16gs98
  /-- B16 Standard Solar Model, low-metallicity AGSS09 composition. -/
  | b16agss09
  /-- K2 model with protosolar accretion and opacity increase, variable metallicity during accretion. -/
  | k2a09mzvar12
  /-- K2 model with protosolar accretion and opacity increase, constant metallicity during accretion. -/
  | k2a09const12
  deriving DecidableEq, Repr

/-- Which data set a solar-neutrino fit uses: Super-Kamiokande recoil-electron spectrum
    data alone, or a simultaneous fit of it with the SNO polynomial coefficients. -/
inductive SolarNeutrinoDataFit where
  /-- Super-Kamiokande data only. -/
  | skOnly
  /-- Super-Kamiokande data combined with the SNO polynomial-coefficient fit. -/
  | skPlusSnoPolynomial
  deriving DecidableEq, Repr

/-- An outer (upper) bound on the radius of the solar core, the core being the region
    holding the stated fraction of all neutrino production, given as a fraction of the
    solar radius, at a stated confidence level, for a reference solar model and a fit. -/
structure CoreRadiusOuterBound where
  /-- the reference solar model the bound is based on. -/
  model : ReferenceSolarModel
  /-- the data set fitted. -/
  fit : SolarNeutrinoDataFit
  /-- confidence level of the bound, in percent. -/
  confidenceLevelPercent : Nat
  /-- the electron-density scaling factor B assumed, if the passage states it. -/
  densityScaling : Option Int
  /-- the outer bound on core radius, in units of the solar radius. -/
  boundOverSolarRadius : Rat
  /-- the data the bound comes from. -/
  data : String
  /-- how the bound was obtained. -/
  method : String

/-- The place in the Sun a temperature refers to. -/
inductive SolarTemperatureSite where
  /-- the solar center. -/
  | center
  /-- the neutrino production zone, at the peak of the boron-eight neutrino production profile. -/
  | neutrinoProductionZone
  deriving DecidableEq, Repr

/-- The solar core size assumed for an estimate: stated only as the nominal core of the
    reference model, or the core radius scaled by a factor alpha (R0' = alpha R0). -/
inductive CoreSizeHypothesis where
  /-- stated as the nominal solar core size, with no factor given. -/
  | nominal
  /-- core radius scaled by the factor alpha. -/
  | scaled (alpha : Rat)
  deriving DecidableEq

/-- whether a core-size hypothesis is the nominal (unscaled) core of its reference model. -/
def CoreSizeHypothesis.isNominal : CoreSizeHypothesis → Bool
  | .nominal => true
  | .scaled a => decide (a = 1)

/-- An uncertainty given as separate upward and downward parts (equal for a ± error). -/
structure AsymmetricUncertainty where
  /-- upward part. -/
  plus : Rat
  /-- downward part. -/
  minus : Rat

/-- A temperature inside the Sun inferred from a solar-neutrino fit, in units of a
    million kelvin, for a reference model, data set, site and core-size hypothesis. -/
structure SolarTemperatureEstimate where
  /-- the reference solar model. -/
  model : ReferenceSolarModel
  /-- the data set fitted. -/
  fit : SolarNeutrinoDataFit
  /-- where in the Sun the temperature refers to. -/
  site : SolarTemperatureSite
  /-- the solar core size assumed. -/
  coreSize : CoreSizeHypothesis
  /-- the electron-density scaling factor B assumed, if the passage states it. -/
  densityScaling : Option Int
  /-- the power-law index n of T against the boron-eight flux, if the passage states it. -/
  powerLawIndex : Option Nat
  /-- the central value, in units of a million kelvin. -/
  megakelvin : Rat
  /-- its uncertainty, in units of a million kelvin. -/
  uncertainty : AsymmetricUncertainty
  /-- how it was obtained. -/
  method : String

/-- outer bound on solar core radius, SK-only fit, high-metallicity B16 model. -/
def Rf694386aaea5c128 : Record CoreRadiusOuterBound :=
  { value := { model := .b16gs98, fit := .skOnly, confidenceLevelPercent := 90,
               densityScaling := none, boundOverSolarRadius := (0.499 : Rat),
               data := "Super-Kamiokande phases I to IV recoil electron energy spectrum",
               method := "delta chi-square in core radius, core scaled from the reference boron-eight production profile" },
    intake := arXiv_2611_17651_intake }

/-- outer bound on solar core radius, SK-only fit, K2 model with variable metallicity. -/
def R00a2ec2abf736098 : Record CoreRadiusOuterBound :=
  { value := { model := .k2a09mzvar12, fit := .skOnly, confidenceLevelPercent := 90,
               densityScaling := none, boundOverSolarRadius := (0.381 : Rat),
               data := "Super-Kamiokande phases I to IV recoil electron energy spectrum",
               method := "delta chi-square in core radius, core scaled from the reference boron-eight production profile" },
    intake := arXiv_2611_17651_intake }

/-- outer bound on solar core radius, SK+SNO fit, high-metallicity B16 model. -/
def R3f4412dd5e629c2b : Record CoreRadiusOuterBound :=
  { value := { model := .b16gs98, fit := .skPlusSnoPolynomial, confidenceLevelPercent := 90,
               densityScaling := none, boundOverSolarRadius := (0.268 : Rat),
               data := "Super-Kamiokande phases I to IV spectrum with SNO polynomial coefficients",
               method := "simultaneous minimisation of SK spectral and SNO polynomial chi-square" },
    intake := arXiv_2611_17651_intake }

/-- outer bound on solar core radius, SK+SNO fit, K2 model with variable metallicity. -/
def R89e4c117d064e04f : Record CoreRadiusOuterBound :=
  { value := { model := .k2a09mzvar12, fit := .skPlusSnoPolynomial, confidenceLevelPercent := 90,
               densityScaling := none, boundOverSolarRadius := (0.215 : Rat),
               data := "Super-Kamiokande phases I to IV spectrum with SNO polynomial coefficients",
               method := "simultaneous minimisation of SK spectral and SNO polynomial chi-square" },
    intake := arXiv_2611_17651_intake }

/-- central temperature, high-metallicity B16, SK-only, nominal core: reading of the results text. -/
def R1b375776dedd5059 : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skOnly, site := .center, coreSize := .nominal,
               densityScaling := none, powerLawIndex := none,
               megakelvin := (15.599 : Rat),
               uncertainty := { plus := (0.0016 : Rat), minus := (0.0016 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- neutrino-production-zone temperature, high-metallicity B16, SK-only, nominal core: reading of the results text. -/
def Rce377eb5b18f9329 : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skOnly, site := .neutrinoProductionZone, coreSize := .nominal,
               densityScaling := none, powerLawIndex := none,
               megakelvin := (14.492 : Rat),
               uncertainty := { plus := (0.0017 : Rat), minus := (0.0017 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- central temperature, high-metallicity B16, SK data only, alpha one: reading of the temperature table. -/
def R844e37a9e95df3b7 : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skOnly, site := .center, coreSize := .scaled (1.00 : Rat),
               densityScaling := none, powerLawIndex := none,
               megakelvin := (15.599 : Rat),
               uncertainty := { plus := (0.0015 : Rat), minus := (0.0016 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- neutrino-production-zone temperature, high-metallicity B16, SK data only, alpha one: reading of the temperature table. -/
def R04a8c048edba2b78 : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skOnly, site := .neutrinoProductionZone, coreSize := .scaled (1.00 : Rat),
               densityScaling := none, powerLawIndex := none,
               megakelvin := (14.942 : Rat),
               uncertainty := { plus := (0.0017 : Rat), minus := (0.0017 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- central temperature, high-metallicity B16, SK+SNO, alpha one: reading of the temperature table. -/
def R0b9e178b9d647a19 : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skPlusSnoPolynomial, site := .center, coreSize := .scaled (1.00 : Rat),
               densityScaling := none, powerLawIndex := none,
               megakelvin := (15.599 : Rat),
               uncertainty := { plus := (0.0012 : Rat), minus := (0.0008 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- neutrino-production-zone temperature, high-metallicity B16, SK+SNO, alpha one: reading of the temperature table. -/
def Rc005504a1947301c : Record SolarTemperatureEstimate :=
  { value := { model := .b16gs98, fit := .skPlusSnoPolynomial, site := .neutrinoProductionZone, coreSize := .scaled (1.00 : Rat),
               densityScaling := none, powerLawIndex := none,
               megakelvin := (14.942 : Rat),
               uncertainty := { plus := (0.0011 : Rat), minus := (0.0007 : Rat) },
               method := "power law of temperature in the fitted total boron-eight flux, from B16 solar parameter tables" },
    intake := arXiv_2611_17651_intake }

/-- every recorded reading of the B16 temperatures under the nominal core size. -/
def arXiv_2611_17651_temperatureReadings : List SolarTemperatureEstimate :=
  [R1b375776dedd5059.value, Rce377eb5b18f9329.value, R844e37a9e95df3b7.value,
   R04a8c048edba2b78.value, R0b9e178b9d647a19.value, Rc005504a1947301c.value]

/-- whether some estimate in the list, for the given model and site under the nominal
    core size, reports the given central value with the given symmetric uncertainty
    (both in units of a million kelvin). -/
def reportsNominalCoreTemperature (rs : List SolarTemperatureEstimate)
    (m : ReferenceSolarModel) (s : SolarTemperatureSite) (v u : Rat) : Bool :=
  rs.any fun r =>
    decide (r.model = m) && decide (r.site = s) && r.coreSize.isNominal &&
    decide (r.megakelvin = v) && decide (r.uncertainty.plus = u) && decide (r.uncertainty.minus = u)

/-- Claim 1: An outer bound is set for the solar core at $90\%$ confidence level as $0.499R_\odot$ for the high metallicity B16+GS98 Standard Solar Model and $0.381R_\odot$ for K2-A09-MZvar-12 which includes protosolar accretion. -/
theorem arXiv_2611_17651_claim_1 :
    Rf694386aaea5c128.value.model = .b16gs98 ∧
    Rf694386aaea5c128.value.fit = .skOnly ∧
    Rf694386aaea5c128.value.confidenceLevelPercent = 90 ∧
    Rf694386aaea5c128.value.boundOverSolarRadius = (0.499 : Rat) ∧
    R00a2ec2abf736098.value.model = .k2a09mzvar12 ∧
    R00a2ec2abf736098.value.fit = .skOnly ∧
    R00a2ec2abf736098.value.confidenceLevelPercent = 90 ∧
    R00a2ec2abf736098.value.boundOverSolarRadius = (0.381 : Rat) := by
  decide +kernel

/-- Claim 2: A combined fit with the SNO polynomial coefficients improves the limit to $0.268R_\odot$ for B16+GS98 and $0.215R_\odot$ for K2-A09-MZvar-12.
    "improves" is read as: the combined-fit outer bound is smaller than the SK-only
    outer bound for the same model at the same confidence level. -/
theorem arXiv_2611_17651_claim_2 :
    R3f4412dd5e629c2b.value.model = .b16gs98 ∧
    R3f4412dd5e629c2b.value.fit = .skPlusSnoPolynomial ∧
    R3f4412dd5e629c2b.value.confidenceLevelPercent = 90 ∧
    R3f4412dd5e629c2b.value.boundOverSolarRadius = (0.268 : Rat) ∧
    Rf694386aaea5c128.value.model = .b16gs98 ∧
    Rf694386aaea5c128.value.confidenceLevelPercent = 90 ∧
    R3f4412dd5e629c2b.value.boundOverSolarRadius < Rf694386aaea5c128.value.boundOverSolarRadius ∧
    R89e4c117d064e04f.value.model = .k2a09mzvar12 ∧
    R89e4c117d064e04f.value.fit = .skPlusSnoPolynomial ∧
    R89e4c117d064e04f.value.confidenceLevelPercent = 90 ∧
    R89e4c117d064e04f.value.boundOverSolarRadius = (0.215 : Rat) ∧
    R00a2ec2abf736098.value.model = .k2a09mzvar12 ∧
    R00a2ec2abf736098.value.confidenceLevelPercent = 90 ∧
    R89e4c117d064e04f.value.boundOverSolarRadius < R00a2ec2abf736098.value.boundOverSolarRadius := by
  decide +kernel

/-- Claim 3: In the high metallicity scenario assuming nominal solar core density and solar core size, temperature at the solar center is reported at $T_\text{C}=(15.599\pm0.0016)\times10^6$ K and $T_{\text{npz}}=(15.492\pm0.0017)\times10^6$ K at the peak radius of the $^8$B production profile.
    Negation proved: the central-temperature part is recorded (results text), but no
    recorded reading of the neutrino-production-zone temperature for the high-metallicity
    model under the nominal core size (results text: 14.492; table, SK-only and SK+SNO:
    14.942) has central value 15.492 with uncertainty 0.0017. The density condition is
    not encoded; the refutation holds whatever density the readings assume. -/
theorem arXiv_2611_17651_claim_3 :
    ¬ (reportsNominalCoreTemperature arXiv_2611_17651_temperatureReadings
          .b16gs98 .center (15.599 : Rat) (0.0016 : Rat) = true ∧
       reportsNominalCoreTemperature arXiv_2611_17651_temperatureReadings
          .b16gs98 .neutrinoProductionZone (15.492 : Rat) (0.0017 : Rat) = true) := by
  decide +kernel

end Organum
