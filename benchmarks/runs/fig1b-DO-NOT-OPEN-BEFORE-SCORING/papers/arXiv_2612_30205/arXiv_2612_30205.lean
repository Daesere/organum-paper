import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_30205_intake : Intake :=
  { source := "sha256:7c179102f5f846aa1ed7bcd28ef8a499c304661544744ed3a8ba76547dde9749", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- The direction of the out-of-plane ferroelectric polarization of an
    In2Se3 layer. The paper writes the two states as P↑ and P↓. -/
inductive FerroelectricPolarization where
  /-- the state the paper writes P↑ -/
  | up
  /-- the state the paper writes P↓ -/
  | down
  deriving DecidableEq, Repr

/-- The registry of a monolayer on a substrate monolayer: the top, hollow or
    bridge stacking. -/
inductive InterfaceStacking where
  /-- top stacking -/
  | top
  /-- hollow stacking -/
  | hollow
  /-- bridge stacking -/
  | bridge
  deriving DecidableEq, Repr

/-- The monolayer MnBi2Te4 system a computed value is about, with the
    magnetization along z. It is either the freestanding monolayer or the
    monolayer on an α-In2Se3 monolayer in a given stacking and polarization
    state. -/
inductive MbtSystem where
  /-- freestanding monolayer MnBi2Te4 -/
  | freestanding
  /-- monolayer MnBi2Te4 on monolayer α-In2Se3 -/
  | onIndiumSelenide (stacking : InterfaceStacking) (polarization : FerroelectricPolarization)
  deriving DecidableEq, Repr

/-- A layer of the MnBi2Te4/In2Se3 heterostructure. -/
inductive HeteroLayer where
  /-- the MnBi2Te4 layer -/
  | mbt
  /-- the In2Se3 layer -/
  | indiumSelenide
  deriving DecidableEq, Repr

/-- Whether a band is a valence band or a conduction band. -/
inductive BandKind where
  /-- valence band -/
  | valence
  /-- conduction band -/
  | conduction
  deriving DecidableEq, Repr

/-- Where in the two-dimensional Brillouin zone a band feature is stated to lie. -/
inductive ZoneLocation where
  /-- at the zone centre Γ -/
  | gamma
  /-- on the Γ–K line -/
  | gammaKLine
  /-- the paper does not say where -/
  | notStated
  deriving DecidableEq, Repr

/-- An intrinsic spin Hall conductivity component σ^γ_{αβ} for a charge
    current along x. In this component the spin current flows along α, the
    charge current along β, and the spin polarization points along γ. The
    direction x is normal to a vertical mirror M_x of the structure, and y
    lies in that mirror. -/
inductive SpinHallComponent where
  /-- σ^z_{yx}. Spin current, charge current and spin polarization are
      mutually orthogonal: the conventional component, CSHC. -/
  | conventionalZYX
  /-- σ^y_{yx}. The spin polarization is parallel to the flow of the spin
      current: the anomalous component, ASHC. -/
  | anomalousYYX
  deriving DecidableEq, Repr

/-- The unit of a two-dimensional sheet spin Hall conductance
    σ^2D = σ^3D c, where c is the supercell height. -/
inductive SheetSpinHallUnit where
  /-- multiples of ten to the minus five times (ħ/e) S -/
  | tenToMinusFiveHbarOverESiemens
  deriving DecidableEq, Repr

/-- How a spin Hall value was computed. -/
inductive SpinHallMethod where
  /-- The intrinsic contribution from the Kubo formula, which is the
      Fermi-sea, time-reversal-even part. It is evaluated by Wannier
      interpolation with symmetry-adapted Wannier functions and postw90, on
      a first-principles PBE + GGA+U electronic structure with spin-orbit
      coupling and the magnetization along z. The sum runs over all bands,
      and the Fermi level is shifted rigidly. -/
  | intrinsicKuboWannier
  /-- The same calculation, with the spin operator projected onto the
      Wannier functions centred in one layer. -/
  | layerProjectedKuboWannier
  deriving DecidableEq, Repr

/-- How a band-structure value was computed. -/
inductive BandStructureMethod where
  /-- A first-principles PBE + GGA+U band structure with spin-orbit coupling
      and the magnetization along z. The structure is relaxed with the
      D3(BJ) van der Waals correction, in a 1×1 supercell at the MnBi2Te4
      lattice constant, with a dipole correction. Layer character is the
      relative weight on each layer. Energies are measured from the Fermi
      level of the self-consistent calculation. -/
  | firstPrinciplesLayerResolved
  deriving DecidableEq, Repr

/-- How a symmetry statement was obtained. -/
inductive SymmetryBasis where
  /-- from the symmetry analysis of the stated (relaxed) structure -/
  | structuralSymmetryAnalysis
  deriving DecidableEq, Repr

/-- Whether a value was computed in the paper or stated in it without a
    computation. -/
inductive ValueProvenance where
  /-- computed in this paper -/
  | computedInThisPaper
  /-- stated in this paper as a known property, without a computation here -/
  | statedWithoutComputation
  deriving DecidableEq, Repr

/-- A ferroelectric material. -/
inductive FerroelectricMaterial where
  /-- two-dimensional ferroelectric α-In2Se3 -/
  | alphaIndiumSelenide
  deriving DecidableEq, Repr

/-- A closed window of energies E − E_F, in eV, measured from the Fermi
    level of the self-consistent calculation. -/
structure EnergyWindowEV where
  /-- lower end, eV -/
  lo : Rat
  /-- upper end, eV -/
  hi : Rat

/-- Whether a structure has spatial inversion symmetry, as the paper states. -/
structure InversionSymmetryFinding where
  /-- the structure -/
  system : MbtSystem
  /-- whether inversion is a symmetry of the structure -/
  inversionPresent : Bool
  /-- how the statement was obtained -/
  basis : SymmetryBasis

/-- The window-averaged magnitude of one spin Hall component for freestanding
    MnBi2Te4 and for MnBi2Te4 on In2Se3 in one polarization state, together
    with the enhancement factor the paper reports for that pair. -/
structure SubstrateEnhancementFinding where
  /-- the component -/
  component : SpinHallComponent
  /-- stacking of the heterostructure -/
  stacking : InterfaceStacking
  /-- polarization state of the heterostructure -/
  polarization : FerroelectricPolarization
  /-- the energy window the magnitude is averaged over -/
  window : EnergyWindowEV
  /-- window-averaged magnitude for freestanding MnBi2Te4 -/
  freestandingAverage : Rat
  /-- window-averaged magnitude for the heterostructure -/
  heterostructureAverage : Rat
  /-- unit of both averages -/
  unit : SheetSpinHallUnit
  /-- the enhancement factor as the paper states it -/
  reportedFactor : Rat
  /-- how the values were computed -/
  method : SpinHallMethod

/-- The energies of both band edges of a heterostructure with a gap, the
    layer each edge derives from, and the gap. -/
structure HeteroGapFinding where
  /-- the structure -/
  system : MbtSystem
  /-- layer the valence-band maximum derives from -/
  valenceEdgeLayer : HeteroLayer
  /-- valence-band maximum, eV relative to E_F -/
  valenceEdgeEV : Rat
  /-- where the valence-band maximum lies -/
  valenceEdgeLocation : ZoneLocation
  /-- layer the conduction-band minimum derives from -/
  conductionEdgeLayer : HeteroLayer
  /-- conduction-band minimum, eV relative to E_F -/
  conductionEdgeEV : Rat
  /-- where the conduction-band minimum lies -/
  conductionEdgeLocation : ZoneLocation
  /-- the gap, meV -/
  gapMeV : Rat
  /-- whether the gap is indirect -/
  indirect : Bool
  /-- how the values were computed -/
  method : BandStructureMethod

/-- The energy the paper gives for the top of a valence band or the bottom
    of a conduction band of one layer in a computed heterostructure band
    structure. Unlike `HeteroGapFinding`, it locates a single band of a
    single layer. -/
structure BandExtremumFinding where
  /-- the structure -/
  system : MbtSystem
  /-- the layer the band derives from -/
  layer : HeteroLayer
  /-- valence (energy of its top) or conduction (energy of its bottom) -/
  band : BandKind
  /-- the energy, eV relative to E_F -/
  energyEV : Rat
  /-- whether the paper gives the energy as approximate ("about") -/
  approximate : Bool
  /-- where the extremum lies -/
  location : ZoneLocation
  /-- how the value was computed -/
  method : BandStructureMethod

/-- The energy overlap between the valence band of one layer and the
    conduction band of the other, where the latter starts below the former. -/
structure BandOverlapFinding where
  /-- the structure -/
  system : MbtSystem
  /-- layer of the valence band -/
  valenceLayer : HeteroLayer
  /-- layer of the conduction band -/
  conductionLayer : HeteroLayer
  /-- the overlap, meV -/
  overlapMeV : Rat
  /-- how the value was computed -/
  method : BandStructureMethod

/-- An anticrossing between a band of one layer and a band of the other
    layer in a computed heterostructure band structure. -/
structure AnticrossingFinding where
  /-- the structure -/
  system : MbtSystem
  /-- layer of the first band -/
  firstLayer : HeteroLayer
  /-- kind of the first band -/
  firstBand : BandKind
  /-- layer of the second band -/
  secondLayer : HeteroLayer
  /-- kind of the second band -/
  secondBand : BandKind
  /-- smallest stated distance of the anticrossing from Γ, in units of |ΓM| -/
  distanceFromGammaLo : Rat
  /-- largest stated distance of the anticrossing from Γ, in units of |ΓM| -/
  distanceFromGammaHi : Rat
  /-- lower end of the stated weight of the second layer in the mixed states -/
  secondLayerWeightLo : Rat
  /-- upper end of the stated weight of the second layer in the mixed states -/
  secondLayerWeightHi : Rat
  /-- the separation of the anticrossing bands, in the paper's words -/
  separation : String
  /-- how the values were computed -/
  method : BandStructureMethod

/-- The range the paper gives for the magnitude of a spin Hall component
    over an energy window. -/
structure SpinHallMagnitudeRange where
  /-- the structure -/
  system : MbtSystem
  /-- the component -/
  component : SpinHallComponent
  /-- the energy window -/
  window : EnergyWindowEV
  /-- smallest magnitude in the window -/
  magnitudeLo : Rat
  /-- largest magnitude in the window -/
  magnitudeHi : Rat
  /-- unit -/
  unit : SheetSpinHallUnit
  /-- how the values were computed -/
  method : SpinHallMethod

/-- A strict upper bound the paper gives for the magnitude of a spin Hall
    component over an energy window ("stays below"). -/
structure SpinHallMagnitudeUpperBound where
  /-- the structure -/
  system : MbtSystem
  /-- the component -/
  component : SpinHallComponent
  /-- the energy window -/
  window : EnergyWindowEV
  /-- the magnitude stays below this value throughout the window -/
  strictlyBelow : Rat
  /-- unit -/
  unit : SheetSpinHallUnit
  /-- how the values were computed -/
  method : SpinHallMethod

/-- The ratio of the magnitude of a spin Hall component in one polarization
    state to its magnitude in the other, at the same Fermi level. It is given
    as the range the ratio takes over an energy window. -/
structure PolarizationContrastFinding where
  /-- the component -/
  component : SpinHallComponent
  /-- stacking of the heterostructure -/
  stacking : InterfaceStacking
  /-- the energy window -/
  window : EnergyWindowEV
  /-- polarization state in the numerator -/
  numerator : FerroelectricPolarization
  /-- polarization state in the denominator -/
  denominator : FerroelectricPolarization
  /-- smallest ratio in the window -/
  ratioLo : Rat
  /-- largest ratio in the window -/
  ratioHi : Rat
  /-- how the values were computed -/
  method : SpinHallMethod

/-- A spin Hall component at one energy, split into the parts obtained by
    projecting the spin operator onto each layer. -/
structure LayerProjectedSpinHall where
  /-- the structure -/
  system : MbtSystem
  /-- the component -/
  component : SpinHallComponent
  /-- the energy E − E_F, eV -/
  energyEV : Rat
  /-- total value (signed) -/
  total : Rat
  /-- part projected onto MnBi2Te4 (signed) -/
  mbtPart : Rat
  /-- part projected onto In2Se3 (signed) -/
  indiumSelenidePart : Rat
  /-- the terms between the two layers stay below this magnitude -/
  interlayerBelow : Rat
  /-- unit -/
  unit : SheetSpinHallUnit
  /-- how the values were computed -/
  method : SpinHallMethod

/-- Whether the polarization of a ferroelectric is remanent. A remanent
    polarization keeps its direction without an applied field. -/
structure FerroelectricRemanenceFinding where
  /-- the material -/
  material : FerroelectricMaterial
  /-- whether its polarization is remanent -/
  polarizationRemanent : Bool
  /-- where the statement comes from -/
  provenance : ValueProvenance

/-- The absolute value of a rational number. -/
def ratAbs (x : Rat) : Rat := if x < 0 then -x else x

/-- The polarization contrast the paper uses to call the anomalous spin Hall
    effect switched on and off rather than tuned. In the paper the P↑ state
    generates "more than ten times less" anomalous spin current than P↓, so
    the ratio of the magnitudes for P↓ and P↑ must exceed ten. -/
def onOffContrast : Rat := 10

/-- Type-I (nested) band alignment of a heterostructure, which holds when
    all of the following are true:
    - both band edges of the heterostructure come from the same layer;
    - a positive gap separates the two edges;
    - the conduction band of the other layer starts above that conduction-band
      edge.

    The valence side of the other layer is covered by the statement that
    both edges come from one layer. -/
def NestedTypeIAlignment (g : HeteroGapFinding) (other : BandExtremumFinding) : Prop :=
  g.valenceEdgeLayer = g.conductionEdgeLayer ∧ (0 : Rat) < g.gapMeV ∧
  other.system = g.system ∧ other.layer ≠ g.conductionEdgeLayer ∧
  other.band = BandKind.conduction ∧ g.conductionEdgeEV < other.energyEV

/-- Type-III (broken-gap) band alignment: the conduction band of one layer
    starts below the valence-band maximum of the other layer, so the two
    bands overlap by a positive amount. -/
def BrokenGapTypeIIIAlignment (v c : BandExtremumFinding) (o : BandOverlapFinding) : Prop :=
  v.system = c.system ∧ o.system = v.system ∧
  v.band = BandKind.valence ∧ c.band = BandKind.conduction ∧ v.layer ≠ c.layer ∧
  o.valenceLayer = v.layer ∧ o.conductionLayer = c.layer ∧
  c.energyEV < v.energyEV ∧ (0 : Rat) < o.overlapMeV

/-- The states at an anticrossing are hybridized across the two layers: the
    stated weight of the second layer lies strictly between zero and one, so
    each state has weight on both layers. -/
def AnticrossingFinding.mixesLayers (a : AnticrossingFinding) : Prop :=
  (0 : Rat) < a.secondLayerWeightLo ∧ a.secondLayerWeightHi < 1

/-- Freestanding monolayer MnBi2Te4 has inversion symmetry. -/
def Rd6ffa99dd4aa0ec7 : Record InversionSymmetryFinding :=
  { value := { system := MbtSystem.freestanding, inversionPresent := true,
               basis := SymmetryBasis.structuralSymmetryAnalysis },
    intake := arXiv_2612_30205_intake }

/-- MnBi2Te4 on In2Se3, hollow stacking, P↑: the In2Se3 layer removes inversion. -/
def R175c984055d244c2 : Record InversionSymmetryFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up,
               inversionPresent := false,
               basis := SymmetryBasis.structuralSymmetryAnalysis },
    intake := arXiv_2612_30205_intake }

