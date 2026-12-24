import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_10983_intake : Intake :=
  { source := "sha256:8b0a08c323aa4120a2f9fa0d98bfd177337a367e4c460945eb080c2910de0225", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+fd508ae78ae9", submitter := "organum-reader" }

/-- A result for a family of models or dispersions indexed by an integer order `N`.
    It is derived in the paper or taken from cited work. `holdsFor N` says for which
    orders the source states the result, and `result N` is the result at order `N`.
    Unlike a single-valued record, the recorded value is a function of the order. -/
structure OrderIndexedResult (α : Type) where
  subject  : String
  holdsFor : Nat → Bool
  result   : Nat → α
  method   : String
  source   : String

/-- The middle band of a three-band model near a critical point. `isolated` says whether
    it is nondegenerate with the other two bands. `saddleOrder` is the order of its saddle:
    the degree of the first nonzero term of its energy expanded about the point. -/
structure MiddleBandSaddle where
  isolated    : Bool
  saddleOrder : Nat

/-- A power-law density of states near a critical energy `E_c`:
    ρ(E) ∝ |E - E_c| ^ exponent. -/
structure DOSPowerLaw where
  exponent : Rat

/-- That a quantity of a model is invariant under an active rotation of momentum (or of the
    probe wavevector) by `angleInPi` × π radians, as derived for that model. -/
structure RotationInvariance where
  model      : String
  quantity   : String
  angleInPi  : Rat
  conditions : String
  method     : String

/-- A quantity has `N`-fold rotational symmetry when it is invariant under a rotation by 2π/N,
    that is, when the invariance angle in units of π times `N` equals 2. -/
abbrev HasRotationalSymmetryOfOrder (N : Nat) (r : RotationInvariance) : Prop :=
  r.angleInPi * (N : Rat) = 2

/-- A polynomial order in momentum, named the way papers state it ("through quadratic order"). -/
inductive NamedMomentumOrder where
  | linear
  | quadratic
  | cubic
  | quartic

/-- A periodic-lattice realization of a continuum Bloch Hamiltonian. It records the sites per
    unit cell, whether hopping runs within and between cells, and the momentum order through
    which the lattice Bloch Hamiltonian, expanded about `expansionPoint`, agrees with the
    continuum model. -/
structure LatticeRealization where
  lattice          : String
  sitesPerCell     : List String
  intracellHopping : Bool
  intercellHopping : Bool
  expansionPoint   : String
  agreesThrough    : NamedMomentumOrder
  continuumModel   : String

/-- The leading term of a band energy expanded about a critical point, in polar coordinates
    (p, θ): coefficient × p ^ radialDegree × angularFactor, plus a remainder of order
    p ^ remainderDegree. -/
structure CriticalPointExpansion where
  band            : String
  point           : String
  radialDegree    : Nat
  angularFactor   : String
  coefficient     : String
  remainderDegree : Nat
  method          : String

/-- The order of a saddle, in the paper's usage: the degree of the first nonzero term of the
    energy expansion. -/
def CriticalPointExpansion.saddleOrder (e : CriticalPointExpansion) : Nat := e.radialDegree

/-- Chern numbers of three bands, in ascending energy order. -/
structure BandChernTriple where
  lower  : Int
  middle : Int
  upper  : Int

/-- One parameter regime of a Chern phase diagram, with the band Chern numbers in it. -/
structure ChernPhase where
  regime : String
  chern  : BandChernTriple

/-- A band Chern phase diagram of a model. -/
structure ChernPhaseDiagram where
  model      : String
  conditions : String
  phases     : List ChernPhase
  method     : String

/-- Middle band of the explicit C_N models (N ≥ 3): isolated, with a saddle of order N at the origin. -/
def R4ead7ef90c13a2b3 : Record (OrderIndexedResult MiddleBandSaddle) :=
  { value :=
      { subject := "middle band at the origin of the explicit C_N three-band models: F = w z^(N-2), G = i v conj(z); or for odd N, F = i v conj(z), G = w z^s with s = (N-1)/2; real nonzero v, w; constant M ≠ 0"
        holdsFor := fun N => decide (3 ≤ N)
        result := fun N => { isolated := true, saddleOrder := N }
        method := "analytic: small root of the characteristic cubic, E_0 = -det H / M^2 plus higher order; nondegeneracy from vanishing two-by-two minors"
        source := "this paper" }
    intake := arXiv_2612_10983_intake }

/-- DOS exponent 2/N - 1 for an order-N saddle (N > 2), cited from Shtyk, Goldstein and Chamon. -/
def Ref44f9b2a7150ebc : Record (OrderIndexedResult DOSPowerLaw) :=
  { value :=
      { subject := "density of states per unit area of one band near a saddle with leading dispersion C k^N cos(N θ + χ), C ≠ 0, energy measured from the saddle energy"
        holdsFor := fun N => decide (N > 2)
        result := fun N => { exponent := 2 / (N : Rat) - 1 }
        method := "radial and angular integration of the delta function over a disk about the saddle"
        source := "Shtyk, Goldstein, and Chamon, their Eq. (6) (cited); recovered in this paper's appendix" }
    intake := arXiv_2612_10983_intake }

/-- Energy spectrum of H_5: invariant under a rotation by 2π/5. -/
def R38396ebf35d41963 : Record RotationInvariance :=
  { value :=
      { model := "fivefold continuum Hamiltonian H_5 with F = i v conj(z) and G = w z^2"
        quantity := "energy spectrum (all three band energies)"
        angleInPi := (2 : Rat) / 5
        conditions := "real v, w, M"
        method := "orbital covariance U_5 H_5(k) U_5^dagger = H_5(R k)" }
    intake := arXiv_2612_10983_intake }

/-- Berry curvature of each isolated band of H_5: invariant under a rotation by 2π/5. -/
def R0e0f80b5d45a994e : Record RotationInvariance :=
  { value :=
      { model := "fivefold continuum Hamiltonian H_5 with F = i v conj(z) and G = w z^2"
        quantity := "Berry curvature of each isolated band"
        angleInPi := (2 : Rat) / 5
        conditions := "band isolated"
        method := "unitary rotation applied to the eigenprojector curvature formula" }
    intake := arXiv_2612_10983_intake }

/-- Longitudinal dielectric function of H_5: invariant under a probe rotation by 2π/5. -/
def Rdd3df2beb2d3df98 : Record RotationInvariance :=
  { value :=
      { model := "fivefold continuum Hamiltonian H_5 with F = i v conj(z) and G = w z^2"
        quantity := "longitudinal dielectric function as a function of the probe wavevector"
        angleInPi := (2 : Rat) / 5
        conditions := "any frequency; rotation-invariant integration domain and regulator; random phase approximation"
        method := "rotation of the integration variable in the Lindhard polarizability" }
    intake := arXiv_2612_10983_intake }

/-- The three-site square-lattice realization: agrees with H_5 through quadratic order near Γ. -/
def Rf151b44814302569 : Record LatticeRealization :=
  { value :=
      { lattice := "square lattice of unit spacing, Bloch Hamiltonian H_sq with constant mass M"
        sitesPerCell := ["A", "B", "C"]
        intracellHopping := true
        intercellHopping := true
        expansionPoint := "zone center Gamma"
        agreesThrough := NamedMomentumOrder.quadratic
        continuumModel := "fivefold continuum Hamiltonian H_5" }
    intake := arXiv_2612_10983_intake }

/-- Lattice middle band at Γ: leading term p^5 sin(5θ), remainder of order p^7. -/
def Rc8b9b0e2f8e00e03 : Record CriticalPointExpansion :=
  { value :=
      { band := "middle band E_0 of the constant-mass square-lattice model H_sq"
        point := "Gamma, momentum p measured from the zone center"
        radialDegree := 5
        angularFactor := "sin(5θ)"
        coefficient := "-v w^2 / M^2"
        remainderDegree := 7
        method := "expansion of the exact middle eigenvalue" }
    intake := arXiv_2612_10983_intake }

/-- Chern phase diagram of the continuum model with quartic mass M(k) = M_0 - B k^4. -/
def Reecb571b986d217c : Record ChernPhaseDiagram :=
  { value :=
      { model := "regularized fivefold continuum Hamiltonian H_reg = H_5 with M replaced by M(k) = M_0 - B k^4"
        conditions := "v, w ≠ 0; positive B; M_c = 4 B v^4 / w^4"
        phases :=
          [ { regime := "M_0 < 0", chern := { lower := 0, middle := 0, upper := 0 } },
            { regime := "0 < M_0 < M_c", chern := { lower := -1, middle := 0, upper := 1 } },
            { regime := "M_0 > M_c", chern := { lower := 4, middle := 0, upper := -4 } } ]
        method := "gap-preserving deformations to solvable limits" }
    intake := arXiv_2612_10983_intake }

/-- Claim 1: For every $N\geq 3$, an isolated middle band has a van Hove singularity with density of states $ρ(E)\propto |E|^{2/N-1}$.
    For every N ≥ 3, the paper derives a model whose middle band is isolated and has a saddle
    of order N. The cited DOS law for an order-N saddle (N > 2) has exponent 2/N - 1. -/
theorem arXiv_2612_10983_claim_1 :
    ∀ N : Nat, 3 ≤ N →
      R4ead7ef90c13a2b3.value.holdsFor N = true ∧
      (R4ead7ef90c13a2b3.value.result N).isolated = true ∧
      (R4ead7ef90c13a2b3.value.result N).saddleOrder = N ∧
      Ref44f9b2a7150ebc.value.holdsFor (R4ead7ef90c13a2b3.value.result N).saddleOrder = true ∧
      (Ref44f9b2a7150ebc.value.result
          (R4ead7ef90c13a2b3.value.result N).saddleOrder).exponent = 2 / (N : Rat) - 1 := by
  intro N h
  refine ⟨?_, rfl, rfl, ?_, rfl⟩
  · show decide (3 ≤ N) = true
    exact decide_eq_true h
  · show decide (N > 2) = true
    exact decide_eq_true (by omega)

/-- Claim 2: Physical quantities including the energy spectrum, Berry curvature, and dielectric function are shown to exhibit fivefold rotational symmetry.
    Each of the three quantities is invariant under a rotation by 2π/5. -/
theorem arXiv_2612_10983_claim_2 :
    HasRotationalSymmetryOfOrder 5 R38396ebf35d41963.value ∧
    HasRotationalSymmetryOfOrder 5 R0e0f80b5d45a994e.value ∧
    HasRotationalSymmetryOfOrder 5 Rdd3df2beb2d3df98.value :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- Claim 3: A lattice regularization with short-range hopping within and between three-site square-lattice cells reproduces the continuum Hamiltonian through quadratic order near the zone center and yields a fifth-order van Hove saddle.
    not stated: short-range: the paper lists the hopping displacements but gives no criterion for when a hopping counts as short-range. -/
theorem arXiv_2612_10983_claim_3 :
    Rf151b44814302569.value.sitesPerCell.length = 3 ∧
    Rf151b44814302569.value.intracellHopping = true ∧
    Rf151b44814302569.value.intercellHopping = true ∧
    Rf151b44814302569.value.agreesThrough = NamedMomentumOrder.quadratic ∧
    Rc8b9b0e2f8e00e03.value.saddleOrder = 5 :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 4: A quartic mass yields continuum lower-band Chern numbers $C_-=0,-1,4$.
    The phases of the quartic-mass Chern diagram have lower-band Chern numbers 0, -1 and 4. -/
theorem arXiv_2612_10983_claim_4 :
    Reecb571b986d217c.value.phases.map (fun p => p.chern.lower) = [0, -1, 4] :=
  rfl

end Organum
