import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_01624_intake : Intake :=
  { source := "sha256:382274624db8188b4e6dd3e3a4f0088477edbfd17bc07a7926f4db6b71cf8354", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+566329cb4e42", submitter := "organum-reader" }

/-- A number printed together with a symmetric plus-minus term, both in the unit named by
    the record that uses it. It holds exactly the two printed numbers. What the plus-minus
    term means statistically (a one-sigma error, a scatter across nights, ...) is not part of
    this word; the record using it says so where the paper does. -/
structure PrintedPlusMinus where
  /-- the central value as printed -/
  central : Rat
  /-- the plus-minus term as printed -/
  plusMinus : Rat
  deriving Repr, DecidableEq

/-- A printed `x ± s` lies within one plus-minus term of zero: `-s ≤ x ≤ s`. This is the
    agreement-within-one-sigma test the paper itself applies when it compares two of its
    measurements (the IRSF and SYSU J magnitudes of the same night). -/
def PrintedPlusMinus.withinOneOfZero (x : PrintedPlusMinus) : Prop :=
  -x.plusMinus ≤ x.central ∧ x.central ≤ x.plusMinus

/-- The interval `a ± s` lies wholly below the interval `b ± t`: `a + s < b - t`, so the two
    printed values do not agree within their plus-minus terms. -/
def PrintedPlusMinus.whollyBelow (a b : PrintedPlusMinus) : Prop :=
  a.central + a.plusMinus < b.central - b.plusMinus

/-- Which side of perihelion a comet observation or a fit to comet data belongs to. -/
inductive PerihelionSide where
  /-- before perihelion passage -/
  | before
  /-- after perihelion passage -/
  | after
  deriving Repr, DecidableEq

/-- The name of the third known interstellar object, the comet studied here. -/
def thirdInterstellarComet : String := "3I/ATLAS (C/2025 N1)"

/-- An apparent magnitude of a comet measured in a circular aperture of fixed projected
    radius at the comet, together with the side of perihelion, the time from perihelion and
    the heliocentric distance printed with it. Differs from a bare magnitude in carrying this
    observing geometry and the aperture. -/
structure CometApertureMagnitude where
  /-- the comet observed -/
  comet : String
  /-- photometric band -/
  band : String
  /-- apparent magnitude in mag with its stated uncertainty -/
  magnitude : PrintedPlusMinus
  /-- side of perihelion -/
  side : PerihelionSide
  /-- time from perihelion in days, as rounded in the text -/
  daysFromPerihelion : Int
  /-- heliocentric distance in au -/
  heliocentricDistanceAu : Rat
  /-- projected aperture radius at the comet in km -/
  apertureRadiusKm : Rat
  /-- how the magnitude was obtained -/
  method : String
  deriving Repr

/-- A power-law index fitted to a comet's data on one side of perihelion, with the fit's
    normalization when one is printed. Differs from a single measurement in being the output
    of a fit over many epochs; the fitted law, the data and the method are given in words. -/
structure CometPowerLawIndexFit where
  /-- the comet -/
  comet : String
  /-- the fitted law, in words -/
  fittedLaw : String
  /-- side of perihelion the fit covers -/
  side : PerihelionSide
  /-- the fitted index with its stated uncertainty -/
  index : PrintedPlusMinus
  /-- what the normalization is, in words -/
  normalizationName : String
  /-- the fitted normalization, if printed -/
  normalization : Option PrintedPlusMinus
  /-- the data the fit used -/
  dataUsed : String
  /-- the fitting method, if stated -/
  method : Option String
  /-- where the value comes from -/
  source : String
  deriving Repr

/-- The power-law index of a comet's coma radial profile obtained from Afρ measured in a
    series of apertures, with the heliocentric range of the nights used. Differs from a
    surface-brightness fit in annuli: it uses the slope of Afρ with aperture radius. -/
structure MultiApertureProfileIndex where
  /-- the comet -/
  comet : String
  /-- side of perihelion -/
  side : PerihelionSide
  /-- the profile index gamma with its printed plus-minus term -/
  gamma : PrintedPlusMinus
  /-- what the plus-minus term means, as far as the paper says -/
  plusMinusMeaning : String
  /-- lower end of the printed range of gamma -/
  printedRangeLow : Rat
  /-- upper end of the printed range of gamma -/
  printedRangeHigh : Rat
  /-- lowest heliocentric distance covered, au -/
  heliocentricLowAu : Rat
  /-- highest heliocentric distance covered, au -/
  heliocentricHighAu : Rat
  /-- how gamma was obtained -/
  method : String
  deriving Repr

/-- Reference values of the brightness index n and the Afρ index k that a stated idealized
    activity scenario implies. Differs from a fit: it is a derived model value, not a
    measurement. -/
structure ReferenceActivityIndices where
  /-- the scenario, in words -/
  scenario : String
  /-- the brightness index n the scenario implies -/
  brightnessIndexN : Rat
  /-- the Afρ index k the scenario implies -/
  afrhoIndexK : Rat
  /-- how the values were obtained -/
  basis : String
  deriving Repr

/-- A range of an effective index printed as the result of applying a stated scaling
    assumption to measured indices. -/
structure EffectiveIndexRange where
  /-- what the effective index is -/
  quantity : String
  /-- lower end -/
  low : Rat
  /-- upper end -/
  high : Rat
  /-- the assumption applied -/
  assumption : String
  /-- the values it was applied to, as the paper says -/
  appliedTo : String
  deriving Repr

/-- A printed difference between the values of one index on the two sides of perihelion. -/
structure IndexDifferenceAcrossPerihelion where
  /-- which index -/
  indexName : String
  /-- the printed difference with its plus-minus term -/
  difference : PrintedPlusMinus
  /-- sign convention, as far as stated -/
  convention : String
  deriving Repr

/-- The effective dust-production index implied by an Afρ index `k` when the dust ejection
    speed scales as the inverse square root of heliocentric distance and the mean grain
    cross-section is constant: the paper's relation k_eff = k + 0.5. -/
def effectiveDustProductionIndex (k : Rat) : Rat := k + (0.5 : Rat)

/-- shared wording for the photometry method of the J-band light-curve magnitudes. -/
private def lightCurveMethod : String :=
  "aperture photometry at the ephemeris-predicted position on comet-aligned median stacks, zero points from sidereal-aligned stacks; uncertainty adds flux and zero-point errors in quadrature"

/-- The first pre-perihelion J-band magnitude of the comet quoted in the text. -/
def Rafc4a8bdfa30b97c : Record CometApertureMagnitude :=
  { value := { comet := thirdInterstellarComet, band := "J",
               magnitude := { central := 16.69, plusMinus := 0.09 },
               side := .before, daysFromPerihelion := -118,
               heliocentricDistanceAu := 4.43, apertureRadiusKm := 5000,
               method := lightCurveMethod },
    intake := arXiv_2612_01624_intake }

/-- The last pre-perihelion J-band magnitude of the comet quoted in the text. -/
def Rbe1a18c085b0eeb2 : Record CometApertureMagnitude :=
  { value := { comet := thirdInterstellarComet, band := "J",
               magnitude := { central := 14.52, plusMinus := 0.02 },
               side := .before, daysFromPerihelion := -52,
               heliocentricDistanceAu := 2.32, apertureRadiusKm := 5000,
               method := lightCurveMethod },
    intake := arXiv_2612_01624_intake }

/-- The J-band magnitude at the first post-perihelion detection quoted in the text. -/
def Re014bdc07e035ff9 : Record CometApertureMagnitude :=
  { value := { comet := thirdInterstellarComet, band := "J",
               magnitude := { central := 14.07, plusMinus := 0.09 },
               side := .after, daysFromPerihelion := 73,
               heliocentricDistanceAu := 2.97, apertureRadiusKm := 5000,
               method := lightCurveMethod },
    intake := arXiv_2612_01624_intake }

/-- The last post-perihelion J-band magnitude quoted in the text. -/
def Re314ee436c034a65 : Record CometApertureMagnitude :=
  { value := { comet := thirdInterstellarComet, band := "J",
               magnitude := { central := 18.03, plusMinus := 0.19 },
               side := .after, daysFromPerihelion := 131,
               heliocentricDistanceAu := 4.87, apertureRadiusKm := 5000,
               method := lightCurveMethod },
    intake := arXiv_2612_01624_intake }

/-- shared wording for the brightness-index fit. -/
private def brightnessFitMethod : String :=
  "joint Bayesian MCMC fit of the phase- and distance-corrected J magnitude, linear in log heliocentric distance, separate index and normalization per branch, one linear phase coefficient shared by both branches, geocentric dilution fixed to inverse square, flat priors, covariance with one cluster per observing night"

/-- The pre-perihelion J-band heliocentric brightness index of the joint fit. -/
def Rf648fb2fff356afd : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "corrected J brightness proportional to r_H^(-n)",
               side := .before, index := { central := 3.35, plusMinus := 0.25 },
               normalizationName := "M_J, magnitude at unit heliocentric and geocentric distance and zero phase (mag)",
               normalization := some { central := 8.51, plusMinus := 0.47 },
               dataUsed := "pre-perihelion J-band light-curve points (SYSU and IRSF), fixed projected aperture",
               method := some brightnessFitMethod, source := "this paper" },
    intake := arXiv_2612_01624_intake }

