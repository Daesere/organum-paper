import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_22386_intake : Intake :=
  { source := "sha256:d72c46d3c2150466c98c06caef71ec1d242a7e3ee24a9a35a32c854a002c1f04", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+566329cb4e42", submitter := "organum-reader" }

/-- The bulk B₂P polymorphs compared in arXiv:2612.22386. All are DFT structures
    computed in that paper, not synthesized samples. -/
inductive BulkB2PPhase where
  /-- penta-derived chiral tetragonal phase, space group P4₁2₁2 (No. 92). -/
  | pentaChiral
  /-- the opposite enantiomorph of `pentaChiral`, space group P4₃2₁2. -/
  | pentaChiralMirror
  /-- penta-derived centrosymmetric monoclinic phase, space group P2₁/c (No. 14). -/
  | pentaCentro
  /-- diamond-like body-centred tetragonal phase, space group I4₁/amd (No. 141). -/
  | diamondLike
  deriving DecidableEq, Repr

/-- a crystallographic point group (crystal class). -/
inductive CrystalPointGroup where
  /-- 422 (D₄), the tetragonal-trapezohedral class. -/
  | tetragonalTrapezohedral
  /-- 2/m (C₂ₕ), the monoclinic-prismatic class. -/
  | monoclinicPrismatic
  deriving DecidableEq, Repr

/-- the symmetry of one crystal phase as reported: its point group, whether its
    space group contains spatial inversion, and whether it is chiral (only proper
    operations). -/
structure PhaseSymmetry where
  phase : BulkB2PPhase
  pointGroup : CrystalPointGroup
  hasInversion : Bool
  chiral : Bool
  method : String

/-- whether a point group admits a polar axis (a direction left unreversed by
    every operation of the group), as stated. -/
structure PointGroupPolarity where
  pointGroup : CrystalPointGroup
  admitsPolarAxis : Bool
  source : String

/-- a reported bound on an enthalpy difference per atom: `lower` lies below
    `higher` by less than `lessThanMeVPerAtom` (meV/atom) throughout `regime`. -/
structure EnthalpyGapBound where
  lower : BulkB2PPhase
  higher : BulkB2PPhase
  lessThanMeVPerAtom : Rat
  regime : String
  method : String

/-- tolerances to which two phases are reported to agree: bond lengths within
    10^(-`bondLengthTolExponent`) ångström and enthalpy within
    `enthalpyWithinMeVPerAtom` meV/atom. -/
structure AgreementTolerances where
  phaseA : BulkB2PPhase
  phaseB : BulkB2PPhase
  bondLengthTolExponent : Nat
  enthalpyWithinMeVPerAtom : Rat

/-- `10 ^ n` as a rational number. -/
def tenPowRat : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPowRat n

/-- two lists of rationals have equal length and agree entry by entry to
    within `10 ^ (-n)`. -/
def agreeWithinPowTen (n : Nat) : List Rat → List Rat → Bool
  | [], [] => true
  | a :: as, b :: bs =>
      decide ((a - b) * tenPowRat n ≤ 1) && decide ((b - a) * tenPowRat n ≤ 1) &&
        agreeWithinPowTen n as bs
  | _, _ => false

/-- the nearest-neighbour local bonding of one relaxed B₂P phase as tabulated:
    distinct B–B bond lengths (Å), the range of B–P bond lengths (Å), and the
    coordination numbers found for B and for P atoms. -/
structure LocalBonding where
  phase : BulkB2PPhase
  bbLengthsA : List Rat
  bpMinA : Rat
  bpMaxA : Rat
  bCoordination : List Nat
  pCoordination : List Nat
  conditions : String

/-- the exchange–correlation functional of a band-structure calculation. -/
inductive ExchangeCorrelation where
  /-- the PBE generalized gradient approximation. -/
  | pbe
  /-- the HSE06 screened hybrid functional. -/
  | hybridHSE
  deriving DecidableEq, Repr

/-- the electronic character of a phase as classified from its band structure. -/
inductive ElectronicCharacter where
  /-- bands cross the Fermi level. -/
  | metallic
  /-- a finite gap separates occupied and empty bands. -/
  | semiconducting
  deriving DecidableEq, Repr

/-- a reported band-structure result for one phase: the stated character and
    the indirect (fundamental) and minimum direct gaps in eV; `none` where the
    passage gives nothing. -/
structure ElectronicStructureReport where
  phase : BulkB2PPhase
  functional : ExchangeCorrelation
  atZeroPressure : Option Bool
  character : Option ElectronicCharacter
  indirectGapEV : Option Rat
  directGapEV : Option Rat
  directGapApproximate : Bool
  directGapAtGamma : Option Bool

/-- an optional reported value is present and strictly positive. -/
def presentPositive : Option Rat → Bool
  | some g => decide (0 < g)
  | none => false

/-- an optional reported value is present and strictly above `x`. -/
def presentAbove (x : Rat) : Option Rat → Bool
  | some g => decide (x < g)
  | none => false

/-- a computed pressure (GPa) at which, on compression, the enthalpy of
    `highPressurePhase` crosses below that of `lowPressurePhase`. -/
structure EnthalpyCrossing where
  highPressurePhase : BulkB2PPhase
  lowPressurePhase : BulkB2PPhase
  pressureGPa : Rat
  method : String

/-- a reported volume reduction (percent, approximate) on transforming into
    `toPhase`. -/
structure TransitionVolumeChange where
  fromDescription : String
  toPhase : BulkB2PPhase
  approxReductionPercent : Rat
  method : String

/-- where one enthalpy lies relative to a reference enthalpy. -/
inductive RelativeEnthalpy where
  /-- higher than the reference. -/
  | above
  /-- nearly equal to the reference. -/
  | nearlyDegenerate
  /-- lower than the reference. -/
  | below
  deriving DecidableEq, Repr

/-- the reported position of the enthalpy of `phase` relative to `reference`,
    at each listed pressure (GPa). -/
structure EndPointEnthalpyOrdering where
  phase : BulkB2PPhase
  reference : BulkB2PPhase
  atPressures : List (Rat × RelativeEnthalpy)
  method : String

/-- the relative-enthalpy entry listed for pressure `p`, if any. -/
def relativeEnthalpyAt (p : Rat) : List (Rat × RelativeEnthalpy) → Option RelativeEnthalpy
  | [] => none
  | (q, r) :: rest => if p = q then some r else relativeEnthalpyAt p rest

/-- whether a rational number appears in a list. -/
def listHasRat (x : Rat) : List Rat → Bool
  | [] => false
  | y :: ys => decide (x = y) || listHasRat x ys

/-- a reported activation enthalpy (approximate, meV/atom) for transforming
    `fromPhase` into `toPhase`, measured from `fromPhase`, at the listed
    pressures (GPa). -/
structure ActivationEnthalpy where
  fromPhase : BulkB2PPhase
  toPhase : BulkB2PPhase
  approxMeVPerAtom : Rat
  pressuresGPa : List Rat
  weakPressureDependence : Bool
  upperBoundForConcertedPath : Bool
  method : String

/-- a second-order optical response. -/
inductive SecondOrderResponse where
  /-- the shift-current conductivity σ⁽²⁾(0; ω, −ω). -/
  | shiftCurrent
  /-- the second-harmonic susceptibility χ⁽²⁾(−2ω; ω, ω). -/
  | secondHarmonic
  /-- the circular injection (CPGE) tensor β. -/
  | circularInjection
  deriving DecidableEq, Repr

/-- a Cartesian axis of a tetragonal crystal (z along c). -/
inductive CartesianAxis where
  /-- x, along a. -/
  | x
  /-- y, along b. -/
  | y
  /-- z, along c. -/
  | z
  deriving DecidableEq, Repr

/-- the sign relating a tensor component to an independent component. -/
inductive ComponentSign where
  /-- equal to it. -/
  | plus
  /-- equal to its negative. -/
  | minus
  deriving DecidableEq, Repr

/-- a Cartesian component of a third-rank tensor: output index, then the two
    field indices. -/
structure TensorIndex where
  out : CartesianAxis
  first : CartesianAxis
  second : CartesianAxis
  deriving DecidableEq, Repr

/-- the symmetry-reduced form of a third-rank response tensor in one phase, as
    derived: the list of independent components, and for every Cartesian
    component either `none` (forbidden) or a sign and the independent component
    it equals up to that sign. -/
structure ThirdRankTensorForm where
  response : SecondOrderResponse
  phase : BulkB2PPhase
  independent : List TensorIndex
  relation : CartesianAxis → CartesianAxis → CartesianAxis → Option (ComponentSign × TensorIndex)
  derivation : String

/-- the symmetry-reduced form of a second-rank response tensor in one phase, as
    derived, in the same shape as `ThirdRankTensorForm`. -/
structure SecondRankTensorForm where
  response : SecondOrderResponse
  phase : BulkB2PPhase
  independent : List (CartesianAxis × CartesianAxis)
  relation : CartesianAxis → CartesianAxis → Option (ComponentSign × (CartesianAxis × CartesianAxis))
  derivation : String

/-- a reported feature (extremum or maximum) of a computed response spectrum:
    the component, the photon energy (eV) and the value in `unit`. -/
structure SpectralFeature where
  response : SecondOrderResponse
  phase : BulkB2PPhase
  component : List CartesianAxis
  feature : String
  photonEnergyEV : Rat
  wavelengthNm : Option Rat
  reported : Rat
  unit : String
  method : String

/-- whether a component of a response tensor is forbidden under Kleinman
    (full index-permutation) symmetry, as stated. -/
structure KleinmanStatus where
  response : SecondOrderResponse
  phase : BulkB2PPhase
  component : List CartesianAxis
  forbiddenUnderKleinman : Bool

/-- which resonance dominates a feature of a second-harmonic spectrum. -/
inductive SHGResonance where
  /-- transitions at twice the fundamental photon energy (2ω, two-photon). -/
  | atSecondHarmonic
  /-- transitions at the fundamental photon energy (ω). -/
  | atFundamental
  /-- both at once. -/
  | double
  deriving DecidableEq, Repr

/-- the reported dominant resonance of a feature of an SHG spectrum, with how
    far below the direct gap (eV, approximate) the feature lies. -/
structure SHGFeatureResonance where
  phase : BulkB2PPhase
  feature : String
  approxEVBelowDirectGap : Rat
  dominant : SHGResonance

/-- how a sign relation between enantiomorphs was established. -/
inductive ReversalBasis where
  /-- from the transformation law of the tensor under the symmetry relating them. -/
  | symmetryArgument
  /-- from separate calculations for both enantiomorphs. -/
  | independentCalculation
  deriving DecidableEq, Repr

/-- a reported statement that a response changes sign between two enantiomorphs. -/
structure EnantiomorphSignReversal where
  response : SecondOrderResponse
  phaseA : BulkB2PPhase
  phaseB : BulkB2PPhase
  reversesSign : Bool
  basis : ReversalBasis

/-- symmetry of the chiral penta-derived phase. -/
def R9e021f13b7cde65a : Record PhaseSymmetry :=
  { value :=
      { phase := BulkB2PPhase.pentaChiral,
        pointGroup := CrystalPointGroup.tetragonalTrapezohedral,
        hasInversion := false,
        chiral := true,
        method := "space group of the relaxed structure, verified with spglib" },
    intake := arXiv_2612_22386_intake }

/-- symmetry of the centrosymmetric penta-derived phase. -/
def R75d8d0c89da995a9 : Record PhaseSymmetry :=
  { value :=
      { phase := BulkB2PPhase.pentaCentro,
        pointGroup := CrystalPointGroup.monoclinicPrismatic,
        hasInversion := true,
        chiral := false,
        method := "space group of the relaxed structure, verified with spglib" },
    intake := arXiv_2612_22386_intake }

/-- the point group 422 admits no polar axis. -/
def Rdaecd260fd41f199 : Record PointGroupPolarity :=
  { value :=
      { pointGroup := CrystalPointGroup.tetragonalTrapezohedral,
        admitsPolarAxis := false,
        source := "crystallographic fact stated in the paper" },
    intake := arXiv_2612_22386_intake }

/-- enthalpy ordering of the two penta-derived phases at low pressure. -/
def Re84823fbacd9508d : Record EnthalpyGapBound :=
  { value :=
      { lower := BulkB2PPhase.pentaChiral,
        higher := BulkB2PPhase.pentaCentro,
        lessThanMeVPerAtom := 1,
        regime := "low-pressure region",
        method := "PBE enthalpy per atom versus pressure" },
    intake := arXiv_2612_22386_intake }

/-- tolerances to which the two penta-derived phases are reported to agree. -/
def Rebd4a78878372feb : Record AgreementTolerances :=
  { value :=
      { phaseA := BulkB2PPhase.pentaChiral,
        phaseB := BulkB2PPhase.pentaCentro,
        bondLengthTolExponent := 3,
        enthalpyWithinMeVPerAtom := 1 },
    intake := arXiv_2612_22386_intake }

/-- tabulated local bonding of the chiral phase. -/
def Re1c69adda942bd66 : Record LocalBonding :=
  { value :=
      { phase := BulkB2PPhase.pentaChiral,
        bbLengthsA := [1.700, 1.786, 1.829],
        bpMinA := 1.946,
        bpMaxA := 1.976,
        bCoordination := [4, 5],
        pCoordination := [4],
        conditions := "PBE-relaxed structure" },
    intake := arXiv_2612_22386_intake }

/-- tabulated local bonding of the centrosymmetric phase. -/
def Rcc70839ef5ca2937 : Record LocalBonding :=
  { value :=
      { phase := BulkB2PPhase.pentaCentro,
        bbLengthsA := [1.700, 1.786, 1.828],
        bpMinA := 1.946,
        bpMaxA := 1.976,
        bCoordination := [4, 5],
        pCoordination := [4],
        conditions := "PBE-relaxed structure" },
    intake := arXiv_2612_22386_intake }

/-- PBE electronic structure of the chiral phase. -/
def R1aa545e6d9ebd84f : Record ElectronicStructureReport :=
  { value :=
      { phase := BulkB2PPhase.pentaChiral,
        functional := ExchangeCorrelation.pbe,
        atZeroPressure := some true,
        character := some ElectronicCharacter.semiconducting,
        indirectGapEV := some 0.129,
        directGapEV := some 0.954,
        directGapApproximate := false,
        directGapAtGamma := some true },
    intake := arXiv_2612_22386_intake }

/-- PBE electronic structure of the centrosymmetric phase. -/
def R9b64e3cf4fcc7fe4 : Record ElectronicStructureReport :=
  { value :=
      { phase := BulkB2PPhase.pentaCentro,
        functional := ExchangeCorrelation.pbe,
        atZeroPressure := some true,
        character := some ElectronicCharacter.semiconducting,
        indirectGapEV := some 0.25,
        directGapEV := some 0.9,
        directGapApproximate := true,
        directGapAtGamma := some true },
    intake := arXiv_2612_22386_intake }

/-- PBE electronic character of the diamond-like phase. -/
def Recd70779240075fd : Record ElectronicStructureReport :=
  { value :=
      { phase := BulkB2PPhase.diamondLike,
        functional := ExchangeCorrelation.pbe,
        atZeroPressure := some true,
        character := some ElectronicCharacter.metallic,
        indirectGapEV := none,
        directGapEV := none,
        directGapApproximate := false,
        directGapAtGamma := none },
    intake := arXiv_2612_22386_intake }

/-- HSE06 gaps of the chiral phase. -/
def Rd4f6b5948b49e96b : Record ElectronicStructureReport :=
  { value :=
      { phase := BulkB2PPhase.pentaChiral,
        functional := ExchangeCorrelation.hybridHSE,
        atZeroPressure := none,
        character := none,
        indirectGapEV := some 0.523,
        directGapEV := some 1.435,
        directGapApproximate := false,
        directGapAtGamma := some true },
    intake := arXiv_2612_22386_intake }

/-- enthalpy crossing of the diamond-like and chiral phases. -/
def R385ba3d0714d5aaa : Record EnthalpyCrossing :=
  { value :=
      { highPressurePhase := BulkB2PPhase.diamondLike,
        lowPressurePhase := BulkB2PPhase.pentaChiral,
        pressureGPa := 20.02,
        method := "PBE enthalpy versus pressure" },
    intake := arXiv_2612_22386_intake }

/-- enthalpy crossing of the diamond-like and centrosymmetric phases. -/
def Rd8a73fe895749e85 : Record EnthalpyCrossing :=
  { value :=
      { highPressurePhase := BulkB2PPhase.diamondLike,
        lowPressurePhase := BulkB2PPhase.pentaCentro,
        pressureGPa := 19.85,
        method := "PBE enthalpy versus pressure" },
    intake := arXiv_2612_22386_intake }

/-- volume reduction at the transition into the diamond-like phase. -/
def Rc27554cef611766d : Record TransitionVolumeChange :=
  { value :=
      { fromDescription := "penta-derived phases",
        toPhase := BulkB2PPhase.diamondLike,
        approxReductionPercent := 8.7,
        method := "pressure-dependent PBE volumes" },
    intake := arXiv_2612_22386_intake }

/-- end-point enthalpy ordering of the nudged-elastic-band paths. -/
def R0ae13a85d2f7efd2 : Record EndPointEnthalpyOrdering :=
  { value :=
      { phase := BulkB2PPhase.diamondLike,
        reference := BulkB2PPhase.pentaChiral,
        atPressures := [(15, RelativeEnthalpy.above), (20, RelativeEnthalpy.nearlyDegenerate),
                        (25, RelativeEnthalpy.below)],
        method := "solid-state nudged elastic band end points" },
    intake := arXiv_2612_22386_intake }

/-- activation enthalpy from the chiral to the diamond-like phase. -/
def R7d0d9edaf177568d : Record ActivationEnthalpy :=
  { value :=
      { fromPhase := BulkB2PPhase.pentaChiral,
        toPhase := BulkB2PPhase.diamondLike,
        approxMeVPerAtom := 120,
        pressuresGPa := [15, 20, 25],
        weakPressureDependence := true,
        upperBoundForConcertedPath := true,
        method := "solid-state nudged elastic band, concerted path" },
    intake := arXiv_2612_22386_intake }

/-- shift-current tensor form in the centrosymmetric phase. -/
def R64f2d7b461da08e6 : Record ThirdRankTensorForm :=
  { value :=
      { response := SecondOrderResponse.shiftCurrent,
        phase := BulkB2PPhase.pentaCentro,
        independent := [],
        relation := fun _ _ _ => none,
        derivation := "inversion symmetry forces odd-rank polar tensors to vanish" },
    intake := arXiv_2612_22386_intake }

/-- SHG tensor form in the centrosymmetric phase. -/
def Re537594c84c51543 : Record ThirdRankTensorForm :=
  { value :=
      { response := SecondOrderResponse.secondHarmonic,
        phase := BulkB2PPhase.pentaCentro,
        independent := [],
        relation := fun _ _ _ => none,
        derivation := "inversion symmetry forces odd-rank polar tensors to vanish" },
    intake := arXiv_2612_22386_intake }

/-- shift-current tensor form in the chiral phase. -/
def Rb004333a0e29660c : Record ThirdRankTensorForm :=
  { value :=
      { response := SecondOrderResponse.shiftCurrent,
        phase := BulkB2PPhase.pentaChiral,
        independent := [TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z],
        relation := fun g a b =>
          match g, a, b with
          | CartesianAxis.x, CartesianAxis.y, CartesianAxis.z =>
              some (ComponentSign.plus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.x, CartesianAxis.z, CartesianAxis.y =>
              some (ComponentSign.plus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.y, CartesianAxis.x, CartesianAxis.z =>
              some (ComponentSign.minus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.y, CartesianAxis.z, CartesianAxis.x =>
              some (ComponentSign.minus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | _, _, _ => none,
        derivation := "point-group symmetry with intrinsic permutation symmetry" },
    intake := arXiv_2612_22386_intake }

/-- SHG tensor form in the chiral phase. -/
def R46b204d4056770ea : Record ThirdRankTensorForm :=
  { value :=
      { response := SecondOrderResponse.secondHarmonic,
        phase := BulkB2PPhase.pentaChiral,
        independent := [TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z],
        relation := fun g a b =>
          match g, a, b with
          | CartesianAxis.x, CartesianAxis.y, CartesianAxis.z =>
              some (ComponentSign.plus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.x, CartesianAxis.z, CartesianAxis.y =>
              some (ComponentSign.plus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.y, CartesianAxis.x, CartesianAxis.z =>
              some (ComponentSign.minus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | CartesianAxis.y, CartesianAxis.z, CartesianAxis.x =>
              some (ComponentSign.minus, TensorIndex.mk CartesianAxis.x CartesianAxis.y CartesianAxis.z)
          | _, _, _ => none,
        derivation := "point-group symmetry with intrinsic permutation symmetry" },
    intake := arXiv_2612_22386_intake }

/-- extremum of the shift current of the chiral phase. -/
def R5acdbf3bfff8502c : Record SpectralFeature :=
  { value :=
      { response := SecondOrderResponse.shiftCurrent,
        phase := BulkB2PPhase.pentaChiral,
        component := [CartesianAxis.x, CartesianAxis.y, CartesianAxis.z],
        feature := "extremum above the direct-gap threshold",
        photonEnergyEV := 1.87,
        wavelengthNm := some 663,
        reported := -25.3,
        unit := "microampere per volt squared",
        method := "independent-particle length gauge; PBE eigenstates with scissor set by the hybrid-functional direct gap" },
    intake := arXiv_2612_22386_intake }

/-- first maximum of the SHG modulus of the chiral phase. -/
def R1da42ca848ad3a89 : Record SpectralFeature :=
  { value :=
      { response := SecondOrderResponse.secondHarmonic,
        phase := BulkB2PPhase.pentaChiral,
        component := [CartesianAxis.x, CartesianAxis.y, CartesianAxis.z],
        feature := "first maximum of the modulus",
        photonEnergyEV := 1.33,
        wavelengthNm := some 932,
        reported := 510,
        unit := "picometre per volt",
        method := "independent-particle length gauge; PBE eigenstates with scissor set by the hybrid-functional direct gap" },
    intake := arXiv_2612_22386_intake }

/-- the independent SHG component of the chiral phase is Kleinman-forbidden. -/
def R0200b77c8309e91b : Record KleinmanStatus :=
  { value :=
      { response := SecondOrderResponse.secondHarmonic,
        phase := BulkB2PPhase.pentaChiral,
        component := [CartesianAxis.x, CartesianAxis.y, CartesianAxis.z],
        forbiddenUnderKleinman := true },
    intake := arXiv_2612_22386_intake }

/-- dominant resonance of the first SHG maximum of the chiral phase. -/
def R2dbed7152232f7d5 : Record SHGFeatureResonance :=
  { value :=
      { phase := BulkB2PPhase.pentaChiral,
        feature := "first maximum of the modulus",
        approxEVBelowDirectGap := 0.1,
        dominant := SHGResonance.atSecondHarmonic },
    intake := arXiv_2612_22386_intake }

/-- circular injection tensor form in the chiral phase. -/
def R7d2e0e74de3e75e0 : Record SecondRankTensorForm :=
  { value :=
      { response := SecondOrderResponse.circularInjection,
        phase := BulkB2PPhase.pentaChiral,
        independent := [(CartesianAxis.x, CartesianAxis.x), (CartesianAxis.z, CartesianAxis.z)],
        relation := fun a b =>
          match a, b with
          | CartesianAxis.x, CartesianAxis.x =>
              some (ComponentSign.plus, (CartesianAxis.x, CartesianAxis.x))
          | CartesianAxis.y, CartesianAxis.y =>
              some (ComponentSign.plus, (CartesianAxis.x, CartesianAxis.x))
          | CartesianAxis.z, CartesianAxis.z =>
              some (ComponentSign.plus, (CartesianAxis.z, CartesianAxis.z))
          | _, _ => none,
        derivation := "point-group symmetry" },
    intake := arXiv_2612_22386_intake }

/-- maximum of the computed zz circular injection component of the chiral phase. -/
def R76c78521dabbace2 : Record SpectralFeature :=
  { value :=
      { response := SecondOrderResponse.circularInjection,
        phase := BulkB2PPhase.pentaChiral,
        component := [CartesianAxis.z, CartesianAxis.z],
        feature := "maximum",
        photonEnergyEV := 2.87,
        wavelengthNm := none,
        reported := 6.8,
        unit := "gigaampere per volt squared per second",
        method := "independent-particle length gauge; PBE eigenstates with scissor set by the hybrid-functional direct gap" },
    intake := arXiv_2612_22386_intake }

/-- sign reversal of the shift current between enantiomorphs. -/
def R6927126d721022f7 : Record EnantiomorphSignReversal :=
  { value :=
      { response := SecondOrderResponse.shiftCurrent,
        phaseA := BulkB2PPhase.pentaChiral,
        phaseB := BulkB2PPhase.pentaChiralMirror,
        reversesSign := true,
        basis := ReversalBasis.symmetryArgument },
    intake := arXiv_2612_22386_intake }

/-- sign reversal of the SHG susceptibility between enantiomorphs. -/
def Rba27aa412298a33b : Record EnantiomorphSignReversal :=
  { value :=
      { response := SecondOrderResponse.secondHarmonic,
        phaseA := BulkB2PPhase.pentaChiral,
        phaseB := BulkB2PPhase.pentaChiralMirror,
        reversesSign := true,
        basis := ReversalBasis.symmetryArgument },
    intake := arXiv_2612_22386_intake }

/-- sign reversal of the circular injection tensor between enantiomorphs. -/
def R932f6058682ae33b : Record EnantiomorphSignReversal :=
  { value :=
      { response := SecondOrderResponse.circularInjection,
        phaseA := BulkB2PPhase.pentaChiral,
        phaseB := BulkB2PPhase.pentaChiralMirror,
        reversesSign := true,
        basis := ReversalBasis.independentCalculation },
    intake := arXiv_2612_22386_intake }

/-- Claim 1: Stacking a pentagonal B$_2$P motif into three dimensions yields two nearly degenerate bulk polymorphs with the same local bonding but different long-range symmetry: chiral $P4_12_12$ and centrosymmetric $P2_1/c$.
    "Nearly degenerate" and "same local bonding" are tested by the paper's own
    tolerances: enthalpy within 1 meV/atom, bond lengths within 10^-3 Å, and
    identical coordination. -/
theorem arXiv_2612_22386_claim_1 :
    R9e021f13b7cde65a.value.phase = BulkB2PPhase.pentaChiral ∧
    R9e021f13b7cde65a.value.chiral = true ∧
    R9e021f13b7cde65a.value.hasInversion = false ∧
    R75d8d0c89da995a9.value.phase = BulkB2PPhase.pentaCentro ∧
    R75d8d0c89da995a9.value.hasInversion = true ∧
    R75d8d0c89da995a9.value.chiral = false ∧
    R9e021f13b7cde65a.value.pointGroup ≠ R75d8d0c89da995a9.value.pointGroup ∧
    Re84823fbacd9508d.value.lower = BulkB2PPhase.pentaChiral ∧
    Re84823fbacd9508d.value.higher = BulkB2PPhase.pentaCentro ∧
    Re84823fbacd9508d.value.lessThanMeVPerAtom ≤ Rebd4a78878372feb.value.enthalpyWithinMeVPerAtom ∧
    Re1c69adda942bd66.value.phase = BulkB2PPhase.pentaChiral ∧
    Rcc70839ef5ca2937.value.phase = BulkB2PPhase.pentaCentro ∧
    agreeWithinPowTen Rebd4a78878372feb.value.bondLengthTolExponent
      Re1c69adda942bd66.value.bbLengthsA Rcc70839ef5ca2937.value.bbLengthsA = true ∧
    agreeWithinPowTen Rebd4a78878372feb.value.bondLengthTolExponent
      [Re1c69adda942bd66.value.bpMinA, Re1c69adda942bd66.value.bpMaxA]
      [Rcc70839ef5ca2937.value.bpMinA, Rcc70839ef5ca2937.value.bpMaxA] = true ∧
    Re1c69adda942bd66.value.bCoordination = Rcc70839ef5ca2937.value.bCoordination ∧
    Re1c69adda942bd66.value.pCoordination = Rcc70839ef5ca2937.value.pCoordination := by
  decide +kernel

/-- Claim 2: Both are semiconductors that transform near 20~GPa into a denser metallic phase, and a large kinetic barrier keeps the chiral phase metastable beyond its stability field.
    Proved: both penta-derived phases are semiconducting with a positive gap; the
    metallic diamond-like phase overtakes both in enthalpy on compression, with a
    volume reduction; and at a pressure above the chiral phase's crossing, where
    the diamond-like end point lies lower, a positive activation enthalpy from
    the chiral phase was computed.
    not stated: near: the paper gives no tolerance for how close to 20 GPa the crossings must lie.
    not stated: large: the paper gives no threshold above which a barrier counts as large. -/
theorem arXiv_2612_22386_claim_2 :
    (R1aa545e6d9ebd84f.value.phase = BulkB2PPhase.pentaChiral ∧
     R1aa545e6d9ebd84f.value.character = some ElectronicCharacter.semiconducting ∧
     presentPositive R1aa545e6d9ebd84f.value.indirectGapEV = true ∧
     R9b64e3cf4fcc7fe4.value.phase = BulkB2PPhase.pentaCentro ∧
     R9b64e3cf4fcc7fe4.value.character = some ElectronicCharacter.semiconducting ∧
     presentPositive R9b64e3cf4fcc7fe4.value.indirectGapEV = true ∧
     Recd70779240075fd.value.phase = BulkB2PPhase.diamondLike ∧
     Recd70779240075fd.value.character = some ElectronicCharacter.metallic ∧
     R385ba3d0714d5aaa.value.highPressurePhase = BulkB2PPhase.diamondLike ∧
     R385ba3d0714d5aaa.value.lowPressurePhase = BulkB2PPhase.pentaChiral ∧
     Rd8a73fe895749e85.value.highPressurePhase = BulkB2PPhase.diamondLike ∧
     Rd8a73fe895749e85.value.lowPressurePhase = BulkB2PPhase.pentaCentro ∧
     Rc27554cef611766d.value.toPhase = BulkB2PPhase.diamondLike ∧
     0 < Rc27554cef611766d.value.approxReductionPercent ∧
     R7d0d9edaf177568d.value.fromPhase = BulkB2PPhase.pentaChiral ∧
     R7d0d9edaf177568d.value.toPhase = BulkB2PPhase.diamondLike ∧
     0 < R7d0d9edaf177568d.value.approxMeVPerAtom ∧
     R0ae13a85d2f7efd2.value.phase = BulkB2PPhase.diamondLike ∧
     R0ae13a85d2f7efd2.value.reference = BulkB2PPhase.pentaChiral) ∧
    (∃ p : Rat, listHasRat p R7d0d9edaf177568d.value.pressuresGPa = true ∧
      relativeEnthalpyAt p R0ae13a85d2f7efd2.value.atPressures = some RelativeEnthalpy.below ∧
      R385ba3d0714d5aaa.value.pressureGPa < p) :=
  ⟨by decide +kernel, ⟨25, by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- Claim 3: The shift current and second-harmonic generation vanish in $P2_1/c$, whereas the nonpolar 422 point group of $P4_12_12$ leaves an independent component of each tensor. -/
theorem arXiv_2612_22386_claim_3 :
    (R75d8d0c89da995a9.value.hasInversion = true ∧
     R64f2d7b461da08e6.value.response = SecondOrderResponse.shiftCurrent ∧
     R64f2d7b461da08e6.value.phase = BulkB2PPhase.pentaCentro ∧
     R64f2d7b461da08e6.value.independent = [] ∧
     Re537594c84c51543.value.response = SecondOrderResponse.secondHarmonic ∧
     Re537594c84c51543.value.phase = BulkB2PPhase.pentaCentro ∧
     Re537594c84c51543.value.independent = [] ∧
     R9e021f13b7cde65a.value.pointGroup = CrystalPointGroup.tetragonalTrapezohedral ∧
     Rdaecd260fd41f199.value.pointGroup = CrystalPointGroup.tetragonalTrapezohedral ∧
     Rdaecd260fd41f199.value.admitsPolarAxis = false ∧
     Rb004333a0e29660c.value.response = SecondOrderResponse.shiftCurrent ∧
     Rb004333a0e29660c.value.phase = BulkB2PPhase.pentaChiral ∧
     Rb004333a0e29660c.value.independent.length = 1 ∧
     R46b204d4056770ea.value.response = SecondOrderResponse.secondHarmonic ∧
     R46b204d4056770ea.value.phase = BulkB2PPhase.pentaChiral ∧
     R46b204d4056770ea.value.independent.length = 1) ∧
    (∀ g a b : CartesianAxis, R64f2d7b461da08e6.value.relation g a b = none) ∧
    (∀ g a b : CartesianAxis, Re537594c84c51543.value.relation g a b = none) :=
  ⟨by decide +kernel, fun _ _ _ => rfl, fun _ _ _ => rfl⟩

/-- Claim 4: The shift current reaches $-25.3~μ$A/V$^2$, and the Kleinman-forbidden susceptibility reaches 510~pm/V through a two-photon resonance below the direct gap. -/
theorem arXiv_2612_22386_claim_4 :
    R5acdbf3bfff8502c.value.response = SecondOrderResponse.shiftCurrent ∧
    R5acdbf3bfff8502c.value.phase = BulkB2PPhase.pentaChiral ∧
    R5acdbf3bfff8502c.value.reported = -25.3 ∧
    R0200b77c8309e91b.value.response = SecondOrderResponse.secondHarmonic ∧
    R0200b77c8309e91b.value.phase = BulkB2PPhase.pentaChiral ∧
    R0200b77c8309e91b.value.forbiddenUnderKleinman = true ∧
    R1da42ca848ad3a89.value.response = SecondOrderResponse.secondHarmonic ∧
    R1da42ca848ad3a89.value.phase = BulkB2PPhase.pentaChiral ∧
    R1da42ca848ad3a89.value.component = R0200b77c8309e91b.value.component ∧
    R1da42ca848ad3a89.value.reported = 510 ∧
    R2dbed7152232f7d5.value.phase = BulkB2PPhase.pentaChiral ∧
    R2dbed7152232f7d5.value.dominant = SHGResonance.atSecondHarmonic ∧
    Rd4f6b5948b49e96b.value.phase = BulkB2PPhase.pentaChiral ∧
    presentAbove R1da42ca848ad3a89.value.photonEnergyEV Rd4f6b5948b49e96b.value.directGapEV = true := by
  decide +kernel

/-- Claim 5: Circularly polarized light at normal incidence on the $c$ face drives an injection current along $c$, where the shift current vanishes.
    Light at normal incidence on the c face has helicity vector along z and field
    components along x and y only; the injection tensor couples z-helicity only
    to a z current through a nonzero computed zz component, while every
    shift-current component with output z, or with both field indices in-plane,
    is forbidden. -/
theorem arXiv_2612_22386_claim_5 :
    (R7d2e0e74de3e75e0.value.response = SecondOrderResponse.circularInjection ∧
     R7d2e0e74de3e75e0.value.phase = BulkB2PPhase.pentaChiral ∧
     R7d2e0e74de3e75e0.value.relation CartesianAxis.z CartesianAxis.z ≠ none ∧
     R7d2e0e74de3e75e0.value.relation CartesianAxis.x CartesianAxis.z = none ∧
     R7d2e0e74de3e75e0.value.relation CartesianAxis.y CartesianAxis.z = none ∧
     R76c78521dabbace2.value.response = SecondOrderResponse.circularInjection ∧
     R76c78521dabbace2.value.phase = BulkB2PPhase.pentaChiral ∧
     R76c78521dabbace2.value.component = [CartesianAxis.z, CartesianAxis.z] ∧
     R76c78521dabbace2.value.reported ≠ 0 ∧
     Rb004333a0e29660c.value.response = SecondOrderResponse.shiftCurrent ∧
     Rb004333a0e29660c.value.phase = BulkB2PPhase.pentaChiral) ∧
    (∀ a b : CartesianAxis, Rb004333a0e29660c.value.relation CartesianAxis.z a b = none) ∧
    (∀ g : CartesianAxis,
      Rb004333a0e29660c.value.relation g CartesianAxis.x CartesianAxis.x = none ∧
      Rb004333a0e29660c.value.relation g CartesianAxis.x CartesianAxis.y = none ∧
      Rb004333a0e29660c.value.relation g CartesianAxis.y CartesianAxis.x = none ∧
      Rb004333a0e29660c.value.relation g CartesianAxis.y CartesianAxis.y = none) :=
  ⟨by decide +kernel,
   (by intro a b; cases a <;> cases b <;> rfl),
   (by intro g; cases g <;> exact ⟨rfl, rfl, rfl, rfl⟩)⟩

/-- Claim 6: All responses arise from handedness alone, without a polar axis, and reverse sign between enantiomorphs, so helicity-resolved photocurrent along $c$ and phase-sensitive SHG can map handedness domains directly.
    Proved: the phase hosting the responses is chiral with point group 422, which
    admits no polar axis (the paper's criterion for a response originating from
    handedness alone), and the shift current, SHG and circular injection each
    reverse sign between P4₁2₁2 and P4₃2₁2.
    not stated: can map handedness domains directly: the paper performs and tests no domain mapping and gives no criterion for it. -/
theorem arXiv_2612_22386_claim_6 :
    R9e021f13b7cde65a.value.phase = BulkB2PPhase.pentaChiral ∧
    R9e021f13b7cde65a.value.chiral = true ∧
    R9e021f13b7cde65a.value.pointGroup = CrystalPointGroup.tetragonalTrapezohedral ∧
    Rdaecd260fd41f199.value.pointGroup = CrystalPointGroup.tetragonalTrapezohedral ∧
    Rdaecd260fd41f199.value.admitsPolarAxis = false ∧
    R6927126d721022f7.value.response = SecondOrderResponse.shiftCurrent ∧
    R6927126d721022f7.value.phaseA = BulkB2PPhase.pentaChiral ∧
    R6927126d721022f7.value.phaseB = BulkB2PPhase.pentaChiralMirror ∧
    R6927126d721022f7.value.reversesSign = true ∧
    Rba27aa412298a33b.value.response = SecondOrderResponse.secondHarmonic ∧
    Rba27aa412298a33b.value.phaseA = BulkB2PPhase.pentaChiral ∧
    Rba27aa412298a33b.value.phaseB = BulkB2PPhase.pentaChiralMirror ∧
    Rba27aa412298a33b.value.reversesSign = true ∧
    R932f6058682ae33b.value.response = SecondOrderResponse.circularInjection ∧
    R932f6058682ae33b.value.phaseA = BulkB2PPhase.pentaChiral ∧
    R932f6058682ae33b.value.phaseB = BulkB2PPhase.pentaChiralMirror ∧
    R932f6058682ae33b.value.reversesSign = true := by
  decide +kernel

end Organum
