import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_32103_intake : Intake :=
  { source := "sha256:fd8dac065e4a3a20e21c54cea5920d085042697c7c19ae433267d7a0593c1e40", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- the physical system a record of this file is about. -/
inductive StudiedSystem where
  /-- a NiPS3 bilayer whose two layers are twisted by 21 degrees, in the converged zigzag
      state with coplanar, nonparallel layer Néel vectors studied in the paper -/
  | twistedBilayerNiPSThree
  deriving DecidableEq, Repr

/-- how a recorded finding was obtained. -/
inductive CalculationMethod where
  /-- symmetry analysis of the assumed nonrelativistic spin space group (spin-orbit coupling neglected) -/
  | nonrelativisticSpinSpaceGroupAnalysis
  /-- self-consistent noncollinear first-principles calculation without spin-orbit coupling,
      Ni moment directions relaxed without constraints -/
  | firstPrinciplesNoncollinearWithoutSOC
  /-- interband linear-response calculation of the z-polarized spin current with the full spinor
      Wannier Hamiltonian -/
  | spinorWannierLinearResponse
  deriving DecidableEq, Repr

/-- the sign by which a symmetry operation multiplies a quantity (momentum component, spin
    expectation value, or perpendicular field). -/
inductive SpinGroupSign where
  /-- the quantity is kept -/
  | plus
  /-- the quantity is reversed -/
  | minus
  deriving DecidableEq, Repr

/-- whether a symmetry operation is unitary or antiunitary. -/
inductive OperationUnitarity where
  /-- unitary -/
  | unitary
  /-- antiunitary -/
  | antiunitary
  deriving DecidableEq, Repr

/-- the translation part of a spin-space-group representative, modulo magnetic lattice vectors. -/
inductive OperationTranslationPart where
  /-- no translation -/
  | zero
  /-- the in-plane half-translation tau = (1/2, 1/2, 0) in fractional coordinates, which
      exchanges the two magnetic sublattices -/
  | inPlaneHalfTranslationTau
  deriving DecidableEq, Repr

/-- the paper's names for the eight representatives of the nonrelativistic spin space group. -/
inductive SpinOperationName where
  /-- the identity -/
  | identity
  /-- C = [C2z^s T || E] -/
  | C
  /-- G = {C2z^s || E | tau} -/
  | G
  /-- A = T {E | tau} -/
  | A
  /-- B C -/
  | BC
  /-- B = [C2y^s || C2y] -/
  | B
  /-- B A -/
  | BA
  /-- B G -/
  | BG
  deriving DecidableEq, Repr

/-- the spatial rotation part of a symmetry operation. -/
inductive SpatialRotationPart where
  /-- identity rotation E -/
  | identity
  /-- twofold rotation about the in-plane y axis, mapping (x,y,z) to (-x,y,-z) -/
  | twofoldAboutY
  deriving DecidableEq, Repr

/-- the action of one representative of a nonrelativistic spin space group on in-plane
    momentum components, on the expectation values of the three physical spin components,
    and on a uniform perpendicular electric field, each as the sign it multiplies them by. -/
structure SpinSpaceOperationAction where
  /-- which representative -/
  name : SpinOperationName
  /-- unitary or antiunitary -/
  unitarity : OperationUnitarity
  /-- translation part -/
  translation : OperationTranslationPart
  /-- action on k_x -/
  kx : SpinGroupSign
  /-- action on k_y -/
  ky : SpinGroupSign
  /-- action on S_x -/
  sx : SpinGroupSign
  /-- action on S_y -/
  sy : SpinGroupSign
  /-- action on S_z (z normal to the spin plane) -/
  sz : SpinGroupSign
  /-- action on the perpendicular field E_perp -/
  perpendicularField : SpinGroupSign

/-- a row of the symmetry table of a system: one operation's action, as determined by the
    stated method. -/
structure ComputedSymmetryAction where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- the action -/
  action : SpinSpaceOperationAction

/-- an in-plane momentum axis. -/
inductive InPlaneAxis where
  /-- k_x -/
  | x
  /-- k_y -/
  | y
  deriving DecidableEq, Repr

/-- the sign by which an operation multiplies the momentum component along an axis. -/
def SpinSpaceOperationAction.momentumSign (a : SpinSpaceOperationAction) : InPlaneAxis → SpinGroupSign
  | .x => a.kx
  | .y => a.ky

/-- whether the operation pairs a state at k with spin up with a state at -k with spin down:
    it reverses both in-plane momentum components and S_z. -/
def SpinSpaceOperationAction.pairsOppositeSpinAtOppositeMomenta (a : SpinSpaceOperationAction) : Bool :=
  a.kx == .minus && a.ky == .minus && a.sz == .minus

/-- whether the operation allows a term linear in the momentum component along `i` in the
    signed splitting Delta_p = (eps_+ - eps_-)/2 of two S_z-labelled branches. The operation
    sends (k, s) to an equal-energy state at the image momentum with spin sign multiplied by
    the S_z action, so Delta_p(image k) = (S_z sign) Delta_p(k) (the paper's Eqs. 1-2); a
    linear coefficient v_i survives iff the momentum sign along `i` equals the S_z sign. -/
def SpinSpaceOperationAction.allowsLinearSplitting (a : SpinSpaceOperationAction) (i : InPlaneAxis) : Bool :=
  a.momentumSign i == a.sz

/-- whether the operation maps a fixed perpendicular field to itself, so that it remains a
    symmetry at fixed nonzero field. -/
def SpinSpaceOperationAction.preservedAtFixedField (a : SpinSpaceOperationAction) : Bool :=
  a.perpendicularField == .plus

/-- row 1 of the symmetry table: the identity. -/
def Radc588371225ad0e : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .identity, unitarity := .unitary, translation := .zero,
            kx := .plus, ky := .plus, sx := .plus, sy := .plus, sz := .plus,
            perpendicularField := .plus } },
    intake := arXiv_2611_32103_intake }

