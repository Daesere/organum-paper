import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_25786_intake : Intake :=
  { source := "sha256:75dace492b29d9009af857c00c42d0ae1b80d5c450d2de9f2c32695b7ea4ab53", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+513c83daa609", submitter := "organum-reader" }

/-- An end-member oxide of the rocksalt Mg_xZn_{1-x}O system whose band-gap center is compared. -/
inductive RocksaltOxide where
  /-- ordered rocksalt ZnO, the Zn end member (Mg fraction x = 0) -/
  | rocksaltZnO
  /-- rocksalt MgO, the Mg end member (Mg fraction x = 1), used as the reference -/
  | magnesiumOxide
  deriving DecidableEq, Repr

/-- The construction that places the band-gap centers (BGC, the mean of VBM and CBM) of
    two materials on a common energy scale. -/
inductive CenterAlignment where
  /-- BGC of each bulk cell, strained to the MgO in-plane lattice, placed on the scale of an
      explicit periodic MgO/material interface (no vacuum) through the mean shift of matched
      interior O 1s eigenvalues between bulk and interface cells (the paper's Eq. 3). -/
  | explicitInterfaceMatchedO1s
  /-- bulk cells coherently strained to the MgO in-plane lattice, each BGC referenced to the
      mean O 1s eigenvalue over all O sites of its own cell; no interface or vacuum calculation. -/
  | coherentBulkMeanO1s
  /-- independently relaxed bulk cells (zero external pressure), each BGC referenced to the
      mean O 1s eigenvalue over all O sites of its own cell; no interface or vacuum calculation. -/
  | relaxedBulkMeanO1s
  /-- independently relaxed bulk cells, each BGC referenced to its Brillouin-zone-averaged
      branch-point energy with the standard window of two upper valence bands and one lower
      conduction band per formula unit, from uncorrected eigenvalues. -/
  | relaxedBulkBranchPoint
  deriving DecidableEq, Repr

/-- The exchange-correlation functional of an electronic-structure calculation. -/
inductive XCFunctional where
  /-- the PBEsol semilocal functional -/
  | pbesol
  /-- the standard HSE06 screened hybrid functional -/
  | hse06
  deriving DecidableEq, Repr

/-- A computed difference of band-gap centers, in eV: the BGC of `material` minus the BGC of
    `reference`, on the common scale set by `alignment`. Negative places the material's
    center below the reference's. -/
structure CenterDifference where
  /-- the material whose center is compared -/
  material     : RocksaltOxide
  /-- the reference material -/
  reference    : RocksaltOxide
  /-- how the two centers are put on one scale -/
  alignment    : CenterAlignment
  /-- functional used for the eigenvalues -/
  functional   : XCFunctional
  /-- the center difference in eV, material minus reference -/
  differenceEV : Rat
  /-- how the value was obtained, its conditions, and where it comes from -/
  provenance   : String

/-- Band gaps, in eV, of the two end members given by one gap expression. -/
structure EndMemberGaps where
  /-- gap of rocksalt ZnO, in eV -/
  znoGapEV   : Rat
  /-- gap of MgO, in eV -/
  mgoGapEV   : Rat
  /-- the gap expression, how it was obtained and where it comes from -/
  provenance : String

/-- The smallest and largest of a set of individually computed values, in eV. -/
structure ValueRangeEV where
  /-- smallest individual value, in eV -/
  minEV      : Rat
  /-- largest individual value, in eV -/
  maxEV      : Rat
  /-- what quantity the values are, over which set, and where they come from -/
  provenance : String

/-- Valence-band offset (alloy VBM minus reference VBM) reconstructed from a center
    difference and a gap difference (alloy gap minus reference gap): center minus half the
    gap difference (the paper's Eq. 4). -/
def valenceOffsetFromCenter (centerDiff gapDiff : Rat) : Rat := centerDiff - gapDiff / 2

/-- Conduction-band offset (alloy CBM minus reference CBM) reconstructed from a center
    difference and a gap difference: center plus half the gap difference (the paper's Eq. 4). -/
def conductionOffsetFromCenter (centerDiff gapDiff : Rat) : Rat := centerDiff + gapDiff / 2

/-- `v` agrees with a value `stated` that a text gives at a coarser number of decimals:
    |v - stated| ≤ halfStep, where halfStep is half a unit of the last decimal shown.
    Differs from equality in allowing exactly that rounding and nothing more. -/
def RoundsTo (v stated halfStep : Rat) : Prop :=
  stated - halfStep ≤ v ∧ v ≤ stated + halfStep

/-- absolute value of a rational. -/
private def ratAbs (q : Rat) : Rat := if q < 0 then -q else q

/-- the larger of two rationals. -/
private def ratMax (a b : Rat) : Rat := if a ≤ b then b else a

/-- Interface-aligned BGC difference of RS-ZnO relative to MgO, PBEsol, explicit coherent interface. -/
def Rdf7efc75da6b38d6 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .explicitInterfaceMatchedO1s, functional := .pbesol,
        differenceEV := -1.005,
        provenance := "this paper: PBEsol calculation of an ordered RS-ZnO block in a periodic interface with MgO, coherent to the PBEsol MgO in-plane lattice parameter, centers aligned by matched interior oxygen core-level shifts" },
    intake := arXiv_2612_25786_intake }

/-- Coherent bulk core-reference BGC difference of RS-ZnO relative to MgO, PBEsol. -/
def R988ff4df8be94f06 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .coherentBulkMeanO1s, functional := .pbesol,
        differenceEV := -0.0528,
        provenance := "this paper: PBEsol bulk cells coherently strained to the MgO in-plane lattice, each center referenced to the mean oxygen core-level eigenvalue over all oxygen sites of its cell; no interface or vacuum calculation" },
    intake := arXiv_2612_25786_intake }

