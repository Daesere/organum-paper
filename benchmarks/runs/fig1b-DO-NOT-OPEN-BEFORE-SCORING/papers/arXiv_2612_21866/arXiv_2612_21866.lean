import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_21866_intake : Intake :=
  { source := "sha256:7a5b382d406040f16801ec5842d01741c1745677c1112432814b609a16b1f98a", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- ten to a natural power as a rational number: `tenPowRat e = 10^e`. A value a paper
    states in scientific notation as `m × 10^(−e)` is written `m / tenPowRat e`. -/
def tenPowRat : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPowRat n

/-- `x` agrees with a value `v` that is stated to `d` decimal places: `x` lies within half a
    unit of the last stated digit of `v`, i.e. `v − ½·10^(−d) ≤ x ≤ v + ½·10^(−d)`. This reads
    "approximately v" as "v is `x` rounded to the digits shown". -/
def matchesToStatedDigits (x v : Rat) (d : Nat) : Bool :=
  decide (v - 1 / (2 * tenPowRat d) ≤ x) && decide (x ≤ v + 1 / (2 * tenPowRat d))

/-- `x` and `y` are both nonzero and of opposite sign. -/
def oppositeSignRat (x y : Rat) : Bool :=
  (decide (x < 0) && decide (0 < y)) || (decide (0 < x) && decide (y < 0))

/-- how a paper states a number: without qualification, or qualified as approximate
    ("approximately", "≈", "≃"). -/
inductive RatQualifier where
  /-- stated without qualification -/
  | asStated
  /-- stated as approximate -/
  | approximately
  deriving DecidableEq, Repr

/-- a rational number together with the qualifier the paper attaches to it. -/
structure QualifiedRat where
  /-- the number as written -/
  value : Rat
  /-- whether the paper states it as approximate -/
  qualifier : RatQualifier

/-- crystal orientations (facets) of corundum α-Fe₂O₃ (hematite), by conventional plane name;
    the Miller–Bravais indices are given per constructor. -/
inductive HematiteFacet where
  /-- the (0 1 −1 2) plane, called the R-cut -/
  | rCut
  /-- the (0 0 0 1) basal plane (c-plane) -/
  | cPlane
  /-- the (1 0 −1 0) plane (m-plane) -/
  | mPlane
  /-- the (1 1 −2 0) plane (a-plane) -/
  | aPlane
  deriving DecidableEq, Repr

/-- bulk-projection coherences of one hematite facet, computed in this paper from spin-polarized
    PBE+U bulk bands (VASP 6.3, PAW, U_eff = 4 eV on Fe-3d, collinear, no SOC, 17×17×17 mesh)
    for the Néel-domain bulk. Bulk momenta with a common projected surface momentum k∥ are
    grouped along k⊥; with Δ_v the signed valence-edge spin splitting and
    w = f_{O-p}·|P_sub|: C_AM = Σ_{k∥}|Σ_{k⊥} Δ_v| / Σ_k |Δ_v|,
    C_chem = Σ_{k∥}|Σ_{k⊥} w Δ_v| / Σ_k w|Δ_v| (the chemistry-weighted projection coherence),
    and C_active is C_chem restricted to active states (|Δ_v| ≥ 0.20 eV, |P_sub| ≥ 0.6,
    f_{O-p} ≥ 0.6). "Narrow" is the window of momenta within 0.10 eV of the global valence-band
    maximum, "Wide" within 0.25 eV. All values dimensionless, in [0, 1]. These are bulk-based
    descriptors, not spectral weights of a terminated surface. -/
structure FacetProjectionCoherence where
  /-- the facet -/
  facet : HematiteFacet
  /-- C_AM, 0.10 eV window -/
  cAMNarrow : Rat
  /-- C_chem, 0.10 eV window -/
  cChemNarrow : Rat
  /-- C_active, 0.10 eV window -/
  cActiveNarrow : Rat
  /-- C_AM, 0.25 eV window -/
  cAMWide : Rat
  /-- C_chem, 0.25 eV window -/
  cChemWide : Rat
  /-- C_active, 0.25 eV window -/
  cActiveWide : Rat

/-- weighted spin-resolved spectral metrics of a clean, relaxed, stoichiometric 50-atom hematite
    slab, computed in this paper from PBE+U (collinear, no SOC) spectral weights A^σ(k∥, E),
    summed with weights over the 221 irreducible momenta of a 21×21×1 Γ-centred mesh and
    integrated over the upper-valence energy window 𝒲. Dimensionless. The paper does not state
    the width of 𝒲 for these numbers. -/
structure SurfaceSpectralSpin where
  /-- the facet of the slab -/
  facet : HematiteFacet
  /-- unsigned spin contrast C_spin = Σ w ∫|A↑ − A↓| dE / Σ w ∫(A↑ + A↓) dE -/
  unsignedContrast : Rat
  /-- signed spectral polarization P̄ = Σ w ∫(A↑ − A↓) dE / Σ w ∫(A↑ + A↓) dE -/
  signedPolarization : Rat

/-- the two Fe partner sites of the relaxed stoichiometric 50-atom R-cut hematite slab that the
    paper uses for adsorption, by the paper's atom labels. -/
inductive RCutFeSite where
  /-- the paper's Fe18, on fixed geometrical Fe sublattice 𝓑 -/
  | fe18
  /-- the paper's Fe20, on fixed geometrical Fe sublattice 𝓐 -/
  | fe20
  deriving DecidableEq, Repr

/-- signed local spectral polarization P̄ᵢ (the `SurfaceSpectralSpin.signedPolarization`
    definition restricted to site i) at the clean R-cut partner sites Fe18 (𝓑) and Fe20 (𝓐),
    which lie at the same reported depth below the outermost surface; computed in this paper
    on the same slab, mesh and energy window. Dimensionless. -/
structure RCutPartnerSitePolarization where
  /-- P̄ at Fe18 -/
  fe18Signed : Rat
  /-- P̄ at Fe20 -/
  fe20Signed : Rat

/-- adsorbed intermediates of the associative oxygen evolution reaction. -/
inductive OERIntermediateSpecies where
  /-- hydroxyl, OH* -/
  | OH
  /-- atomic oxygen, O* -/
  | O
  /-- hydroperoxyl, OOH* -/
  | OOH
  deriving DecidableEq, Repr

/-- qualitative report of the integrated whole-cell spin magnetization of a DFT calculation,
    for when the paper describes it in words without a number. -/
inductive CellMagnetizationReport where
  /-- the paper reports it as negligible -/
  | negligible
  /-- the paper reports it as finite -/
  | finite
  deriving DecidableEq, Repr

/-- a same-site reversal of the Néel domain of the R-cut slab with an adsorbate, at identical
    atomic geometry (symmetry operations that could relabel the magnetic state disabled),
    PBE+U, collinear, no SOC, computed in this paper. Oxygen moments are PAW-sphere
    projections in Bohr magnetons (μ_B), listed in the order "from" (initial domain) "to"
    (reversed domain) as the paper reports them. -/
structure SameSiteNeelReversal where
  /-- the adsorption site -/
  site : RCutFeSite
  /-- the adsorbate -/
  adsorbate : OERIntermediateSpecies
  /-- whether the two calculations use identical atomic geometry -/
  identicalGeometry : Bool
  /-- adsorbate oxygen PAW-sphere moment before reversal, μ_B -/
  oxygenMomentInitialDomain : QualifiedRat
  /-- adsorbate oxygen PAW-sphere moment after reversal, μ_B -/
  oxygenMomentReversedDomain : QualifiedRat
  /-- integrated cell magnetization before reversal -/
  cellMagnetizationInitialDomain : CellMagnetizationReport
  /-- integrated cell magnetization after reversal -/
  cellMagnetizationReversedDomain : CellMagnetizationReport

/-- geometry and oxygen PAW-sphere moments of one OER intermediate adsorbed at one R-cut Fe
    partner site, from the selected relaxed adsorption configuration (PBE+U, collinear, no
    SOC), computed in this paper. Distances in Å, moments in μ_B. -/
structure AdsorbateGeometryMoments where
  /-- the intermediate -/
  intermediate : OERIntermediateSpecies
  /-- the adsorption site -/
  site : RCutFeSite
  /-- Fe–O distance to the bound (proximal) oxygen, Å -/
  feODistance : Rat
  /-- O–O distance, Å, when the intermediate has two oxygens -/
  oODistance : Option Rat
  /-- PAW-sphere moment of the proximal (Fe-bound) oxygen, μ_B -/
  proximalOMoment : Rat
  /-- PAW-sphere moment of the distal oxygen, μ_B, when present -/
  distalOMoment : Option Rat

/-- bulk-projection coherences of the R-cut (Table S2 of this paper). -/
def R3612be06e0d73cde : Record FacetProjectionCoherence :=
  { value :=
      { facet := HematiteFacet.rCut,
        cAMNarrow := 0.679, cChemNarrow := 0.692, cActiveNarrow := 0.877,
        cAMWide := 0.529, cChemWide := 0.548, cActiveWide := 0.820 },
    intake := arXiv_2612_21866_intake }

/-- bulk-projection coherences of the (0001) facet (Table S2 of this paper). -/
def R0e78900d13e73d30 : Record FacetProjectionCoherence :=
  { value :=
      { facet := HematiteFacet.cPlane,
        cAMNarrow := 0.272, cChemNarrow := 0.288, cActiveNarrow := 0.373,
        cAMWide := 0.262, cChemWide := 0.277, cActiveWide := 0.501 },
    intake := arXiv_2612_21866_intake }

/-- bulk-projection coherences of the (1 0 −1 0) facet (Table S2 of this paper). -/
def R186f4d0afe977b61 : Record FacetProjectionCoherence :=
  { value :=
      { facet := HematiteFacet.mPlane,
        cAMNarrow := 0.202, cChemNarrow := 0.217, cActiveNarrow := 0.586,
        cAMWide := 0.048, cChemWide := 0.067, cActiveWide := 0.529 },
    intake := arXiv_2612_21866_intake }

/-- bulk-projection coherences of the (1 1 −2 0) facet (Table S2 of this paper). -/
def R656f4ae26cd0f3d9 : Record FacetProjectionCoherence :=
  { value :=
      { facet := HematiteFacet.aPlane,
        cAMNarrow := 0.043, cChemNarrow := 0.049, cActiveNarrow := 0.072,
        cAMWide := 0.025, cChemWide := 0.031, cActiveWide := 0.058 },
    intake := arXiv_2612_21866_intake }

/-- weighted surface spectral spin metrics of the clean R-cut slab. -/
def R25cdc841f9890fa0 : Record SurfaceSpectralSpin :=
  { value :=
      { facet := HematiteFacet.rCut,
        unsignedContrast := 0.403,
        signedPolarization := 2.69 / tenPowRat 4 },
    intake := arXiv_2612_21866_intake }

/-- signed local spectral polarizations at the clean R-cut partner sites Fe18 and Fe20. -/
def R6e01501f4bdd4814 : Record RCutPartnerSitePolarization :=
  { value := { fe18Signed := -0.5547, fe20Signed := 0.5549 },
    intake := arXiv_2612_21866_intake }

/-- same-site Néel reversal of O* at Fe18 at identical geometry. -/
def Rd248bd48cbbd3a1b : Record SameSiteNeelReversal :=
  { value :=
      { site := RCutFeSite.fe18,
        adsorbate := OERIntermediateSpecies.O,
        identicalGeometry := true,
        oxygenMomentInitialDomain := { value := -0.32, qualifier := RatQualifier.approximately },
        oxygenMomentReversedDomain := { value := 0.32, qualifier := RatQualifier.approximately },
        cellMagnetizationInitialDomain := CellMagnetizationReport.negligible,
        cellMagnetizationReversedDomain := CellMagnetizationReport.negligible },
    intake := arXiv_2612_21866_intake }

/-- OH* at Fe18 (Table S5 of this paper). -/
def Ra6fe764d9c23967c : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.OH, site := RCutFeSite.fe18,
        feODistance := 1.827, oODistance := none,
        proximalOMoment := -0.245, distalOMoment := none },
    intake := arXiv_2612_21866_intake }

