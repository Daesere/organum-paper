import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_13686_intake : Intake :=
  { source := "sha256:59d430bd9cb075b676c51bf0514fc300f170348052439da93c901f3f605663e7", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- How a two-sample test of CP symmetry in a multibody decay is built. -/
inductive CPTestConstruction where
  /-- a binned chi-squared test of per-bin charge significances (the Miranda method) -/
  | binnedChiSquare
  /-- the Energy Test: an unbinned kernel statistic calibrated by label permutations -/
  | energyTest
  /-- a linear statistic, on held-out events, of a local asymmetry learnt by a
      classifier trained on the charge labels -/
  | classifierLinearStatistic
  /-- a quadratic (ridge-regression) statistic on all events over basis
      functions built without the charge labels -/
  | quadraticLabelFreeBasis
  /-- a test comparing the coefficients of the particle and antiparticle
      angular distributions on a basis of angular functions -/
  | angularMoments
  /-- a combination of component tests into one statistic -/
  | combination
  deriving DecidableEq, Repr

/-- A two-sample test of CP symmetry in a multibody decay as a paper
    describes it: its name, how it is built, the component constructions when
    it combines tests, and whether the paper says it uses information on the
    decay dynamics (resonant structure, partial-wave content, amplitude model). -/
structure CPTwoSampleTest where
  /-- the test's name as the paper uses it -/
  name : String
  /-- how the test is built -/
  construction : CPTestConstruction
  /-- the constructions it combines, empty for a single test -/
  components : List CPTestConstruction
  /-- true when the paper says the test uses information on the decay dynamics -/
  usesDecayDynamicsInformation : Bool
  /-- what information the test uses, in words -/
  dynamicsInformation : String

/-- A mean efficiency of a CP-symmetry test relative to the oracle test,
    ε = ⟨z⟩/⟨z_or⟩, averaged over a stated set of configurations, as printed.
    Differs from `StatedQuantity` by being a dimensionless ratio of mean
    significances tied to a test, a decay and the set it is averaged over. -/
structure OracleRelativeEfficiency where
  /-- the test -/
  test : CPTwoSampleTest
  /-- the decay and samples -/
  decay : String
  /-- the configurations and sample sizes the mean is taken over -/
  averagedOver : String
  /-- the mean efficiency as printed -/
  efficiency : Rat
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A ratio, as printed, of the mean efficiency of one CP-symmetry test to that
    of a reference test. Differs from `OracleRelativeEfficiency` by comparing
    two tests directly rather than one test to the oracle. -/
structure EfficiencyRatioStatement where
  /-- the test in the numerator -/
  test : CPTwoSampleTest
  /-- the reference test in the denominator -/
  reference : CPTwoSampleTest
  /-- the decay and samples -/
  decay : String
  /-- the configurations and sample sizes the means are taken over -/
  averagedOver : String
  /-- the ratio as printed -/
  ratio : Rat
  /-- where the value comes from -/
  provenance : String

/-- Ratios, as printed, of the mean significance of one CP-symmetry test to
    that of a reference test, one per sample-size setting (the setting given as
    a natural-number index). Differs from `EfficiencyRatioStatement` by
    holding one ratio per setting instead of a single averaged ratio. -/
structure MeanSignificanceRatioBySize where
  /-- the test in the numerator -/
  test : CPTwoSampleTest
  /-- the reference test in the denominator -/
  reference : CPTwoSampleTest
  /-- the decay and samples -/
  decay : String
  /-- what the setting index means -/
  setting : String
  /-- pairs of setting index and ratio, as printed -/
  ratios : List (Nat × Rat)
  /-- how the values were obtained -/
  method : String
  /-- where the values come from -/
  provenance : String

/-- the quadratic test on label-free bases, on the three-body Dalitz plot. -/
private def zFullThreeBody : CPTwoSampleTest :=
  { name := "z_full, quadratic test on label-free bases",
    construction := CPTestConstruction.quadraticLabelFreeBasis,
    components := [],
    usesDecayDynamicsInformation := false,
    dynamicsInformation := "bases from density networks trained on the charge-summed sample against events uniform in phase space, with and without empirical-CDF inputs, and cubic B-splines in each invariant mass times Legendre polynomials in the helicity-angle cosine; no amplitude model and no charge labels used to build the bases" }

/-- the binned test with the physics-motivated binning. -/
private def physicsBinned : CPTwoSampleTest :=
  { name := "physics S_CP, binned Miranda test with the physics-motivated binning",
    construction := CPTestConstruction.binnedChiSquare,
    components := [],
    usesDecayDynamicsInformation := true,
    dynamicsInformation := "bin boundaries informed by the resonant structure, following the expected asymmetry pattern for a phase difference in the bands of the two main vector resonances" }

/-- the combination of the quadratic test with the MLP classifier, on the
    four-body decay. -/
private def zFullMlpFourBody : CPTwoSampleTest :=
  { name := "z_full combined with the MLP, written z_full ⊕ MLP",
    construction := CPTestConstruction.combination,
    components := [CPTestConstruction.quadraticLabelFreeBasis,
                   CPTestConstruction.classifierLinearStatistic],
    usesDecayDynamicsInformation := false,
    dynamicsInformation := "the paper states the combination uses no amplitude model; the MLP takes the five phase-space coordinates; the z_full basis includes products of the angular functions of the moment basis with cubic B-splines in q squared and the K pi mass squared, tangent features of a density network, and closure under naive time reversal of the decay-plane angle, the closure introduced after inspecting the four-body results" }

/-- the angular-moment test with the S- and P-wave basis. -/
private def angularMomentsSP : CPTwoSampleTest :=
  { name := "angular-moment test with the S- and P-wave basis",
    construction := CPTestConstruction.angularMoments,
    components := [],
    usesDecayDynamicsInformation := true,
    dynamicsInformation := "angular basis of associated Legendre functions spanning the expected K pi partial-wave content; requires the spins of the contributing K pi waves and is independent of the resonance lineshapes; built in six kinematic bins" }

/-- the three-body decay samples. -/
private def threeBodyDecay : String :=
  "three-body decay D+ to K- K+ pi+ and its charge conjugate, generated with Laura++ without background or detector effects, with CP violation injected in one isobar coefficient per scenario"

/-- the set the three-body mean efficiencies are taken over. -/
private def threeBodyAverage : String :=
  "the ten configurations (five isobar components, each with a phase or a relative magnitude difference), the two target oracle significances and the three sample sizes"

/-- Mean efficiency of z_full on the three-body decay. -/
def Rf49c56c2953f5457 : Record OracleRelativeEfficiency :=
  { value :=
      { test := zFullThreeBody,
        decay := threeBodyDecay,
        averagedOver := threeBodyAverage,
        efficiency := (0.59 : Rat),
        method := "mean significance over mean oracle significance on a common ensemble of CP-violating pseudo-experiments",
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_13686_intake }

/-- Mean efficiency of the physics-binned S_CP test on the three-body decay. -/
def Ra44ad0dd892b1df4 : Record OracleRelativeEfficiency :=
  { value :=
      { test := physicsBinned,
        decay := threeBodyDecay,
        averagedOver := threeBodyAverage,
        efficiency := (0.48 : Rat),
        method := "mean significance over mean oracle significance on a common ensemble of CP-violating pseudo-experiments",
        provenance := "this paper, simulation study; binning from the cited LHCb analysis" },
    intake := arXiv_2612_13686_intake }

/-- The printed ratio of the mean efficiency of z_full to that of the
    physics-binned test on the three-body decay. -/
def Rfe9bd00043d7666a : Record EfficiencyRatioStatement :=
  { value :=
      { test := zFullThreeBody,
        reference := physicsBinned,
        decay := threeBodyDecay,
        averagedOver := threeBodyAverage,
        ratio := (1.22 : Rat),
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_13686_intake }

/-- Ratios of the mean significance of z_full ⊕ MLP to that of the S+P
    angular-moment test on the four-body decay, per number k of pooled
    pseudo-experiments. -/
def Re7fac787823c8f34 : Record MeanSignificanceRatioBySize :=
  { value :=
      { test := zFullMlpFourBody,
        reference := angularMomentsSP,
        decay := "four-body decay of the neutral B meson to K+ pi- mu+ mu-, five-dimensional phase space, simulated sample without background or detector effects, CP violation from a complex new-physics Wilson-coefficient contribution",
        setting := "k, the number of pooled pseudo-experiments of about equal size per test sample",
        ratios := [(1, (1.32 : Rat)), (2, (1.22 : Rat)), (4, (1.15 : Rat)), (16, (1.12 : Rat))],
        method := "ratio of the mean significance of the test to that of the S+P angular-moment test over the test samples at each k",
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_13686_intake }

/-- Claim 1: Although the new tests use no information on the decay dynamics, they are as sensitive as, or more sensitive than, established tests that do.

    Read, as the abstract goes on to quantify it, over the new tests it names:
    on the three-body decay z_full (no dynamics information) has a mean
    efficiency at least that of the physics-binned test (which uses it); on
    the four-body decay z_full ⊕ MLP (no amplitude model) has a mean
    significance at least that of the S+P angular-moment test (which uses the
    partial-wave content) at every sample size studied. Under the reading
    "every new test" the claim would fail (the depth-one BDT reaches at most
    0.30 times the moments on the four-body decay); that row is not recorded. -/
theorem arXiv_2612_13686_claim_1 :
    Rf49c56c2953f5457.value.test.usesDecayDynamicsInformation = false ∧
    Ra44ad0dd892b1df4.value.test.usesDecayDynamicsInformation = true ∧
    Ra44ad0dd892b1df4.value.efficiency ≤ Rf49c56c2953f5457.value.efficiency ∧
    Re7fac787823c8f34.value.test.usesDecayDynamicsInformation = false ∧
    Re7fac787823c8f34.value.reference.usesDecayDynamicsInformation = true ∧
    (∀ p ∈ Re7fac787823c8f34.value.ratios, (1 : Rat) ≤ p.2) := by
  decide +kernel

/-- Claim 2: For the three-body decay, the test on label-free bases attains 1.22 times the mean efficiency of a binned test with bin boundaries informed by the resonant structure.

    Stated over the printed ratio: numerator the quadratic test on label-free
    bases, denominator the binned test, which uses dynamics information, and
    the ratio is 1.22. -/
theorem arXiv_2612_13686_claim_2 :
    Rfe9bd00043d7666a.value.test.construction = CPTestConstruction.quadraticLabelFreeBasis ∧
    Rfe9bd00043d7666a.value.reference.construction = CPTestConstruction.binnedChiSquare ∧
    Rfe9bd00043d7666a.value.reference.usesDecayDynamicsInformation = true ∧
    Rfe9bd00043d7666a.value.ratio = (1.22 : Rat) := by
  decide +kernel

/-- Claim 3: In the five-dimensional phase space of the four-body decay, its combination with a classifier gives a mean significance $12$--$32\%$ higher than that of an angular-moment test built from the expected partial-wave content.

    Stated over the per-k ratios: the test combines the label-free quadratic
    test with a classifier test, the reference is the angular-moment test,
    every ratio lies between 1.12 and 1.32, and both ends are attained. -/
theorem arXiv_2612_13686_claim_3 :
    Re7fac787823c8f34.value.test.construction = CPTestConstruction.combination ∧
    CPTestConstruction.quadraticLabelFreeBasis ∈ Re7fac787823c8f34.value.test.components ∧
    CPTestConstruction.classifierLinearStatistic ∈ Re7fac787823c8f34.value.test.components ∧
    Re7fac787823c8f34.value.reference.construction = CPTestConstruction.angularMoments ∧
    (∀ p ∈ Re7fac787823c8f34.value.ratios, (1.12 : Rat) ≤ p.2 ∧ p.2 ≤ (1.32 : Rat)) ∧
    (∃ p ∈ Re7fac787823c8f34.value.ratios, p.2 = (1.12 : Rat)) ∧
    (∃ p ∈ Re7fac787823c8f34.value.ratios, p.2 = (1.32 : Rat)) := by
  decide +kernel

end Organum