/-- End-member gaps of the empirical rocksalt gap expression adopted by the paper. -/
def Rdd5e2d01c0b1213a : Record EndMemberGaps :=
  { value :=
      { znoGapEV := 2.8823, mgoGapEV := 7.80,
        provenance := "cited: Di Quarto et al. quadratic fit to experimental rocksalt-phase band gaps, converted by this paper to the Mg-fraction convention and evaluated at the end members; adopted without correction to the MgO-coherent strain state" },
    intake := arXiv_2612_25786_intake }

/-- Relaxed bulk mean-oxygen-core-level BGC difference of RS-ZnO relative to MgO, PBEsol. -/
def Ra86ef9f12eb5e1b9 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .relaxedBulkMeanO1s, functional := .pbesol,
        differenceEV := -0.156,
        provenance := "this paper: PBEsol bulk cells with cell vectors and ionic positions fully relaxed at zero external pressure, referenced to the independently relaxed MgO cell, common final static k-point mesh" },
    intake := arXiv_2612_25786_intake }

/-- Relaxed bulk branch-point-referenced BGC difference of RS-ZnO relative to MgO, PBEsol. -/
def Rf839772e5c7c10a2 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .relaxedBulkBranchPoint, functional := .pbesol,
        differenceEV := -0.178,
        provenance := "this paper: PBEsol independently relaxed bulk cells, standard branch-point band window, uncorrected eigenvalues, common final static k-point mesh" },
    intake := arXiv_2612_25786_intake }

/-- Range of individual paired strain-induced PBEsol gap shifts (coherent minus relaxed). -/
def Re0d9a15e2d136836 : Record ValueRangeEV :=
  { value :=
      { minEV := -0.0381, maxEV := 0.0581,
        provenance := "this paper: PBEsol gap of the MgO-coherent bulk structure minus that of the independently relaxed structure, for each unchanged cation configuration, over all sampled structures" },
    intake := arXiv_2612_25786_intake }

/-- PBEsol RS-ZnO/MgO interface BGC difference at the mesh of the HSE06 endpoint test. -/
def Rc2c71f924d2d6d72 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .explicitInterfaceMatchedO1s, functional := .pbesol,
        differenceEV := -1.003,
        provenance := "this paper: endpoint functional test at identical geometries and 4x4x1 interface k-point meshes" },
    intake := arXiv_2612_25786_intake }

/-- HSE06 RS-ZnO/MgO interface BGC difference in the endpoint test. -/
def Rbde6e005cf18cdc8 : Record CenterDifference :=
  { value :=
      { material := .rocksaltZnO, reference := .magnesiumOxide,
        alignment := .explicitInterfaceMatchedO1s, functional := .hse06,
        differenceEV := -1.164,
        provenance := "this paper: standard HSE06 with 25% exact exchange and screening parameter 0.2 per angstrom, identical geometries and 4x4x1 interface k-point meshes as the PBEsol test" },
    intake := arXiv_2612_25786_intake }

/-- Claim 1: Relative to MgO, the RS-ZnO center shifts by $-1.005$ eV at the explicit interface and by $-0.053$ eV in the coherent bulk core-reference model.
    The coherent bulk value is recorded as -0.0528 eV; -0.053 is its three-decimal rounding. -/