/-- OH* at Fe20 (Table S5 of this paper). -/
def Rcc730fd7e2bd301a : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.OH, site := RCutFeSite.fe20,
        feODistance := 1.826, oODistance := none,
        proximalOMoment := 0.244, distalOMoment := none },
    intake := arXiv_2612_21866_intake }

/-- O* at Fe18 (Table S5 of this paper). -/
def R962fecf4021e6a00 : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.O, site := RCutFeSite.fe18,
        feODistance := 1.622, oODistance := none,
        proximalOMoment := -0.314, distalOMoment := none },
    intake := arXiv_2612_21866_intake }

/-- O* at Fe20 (Table S5 of this paper). -/
def R27a84cc488bd471e : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.O, site := RCutFeSite.fe20,
        feODistance := 1.611, oODistance := none,
        proximalOMoment := 0.239, distalOMoment := none },
    intake := arXiv_2612_21866_intake }

/-- OOH* at Fe18 (Table S5 of this paper). -/
def R57bb82427e66a2fd : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.OOH, site := RCutFeSite.fe18,
        feODistance := 2.065, oODistance := some 1.389,
        proximalOMoment := -0.431, distalOMoment := some (-0.177) },
    intake := arXiv_2612_21866_intake }

/-- OOH* at Fe20 (Table S5 of this paper). -/
def R7f3d8d1aa95736ff : Record AdsorbateGeometryMoments :=
  { value :=
      { intermediate := OERIntermediateSpecies.OOH, site := RCutFeSite.fe20,
        feODistance := 2.057, oODistance := some 1.392,
        proximalOMoment := 0.430, distalOMoment := some 0.174 },
    intake := arXiv_2612_21866_intake }

