import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_37822_intake : Intake :=
  { source := "sha256:73289e83e8455b8c77ee74f60f7f1e78127e1d4ba230be34bae80df9f314088c", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8fbe21423f6a", submitter := "organum-reader" }

/-- a region of the phase space of the second fundamental model of resonance
    (SFMR), in the (Δ_MMR, ξ_r) plane, used to split planet pairs near a
    first-order mean-motion resonance. -/
inductive SFMRRegion where
  /-- the resonance-trapped domain: the formally resonant domain extended
      with Δξ_r = 1 down to δ = −2. -/
  | resonanceTrapped
  /-- the upper area: period ratio above exact commensurability, outside the
      resonance-trapped domain. -/
  | upperArea
  /-- the upper and lower areas together: pairs near commensurability outside
      the resonance-trapped domain. -/
  | outsideResonanceTrapped
  deriving DecidableEq, Repr

/-- a scale-free quantity describing a planet pair near a first-order
    mean-motion resonance in the SFMR framework. -/
inductive SFMRQuantity where
  /-- the rescaled resonant eccentricity ξ_r. -/
  | rescaledResonantEccentricity
  /-- Δξ_r = ξ_r − ξ_ell(δ): the distance of ξ_r to the elliptic fixed point
      along the pair's curve of constant δ. -/
  | distanceToResonantEquilibrium
  /-- Δ_{p+1:p} = K_p[((P₂/P₁)·p/(p+1))^{1/3} − 1], the mass-independent
      distance to commensurability. -/
  | distanceToCommensurability
  deriving DecidableEq, Repr

/-- a number as a paper prints it: a plain decimal, or a mantissa times a
    power of ten. -/
inductive PrintedDecimal where
  /-- a plain decimal. -/
  | plain (value : Rat)
  /-- mantissa × 10^exponent. -/
  | timesTenTo (mantissa : Rat) (exponent : Int)
  deriving DecidableEq, Repr

/-- the colour class a paper's summary table prints for a Kolmogorov–Smirnov
    maximum distance. In this paper: green lower than 0.2, orange lower than
    0.4, red larger than 0.4. Recorded as printed. -/
inductive KSColourClass where
  /-- printed green. -/
  | green
  /-- printed orange. -/
  | orange
  /-- printed red. -/
  | red
  deriving DecidableEq, Repr

/-- a reported Kolmogorov–Smirnov comparison of the distribution of one SFMR
    quantity between one simulation run and an observed sample, within one
    region of the SFMR phase space. Differs from `ModelExperimentComparison`,
    which pairs predicted and measured values condition by condition: here two
    unpaired samples of planet pairs are compared as distributions. -/
structure KSRunComparison where
  /-- the simulation run compared. -/
  simulatedRun : String
  /-- how the simulated pairs were selected. -/
  simulatedSelection : String
  /-- the quantity whose distribution is compared. -/
  quantity : SFMRQuantity
  /-- the region of the SFMR phase space the pairs are taken from. -/
  region : SFMRRegion
  /-- the observed sample and how it was selected. -/
  observedSample : String
  /-- the number of observed pairs, as printed. -/
  observedPairs : Nat
  /-- the number of simulated pairs, as printed. -/
  simulatedPairs : Nat
  /-- the maximum distance between the two cumulative distributions. -/
  maxDistance : Rat
  /-- the p-value, as printed. -/
  pValue : PrintedDecimal
  /-- the colour class the table prints for the cell. -/
  colour : KSColourClass
  /-- whether the table flags the distribution as still evolving at the end
      of the simulation. -/
  flaggedStillEvolving : Bool
  /-- how the comparison was computed. -/
  method : String

/-- the shape of a distribution of Δξ_r (distance to the resonant fixed
    point), as a paper describes it in words. -/
inductive ResonantOffsetShape where
  /-- all pairs very close to the fixed points, with Δξ_r ∼ 0. -/
  | allNearZero
  /-- a somewhat uniform distribution over the range [lo, hi]. -/
  | roughlyUniformOver (lo hi : Rat)
  /-- a dearth close to the fixed points at Δξ_r ∼ 0, a peak over [lo, hi]
      and a heavy tail toward larger values. -/
  | dearthNearZeroPeakOver (lo hi : Rat)
  deriving DecidableEq, Repr

/-- whether a described Δξ_r distribution reaches values away from the fixed
    point, i.e. shows excitation away from resonant equilibrium: false exactly
    when all pairs are described as lying at Δξ_r ∼ 0. -/
def ResonantOffsetShape.reachesAwayFromEquilibrium : ResonantOffsetShape → Bool
  | .allNearZero => false
  | .roughlyUniformOver lo hi => decide (¬ (lo = 0 ∧ hi = 0))
  | .dearthNearZeroPeakOver _ _ => true

/-- a described distribution of Δξ_r for one population in one SFMR region. -/
structure ResonantOffsetDistribution where
  /-- the population described (simulation run or observed sample). -/
  population : String
  /-- the SFMR region the pairs are taken from. -/
  region : SFMRRegion
  /-- the shape as described. -/
  shape : ResonantOffsetShape
  /-- how the distribution was obtained. -/
  obtainedBy : String

/-- the shape of the distribution of the distance to commensurability
    Δ_{p+1:p} of non-resonant pairs around zero, as a paper describes it. -/
inductive CommensurabilitySideShape where
  /-- a dearth of pairs just below commensurability and an over-abundance
      just above it (wide of commensurability). -/
  | excessWideOfCommensurability
  /-- symmetric around zero, consistent with a uniform period-ratio
      distribution. -/
  | symmetricAboutCommensurability
  deriving DecidableEq, Repr

/-- a described distribution of Δ_{p+1:p} for the non-resonant pairs of one
    population. -/
structure CommensurabilitySideDistribution where
  /-- the population described. -/
  population : String
  /-- how its pairs were selected. -/
  selection : String
  /-- the shape as described. -/
  shape : CommensurabilitySideShape
  /-- how the distribution was obtained. -/
  obtainedBy : String

/-- which fraction of planet pairs is meant. -/
inductive PairFractionKind where
  /-- the fraction of pairs in the resonance-trapped domain. -/
  | resonanceTrapped
  /-- the fraction of pairs that are resonance-trapped or near-resonant. -/
  | resonanceTrappedOrNearResonant
  deriving DecidableEq, Repr

/-- how a paper words the relation between a model value and an observed
    value it does not print. -/
inductive ReportedRatioRelation where
  /-- reported as about the same. -/
  | aboutTheSame
  /-- reported as approximately `factor` times larger than the observed one. -/
  | timesLargerApprox (factor : Rat)
  deriving DecidableEq, Repr

/-- a model's fraction of pairs extrapolated in time, with the paper's
    worded comparison to an observed fraction. Differs from
    `ComparisonPercentStatistic`, a summary statistic over paired conditions:
    here one extrapolated model fraction is compared in words to one observed
    fraction whose value may not be printed. -/
structure ExtrapolatedFractionComparison where
  /-- the model and runs. -/
  model : String
  /-- which fraction. -/
  fraction : PairFractionKind
  /-- the definition of the fraction. -/
  fractionDefinition : String
  /-- the age the fraction is extrapolated to, in Gyr. -/
  horizonGyr : Rat
  /-- the extrapolated fraction, in percent, as printed. -/
  extrapolatedPercent : Rat
  /-- whether the paper prints the percentage as approximate (∼). -/
  percentApproximate : Bool
  /-- how the extrapolation was made. -/
  method : String
  /-- the observed fraction it is compared with. -/
  observedComparand : String
  /-- the observed fraction in percent, if printed. -/
  observedPercent : Option Rat
  /-- the relation as the paper words it. -/
  relation : ReportedRatioRelation

/-- a linear fit of log₁₀ of a fraction of pairs against log₁₀(t/yr), as a
    paper prints it. The unit of the fraction (fraction or percent) is not
    stated. -/
structure LogFractionLogTimeFit where
  /-- the model and runs fitted. -/
  model : String
  /-- which fraction. -/
  fraction : PairFractionKind
  /-- the slope. -/
  slope : Rat
  /-- the intercept. -/
  intercept : Rat
  /-- the time window of the fit, in words. -/
  window : String
  /-- the end of the fitted window, in Myr. -/
  windowEndMyr : Rat

/-- the method shared by the paper's KS comparisons. -/
private def ksMethod : String :=
  "Kolmogorov-Smirnov test computed in this paper between the run's final simulated pairs and the observed pairs in the same region of the SFMR phase space; maximum distance between the cumulative distributions and p-value as printed in the paper's summary table"

/-- how the simulated pairs of the comparisons were selected. -/
private def simulatedSelection : String :=
  "final states of the run's pairs near first-order mean-motion resonances, selected with the same criteria as the observed pairs; planets below one Earth mass discarded in population synthesis runs; for the resonance-trapped and upper-area comparisons, only pairs whose transit timing variations would have been large enough to be characterised"

/-- the observed pairs of the resonance-trapped comparisons. -/
private def resonantObservedSample : String :=
  "all characterised observed pairs in the resonance-trapped domain from the resonantstate observational database (Paper I), including pairs not tested for robustness, after discarding pairs and resonant chains whose inner orbital period is below five days"

/-- the observed pairs of the upper-area comparisons. -/
private def upperObservedSample : String :=
  "robustly characterised observed pairs in the upper area from the resonantstate observational database (Paper I), after discarding pairs and resonant chains whose inner orbital period is below five days"

/-- the observed pairs of the comparisons of the distance to commensurability. -/
private def keplerSideSample : String :=
  "confirmed Kepler multi-planet pairs with inner period above 5 d, outer period below 70 d and period ratio between 1.4 and 2.5, cross-checked with the database, pairs in the resonance-trapped domain discarded"

/-- the hydrodynamical run. -/
private def hydroRun : String :=
  "two-dimensional hydrodynamical simulations of pairs or triplets of planets at the inner edge of a protoplanetary disk, from a cited study by Ataiee"

/-- the breaking-the-chains runs. -/
private def btcRuns : String :=
  "breaking-the-chains population synthesis runs (Model C of a cited study by Izidoro and two models of a cited study by Shibata), with resonant-chain formation in the disk followed by post-disk instabilities"

/-- the Bern model runs used for the fraction extrapolation. -/
private def bernRuns : String :=
  "Bern model (NGPPS) population synthesis runs, with resonant capture during disk migration followed by post-disk N-body evolution"

/-- KS comparison of ξ_r in the resonance-trapped domain: hydrodynamics vs observed. -/
def Rb30bf0eae911c742 : Record KSRunComparison :=
  { value :=
      { simulatedRun := hydroRun,
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.rescaledResonantEccentricity,
        region := SFMRRegion.resonanceTrapped,
        observedSample := resonantObservedSample,
        observedPairs := 17,
        simulatedPairs := 26,
        maxDistance := (0.40 : Rat),
        pValue := PrintedDecimal.plain (0.060 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the resonance-trapped domain: hydrodynamics vs observed. -/
def R32c048c1449747a9 : Record KSRunComparison :=
  { value :=
      { simulatedRun := hydroRun,
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.resonanceTrapped,
        observedSample := resonantObservedSample,
        observedPairs := 17,
        simulatedPairs := 26,
        maxDistance := (0.26 : Rat),
        pValue := PrintedDecimal.plain (0.41 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of ξ_r in the resonance-trapped domain: Bern NG76 vs observed. -/
def R24dbee21dfe83575 : Record KSRunComparison :=
  { value :=
      { simulatedRun := "Bern NG76, the nominal population of the NGPPS Bern population synthesis model",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.rescaledResonantEccentricity,
        region := SFMRRegion.resonanceTrapped,
        observedSample := resonantObservedSample,
        observedPairs := 17,
        simulatedPairs := 190,
        maxDistance := (0.16 : Rat),
        pValue := PrintedDecimal.plain (0.78 : Rat),
        colour := KSColourClass.green,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the resonance-trapped domain: Bern NG76 vs observed. -/
def R811da666d67a5494 : Record KSRunComparison :=
  { value :=
      { simulatedRun := "Bern NG76, the nominal population of the NGPPS Bern population synthesis model",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.resonanceTrapped,
        observedSample := resonantObservedSample,
        observedPairs := 17,
        simulatedPairs := 190,
        maxDistance := (0.38 : Rat),
        pValue := PrintedDecimal.plain (0.015 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the upper area: laminar disk vs observed. -/
def R22a44c6419380f2e : Record KSRunComparison :=
  { value :=
      { simulatedRun := "laminar one-dimensional disk run of a cited study, migration and eccentricity damping by the disk",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.upperArea,
        observedSample := upperObservedSample,
        observedPairs := 15,
        simulatedPairs := 14,
        maxDistance := (1.0 : Rat),
        pValue := PrintedDecimal.timesTenTo (2.6 : Rat) (-8),
        colour := KSColourClass.red,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the upper area: planetesimal disk vs observed. -/
def R0c5d65209da5bc35 : Record KSRunComparison :=
  { value :=
      { simulatedRun := "planetesimal-disk run of a cited study, pairs evolving through scattering of a remaining planetesimal disk",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.upperArea,
        observedSample := upperObservedSample,
        observedPairs := 15,
        simulatedPairs := 7,
        maxDistance := (1.0 : Rat),
        pValue := PrintedDecimal.timesTenTo (1.2 : Rat) (-5),
        colour := KSColourClass.red,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δ_{p+1:p} of non-resonant pairs: scattering/collisions vs Kepler. -/
def R03c19ca7278d57de : Record KSRunComparison :=
  { value :=
      { simulatedRun := "N-body scattering and collisions run of a cited study by Ishida and Kokubo, protoplanets initially outside of resonances, perfect accretion",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToCommensurability,
        region := SFMRRegion.outsideResonanceTrapped,
        observedSample := keplerSideSample,
        observedPairs := 104,
        simulatedPairs := 40,
        maxDistance := (0.23 : Rat),
        pValue := PrintedDecimal.plain (0.086 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the upper area: Bern NG76 vs observed. -/
def Rb2d1bda068510ad0 : Record KSRunComparison :=
  { value :=
      { simulatedRun := "Bern NG76, the nominal population of the NGPPS Bern population synthesis model",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.upperArea,
        observedSample := upperObservedSample,
        observedPairs := 15,
        simulatedPairs := 78,
        maxDistance := (0.37 : Rat),
        pValue := PrintedDecimal.plain (0.046 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δξ_r in the upper area: breaking-the-chains vs observed. -/
def Rfd438a819259d889 : Record KSRunComparison :=
  { value :=
      { simulatedRun := btcRuns,
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToResonantEquilibrium,
        region := SFMRRegion.upperArea,
        observedSample := upperObservedSample,
        observedPairs := 15,
        simulatedPairs := 18,
        maxDistance := (0.22 : Rat),
        pValue := PrintedDecimal.plain (0.73 : Rat),
        colour := KSColourClass.orange,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δ_{p+1:p} of non-resonant pairs: Bern NG76 vs Kepler. -/
def R5a935f16a3cbb84f : Record KSRunComparison :=
  { value :=
      { simulatedRun := "Bern NG76, the nominal population of the NGPPS Bern population synthesis model",
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToCommensurability,
        region := SFMRRegion.outsideResonanceTrapped,
        observedSample := keplerSideSample,
        observedPairs := 104,
        simulatedPairs := 81,
        maxDistance := (0.30 : Rat),
        pValue := PrintedDecimal.timesTenTo (4.3 : Rat) (-4),
        colour := KSColourClass.orange,
        flaggedStillEvolving := true,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- KS comparison of Δ_{p+1:p} of non-resonant pairs: breaking-the-chains vs Kepler. -/
def R8fa1e325a66bc228 : Record KSRunComparison :=
  { value :=
      { simulatedRun := btcRuns,
        simulatedSelection := simulatedSelection,
        quantity := SFMRQuantity.distanceToCommensurability,
        region := SFMRRegion.outsideResonanceTrapped,
        observedSample := keplerSideSample,
        observedPairs := 104,
        simulatedPairs := 45,
        maxDistance := (0.098 : Rat),
        pValue := PrintedDecimal.plain (0.89 : Rat),
        colour := KSColourClass.green,
        flaggedStillEvolving := false,
        method := ksMethod },
    intake := arXiv_2611_37822_intake }

/-- the described Δξ_r distribution of the robust observed pairs in the upper area. -/
def R1bebb914e868dc84 : Record ResonantOffsetDistribution :=
  { value :=
      { population := upperObservedSample,
        region := SFMRRegion.upperArea,
        shape := ResonantOffsetShape.roughlyUniformOver (0 : Rat) (2 : Rat),
        obtainedBy := "described in this paper from TTV analyses collected in the resonantstate observational database" },
    intake := arXiv_2611_37822_intake }

/-- the described Δξ_r distribution of the laminar-disk run in the upper area. -/
def R9aecee24e619f659 : Record ResonantOffsetDistribution :=
  { value :=
      { population := "laminar disk run of a cited study, migration and eccentricity damping by the disk",
        region := SFMRRegion.upperArea,
        shape := ResonantOffsetShape.allNearZero,
        obtainedBy := "described in this paper from the final states of the run" },
    intake := arXiv_2611_37822_intake }

/-- the described Δξ_r distribution of the planetesimal-disk run in the upper area. -/
def Rfc404eaf0c51fd65 : Record ResonantOffsetDistribution :=
  { value :=
      { population := "planetesimal-disk run of a cited study, dissipation through a remaining planetesimal disk",
        region := SFMRRegion.upperArea,
        shape := ResonantOffsetShape.allNearZero,
        obtainedBy := "described in this paper from the final states of the run" },
    intake := arXiv_2611_37822_intake }

/-- the described Δξ_r distribution of both population synthesis models in the upper area. -/
def R2e017555192a95df : Record ResonantOffsetDistribution :=
  { value :=
      { population := "both population synthesis models (the Bern model run and the breaking-the-chains runs), which undergo resonant capture in the disk followed by post-disk instabilities",
        region := SFMRRegion.upperArea,
        shape := ResonantOffsetShape.dearthNearZeroPeakOver (1 : Rat) (1.5 : Rat),
        obtainedBy := "described in this paper from the final states of the runs" },
    intake := arXiv_2611_37822_intake }

/-- the described Δ_{p+1:p} distribution of the non-resonant Kepler pairs. -/
def Rb951100a6ff2a06e : Record CommensurabilitySideDistribution :=
  { value :=
      { population := "observed Kepler pairs, made of 104 pairs",
        selection := keplerSideSample,
        shape := CommensurabilitySideShape.excessWideOfCommensurability,
        obtainedBy := "cumulative distribution computed in this paper from confirmed Kepler periods" },
    intake := arXiv_2611_37822_intake }

/-- the described Δ_{p+1:p} distribution of the non-resonant pairs of Bern NG76. -/
def R256c9c3a419e9bb5 : Record CommensurabilitySideDistribution :=
  { value :=
      { population := "Bern NG76 population synthesis run",
        selection := simulatedSelection,
        shape := CommensurabilitySideShape.excessWideOfCommensurability,
        obtainedBy := "described in this paper from the final states of the run" },
    intake := arXiv_2611_37822_intake }

/-- the described Δ_{p+1:p} distribution of the non-resonant pairs of the breaking-the-chains runs. -/
def R2ff73b02c5e1ec13 : Record CommensurabilitySideDistribution :=
  { value :=
      { population := btcRuns,
        selection := simulatedSelection,
        shape := CommensurabilitySideShape.excessWideOfCommensurability,
        obtainedBy := "described in this paper from the final states of the runs" },
    intake := arXiv_2611_37822_intake }

/-- the described Δ_{p+1:p} distribution of the non-resonant pairs of the scattering-collision runs. -/
def R9dd26e59eb17f0f5 : Record CommensurabilitySideDistribution :=
  { value :=
      { population := "N-body scattering and collisions run of a cited study by Ishida and Kokubo, planets initially outside of resonance",
        selection := simulatedSelection,
        shape := CommensurabilitySideShape.symmetricAboutCommensurability,
        obtainedBy := "described in this paper from the final states of the run" },
    intake := arXiv_2611_37822_intake }

/-- the extrapolated resonant plus near-resonant fraction of the Bern model and its comparison to Kepler. -/
def R153eb15e13ac7a54 : Record ExtrapolatedFractionComparison :=
  { value :=
      { model := bernRuns,
        fraction := PairFractionKind.resonanceTrappedOrNearResonant,
        fractionDefinition := "resonance-trapped pairs together with near-resonant pairs, near-resonant meaning distance to commensurability below 0.025",
        horizonGyr := (5 : Rat),
        extrapolatedPercent := (17 : Rat),
        percentApproximate := true,
        method := "log-fraction fitted linearly in log-time from a few Myr after disk dispersal to the end of the simulations, extrapolated in this paper",
        observedComparand := "observed Kepler pairs with distance to commensurability below 0.025; value not printed in the text",
        observedPercent := none,
        relation := ReportedRatioRelation.aboutTheSame },
    intake := arXiv_2611_37822_intake }

/-- the extrapolated resonant fraction of the Bern model and its comparison to Kepler. -/
def R1c05270e0caeba9c : Record ExtrapolatedFractionComparison :=
  { value :=
      { model := bernRuns,
        fraction := PairFractionKind.resonanceTrapped,
        fractionDefinition := "pairs in the resonance-trapped domain",
        horizonGyr := (5 : Rat),
        extrapolatedPercent := (9.9 : Rat),
        percentApproximate := false,
        method := "log-fraction fitted linearly in log-time from a few Myr after disk dispersal to the end of the simulations, extrapolated in this paper",
        observedComparand := "observed resonant Kepler pairs; value not printed in the text",
        observedPercent := none,
        relation := ReportedRatioRelation.timesLargerApprox (3 : Rat) },
    intake := arXiv_2611_37822_intake }

/-- the fit of the resonant fraction of the Bern model against time. -/
def R5a2b4202de4a15fb : Record LogFractionLogTimeFit :=
  { value :=
      { model := bernRuns,
        fraction := PairFractionKind.resonanceTrapped,
        slope := (-0.25 : Rat),
        intercept := (1.45 : Rat),
        window := "from a few Myr after the disk dispersal to the simulation end",
        windowEndMyr := (100 : Rat) },
    intake := arXiv_2611_37822_intake }

/-- the fit of the resonant plus near-resonant fraction of the Bern model against time. -/
def Ra3341ab1bc580d9a : Record LogFractionLogTimeFit :=
  { value :=
      { model := bernRuns,
        fraction := PairFractionKind.resonanceTrappedOrNearResonant,
        slope := (-0.21 : Rat),
        intercept := (1.24 : Rat),
        window := "from a few Myr after the disk dispersal to the simulation end",
        windowEndMyr := (100 : Rat) },
    intake := arXiv_2611_37822_intake }

/-- Claim 1: For far-out pairs, the resonant state of observed resonant pairs is qualitatively reproduced by hydrodynamical simulations and a subset of the population synthesis models, which supports the disk parameters and models that were used.

    Stated over the KS comparisons of ξ_r and Δξ_r in the resonance-trapped
    domain (observed pairs with inner period of at least five days): for the
    hydrodynamical run and for Bern NG76 (one of the population synthesis
    runs), the printed maximum distances and colour classes.
    not stated: qualitatively reproduced: the paper prints KS distances and colour classes but states no threshold at which a run counts as reproducing the observed distribution.
    not stated: supports: the paper gives no test for when agreement supports the disk parameters and models. -/
theorem arXiv_2611_37822_claim_1 :
    Rb30bf0eae911c742.value.region = SFMRRegion.resonanceTrapped ∧
    Rb30bf0eae911c742.value.quantity = SFMRQuantity.rescaledResonantEccentricity ∧
    Rb30bf0eae911c742.value.maxDistance = (0.40 : Rat) ∧
    Rb30bf0eae911c742.value.colour = KSColourClass.orange ∧
    R32c048c1449747a9.value.region = SFMRRegion.resonanceTrapped ∧
    R32c048c1449747a9.value.quantity = SFMRQuantity.distanceToResonantEquilibrium ∧
    R32c048c1449747a9.value.maxDistance = (0.26 : Rat) ∧
    R32c048c1449747a9.value.colour = KSColourClass.orange ∧
    R24dbee21dfe83575.value.region = SFMRRegion.resonanceTrapped ∧
    R24dbee21dfe83575.value.quantity = SFMRQuantity.rescaledResonantEccentricity ∧
    R24dbee21dfe83575.value.maxDistance = (0.16 : Rat) ∧
    R24dbee21dfe83575.value.colour = KSColourClass.green ∧
    R811da666d67a5494.value.region = SFMRRegion.resonanceTrapped ∧
    R811da666d67a5494.value.quantity = SFMRQuantity.distanceToResonantEquilibrium ∧
    R811da666d67a5494.value.maxDistance = (0.38 : Rat) ∧
    R811da666d67a5494.value.colour = KSColourClass.orange := by
  decide +kernel

/-- Claim 2: For pairs outside of resonance, simulations dominated by dissipative processes do not reproduce the observed excited eccentricities, while simulations dominated by scattering and collisions do not reproduce the over-abundance of pairs wide of the commensurability.

    The dissipation-dominated runs are the laminar-disk and planetesimal-disk
    runs; their upper-area Δξ_r distributions are described as all at
    Δξ_r ∼ 0, while the observed one reaches values away from the fixed
    point. The observed non-resonant Kepler pairs show an excess wide of
    commensurability; the scattering-collision run is symmetric around zero. -/
theorem arXiv_2611_37822_claim_2 :
    R9aecee24e619f659.value.region = SFMRRegion.upperArea ∧
    R9aecee24e619f659.value.shape.reachesAwayFromEquilibrium = false ∧
    Rfc404eaf0c51fd65.value.region = SFMRRegion.upperArea ∧
    Rfc404eaf0c51fd65.value.shape.reachesAwayFromEquilibrium = false ∧
    R1bebb914e868dc84.value.region = SFMRRegion.upperArea ∧
    R1bebb914e868dc84.value.shape.reachesAwayFromEquilibrium = true ∧
    Rb951100a6ff2a06e.value.shape = CommensurabilitySideShape.excessWideOfCommensurability ∧
    R9dd26e59eb17f0f5.value.shape ≠ CommensurabilitySideShape.excessWideOfCommensurability := by
  decide +kernel

/-- Claim 3: Instead, models that undergo a phase of resonant capture, followed by post-disk instabilities, qualitatively reproduce both of these observables.

    The models are the two population synthesis models (Bern NG76 and the
    breaking-the-chains runs). Their upper-area Δξ_r distribution reaches
    values away from the fixed point, as the observed one does, and each run
    shows the excess wide of commensurability that the observed Kepler pairs
    show. -/
theorem arXiv_2611_37822_claim_3 :
    R2e017555192a95df.value.region = SFMRRegion.upperArea ∧
    R2e017555192a95df.value.shape.reachesAwayFromEquilibrium = true ∧
    R1bebb914e868dc84.value.shape.reachesAwayFromEquilibrium = true ∧
    R256c9c3a419e9bb5.value.shape = CommensurabilitySideShape.excessWideOfCommensurability ∧
    R2ff73b02c5e1ec13.value.shape = CommensurabilitySideShape.excessWideOfCommensurability ∧
    Rb951100a6ff2a06e.value.shape = CommensurabilitySideShape.excessWideOfCommensurability := by
  decide +kernel

/-!
Claim 4: The closest-in systems, which we showed in Paper I to be farther from commensurability and less eccentric, can be explained by dynamical evolution similar to that of the farther-out systems followed by planetary tides.

No theorem: "can be explained" is a plausibility statement; the paper gives
only a visual match of the closest-in pairs to the tidal-evolution panel, no
quantitative comparison and no simulation combining the farther-out evolution
with tides, and the properties of the closest-in systems are results of Paper I.
-/

/-- Claim 5: Finally, population synthesis models, previously thought to broadly over-produce near-resonant systems, match the observed near-resonant fraction once their resonance-breaking rate is extrapolated to 5Gyr.

    Stated over the Bern model's fraction of resonant plus near-resonant pairs
    extrapolated to 5 Gyr, which the paper reports as about the same as the
    observed Kepler fraction.
    not stated: match: the observed Kepler fraction is not printed in the text and the paper gives no tolerance; the theorem proves the paper's reported comparison "about the same". -/
theorem arXiv_2611_37822_claim_5 :
    R153eb15e13ac7a54.value.fraction = PairFractionKind.resonanceTrappedOrNearResonant ∧
    R153eb15e13ac7a54.value.horizonGyr = (5 : Rat) ∧
    R153eb15e13ac7a54.value.relation = ReportedRatioRelation.aboutTheSame := by
  decide +kernel

/-- Claim 6: However, pairs inside a resonance are still over-abundant by a factor 3.

    Stated over the Bern model's resonance-trapped fraction extrapolated to
    5 Gyr, which the paper reports as approximately 3 times larger than the
    observed one. -/
theorem arXiv_2611_37822_claim_6 :
    R1c05270e0caeba9c.value.fraction = PairFractionKind.resonanceTrapped ∧
    R1c05270e0caeba9c.value.horizonGyr = (5 : Rat) ∧
    R1c05270e0caeba9c.value.relation = ReportedRatioRelation.timesLargerApprox (3 : Rat) := by
  decide +kernel

end Organum