/-- The post-perihelion J-band heliocentric brightness index of the joint fit. -/
def R9fcb25f034153d3d : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "corrected J brightness proportional to r_H^(-n)",
               side := .after, index := { central := 3.46, plusMinus := 0.20 },
               normalizationName := "M_J, magnitude at unit heliocentric and geocentric distance and zero phase (mag)",
               normalization := some { central := 8.35, plusMinus := 0.26 },
               dataUsed := "post-perihelion J-band light-curve points (SYSU, one point per pointing), fixed projected aperture",
               method := some brightnessFitMethod, source := "this paper" },
    intake := arXiv_2612_01624_intake }

/-- The pre-perihelion index of the phase-corrected Afρ proxy. -/
def R443ea7bed591afef : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "phase-corrected J-band Afrho proportional to r_H^(-k)",
               side := .before, index := { central := 1.40, plusMinus := 0.27 },
               normalizationName := "C, constant of the log-log fit (log of Afrho in cm)",
               normalization := some { central := 3.70, plusMinus := 0.19 },
               dataUsed := "pre-perihelion J-band Afrho in a fixed projected aperture, phase-corrected with the joint-fit phase coefficient",
               method := some "weighted least-squares fit of log Afrho against log heliocentric distance",
               source := "this paper" },
    intake := arXiv_2612_01624_intake }