/-- row 2 of the symmetry table: C. -/
def Ra7f26dae320b8557 : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .C, unitarity := .antiunitary, translation := .zero,
            kx := .minus, ky := .minus, sx := .plus, sy := .plus, sz := .minus,
            perpendicularField := .plus } },
    intake := arXiv_2611_32103_intake }

/-- row 3 of the symmetry table: G. -/
def Ra2c57b9b78d9f91a : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .G, unitarity := .unitary, translation := .inPlaneHalfTranslationTau,
            kx := .plus, ky := .plus, sx := .minus, sy := .minus, sz := .plus,
            perpendicularField := .plus } },
    intake := arXiv_2611_32103_intake }

/-- row 4 of the symmetry table: A, the antiunitary half-translation. -/
def R9ae9abcdf8d522ae : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .A, unitarity := .antiunitary, translation := .inPlaneHalfTranslationTau,
            kx := .minus, ky := .minus, sx := .minus, sy := .minus, sz := .minus,
            perpendicularField := .plus } },
    intake := arXiv_2611_32103_intake }

/-- row 5 of the symmetry table: B C. -/
def Rf5e8b20482966fb8 : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .BC, unitarity := .antiunitary, translation := .zero,
            kx := .plus, ky := .minus, sx := .minus, sy := .plus, sz := .plus,
            perpendicularField := .minus } },
    intake := arXiv_2611_32103_intake }

/-- row 6 of the symmetry table: B, the layer-exchanging twofold operation. -/
def Rd2f9d90ff34d0e3c : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .B, unitarity := .unitary, translation := .zero,
            kx := .minus, ky := .plus, sx := .minus, sy := .plus, sz := .minus,
            perpendicularField := .minus } },
    intake := arXiv_2611_32103_intake }

/-- row 7 of the symmetry table: B A. -/
def R823f4caefbb93163 : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .BA, unitarity := .antiunitary, translation := .inPlaneHalfTranslationTau,
            kx := .plus, ky := .minus, sx := .plus, sy := .minus, sz := .plus,
            perpendicularField := .minus } },
    intake := arXiv_2611_32103_intake }

/-- row 8 of the symmetry table: B G. -/
def Reee37499bd9d1ee7 : Record ComputedSymmetryAction :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        action :=
          { name := .BG, unitarity := .unitary, translation := .inPlaneHalfTranslationTau,
            kx := .minus, ky := .plus, sx := .plus, sy := .minus, sz := .minus,
            perpendicularField := .minus } },
    intake := arXiv_2611_32103_intake }

/-- the eight recorded table rows, as actions. -/
def arXiv_2611_32103_table : List SpinSpaceOperationAction :=
  [Radc588371225ad0e.value.action, Ra7f26dae320b8557.value.action, Ra2c57b9b78d9f91a.value.action,
   R9ae9abcdf8d522ae.value.action, Rf5e8b20482966fb8.value.action, Rd2f9d90ff34d0e3c.value.action,
   R823f4caefbb93163.value.action, Reee37499bd9d1ee7.value.action]

