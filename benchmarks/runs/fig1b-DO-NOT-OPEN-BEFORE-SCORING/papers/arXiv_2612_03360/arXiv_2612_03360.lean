import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_03360_intake : Intake :=
  { source := "sha256:78289a2c099ca961dc6242e73e94cf234f38faf1bbddcdd716f527c4cf7cb812", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-- How an orbit of a lunar orbit-design study was propagated or evaluated. -/
inductive LunarOrbitPropagator where
  /-- the doubly averaged (slow) model: lunar zonal terms and the month-averaged Earth -/
  | reducedSlowModel
  /-- a model averaged over the mean anomaly only, keeping the lunar rotation and the tesseral terms -/
  | singleAveragedModel
  /-- full-force numerical propagation in GMAT (gravity field, Earth, Sun, radiation pressure) -/
  | gmatFullForce
  deriving DecidableEq

/-- Branch of the near-polar zero line of the frozen-center coordinate η_c of a low lunar
orbit: the branch near 76°–78° (low) or the one near 83°–85° (high) in mean inclination. -/
inductive FrozenCenterZeroBranch where
  /-- the low-inclination zero of η_c -/
  | lowInclination
  /-- the high-inclination zero of η_c -/
  | highInclination
  deriving DecidableEq

/-- A low lunar orbit as labeled in an orbit-design study: nominal mean perilune and apolune
altitudes (km), initial inclination to the lunar equator of date (deg) and insertion phase ψ₀,
the node measured from the Moon-fixed prime meridian (deg), when stated. -/
structure LunarOrbitLabel where
  /-- nominal mean perilune altitude, km -/
  perilunKm : Nat
  /-- nominal mean apolune altitude, km -/
  apoluneKm : Nat
  /-- initial inclination to the lunar equator of date, deg -/
  initialInclinationDeg : Rat
  /-- insertion phase ψ₀, deg; `none` when not stated -/
  insertionPhaseDeg : Option Nat

/-- One point of a zero line of the frozen center: the mean inclination (deg) at which the
signed frozen-center coordinate η_c vanishes, for a given mean altitude a − R_M (km). -/
structure FrozenCenterZeroPoint where
  /-- mean altitude a − R_M, km -/
  meanAltitudeKm : Nat
  /-- mean inclination at which η_c = 0, deg -/
  meanInclinationDeg : Rat

/-- A zero line of the frozen center computed numerically with a stated model, for one branch. -/
structure FrozenCenterZeroLine where
  /-- the model that produced the zeros -/
  model : LunarOrbitPropagator
  /-- description of the model -/
  modelDescription : String
  /-- insertion phase at which the slow model was evaluated, deg -/
  insertionPhaseDeg : Nat
  /-- which branch the points belong to -/
  branch : FrozenCenterZeroBranch
  /-- the zeros against mean altitude -/
  points : List FrozenCenterZeroPoint

/-- Agreement between the zeros of a closed-form frozen-center expression and a numerically
computed zero line: the largest reported difference in inclination (deg). -/
structure ZeroLineAgreement where
  /-- what the closed form is -/
  closedForm : String
  /-- what it was compared with -/
  comparedWith : String
  /-- largest difference of the zeros, deg -/
  maxDifferenceDeg : Rat

/-- Lowest altitudes (km) at which the prescribed latitudes of each hemisphere are crossed
over a whole mission by one orbit: the range over latitudes of the lowest crossing altitude,
north and south. -/
structure HemisphereLowestCrossings where
  /-- the orbit -/
  orbit : LunarOrbitLabel
  /-- how the trajectory was obtained; `none` when not stated in the passage -/
  propagator : Option LunarOrbitPropagator
  /-- latitude range over which the lowest crossings are taken, deg; `none` when not stated -/
  latitudesDeg : Option (Nat × Nat)
  /-- range over northern latitudes of the lowest crossing altitude, km -/
  northLowestKm : Rat × Rat
  /-- range over southern latitudes of the lowest crossing altitude, km -/
  southLowestKm : Rat × Rat

/-- Lowest hemispheric crossings together with the stated largest difference between the
two hemispheres (km). -/
structure HemisphereComparison where
  /-- the crossings -/
  crossings : HemisphereLowestCrossings
  /-- stated largest difference between the hemispheres, km -/
  maxDifferenceKm : Rat
  /-- whether the paper qualifies the difference with "about" -/
  statedAsAbout : Bool

/-- Outcome of checking the closed-form lower bound on the lowest altitude and upper bound on
the number of covered cells against a set of propagated orbits. -/
structure BoundValidation where
  /-- the inclination at which the frozen center was evaluated for the bounds -/
  frozenCenterAt : String
  /-- the propagator of the runs -/
  propagator : LunarOrbitPropagator
  /-- number of runs checked -/
  runs : Nat
  /-- runs in which the lower bound on the lowest altitude failed -/
  lowerBoundExceptions : Nat
  /-- runs in which the upper bound on the coverage failed -/
  coverageBoundExceptions : Nat
  /-- range of propagated lowest altitude minus the lower bound, km -/
  lowerBoundSlackKm : Rat × Rat

/-- One run of a blind test of an orbit-design procedure on a new altitude shell: the shell,
the orbit, whether the procedure chose it (rather than being an off-design control), and the
latitude–altitude cells crossed in GMAT out of the cells of the shell. -/
structure BlindTestRun where
  /-- the altitude shell (bottom, top), km -/
  shellKm : Nat × Nat
  /-- the orbit -/
  orbit : LunarOrbitLabel
  /-- true for an orbit placed by the procedure, false for a control -/
  chosenByProcedure : Bool
  /-- latitude–altitude cells crossed in GMAT -/
  gmatCellsCrossed : Nat
  /-- latitude–altitude cells of the shell -/
  shellCells : Nat

/-- Which parts of the lunar force model a propagation kept. -/
inductive LunarFieldVariant where
  /-- the full model -/
  | fullModel
  /-- the tesseral harmonics removed -/
  | noTesseralHarmonics
  /-- the Earth removed -/
  | noEarth
  /-- the tesseral harmonics of order 1 alone -/
  | orderOneTesseralOnly
  /-- the tesseral harmonics of degree at most 3 alone -/
  | lowDegreeTesseralOnly
  deriving DecidableEq

/-- The near/far offset D (km) found with one force-model variant. -/
structure NearFarOffsetResult where
  /-- the force-model variant -/
  variant : LunarFieldVariant
  /-- D, km -/
  offsetKm : Rat

/-- Near/far offset of a lunar orbit: the mean lowest crossing altitude over a far-side
longitude sector minus that over a near-side sector, in a latitude band; positive means the
orbit is lower on the near side. Unlike a hemispheric offset it compares longitudes. -/
structure NearFarOffsetStudy where
  /-- the run -/
  run : String
  /-- far-side longitude sector, deg -/
  farLongitudesDeg : Nat × Nat
  /-- near-side longitude sector, deg -/
  nearLongitudesDeg : Nat × Nat
  /-- latitude band |φ|, deg -/
  latitudeBandDeg : Nat × Nat
  /-- D for each force-model variant -/
  results : List NearFarOffsetResult

/-- The near/far offset D (km) at one initial inclination, computed from the Fourier series of
the monthly forced eccentricity alone, with the propagated D when stated. -/
structure ForcedTermOffsetPoint where
  /-- initial inclination, deg -/
  initialInclinationDeg : Rat
  /-- D from the forced term without propagation, km -/
  forcedTermKm : Rat
  /-- D from propagation, km; `none` when not stated -/
  propagatedKm : Option Rat

/-- A design for an altitude shell evaluated for coverage at all longitudes: GMAT coverage
of latitude–altitude cells and of latitude–altitude–longitude cells, GMAT lowest altitude,
model lowest-altitude range under an inclination error, and a hemispheric altitude offset. -/
structure LongitudeCoverageDesign where
  /-- design label -/
  label : String
  /-- the shell (bottom, top), km -/
  shellKm : Nat × Nat
  /-- the orbit -/
  orbit : LunarOrbitLabel
  /-- mean inclination, deg -/
  meanInclinationDeg : Rat
  /-- the zero-line branch the paper places the design on -/
  branch : FrozenCenterZeroBranch
  /-- latitude–altitude cells crossed in GMAT -/
  latAltCellsCrossedGmat : Nat
  /-- latitude–altitude–longitude cells crossed in GMAT, percent -/
  lonCoveragePercentGmat : Rat
  /-- lowest altitude in GMAT, km -/
  lowestAltitudeKmGmat : Rat
  /-- range of the model lowest altitude over an inclination error of plus or minus a quarter degree, km -/
  lowestAltitudeUnderInclErrorKmModel : Rat × Rat
  /-- latitude band of the hemispheric offset, deg -/
  hemisphereLatitudesDeg : Nat × Nat
  /-- by how much the southern lowest crossings are lower than the northern, km -/
  southLowerByKm : Rat
  /-- where the hemispheric offset comes from -/
  southLowerBySource : LunarOrbitPropagator
  /-- whether the paper qualifies the offset with "about" -/
  southLowerByStatedAsAbout : Bool

/-- Sensitivity of the lowest altitude to the inclination on the two zero-line branches
(km per degree), with sample points (inclination deg, lowest altitude km) on the high branch. -/
structure InclinationMarginSlope where
  /-- fall of the lowest altitude per degree on the high branch, km/deg -/
  highBranchFallKmPerDeg : Rat
  /-- rise of the lowest altitude per degree on the low branch, km/deg -/
  lowBranchRiseKmPerDeg : Rat
  /-- whether the paper qualifies the slopes with "about" -/
  statedAsAbout : Bool
  /-- sample points of the high-branch design -/
  highBranchExample : List (Rat × Rat)

/-- The low-inclination zero line of the frozen center against mean altitude, reduced slow model. -/
def R11ec4d93c6e2c146 : Record FrozenCenterZeroLine :=
  { value :=
      { model := .reducedSlowModel
        modelDescription := "reduced slow model: lunar zonal terms and the month-averaged Earth, against mean inclination"
        insertionPhaseDeg := 90
        branch := .lowInclination
        points := [⟨105, 76.3⟩, ⟨130, 76.3⟩, ⟨155, 76.5⟩, ⟨180, 76.8⟩, ⟨205, 77.3⟩, ⟨230, 78.0⟩] }
    intake := arXiv_2612_03360_intake }

/-- Agreement of the closed-form zeros (the root of the odd zonal sum) with the numerical zero line. -/
def Redb6a87b85ef4184 : Record ZeroLineAgreement :=
  { value :=
      { closedForm := "zeros of the closed-form frozen center, where the odd zonal sum changes sign, independent of the even terms and the Earth"
        comparedWith := "numerical zero line of the reduced slow model at all computed mean altitudes"
        maxDifferenceDeg := 0.02 }
    intake := arXiv_2612_03360_intake }

/-- Lowest crossings by hemisphere of the recommended orbit W, direct detection in GMAT. -/
def R74a0f250a9f3fd33 : Record HemisphereComparison :=
  { value :=
      { crossings :=
          { orbit := ⟨60, 200, 76.5, some 180⟩
            propagator := some .gmatFullForce
            latitudesDeg := some (20, 70)
            northLowestKm := (41.7, 49.8)
            southLowestKm := (38.2, 56.0) }
        maxDifferenceKm := 6
        statedAsAbout := true }
    intake := arXiv_2612_03360_intake }

/-- Lowest crossings by hemisphere of the orbit at the high inclination of the companion paper. -/
def R89a8b76e9e723024 : Record HemisphereLowestCrossings :=
  { value :=
      { orbit := ⟨60, 200, 80.5, some 0⟩
        propagator := none
        latitudesDeg := none
        northLowestKm := (52, 67)
        southLowestKm := (89, 124) }
    intake := arXiv_2612_03360_intake }

/-- Check of both closed-form bounds on the model runs, frozen center at the mean inclination. -/
def R921d13fc6b712f64 : Record BoundValidation :=
  { value :=
      { frozenCenterAt := "mean inclination"
        propagator := .singleAveragedModel
        runs := 112
        lowerBoundExceptions := 0
        coverageBoundExceptions := 0
        lowerBoundSlackKm := (4.0, 19.7) }
    intake := arXiv_2612_03360_intake }

/-- Check of both closed-form bounds on the GMAT runs, frozen center at the mean inclination. -/
def Rbab0a724f0d1e314 : Record BoundValidation :=
  { value :=
      { frozenCenterAt := "mean inclination"
        propagator := .gmatFullForce
        runs := 21
        lowerBoundExceptions := 0
        coverageBoundExceptions := 0
        lowerBoundSlackKm := (2.6, 17.2) }
    intake := arXiv_2612_03360_intake }

/-- The blind-test runs on new shells, with GMAT cells crossed out of the shell's cells. -/
def R1b3255a751e18eb1 : Record (List BlindTestRun) :=
  { value :=
      [ ⟨(80, 250), ⟨90, 250, 76.68, some 0⟩, true, 374, 374⟩,
        ⟨(80, 250), ⟨90, 250, 76.68, some 180⟩, true, 374, 374⟩,
        ⟨(100, 300), ⟨110, 300, 77.28, some 0⟩, true, 440, 440⟩,
        ⟨(100, 300), ⟨110, 300, 77.28, some 180⟩, true, 440, 440⟩,
        ⟨(150, 350), ⟨160, 350, 79.05, some 0⟩, true, 440, 440⟩,
        ⟨(150, 350), ⟨160, 350, 79.05, some 180⟩, true, 440, 440⟩,
        ⟨(80, 250), ⟨90, 250, 80.5, some 0⟩, false, 333, 374⟩,
        ⟨(100, 300), ⟨110, 300, 80.5, some 0⟩, false, 427, 440⟩ ]
    intake := arXiv_2612_03360_intake }

/-- Near/far offset of W with parts of the field removed. -/
def R846f28e7d3573f5c : Record NearFarOffsetStudy :=
  { value :=
      { run := "W1"
        farLongitudesDeg := (150, 210)
        nearLongitudesDeg := (330, 30)
        latitudeBandDeg := (20, 45)
        results :=
          [ ⟨.fullModel, 34.4⟩,
            ⟨.noTesseralHarmonics, -0.1⟩,
            ⟨.noEarth, 34.3⟩,
            ⟨.orderOneTesseralOnly, 34.0⟩,
            ⟨.lowDegreeTesseralOnly, 21.5⟩ ] }
    intake := arXiv_2612_03360_intake }

/-- Near/far offset from the forced term alone against the inclination, with propagated values. -/
def R2fdc0e8e56a79a85 : Record (List ForcedTermOffsetPoint) :=
  { value :=
      [ ⟨76.5, 34.6, some 34.4⟩,
        ⟨84, 22.5, some 21.0⟩,
        ⟨88, 8.0, none⟩,
        ⟨90, 0, none⟩ ]
    intake := arXiv_2612_03360_intake }

/-- High-branch design (a) for longitude coverage. -/
def R0fe1d457d104465c : Record LongitudeCoverageDesign :=
  { value :=
      { label := "(a)"
        shellKm := (50, 200)
        orbit := ⟨50, 205, 84.25, some 180⟩
        meanInclinationDeg := 83.6
        branch := .highInclination
        latAltCellsCrossedGmat := 330
        lonCoveragePercentGmat := 99.8
        lowestAltitudeKmGmat := 30.3
        lowestAltitudeUnderInclErrorKmModel := (25.8, 36.8)
        hemisphereLatitudesDeg := (20, 45)
        southLowerByKm := 6
        southLowerBySource := .singleAveragedModel
        southLowerByStatedAsAbout := true }
    intake := arXiv_2612_03360_intake }

/-- High-branch design (b) for longitude coverage. -/
def Rebb47561a6fa6242 : Record LongitudeCoverageDesign :=
  { value :=
      { label := "(b)"
        shellKm := (50, 200)
        orbit := ⟨55, 205, 84.25, some 180⟩
        meanInclinationDeg := 83.6
        branch := .highInclination
        latAltCellsCrossedGmat := 330
        lonCoveragePercentGmat := 98.5
        lowestAltitudeKmGmat := 35.1
        lowestAltitudeUnderInclErrorKmModel := (30.7, 41.2)
        hemisphereLatitudesDeg := (20, 45)
        southLowerByKm := 6
        southLowerBySource := .singleAveragedModel
        southLowerByStatedAsAbout := true }
    intake := arXiv_2612_03360_intake }

/-- The recommended low-branch design (c), the orbit W. -/
def R481d41c59fae418d : Record LongitudeCoverageDesign :=
  { value :=
      { label := "(c)"
        shellKm := (50, 200)
        orbit := ⟨60, 200, 76.5, some 180⟩
        meanInclinationDeg := 75.9
        branch := .lowInclination
        latAltCellsCrossedGmat := 330
        lonCoveragePercentGmat := 91.8
        lowestAltitudeKmGmat := 37.8
        lowestAltitudeUnderInclErrorKmModel := (34.5, 41.3)
        hemisphereLatitudesDeg := (20, 45)
        southLowerByKm := 3
        southLowerBySource := .gmatFullForce
        southLowerByStatedAsAbout := false }
    intake := arXiv_2612_03360_intake }

/-- Sensitivity of the lowest altitude to the inclination on the high and low branches. -/
def R11e6c6405893e4f5 : Record InclinationMarginSlope :=
  { value :=
      { highBranchFallKmPerDeg := 22
        lowBranchRiseKmPerDeg := 14
        statedAsAbout := true
        highBranchExample := [(84.0, 36.8), (84.5, 25.8)] }
    intake := arXiv_2612_03360_intake }

/-- the three designs evaluated at all longitudes in GMAT. -/
private def arXiv_2612_03360_designs : List LongitudeCoverageDesign :=
  [R0fe1d457d104465c.value, Rebb47561a6fa6242.value, R481d41c59fae418d.value]

/-- Claim 1: The frozen center vanishes on a zero line, the root of a single sum over the odd zonal terms, which moves from $76.3^\circ$ at a mean altitude of 130 km to $78.0^\circ$ at 230 km

Stated as: the numerical low-inclination zero of η_c is at 76.3° for a mean altitude of
130 km and at 78.0° for 230 km, and the zeros of the closed form (the root of the odd zonal
sum) agree with this numerical line within 0.02°. -/
theorem arXiv_2612_03360_claim_1 :
    (∃ p ∈ R11ec4d93c6e2c146.value.points,
        p.meanAltitudeKm = 130 ∧ p.meanInclinationDeg = 76.3) ∧
    (∃ p ∈ R11ec4d93c6e2c146.value.points,
        p.meanAltitudeKm = 230 ∧ p.meanInclinationDeg = 78.0) ∧
    Redb6a87b85ef4184.value.maxDifferenceDeg ≤ 0.02 := by
  decide +kernel

/-- Claim 2: choosing the mean inclination slightly below it ($0.4^\circ$-$0.9^\circ$ in the tests) removes most of the hemispheric asymmetry

Stated as: the recommended orbit, whose mean altitude is 130 km, has a mean inclination
between 0.4° and 0.9° below the 130-km zero, and its largest hemispheric difference in the
lowest crossings (GMAT) is less than half of the smallest per-latitude difference implied
at 80.5° (southern lowest crossings at least 89 km, northern at most 67 km). "Most" is read
as "more than half". -/
theorem arXiv_2612_03360_claim_2 :
    (∃ p ∈ R11ec4d93c6e2c146.value.points,
        (R481d41c59fae418d.value.orbit.perilunKm + R481d41c59fae418d.value.orbit.apoluneKm) / 2
          = p.meanAltitudeKm ∧
        0.4 ≤ p.meanInclinationDeg - R481d41c59fae418d.value.meanInclinationDeg ∧
        p.meanInclinationDeg - R481d41c59fae418d.value.meanInclinationDeg ≤ 0.9) ∧
    2 * R74a0f250a9f3fd33.value.maxDifferenceKm <
      R89a8b76e9e723024.value.southLowestKm.1 - R89a8b76e9e723024.value.northLowestKm.2 := by
  decide +kernel

/-- Claim 3: These estimates held in all 112 model orbits and twenty-one GMAT runs

Stated for the two closed-form bounds (lower bound on the lowest altitude, upper bound on the
coverage), which the paper reports checked on these sets; the circulation test and the
necessary condition are reported only on subsets (102 and 24 runs). -/
theorem arXiv_2612_03360_claim_3 :
    R921d13fc6b712f64.value.propagator = LunarOrbitPropagator.singleAveragedModel ∧
    R921d13fc6b712f64.value.runs = 112 ∧
    R921d13fc6b712f64.value.lowerBoundExceptions = 0 ∧
    R921d13fc6b712f64.value.coverageBoundExceptions = 0 ∧
    Rbab0a724f0d1e314.value.propagator = LunarOrbitPropagator.gmatFullForce ∧
    Rbab0a724f0d1e314.value.runs = 21 ∧
    Rbab0a724f0d1e314.value.lowerBoundExceptions = 0 ∧
    Rbab0a724f0d1e314.value.coverageBoundExceptions = 0 := by
  decide +kernel

/-- Claim 4: in a blind test on three new shells every orbit chosen by the procedure covered its shell completely in latitude and altitude in GMAT

Every blind-test run placed by the procedure crosses in GMAT all latitude–altitude cells of
its shell, and the chosen runs cover the three shells 80–250, 100–300 and 150–350 km. -/
theorem arXiv_2612_03360_claim_4 :
    (∀ r ∈ R1b3255a751e18eb1.value,
        r.chosenByProcedure = true → r.gmatCellsCrossed = r.shellCells) ∧
    (∀ s ∈ [((80 : Nat), (250 : Nat)), (100, 300), (150, 350)],
        ∃ r ∈ R1b3255a751e18eb1.value, r.chosenByProcedure = true ∧ r.shellKm = s) := by
  decide +kernel

/-- Claim 5: the order-1 tesseral harmonics keep the orbit about 35 km lower on the near side near $76^\circ$

For the recommended orbit (initial inclination 76.5°, mean 75.9°) the near/far offset D
(positive: lower on the near side) is 34.4 km in the full model, 34.0 km with the order-1
tesseral harmonics alone and -0.1 km without the tesseral harmonics.
not stated: about: the paper gives no tolerance for "about 35 km" (it also writes "about 34 km"). -/
theorem arXiv_2612_03360_claim_5 :
    (∃ r ∈ R846f28e7d3573f5c.value.results,
        r.variant = LunarFieldVariant.fullModel ∧ r.offsetKm = 34.4) ∧
    (∃ r ∈ R846f28e7d3573f5c.value.results,
        r.variant = LunarFieldVariant.orderOneTesseralOnly ∧ r.offsetKm = 34.0) ∧
    (∃ r ∈ R846f28e7d3573f5c.value.results,
        r.variant = LunarFieldVariant.noTesseralHarmonics ∧ r.offsetKm = -0.1) := by
  decide +kernel

/-- Claim 6: an offset that follows from the forced term and vanishes only for a polar orbit

Stated over the recorded forced-term offsets: among the recorded inclinations the offset is
zero only at 90°, and it is zero there.
not stated: follows from: the paper compares the forced-term offset with propagation (34.6 against 34.4 km, 22.5 against 21.0 km) but gives no tolerance for agreement. -/
theorem arXiv_2612_03360_claim_6 :
    (∀ p ∈ R2fdc0e8e56a79a85.value, p.forcedTermKm = 0 → p.initialInclinationDeg = 90) ∧
    (∃ p ∈ R2fdc0e8e56a79a85.value, p.initialInclinationDeg = 90 ∧ p.forcedTermKm = 0) := by
  decide +kernel

/-- Claim 7: near-complete coverage of a 50-200 km shell at all longitudes (98-99.8% of the cells in GMAT) was found only on the high-inclination branch, near the second zero at $84.5^\circ$, at the cost of perilune margin and inclination tolerance

Over the three designs evaluated at all longitudes in GMAT: those with at least 98% are on
the high branch, the high-branch designs have 98–99.8%, their GMAT lowest altitudes are below
that of the low-branch design, and the lowest altitude changes faster with inclination on
the high branch (22 km/deg) than on the low (14 km/deg).
not stated: near: the paper gives no tolerance for "near" the second zero. -/
theorem arXiv_2612_03360_claim_7 :
    (∀ d ∈ arXiv_2612_03360_designs,
        98 ≤ d.lonCoveragePercentGmat → d.branch = FrozenCenterZeroBranch.highInclination) ∧
    (∀ d ∈ arXiv_2612_03360_designs,
        d.branch = FrozenCenterZeroBranch.highInclination →
          98 ≤ d.lonCoveragePercentGmat ∧ d.lonCoveragePercentGmat ≤ 99.8) ∧
    (∃ d ∈ arXiv_2612_03360_designs, d.branch = FrozenCenterZeroBranch.highInclination) ∧
    (∀ h ∈ arXiv_2612_03360_designs, ∀ l ∈ arXiv_2612_03360_designs,
        h.branch = FrozenCenterZeroBranch.highInclination →
        l.branch = FrozenCenterZeroBranch.lowInclination →
          h.lowestAltitudeKmGmat < l.lowestAltitudeKmGmat) ∧
    R11e6c6405893e4f5.value.lowBranchRiseKmPerDeg <
      R11e6c6405893e4f5.value.highBranchFallKmPerDeg := by
  decide +kernel

/-- Claim 8: Hemispheric symmetry, longitude coverage and perilune margin cannot be maximized together

Stated over the three designs the paper verifies in GMAT: none has at once the largest
longitude coverage, the largest lowest altitude and the smallest hemispheric offset. -/
theorem arXiv_2612_03360_claim_8 :
    ¬ ∃ d ∈ arXiv_2612_03360_designs,
        (∀ e ∈ arXiv_2612_03360_designs, e.lonCoveragePercentGmat ≤ d.lonCoveragePercentGmat) ∧
        (∀ e ∈ arXiv_2612_03360_designs, e.lowestAltitudeKmGmat ≤ d.lowestAltitudeKmGmat) ∧
        (∀ e ∈ arXiv_2612_03360_designs, d.southLowerByKm ≤ e.southLowerByKm) := by
  decide +kernel

end Organum
