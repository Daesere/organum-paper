import Organum.Core
import Organum.arXiv_2612_25786

namespace Organum

/-- how this file came in. -/
def arXiv_2612_28484_intake : Intake :=
  { source := "sha256:5bd3ed3c2af8afcea963d826c82f1dbad0b590692e51542f0cff6436b369867f", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+86bd79120805", submitter := "organum-reader" }

/-- The mass class of the inner (astrometric) companion of a hierarchical triple,
    assigned from the companion mass of its Gaia DR4 orbital solution. The bounds of
    each class are kept in the record that uses it. -/
inductive InnerCompanionMassClass where
  /-- planet candidate (PLANET class). -/
  | planet
  /-- brown dwarf (BD class). -/
  | brownDwarf
  /-- stellar inner companion (STAR class), by mass or because it is luminous. -/
  | star
  deriving DecidableEq

/-- The shape and size of an uncertainty as a paper quotes it. Differs from the
    library's `UncertaintyKind`, which names what an uncertainty covers: this word
    carries the numbers and whether they are symmetric, asymmetric or interval ends. -/
inductive QuotedSpread where
  /-- a symmetric plus-or-minus value. -/
  | symmetric (sigma : Rat)
  /-- an asymmetric value: upper error `plus`, lower error `minus`. -/
  | asymmetric (plus minus : Rat)
  /-- the two ends of an interval. -/
  | bounds (lower upper : Rat)
  deriving DecidableEq

/-- A number as a paper writes it: either a plain decimal, or a mantissa times ten to
    an integer exponent. -/
inductive QuotedNumber where
  /-- a plain decimal value. -/
  | plain (v : Rat)
  /-- `mantissa` times ten to the power `exponent`. -/
  | scientific (mantissa : Rat) (exponent : Int)
  deriving DecidableEq

/-- Whether a number written in scientific form has the given exponent and a mantissa
    within `half` of `m0`, i.e. rounds to `m0` times ten to `e0`. A plain number gives false. -/
def QuotedNumber.roundsToScientific : QuotedNumber → Rat → Int → Rat → Bool
  | .scientific m e, m0, e0, half => e == e0 && decide (m0 - half ≤ m ∧ m ≤ m0 + half)
  | .plain _, _, _, _ => false

/-- Which side of a period cut a subsample lies on. -/
inductive PeriodCutSide where
  /-- inner periods below the cut. -/
  | below
  /-- inner periods at or above the cut. -/
  | atOrAbove
  deriving DecidableEq

/-- The selection of hierarchical triples (host, astrometric inner companion, resolved
    comoving wide companion) over which an orbital-sense statistic is computed. -/
structure HierarchicalTripleSelection where
  /-- largest host distance, in pc. -/
  hostMaxDistancePc : Rat
  /-- shortest inner period kept, in days. -/
  innerPeriodMinDays : Rat
  /-- longest inner period kept, in days. -/
  innerPeriodMaxDays : Rat
  /-- smallest angular separation of the wide companion, in arcsec (inclusive). -/
  minAngularSeparationArcsec : Rat
  /-- largest projected separation of the wide companion, in au (inclusive). -/
  maxProjectedSeparationAu : Rat
  /-- smallest significance of the outer sense kept (inclusive). -/
  minOuterSenseSignificance : Rat
  /-- largest probability of a wrong inner sense kept (exclusive). -/
  maxInnerSenseErrorProbability : Rat
  /-- the other criteria, in words. -/
  otherCriteria : String

/-- The test a quoted p-value of an orbital-sense split belongs to. -/
inductive OrbitSensePValueTest where
  /-- exact two-sided binomial probability of the observed same/opposite split if both
      senses were equally likely, as they are for isotropic orientations. -/
  | twoSidedBinomialEqualSenses
  deriving DecidableEq

/-- A sense correlation C = (N+ - N-)/N measured over a selected sample of hierarchical
    triples of one inner-companion mass class, where N+ (N-) counts systems whose inner
    astrometric orbit and wide pair move in the same (opposite) sense on the sky. No
    library word records a correlation of signs of orbital senses. -/
structure OrbitSenseCorrelation where
  /-- the mass class of the inner companion. -/
  companionClass : InnerCompanionMassClass
  /-- the class bounds on the inner companion mass, in Jupiter masses
      (lower inclusive, upper exclusive; `none` = no bound). -/
  massBoundsMjup : Option Rat × Option Rat
  /-- the sample selection. -/
  selection : HierarchicalTripleSelection
  /-- an additional cut on the inner period, in days, if any. -/
  periodCut : Option (PeriodCutSide × Rat)
  /-- the number of systems. -/
  nTotal : Nat
  /-- systems in the same sense, if stated. -/
  nSame : Option Nat
  /-- systems in the opposite sense, if stated. -/
  nOpposite : Option Nat
  /-- the sense correlation as stated. -/
  c : Rat
  /-- its stated uncertainty, if any. -/
  spread : Option QuotedSpread
  /-- the stated p-value, if any. -/
  pValue : Option QuotedNumber
  /-- the test the p-value belongs to, if a p-value is stated. -/
  pTest : Option OrbitSensePValueTest
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- The sense correlation (same - opposite)/(same + opposite) of a split. -/
def orbitSenseCorrelationOfCounts (same opposite : Nat) : Rat :=
  mkRat ((same : Int) - (opposite : Int)) (same + opposite)

/-- The binomial variance (1 - C*C)/N of the sense correlation of a split. -/
def orbitSenseCorrelationVarianceOfCounts (same opposite : Nat) : Rat :=
  (1 - orbitSenseCorrelationOfCounts same opposite * orbitSenseCorrelationOfCounts same opposite)
    * mkRat 1 (same + opposite)

/-- The nonnegative square root of `v` rounds to `stated` at half-step `halfStep`
    (assuming stated - halfStep is not negative), tested by squaring the bounds.
    Differs from `RoundsTo` in testing the square root of `v`, not `v`. -/
def SqrtRoundsTo (v stated halfStep : Rat) : Prop :=
  (stated - halfStep) * (stated - halfStep) ≤ v ∧ v ≤ (stated + halfStep) * (stated + halfStep)

/-- The variables on which a substellar triple is matched to STAR triples. -/
inductive TripleMatchVariable where
  /-- projected separation of the wide pair (logarithm). -/
  | projectedSeparation
  /-- host mass. -/
  | hostMass
  /-- inner period. -/
  | innerPeriod
  /-- distance. -/
  | distance
  /-- significance the inner sense would have for a face-on orbit, z_max (logarithm). -/
  | maxInnerSenseSignificance
  deriving DecidableEq

/-- A derived orbital-sense quantity of a class of hierarchical triples. -/
inductive OrbitSenseQuantity where
  /-- population sense correlation C_pop after correcting the observed C for the
      face-on selection with the forward model (dimensionless). -/
  | populationCorrelation
  /-- mean mutual inclination of the population, in degrees, from the
      forward-model-corrected C_pop. -/
  | meanMutualInclination
  /-- observed C of the class minus C of STAR triples matched to it (dimensionless). -/
  | excessOverMatchedStar
  /-- C_pop of the class minus C_pop of the STAR class (dimensionless). -/
  | populationExcessOverStar
  deriving DecidableEq

/-- Whether a quantity includes the forward-model correction for the face-on selection. -/
def OrbitSenseQuantity.forwardModelCorrected : OrbitSenseQuantity → Bool
  | .populationCorrelation => true
  | .meanMutualInclination => true
  | .excessOverMatchedStar => false
  | .populationExcessOverStar => true

/-- An estimate of a derived orbital-sense quantity with its quoted uncertainty.
    Differs from `OrbitSenseCorrelation` in holding a model-based or comparative value,
    not a count over a sample. -/
structure OrbitSenseEstimate where
  /-- what quantity is estimated. -/
  quantity : OrbitSenseQuantity
  /-- the class of triples it is about. -/
  subject : InnerCompanionMassClass
  /-- the matching variables, for a matched comparison (empty otherwise). -/
  matchedOn : List TripleMatchVariable
  /-- the central value. -/
  central : Rat
  /-- the quoted uncertainty. -/
  spread : QuotedSpread
  /-- the probability level of the interval in percent, if stated with it. -/
  levelPercent : Option Rat
  /-- the unit of the central value. -/
  unit : String
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- A count of systems in a subsample whose companion mass may exceed a threshold:
    for which some acceptable orbit gives a mass above it. -/
structure CompanionMassExceedance where
  /-- the class of the systems. -/
  subject : InnerCompanionMassClass
  /-- the period cut defining the subsample, in days. -/
  periodCut : Option (PeriodCutSide × Rat)
  /-- number of systems in the subsample. -/
  nInSubset : Nat
  /-- number whose mass may exceed the threshold. -/
  nPossiblyExceeding : Nat
  /-- the mass threshold, in Jupiter masses. -/
  thresholdMjup : Rat
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- The mean mutual inclination in degrees from a sense correlation, the paper's
    relation 90 degrees times (1 - C), i.e. C = 1 - 2 times the mean inclination over pi. -/
def meanMutualInclinationDegOfC (c : Rat) : Rat := 90 * (1 - c)

/-- Sense correlation of the planet candidates of the primary sample. -/
def R7a1324275cbf1119 : Record OrbitSenseCorrelation :=
  { value :=
      { companionClass := .planet
        massBoundsMjup := (none, some 13)
        selection :=
          { hostMaxDistancePc := 200
            innerPeriodMinDays := 10
            innerPeriodMaxDays := 3000
            minAngularSeparationArcsec := 4
            maxProjectedSeparationAu := 20000
            minOuterSenseSignificance := 3
            maxInnerSenseErrorProbability := 0.05
            otherCriteria := "purely astrometric Gaia DR4 orbits meeting the DR4 validation criteria and a parallax signal-to-noise cut; comoving companion with consistent parallax and a proper-motion difference consistent with a bound orbit; clean single-star solution for the companion; exactly one comoving companion; a cut on the chance-alignment ratio" }
        periodCut := none
        nTotal := 48
        nSame := some 38
        nOpposite := some 10
        c := 0.58
        spread := some (.symmetric 0.12)
        pValue := some (.scientific 6.2 (-5))
        pTest := some .twoSidedBinomialEqualSenses
        method := "measured: inner sense from the sign of AG-BF of the DR4 orbit, outer sense from the relative position and proper motion of the wide pair; C is same-sense minus opposite-sense systems over their number, with its binomial standard error"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Sense correlation of the brown-dwarf triples of the primary sample. -/
def Rab35ea51b801a201 : Record OrbitSenseCorrelation :=
  { value :=
      { companionClass := .brownDwarf
        massBoundsMjup := (some 13, some 80)
        selection :=
          { hostMaxDistancePc := 200
            innerPeriodMinDays := 10
            innerPeriodMaxDays := 3000
            minAngularSeparationArcsec := 4
            maxProjectedSeparationAu := 20000
            minOuterSenseSignificance := 3
            maxInnerSenseErrorProbability := 0.05
            otherCriteria := "purely astrometric Gaia DR4 orbits meeting the DR4 validation criteria and a parallax signal-to-noise cut; comoving companion with consistent parallax and a proper-motion difference consistent with a bound orbit; clean single-star solution for the companion; exactly one comoving companion; a cut on the chance-alignment ratio" }
        periodCut := none
        nTotal := 54
        nSame := some 33
        nOpposite := some 21
        c := 0.22
        spread := some (.symmetric 0.13)
        pValue := some (.plain 0.13)
        pTest := some .twoSidedBinomialEqualSenses
        method := "measured: inner sense from the sign of AG-BF of the DR4 orbit, outer sense from the relative position and proper motion of the wide pair; C is same-sense minus opposite-sense systems over their number, with its binomial standard error"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Sense correlation of the stellar inner binaries of the primary sample. -/
def R9953ca7af185abcc : Record OrbitSenseCorrelation :=
  { value :=
      { companionClass := .star
        massBoundsMjup := (some 80, none)
        selection :=
          { hostMaxDistancePc := 200
            innerPeriodMinDays := 10
            innerPeriodMaxDays := 3000
            minAngularSeparationArcsec := 4
            maxProjectedSeparationAu := 20000
            minOuterSenseSignificance := 3
            maxInnerSenseErrorProbability := 0.05
            otherCriteria := "purely astrometric Gaia DR4 orbits meeting the DR4 validation criteria and a parallax signal-to-noise cut; comoving companion with consistent parallax and a proper-motion difference consistent with a bound orbit; clean single-star solution for the companion; exactly one comoving companion; a cut on the chance-alignment ratio" }
        periodCut := none
        nTotal := 2372
        nSame := some 1333
        nOpposite := some 1039
        c := 0.124
        spread := some (.symmetric 0.020)
        pValue := some (.scientific 1.7 (-9))
        pTest := some .twoSidedBinomialEqualSenses
        method := "measured: inner sense from the sign of AG-BF of the DR4 orbit, outer sense from the relative position and proper motion of the wide pair; C is same-sense minus opposite-sense systems over their number, with its binomial standard error"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Sense correlation of the planet candidates of the primary sample with inner period
    at or above the cut at 80% of the DR4 baseline. -/
def R048f67407671bc92 : Record OrbitSenseCorrelation :=
  { value :=
      { companionClass := .planet
        massBoundsMjup := (none, some 13)
        selection :=
          { hostMaxDistancePc := 200
            innerPeriodMinDays := 10
            innerPeriodMaxDays := 3000
            minAngularSeparationArcsec := 4
            maxProjectedSeparationAu := 20000
            minOuterSenseSignificance := 3
            maxInnerSenseErrorProbability := 0.05
            otherCriteria := "purely astrometric Gaia DR4 orbits meeting the DR4 validation criteria and a parallax signal-to-noise cut; comoving companion with consistent parallax and a proper-motion difference consistent with a bound orbit; clean single-star solution for the companion; exactly one comoving companion; a cut on the chance-alignment ratio" }
        periodCut := some (.atOrAbove, 1607)
        nTotal := 14
        nSame := none
        nOpposite := none
        c := 1.00
        spread := none
        pValue := none
        pTest := none
        method := "measured over the primary sample with only the period criterion changed; the period cut lies at 80% of the 66-month DR4 baseline; no uncertainty stated"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Sense correlation of the planet candidates of the primary sample with inner period
    below the cut at 80% of the DR4 baseline. -/
def Ra86652f7ccc24d8d : Record OrbitSenseCorrelation :=
  { value :=
      { companionClass := .planet
        massBoundsMjup := (none, some 13)
        selection :=
          { hostMaxDistancePc := 200
            innerPeriodMinDays := 10
            innerPeriodMaxDays := 3000
            minAngularSeparationArcsec := 4
            maxProjectedSeparationAu := 20000
            minOuterSenseSignificance := 3
            maxInnerSenseErrorProbability := 0.05
            otherCriteria := "purely astrometric Gaia DR4 orbits meeting the DR4 validation criteria and a parallax signal-to-noise cut; comoving companion with consistent parallax and a proper-motion difference consistent with a bound orbit; clean single-star solution for the companion; exactly one comoving companion; a cut on the chance-alignment ratio" }
        periodCut := some (.below, 1607)
        nTotal := 34
        nSame := none
        nOpposite := none
        c := 0.41
        spread := some (.symmetric 0.16)
        pValue := some (.plain 0.024)
        pTest := some .twoSidedBinomialEqualSenses
        method := "measured over the primary sample with only the period criterion changed; the period cut lies at 80% of the 66-month DR4 baseline and was chosen after the senses were inspected"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Long-period planet candidates whose companion mass from the epoch-astrometry refit
    may exceed the planetary mass boundary. -/
def R2a054d1bf266af7b : Record CompanionMassExceedance :=
  { value :=
      { subject := .planet
        periodCut := some (.atOrAbove, 1607)
        nInSubset := 14
        nPossiblyExceeding := 7
        thresholdMjup := 13
        method := "refit of the Gaia DR4 epoch astrometry with free period, eccentricity and periastron time; companion mass from the fitted photocentric orbit assuming a dark companion, above the threshold somewhere within the acceptable periods"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Selection-corrected population sense correlation of the planet candidates. -/
def R8146c633573ea26c : Record OrbitSenseEstimate :=
  { value :=
      { quantity := .populationCorrelation
        subject := .planet
        matchedOn := []
        central := 0.43
        spread := .asymmetric 0.13 0.15
        levelPercent := none
        unit := "dimensionless"
        method := "forward model in which a fraction of systems is aligned within a cone and the rest isotropic, injected into the real geometry and noise of every system and passed through the same selection; inverted from the observed C"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Selection-corrected mean mutual inclination of the planet candidates. -/
def R6810bc44ce612e9d : Record OrbitSenseEstimate :=
  { value :=
      { quantity := .meanMutualInclination
        subject := .planet
        matchedOn := []
        central := 51
        spread := .asymmetric 14 12
        levelPercent := none
        unit := "degrees"
        method := "mean mutual inclination equal to 90 degrees times (1 - C_pop), with C_pop the forward-model-corrected population sense correlation"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Observed planet excess over matched STAR triples. -/
def R4924fac1cdc1dee9 : Record OrbitSenseEstimate :=
  { value :=
      { quantity := .excessOverMatchedStar
        subject := .planet
        matchedOn := [.projectedSeparation, .hostMass, .innerPeriod, .distance, .maxInnerSenseSignificance]
        central := 0.50
        spread := .bounds 0.23 0.77
        levelPercent := some 95
        unit := "dimensionless"
        method := "observed C of the planet candidates minus C of the pooled distinct ten nearest STAR matches of each system; bootstrap interval"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Selection-corrected planet minus star population sense correlation. -/
def Rf006e8a449d3f7a6 : Record OrbitSenseEstimate :=
  { value :=
      { quantity := .populationExcessOverStar
        subject := .planet
        matchedOn := []
        central := 0.33
        spread := .asymmetric 0.12 0.16
        levelPercent := none
        unit := "dimensionless"
        method := "difference of the forward-model-corrected population sense correlations of the planet candidates and of the STAR triples"
        origin := "this paper" }
    intake := arXiv_2612_28484_intake }

/-- Claim 1: Of 48 giant-planet candidates ($<13\,M_{\rm Jup}$) with companions at projected separations of up to 20000 au, 38 orbit in the same sense, giving $C=0.58\pm0.12$

    The recorded split gives C = (38 - 10)/48, which rounds to 0.58, and the binomial
    standard error whose square is (1 - C*C)/48, which rounds to 0.12. -/
theorem arXiv_2612_28484_claim_1 :
    R7a1324275cbf1119.value.companionClass = .planet ∧
    R7a1324275cbf1119.value.massBoundsMjup = (none, some 13) ∧
    R7a1324275cbf1119.value.selection.maxProjectedSeparationAu = 20000 ∧
    R7a1324275cbf1119.value.nTotal = 48 ∧
    R7a1324275cbf1119.value.nSame = some 38 ∧
    R7a1324275cbf1119.value.nOpposite = some 10 ∧
    R7a1324275cbf1119.value.c = 0.58 ∧
    R7a1324275cbf1119.value.spread = some (.symmetric 0.12) ∧
    RoundsTo (orbitSenseCorrelationOfCounts 38 10) 0.58 0.005 ∧
    SqrtRoundsTo (orbitSenseCorrelationVarianceOfCounts 38 10) 0.12 0.005 := by
  unfold RoundsTo SqrtRoundsTo; decide +kernel

/-- Claim 2: isotropic orientations are rejected with $p=6\times10^{-5}$

    The recorded exact two-sided binomial probability of the planet split, under equal
    probability of both senses as for isotropic orientations, is 6.2 times ten to the
    minus five, which rounds to 6 times ten to the minus five.

    not stated: rejected: the paper states no significance level at which isotropy counts as rejected; only the p-value is proved. -/
theorem arXiv_2612_28484_claim_2 :
    R7a1324275cbf1119.value.pTest = some .twoSidedBinomialEqualSenses ∧
    R7a1324275cbf1119.value.pValue = some (.scientific 6.2 (-5)) ∧
    (R7a1324275cbf1119.value.pValue.map (fun p => p.roundsToScientific 6 (-5) 0.5)) = some true := by
  decide +kernel

/-- Claim 3: Corrected for the preference of the sample for face-on orbits, this corresponds to a mean mutual inclination of $51^{+14}_{-12}$ degrees.

    The recorded forward-model-corrected mean mutual inclination of the planet candidates
    is 51 (+14, -12) degrees, and 90 degrees times (1 - C_pop) with the recorded
    C_pop = 0.43 rounds to 51 degrees. -/
theorem arXiv_2612_28484_claim_3 :
    R6810bc44ce612e9d.value.quantity = .meanMutualInclination ∧
    R6810bc44ce612e9d.value.quantity.forwardModelCorrected = true ∧
    R6810bc44ce612e9d.value.subject = .planet ∧
    R6810bc44ce612e9d.value.central = 51 ∧
    R6810bc44ce612e9d.value.spread = .asymmetric 14 12 ∧
    R8146c633573ea26c.value.quantity = .populationCorrelation ∧
    R8146c633573ea26c.value.subject = .planet ∧
    RoundsTo (meanMutualInclinationDegOfC R8146c633573ea26c.value.central)
      R6810bc44ce612e9d.value.central 0.5 := by
  unfold RoundsTo; decide +kernel

/-- Claim 4: Brown dwarfs give $C=0.22\pm0.13$ and stellar inner binaries $C=0.12\pm0.02$.

    The stellar value is recorded as 0.124 plus or minus 0.020; 0.12 is its two-decimal
    rounding and 0.020 equals 0.02. -/
theorem arXiv_2612_28484_claim_4 :
    Rab35ea51b801a201.value.companionClass = .brownDwarf ∧
    Rab35ea51b801a201.value.c = 0.22 ∧
    Rab35ea51b801a201.value.spread = some (.symmetric 0.13) ∧
    R9953ca7af185abcc.value.companionClass = .star ∧
    RoundsTo R9953ca7af185abcc.value.c 0.12 0.005 ∧
    R9953ca7af185abcc.value.spread = some (.symmetric 0.02) := by
  unfold RoundsTo; decide +kernel

/-- Claim 5: the observed planet-candidate excess is $ΔC=+0.50$ (95% interval +0.23 to +0.77)

    The excess is over STAR triples matched in separation, host mass, period, distance
    and z_max, and is the observed value (no forward-model correction). -/
theorem arXiv_2612_28484_claim_5 :
    R4924fac1cdc1dee9.value.quantity = .excessOverMatchedStar ∧
    R4924fac1cdc1dee9.value.quantity.forwardModelCorrected = false ∧
    R4924fac1cdc1dee9.value.subject = .planet ∧
    R4924fac1cdc1dee9.value.matchedOn =
      [.projectedSeparation, .hostMass, .innerPeriod, .distance, .maxInnerSenseSignificance] ∧
    R4924fac1cdc1dee9.value.central = 0.50 ∧
    R4924fac1cdc1dee9.value.spread = .bounds 0.23 0.77 ∧
    R4924fac1cdc1dee9.value.levelPercent = some 95 := by
  decide +kernel

/-- Claim 6: after the selection correction, the difference is $0.33^{+0.12}_{-0.16}$

    The difference is the planet minus STAR population sense correlation, both corrected
    for the face-on selection with the forward model. -/
theorem arXiv_2612_28484_claim_6 :
    Rf006e8a449d3f7a6.value.quantity = .populationExcessOverStar ∧
    Rf006e8a449d3f7a6.value.quantity.forwardModelCorrected = true ∧
    Rf006e8a449d3f7a6.value.subject = .planet ∧
    Rf006e8a449d3f7a6.value.central = 0.33 ∧
    Rf006e8a449d3f7a6.value.spread = .asymmetric 0.12 0.16 := by
  decide +kernel

/-- Claim 7: Much of the signal comes from candidates with periods near the DR4 baseline, whose masses may exceed $13\,M_{\rm Jup}$

    Read with the paper's split for periods near the baseline, P at or above 1607 days
    (80% of the DR4 baseline): these planet candidates have C = 1, above C of the whole
    planet sample, and some of them (7 of the 14) have a companion mass that may exceed
    13 Jupiter masses.

    not stated: much: the paper gives no measure of what share of the signal counts as much; only that the long-period candidates are all in the same sense and exceed the full-sample correlation is proved. -/
theorem arXiv_2612_28484_claim_7 :
    R048f67407671bc92.value.companionClass = .planet ∧
    R048f67407671bc92.value.periodCut = some (.atOrAbove, 1607) ∧
    R7a1324275cbf1119.value.periodCut = none ∧
    R048f67407671bc92.value.c = 1 ∧
    R7a1324275cbf1119.value.c < R048f67407671bc92.value.c ∧
    R2a054d1bf266af7b.value.subject = .planet ∧
    R2a054d1bf266af7b.value.periodCut = R048f67407671bc92.value.periodCut ∧
    R2a054d1bf266af7b.value.nInSubset = R048f67407671bc92.value.nTotal ∧
    R2a054d1bf266af7b.value.thresholdMjup = 13 ∧
    0 < R2a054d1bf266af7b.value.nPossiblyExceeding := by
  decide +kernel

/-- Claim 8: without them, $C=0.41\pm0.16$

    "Them" is read as the candidates with periods near the DR4 baseline, P at or above
    1607 days; the remaining planet candidates, below 1607 days, together with them make
    up the whole planet sample. -/
theorem arXiv_2612_28484_claim_8 :
    Ra86652f7ccc24d8d.value.companionClass = .planet ∧
    Ra86652f7ccc24d8d.value.periodCut = some (.below, 1607) ∧
    R048f67407671bc92.value.periodCut = some (.atOrAbove, 1607) ∧
    Ra86652f7ccc24d8d.value.nTotal + R048f67407671bc92.value.nTotal = R7a1324275cbf1119.value.nTotal ∧
    Ra86652f7ccc24d8d.value.c = 0.41 ∧
    Ra86652f7ccc24d8d.value.spread = some (.symmetric 0.16) := by
  decide +kernel

end Organum