/-- Claim 1: A chemistry-weighted projection descriptor identifies the R-cut as the most favorable of four investigated orientations for preserving chemically relevant altermagnetic spin sectors.

    "Most favorable" is read by the paper's own criterion: a higher chemistry-weighted
    projection coherence C_chem means weaker cancellation of weighted spin splittings upon
    projection. The R-cut's C_chem exceeds that of each of the other three facets in both
    near-VBM windows. -/
theorem arXiv_2612_21866_claim_1 :
    R3612be06e0d73cde.value.facet = HematiteFacet.rCut ∧
    R0e78900d13e73d30.value.facet = HematiteFacet.cPlane ∧
    R186f4d0afe977b61.value.facet = HematiteFacet.mPlane ∧
    R656f4ae26cd0f3d9.value.facet = HematiteFacet.aPlane ∧
    R0e78900d13e73d30.value.cChemNarrow < R3612be06e0d73cde.value.cChemNarrow ∧
    R186f4d0afe977b61.value.cChemNarrow < R3612be06e0d73cde.value.cChemNarrow ∧
    R656f4ae26cd0f3d9.value.cChemNarrow < R3612be06e0d73cde.value.cChemNarrow ∧
    R0e78900d13e73d30.value.cChemWide < R3612be06e0d73cde.value.cChemWide ∧
    R186f4d0afe977b61.value.cChemWide < R3612be06e0d73cde.value.cChemWide ∧
    R656f4ae26cd0f3d9.value.cChemWide < R3612be06e0d73cde.value.cChemWide := by
  decide +kernel

