import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2611_05963_intake : Intake :=
  { source := "sha256:a5424a6245fade9806dc2701fe51893d027d495dc4e0dcbbf4043d185efdece0", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- The outcome of a two-sample statistical test that compares the distribution
    of one quantity between two samples, with the p-value obtained on the data.
    Differs from `CriticalTestValue`, which holds a critical value of a test
    statistic, not a p-value found on data. -/
structure TwoSampleTestOutcome where
  /-- the quantity whose distributions are compared -/
  quantity : String
  /-- the first sample -/
  sampleA : String
  /-- the second sample -/
  sampleB : String
  /-- the test used -/
  test : String
  /-- the p-value as stated -/
  pValue : Rat
  /-- how the compared values were obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A posterior summary of a population-level parameter: the posterior median
    with its asymmetric credible bounds, at a stated credible level. Differs
    from `StatedQuantity` by holding the interval and credible level, and from
    `PosteriorPeakStatement` by being a median, not a mode. -/
structure PosteriorMedianInterval where
  /-- the parameter summarized -/
  parameter : String
  /-- the population the parameter describes -/
  population : String
  /-- the model in which it was inferred -/
  model : String
  /-- the unit of the parameter -/
  unit : String
  /-- the posterior median -/
  median : Rat
  /-- the distance from the median to the upper credible bound -/
  plus : Rat
  /-- the distance from the median to the lower credible bound -/
  minus : Rat
  /-- the credible level of the interval, in percent -/
  credibleLevelPercent : Rat
  /-- the number of data units entering the fit, if stated -/
  sampleCount : Option Nat
  /-- what the data units are -/
  sampleUnit : String
  /-- how the posterior was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A posterior probability of a stated event about model parameters (for
    example, that one population parameter exceeds another). Differs from
    `PosteriorMedianInterval` by summarizing an event, not one parameter. -/
structure PosteriorEventProbability where
  /-- the event whose posterior probability is given -/
  event : String
  /-- the model in which it was computed -/
  model : String
  /-- the probability as stated -/
  probability : Rat
  /-- how it was computed -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- Where a text says a posterior peaks, as stated (usually approximate).
    Differs from `PosteriorMedianInterval` by being the location of the mode
    as the text words it, without an interval. -/
structure PosteriorPeakStatement where
  /-- the parameter -/
  parameter : String
  /-- the population -/
  population : String
  /-- the model -/
  model : String
  /-- the peak location as stated -/
  peak : StatedQuantity
  /-- where the statement comes from -/
  provenance : String

/-- A value obtained by converting another inferred quantity through an assumed
    relation, not measured on its own. Differs from `StatedQuantity` by keeping
    what it was converted from and under which assumption. -/
structure AssumedRelationConversion where
  /-- the converted quantity -/
  quantity : String
  /-- the population it refers to -/
  population : String
  /-- the quantity it was converted from -/
  convertedFrom : String
  /-- the assumed relation used -/
  assumption : String
  /-- the converted value as stated -/
  amount : StatedQuantity
  /-- what the text says about the status of the value -/
  status : String
  /-- where the value comes from -/
  provenance : String

/-- A range of a parameter that a cited work reports as typical or acceptable
    for a reference population. Differs from `StrongestSensitivityRange` by
    describing a population property from cited work, not a sensitivity. -/
structure ReferenceParameterRange where
  /-- the parameter -/
  parameter : String
  /-- the reference population -/
  population : String
  /-- the lower bound as stated -/
  lower : StatedQuantity
  /-- the upper bound as stated -/
  upper : StatedQuantity
  /-- how the text characterizes the range -/
  description : String
  /-- where the range comes from -/
  provenance : String

/-- A value of a parameter that a cited work reports for a reference
    population, with its uncertainty if stated. Differs from
    `ReferenceParameterRange` by being a single value with an uncertainty. -/
structure ReferenceParameterValue where
  /-- the parameter -/
  parameter : String
  /-- the reference population -/
  population : String
  /-- the value as stated -/
  value : Rat
  /-- the stated uncertainty, if any -/
  uncertainty : Option Rat
  /-- true when the text marks the value as approximate -/
  approximate : Bool
  /-- how the text characterizes the value -/
  description : String
  /-- where the value comes from -/
  provenance : String

/-- How many members of an analysed sample have a quantity below a threshold
    that defines a regime, with the meaning the text gives that regime.
    Differs from `TwoSampleTestOutcome` by being a count, not a test. -/
structure ThresholdRegimeCount where
  /-- the quantity -/
  quantity : String
  /-- the analysed sample -/
  sample : String
  /-- the number of members analysed -/
  total : Nat
  /-- the threshold defining the regime -/
  threshold : Rat
  /-- the number of members below the threshold -/
  belowCount : Nat
  /-- what the text says being below the threshold means -/
  regimeMeaning : String
  /-- how the quantity was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- KS test of the normalized transit duration between SE-CJ and Non-SE-CJ
    Super-Earths. -/
def R6faa84f136c34f1f : Record TwoSampleTestOutcome :=
  { value :=
      { quantity := "normalized transit duration T/T_0 of Super-Earth planets"
        sampleA := "Super-Earths in SE-CJ systems"
        sampleB := "Super-Earths in Non-SE-CJ systems"
        test := "two-sample Kolmogorov-Smirnov test implemented in scipy"
        pValue := (0.20 : Rat)
        method := "T/T_0 computed from the median stellar and planetary parameters of the assembled sample, with stellar densities from the California Kepler Survey sample plus supplementary spectroscopic hosts"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Shared-kappa posterior of the mutual-inclination dispersion for SE-CJ systems. -/
def R15f73f850ede156c : Record PosteriorMedianInterval :=
  { value :=
      { parameter := "Rayleigh dispersion delta of the mutual inclination distribution"
        population := "adjacent Super-Earth pairs in multi-transiting SE-CJ systems"
        model := "shared-kappa model: SE-CJ and Non-SE-CJ share one eccentricity-inclination scaling kappa, with independent delta"
        unit := "degrees"
        median := (1.00 : Rat)
        plus := (0.59 : Rat)
        minus := (0.37 : Rat)
        credibleLevelPercent := (68 : Rat)
        sampleCount := some 26
        sampleUnit := "adjacent Super-Earth pairs"
        method := "forward model of the pairwise transit duration ratio xi, binned multinomial likelihood on a grid, averaged over random seeds, Jeffreys prior on delta and uniform prior on kappa"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Shared-kappa posterior of the mutual-inclination dispersion for Non-SE-CJ systems. -/
def R5bbb8cff3f049df1 : Record PosteriorMedianInterval :=
  { value :=
      { parameter := "Rayleigh dispersion delta of the mutual inclination distribution"
        population := "adjacent Super-Earth pairs in Non-SE-CJ systems of the California Kepler Survey sample"
        model := "shared-kappa model: SE-CJ and Non-SE-CJ share one eccentricity-inclination scaling kappa, with independent delta"
        unit := "degrees"
        median := (1.48 : Rat)
        plus := (0.17 : Rat)
        minus := (0.15 : Rat)
        credibleLevelPercent := (68 : Rat)
        sampleCount := some 448
        sampleUnit := "adjacent Super-Earth pairs"
        method := "forward model of the pairwise transit duration ratio xi, binned multinomial likelihood on a grid, averaged over random seeds, Jeffreys prior on delta and uniform prior on kappa"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Shared-kappa posterior probability that SE-CJ systems are the more dispersed. -/
def R9d13694bae8efb77 : Record PosteriorEventProbability :=
  { value :=
      { event := "delta of SE-CJ systems exceeds delta of Non-SE-CJ systems"
        model := "shared-kappa model"
        probability := (0.204 : Rat)
        method := "integral of the joint posterior of the two deltas, marginalized over kappa, over the region where the SE-CJ delta is larger"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Equipartition eccentricity scale for SE-CJ systems. -/
def R7f3fb47951042500 : Record AssumedRelationConversion :=
  { value :=
      { quantity := "eccentricity dispersion"
        population := "SE-CJ systems"
        convertedFrom := "the inferred mutual inclination dispersion delta"
        assumption := "equipartition, e about twice delta in radians, kappa = 2"
        amount := { value := (0.035 : Rat), unit := "dimensionless", approximate := true }
        status := "an expression of delta on an eccentricity scale, not an independent eccentricity measurement"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Equipartition eccentricity scale for Non-SE-CJ systems. -/
def R37a15ad15de0f608 : Record AssumedRelationConversion :=
  { value :=
      { quantity := "eccentricity dispersion"
        population := "Non-SE-CJ systems"
        convertedFrom := "the inferred mutual inclination dispersion delta"
        assumption := "equipartition, e about twice delta in radians, kappa = 2"
        amount := { value := (0.05 : Rat), unit := "dimensionless", approximate := true }
        status := "an expression of delta on an eccentricity scale, not an independent eccentricity measurement"
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- Where the Non-SE-CJ posterior of delta peaks, as stated. -/
def Ra35d50a261c60033 : Record PosteriorPeakStatement :=
  { value :=
      { parameter := "Rayleigh dispersion delta of the mutual inclination distribution"
        population := "Non-SE-CJ systems"
        model := "shared-kappa model"
        peak := { value := (1.5 : Rat), unit := "degrees", approximate := true }
        provenance := "this paper" },
    intake := arXiv_2611_05963_intake }

/-- The Kepler multi-planet mutual-inclination baseline range, from cited work. -/
def R9aae8a8de7a16d7c : Record ReferenceParameterRange :=
  { value :=
      { parameter := "mutual inclination dispersion"
        population := "Kepler multi-planet systems"
        lower := { value := (1.0 : Rat), unit := "degrees", approximate := false }
        upper := { value := (2.2 : Rat), unit := "degrees", approximate := false }
        description := "the range the cited work finds acceptable for Kepler multi-planet systems, described as low mutual inclinations of dynamically cold systems"
        provenance := "cited: Fabrycky et al., as quoted in this paper" },
    intake := arXiv_2611_05963_intake }

/-- The low eccentricity of Kepler-like small planets, from cited work. -/
def R5b2fe79781f34c87 : Record ReferenceParameterValue :=
  { value :=
      { parameter := "orbital eccentricity"
        population := "Kepler-like small planets"
        value := (0.05 : Rat)
        uncertainty := some (0.01 : Rat)
        approximate := true
        description := "described as low orbital eccentricities of dynamically cold Kepler-like systems"
        provenance := "cited: Gilbert et al. photometric eccentricity measurements, as quoted in this paper" },
    intake := arXiv_2611_05963_intake }

/-- Count of SE-CJ systems in the strong SE-SE secular coupling regime. -/
def R510fc70483c761ea : Record ThresholdRegimeCount :=
  { value :=
      { quantity := "average secular coupling ratio epsilon-bar of the cold Jupiter relative to the coupling among the Super-Earths"
        sample := "SE-CJ systems with multiple Super-Earths amenable to the secular coupling analysis"
        total := 17
        threshold := (1 : Rat)
        belowCount := 12
        regimeMeaning := "strong SE-SE coupling limit: the cold Jupiter's ability to excite mutual inclination among the Super-Earths is limited to about epsilon-bar times its own inclination"
        method := "Laplace-Lagrange secular coupling estimate following the cited method of Lai et al.; innermost cold Jupiter used in multi-giant systems; Super-Earth masses from the literature or from the spright mass-radius relation"
        provenance := "this paper, using a cited theoretical framework" },
    intake := arXiv_2611_05963_intake }

/-- Claim 1: We find no population-level difference in $T/T_0$ between the samples.
    Read over the record as: the two-sample KS test of T/T_0 between SE-CJ and
    Non-SE-CJ Super-Earths gives a p-value that is not below the 0.05 level the
    paper uses as its significance reference (no significant difference
    detected). -/
theorem arXiv_2611_05963_claim_1 :
    (0.05 : Rat) < R6faa84f136c34f1f.value.pValue := by
  decide +kernel

/-- Claim 2: Forward modeling of $ξ$, which is more directly sensitive to mutual inclinations because it isolates the impact-parameter contrast, finds no evidence that SE-CJ systems are more mutually inclined than Non-SE-CJ systems, and hints they could be even flatter.
    Read over the shared-kappa records as: the posterior median delta of SE-CJ
    systems is below that of Non-SE-CJ systems, and the posterior probability
    that SE-CJ systems are the more dispersed is smaller than the probability
    that they are not.
    not stated: more directly sensitive: the paper gives no quantitative comparison of the sensitivity of xi and T/T_0 to mutual inclinations. -/
theorem arXiv_2611_05963_claim_2 :
    R15f73f850ede156c.value.median < R5bbb8cff3f049df1.value.median ∧
    R9d13694bae8efb77.value.probability < 1 - R9d13694bae8efb77.value.probability := by
  decide +kernel

/-- Claim 3: We infer a Rayleigh dispersion in mutual inclination of $δ\approx 1.0^\circ$, or a characteristic eccentricity of $e \approx 0.035$ (assuming equipartition), compared with $δ\approx 1.5^\circ$ and $e \approx 0.05$ for Non-SE-CJ systems.
    Stated over the records: the SE-CJ shared-kappa posterior median is 1.0
    degrees, the equipartition eccentricities are stated as approximately
    0.035 (SE-CJ) and 0.05 (Non-SE-CJ), and the Non-SE-CJ posterior is stated
    to peak near 1.5 degrees. (The other reading of the Non-SE-CJ value, its
    posterior median 1.48 degrees, is recorded too.) -/
theorem arXiv_2611_05963_claim_3 :
    R15f73f850ede156c.value.median = (1.0 : Rat) ∧
    R7f3fb47951042500.value.amount.value = (0.035 : Rat) ∧
    R7f3fb47951042500.value.amount.approximate = true ∧
    Ra35d50a261c60033.value.peak.value = (1.5 : Rat) ∧
    Ra35d50a261c60033.value.peak.approximate = true ∧
    R37a15ad15de0f608.value.amount.value = (0.05 : Rat) ∧
    R37a15ad15de0f608.value.amount.approximate = true := by
  decide +kernel

/-- Claim 4: Many SE-CJ systems therefore retain nearly coplanar, low-eccentricity architectures despite hosting distant giants.
    Read over the records as: the SE-CJ posterior median mutual-inclination
    dispersion lies within the range the cited work describes as low mutual
    inclinations of Kepler multi-planet systems, and the SE-CJ equipartition
    eccentricity is below the cited low eccentricity of Kepler-like planets.
    not stated: Many: the paper gives no count or fraction of systems that would make "many". -/
theorem arXiv_2611_05963_claim_4 :
    ¬ (R15f73f850ede156c.value.median < R9aae8a8de7a16d7c.value.lower.value) ∧
    ¬ (R9aae8a8de7a16d7c.value.upper.value < R15f73f850ede156c.value.median) ∧
    R7f3fb47951042500.value.amount.value < R5b2fe79781f34c87.value.value := by
  decide +kernel

/-- Claim 5: We further show that secular coupling among the inner Super-Earths usually dominates over forcing from the cold Jupiter, leaving the inner planets resistant to excitation.
    Read over the record as: of the SE-CJ systems analysed, those with
    epsilon-bar below one (the strong SE-SE coupling regime, in which the cited
    theory limits the cold Jupiter's excitation of mutual inclinations) are
    more than half ("usually" read as in most systems, as the paper calls this
    count the great majority). -/
theorem arXiv_2611_05963_claim_5 :
    R510fc70483c761ea.value.threshold = (1 : Rat) ∧
    R510fc70483c761ea.value.total = 17 ∧
    R510fc70483c761ea.value.belowCount = 12 ∧
    R510fc70483c761ea.value.total < 2 * R510fc70483c761ea.value.belowCount := by
  decide +kernel

end Organum