/-- which symmetry operations of a bilayer exchange its two layers, and their common spatial part. -/
structure LayerExchangeFinding where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- the common spatial rotation part of the layer-exchanging operations -/
  spatialPart : SpatialRotationPart
  /-- the layer-exchanging operations -/
  exchangingOperations : List SpinOperationName

/-- the operations with spatial part C2y exchange the two layers. -/
def Rec5af7075f63f888 : Record LayerExchangeFinding :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        spatialPart := .twofoldAboutY,
        exchangingOperations := [.BC, .B, .BA, .BG] },
    intake := arXiv_2611_32103_intake }

/-- a perpendicular-field condition of a calculation, as stated without field values. -/
inductive PerpendicularFieldRegime where
  /-- zero perpendicular field -/
  | zero
  /-- the sampled nonzero perpendicular fields -/
  | sampledNonzero
  /-- the sampled range of positive perpendicular fields -/
  | sampledPositiveRange
  deriving DecidableEq, Repr

/-- where the crossing of the two opposite-S_z branches near Gamma lies. -/
inductive NodalCrossingLocation where
  /-- the nodal line lies along k_x = 0 -/
  | nodalLineAlongKxZero
  /-- on the cut k_y = const through P = (0, k_y) the bands are asymmetric about P and their
      crossing is shifted away from P along k_x -/
  | crossingOnOffsetCutShiftedAwayFromPAlongKx
  deriving DecidableEq, Repr

/-- a reported location of the spin-branch crossing at a field regime. -/
structure NodalCrossingFinding where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- field condition -/
  field : PerpendicularFieldRegime
  /-- the crossing location -/
  crossing : NodalCrossingLocation

/-- the qualitative shape of spin-resolved isoenergy contours near the crossing at Gamma. -/
inductive ContourProfile where
  /-- two lobes of opposite S_z on either side of Gamma -/
  | twoLobed
  /-- a tilted, distorted S-shaped profile -/
  | tiltedDistortedSShaped
  deriving DecidableEq, Repr

/-- a reported evolution of contour shape across the sampled perpendicular fields. -/
structure ContourProfileEvolution where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- the profile the evolution starts from -/
  initialProfile : ContourProfile
  /-- the profile the evolution ends in -/
  finalProfile : ContourProfile

/-- zero field: nodal line along k_x = 0. -/
def R1fce2f7639bde885 : Record NodalCrossingFinding :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .firstPrinciplesNoncollinearWithoutSOC,
        field := .zero,
        crossing := .nodalLineAlongKxZero },
    intake := arXiv_2611_32103_intake }

/-- nonzero fields: crossing on the offset cut shifts away from P along k_x. -/
def Rcdedc9c1857fa8d4 : Record NodalCrossingFinding :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .firstPrinciplesNoncollinearWithoutSOC,
        field := .sampledNonzero,
        crossing := .crossingOnOffsetCutShiftedAwayFromPAlongKx },
    intake := arXiv_2611_32103_intake }

/-- contours evolve from two-lobed into tilted, distorted S-shaped. -/
def R178f598b4c538a16 : Record ContourProfileEvolution :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .firstPrinciplesNoncollinearWithoutSOC,
        initialProfile := .twoLobed,
        finalProfile := .tiltedDistortedSShaped },
    intake := arXiv_2611_32103_intake }

/-- the status of the diagonal z-polarized spin-conductivity components sigma_xx^z, sigma_yy^z. -/
inductive DiagonalSpinConductivityStatus where
  /-- required to vanish by ideal B symmetry -/
  | vanishRequiredByIdealB
  /-- appreciable relative to the off-diagonal response (no threshold given) -/
  | appreciableRelativeToOffDiagonal
  deriving DecidableEq, Repr

/-- a reported status of the diagonal spin conductivities at a field regime. -/
structure DiagonalSpinConductivityFinding where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- field condition -/
  field : PerpendicularFieldRegime
  /-- the energy (eV) at which the response is evaluated, if stated -/
  energyEV : Option Rat
  /-- the status -/
  status : DiagonalSpinConductivityStatus

/-- zero field: ideal B requires sigma_xx^z = sigma_yy^z = 0. -/
def R89d024a640452d4c : Record DiagonalSpinConductivityFinding :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .nonrelativisticSpinSpaceGroupAnalysis,
        field := .zero,
        energyEV := none,
        status := .vanishRequiredByIdealB },
    intake := arXiv_2611_32103_intake }

/-- sampled positive fields: diagonal entries appreciable relative to off-diagonal response. -/
def R2672dce98e454354 : Record DiagonalSpinConductivityFinding :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .spinorWannierLinearResponse,
        field := .sampledPositiveRange,
        energyEV := some (-3.12265 : Rat),
        status := .appreciableRelativeToOffDiagonal },
    intake := arXiv_2611_32103_intake }

