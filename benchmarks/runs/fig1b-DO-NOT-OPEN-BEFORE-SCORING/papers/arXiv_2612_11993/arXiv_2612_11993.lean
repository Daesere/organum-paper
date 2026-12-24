import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_11993_intake : Intake :=
  { source := "sha256:74afe311ebcdfa141ad67046f3b0d5cf9441a472e02dda8cd117ad85c9beede9", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- The use of an analysis technique in the analysis of a science run of an
    experiment, with the run's exposure as stated. It holds only that the
    technique was used for that run and how large the run was. It holds no
    result of the run. -/
structure TechniqueApplication where
  /-- the technique applied -/
  technique : String
  /-- the experiment whose data it was applied to -/
  experiment : String
  /-- the science run, as named by the text -/
  run : String
  /-- the exposure of the run as stated -/
  exposure : StatedQuantity
  /-- where the statement comes from -/
  provenance : String

/-- A p-value from comparing a background model with data in one observable.
    `test` is unknown (`none`) when the text does not name the test used for
    this comparison. -/
structure GoodnessOfFitPValue where
  /-- the data set compared -/
  dataset : String
  /-- the observable whose distribution is compared -/
  observable : String
  /-- the model compared with the data -/
  model : String
  /-- how model and data were selected and normalized -/
  selection : String
  /-- the goodness-of-fit test, if stated for this comparison -/
  test : Option String
  /-- the p-value as stated -/
  pValue : Rat
  /-- where the value comes from -/
  provenance : String

/-- The significance level the paper states for its goodness-of-fit tests
    (Holm-Bonferroni-adjusted thresholds "at the 0.05 level"). A
    Holm-Bonferroni-adjusted threshold never exceeds this level, so a p-value
    above it passes any of the adjusted thresholds. -/
def arXiv_2612_11993_gofLevel : Rat := 0.05

/-- A kind of dark matter-nucleon interaction that a direct-detection limit
    constrains. -/
inductive DMNucleonCoupling where
  /-- spin-independent dark matter-nucleon interaction -/
  | spinIndependent
  /-- spin-dependent interaction with neutrons -/
  | spinDependentNeutron
  deriving DecidableEq, Repr

/-- A reported set of constraints on dark matter-nucleon interactions over a
    range of dark-matter masses, with whether the source calls them
    world-leading. The closest library word, `DMCrossSectionLimitSet`, is for
    dark matter-electron scattering and requires a confidence level. This word
    is for nucleon couplings and leaves the confidence level unknown when the
    text does not give it. -/
structure DMNucleonLimitStatement where
  /-- the experiment that set the constraints -/
  experiment : String
  /-- the run or analysis they come from -/
  run : String
  /-- the interactions constrained -/
  couplings : List DMNucleonCoupling
  /-- lowest mass of the stated range, in GeV/c^2 -/
  massLowGeVPerC2 : Rat
  /-- highest mass of the stated range, in GeV/c^2 -/
  massHighGeVPerC2 : Rat
  /-- true when the source states the constraints are world-leading -/
  statedWorldLeading : Bool
  /-- confidence level in percent, if stated -/
  confidenceLevelPercent : Option Rat
  /-- where the statement comes from -/
  provenance : String

/-- A statistical significance, in standard deviations, with which a signal
    hypothesis was preferred: the null hypothesis rejected and its
    significance. -/
structure SignalSignificance where
  /-- the signal measured -/
  signal : String
  /-- the hypothesis rejected -/
  hypothesisRejected : String
  /-- the significance, in sigma -/
  significanceSigma : Rat
  /-- where the value comes from -/
  provenance : String

/-- A target of a low-energy nuclear-recoil search. -/
inductive NRSearchTarget where
  /-- light dark matter -/
  | lightDarkMatter
  /-- solar boron-8 neutrinos via coherent elastic neutrino-nucleus scattering -/
  | boron8SolarNeutrinoCEvNS
  deriving DecidableEq, Repr

/-- A statement, as a text gives it, that one background is the dominant
    background in given searches in a given energy regime. It carries no
    background rates: only the ranking as stated, and the source. -/
structure BackgroundDominanceStatement where
  /-- the background ranked -/
  background : String
  /-- the searches the ranking applies to -/
  searches : List NRSearchTarget
  /-- the energy regime the ranking applies to, in words -/
  regime : String
  /-- the stated upper energy of the searched signals -/
  signalUpperEnergy : StatedQuantity
  /-- true when the text states this background is the dominant one -/
  dominant : Bool
  /-- where the statement comes from -/
  provenance : String

/-- The application of environment-matched pairing to the LZ science run. -/
def Rca8f5d6368efebe1 : Record TechniqueApplication :=
  { value :=
      { technique := "environment-matched pairing model of the accidental coincidence background, pairing isolated scintillation and isolated electroluminescence pulses"
        experiment := "LUX-ZEPLIN (LZ) dual-phase xenon time projection chamber"
        run := "WS2025"
        exposure := { value := (5.7 : Rat), unit := "tonne-year", approximate := false }
        provenance := "this paper" },
    intake := arXiv_2612_11993_intake }

/-- p-value of the WS2025 UDT model-data comparison in S1c. -/
def Ra2f9a2ba2d37c3b6 : Record GoodnessOfFitPValue :=
  { value :=
      { dataset := "WS2025 unphysical-drift-time (UDT) data"
        observable := "S1c"
        model := "environment-matched accidental coincidence model, UDT events"
        selection := "a minimal, identical set of selection criteria applied to model and data; model normalized using the UDT control region"
        test := none
        pValue := (0.72 : Rat)
        provenance := "this paper" },
    intake := arXiv_2612_11993_intake }

/-- p-value of the WS2025 UDT model-data comparison in S2c. -/
def R184f83cdec6fad2f : Record GoodnessOfFitPValue :=
  { value :=
      { dataset := "WS2025 unphysical-drift-time (UDT) data"
        observable := "S2c"
        model := "environment-matched accidental coincidence model, UDT events"
        selection := "a minimal, identical set of selection criteria applied to model and data; model normalized using the UDT control region"
        test := none
        pValue := (0.59 : Rat)
        provenance := "this paper" },
    intake := arXiv_2612_11993_intake }

/-- The dark matter-nucleon constraints of the analysis, as reported here
    from the cited work. -/
def R74f40e67620a671b : Record DMNucleonLimitStatement :=
  { value :=
      { experiment := "LUX-ZEPLIN (LZ)"
        run := "the analysis of the LZ science run in which the technique was applied"
        couplings := [DMNucleonCoupling.spinIndependent, DMNucleonCoupling.spinDependentNeutron]
        massLowGeVPerC2 := (5 : Rat)
        massHighGeVPerC2 := (9 : Rat)
        statedWorldLeading := true
        confidenceLevelPercent := none
        provenance := "cited work akerib2025searcheslightdarkmatter, as reported in this paper" },
    intake := arXiv_2612_11993_intake }

/-- The significance of the boron-8 CEvNS measurement, as reported here from
    the cited work. -/
def Rdfa1e99f7a5f8f4a : Record SignalSignificance :=
  { value :=
      { signal := "nuclear recoils from solar 8B neutrinos via coherent elastic neutrino-nucleus scattering, in the LZ analysis in which the technique was applied"
        hypothesisRejected := "background-only hypothesis"
        significanceSigma := (4.5 : Rat)
        provenance := "cited work akerib2025searcheslightdarkmatter, as reported in this paper" },
    intake := arXiv_2612_11993_intake }

/-- The stated dominance of the accidental background in light dark matter
    and boron-8 CEvNS searches. -/
def R4f760d2616419f14 : Record BackgroundDominanceStatement :=
  { value :=
      { background := "accidental coincidences of isolated scintillation and isolated electroluminescence pulses"
        searches := [NRSearchTarget.lightDarkMatter, NRSearchTarget.boron8SolarNeutrinoCEvNS]
        regime := "lower equivalent recoil energies, where the accidental rate increases rapidly"
        signalUpperEnergy := { value := (5 : Rat), unit := "keV nuclear-recoil equivalent", approximate := false }
        dominant := true
        provenance := "this paper, citing akerib2025searcheslightdarkmatter" },
    intake := arXiv_2612_11993_intake }

/-- Claim 1: This modeling technique was successfully applied to the recent 5.7 tonne-year science run of the LUX ZEPLIN (LZ) dark matter experiment and was critical in setting world-leading limits on dark matter-nucleon interactions for masses between 5 and 9 GeV/c$^2$, as well as in obtaining evidence of $^8$B CE$ν$NS at 4.5$σ$ statistical significance.

    Stated over the records as follows. The technique was applied to the LZ
    run with an exposure of 5.7 tonne-year. Its WS2025 UDT model-data
    comparisons have p-values (S1c and S2c) above the 0.05 level the paper uses
    for its goodness-of-fit tests; this is the sense taken for "successfully".
    The analysis set constraints that the cited work calls world-leading, on
    spin-independent and spin-dependent-neutron dark matter-nucleon
    interactions, for masses 5 to 9 GeV/c^2. The background-only hypothesis
    for boron-8 CEvNS was rejected at 4.5 sigma.
    not stated: critical: the paper gives no test of how much the limits or the significance depend on the technique (no result without it is shown)
    not stated: evidence: the paper gives no significance threshold for "evidence"; only the 4.5 sigma value is proved -/
theorem arXiv_2612_11993_claim_1 :
    Rca8f5d6368efebe1.value.exposure.value = (5.7 : Rat) ∧
    arXiv_2612_11993_gofLevel < Ra2f9a2ba2d37c3b6.value.pValue ∧
    arXiv_2612_11993_gofLevel < R184f83cdec6fad2f.value.pValue ∧
    DMNucleonCoupling.spinIndependent ∈ R74f40e67620a671b.value.couplings ∧
    DMNucleonCoupling.spinDependentNeutron ∈ R74f40e67620a671b.value.couplings ∧
    R74f40e67620a671b.value.massLowGeVPerC2 = (5 : Rat) ∧
    R74f40e67620a671b.value.massHighGeVPerC2 = (9 : Rat) ∧
    R74f40e67620a671b.value.statedWorldLeading = true ∧
    Rdfa1e99f7a5f8f4a.value.significanceSigma = (4.5 : Rat) := by
  decide +kernel

/-- Claim 2: Events of this type form the dominant background in searches for rare, low-energy nuclear recoils (NRs), such as those from light dark matter or $^8$B solar neutrinos via coherent elastic neutrino-nucleus scattering (CE$ν$NS).

    "Events of this type" are accidental coincidences. The claim is stated
    over the paper's ranking of backgrounds, which it takes from cited work:
    the accidental background is stated to be dominant, in searches for light
    dark matter and for boron-8 solar neutrinos via CEvNS. -/
theorem arXiv_2612_11993_claim_2 :
    R4f760d2616419f14.value.dominant = true ∧
    NRSearchTarget.lightDarkMatter ∈ R4f760d2616419f14.value.searches ∧
    NRSearchTarget.boron8SolarNeutrinoCEvNS ∈ R4f760d2616419f14.value.searches := by
  decide +kernel

end Organum