/-- Claim 2: The resulting surface hosts opposite local spin polarizations of approximately $\pm55.5\%$ despite nearly vanishing net spectral polarization.

    "Approximately ±55.5%" is read as: the Fe18 and Fe20 signed local polarizations have opposite
    signs and magnitudes that round to 0.555 at the digits shown. "Nearly vanishing" is read by
    the paper's own comparison: the signed surface polarization is less than 0.07% of the
    unsigned spin contrast of the same surface and window. -/
theorem arXiv_2612_21866_claim_2 :
    R25cdc841f9890fa0.value.facet = HematiteFacet.rCut ∧
    R6e01501f4bdd4814.value.fe18Signed < 0 ∧
    0 < R6e01501f4bdd4814.value.fe20Signed ∧
    matchesToStatedDigits (-R6e01501f4bdd4814.value.fe18Signed) ((55.5 : Rat) / 100) 3 = true ∧
    matchesToStatedDigits R6e01501f4bdd4814.value.fe20Signed ((55.5 : Rat) / 100) 3 = true ∧
    -((0.07 : Rat) / 100 * R25cdc841f9890fa0.value.unsignedContrast)
      < R25cdc841f9890fa0.value.signedPolarization ∧
    R25cdc841f9890fa0.value.signedPolarization
      < (0.07 : Rat) / 100 * R25cdc841f9890fa0.value.unsignedContrast := by
  decide +kernel