/-- the driving-field direction phi_0 (degrees from +x) maximizing the signed effective
    transverse z-polarized spin conductivity sigma_SH,eff^z(phi), at a perpendicular field given
    as the electron potential-energy slope e E_perp in eV/Angstrom. -/
structure TransverseResponseMaximumAtField where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- perpendicular field, eV/Angstrom -/
  fieldEVPerAngstrom : Rat
  /-- energy at which the response is evaluated, eV -/
  energyEV : Rat
  /-- phi_0, degrees -/
  maximizingDriveAngleDeg : Rat

/-- phi_0 = -36.3 degrees at 0.05 eV/Angstrom. -/
def R4d5162a14fb82ae0 : Record TransverseResponseMaximumAtField :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .spinorWannierLinearResponse,
        fieldEVPerAngstrom := (0.05 : Rat),
        energyEV := (-3.12265 : Rat),
        maximizingDriveAngleDeg := (-36.3 : Rat) },
    intake := arXiv_2611_32103_intake }

/-- the zero-field angular profile of sigma_SH,eff^z: sign, twofoldness, and the angles (degrees)
    its maxima are stated to be close to. -/
structure ZeroFieldTransverseResponseProfile where
  /-- the system -/
  system : StudiedSystem
  /-- how it was obtained -/
  method : CalculationMethod
  /-- energy, eV -/
  energyEV : Rat
  /-- the signed response is positive -/
  signedResponsePositive : Bool
  /-- the response is twofold in the drive angle -/
  twofold : Bool
  /-- lower angle the maxima are close to, degrees -/
  maximaCloseToLowDeg : Rat
  /-- upper angle the maxima are close to, degrees -/
  maximaCloseToHighDeg : Rat

/-- zero field: positive twofold response with maxima close to 0-180 degrees. -/
def Rf3b9ccc460c9ef78 : Record ZeroFieldTransverseResponseProfile :=
  { value :=
      { system := .twistedBilayerNiPSThree,
        method := .spinorWannierLinearResponse,
        energyEV := (-3.12265 : Rat),
        signedResponsePositive := true,
        twofold := true,
        maximaCloseToLowDeg := (0 : Rat),
        maximaCloseToHighDeg := (180 : Rat) },
    intake := arXiv_2611_32103_intake }

/-- the maximizing drive angle at the opposite field polarity, by the paper's relation that
    the angular profiles at opposite fields are related by phi -> -phi (B reverses E_perp,
    making diagonal components odd and off-diagonal components even in E_perp). -/
def oppositePolarityMaximizingAngle (phi0 : Rat) : Rat := -phi0

/-- Claim 1: In the ideal nonrelativistic limit, an antiunitary in-plane half-translation enforces opposite-spin pairing at opposite momenta, while a layer-exchanging twofold operation pins the leading $p$-wave spin splitting to a crystallographic direction.

Stated over the recorded nonrelativistic symmetry table: A is antiunitary with the in-plane
half-translation and sends (k, S_z) to (-k, -S_z); B is a layer-exchanging twofold (C2y)
operation that allows a linear splitting term only along k_x. -/
theorem arXiv_2611_32103_claim_1 :
    R9ae9abcdf8d522ae.value.action.unitarity = .antiunitary ∧
    R9ae9abcdf8d522ae.value.action.translation = .inPlaneHalfTranslationTau ∧
    R9ae9abcdf8d522ae.value.action.pairsOppositeSpinAtOppositeMomenta = true ∧
    Rd2f9d90ff34d0e3c.value.action.name ∈ Rec5af7075f63f888.value.exchangingOperations ∧
    Rec5af7075f63f888.value.spatialPart = .twofoldAboutY ∧
    Rd2f9d90ff34d0e3c.value.action.allowsLinearSplitting .x = true ∧
    Rd2f9d90ff34d0e3c.value.action.allowsLinearSplitting .y = false := by
  decide +kernel

/-- Claim 2: A perpendicular layer bias lifts this orientational constraint while preserving the antiunitary symmetry, allowing a transverse component of the splitting vector.

