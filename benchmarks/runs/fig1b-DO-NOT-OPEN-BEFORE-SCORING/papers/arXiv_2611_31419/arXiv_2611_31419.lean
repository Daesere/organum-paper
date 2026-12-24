import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_31419_intake : Intake :=
  { source := "sha256:b57cd26bd196b5d86dd5dfb8e010acfa2ad66e828ed51b49ae7bd3797d275f13", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- The orbit fit that produced a companion's mass and semimajor-axis estimate in this
    paper. The radial velocities are archival HARPS data from DACE, with pre- and
    post-2015 HARPS data treated as separate instruments, supplemented by other
    archival spectrographs from DACE and corrected for secular acceleration. Stellar-mass
    priors come from spectral type, with a standard deviation of 0.25 solar masses. -/
inductive RvAstrometryOrbitFit where
  /-- an `orvara` joint fit of the radial velocities with Hipparcos-Gaia (HGCA) absolute
      astrometry. The fit is parallel-tempered MCMC, and the paper's default solution. -/
  | orvaraRvHgca
  /-- an `Octofitter` joint fit of the radial velocities with the G23H catalog. G23H is the
      HGCA plus Gaia DR2 astrometry and the Gaia DR3 RUWE. Multi-companion fits are
      coplanar. -/
  | octofitterRvG23h
  /-- an `RVSearch` MCMC fit of the radial velocities alone. Its minimum masses use
      host-star masses estimated from spectral type. -/
  | rvsearchRvOnly
  deriving DecidableEq

/-- Whether a reported companion mass is a true (dynamical) mass or a minimum mass. -/
inductive CompanionMassKind where
  /-- a true mass, constrained by combining radial velocities with astrometry -/
  | trueDynamical
  /-- a minimum mass `m sin i`, from radial velocities alone -/
  | minimumMsini
  deriving DecidableEq

/-- A central value with its lower and upper uncertainty offsets, as printed. A printed
    `±` gives equal offsets. The confidence level of the interval is not recorded,
    because the paper does not state it for every table. The unit is fixed by the field
    that holds the value. -/
structure PrintedUncertainEstimate where
  /-- the printed central value -/
  central : Rat
  /-- the printed offset to the lower bound -/
  lowerOffset : Rat
  /-- the printed offset to the upper bound -/
  upperOffset : Rat

/-- A companion named by its host's Hipparcos (HIP) number and its companion letter. -/
structure HipCompanion where
  /-- the host star's Hipparcos catalogue number -/
  hip : Nat
  /-- the companion letter -/
  letter : Char
  deriving DecidableEq

/-- One companion's mass and semimajor axis from one orbit fit reported in this paper. -/
structure CompanionMassAxisFit where
  /-- which companion -/
  companion : HipCompanion
  /-- which fit, and on which data -/
  fit : RvAstrometryOrbitFit
  /-- whether the mass is a true mass or a minimum mass -/
  massKind : CompanionMassKind
  /-- the companion mass, in Jupiter masses -/
  massJupiter : PrintedUncertainEstimate
  /-- the semimajor axis in au, with one entry per reported posterior mode -/
  semimajorAxisAu : List PrintedUncertainEstimate

/-- A tally of the planets the paper reports as newly identified, split by how they
    were fit. -/
structure NewPlanetTally where
  /-- all newly identified planets -/
  total : Nat
  /-- those at long periods fit with `orvara`, typically longer than 2 years -/
  longPeriodOrvara : Nat
  /-- those at shorter periods -/
  shorterPeriod : Nat

/-- How the paper classifies a companion signal. -/
inductive CompanionSignalClass where
  /-- a planet the paper treats as confirmed -/
  | confirmedPlanet
  /-- a signal the paper calls a candidate, short of confirmation -/
  | candidate
  deriving DecidableEq

/-- The paper's classification of one companion signal. It keeps the paper's own wording
    and whether the paper places the signal among those needing new data to confirm. -/
structure CompanionSignalVerdict where
  /-- which companion signal -/
  companion : HipCompanion
  /-- the classification -/
  verdict : CompanionSignalClass
  /-- the paper's own words for the classification -/
  wording : String
  /-- the paper lists it among candidates requiring new data for confirmation -/
  needsNewDataForConfirmation : Bool

/-- A number of objects the paper reports, with what is counted described in the
    formaliser's words. -/
structure ReportedTally where
  /-- what is counted -/
  what : String
  /-- the reported number -/
  count : Nat

/-- A test, stated in the paper, that compares a companion's predicted planet-to-star
    contrast with an instrument's expected performance. -/
inductive ContrastDetectabilityTest where
  /-- The predicted reflected-light contrast at maximum projected separation lies within
      or close to the expected Roman Coronagraph 5-sigma post-processed limits, taking
      the uncertainties into account. -/
  | romanCgiReflected
  /-- The predicted reflected-light contrast lies above the HWO contrast goal of 1e-10,
      within the representative 41-1440 mas working-angle range. -/
  | hwoReflected
  /-- The predicted M-band thermal-emission contrast is at or above the optimistic
      E-ELT/METIS limit. That limit is the minimum over 55 simulated HEEPS curves. -/
  | metisThermalMBand
  deriving DecidableEq

/-- The companions the paper reports by name as passing a contrast detectability test. -/
structure DetectableCompanions where
  /-- the test -/
  test : ContrastDetectabilityTest
  /-- the companions named as passing it -/
  companions : List HipCompanion

/-- The number of targets the paper reports as passing a contrast detectability test,
    where it gives the number without naming the targets. -/
structure DetectableCount where
  /-- the test -/
  test : ContrastDetectabilityTest
  /-- the reported number of targets -/
  count : Nat

/-- Paper's tally of newly identified planets. -/
def R0e7a06144e9e5c73 : Record NewPlanetTally :=
  { value := { total := 14, longPeriodOrvara := 9, shorterPeriod := 5 },
    intake := arXiv_2611_31419_intake }

/-- HIP 669 b: mass and semimajor axis from the `orvara` solution in the table of new
    exoplanets fit with orvara. -/
def Rfb7d699ca6aff0eb : Record CompanionMassAxisFit :=
  { value := { companion := ⟨669, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨4.37, 0.91, 1.23⟩, semimajorAxisAu := [⟨8.61, 1.22, 3.62⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 25421 b: `orvara` solution. Its semimajor-axis posterior has two modes. -/
def R5f8fc5f6d118276c : Record CompanionMassAxisFit :=
  { value := { companion := ⟨25421, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.102, 0.037, 0.088⟩,
               semimajorAxisAu := [⟨1.36, 0.15, 0.12⟩, ⟨2.81, 0.37, 0.34⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 31540 c: `orvara` solution. -/
def R61794f01035d4609 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨31540, 'c'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.75, 0.17, 0.30⟩, semimajorAxisAu := [⟨12.6, 4.1, 10⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 39039 b: `orvara` solution. -/
def Re1ddd0bf3f39d55f : Record CompanionMassAxisFit :=
  { value := { companion := ⟨39039, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨1.37, 0.36, 0.52⟩, semimajorAxisAu := [⟨4.51, 0.52, 0.54⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 66487 b: `orvara` solution. -/
def Rc8ad7f7142d168fe : Record CompanionMassAxisFit :=
  { value := { companion := ⟨66487, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.66, 0.19, 0.40⟩, semimajorAxisAu := [⟨0.945, 0.11, 0.087⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 71639 b: `orvara` solution. -/
def R7058c3f1ad69c1e1 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨71639, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨6.1, 1.3, 2.1⟩, semimajorAxisAu := [⟨3.15, 0.87, 1.3⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 103854 b: `orvara` solution. -/
def R6a3efcfe2c653e03 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨103854, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.271, 0.073, 0.17⟩, semimajorAxisAu := [⟨3.62, 0.36, 0.44⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 104045 b: `orvara` solution. -/
def R67687a41c8f812b8 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨104045, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.62, 0.14, 0.21⟩, semimajorAxisAu := [⟨3.52, 0.33, 0.29⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 118009 b: `orvara` solution. -/
def R51b7ac41695f93cd : Record CompanionMassAxisFit :=
  { value := { companion := ⟨118009, 'b'⟩, fit := .orvaraRvHgca, massKind := .trueDynamical,
               massJupiter := ⟨0.59, 0.15, 0.24⟩, semimajorAxisAu := [⟨2.00, 0.24, 0.20⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 17378 b: `RVSearch` minimum mass and semimajor axis. -/
def R63abc7053044f99d : Record CompanionMassAxisFit :=
  { value := { companion := ⟨17378, 'b'⟩, fit := .rvsearchRvOnly, massKind := .minimumMsini,
               massJupiter := ⟨0.103, 0.006, 0.006⟩, semimajorAxisAu := [⟨1.542, 0.004, 0.004⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 18918 b: `RVSearch` minimum mass and semimajor axis. -/
def R88d6ea6b353f5f08 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨18918, 'b'⟩, fit := .rvsearchRvOnly, massKind := .minimumMsini,
               massJupiter := ⟨0.184, 0.022, 0.022⟩, semimajorAxisAu := [⟨0.3946, 0.0003, 0.0003⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 23575 b: `RVSearch` minimum mass and semimajor axis. -/
def Rca426a5a51e5cbbf : Record CompanionMassAxisFit :=
  { value := { companion := ⟨23575, 'b'⟩, fit := .rvsearchRvOnly, massKind := .minimumMsini,
               massJupiter := ⟨0.0393, 0.0050, 0.0050⟩,
               semimajorAxisAu := [⟨0.09621, 0.00003, 0.00003⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 51317 c: `RVSearch` minimum mass and semimajor axis. -/
def Rf383581488cbdfbf : Record CompanionMassAxisFit :=
  { value := { companion := ⟨51317, 'c'⟩, fit := .rvsearchRvOnly, massKind := .minimumMsini,
               massJupiter := ⟨0.052, 0.008, 0.008⟩, semimajorAxisAu := [⟨1.209, 0.001, 0.001⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 64550 b: `RVSearch` minimum mass and semimajor axis. -/
def Rfd4a4f44050fe710 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨64550, 'b'⟩, fit := .rvsearchRvOnly, massKind := .minimumMsini,
               massJupiter := ⟨0.043, 0.005, 0.005⟩, semimajorAxisAu := [⟨0.3382, 0.0003, 0.0003⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 17378 b: `Octofitter` solution. -/
def R22a6061e7f309d4c : Record CompanionMassAxisFit :=
  { value := { companion := ⟨17378, 'b'⟩, fit := .octofitterRvG23h, massKind := .trueDynamical,
               massJupiter := ⟨5.31, 1.22, 1.70⟩, semimajorAxisAu := [⟨1.83, 0.02, 0.01⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 18918 b: `Octofitter` solution. -/
def R9d9e2514f08e4a3e : Record CompanionMassAxisFit :=
  { value := { companion := ⟨18918, 'b'⟩, fit := .octofitterRvG23h, massKind := .trueDynamical,
               massJupiter := ⟨0.24, 0.05, 0.13⟩, semimajorAxisAu := [⟨0.42, 0.03, 0.01⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 51317 c: `Octofitter` solution. -/
def Rc6284677f81783fc : Record CompanionMassAxisFit :=
  { value := { companion := ⟨51317, 'c'⟩, fit := .octofitterRvG23h, massKind := .trueDynamical,
               massJupiter := ⟨0.06, 0.02, 0.03⟩, semimajorAxisAu := [⟨1.22, 0.20, 0.14⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 64550 b: `Octofitter` solution. -/
def R6c0946053046f7b5 : Record CompanionMassAxisFit :=
  { value := { companion := ⟨64550, 'b'⟩, fit := .octofitterRvG23h, massKind := .trueDynamical,
               massJupiter := ⟨0.05, 0.01, 0.03⟩, semimajorAxisAu := [⟨0.34, 0.03, 0.02⟩] },
    intake := arXiv_2611_31419_intake }

/-- HIP 47513 b: the paper's classification. -/
def Rdd2453ae5316ab28 : Record CompanionSignalVerdict :=
  { value := { companion := ⟨47513, 'b'⟩, verdict := .candidate,
               wording := "a compelling candidate planet", needsNewDataForConfirmation := true },
    intake := arXiv_2611_31419_intake }

/-- HIP 56572 c: the paper's classification. -/
def Rc44ef6738471aba5 : Record CompanionSignalVerdict :=
  { value := { companion := ⟨56572, 'c'⟩, verdict := .candidate,
               wording := "a candidate outer companion", needsNewDataForConfirmation := true },
    intake := arXiv_2611_31419_intake }

/-- HIP 3559 b: the paper's classification. -/
def R24de2267356b5444 : Record CompanionSignalVerdict :=
  { value := { companion := ⟨3559, 'b'⟩, verdict := .candidate,
               wording := "a candidate", needsNewDataForConfirmation := true },
    intake := arXiv_2611_31419_intake }

/-- The number of previously known companions whose dynamical masses and orbits the
    paper updates. -/
def R09073edf80e0d528 : Record ReportedTally :=
  { value := { what := "previously known companions whose dynamical masses and orbits the paper updates",
               count := 32 },
    intake := arXiv_2611_31419_intake }

/-- The companions the paper names as within or close to the Roman Coronagraph limits. -/
def R2c6bbb494ae7dc52 : Record DetectableCompanions :=
  { value := { test := .romanCgiReflected,
               companions := [⟨17378, 'b'⟩, ⟨51317, 'c'⟩, ⟨63833, 'c'⟩, ⟨109388, 'b'⟩, ⟨109388, 'c'⟩] },
    intake := arXiv_2611_31419_intake }

/-- The number of targets the paper reports within the HWO contrast goal and working
    angles. -/
def Rdb5b4a0f9619b03a : Record DetectableCount :=
  { value := { test := .hwoReflected, count := 28 },
    intake := arXiv_2611_31419_intake }

/-- The companions the paper names as at or above the optimistic E-ELT/METIS M-band
    limit. -/
def R8efef4710824dbcf : Record DetectableCompanions :=
  { value := { test := .metisThermalMBand,
               companions := [⟨669, 'b'⟩, ⟨71481, 'b'⟩, ⟨71639, 'b'⟩, ⟨109388, 'b'⟩, ⟨109388, 'c'⟩,
                              ⟨116906, 'b'⟩] },
    intake := arXiv_2611_31419_intake }

/-- `x` agrees with a quoted value `q` read at the precision of its last quoted digit.
    Here `half` is half a unit of that digit, and the test is `q - half ≤ x ≤ q + half`. -/
def AgreesAtPrecision (x q half : Rat) : Prop :=
  q - half ≤ x ∧ x ≤ q + half

/-- The values `xs` span the quoted range `lo`-`hi`, with each end read at the precision
    of its last quoted digit. Every value lies in the range widened by those half-digits,
    and some value agrees with each end. Equivalently, the minimum rounds to `lo` and the
    maximum rounds to `hi`. -/
def SpansQuotedRange (xs : List Rat) (lo loHalf hi hiHalf : Rat) : Prop :=
  (∀ x ∈ xs, lo - loHalf ≤ x ∧ x ≤ hi + hiHalf) ∧
  (∃ x ∈ xs, AgreesAtPrecision x lo loHalf) ∧
  (∃ x ∈ xs, AgreesAtPrecision x hi hiHalf)

/-- The central masses, in Jupiter masses, of a list of fits. -/
def centralMassesJupiter (fits : List (Record CompanionMassAxisFit)) : List Rat :=
  fits.map (fun r => r.value.massJupiter.central)

/-- The central semimajor axes, in au, of every reported posterior mode of a list of
    fits. -/
def centralAxesAu : List (Record CompanionMassAxisFit) → List Rat
  | [] => []
  | r :: rs => r.value.semimajorAxisAu.map (fun p => p.central) ++ centralAxesAu rs

/-- `true` when no number occurs twice in the list. -/
def natsPairwiseDistinct : List Nat → Bool
  | [] => true
  | n :: ns => ns.all (fun m => m != n) && natsPairwiseDistinct ns

/-- `true` when no two entries of the list name the same companion. -/
def hipCompanionsDistinct : List HipCompanion → Bool
  | [] => true
  | c :: cs => cs.all (fun d => !(c.hip == d.hip && c.letter == d.letter)) && hipCompanionsDistinct cs

/-- The paper's 14 new confirmed planets, in the reading that uses `RVSearch` minimum masses
    for the short-period planets. The nine long-period planets carry their `orvara`
    solutions. The five short-period planets are those in the `RVSearch` short-period table
    that are not flagged as candidates. -/
def newPlanetsRvsearchReading : List (Record CompanionMassAxisFit) :=
  [Rfb7d699ca6aff0eb, R5f8fc5f6d118276c, R61794f01035d4609, Re1ddd0bf3f39d55f, Rc8ad7f7142d168fe,
   R7058c3f1ad69c1e1, R6a3efcfe2c653e03, R67687a41c8f812b8, R51b7ac41695f93cd,
   R63abc7053044f99d, R88d6ea6b353f5f08, Rca426a5a51e5cbbf, Rf383581488cbdfbf, Rfd4a4f44050fe710]

/-- The paper's 14 new confirmed planets, in the reading that uses the adopted `Octofitter`
    solutions for the short-period planets. HIP 23575 b keeps its `RVSearch` values, since
    `Octofitter` gave it no reliable solution. -/
def newPlanetsOctofitterReading : List (Record CompanionMassAxisFit) :=
  [Rfb7d699ca6aff0eb, R5f8fc5f6d118276c, R61794f01035d4609, Re1ddd0bf3f39d55f, Rc8ad7f7142d168fe,
   R7058c3f1ad69c1e1, R6a3efcfe2c653e03, R67687a41c8f812b8, R51b7ac41695f93cd,
   R22a6061e7f309d4c, R9d9e2514f08e4a3e, Rca426a5a51e5cbbf, Rc6284677f81783fc, R6c0946053046f7b5]

/-- Claim 1: Our search yields 14 new confirmed planets with masses of 0.04--6.1 $M_{\rm Jup}$ and semimajor axes of 0.1--12.6 au.

    The ranges are read at the precision of the quoted digits. 0.04 is read to the
    hundredth. 6.1, 0.1 and 12.6 are read to the tenth. The smallest recorded mass is
    0.0393 and the smallest recorded axis is 0.09621, both from HIP 23575 b.

    The claim is proved under both readings of which fit gives the short-period planets'
    values. -/
theorem arXiv_2611_31419_claim_1 :
    R0e7a06144e9e5c73.value.total = 14 ∧
    newPlanetsRvsearchReading.length = R0e7a06144e9e5c73.value.total ∧
    SpansQuotedRange (centralMassesJupiter newPlanetsRvsearchReading) 0.04 0.005 6.1 0.05 ∧
    SpansQuotedRange (centralAxesAu newPlanetsRvsearchReading) 0.1 0.05 12.6 0.05 ∧
    newPlanetsOctofitterReading.length = R0e7a06144e9e5c73.value.total ∧
    SpansQuotedRange (centralMassesJupiter newPlanetsOctofitterReading) 0.04 0.005 6.1 0.05 ∧
    SpansQuotedRange (centralAxesAu newPlanetsOctofitterReading) 0.1 0.05 12.6 0.05 := by
  unfold SpansQuotedRange AgreesAtPrecision
  decide +kernel

/-- The paper's verdicts on its candidate signals. -/
def candidateVerdicts : List (Record CompanionSignalVerdict) :=
  [Rdd2453ae5316ab28, Rc44ef6738471aba5, R24de2267356b5444]

/-- Claim 2: Three systems show evidence for candidate planets requiring additional data for confirmation. -/
theorem arXiv_2611_31419_claim_2 :
    candidateVerdicts.length = 3 ∧
    natsPairwiseDistinct (candidateVerdicts.map (fun r => r.value.companion.hip)) = true ∧
    (∀ r ∈ candidateVerdicts, r.value.verdict = CompanionSignalClass.candidate ∧
      r.value.needsNewDataForConfirmation = true) := by
  decide +kernel

/-- Claim 3: Our modeling also constrains the dynamical masses and orbits for 32 previously known radial-velocity-discovered planets.

    not stated: radial-velocity-discovered: the paper does not report the discovery technique of each of the 32 known companions; it states only that they had previously published detections, with m sin i previously reported. -/
theorem arXiv_2611_31419_claim_3 :
    R09073edf80e0d528.value.count = 32 := by
  decide +kernel

/-- Claim 4: Orbits, masses, and ages for our sample show that five targets are potentially detectable in reflected light with the Roman Coronagraph, 28 should be imageable in reflected light with the Habitable Worlds Observatory, and six may be detectable in thermal emission with E-ELT/METIS. -/
theorem arXiv_2611_31419_claim_4 :
    R2c6bbb494ae7dc52.value.test = ContrastDetectabilityTest.romanCgiReflected ∧
    R2c6bbb494ae7dc52.value.companions.length = 5 ∧
    hipCompanionsDistinct R2c6bbb494ae7dc52.value.companions = true ∧
    Rdb5b4a0f9619b03a.value.test = ContrastDetectabilityTest.hwoReflected ∧
    Rdb5b4a0f9619b03a.value.count = 28 ∧
    R8efef4710824dbcf.value.test = ContrastDetectabilityTest.metisThermalMBand ∧
    R8efef4710824dbcf.value.companions.length = 6 ∧
    hipCompanionsDistinct R8efef4710824dbcf.value.companions = true := by
  decide +kernel

end Organum