theorem arXiv_2612_25786_claim_1 :
    Rdf7efc75da6b38d6.value.alignment = .explicitInterfaceMatchedO1s ∧
    Rdf7efc75da6b38d6.value.material = .rocksaltZnO ∧
    Rdf7efc75da6b38d6.value.reference = .magnesiumOxide ∧
    Rdf7efc75da6b38d6.value.differenceEV = -1.005 ∧
    R988ff4df8be94f06.value.alignment = .coherentBulkMeanO1s ∧
    R988ff4df8be94f06.value.material = .rocksaltZnO ∧
    R988ff4df8be94f06.value.reference = .magnesiumOxide ∧
    RoundsTo R988ff4df8be94f06.value.differenceEV (-0.053) 0.0005 := by
  unfold RoundsTo; decide +kernel

/-- Claim 2: The difference identifies an effective interface lineup of $-0.952$ eV.
    The difference of the interface and coherent bulk core-reference center shifts is
    -0.9522 eV, which rounds to -0.952 at the stated precision. -/
theorem arXiv_2612_25786_claim_2 :
    RoundsTo (Rdf7efc75da6b38d6.value.differenceEV - R988ff4df8be94f06.value.differenceEV)
      (-0.952) 0.0005 := by
  unfold RoundsTo; decide +kernel

/-- Claim 3: With empirical rocksalt gaps, the interface gives valence and conduction-band offsets of $+1.45$ and $-3.46$ eV.
    Offsets are reconstructed by Eq. 4 from the interface center and the empirical RS
    end-member gaps; they round to the stated values at two decimals. -/
theorem arXiv_2612_25786_claim_3 :
    RoundsTo (valenceOffsetFromCenter Rdf7efc75da6b38d6.value.differenceEV
        (Rdd5e2d01c0b1213a.value.znoGapEV - Rdd5e2d01c0b1213a.value.mgoGapEV)) 1.45 0.005 ∧
    RoundsTo (conductionOffsetFromCenter Rdf7efc75da6b38d6.value.differenceEV
        (Rdd5e2d01c0b1213a.value.znoGapEV - Rdd5e2d01c0b1213a.value.mgoGapEV)) (-3.46) 0.005 := by
  unfold RoundsTo valenceOffsetFromCenter conductionOffsetFromCenter; decide +kernel

/-- Claim 4: Independently relaxed bulk models using O 1s and branch-point references give center shifts of $-0.156$ and $-0.178$ eV at RS-ZnO. -/
theorem arXiv_2612_25786_claim_4 :
    Ra86ef9f12eb5e1b9.value.alignment = .relaxedBulkMeanO1s ∧
    Ra86ef9f12eb5e1b9.value.material = .rocksaltZnO ∧
    Ra86ef9f12eb5e1b9.value.differenceEV = -0.156 ∧
    Rf839772e5c7c10a2.value.alignment = .relaxedBulkBranchPoint ∧
    Rf839772e5c7c10a2.value.material = .rocksaltZnO ∧
    Rf839772e5c7c10a2.value.differenceEV = -0.178 := by
  decide +kernel

/-- Claim 5: Paired bulk calculations give strain-induced gap changes of up to 0.058 eV in magnitude
    The largest magnitude among the individual paired shifts is 0.0581 eV, which rounds
    to 0.058 at three decimals. -/
theorem arXiv_2612_25786_claim_5 :
    RoundsTo (ratMax (ratAbs Re0d9a15e2d136836.value.minEV) (ratAbs Re0d9a15e2d136836.value.maxEV))
      0.058 0.0005 := by
  unfold RoundsTo ratMax ratAbs; decide +kernel

/-- Claim 6: an HSE06 endpoint test shifts the interface center difference by approximately 0.16 eV
    The magnitude of the HSE06 minus PBEsol interface center difference at the test mesh is
    0.161 eV, which rounds to 0.16 at the two decimals stated. -/
theorem arXiv_2612_25786_claim_6 :
    Rbde6e005cf18cdc8.value.functional = .hse06 ∧
    Rc2c71f924d2d6d72.value.functional = .pbesol ∧
    RoundsTo (ratAbs (Rbde6e005cf18cdc8.value.differenceEV - Rc2c71f924d2d6d72.value.differenceEV))
      0.16 0.005 := by
  unfold RoundsTo ratAbs; decide +kernel

end Organum