/-- The post-perihelion index of the phase-corrected Afρ proxy. -/
def R452a1e08ed8cf613 : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "phase-corrected J-band Afrho proportional to r_H^(-k)",
               side := .after, index := { central := 1.46, plusMinus := 0.19 },
               normalizationName := "C, constant of the log-log fit (log of Afrho in cm)",
               normalization := some { central := 3.75, plusMinus := 0.10 },
               dataUsed := "post-perihelion J-band Afrho in a fixed projected aperture, phase-corrected with the joint-fit phase coefficient",
               method := some "weighted least-squares fit of log Afrho against log heliocentric distance",
               source := "this paper" },
    intake := arXiv_2612_01624_intake }

/-- The post-perihelion multi-aperture coma profile index of the comet. -/
def Rc18f1a6a48781811 : Record MultiApertureProfileIndex :=
  { value := { comet := thirdInterstellarComet, side := .after,
               gamma := { central := 1.17, plusMinus := 0.13 },
               plusMinusMeaning := "not stated next to the value; the multi-aperture figure calls 0.13 a night-to-night scatter",
               printedRangeLow := 0.97, printedRangeHigh := 1.48,
               heliocentricLowAu := 2.97, heliocentricHighAu := 4.87,
               method := "weighted least-squares fit of log Afrho against log aperture radius (slope one minus gamma) over a series of fixed projected apertures, per post-perihelion night" },
    intake := arXiv_2612_01624_intake }

/-- The reference brightness and Afρ indices of the idealized insolation-driven,
    gas-coupled dust-production scenario. -/
def Re7c2cbd864bbef22 : Record ReferenceActivityIndices :=
  { value := { scenario := "simple, insolation-driven and gas-coupled dust production: volatile production following absorbed solar flux, dust production proportional to gas production, constant grain cross-section and ejection speed",
               brightnessIndexN := 4, afrhoIndexK := 2,
               basis := "derived by the paper from the quasi-steady Afrho relation; not a measurement" },
    intake := arXiv_2612_01624_intake }

/-- The printed range of the effective dust-production index under the ejection-speed
    scaling assumption. -/
def Rdd5210dbcf591e4f : Record EffectiveIndexRange :=
  { value := { quantity := "effective dust-production index k_eff",
               low := 1.90, high := 1.96,
               assumption := "dust ejection speed scaling as the inverse square root of heliocentric distance, constant mean grain cross-section, k_eff equal to k plus one half",
               appliedTo := "the measured Afrho indices; the text says it applied the relation to its post-perihelion values" },
    intake := arXiv_2612_01624_intake }