/-- Claim 3: At an identical adsorption geometry, Néel reversal switches the oxygen adsorbate moment from approximately $-0.32$ to $+0.32~μ_{\rm B}$ while maintaining negligible total magnetization.

    The reversal is the recorded same-site Fe18–O* pair; "negligible" is the paper's own
    report of the integrated cell magnetization of both calculations, which it gives without
    a number. -/
theorem arXiv_2612_21866_claim_3 :
    Rd248bd48cbbd3a1b.value.identicalGeometry = true ∧
    Rd248bd48cbbd3a1b.value.adsorbate = OERIntermediateSpecies.O ∧
    Rd248bd48cbbd3a1b.value.oxygenMomentInitialDomain.value = -0.32 ∧
    Rd248bd48cbbd3a1b.value.oxygenMomentInitialDomain.qualifier = RatQualifier.approximately ∧
    Rd248bd48cbbd3a1b.value.oxygenMomentReversedDomain.value = 0.32 ∧
    Rd248bd48cbbd3a1b.value.oxygenMomentReversedDomain.qualifier = RatQualifier.approximately ∧
    Rd248bd48cbbd3a1b.value.cellMagnetizationInitialDomain = CellMagnetizationReport.negligible ∧
    Rd248bd48cbbd3a1b.value.cellMagnetizationReversedDomain = CellMagnetizationReport.negligible := by
  decide +kernel

/-- Claim 4: Opposite local spin polarization persists across OH$^*$, O$^*$, and OOH$^*$ intermediates at chemically matched partner sites, despite their similar reaction free-energy landscapes.

    Proved: for each of OH*, O* and OOH*, the Fe-bound oxygen moment at Fe18 and at Fe20 have
    opposite signs.
    not stated: similar: the paper gives no tolerance or test under which two CHE free-energy profiles count as similar. -/
theorem arXiv_2612_21866_claim_4 :
    Ra6fe764d9c23967c.value.intermediate = OERIntermediateSpecies.OH ∧
    Ra6fe764d9c23967c.value.site = RCutFeSite.fe18 ∧
    Rcc730fd7e2bd301a.value.intermediate = OERIntermediateSpecies.OH ∧
    Rcc730fd7e2bd301a.value.site = RCutFeSite.fe20 ∧
    oppositeSignRat Ra6fe764d9c23967c.value.proximalOMoment
      Rcc730fd7e2bd301a.value.proximalOMoment = true ∧
    R962fecf4021e6a00.value.intermediate = OERIntermediateSpecies.O ∧
    R962fecf4021e6a00.value.site = RCutFeSite.fe18 ∧
    R27a84cc488bd471e.value.intermediate = OERIntermediateSpecies.O ∧
    R27a84cc488bd471e.value.site = RCutFeSite.fe20 ∧
    oppositeSignRat R962fecf4021e6a00.value.proximalOMoment
      R27a84cc488bd471e.value.proximalOMoment = true ∧
    R57bb82427e66a2fd.value.intermediate = OERIntermediateSpecies.OOH ∧
    R57bb82427e66a2fd.value.site = RCutFeSite.fe18 ∧
    R7f3d8d1aa95736ff.value.intermediate = OERIntermediateSpecies.OOH ∧
    R7f3d8d1aa95736ff.value.site = RCutFeSite.fe20 ∧
    oppositeSignRat R57bb82427e66a2fd.value.proximalOMoment
      R7f3d8d1aa95736ff.value.proximalOMoment = true := by
  decide +kernel

end Organum
