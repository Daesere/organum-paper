import Organum.Core
import Organum.arXiv_2612_15932

namespace Organum

/-- how this file came in. -/
def arXiv_2612_01499_intake : Intake :=
  { source := "sha256:d73b5c05f7ffee623c17097ce1fae07963b25badb1a2a546e57e775a62e86af9", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- The blind recall of a moving-object linker on known objects that are
    linkable under a stated criterion: how many were linked, and how many of
    those also survived the vetoes. It differs from `WithinFactorCount`, which
    counts model predictions within a factor of measured values. Here the
    counts are of objects found by a search, and the record says how the
    sample was selected. -/
structure KnownObjectLinkingRecall where
  /-- the linker, its mode, and how it was run -/
  linker : String
  /-- what is counted and how an object near a tile edge is counted -/
  sample : String
  /-- the number of sky tiles searched -/
  tiles : Nat
  /-- lower end of the distance range of the counted objects, in au -/
  distanceLowAu : Rat
  /-- upper end of the distance range of the counted objects, in au -/
  distanceHighAu : Rat
  /-- the criterion that makes an object linkable -/
  linkability : String
  /-- true when the paper says the tiles and objects were selected by rules
      written before the linker ran on them -/
  selectedBeforeLinkerRan : Bool
  /-- the number of linkable objects (as counted in `sample`) -/
  linkable : Nat
  /-- the number of linkable objects linked blind -/
  linked : Nat
  /-- the number of linked objects that also pass the vetoes -/
  linkedAndSurviving : Nat
  /-- which vetoes were applied -/
  vetoes : String
  /-- where the values come from -/
  provenance : String

/-- The number of links that a linker forms, and that survive its vetoes, on
    control data built so that nothing real can link. It is reported over a
    stated control area. It differs from `KnownObjectLinkingRecall` by counting
    false links on a null sky instead of real objects found. -/
structure ControlFalseLinkCount where
  /-- the linker, its mode, and how it was run -/
  linker : String
  /-- how the control data were made from the real data -/
  control : String
  /-- the number of control runs -/
  controls : Nat
  /-- the number of tiles the controls were made from -/
  tiles : Nat
  /-- the total control area, in square degrees -/
  areaDeg2 : Rat
  /-- links formed in the controls before vetting -/
  linksFormed : Nat
  /-- links formed per square degree, as printed -/
  linksPerDeg2Stated : Rat
  /-- control links that survived the vetoes -/
  survivors : Nat
  /-- surviving control links per square degree, as printed -/
  survivorsPerDeg2Stated : Rat
  /-- true when the paper says no surviving control link has five or more nights -/
  noSurvivorWithFiveOrMoreNights : Bool
  /-- which vetoes were applied -/
  vetoes : String
  /-- where the values come from -/
  provenance : String

/-- The median fractional error of the semimajor axis of fitted orbits against
    reference orbits, for a stated set of arcs and a stated fitter. It differs
    from `ComparisonPercentStatistic`, whose statistic is a mean absolute
    relative error of a thermodynamic prediction. This one is a median, of
    orbital elements, and it is binned by arc. -/
structure OrbitAccuracyAgainstReference where
  /-- the objects and the data the orbits were fitted to -/
  objects : String
  /-- which arcs, or sub-arcs, the fits use -/
  arcs : String
  /-- the lower bound of the arc-length bin, in days, when the value is for a bin -/
  arcLowerDays : Option Rat
  /-- the orbit fitter -/
  fitter : String
  /-- the reference orbits compared with -/
  reference : String
  /-- the number of fits in the set -/
  fits : Nat
  /-- the median of |Δa|/a against the reference, in percent, as printed -/
  medianFracSemimajorAxisErrorPercent : Rat
  /-- where the value comes from -/
  provenance : String

/-- The result of extending one short orbital arc with detections found in
    archival images: what was added, whether the added points match the
    reference ephemeris within a stated tolerance, and how the semimajor-axis
    error changed. No library word describes an arc extension. -/
structure ArcExtensionResult where
  /-- the object -/
  object : String
  /-- its dynamical class -/
  objectClass : String
  /-- the stage of the package that extended the arc -/
  stage : String
  /-- the starting arc -/
  startArc : String
  /-- length of the starting arc, in days -/
  startArcDays : Rat
  /-- new nights added -/
  newNights : Nat
  /-- new points added -/
  newPoints : Nat
  /-- the tolerance, in arcseconds, against which the added points are compared
      with the reference ephemeris -/
  pointMatchToleranceArcsec : Rat
  /-- true when the paper says no added point lies farther than the tolerance
      from the reference ephemeris -/
  allNewPointsWithinTolerance : Bool
  /-- length of the extended arc, in days -/
  extendedArcDays : Rat
  /-- |Δa|/a against the reference before extension, in percent -/
  fracSemimajorErrorBeforePercent : Rat
  /-- |Δa|/a against the reference after extension, in percent -/
  fracSemimajorErrorAfterPercent : Rat
  /-- the reference orbit and ephemeris -/
  reference : String
  /-- where the values come from -/
  provenance : String

/-- Whether a named performance figure of a method has been measured, as the
    paper reports it. It records the state of a validation, not a value. No
    library word records whether a quantity has been measured. -/
structure ValidationMeasurementStatus where
  /-- the stage or method concerned -/
  stage : String
  /-- the quantity concerned, and on what data it would be measured -/
  quantity : String
  /-- true when the paper reports the quantity as measured with this code -/
  measuredWithThisCode : Bool
  /-- where the statement comes from -/
  provenance : String

/-- A whole-number count that the text writes as an exact number of thousands
    (e.g. "63,000"). It differs from `ScaledCount` (arXiv_2612_15932), whose
    scales are single units and millions, by having a thousands scale. -/
structure ThousandsCount where
  /-- the number of thousands as written -/
  thousands : Nat

/-- The count in single units. -/
def ThousandsCount.toUnits (c : ThousandsCount) : Nat := c.thousands * 1000

/-- A set of synthetic retrograde orbits and their prograde twins, injected
    into real catalogue rows to test a linking rule. Each twin matches its
    orbit in everything but the direction of motion. No library word
    describes an injection set. -/
structure TwinInjectionSet where
  /-- the rule and chain the injections were run through -/
  rule : String
  /-- the sky region and data -/
  region : String
  /-- the orbit ranges of the retrograde objects and how the twins are made -/
  orbits : String
  /-- the number of retrograde orbits injected -/
  retrogradeOrbits : ThousandsCount
  /-- the number of prograde twins injected -/
  progradeTwins : ThousandsCount
  /-- true when the paper says each twin has the same position, plane, a, e and
      heliocentric distance as its retrograde member, with opposite motion -/
  twinsMatchExceptDirection : Bool
  /-- the skies the injections were run on -/
  skies : String
  /-- where the values come from -/
  provenance : String

/-- A paired test of the recovery of retrograde objects against their
    prograde twins: the 2×2 counts of recovery outcomes over the twin pairs,
    the p-value, and the outcome of the decision as the paper reports it. The
    significance level of the decision is not printed. No library word
    describes a paired recovery test. -/
structure PairedTwinRecoveryTest where
  /-- which sky -/
  sky : String
  /-- the test -/
  test : String
  /-- which pairs enter the test -/
  pairSelection : String
  /-- pairs tested -/
  pairs : Nat
  /-- pairs in which both members were recovered -/
  both : Nat
  /-- pairs in which only the prograde twin was recovered -/
  twinOnly : Nat
  /-- pairs in which only the retrograde member was recovered -/
  retrogradeOnly : Nat
  /-- pairs in which neither was recovered -/
  neither : Nat
  /-- the p-value as printed -/
  pValue : Rat
  /-- the outcome of the pre-registered decision as the paper reports it:
      true if a retrograde loss was found -/
  reportedRetrogradeLoss : Bool

/-- The recall of retrograde injections against their twins over all
    discoverable injections, with the retrograde recall reweighted to the
    twins' distribution of nights. It differs from `PairedTwinRecoveryTest` by
    comparing marginal recall fractions, not paired outcomes. -/
structure ReweightedRecallComparison where
  /-- which injections are counted -/
  sample : String
  /-- retrograde objects recovered -/
  retrogradeRecovered : Nat
  /-- discoverable retrograde objects -/
  retrogradeDiscoverable : Nat
  /-- twins recovered -/
  twinsRecovered : Nat
  /-- discoverable twins -/
  twinsDiscoverable : Nat
  /-- twin recall, in percent, as printed -/
  twinRecallPercent : Rat
  /-- retrograde recall reweighted to the twins' distribution of nights, in percent -/
  retrogradeReweightedRecallPercent : Rat
  /-- the stated separation of the two recalls, in standard deviations -/
  statedSeparationSigma : Rat
  /-- true when the separation is marked as approximate ("about") -/
  separationApproximate : Bool
  /-- true when the paper marks the separation with its estimate mark -/
  separationMarkedEstimate : Bool

/-- Blind linking recall of the offline validation on designated objects. -/
def Ra908e23e484513a9 : Record KnownObjectLinkingRecall :=
  { value :=
      { linker := "single-season linker of this package, tno mode, run offline on stored catalogue fixtures",
        sample := "linkable object-tile pairs of designated objects; an object near a tile edge is tested in each tile it falls in",
        tiles := 14,
        distanceLowAu := (25 : Rat),
        distanceHighAu := (96 : Rat),
        linkability := "a single-night catalogue object within 2 arcsec of the JPL position on at least four nights, three of them within 40 days",
        selectedBeforeLinkerRan := true,
        linkable := 18,
        linked := 15,
        linkedAndSurviving := 9,
        vetoes := "the offline vetoes; the static veto, which needs a service query per detection, is not part of the offline run",
        provenance := "this paper, offline validation from public NOIRLab Source Catalog fixtures with JPL Horizons truth" },
    intake := arXiv_2612_01499_intake }

/-- False links surviving in the rotated controls of the offline validation. -/
def Rbfa552c04fa76cc2 : Record ControlFalseLinkCount :=
  { value :=
      { linker := "single-season linker of this package, tno mode, run offline on stored catalogue fixtures",
        control := "every night's single-night objects rotated about the tile centre by their own random angle; the exposure table is not rotated",
        controls := 42,
        tiles := 14,
        areaDeg2 := (40.6 : Rat),
        linksFormed := 2760,
        linksPerDeg2Stated := (68.0 : Rat),
        survivors := 12,
        survivorsPerDeg2Stated := (0.30 : Rat),
        noSurvivorWithFiveOrMoreNights := true,
        vetoes := "the offline vetoes; the static veto, which needs a service query per detection, is not part of the offline run",
        provenance := "this paper, offline validation from public NOIRLab Source Catalog fixtures" },
    intake := arXiv_2612_01499_intake }

/-- Median semimajor-axis error against JPL for the longest arc-length bin. -/
def R77f51f1e1178614d : Record OrbitAccuracyAgainstReference :=
  { value :=
      { objects := "designated objects with multi-year arcs, fitted to their NOIRLab Source Catalog detections only, astrometric sigma fifteen hundredths of an arcsecond, mid-exposure times",
        arcs := "sub-arcs longer than 1100 days",
        arcLowerDays := some (1100 : Rat),
        fitter := "this package's internal barycentric two-body fit",
        reference := "JPL Horizons elements at the same epoch",
        fits := 11,
        medianFracSemimajorAxisErrorPercent := (0.01 : Rat),
        provenance := "this paper, offline validation" },
    intake := arXiv_2612_01499_intake }

/-- Median semimajor-axis error against JPL of the internal fit on the full arcs. -/
def R0db231c221d89b4c : Record OrbitAccuracyAgainstReference :=
  { value :=
      { objects := "the orbit-validation objects, fitted to their NOIRLab Source Catalog detections only",
        arcs := "the full multi-year arcs",
        arcLowerDays := none,
        fitter := "this package's internal barycentric two-body fit, the value from which the median falls when Find_Orb is used",
        reference := "JPL elements",
        fits := 11,
        medianFracSemimajorAxisErrorPercent := (0.012 : Rat),
        provenance := "this paper, calibration of the declared uncertainty" },
    intake := arXiv_2612_01499_intake }

/-- The arc-extension benchmark on the Centaur 2015 BH518. -/
def Rdb3a168801fcbb06 : Record ArcExtensionResult :=
  { value :=
      { object := "2015 BH518",
        objectClass := "Centaur",
        stage := "the arc-extension command extend, stacking along orbit clones on archival images against control tracks",
        startArc := "a four-night arc of NOIRLab Source Catalog rows",
        startArcDays := (27 : Rat),
        newNights := 10,
        newPoints := 11,
        pointMatchToleranceArcsec := (1 : Rat),
        allNewPointsWithinTolerance := true,
        extendedArcDays := (1067 : Rat),
        fracSemimajorErrorBeforePercent := (2.0 : Rat),
        fracSemimajorErrorAfterPercent := (0.006 : Rat),
        reference := "JPL",
        provenance := "this paper, offline validation benchmark" },
    intake := arXiv_2612_01499_intake }

/-- Whether the false-positive rate of the arc extension on control arcs has been measured. -/
def Re3356275ef191f6d : Record ValidationMeasurementStatus :=
  { value :=
      { stage := "the arc-extension command extend and its consistent verdict",
        quantity := "how often it returns consistent on control arcs: real short arcs of designated objects with shifted epochs and mirrored motion",
        measuredWithThisCode := false,
        provenance := "this paper" },
    intake := arXiv_2612_01499_intake }

/-- The retrograde and prograde-twin injections through the frozen multi-year chain. -/
def Ra286f32a282a79db : Record TwinInjectionSet :=
  { value :=
      { rule := "the survey's frozen multi-year chain (seeds, catalogue and growth under rule A2), unchanged",
        region := "real catalogue rows of one block of 140 tiles, RA 300 to 330 deg, Dec -20 to -10 deg",
        orbits := "retrograde: inclination 100 to 170 deg, a 10 to 60 au, e 0 to 0.5; twins: same position, plane, a, e and heliocentric distance, opposite motion (inclination 180 deg minus i)",
        retrogradeOrbits := { thousands := 63 },
        progradeTwins := { thousands := 63 },
        twinsMatchExceptDirection := true,
        skies := "the real sky and a shifted sky",
        provenance := "this paper, measured with the survey's frozen code on its own data" },
    intake := arXiv_2612_01499_intake }

/-- The pre-registered McNemar test of retrograde loss on the real sky. -/
def R47ed8bceb41ae503 : Record PairedTwinRecoveryTest :=
  { value :=
      { sky := "real",
        test := "McNemar test, pre-registered decision",
        pairSelection := "twin pairs in which both members were discoverable at 25 to 80 au",
        pairs := 396, both := 90, twinOnly := 97, retrogradeOnly := 85, neither := 124,
        pValue := (0.42 : Rat),
        reportedRetrogradeLoss := false },
    intake := arXiv_2612_01499_intake }

/-- The pre-registered McNemar test of retrograde loss on the shifted sky. -/
def R8bf72c54f091fc2f : Record PairedTwinRecoveryTest :=
  { value :=
      { sky := "shifted",
        test := "McNemar test, pre-registered decision",
        pairSelection := "twin pairs in which both members were discoverable at 25 to 80 au",
        pairs := 396, both := 88, twinOnly := 98, retrogradeOnly := 87, neither := 123,
        pValue := (0.46 : Rat),
        reportedRetrogradeLoss := false },
    intake := arXiv_2612_01499_intake }

/-- Marginal and reweighted recall of retrograde injections against their twins. -/
def Recbc9fd49002db6c : Record ReweightedRecallComparison :=
  { value :=
      { sample := "all discoverable injections in the block, real sky",
        retrogradeRecovered := 565,
        retrogradeDiscoverable := 1465,
        twinsRecovered := 728,
        twinsDiscoverable := 1596,
        twinRecallPercent := (45.6 : Rat),
        retrogradeReweightedRecallPercent := (43.5 : Rat),
        statedSeparationSigma := (1 : Rat),
        separationApproximate := true,
        separationMarkedEstimate := true },
    intake := arXiv_2612_01499_intake }

/-- Claim 1: On designated objects in 14 public tiles chosen before the linker ran, it links 15 of 18 linkable trans-Neptunian objects at 25-96 au, 9 of which also pass the offline vetoes

    The paper counts object-tile pairs. Two objects lie in two tiles each, so
    the 18 are pairs. The tiles and objects were selected by rules written
    before the linker ran. -/
theorem arXiv_2612_01499_claim_1 :
    Ra908e23e484513a9.value.tiles = 14 ∧
    Ra908e23e484513a9.value.selectedBeforeLinkerRan = true ∧
    Ra908e23e484513a9.value.linkable = 18 ∧
    Ra908e23e484513a9.value.linked = 15 ∧
    Ra908e23e484513a9.value.linkedAndSurviving = 9 ∧
    Ra908e23e484513a9.value.distanceLowAu = (25 : Rat) ∧
    Ra908e23e484513a9.value.distanceHighAu = (96 : Rat) := by
  decide +kernel

/-- Claim 2: in rotated controls covering 40.6 deg^2, 0.30 false links per deg^2 survive, none with five or more nights

    The printed rate is 0.30 per square degree. The survivor count divided by
    the control area rounds to it at two decimals. No survivor has five or more
    nights. -/
theorem arXiv_2612_01499_claim_2 :
    Rbfa552c04fa76cc2.value.areaDeg2 = (40.6 : Rat) ∧
    Rbfa552c04fa76cc2.value.survivorsPerDeg2Stated = (0.30 : Rat) ∧
    WithinHalfUnit ((Rbfa552c04fa76cc2.value.survivors : Rat) / Rbfa552c04fa76cc2.value.areaDeg2)
      (0.30 : Rat) (1 / 100) ∧
    Rbfa552c04fa76cc2.value.noSurvivorWithFiveOrMoreNights = true := by
  decide +kernel

/-- Claim 3: Orbits from multi-year archival arcs agree with JPL to a median |da|/a of 0.01%

    The claim is proved under two readings.
    (a) "Multi-year arcs" is the arc-length bin above 1100 days, whose
    tabulated median is 0.01 percent.
    (b) "Multi-year arcs" is the full arcs of the internal fit, whose median is
    given in the text as 0.012 percent; that value rounds to 0.01 at two
    decimals. -/
theorem arXiv_2612_01499_claim_3 :
    R77f51f1e1178614d.value.arcLowerDays = some (1100 : Rat) ∧
    R77f51f1e1178614d.value.medianFracSemimajorAxisErrorPercent = (0.01 : Rat) ∧
    WithinHalfUnit R0db231c221d89b4c.value.medianFracSemimajorAxisErrorPercent
      (0.01 : Rat) (1 / 100) := by
  decide +kernel

/-- Claim 4: From a 27-day arc of the Centaur 2015 BH518, the arc-extension stage adds 10 nights with no false point and brings |da|/a from 2.0% to 0.006%

    "No false point" is read through the paper's own match test: no added point
    lies more than 1 arcsec from JPL. The paper treats a point within 1 arcsec
    of JPL as real, even when its rules rejected it. -/
theorem arXiv_2612_01499_claim_4 :
    Rdb3a168801fcbb06.value.objectClass = "Centaur" ∧
    Rdb3a168801fcbb06.value.startArcDays = (27 : Rat) ∧
    Rdb3a168801fcbb06.value.newNights = 10 ∧
    Rdb3a168801fcbb06.value.allNewPointsWithinTolerance = true ∧
    Rdb3a168801fcbb06.value.fracSemimajorErrorBeforePercent = (2.0 : Rat) ∧
    Rdb3a168801fcbb06.value.fracSemimajorErrorAfterPercent = (0.006 : Rat) := by
  decide +kernel

/-- Claim 5: its false-positive rate on control arcs is not yet measured -/
theorem arXiv_2612_01499_claim_5 :
    Re3356275ef191f6d.value.measuredWithThisCode = false := by
  decide +kernel

/-- Claim 6: In 126,000 injected orbits the multi-year rule recovers retrograde objects as often as their prograde twins at equal sky coverage

    "As often as ... at equal sky coverage" is read through the paper's
    pre-registered test. The test compares twin pairs that differ only in the
    direction of motion, with both members discoverable. The pre-registered
    McNemar decision is reported as finding no retrograde loss on the real sky
    and on the shifted sky. The significance level of that decision is not
    printed, so the reported outcome is used. The marginal and reweighted
    recalls are recorded separately and are not part of this statement. -/
theorem arXiv_2612_01499_claim_6 :
    Ra286f32a282a79db.value.retrogradeOrbits.toUnits +
      Ra286f32a282a79db.value.progradeTwins.toUnits = 126000 ∧
    Ra286f32a282a79db.value.twinsMatchExceptDirection = true ∧
    R47ed8bceb41ae503.value.reportedRetrogradeLoss = false ∧
    R8bf72c54f091fc2f.value.reportedRetrogradeLoss = false := by
  decide +kernel

end Organum