/-- The printed difference between the post- and pre-perihelion brightness indices. -/
def R26ee4d49e92a0e42 : Record IndexDifferenceAcrossPerihelion :=
  { value := { indexName := "heliocentric J-band brightness index n of the joint fit",
               difference := { central := 0.11, plusMinus := 0.38 },
               convention := "printed with a plus sign; the order of subtraction is not named" },
    intake := arXiv_2612_01624_intake }

/-- The pre-perihelion water-production index of the comet, cited from Tan2026. -/
def R6c4627ae3d0b10c7 : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "water production rate as a power law in heliocentric distance with index m",
               side := .before, index := { central := 5.9, plusMinus := 0.8 },
               normalizationName := "none printed", normalization := none,
               dataUsed := "not stated in this paper",
               method := none, source := "Tan2026, cited by this paper" },
    intake := arXiv_2612_01624_intake }

/-- The post-perihelion water-production index of the comet, cited from Tan2026. -/
def R0385d0ede9e00761 : Record CometPowerLawIndexFit :=
  { value := { comet := thirdInterstellarComet,
               fittedLaw := "water production rate as a power law in heliocentric distance with index m",
               side := .after, index := { central := 3.3, plusMinus := 0.3 },
               normalizationName := "none printed", normalization := none,
               dataUsed := "not stated in this paper",
               method := none, source := "Tan2026, cited by this paper" },
    intake := arXiv_2612_01624_intake }

/-- Claim 1: Before perihelion, the comet brightened from $J=16.69\pm0.09$ mag at 4.43 au to $14.52\pm0.02$ mag at 2.32 au.
    Brightening is read as a smaller magnitude at the later epoch. -/
theorem arXiv_2612_01624_claim_1 :
    Rafc4a8bdfa30b97c.value.side = .before ∧ Rbe1a18c085b0eeb2.value.side = .before ∧
    Rafc4a8bdfa30b97c.value.magnitude.central = 16.69 ∧
    Rafc4a8bdfa30b97c.value.magnitude.plusMinus = 0.09 ∧
    Rafc4a8bdfa30b97c.value.heliocentricDistanceAu = 4.43 ∧
    Rbe1a18c085b0eeb2.value.magnitude.central = 14.52 ∧
    Rbe1a18c085b0eeb2.value.magnitude.plusMinus = 0.02 ∧
    Rbe1a18c085b0eeb2.value.heliocentricDistanceAu = 2.32 ∧
    Rafc4a8bdfa30b97c.value.daysFromPerihelion < Rbe1a18c085b0eeb2.value.daysFromPerihelion ∧
    Rbe1a18c085b0eeb2.value.magnitude.central < Rafc4a8bdfa30b97c.value.magnitude.central := by
  decide +kernel

/-- Claim 2: After perihelion, it faded from $14.07\pm0.09$ mag at 2.97 au to $18.03\pm0.19$ mag at 4.87 au.
    Fading is read as a larger magnitude at the later epoch. -/
theorem arXiv_2612_01624_claim_2 :
    Re014bdc07e035ff9.value.side = .after ∧ Re314ee436c034a65.value.side = .after ∧
    Re014bdc07e035ff9.value.magnitude.central = 14.07 ∧
    Re014bdc07e035ff9.value.magnitude.plusMinus = 0.09 ∧
    Re014bdc07e035ff9.value.heliocentricDistanceAu = 2.97 ∧
    Re314ee436c034a65.value.magnitude.central = 18.03 ∧
    Re314ee436c034a65.value.magnitude.plusMinus = 0.19 ∧
    Re314ee436c034a65.value.heliocentricDistanceAu = 4.87 ∧
    Re014bdc07e035ff9.value.daysFromPerihelion < Re314ee436c034a65.value.daysFromPerihelion ∧
    Re014bdc07e035ff9.value.magnitude.central < Re314ee436c034a65.value.magnitude.central := by
  decide +kernel

/-- Claim 3: The pre- and post-perihelion brightness indices are $n=3.35\pm0.25$ and $3.46\pm0.20$, respectively. -/
theorem arXiv_2612_01624_claim_3 :
    Rf648fb2fff356afd.value.side = .before ∧
    Rf648fb2fff356afd.value.index.central = 3.35 ∧
    Rf648fb2fff356afd.value.index.plusMinus = 0.25 ∧
    R9fcb25f034153d3d.value.side = .after ∧
    R9fcb25f034153d3d.value.index.central = 3.46 ∧
    R9fcb25f034153d3d.value.index.plusMinus = 0.20 := by
  decide +kernel

