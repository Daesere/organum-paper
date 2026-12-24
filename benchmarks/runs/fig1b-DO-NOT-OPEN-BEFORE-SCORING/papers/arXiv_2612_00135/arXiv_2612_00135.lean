import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_00135_intake : Intake :=
  { source := "sha256:7abf6fdde79e6d12cdb2709f9c284b098e251576ade0386a6dca23d8c7e1f1f9", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- The designation of the asteroid this paper reports, written once. -/
private def lo4Name : String := "2026 LO4"

/-- The designation of the other large Venus co-orbital the paper names. -/
private def ck32Name : String := "(322756) 2001 CK32"

/-- The clone-integration set-up the paper describes for its dynamical runs. -/
private def cloneIntegration : String :=
  "1000 orbital clones drawn from a six-dimensional Gaussian with mean the nominal orbit and covariance the orbit covariance, integrated with the Mercury package (Radau integrator, adaptive timestep; Chambers 1999), with the Sun and the eight major planets, planetary initial conditions from JPL DE441"

/-- An osculating Keplerian orbital element of a small body. -/
inductive KeplerianElementKind where
  /-- semi-major axis a -/
  | semiMajorAxis
  /-- eccentricity e -/
  | eccentricity
  /-- inclination i -/
  | inclination
  /-- longitude of the ascending node -/
  | ascendingNode
  /-- argument of perihelion -/
  | argumentOfPerihelion
  /-- mean anomaly -/
  | meanAnomaly
  deriving DecidableEq, Repr

/-- An orbital element of a small body from an orbit fit, as a table prints it:
    the value, its unit, and its formal one-sigma uncertainty written as a
    mantissa times a power of ten, at a stated epoch. -/
structure FittedOrbitalElement where
  /-- the body -/
  object : String
  /-- which element -/
  element : KeplerianElementKind
  /-- the value as printed -/
  value : Rat
  /-- the unit, in words -/
  unit : String
  /-- mantissa of the one-sigma uncertainty, if printed -/
  sigmaMantissa : Option Rat
  /-- power of ten of the one-sigma uncertainty, if printed -/
  sigmaPowerOfTen : Option Int
  /-- the epoch of the elements, in MJD -/
  epochMJD : Rat
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- An orbital element of a small body as the running text states it, with the
    text's rounding and approximation mark. Differs from `FittedOrbitalElement`
    by carrying no uncertainty or epoch: it is the prose value. -/
structure QuotedOrbitalElement where
  /-- the body -/
  object : String
  /-- which element -/
  element : KeplerianElementKind
  /-- the value as stated -/
  value : StatedQuantity
  /-- where the value comes from -/
  provenance : String

/-- A region of semi-major axis adopted as the definition of a planet's
    co-orbital region. -/
structure CoorbitalSemiMajorAxisRegion where
  /-- the region named -/
  region : String
  /-- lower bound, in au -/
  lowerAu : Rat
  /-- upper bound, in au -/
  upperAu : Rat
  /-- where the definition comes from -/
  provenance : String

/-- A planet of the inner solar system, as a reference for orbit relations. -/
inductive InnerPlanetRef where
  /-- Mercury -/
  | mercury
  /-- Venus -/
  | venus
  /-- Earth -/
  | earth
  deriving DecidableEq, Repr

/-- A relation between a small body's orbit and a planet's orbit. -/
inductive PlanetOrbitRelation where
  /-- the small body's orbit crosses the planet's orbit -/
  | crossesOrbitOf
  /-- the small body's orbit lies completely inside the planet's orbit -/
  | completelyInteriorToOrbitOf
  deriving DecidableEq, Repr

/-- An eccentricity threshold above which members of a population of small
    bodies cross a given planet's orbit. -/
structure EccentricityCrossingThreshold where
  /-- the population the threshold is stated for -/
  population : String
  /-- the threshold eccentricity -/
  threshold : Rat
  /-- the planet whose orbit is crossed above the threshold -/
  planet : InnerPlanetRef
  /-- what the threshold means, in words -/
  meaning : String
  /-- where it comes from -/
  provenance : String

/-- A reported finding that a relation between an orbit and a planet's orbit
    holds or does not hold, for one body or for every member of a population. -/
structure OrbitRelationFinding where
  /-- the body or population -/
  subject : String
  /-- true when the finding is said of every member of a population -/
  ofEveryMember : Bool
  /-- the relation -/
  relation : PlanetOrbitRelation
  /-- the planet -/
  planet : InnerPlanetRef
  /-- whether the relation holds -/
  holds : Bool
  /-- what the text gives as the basis -/
  basis : String
  /-- where the finding comes from -/
  provenance : String

/-- The Atira (Apohele) class as the paper defines it after Nesvorny et al.
    (2024) and Granvik et al. (2018): an orbit completely interior to Earth's
    orbit. True of a finding that says exactly this. -/
def OrbitRelationFinding.saysAtira (f : OrbitRelationFinding) : Bool :=
  f.relation == PlanetOrbitRelation.completelyInteriorToOrbitOf &&
  f.planet == InnerPlanetRef.earth && f.holds

/-- A type of 1:1 co-orbital motion with a planet. -/
inductive CoorbitalConfiguration where
  /-- Trojan (tadpole) libration about L4 or L5 -/
  | trojanTadpole
  /-- quasi-satellite -/
  | quasiSatellite
  /-- pure horseshoe -/
  | horseshoe
  /-- hybrid horseshoe-quasi-satellite -/
  | horseshoeQuasiSatellite
  /-- hybrid tadpole-quasi-satellite -/
  | tadpoleQuasiSatellite
  /-- circulating sticking-type orbit just outside the resonance -/
  | circulatingSticking
  deriving DecidableEq, Repr

/-- A reported co-orbital configuration of a body at a stated time. -/
structure CoorbitalStateFinding where
  /-- the body -/
  object : String
  /-- the planet it is co-orbital with -/
  planet : InnerPlanetRef
  /-- the configuration -/
  configuration : CoorbitalConfiguration
  /-- when it holds -/
  when : String
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A unit of time a text states durations in. -/
inductive ReportedTimeUnit where
  /-- years -/
  | years
  /-- thousands of years (kyr) -/
  | kyr
  /-- millions of years (Myr) -/
  | myr
  deriving DecidableEq, Repr

/-- How many years one of the unit is. -/
def ReportedTimeUnit.inYears : ReportedTimeUnit → Rat
  | .years => 1
  | .kyr => 1000
  | .myr => 1000000

/-- A duration as a text states it. Differs from `StatedQuantity` by having its
    unit as a time unit convertible to years, so durations in kyr and years can
    be compared. -/
structure ReportedDuration where
  /-- the number as printed -/
  value : Rat
  /-- the time unit -/
  unit : ReportedTimeUnit
  /-- true when the text marks the number as approximate -/
  approximate : Bool

/-- The duration in years. -/
def ReportedDuration.inYears (d : ReportedDuration) : Rat :=
  d.value * d.unit.inYears

/-- Direction in time of an orbital integration from the reference epoch. -/
inductive IntegrationDirection where
  /-- backwards -/
  | past
  /-- forwards -/
  | future
  deriving DecidableEq, Repr

/-- How a text bounds a stated number. -/
inductive ReportedBoundSense where
  /-- "about", "around", "some" -/
  | approximately
  /-- "at least" -/
  | atLeast
  /-- "over", "more than" -/
  | over
  /-- "below", "smaller than" -/
  | below
  deriving DecidableEq, Repr

/-- The period of libration of a resonant angle. -/
structure LibrationPeriodFinding where
  /-- the body -/
  object : String
  /-- the resonant angle -/
  angle : String
  /-- the period per cycle -/
  period : ReportedDuration
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- How long a body is found to stay in a planet's co-orbital region, in one
    direction of time from the reference epoch. -/
structure CoorbitalPersistence where
  /-- the body -/
  object : String
  /-- direction in time -/
  direction : IntegrationDirection
  /-- the duration as stated -/
  duration : ReportedDuration
  /-- how the text bounds it -/
  sense : ReportedBoundSense
  /-- the criterion for being co-orbital -/
  criterion : String
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A word for the order of a number of years ("hundreds", "a few thousand"). -/
inductive YearsMagnitudeWord where
  /-- hundreds of years -/
  | hundreds
  /-- thousands (a few thousand) of years -/
  | thousands
  deriving DecidableEq, Repr

/-- The number of years every duration the word covers stays below: hundreds
    of years are below a thousand, a few thousand years below ten thousand. -/
def YearsMagnitudeWord.ceilingYears : YearsMagnitudeWord → Rat
  | .hundreds => 1000
  | .thousands => 10000

/-- A cited stability timescale for a population, stated only in words of
    magnitude. -/
structure CitedStabilityTimescale where
  /-- the population -/
  population : String
  /-- the quantifier the text uses ("most") -/
  quantifier : String
  /-- the shortest timescale word -/
  shortest : YearsMagnitudeWord
  /-- the longest timescale word -/
  longest : YearsMagnitudeWord
  /-- where it comes from -/
  provenance : String

/-- An epoch at which an ensemble of orbital clones reaches a stated value of
    an angle, with the stated consequence. -/
structure EnsembleEpochFinding where
  /-- the ensemble -/
  ensemble : String
  /-- the event -/
  event : String
  /-- the angle reached, in degrees -/
  angleDeg : Rat
  /-- the epoch, from the reference epoch -/
  epoch : ReportedDuration
  /-- direction in time -/
  direction : IntegrationDirection
  /-- the consequence the text states -/
  consequence : String
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- The share of an ensemble of clones whose minimum orbit intersection
    distance (MOID) with a planet is below a threshold at an epoch. -/
structure MoidFractionFinding where
  /-- the ensemble -/
  ensemble : String
  /-- the planet -/
  planet : InnerPlanetRef
  /-- the epoch -/
  epoch : ReportedDuration
  /-- direction in time -/
  direction : IntegrationDirection
  /-- the MOID threshold, in au -/
  moidThresholdAu : Rat
  /-- the share of clones below the threshold -/
  fractionBelow : StatedQuantity
  /-- power of ten of the smallest MOID values, in au -/
  smallestPowerOfTenAu : Int
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- The span around the reference epoch over which secular dynamics are found
    regular, and what happens outside it. -/
structure RegularDynamicsSpan where
  /-- the body -/
  object : String
  /-- extent into the past, in kyr -/
  pastKyr : Rat
  /-- extent into the future, in kyr -/
  futureKyr : Rat
  /-- what happens outside the span -/
  beyond : String
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- The share of an ensemble meeting a condition after a stated time. -/
structure EnsembleFractionFinding where
  /-- the ensemble -/
  ensemble : String
  /-- the condition -/
  condition : String
  /-- the share -/
  fraction : StatedQuantity
  /-- how the text bounds it -/
  sense : ReportedBoundSense
  /-- the elapsed time -/
  afterTime : ReportedDuration
  /-- direction in time, if stated -/
  direction : Option IntegrationDirection
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- An absolute magnitude H of a small body. -/
structure AbsoluteMagnitudeFinding where
  /-- the body -/
  object : String
  /-- H as stated -/
  magnitude : StatedQuantity
  /-- one-sigma uncertainty, if stated -/
  sigma : Option Rat
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- A bound on the absolute magnitudes of all members of a population. -/
structure PopulationMagnitudeBound where
  /-- the population -/
  population : String
  /-- the bounding magnitude -/
  boundMag : Rat
  /-- true when every member is fainter (larger H) than the bound -/
  fainter : Bool
  /-- where it comes from -/
  provenance : String

/-- A diameter of a small body derived from its absolute magnitude under an
    assumed albedo. -/
structure AlbedoSizeEstimate where
  /-- the body -/
  object : String
  /-- the diameter as stated -/
  diameter : StatedQuantity
  /-- the absolute magnitude used -/
  fromAbsoluteMagnitude : Rat
  /-- the assumed albedo, in percent -/
  assumedAlbedoPercent : Rat
  /-- the text's label for the assumed albedo -/
  albedoLabel : String
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  provenance : String

/-- Fitted semi-major axis of the asteroid. -/
def R451140f6b6b174a0 : Record FittedOrbitalElement :=
  { value :=
      { object := lo4Name
        element := KeplerianElementKind.semiMajorAxis
        value := (0.72175934 : Rat)
        unit := "au"
        sigmaMantissa := some (4.00 : Rat)
        sigmaPowerOfTen := some (-7 : Int)
        epochMJD := (61200.0 : Rat)
        method := "Keplerian elements from an orbit fit with the Aegis software; uncertainty is the formal one-sigma marginal uncertainty"
        provenance := "this paper, table of parameters of the asteroid" },
    intake := arXiv_2612_00135_intake }

/-- Fitted eccentricity of the asteroid. -/
def R5cba4ea8d98a6d4b : Record FittedOrbitalElement :=
  { value :=
      { object := lo4Name
        element := KeplerianElementKind.eccentricity
        value := (0.19447411 : Rat)
        unit := "dimensionless"
        sigmaMantissa := some (7.57 : Rat)
        sigmaPowerOfTen := some (-7 : Int)
        epochMJD := (61200.0 : Rat)
        method := "Keplerian elements from an orbit fit with the Aegis software; uncertainty is the formal one-sigma marginal uncertainty"
        provenance := "this paper, table of parameters of the asteroid" },
    intake := arXiv_2612_00135_intake }

/-- Eccentricity as the running text states it. -/
def R8e70ff37361f6dc6 : Record QuotedOrbitalElement :=
  { value :=
      { object := lo4Name
        element := KeplerianElementKind.eccentricity
        value := { value := (0.19 : Rat), unit := "dimensionless", approximate := true }
        provenance := "this paper, results and abstract" },
    intake := arXiv_2612_00135_intake }

/-- The Venus co-orbital region adopted by the paper. -/
def R62809b50453c66db : Record CoorbitalSemiMajorAxisRegion :=
  { value :=
      { region := "Venus co-orbital region"
        lowerAu := (0.707 : Rat)
        upperAu := (0.739 : Rat)
        provenance := "definition adopted by this paper from Pan and Gallardo" },
    intake := arXiv_2612_00135_intake }

/-- Eccentricity above which a Venus co-orbital crosses Earth's orbit. -/
def R1cdc5791bf9035f6 : Record EccentricityCrossingThreshold :=
  { value :=
      { population := "Venus co-orbitals (clones of the asteroid)"
        threshold := (0.38 : Rat)
        planet := InnerPlanetRef.earth
        meaning := "critical threshold which would place them on an Earth-crossing orbit"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- The asteroid does not cross Earth's orbit. -/
def R38af06410fbf1687 : Record OrbitRelationFinding :=
  { value :=
      { subject := lo4Name
        ofEveryMember := false
        relation := PlanetOrbitRelation.crossesOrbitOf
        planet := InnerPlanetRef.earth
        holds := false
        basis := "stated as a consequence of its low eccentricity"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- The asteroid does not cross Mercury's orbit. -/
def R4689169018f8cd7e : Record OrbitRelationFinding :=
  { value :=
      { subject := lo4Name
        ofEveryMember := false
        relation := PlanetOrbitRelation.crossesOrbitOf
        planet := InnerPlanetRef.mercury
        holds := false
        basis := "stated as a consequence of its low eccentricity"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- The asteroid's orbit stays completely interior to Earth's orbit. -/
def R352588a83d419e2e : Record OrbitRelationFinding :=
  { value :=
      { subject := lo4Name
        ofEveryMember := false
        relation := PlanetOrbitRelation.completelyInteriorToOrbitOf
        planet := InnerPlanetRef.earth
        holds := true
        basis := "stated in the conclusions together with its Atira classification"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- All previously known Venus co-orbitals cross Earth's orbit. -/
def Rfab8e895211c606b : Record OrbitRelationFinding :=
  { value :=
      { subject := "previously known Venus co-orbital asteroids"
        ofEveryMember := true
        relation := PlanetOrbitRelation.crossesOrbitOf
        planet := InnerPlanetRef.earth
        holds := true
        basis := "attributed to their high eccentricities"
        provenance := "this paper, from the literature on known Venus co-orbitals" },
    intake := arXiv_2612_00135_intake }

/-- All previously known Venus co-orbitals cross Mercury's orbit. -/
def R5921fa2753fe5945 : Record OrbitRelationFinding :=
  { value :=
      { subject := "previously known Venus co-orbital asteroids"
        ofEveryMember := true
        relation := PlanetOrbitRelation.crossesOrbitOf
        planet := InnerPlanetRef.mercury
        holds := true
        basis := "attributed to their high eccentricities"
        provenance := "this paper, from the literature on known Venus co-orbitals" },
    intake := arXiv_2612_00135_intake }

/-- The current co-orbital configuration of the asteroid. -/
def R3ee5a82f4637ea25 : Record CoorbitalStateFinding :=
  { value :=
      { object := lo4Name
        planet := InnerPlanetRef.venus
        configuration := CoorbitalConfiguration.horseshoeQuasiSatellite
        when := "currently, around the reference epoch"
        method := cloneIntegration
        provenance := "this paper, numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Libration period of the resonant angle with Venus. -/
def R48b0fa95291843c4 : Record LibrationPeriodFinding :=
  { value :=
      { object := lo4Name
        angle := "resonant angle sigma, mean longitude of the asteroid minus that of Venus"
        period := { value := (350 : Rat), unit := ReportedTimeUnit.years, approximate := true }
        method := cloneIntegration
        provenance := "this paper, numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Forward persistence in the Venus co-orbital region. -/
def R83d9e7c3dc01c33c : Record CoorbitalPersistence :=
  { value :=
      { object := lo4Name
        direction := IntegrationDirection.future
        duration := { value := (250 : Rat), unit := ReportedTimeUnit.kyr, approximate := true }
        sense := ReportedBoundSense.atLeast
        criterion := "semi-major axis consistent with the Venus co-orbital region as defined in the paper"
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Backward persistence in the Venus co-orbital region. -/
def R9abe5b2018456bd7 : Record CoorbitalPersistence :=
  { value :=
      { object := lo4Name
        direction := IntegrationDirection.past
        duration := { value := (300 : Rat), unit := ReportedTimeUnit.kyr, approximate := false }
        sense := ReportedBoundSense.atLeast
        criterion := "semi-major axis consistent with the Venus co-orbital region as defined in the paper"
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Cited stability timescale of most other Venus co-orbitals. -/
def Rdecf0f754eb5170f : Record CitedStabilityTimescale :=
  { value :=
      { population := "other Venus co-orbital objects"
        quantifier := "most"
        shortest := YearsMagnitudeWord.hundreds
        longest := YearsMagnitudeWord.thousands
        provenance := "Carruba et al. 2025a, as cited by this paper" },
    intake := arXiv_2612_00135_intake }

/-- Epoch at which the clones approach an argument of perihelion of 90 deg. -/
def R64cfcb2011741e92 : Record EnsembleEpochFinding :=
  { value :=
      { ensemble := "orbital clones of the asteroid"
        event := "the clones approach the stated argument of perihelion"
        angleDeg := (90 : Rat)
        epoch := { value := (100 : Rat), unit := ReportedTimeUnit.kyr, approximate := true }
        direction := IntegrationDirection.future
        consequence := "node-crossing with the orbit of Venus can occur, so close approaches are possible"
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Share of clones with a small Venus MOID at that epoch. -/
def R18962c510a736ece : Record MoidFractionFinding :=
  { value :=
      { ensemble := "orbital clones of the asteroid"
        planet := InnerPlanetRef.venus
        epoch := { value := (100 : Rat), unit := ReportedTimeUnit.kyr, approximate := true }
        direction := IntegrationDirection.future
        moidThresholdAu := (0.01 : Rat)
        fractionBelow := { value := (40 : Rat), unit := "percent of clones", approximate := true }
        smallestPowerOfTenAu := (-6 : Int)
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Span of regular secular dynamics. -/
def R375e2c48b0721b63 : Record RegularDynamicsSpan :=
  { value :=
      { object := lo4Name
        pastKyr := (200 : Rat)
        futureKyr := (100 : Rat)
        beyond := "the dynamics significantly randomize and the orbital elements show a large dispersion"
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Share of clones still stable after one Myr. -/
def Rcb45a79f0798a246 : Record EnsembleFractionFinding :=
  { value :=
      { ensemble := "orbital clones of the asteroid"
        condition := "still stable, in context remaining in the Venus co-orbital region"
        fraction := { value := (70 : Rat), unit := "percent of clones", approximate := false }
        sense := ReportedBoundSense.over
        afterTime := { value := (1 : Rat), unit := ReportedTimeUnit.myr, approximate := false }
        direction := none
        method := cloneIntegration
        provenance := "this paper, long-term numerical simulation" },
    intake := arXiv_2612_00135_intake }

/-- Absolute magnitude of the asteroid. -/
def Rddd99039c08255fc : Record AbsoluteMagnitudeFinding :=
  { value :=
      { object := lo4Name
        magnitude := { value := (19.0 : Rat), unit := "mag", approximate := false }
        sigma := some (0.2 : Rat)
        method := "not stated in the paper"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- Absolute magnitude of (322756) 2001 CK32 as the paper states it. -/
def Rad0474ed1d77ea09 : Record AbsoluteMagnitudeFinding :=
  { value :=
      { object := ck32Name
        magnitude := { value := (19.2 : Rat), unit := "mag", approximate := true }
        sigma := none
        method := "not stated in the paper"
        provenance := "stated by this paper; source not given" },
    intake := arXiv_2612_00135_intake }

/-- All other known Venus co-orbitals are fainter than H of 20 mag. -/
def R7b9e149c72553538 : Record PopulationMagnitudeBound :=
  { value :=
      { population := "known Venus co-orbitals other than " ++ lo4Name ++ " and " ++ ck32Name
        boundMag := (20 : Rat)
        fainter := true
        provenance := "stated by this paper" },
    intake := arXiv_2612_00135_intake }

/-- Diameter of the asteroid under an assumed albedo. -/
def Rd86895502df15365 : Record AlbedoSizeEstimate :=
  { value :=
      { object := lo4Name
        diameter := { value := (600 : Rat), unit := "meters", approximate := true }
        fromAbsoluteMagnitude := (19.0 : Rat)
        assumedAlbedoPercent := (10 : Rat)
        albedoLabel := "moderate"
        method := "absolute magnitude converted to a diameter under the assumed albedo; the conversion relation is not printed"
        provenance := "this paper" },
    intake := arXiv_2612_00135_intake }

/-- Claim 1: Asteroid 2026 LO4 is the first known object that is co-orbital with Venus with a low to moderate eccentricity of 0.19, making it a rare Atira type asteroid that does not cross Earth's or Mercury's orbit.
    Stated as: its stated eccentricity is about 0.19; its fitted semi-major
    axis lies in the adopted Venus co-orbital region; its orbit is completely
    interior to Earth's (the paper's Atira definition); its fitted eccentricity
    is below the paper's Earth-crossing threshold; it crosses neither Earth's
    nor Mercury's orbit; and every previously known Venus co-orbital crosses
    both (so it is the first known one that does not).
    not stated: low to moderate: the paper gives no eccentricity range for this label.
    not stated: rare: the paper gives no frequency or test for rarity. -/
theorem arXiv_2612_00135_claim_1 :
    R8e70ff37361f6dc6.value.element = KeplerianElementKind.eccentricity ∧
    R8e70ff37361f6dc6.value.value.value = (0.19 : Rat) ∧
    R8e70ff37361f6dc6.value.value.approximate = true ∧
    R451140f6b6b174a0.value.element = KeplerianElementKind.semiMajorAxis ∧
    R62809b50453c66db.value.lowerAu ≤ R451140f6b6b174a0.value.value ∧
    R451140f6b6b174a0.value.value ≤ R62809b50453c66db.value.upperAu ∧
    R352588a83d419e2e.value.saysAtira = true ∧
    R1cdc5791bf9035f6.value.planet = InnerPlanetRef.earth ∧
    R5cba4ea8d98a6d4b.value.value < R1cdc5791bf9035f6.value.threshold ∧
    R38af06410fbf1687.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    R38af06410fbf1687.value.planet = InnerPlanetRef.earth ∧
    R38af06410fbf1687.value.holds = false ∧
    R4689169018f8cd7e.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    R4689169018f8cd7e.value.planet = InnerPlanetRef.mercury ∧
    R4689169018f8cd7e.value.holds = false ∧
    Rfab8e895211c606b.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    Rfab8e895211c606b.value.planet = InnerPlanetRef.earth ∧
    Rfab8e895211c606b.value.ofEveryMember = true ∧
    Rfab8e895211c606b.value.holds = true ∧
    R5921fa2753fe5945.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    R5921fa2753fe5945.value.planet = InnerPlanetRef.mercury ∧
    R5921fa2753fe5945.value.ofEveryMember = true ∧
    R5921fa2753fe5945.value.holds = true := by
  decide +kernel

/-- Claim 2: This is unlike the other known co-orbitals of Venus that all have high eccentricities and cross both Mercury's and Earth's orbit.
    Stated as: every previously known Venus co-orbital crosses Earth's and
    Mercury's orbits, while 2026 LO4 crosses neither.
    not stated: high: the paper prints no eccentricities of the other co-orbitals and no threshold for "high". -/
theorem arXiv_2612_00135_claim_2 :
    Rfab8e895211c606b.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    Rfab8e895211c606b.value.planet = InnerPlanetRef.earth ∧
    Rfab8e895211c606b.value.ofEveryMember = true ∧
    Rfab8e895211c606b.value.holds = true ∧
    R5921fa2753fe5945.value.relation = PlanetOrbitRelation.crossesOrbitOf ∧
    R5921fa2753fe5945.value.planet = InnerPlanetRef.mercury ∧
    R5921fa2753fe5945.value.ofEveryMember = true ∧
    R5921fa2753fe5945.value.holds = true ∧
    R38af06410fbf1687.value.planet = InnerPlanetRef.earth ∧
    R38af06410fbf1687.value.holds = false ∧
    R4689169018f8cd7e.value.planet = InnerPlanetRef.mercury ∧
    R4689169018f8cd7e.value.holds = false := by
  decide +kernel

/-- Claim 3: 2026 LO4 is in a horseshoe-quasi-satellite type orbit that has a libration resonance angle with Venus that takes about 350 years for each cycle.
    Stated as: its current configuration with Venus is horseshoe-quasi-satellite,
    and the libration period of its resonant angle is about 350 years. -/
theorem arXiv_2612_00135_claim_3 :
    R3ee5a82f4637ea25.value.planet = InnerPlanetRef.venus ∧
    R3ee5a82f4637ea25.value.configuration = CoorbitalConfiguration.horseshoeQuasiSatellite ∧
    R48b0fa95291843c4.value.period.unit = ReportedTimeUnit.years ∧
    R48b0fa95291843c4.value.period.value = (350 : Rat) ∧
    R48b0fa95291843c4.value.period.approximate = true := by
  decide +kernel

/-- Claim 4: The dynamical lifetime of 2026 LO4 in its current co-orbital configuration with Venus is over 250,000 years, which is longer than most other more eccentric Venus co-orbital asteroids.
    Read with "co-orbital configuration" as staying in the Venus co-orbital
    region (the criterion of the paper's simulations): forward it stays at
    least 250 kyr, i.e. 250000 years; with the past 300 kyr the span exceeds
    250000 years; and the forward span exceeds the ceiling of the cited
    timescale of most other Venus co-orbitals (hundreds to a few thousand
    years, below ten thousand years). -/
theorem arXiv_2612_00135_claim_4 :
    R83d9e7c3dc01c33c.value.direction = IntegrationDirection.future ∧
    R83d9e7c3dc01c33c.value.sense = ReportedBoundSense.atLeast ∧
    R83d9e7c3dc01c33c.value.duration.inYears = (250000 : Rat) ∧
    R9abe5b2018456bd7.value.direction = IntegrationDirection.past ∧
    (250000 : Rat) < R83d9e7c3dc01c33c.value.duration.inYears + R9abe5b2018456bd7.value.duration.inYears ∧
    Rdecf0f754eb5170f.value.longest.ceilingYears < R83d9e7c3dc01c33c.value.duration.inYears := by
  decide +kernel

/-- Claim 5: In a few 100 kyrs, when the argument of perihelion is near 90 deg, the orbital stability becomes less certain as close approaches to Venus are possible, but actual close encounters may not happen or be significant.
    Stated as: the clones approach an argument of perihelion of 90 deg at about
    100 kyr in the future; that is where the regular secular dynamics ends
    (randomization beyond); at that epoch a nonzero share (about 40%) of clones
    has a Venus MOID below 0.01 au; and the semi-major axis still stays in the
    co-orbital region past that epoch (to at least 250 kyr).
    not stated: a few: the paper gives the epoch as about 100 kyr and no test for "a few" hundred kyr. -/
theorem arXiv_2612_00135_claim_5 :
    R64cfcb2011741e92.value.angleDeg = (90 : Rat) ∧
    R64cfcb2011741e92.value.direction = IntegrationDirection.future ∧
    R64cfcb2011741e92.value.epoch.inYears = (100000 : Rat) ∧
    R64cfcb2011741e92.value.epoch.approximate = true ∧
    R375e2c48b0721b63.value.futureKyr * 1000 = R64cfcb2011741e92.value.epoch.inYears ∧
    R18962c510a736ece.value.planet = InnerPlanetRef.venus ∧
    R18962c510a736ece.value.epoch.inYears = R64cfcb2011741e92.value.epoch.inYears ∧
    R18962c510a736ece.value.moidThresholdAu = (0.01 : Rat) ∧
    (0 : Rat) < R18962c510a736ece.value.fractionBelow.value ∧
    R64cfcb2011741e92.value.epoch.inYears < R83d9e7c3dc01c33c.value.duration.inYears := by
  decide +kernel

/-- Claim 6: 2026 LO4 could be a stable Venus co-orbital for well over 1 Myr, as over 70 percent of clones are stable for this period of time.
    Stated as: over 70 percent of the clones are still stable after 1 Myr.
    not stated: well over: the paper gives no test for how far beyond 1 Myr counts as "well over". -/
theorem arXiv_2612_00135_claim_6 :
    Rcb45a79f0798a246.value.fraction.value = (70 : Rat) ∧
    Rcb45a79f0798a246.value.sense = ReportedBoundSense.over ∧
    Rcb45a79f0798a246.value.afterTime.inYears = (1000000 : Rat) := by
  decide +kernel

/-- Claim 7: With an absolute magnitude of 19.0 mags and assuming a moderate albedo, 2026 LO4 is about 600 meters in size.
    Stated as: H is 19.0 mag; the size estimate uses that H and an assumed
    albedo of 10 percent (the paper's "moderate"), giving about 600 meters. -/
theorem arXiv_2612_00135_claim_7 :
    Rddd99039c08255fc.value.magnitude.value = (19.0 : Rat) ∧
    Rd86895502df15365.value.fromAbsoluteMagnitude = Rddd99039c08255fc.value.magnitude.value ∧
    Rd86895502df15365.value.assumedAlbedoPercent = (10 : Rat) ∧
    Rd86895502df15365.value.diameter.value = (600 : Rat) ∧
    Rd86895502df15365.value.diameter.approximate = true := by
  decide +kernel

/-- Claim 8: Depending on the true albedo, 2026 LO4 could be the largest known Venus co-orbital, with only (322756) 2001 CK32 of similar size as all other Venus co-orbitals are likely significantly smaller.
    Stated by absolute magnitude (smaller H, larger at a common albedo): 2026
    LO4 has a smaller H than 2001 CK32, whose H is below the bound of 20 mag
    that all other known Venus co-orbitals are fainter than.
    not stated: similar: the paper gives no tolerance in magnitude or size for "similar".
    not stated: significantly: the paper gives no test for "significantly smaller". -/
theorem arXiv_2612_00135_claim_8 :
    Rddd99039c08255fc.value.magnitude.value < Rad0474ed1d77ea09.value.magnitude.value ∧
    Rad0474ed1d77ea09.value.magnitude.value < R7b9e149c72553538.value.boundMag ∧
    R7b9e149c72553538.value.fainter = true := by
  decide +kernel

end Organum
