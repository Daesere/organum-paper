import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_03274_intake : Intake :=
  { source := "sha256:d8f1743e47a0ba857e34375ff389fd6797515ea00bad4f786b2d67bc220a683a", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- The axes in which the position and velocity errors about a periodic orbit are
    resolved when the state transition matrix is expressed in them. -/
inductive OrbitErrorAxes where
  /-- the synodic (rotating) axes of the restricted three-body problem -/
  | synodicAxes
  /-- radial/in-track/cross-track (RIC) axes attached to the spacecraft -/
  | radialInTrackCrossTrack
  /-- the Floquet frame, in which the state transition matrix is an exponential -/
  | floquetFrame
  deriving DecidableEq, Repr

/-- The largest modulus that any eigenvalue of a periodic orbit's state transition
    matrix reaches during one period, with the errors resolved in given axes.
    Differs from a bare `StatedQuantity` by fixing the axes, the orbit and the
    time window the maximum is taken over, since this quantity changes with the axes. -/
structure IntraPeriodMaxEigenvalueModulus where
  /-- the periodic orbit -/
  orbit : String
  /-- the axes the errors are resolved in -/
  axes : OrbitErrorAxes
  /-- the error state the matrix acts on -/
  errorState : String
  /-- the time window over which the maximum is taken -/
  window : String
  /-- the largest eigenvalue modulus as stated -/
  maxModulus : StatedQuantity
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A reported comparison of the norm of a periodic orbit's state transition matrix
    between two choices of axes, as the text words its outcome. Differs from a
    numerical difference by holding only the stated qualitative result. -/
structure StmNormAxesComparison where
  /-- the periodic orbit -/
  orbit : String
  /-- the first axes -/
  axesA : OrbitErrorAxes
  /-- the second axes -/
  axesB : OrbitErrorAxes
  /-- which norm, over which times -/
  quantity : String
  /-- true when the text states the norm is identical in the two axes -/
  statedIdentical : Bool
  /-- where the finding comes from -/
  provenance : String

/-- Whether a periodic orbit's monodromy matrix has all its eigenvalues on the unit
    circle (spectral stability), as the text states it. -/
structure MonodromyUnitCircleStatus where
  /-- the periodic orbit -/
  orbit : String
  /-- true when all monodromy eigenvalues are stated to lie on the unit circle -/
  allEigenvaluesOnUnitCircle : Bool
  /-- where the finding comes from -/
  provenance : String

/-- The tally of a benchmark that recomputes published orbit indices: how many
    orbits and published indices there are, how many orbits were identified, and
    how the published indices on identified orbits compare with the recomputed ones. -/
structure PublishedIndexBenchmarkTally where
  /-- the benchmark set -/
  benchmark : String
  /-- the source of the published indices -/
  reference : String
  /-- when an orbit counts as identified -/
  identification : String
  /-- number of benchmark orbits -/
  orbits : Nat
  /-- number of identified orbits -/
  identifiedOrbits : Nat
  /-- number of published indices -/
  publishedIndices : Nat
  /-- number of published indices on identified orbits -/
  onIdentifiedOrbits : Nat
  /-- number of those that agree with the recomputed index -/
  agreements : Nat
  /-- number of those that disagree -/
  disagreements : Nat
  /-- number of those that cannot be decided -/
  undecided : Nat
  /-- number of published indices of unidentified orbits -/
  onUnidentifiedOrbits : Nat

/-- The outcome for a published index on an identified orbit that is not reproduced. -/
inductive IndexBenchmarkOutcome where
  /-- the recomputed index differs from the published one -/
  | disagreement
  /-- the comparison cannot be decided at the precision of the table -/
  | undecided
  deriving DecidableEq, Repr

/-- The explanation a paper gives for a published orbit index it does not reproduce. -/
inductive UnreproducedIndexReason where
  /-- the orbit lies near a degenerate family member, and the published index is
      the index on the other side of that member -/
  | publishedMatchesOtherSideOfDegenerateMember
  /-- the tabulated data cannot distinguish the orbit from a degenerate one, so both
      neighbouring indices are legitimate -/
  | indistinguishableFromDegenerateAtTablePrecision
  /-- the iteration formula for covers gives the recomputed value -/
  | iterationFormulaGivesComputedValue
  deriving DecidableEq, Repr

/-- A published orbit index, on an identified orbit, that a recomputation does not
    reproduce: the published and computed values, the outcome, and the explanation
    the paper gives for it, if any. -/
structure UnreproducedPublishedIndex where
  /-- the orbit -/
  orbit : String
  /-- the benchmark row, when the text gives one -/
  benchmarkRow : Option Nat
  /-- the published index -/
  publishedIndex : Nat
  /-- the index computed on the refined representative -/
  computedIndex : Nat
  /-- disagreement or undecided -/
  outcome : IndexBenchmarkOutcome
  /-- the explanation the paper gives, if any -/
  explanation : Option UnreproducedIndexReason
  /-- where the finding comes from -/
  provenance : String

/-- the Earth-Moon orbit of the paper's example. -/
private def droOrbit : String :=
  "planar Earth-Moon distant retrograde orbit of the circular restricted three-body problem"

/-- Largest intra-period eigenvalue modulus with errors in synodic axes. -/
def Ref508af09003ec14 : Record IntraPeriodMaxEigenvalueModulus :=
  { value :=
      { orbit := droOrbit
        axes := OrbitErrorAxes.synodicAxes
        errorState := "position and velocity errors relative to the synodic frame, resolved in the given axes"
        window := "one period"
        maxModulus := { value := (19.6 : Rat), unit := "dimensionless", approximate := false }
        method := "eigenvalues of the state transition matrix expressed in the given axes, followed over one period"
        provenance := "this paper, numerical computation" },
    intake := arXiv_2612_03274_intake }

/-- Largest intra-period eigenvalue modulus with errors in RIC axes. -/
def Rae724b5c90830531 : Record IntraPeriodMaxEigenvalueModulus :=
  { value :=
      { orbit := droOrbit
        axes := OrbitErrorAxes.radialInTrackCrossTrack
        errorState := "position and velocity errors relative to the synodic frame, resolved in the given axes"
        window := "one period"
        maxModulus := { value := (9.4 : Rat), unit := "dimensionless", approximate := false }
        method := "eigenvalues of the state transition matrix expressed in the given axes, followed over one period"
        provenance := "this paper, numerical computation" },
    intake := arXiv_2612_03274_intake }

/-- The STM norm compared between synodic and RIC axes. -/
def Rbf9e623a3a02cdbf : Record StmNormAxesComparison :=
  { value :=
      { orbit := droOrbit
        axesA := OrbitErrorAxes.synodicAxes
        axesB := OrbitErrorAxes.radialInTrackCrossTrack
        quantity := "spectral norm of the state transition matrix during one period"
        statedIdentical := true
        provenance := "this paper, numerical computation" },
    intake := arXiv_2612_03274_intake }

/-- Spectral stability of the example orbit. -/
def R205ddddbb6eb3393 : Record MonodromyUnitCircleStatus :=
  { value :=
      { orbit := droOrbit
        allEigenvaluesOnUnitCircle := true
        provenance := "this paper, numerical computation" },
    intake := arXiv_2612_03274_intake }

/-- The benchmark tally against the published indices. -/
def R001b8161ab4c1f21 : Record PublishedIndexBenchmarkTally :=
  { value :=
      { benchmark := "periodic orbits of the circular restricted three-body problem with integer index in the supplementary tables of Moreno et al. for the Jupiter-Europa and Saturn-Enceladus systems, with the halo-polar orbits and cover rows of its appendix"
        reference := "published Conley-Zehnder indices of Moreno et al."
        identification := "refined orbit matches the tabulated Jacobi constant and initial x coordinate within the thresholds of the paper"
        orbits := 175
        identifiedOrbits := 172
        publishedIndices := 187
        onIdentifiedOrbits := 184
        agreements := 180
        disagreements := 3
        undecided := 1
        onUnidentifiedOrbits := 3 },
    intake := arXiv_2612_03274_intake }

/-- Benchmark row 18, near a degenerate member. -/
def Rf19b6281a988c8d9 : Record UnreproducedPublishedIndex :=
  { value :=
      { orbit := "Jupiter-Europa planar DPO family member"
        benchmarkRow := some 18
        publishedIndex := 6
        computedIndex := 5
        outcome := IndexBenchmarkOutcome.disagreement
        explanation := some UnreproducedIndexReason.publishedMatchesOtherSideOfDegenerateMember
        provenance := "this paper, recomputation against published table" },
    intake := arXiv_2612_03274_intake }

/-- Benchmark row 86, near a degenerate member at a turning point of the Jacobi constant. -/
def Rdccac0e246df3155 : Record UnreproducedPublishedIndex :=
  { value :=
      { orbit := "Jupiter-Europa xz-symmetric branch from the third cover of g-LPO one"
        benchmarkRow := some 86
        publishedIndex := 14
        computedIndex := 13
        outcome := IndexBenchmarkOutcome.disagreement
        explanation := some UnreproducedIndexReason.publishedMatchesOtherSideOfDegenerateMember
        provenance := "this paper, recomputation against published table" },
    intake := arXiv_2612_03274_intake }

/-- Benchmark row 162, undecided. -/
def R5f91a5bff70e0a27 : Record UnreproducedPublishedIndex :=
  { value :=
      { orbit := "Saturn-Enceladus Green family member, xz-symmetric"
        benchmarkRow := some 162
        publishedIndex := 14
        computedIndex := 13
        outcome := IndexBenchmarkOutcome.undecided
        explanation := some UnreproducedIndexReason.indistinguishableFromDegenerateAtTablePrecision
        provenance := "this paper, recomputation against published table" },
    intake := arXiv_2612_03274_intake }

/-- The 6-fold cover of a halo-polar orbit. -/
def Rf48277b6c64e95f9 : Record UnreproducedPublishedIndex :=
  { value :=
      { orbit := "the 6-fold cover of the halo--polar orbit, Saturn-Enceladus"
        benchmarkRow := none
        publishedIndex := 18
        computedIndex := 20
        outcome := IndexBenchmarkOutcome.disagreement
        explanation := some UnreproducedIndexReason.iterationFormulaGivesComputedValue
        provenance := "this paper, direct count on the cover path, checked against the iteration formula" },
    intake := arXiv_2612_03274_intake }

/-- the published indices on identified orbits that are not reproduced. -/
private def remainingIndices : List UnreproducedPublishedIndex :=
  [Rf19b6281a988c8d9.value, Rdccac0e246df3155.value, R5f91a5bff70e0a27.value,
   Rf48277b6c64e95f9.value]

/-!
Claim 1: We show that these eigenvalues depend on the frame in which the errors are expressed, even among physically realizable periodic orthogonal frames; singular values, by contrast, are unchanged under orthogonal frame changes.
No theorem: the second half is a general mathematical proposition about all
orthogonal frames, proved by matrix algebra, not a statement over observations;
stating it over the one recorded orbit would weaken it.

Claim 3: In orthogonal or symplectic frames, excursions are sufficient but not necessary indicators of error amplification, and when the transverse monodromy is semisimple and elliptic they can be removed by a contractible periodic symplectic change of frame.
No theorem: a mathematical theorem about all frames and symplectic paths, not over records.

Claim 4: Their content invariant under contractible symplectic changes of frame is the Conley-Zehnder index, the signed count of eigenvalue passages through 1.
No theorem: a mathematical statement about homotopy classes of symplectic paths, not over records.
-/

/-- Claim 2: For a stable Earth-Moon distant retrograde orbit, the largest intra-period eigenvalue modulus is 19.6 in synodic axes and 9.4 in radial/in-track/cross-track axes, while the STM norm is identical.
    Stated over the records: the orbit's monodromy has all eigenvalues on the unit
    circle, the maxima are 19.6 (synodic) and 9.4 (RIC), and the norm is stated
    identical in the two axes. -/
theorem arXiv_2612_03274_claim_2 :
    R205ddddbb6eb3393.value.allEigenvaluesOnUnitCircle = true ∧
    Ref508af09003ec14.value.axes = OrbitErrorAxes.synodicAxes ∧
    Ref508af09003ec14.value.maxModulus.value = (19.6 : Rat) ∧
    Rae724b5c90830531.value.axes = OrbitErrorAxes.radialInTrackCrossTrack ∧
    Rae724b5c90830531.value.maxModulus.value = (9.4 : Rat) ∧
    Rbf9e623a3a02cdbf.value.axesA = OrbitErrorAxes.synodicAxes ∧
    Rbf9e623a3a02cdbf.value.axesB = OrbitErrorAxes.radialInTrackCrossTrack ∧
    Rbf9e623a3a02cdbf.value.statedIdentical = true := by
  decide +kernel

/-- Claim 5: it reproduces 180 of the 184 published indices of identified orbits, and the few remaining differences are accounted for.
    Stated over the tally and the four unreproduced indices: 180 agreements of 184
    published indices on identified orbits; the remaining ones number 184 - 180,
    split into the recorded disagreements and undecided cases, and each carries an
    explanation given in the paper.
    not stated: few: the paper gives no threshold for "few"; only the count of four is proved. -/
theorem arXiv_2612_03274_claim_5 :
    R001b8161ab4c1f21.value.onIdentifiedOrbits = 184 ∧
    R001b8161ab4c1f21.value.agreements = 180 ∧
    remainingIndices.length =
      R001b8161ab4c1f21.value.onIdentifiedOrbits - R001b8161ab4c1f21.value.agreements ∧
    R001b8161ab4c1f21.value.disagreements + R001b8161ab4c1f21.value.undecided =
      R001b8161ab4c1f21.value.onIdentifiedOrbits - R001b8161ab4c1f21.value.agreements ∧
    (remainingIndices.filter
      (fun r => decide (r.outcome = IndexBenchmarkOutcome.disagreement))).length =
      R001b8161ab4c1f21.value.disagreements ∧
    (remainingIndices.filter
      (fun r => decide (r.outcome = IndexBenchmarkOutcome.undecided))).length =
      R001b8161ab4c1f21.value.undecided ∧
    remainingIndices.all (fun r => r.explanation.isSome) = true := by
  decide +kernel

end Organum
