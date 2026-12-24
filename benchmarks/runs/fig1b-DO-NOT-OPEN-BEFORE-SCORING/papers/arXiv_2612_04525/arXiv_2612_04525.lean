import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_04525_intake : Intake :=
  { source := "sha256:bbffdbc77e714953c392ae17e1137808fc891e0e5baec09824d8dd3ced304304", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- A simulated giant exoplanet taken from the model grid of synthetic reflected-light
    albedo spectra of Cahoy et al. (cloud-coupled radiative-convective plus albedo models).
    No library word names a simulated planet analog; this one names only which analog family. -/
inductive CahoyGiantAnalog where
  /-- a Jupiter-like model planet -/
  | jupiterLike
  /-- a Neptune-like model planet -/
  | neptuneLike
  deriving DecidableEq, Repr

/-- The cloud regime of a model giant planet, as the paper describes it.
    No library word covers cloud regimes of model atmospheres. -/
inductive ModelCloudRegime where
  /-- no clouds in the model atmosphere -/
  | cloudFree
  /-- water clouds, without ammonia clouds -/
  | waterCloudsNoAmmonia
  /-- both ammonia and water clouds -/
  | ammoniaAndWaterClouds
  deriving DecidableEq, Repr

/-- Which way an inferred value departs from the true value, as the paper reports it.
    `unreported` when the paper states only a magnitude. -/
inductive RelativeOffsetDirection where
  /-- the inferred value is larger than the true value -/
  | overestimate
  /-- the inferred value is smaller than the true value -/
  | underestimate
  /-- the paper does not say which way -/
  | unreported
  deriving DecidableEq, Repr

/-- A magnitude in percent as the paper reports it: either a stated percentage or only an
    upper bound ("less than p percent"). Differs from a plain number in keeping that only a
    bound was stated. -/
inductive ReportedPercentMagnitude where
  /-- the paper states this percentage -/
  | exactly (pct : Rat)
  /-- the paper states only that the magnitude is less than this percentage -/
  | lessThan (pct : Rat)
  deriving DecidableEq, Repr

/-- Whether a reported magnitude is certainly at most `x` percent: a stated value `p` is at
    most `x` when `p ≤ x`; a bound "less than p" is certainly at most `x` when `p ≤ x`. -/
def ReportedPercentMagnitude.atMost : ReportedPercentMagnitude → Rat → Bool
  | .exactly p, x => decide (p ≤ x)
  | .lessThan p, x => decide (p ≤ x)

/-- Which summary of the radius posterior the paper compares with the true radius. -/
inductive InferredRadiusStatistic where
  /-- the median of the radius posterior -/
  | posteriorMedian
  /-- "the radius" inferred, the statistic not named -/
  | unspecified
  deriving DecidableEq, Repr

/-- A confidence interval reported as percent above and below the median. -/
structure ConfidenceSpread where
  /-- confidence level, percent -/
  levelPct : Rat
  /-- upper edge, percent above the median -/
  upperPct : Rat
  /-- lower edge, percent below the median -/
  lowerPct : Rat
  deriving DecidableEq, Repr

/-- One outcome of this paper's Monte Carlo radius inference: an "observed" V-band
    planet-to-star flux ratio, phase angle and planet-star separation are drawn from
    Gaussians and combined with draws from the lognormal solar system A_g·Φ prior, for a
    model giant planet of Cahoy et al.; the outcome is how far the inferred radius lies
    from the model's true radius. No library word covers a retrieval outcome. -/
structure GiantRadiusRetrievalOutcome where
  /-- which model planet -/
  analog : CahoyGiantAnalog
  /-- model metallicity, in multiples of solar heavy-element abundance -/
  metallicityTimesSolar : Rat
  /-- model cloud regime -/
  cloudRegime : ModelCloudRegime
  /-- planet-star separation of the model, AU -/
  separationAU : Rat
  /-- observed phase angle, degrees -/
  phaseAngleDeg : Rat
  /-- assumed error on the photometric flux, percent -/
  fluxRatioErrorPct : Rat
  /-- assumed error on the phase angle, percent -/
  phaseAngleErrorPct : Rat
  /-- assumed error on the planet-star separation, percent -/
  separationErrorPct : Rat
  /-- whether the A_g·Φ dataset behind the prior excludes Mercury -/
  priorExcludesMercury : Bool
  /-- which summary of the posterior is compared with the true radius -/
  statistic : InferredRadiusStatistic
  /-- magnitude of the offset from the true radius, percent of the true radius -/
  offsetMagnitudePct : ReportedPercentMagnitude
  /-- direction of the offset -/
  direction : RelativeOffsetDirection
  /-- reported confidence interval around the median, if stated -/
  confidenceInterval : Option ConfidenceSpread
  /-- the paper's "true radius within k sigma" statement, `none` if not stated -/
  trueRadiusWithinSigma : Option Rat
  deriving DecidableEq, Repr

/-- A measured input of the radius inference whose uncertainty is varied. -/
inductive ReflectedLightObservable where
  /-- the planet-to-star flux ratio (photometric flux) -/
  | planetStarFluxRatio
  /-- the phase angle -/
  | phaseAngle
  /-- the planet-star separation (orbital distance) -/
  | planetStarSeparation
  deriving DecidableEq, Repr

/-- What the paper names as the dominant source of uncertainty in an inferred radius. -/
inductive RadiusUncertaintySource where
  /-- the solar system A_g·Φ prior -/
  | agPhiPrior
  /-- the error on a measured input -/
  | measurementError (q : ReflectedLightObservable)
  deriving DecidableEq, Repr

/-- One finding of this paper's Monte Carlo sensitivity test: the error on one input is set
    to a level while the other two inputs are perfectly known, and the paper reports which
    source dominates the uncertainty of the inferred radius. -/
structure RadiusSensitivityFinding where
  /-- which model planet -/
  analog : CahoyGiantAnalog
  /-- planet-star separation of the model, AU -/
  separationAU : Rat
  /-- observed phase angle, degrees -/
  phaseAngleDeg : Rat
  /-- which input's error is varied -/
  variedQuantity : ReflectedLightObservable
  /-- the error level of the varied input, percent -/
  variedErrorPct : Rat
  /-- whether the other two inputs have their errors fixed to zero -/
  othersPerfectlyKnown : Bool
  /-- the source the paper names as dominant in the radius uncertainty -/
  dominantSource : RadiusUncertaintySource
  deriving DecidableEq, Repr

/-- Monte Carlo outcomes for the Jupiters at 0.8 and 5 AU and Neptunes at 5 and 10 AU:
    posterior medians less than 10 percent from the true value, 68 percent intervals
    plus 31 percent and minus 24 percent around the median. -/
def R435b556e1d5dd3c0 : Record (List GiantRadiusRetrievalOutcome) :=
  { value :=
      [ { analog := .jupiterLike, metallicityTimesSolar := 3, cloudRegime := .cloudFree,
          separationAU := 0.8, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .posteriorMedian,
          offsetMagnitudePct := .lessThan 10, direction := .unreported,
          confidenceInterval := some { levelPct := 68, upperPct := 31, lowerPct := 24 },
          trueRadiusWithinSigma := none },
        { analog := .jupiterLike, metallicityTimesSolar := 3, cloudRegime := .ammoniaAndWaterClouds,
          separationAU := 5, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .posteriorMedian,
          offsetMagnitudePct := .lessThan 10, direction := .unreported,
          confidenceInterval := some { levelPct := 68, upperPct := 31, lowerPct := 24 },
          trueRadiusWithinSigma := none },
        { analog := .neptuneLike, metallicityTimesSolar := 30, cloudRegime := .ammoniaAndWaterClouds,
          separationAU := 5, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .posteriorMedian,
          offsetMagnitudePct := .lessThan 10, direction := .unreported,
          confidenceInterval := some { levelPct := 68, upperPct := 31, lowerPct := 24 },
          trueRadiusWithinSigma := none },
        { analog := .neptuneLike, metallicityTimesSolar := 30, cloudRegime := .ammoniaAndWaterClouds,
          separationAU := 10, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .posteriorMedian,
          offsetMagnitudePct := .lessThan 10, direction := .unreported,
          confidenceInterval := some { levelPct := 68, upperPct := 31, lowerPct := 24 },
          trueRadiusWithinSigma := none } ],
    intake := arXiv_2612_04525_intake }

/-- Monte Carlo outcome for the Jupiter at 10 AU with water and ammonia clouds:
    radius underestimated by 17 percent, true radius within 1 sigma. -/
def Rf97aae388e131bc8 : Record GiantRadiusRetrievalOutcome :=
  { value :=
      { analog := .jupiterLike, metallicityTimesSolar := 3, cloudRegime := .ammoniaAndWaterClouds,
        separationAU := 10, phaseAngleDeg := 90,
        fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
        priorExcludesMercury := true, statistic := .unspecified,
        offsetMagnitudePct := .exactly 17, direction := .underestimate,
        confidenceInterval := none, trueRadiusWithinSigma := some 1 },
    intake := arXiv_2612_04525_intake }

/-- Monte Carlo outcomes for the Jupiter and Neptune at 2 AU with water clouds but no
    ammonia clouds: radius overestimated by 38 and 32 percent, true radius within 1.2 sigma. -/
def Re0f449e5e8f8f6ad : Record (List GiantRadiusRetrievalOutcome) :=
  { value :=
      [ { analog := .jupiterLike, metallicityTimesSolar := 3, cloudRegime := .waterCloudsNoAmmonia,
          separationAU := 2, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .unspecified,
          offsetMagnitudePct := .exactly 38, direction := .overestimate,
          confidenceInterval := none, trueRadiusWithinSigma := some 1.2 },
        { analog := .neptuneLike, metallicityTimesSolar := 30, cloudRegime := .waterCloudsNoAmmonia,
          separationAU := 2, phaseAngleDeg := 90,
          fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
          priorExcludesMercury := true, statistic := .unspecified,
          offsetMagnitudePct := .exactly 32, direction := .overestimate,
          confidenceInterval := none, trueRadiusWithinSigma := some 1.2 } ],
    intake := arXiv_2612_04525_intake }

/-- Monte Carlo outcome for the cloud-free Neptune at 0.8 AU: radius underestimated by
    25 percent, within 1.2 sigma of the fiducial value. -/
def R9524519f99030f47 : Record GiantRadiusRetrievalOutcome :=
  { value :=
      { analog := .neptuneLike, metallicityTimesSolar := 30, cloudRegime := .cloudFree,
        separationAU := 0.8, phaseAngleDeg := 90,
        fluxRatioErrorPct := 10, phaseAngleErrorPct := 10, separationErrorPct := 10,
        priorExcludesMercury := true, statistic := .unspecified,
        offsetMagnitudePct := .exactly 25, direction := .underestimate,
        confidenceInterval := none, trueRadiusWithinSigma := some 1.2 },
    intake := arXiv_2612_04525_intake }

/-- Sensitivity test on the Jupiter 5 AU case: at 10 or 20 percent error in the planet-star
    distance, the phase angle, or the photometric flux (each varied alone), the dominant
    source of radius uncertainty is the A_g·Φ prior. -/
def R0e674de72e1f0315 : Record (List RadiusSensitivityFinding) :=
  { value :=
      [ { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .planetStarFluxRatio, variedErrorPct := 10,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior },
        { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .planetStarFluxRatio, variedErrorPct := 20,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior },
        { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .phaseAngle, variedErrorPct := 10,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior },
        { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .phaseAngle, variedErrorPct := 20,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior },
        { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .planetStarSeparation, variedErrorPct := 10,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior },
        { analog := .jupiterLike, separationAU := 5, phaseAngleDeg := 90,
          variedQuantity := .planetStarSeparation, variedErrorPct := 20,
          othersPerfectlyKnown := true, dominantSource := .agPhiPrior } ],
    intake := arXiv_2612_04525_intake }

/-- Claim 1: We find that the inferred radii are typically 10%-40% within the true value.

    Read, as in the paper's discussion, as: every Monte Carlo case infers the radius within
    40 percent of the true value, and some cases within 10 percent. Over the eight recorded
    cases (Jupiters and Neptunes at 0.8, 2, 5 and 10 AU), every reported offset is at most
    40 percent and at least one is at most 10 percent.
    not stated: typically: the paper gives no criterion for what share of cases counts as typical. -/
theorem arXiv_2612_04525_claim_1 :
    ((R435b556e1d5dd3c0.value ++ [Rf97aae388e131bc8.value] ++ Re0f449e5e8f8f6ad.value
        ++ [R9524519f99030f47.value]).all (fun o => o.offsetMagnitudePct.atMost 40)) = true ∧
    ((R435b556e1d5dd3c0.value ++ [Rf97aae388e131bc8.value] ++ Re0f449e5e8f8f6ad.value
        ++ [R9524519f99030f47.value]).any (fun o => o.offsetMagnitudePct.atMost 10)) = true := by
  decide +kernel

/-- Claim 2: Furthermore, these experiments show that confidence intervals on the inferred radius are dominated by the solar system prior even when the flux ratio and orbital distance measurements have large (20%) uncertainty.

    Stated over the recorded sensitivity tests (Jupiter 5 AU case, each input's error
    varied alone): with a 20 percent error on the flux ratio, and with a 20 percent error on
    the planet-star separation, the paper names the A_g·Φ prior as the dominant source of
    radius uncertainty.
    not stated: large: the paper gives the level (20 percent) but no criterion for calling an uncertainty large. -/
theorem arXiv_2612_04525_claim_2 :
    (R0e674de72e1f0315.value.any fun f =>
        decide (f.variedQuantity = .planetStarFluxRatio) && decide (f.variedErrorPct = 20) &&
        decide (f.dominantSource = .agPhiPrior)) = true ∧
    (R0e674de72e1f0315.value.any fun f =>
        decide (f.variedQuantity = .planetStarSeparation) && decide (f.variedErrorPct = 20) &&
        decide (f.dominantSource = .agPhiPrior)) = true := by
  decide +kernel

end Organum