Stated over the recorded table: B reverses E_perp (so is lost at fixed nonzero field) and is
what forbids the k_y-linear term; A keeps E_perp; every operation that keeps E_perp allows a
k_y-linear (transverse) splitting term. -/
theorem arXiv_2611_32103_claim_2 :
    Rd2f9d90ff34d0e3c.value.action.preservedAtFixedField = false ∧
    Rd2f9d90ff34d0e3c.value.action.allowsLinearSplitting .y = false ∧
    R9ae9abcdf8d522ae.value.action.preservedAtFixedField = true ∧
    (∀ a ∈ arXiv_2611_32103_table,
      a.preservedAtFixedField = true → a.allowsLinearSplitting .y = true) := by
  decide +kernel

/-- Claim 3: First-principles calculations show gate-dependent reorientation and deformation of spin-resolved isoenergy contours.

The crossing moves from a nodal line along k_x = 0 at zero field to a crossing shifted away
from P along k_x at nonzero field, and the contours evolve from two-lobed into tilted,
distorted S-shaped, all from the first-principles records. -/
theorem arXiv_2611_32103_claim_3 :
    R1fce2f7639bde885.value.method = .firstPrinciplesNoncollinearWithoutSOC ∧
    Rcdedc9c1857fa8d4.value.method = .firstPrinciplesNoncollinearWithoutSOC ∧
    R178f598b4c538a16.value.method = .firstPrinciplesNoncollinearWithoutSOC ∧
    R1fce2f7639bde885.value.field = .zero ∧
    Rcdedc9c1857fa8d4.value.field = .sampledNonzero ∧
    R1fce2f7639bde885.value.crossing ≠ Rcdedc9c1857fa8d4.value.crossing ∧
    R178f598b4c538a16.value.initialProfile ≠ R178f598b4c538a16.value.finalProfile := by
  decide +kernel

/-- Claim 4: Wannier-based linear-response calculations further reveal field-activated diagonal spin conductivities and a polarity-dependent tilt in the angular profile of the transverse spin-current response.

Diagonal components vanish at zero field (ideal B) and are reported appreciable over the
sampled positive fields; at 0.05 eV/Angstrom the maximizing drive angle is -36.3 degrees,
away from the zero-field maxima near 0 and 180 degrees. Only positive fields were computed;
the opposite-polarity tilt follows, as in the paper, from B reversing E_perp (recorded), which
maps phi_0 to -phi_0, of opposite sign. -/
theorem arXiv_2611_32103_claim_4 :
    R89d024a640452d4c.value.field = .zero ∧
    R89d024a640452d4c.value.status = .vanishRequiredByIdealB ∧
    R2672dce98e454354.value.method = .spinorWannierLinearResponse ∧
    R2672dce98e454354.value.field = .sampledPositiveRange ∧
    R2672dce98e454354.value.status = .appreciableRelativeToOffDiagonal ∧
    R4d5162a14fb82ae0.value.method = .spinorWannierLinearResponse ∧
    R4d5162a14fb82ae0.value.maximizingDriveAngleDeg ≠ Rf3b9ccc460c9ef78.value.maximaCloseToLowDeg ∧
    R4d5162a14fb82ae0.value.maximizingDriveAngleDeg ≠ Rf3b9ccc460c9ef78.value.maximaCloseToHighDeg ∧
    Rd2f9d90ff34d0e3c.value.action.perpendicularField = .minus ∧
    R4d5162a14fb82ae0.value.maximizingDriveAngleDeg < 0 ∧
    0 < oppositePolarityMaximizingAngle R4d5162a14fb82ae0.value.maximizingDriveAngleDeg := by
  decide +kernel

/-- Claim 6: These results identify layer bias as a route to controlling odd-parity spin textures and spin-current anisotropy, provided that the coplanar magnetic state remains stable.

Proved part: A (which enforces opposite-spin pairing at opposite momenta) is kept at fixed
field, while the contour profile and the diagonal spin-conductivity status change with field
and the transverse-response maximum moves away from its zero-field direction.
not stated: route to controlling: the paper gives no criterion (range, continuity, reversibility) for when field-dependent changes amount to control.
not stated: stable: the paper gives no stability criterion or field range for the coplanar magnetic state. -/
theorem arXiv_2611_32103_claim_6 :
    R9ae9abcdf8d522ae.value.action.preservedAtFixedField = true ∧
    R9ae9abcdf8d522ae.value.action.pairsOppositeSpinAtOppositeMomenta = true ∧
    R178f598b4c538a16.value.initialProfile ≠ R178f598b4c538a16.value.finalProfile ∧
    R89d024a640452d4c.value.status ≠ R2672dce98e454354.value.status ∧
    R4d5162a14fb82ae0.value.maximizingDriveAngleDeg ≠ Rf3b9ccc460c9ef78.value.maximaCloseToLowDeg := by
  decide +kernel

end Organum