/-- MnBi2Te4 on In2Se3, hollow stacking, P↓: the In2Se3 layer removes inversion. -/
def R97962fc64469a221 : Record InversionSymmetryFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               inversionPresent := false,
               basis := SymmetryBasis.structuralSymmetryAnalysis },
    intake := arXiv_2612_30205_intake }

/-- Window-averaged |σ^y_yx|: freestanding 0.25 against P↑ 0.44, reported factor 1.8. -/
def Rd33b7f46f8e1fdb3 : Record SubstrateEnhancementFinding :=
  { value := { component := SpinHallComponent.anomalousYYX, stacking := InterfaceStacking.hollow,
               polarization := FerroelectricPolarization.up,
               window := { lo := -0.5, hi := 0 },
               freestandingAverage := 0.25, heterostructureAverage := 0.44,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               reportedFactor := 1.8, method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- Window-averaged |σ^y_yx|: freestanding 0.25 against P↓ 0.33, reported factor 1.3. -/
def R4e1e918ce64397b9 : Record SubstrateEnhancementFinding :=
  { value := { component := SpinHallComponent.anomalousYYX, stacking := InterfaceStacking.hollow,
               polarization := FerroelectricPolarization.down,
               window := { lo := -0.5, hi := 0 },
               freestandingAverage := 0.25, heterostructureAverage := 0.33,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               reportedFactor := 1.3, method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- Window-averaged |σ^z_yx|: freestanding 1.55 against P↑ 3.21, reported factor 2.1. -/
def R7f309ddacde58943 : Record SubstrateEnhancementFinding :=
  { value := { component := SpinHallComponent.conventionalZYX, stacking := InterfaceStacking.hollow,
               polarization := FerroelectricPolarization.up,
               window := { lo := -0.5, hi := 0 },
               freestandingAverage := 1.55, heterostructureAverage := 3.21,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               reportedFactor := 2.1, method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- Window-averaged |σ^z_yx|: freestanding 1.55 against P↓ 3.18, reported factor 2.1. -/
def Reb0a76cf6789f868 : Record SubstrateEnhancementFinding :=
  { value := { component := SpinHallComponent.conventionalZYX, stacking := InterfaceStacking.hollow,
               polarization := FerroelectricPolarization.down,
               window := { lo := -0.5, hi := 0 },
               freestandingAverage := 1.55, heterostructureAverage := 3.18,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               reportedFactor := 2.1, method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- P↑: both band edges derive from MnBi2Te4. The valence-band maximum lies at
    −0.096 eV on the Γ–K line and the conduction-band minimum at +0.12 eV at
    Γ, leaving an indirect gap of 212 meV. -/
def Rd09fa81bb44764df : Record HeteroGapFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up,
               valenceEdgeLayer := HeteroLayer.mbt, valenceEdgeEV := -0.096,
               valenceEdgeLocation := ZoneLocation.gammaKLine,
               conductionEdgeLayer := HeteroLayer.mbt, conductionEdgeEV := 0.12,
               conductionEdgeLocation := ZoneLocation.gamma,
               gapMeV := 212, indirect := true,
               method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- P↑: the In2Se3 conduction band starts about 0.6 eV above E_F. -/
def R0611944c6f8d1468 : Record BandExtremumFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up,
               layer := HeteroLayer.indiumSelenide, band := BandKind.conduction,
               energyEV := 0.6, approximate := true, location := ZoneLocation.notStated,
               method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- P↓: the In2Se3 conduction band falls to −0.23 eV at Γ. -/
def Rf6559f99847f85e8 : Record BandExtremumFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               layer := HeteroLayer.indiumSelenide, band := BandKind.conduction,
               energyEV := -0.23, approximate := false, location := ZoneLocation.gamma,
               method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- P↓: the MnBi2Te4 valence-band maximum lies at +0.03 eV. -/
def R35382f4851f8a0ea : Record BandExtremumFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               layer := HeteroLayer.mbt, band := BandKind.valence,
               energyEV := 0.03, approximate := false, location := ZoneLocation.notStated,
               method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- P↓: the MnBi2Te4 valence band and the In2Se3 conduction band overlap by 259 meV. -/
def R172dfaccfafae701 : Record BandOverlapFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               valenceLayer := HeteroLayer.mbt, conductionLayer := HeteroLayer.indiumSelenide,
               overlapMeV := 259, method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- P↓: the In2Se3 conduction band anticrosses the MnBi2Te4 valence band at
    0.10–0.16 |ΓM| from Γ. The In2Se3 weight of the mixed states is 0.4–0.6. -/
def R312fbd57c10b3d6c : Record AnticrossingFinding :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               firstLayer := HeteroLayer.mbt, firstBand := BandKind.valence,
               secondLayer := HeteroLayer.indiumSelenide, secondBand := BandKind.conduction,
               distanceFromGammaLo := 0.10, distanceFromGammaHi := 0.16,
               secondLayerWeightLo := 0.4, secondLayerWeightHi := 0.6,
               separation := "gaps of a few tens of meV",
               method := BandStructureMethod.firstPrinciplesLayerResolved },
    intake := arXiv_2612_30205_intake }

/-- For −0.115 ≤ E − E_F ≤ −0.095 eV, the ratio of |σ^y_yx| for P↓ to that for P↑ is 11–14. -/
def R1bb698a9c829a189 : Record PolarizationContrastFinding :=
  { value := { component := SpinHallComponent.anomalousYYX, stacking := InterfaceStacking.hollow,
               window := { lo := -0.115, hi := -0.095 },
               numerator := FerroelectricPolarization.down, denominator := FerroelectricPolarization.up,
               ratioLo := 11, ratioHi := 14, method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- For −0.115 ≤ E − E_F ≤ −0.095 eV, |σ^y_yx| of P↓ reaches 0.47–0.55. -/
def R68726ba17b8f509c : Record SpinHallMagnitudeRange :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               component := SpinHallComponent.anomalousYYX,
               window := { lo := -0.115, hi := -0.095 },
               magnitudeLo := 0.47, magnitudeHi := 0.55,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- For −0.115 ≤ E − E_F ≤ −0.095 eV, |σ^y_yx| of P↑ stays below 0.05. -/
def R5cf4c0079573d3a7 : Record SpinHallMagnitudeUpperBound :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up,
               component := SpinHallComponent.anomalousYYX,
               window := { lo := -0.115, hi := -0.095 },
               strictlyBelow := 0.05,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               method := SpinHallMethod.intrinsicKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- P↓ at −0.10 eV: σ^y_yx = −0.48, which is −0.75 from In2Se3 plus +0.27
    from MnBi2Te4. The terms between the layers stay below 0.01. -/
def R7966fa26e032d822 : Record LayerProjectedSpinHall :=
  { value := { system := MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down,
               component := SpinHallComponent.anomalousYYX,
               energyEV := -0.10, total := -0.48,
               mbtPart := 0.27, indiumSelenidePart := -0.75,
               interlayerBelow := 0.01,
               unit := SheetSpinHallUnit.tenToMinusFiveHbarOverESiemens,
               method := SpinHallMethod.layerProjectedKuboWannier },
    intake := arXiv_2612_30205_intake }

/-- The polarization of In2Se3 is remanent. The paper states this and does
    not compute it. -/
def Rcd517219bae24953 : Record FerroelectricRemanenceFinding :=
  { value := { material := FerroelectricMaterial.alphaIndiumSelenide,
               polarizationRemanent := true,
               provenance := ValueProvenance.statedWithoutComputation },
    intake := arXiv_2612_30205_intake }

/-- Claim 1: we show that a ferroelectric In$_{2}$Se$_{3}$ substrate switches the ASHE of monolayer MnBi$_{2}$Te$_{4}$ on and off in a nonvolatile way

    The claim is stated over the computed intrinsic ASHC, in the hollow
    stacking, for a Fermi level in the window the paper selects. It has three
    parts:
    - the ratio of |σ^y_yx| for P↓ to that for P↑ exceeds the paper's on/off
      contrast of ten;
    - the stated magnitude for P↓ exceeds the stated bound for P↑;
    - the polarization of In2Se3 is stated to be remanent, which makes the
      switch nonvolatile. -/
theorem arXiv_2612_30205_claim_1 :
    R1bb698a9c829a189.value.component = SpinHallComponent.anomalousYYX ∧
    R1bb698a9c829a189.value.stacking = InterfaceStacking.hollow ∧
    R1bb698a9c829a189.value.numerator = FerroelectricPolarization.down ∧
    R1bb698a9c829a189.value.denominator = FerroelectricPolarization.up ∧
    onOffContrast < R1bb698a9c829a189.value.ratioLo ∧
    R68726ba17b8f509c.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R5cf4c0079573d3a7.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up ∧
    R5cf4c0079573d3a7.value.strictlyBelow < R68726ba17b8f509c.value.magnitudeLo ∧
    Rcd517219bae24953.value.material = FerroelectricMaterial.alphaIndiumSelenide ∧
    Rcd517219bae24953.value.polarizationRemanent = true := by
  decide +kernel

/-- Claim 2: The polar interface breaks the inversion symmetry of MnBi$_{2}$Te$_{4}$ and enhances its anomalous and conventional spin Hall conductivities by factors of 1.3--1.8 and 2.1

    The claim has three parts:
    - freestanding MnBi2Te4 has inversion and both hollow-stacked
      heterostructures lack it;
    - in both polarization states, the window-averaged |σ^y_yx| and |σ^z_yx|
      of the heterostructure exceed those of freestanding MnBi2Te4;
    - the reported factors lie in 1.3–1.8 for the ASHC and equal 2.1 for the
      CSHC. -/
theorem arXiv_2612_30205_claim_2 :
    Rd6ffa99dd4aa0ec7.value.system = MbtSystem.freestanding ∧
    Rd6ffa99dd4aa0ec7.value.inversionPresent = true ∧
    R175c984055d244c2.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up ∧
    R175c984055d244c2.value.inversionPresent = false ∧
    R97962fc64469a221.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R97962fc64469a221.value.inversionPresent = false ∧
    Rd33b7f46f8e1fdb3.value.component = SpinHallComponent.anomalousYYX ∧
    Rd33b7f46f8e1fdb3.value.polarization = FerroelectricPolarization.up ∧
    Rd33b7f46f8e1fdb3.value.freestandingAverage < Rd33b7f46f8e1fdb3.value.heterostructureAverage ∧
    (1.3 : Rat) ≤ Rd33b7f46f8e1fdb3.value.reportedFactor ∧
    Rd33b7f46f8e1fdb3.value.reportedFactor ≤ (1.8 : Rat) ∧
    R4e1e918ce64397b9.value.component = SpinHallComponent.anomalousYYX ∧
    R4e1e918ce64397b9.value.polarization = FerroelectricPolarization.down ∧
    R4e1e918ce64397b9.value.freestandingAverage < R4e1e918ce64397b9.value.heterostructureAverage ∧
    (1.3 : Rat) ≤ R4e1e918ce64397b9.value.reportedFactor ∧
    R4e1e918ce64397b9.value.reportedFactor ≤ (1.8 : Rat) ∧
    R7f309ddacde58943.value.component = SpinHallComponent.conventionalZYX ∧
    R7f309ddacde58943.value.polarization = FerroelectricPolarization.up ∧
    R7f309ddacde58943.value.freestandingAverage < R7f309ddacde58943.value.heterostructureAverage ∧
    R7f309ddacde58943.value.reportedFactor = (2.1 : Rat) ∧
    Reb0a76cf6789f868.value.component = SpinHallComponent.conventionalZYX ∧
    Reb0a76cf6789f868.value.polarization = FerroelectricPolarization.down ∧
    Reb0a76cf6789f868.value.freestandingAverage < Reb0a76cf6789f868.value.heterostructureAverage ∧
    Reb0a76cf6789f868.value.reportedFactor = (2.1 : Rat) := by
  decide +kernel

/-- Claim 3: polarization reversal converts the band alignment from type I to type III, in which the MnBi$_{2}$Te$_{4}$ valence band and the In$_{2}$Se$_{3}$ conduction band hybridize near $Γ$

    The claim has three parts:
    - P↑ has nested type-I alignment, with both edges in MnBi2Te4 and the
      In2Se3 conduction band above them;
    - P↓ has broken-gap type-III alignment, with the In2Se3 conduction band
      below the MnBi2Te4 valence-band maximum and a positive overlap;
    - for P↓, the anticrossing of the MnBi2Te4 valence band with the In2Se3
      conduction band has states with weight on both layers.

    The stated distance of the anticrossing from Γ is recorded but not tested.
    not stated: near: the paper gives the anticrossing at 0.10–0.16 |ΓM| from Γ but states no distance below which a feature counts as near Γ. -/
theorem arXiv_2612_30205_claim_3 :
    Rd09fa81bb44764df.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.up ∧
    Rd09fa81bb44764df.value.valenceEdgeLayer = HeteroLayer.mbt ∧
    NestedTypeIAlignment Rd09fa81bb44764df.value R0611944c6f8d1468.value ∧
    R35382f4851f8a0ea.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R35382f4851f8a0ea.value.layer = HeteroLayer.mbt ∧
    Rf6559f99847f85e8.value.layer = HeteroLayer.indiumSelenide ∧
    BrokenGapTypeIIIAlignment R35382f4851f8a0ea.value Rf6559f99847f85e8.value
      R172dfaccfafae701.value ∧
    R312fbd57c10b3d6c.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R312fbd57c10b3d6c.value.firstLayer = HeteroLayer.mbt ∧
    R312fbd57c10b3d6c.value.firstBand = BandKind.valence ∧
    R312fbd57c10b3d6c.value.secondLayer = HeteroLayer.indiumSelenide ∧
    R312fbd57c10b3d6c.value.secondBand = BandKind.conduction ∧
    R312fbd57c10b3d6c.value.mixesLayers := by
  unfold NestedTypeIAlignment BrokenGapTypeIIIAlignment AnticrossingFinding.mixesLayers
  decide +kernel

/-- Claim 4: These interfacial hybridized states carry a large spin Berry curvature, so that at moderate hole doping the anomalous spin Hall conductivity of the two polarization states differs by a factor of 11--14

    The claim has three parts:
    - the P↓ anticrossing states have weight on both layers;
    - at −0.10 eV, which lies inside the window, the In2Se3-projected part of
      the P↓ ASHC exceeds the MnBi2Te4-projected part in magnitude. The paper
      assigns the In2Se3-projected part to the hybridized states.
    - in the window −0.115 to −0.095 eV, which lies below E_F and which the
      paper calls moderate hole doping, the ratio of |σ^y_yx| for P↓ to that
      for P↑ is 11–14.

    not stated: large: the paper gives no threshold for a large spin Berry curvature. -/
theorem arXiv_2612_30205_claim_4 :
    R312fbd57c10b3d6c.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R312fbd57c10b3d6c.value.mixesLayers ∧
    R7966fa26e032d822.value.system =
      MbtSystem.onIndiumSelenide InterfaceStacking.hollow FerroelectricPolarization.down ∧
    R7966fa26e032d822.value.component = SpinHallComponent.anomalousYYX ∧
    ratAbs R7966fa26e032d822.value.mbtPart < ratAbs R7966fa26e032d822.value.indiumSelenidePart ∧
    R1bb698a9c829a189.value.window.lo ≤ R7966fa26e032d822.value.energyEV ∧
    R7966fa26e032d822.value.energyEV ≤ R1bb698a9c829a189.value.window.hi ∧
    R1bb698a9c829a189.value.component = SpinHallComponent.anomalousYYX ∧
    R1bb698a9c829a189.value.numerator = FerroelectricPolarization.down ∧
    R1bb698a9c829a189.value.denominator = FerroelectricPolarization.up ∧
    R1bb698a9c829a189.value.window.hi < 0 ∧
    R1bb698a9c829a189.value.ratioLo = (11 : Rat) ∧
    R1bb698a9c829a189.value.ratioHi = (14 : Rat) := by
  unfold AnticrossingFinding.mixesLayers ratAbs
  decide +kernel

end Organum