/-- Claim 4: The corresponding indices for $Afρ\propto r_H^{-k}$ are $k=1.40\pm0.27$ and $1.46\pm0.19$. -/
theorem arXiv_2612_01624_claim_4 :
    R443ea7bed591afef.value.side = .before ∧
    R443ea7bed591afef.value.index.central = 1.40 ∧
    R443ea7bed591afef.value.index.plusMinus = 0.27 ∧
    R452a1e08ed8cf613.value.side = .after ∧
    R452a1e08ed8cf613.value.index.central = 1.46 ∧
    R452a1e08ed8cf613.value.index.plusMinus = 0.19 := by
  decide +kernel

/-- Claim 5: The multi-aperture profile index is $γ=1.17\pm0.13$ over 2.97-4.87 au after perihelion, consistent with a nearly steady coma.
    not stated: nearly steady: the paper gives no threshold on the departure of gamma from the steady-state value for a coma to count as nearly steady; it only calls the excess approximately steady. -/
theorem arXiv_2612_01624_claim_5 :
    Rc18f1a6a48781811.value.side = .after ∧
    Rc18f1a6a48781811.value.gamma.central = 1.17 ∧
    Rc18f1a6a48781811.value.gamma.plusMinus = 0.13 ∧
    Rc18f1a6a48781811.value.heliocentricLowAu = 2.97 ∧
    Rc18f1a6a48781811.value.heliocentricHighAu = 4.87 := by
  decide +kernel

/-- Claim 6: The measured $n$ and $k$ are below the simple insolation-driven values of 4 and 2, respectively.
    Read on the central values of both branches. -/
theorem arXiv_2612_01624_claim_6 :
    Rf648fb2fff356afd.value.index.central < Re7c2cbd864bbef22.value.brightnessIndexN ∧
    R9fcb25f034153d3d.value.index.central < Re7c2cbd864bbef22.value.brightnessIndexN ∧
    R443ea7bed591afef.value.index.central < Re7c2cbd864bbef22.value.afrhoIndexK ∧
    R452a1e08ed8cf613.value.index.central < Re7c2cbd864bbef22.value.afrhoIndexK := by
  decide +kernel

/-- Claim 7: A dust ejection speed scaling as $v\propto r_H^{-1/2}$ can account for much of the difference, yielding an effective index of 1.90-1.96.
    The printed range is exactly the relation k_eff = k + 0.5 applied to the measured pre- and post-perihelion k.
    not stated: much: the paper gives no test of what fraction of the difference from k = 2 counts as much. -/
theorem arXiv_2612_01624_claim_7 :
    Rdd5210dbcf591e4f.value.low = 1.90 ∧ Rdd5210dbcf591e4f.value.high = 1.96 ∧
    effectiveDustProductionIndex R443ea7bed591afef.value.index.central = Rdd5210dbcf591e4f.value.low ∧
    effectiveDustProductionIndex R452a1e08ed8cf613.value.index.central = Rdd5210dbcf591e4f.value.high := by
  decide +kernel

/-- Claim 8: The $J$-band brightness shows no significant asymmetry across perihelion
    Tested as the paper does: the printed pre-to-post difference of the brightness index is consistent with zero, here within one plus-minus term (the paper's agreement-within-one-sigma test). -/
theorem arXiv_2612_01624_claim_8 :
    PrintedPlusMinus.withinOneOfZero R26ee4d49e92a0e42.value.difference := by
  unfold PrintedPlusMinus.withinOneOfZero
  decide +kernel

/-- Claim 9: the scattering cross-section within the aperture does not track the instantaneous gas production.
    The paper's test: if dust tracked gas, the Afrho index k would follow the water-production index m. Here, on each side of perihelion, k with its uncertainty lies wholly below m with its uncertainty.
    not stated: instantaneous: the paper gives no test separating instantaneous from delayed coupling; its residence-time argument is qualitative. -/
theorem arXiv_2612_01624_claim_9 :
    PrintedPlusMinus.whollyBelow R443ea7bed591afef.value.index R6c4627ae3d0b10c7.value.index ∧
    PrintedPlusMinus.whollyBelow R452a1e08ed8cf613.value.index R0385d0ede9e00761.value.index := by
  unfold PrintedPlusMinus.whollyBelow
  decide +kernel

end Organum
