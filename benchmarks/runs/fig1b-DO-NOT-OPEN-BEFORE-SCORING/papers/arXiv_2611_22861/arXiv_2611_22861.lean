import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_22861_intake : Intake :=
  { source := "sha256:44a79955693ad65fef647d6e49c990611915bb14aeda420d99508a813fa79ff7", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- A qualitative observation: whether a stated feature was seen in a stated
    measurement of a stated sample. No library word records a present/absent
    finding; this one carries no number, only the feature as worded. -/
structure FeatureObservation where
  /-- the sample the observation is about -/
  sample : String
  /-- how the observation was obtained -/
  measurement : String
  /-- conditions of the measurement, as stated ("" if not stated) -/
  conditions : String
  /-- the feature, as described -/
  feature : String
  /-- whether the feature was reported as observed -/
  observed : Bool
  /-- where the observation comes from -/
  source : String

/-- Direction in which a quantity changes as a parameter is varied.
    No library word exists for this. -/
inductive Trend where
  /-- the quantity increases with the parameter -/
  | increases
  /-- the quantity decreases with the parameter -/
  | decreases
  deriving DecidableEq, Repr

/-- A reported monotonic trend of a quantity against a varied parameter, with
    what was held fixed. Differs from `FeatureObservation` in naming the
    parameter and the direction of change. -/
structure TrendObservation where
  /-- the quantity whose trend is reported -/
  quantity : String
  /-- the samples the trend is about -/
  sample : String
  /-- the parameter that was varied -/
  variedParameter : String
  /-- what was held fixed -/
  heldFixed : String
  /-- the reported direction of change -/
  trend : Trend
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  source : String

/-- A reported scalar value with its unit, whether it is stated as approximate,
    and how and under what conditions it was obtained. No library word exists. -/
structure StatedQuantity where
  /-- the quantity -/
  quantity : String
  /-- what it is the quantity of -/
  subject : String
  /-- the value as stated -/
  value : Rat
  /-- the unit -/
  unit : String
  /-- whether stated as approximate ("around", "approximately", "≈") -/
  approximate : Bool
  /-- how it was obtained -/
  method : String
  /-- the conditions it holds for -/
  conditions : String
  /-- where it comes from -/
  source : String

/-- The two constituent layer types of an (LaVO3)_m/(PrVO3)_n superlattice. -/
inductive LaPrVanadateLayer where
  /-- a LaVO3 layer -/
  | lvo
  /-- a PrVO3 layer -/
  | pvo
  deriving DecidableEq, Repr

/-- A reported ordering of a quantity between the LVO and PVO layers: in which
    layer it is larger. Differs from `StatedQuantity` in recording only the
    ordering, with no value. -/
structure LayerComparison where
  /-- the quantity compared -/
  quantity : String
  /-- the samples -/
  sample : String
  /-- how the comparison was obtained -/
  method : String
  /-- the layer in which the quantity is larger -/
  largerIn : LaPrVanadateLayer
  /-- where it comes from -/
  source : String

/-- A reported amplitude of rare-earth cation displacement in one layer type of
    a superlattice. Differs from `StatedQuantity` in naming the cation, the
    layer and the displacement mode. -/
structure CationDisplacement where
  /-- the cation -/
  cation : String
  /-- the layer the cation sits in -/
  layer : LaPrVanadateLayer
  /-- the samples the value is reported for -/
  samples : String
  /-- the displacement mode the value characterises -/
  displacementMode : String
  /-- the amplitude as stated -/
  amplitude : Rat
  /-- unit of the amplitude -/
  unit : String
  /-- whether stated as approximate -/
  approximate : Bool
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  source : String

/-- The sense of an octahedral tilt about one pseudocubic axis in Glazer
    notation. -/
inductive TiltSign where
  /-- no tilt about this axis (superscript 0) -/
  | untilted
  /-- in-phase tilt (superscript +) -/
  | inPhase
  /-- anti-phase tilt (superscript -) -/
  | antiPhase
  deriving DecidableEq, Repr

/-- whether a tilt sign is a nonzero tilt. -/
def TiltSign.isTilted : TiltSign → Bool
  | .untilted => false
  | .inPhase => true
  | .antiPhase => true

/-- An octahedral tilt system in Glazer notation: the symbol as written and the
    tilt sense about each axis (the letters' equalities stay in the symbol). -/
structure GlazerTilt where
  /-- the Glazer symbol -/
  glazerSymbol : String
  /-- tilt about the first axis -/
  aboutX : TiltSign
  /-- tilt about the second axis -/
  aboutY : TiltSign
  /-- tilt about the third axis -/
  aboutZ : TiltSign

/-- whether a Glazer tilt system has a tilt about any axis. -/
def GlazerTilt.hasRotation (t : GlazerTilt) : Bool :=
  t.aboutX.isTilted || t.aboutY.isTilted || t.aboutZ.isTilted

/-- The tilt system(s) stated for a material in a given context; several
    entries when the text gives alternatives. -/
structure TiltReadings where
  /-- the material -/
  material : String
  /-- the context (growth direction, etc.) -/
  context : String
  /-- the stated tilt systems (alternatives) -/
  readings : List GlazerTilt
  /-- where it comes from -/
  source : String

/-- A reported profile of a quantity moving away from an interface: its state
    near the interface, its change away from it, and the range in unit cells
    over which it changes. Unknowns are `none`. -/
structure InterfaceProfile where
  /-- the quantity profiled -/
  quantity : String
  /-- the samples -/
  sample : String
  /-- the interface the profile starts from -/
  interface : String
  /-- the layer the profile runs into -/
  layer : String
  /-- the state near the interface, as worded -/
  stateNearInterface : String
  /-- whether stated as suppressed near the interface -/
  suppressedNearInterface : Option Bool
  /-- stated change moving away from the interface -/
  changeAwayFromInterface : Option Trend
  /-- lower end of the stated range, in pseudocubic unit cells -/
  rangeMinUnitCells : Option Nat
  /-- upper end of the stated range, in pseudocubic unit cells -/
  rangeMaxUnitCells : Option Nat
  /-- how it was obtained -/
  method : String
  /-- where it comes from -/
  source : String

/-- RSM: superlattice and substrate Bragg peaks at the same in-plane wavevector. -/
def R8bc34c68ad0db418 : Record FeatureObservation :=
  { value :=
      { sample := "[m/5]_p LVO/PVO superlattices on STO, with 5 PVO unit cells per motif"
        measurement := "reciprocal space maps around the asymmetrical Bragg peaks of the superlattices and the substrate"
        conditions := ""
        feature := "superlattice and substrate Bragg peaks vertically aligned at the same in-plane wavevector q_parallel"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- XRD: Laue fringes on the main superlattice Bragg peak. -/
def Re5ec0081d59f4573 : Record FeatureObservation :=
  { value :=
      { sample := "[m/n]_p LVO/PVO superlattices"
        measurement := "symmetric 2theta-omega X-ray diffraction around the (002) Bragg peak"
        conditions := ""
        feature := "Laue fringes on the main superlattice Bragg peak"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Rocking-curve FWHM of the main Bragg peak of the superlattices. -/
def R37bde682b30ac07f : Record StatedQuantity :=
  { value :=
      { quantity := "full-width at half-maximum of the main Bragg peak rocking curve"
        subject := "the superlattices"
        value := (0.05 : Rat)
        unit := "degree"
        approximate := true
        method := "X-ray diffraction rocking curves (curves not shown)"
        conditions := ""
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Rocking-curve FWHM of the substrate Bragg peak. -/
def R930339f96413b75a : Record StatedQuantity :=
  { value :=
      { quantity := "full-width at half-maximum of the main Bragg peak rocking curve"
        subject := "the STO substrate"
        value := (0.02 : Rat)
        unit := "degree"
        approximate := true
        method := "X-ray diffraction rocking curves (curves not shown)"
        conditions := ""
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- La displacement amplitude in the [5/5]_22 and [9/5]_16 superlattices. -/
def R23c335f605880b42 : Record CationDisplacement :=
  { value :=
      { cation := "La"
        layer := .lvo
        samples := "[5/5]_22 and [9/5]_16 superlattices"
        displacementMode := "X5- antipolar displacement mode, vertical (growth-direction) displacement"
        amplitude := (35 : Rat)
        unit := "pm"
        approximate := true
        method := "quantified along the growth direction from STEM-HAADF displacement maps"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Pr displacement amplitude in the [5/5]_22 and [9/5]_16 superlattices. -/
def R277e31a3bc4f5449 : Record CationDisplacement :=
  { value :=
      { cation := "Pr"
        layer := .pvo
        samples := "[5/5]_22 and [9/5]_16 superlattices"
        displacementMode := "X5- antipolar displacement mode, vertical (growth-direction) displacement"
        amplitude := (48 : Rat)
        unit := "pm"
        approximate := true
        method := "quantified along the growth direction from STEM-HAADF displacement maps"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- La displacement amplitude in the [5/9]_16 superlattice. -/
def R5b87308dc25a42fa : Record CationDisplacement :=
  { value :=
      { cation := "La"
        layer := .lvo
        samples := "[5/9]_16 superlattice"
        displacementMode := "X5- antipolar displacement mode, vertical (growth-direction) displacement"
        amplitude := (15 : Rat)
        unit := "pm"
        approximate := true
        method := "quantified along the growth direction from STEM-HAADF displacement maps"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Pr displacement amplitude in the [5/9]_16 superlattice. -/
def Rd19f0c7ec678988e : Record CationDisplacement :=
  { value :=
      { cation := "Pr"
        layer := .pvo
        samples := "[5/9]_16 superlattice"
        displacementMode := "X5- antipolar displacement mode, vertical (growth-direction) displacement"
        amplitude := (27 : Rat)
        unit := "pm"
        approximate := true
        method := "quantified along the growth direction from STEM-HAADF displacement maps"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Modulation of R displacements following the LVO/PVO layer alternation. -/
def R4510a132debb3e21 : Record FeatureObservation :=
  { value :=
      { sample := "the superlattices imaged by high-resolution STEM-HAADF"
        measurement := "rare-earth displacement profiles quantified along the growth direction"
        conditions := ""
        feature := "modulation of the rare-earth displacements, with amplitudes corresponding to the alternation of the LVO and PVO layers"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- A single V spin-ordering magnetic transition at T_SO in every superlattice. -/
def R8d0a014bfeb491b7 : Record FeatureObservation :=
  { value :=
      { sample := "all [m/n]_p superlattices measured"
        measurement := "SQUID magnetometry: high-temperature onset of magnetization and local minimum of dM/dT"
        conditions := "in-plane applied field of 50 Oe, after cooling from room temperature in a field of 5000 Oe"
        feature := "a single magnetic transition at T_SO associated with V spin ordering (T_SO and T_SO', about 20 K apart, follow the same trend and are both associated with V spin ordering)"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- T_SO increases with m at fixed n = 5. -/
def R8f1d2270f65b74fc : Record TrendObservation :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        sample := "[m/5]_p superlattices"
        variedParameter := "m, number of LVO layers in the motif"
        heldFixed := "n = 5 PVO layers"
        trend := .increases
        method := "SQUID magnetometry"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- T_SO decreases with n at fixed m = 5. -/
def Rd870b4a6355284cc : Record TrendObservation :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        sample := "[5/n]_p superlattices"
        variedParameter := "n, number of PVO layers in the motif"
        heldFixed := "m = 5 LVO layers"
        trend := .decreases
        method := "SQUID magnetometry"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Same T_SO for [5/5]_22 and [3/3]_36, which have the same relative composition. -/
def R5f0b7b39a3b4c37e : Record FeatureObservation :=
  { value :=
      { sample := "[5/5]_22 and [3/3]_36 superlattices"
        measurement := "SQUID magnetometry"
        conditions := ""
        feature := "the same T_SO in both superlattices, which have the same relative concentration of LVO and PVO"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Spin ordering temperature of the PVO thin film (cited). -/
def R8cf3d7cc996c458e : Record StatedQuantity :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        subject := "PVO thin film"
        value := (132 : Rat)
        unit := "K"
        approximate := false
        method := "not stated in this passage"
        conditions := "epitaxial thin film"
        source := "cited: Masset2020" }
    intake := arXiv_2611_22861_intake }

/-- Spin ordering temperature of the LVO thin film (cited). -/
def R71b7c0481a6bbeae : Record StatedQuantity :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        subject := "LVO thin film"
        value := (150 : Rat)
        unit := "K"
        approximate := false
        method := "not stated in this passage"
        conditions := "epitaxial thin film"
        source := "cited: Masset2020" }
    intake := arXiv_2611_22861_intake }

/-- Spin ordering temperature of bulk LaVO3 (cited). -/
def R5c9a714fb4ff4baf : Record StatedQuantity :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        subject := "bulk LaVO3"
        value := (142 : Rat)
        unit := "K"
        approximate := true
        method := "not stated in this passage"
        conditions := "bulk"
        source := "cited: Miyasaka2003" }
    intake := arXiv_2611_22861_intake }

/-- Spin ordering temperature of bulk PrVO3 (cited). -/
def Rcf8cf37cf31f2e5c : Record StatedQuantity :=
  { value :=
      { quantity := "spin ordering temperature T_SO"
        subject := "bulk PrVO3"
        value := (135 : Rat)
        unit := "K"
        approximate := true
        method := "not stated in this passage"
        conditions := "bulk"
        source := "cited: Miyasaka2003" }
    intake := arXiv_2611_22861_intake }

/-- The O 2p - R 5d hybridized peak is at higher energy in LVO than in PVO. -/
def Rc439a2738b7a7b47 : Record LayerComparison :=
  { value :=
      { quantity := "energy position of the O 2p - R 5d hybridized peak at the O-K edge"
        sample := "[9/5]_16 and [5/5]_22 superlattices"
        method := "layer-resolved STEM-EELS, peak fitted to a Gaussian profile"
        largerIn := .lvo
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Oxygen octahedra rotations are larger in PVO than in LVO (stated, from ionic radii). -/
def Rc00aa31b5cad9b77 : Record LayerComparison :=
  { value :=
      { quantity := "oxygen octahedra rotations (deviation of V-O-V bond angles)"
        sample := "LVO and PVO layers"
        method := "stated from the different ionic radii of La and Pr; not measured in this work"
        largerIn := .pvo
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- The R 5d peak shift follows the period alternation of the LVO and PVO layers. -/
def Raeb5f072c7a90d6e : Record FeatureObservation :=
  { value :=
      { sample := "the superlattices measured by layer-resolved STEM-EELS"
        measurement := "R 5d peak energy profile along the growth direction"
        conditions := ""
        feature := "the modulated R 5d spectral shift follows the period alternation of the LVO and PVO layers"
        observed := true
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Tilt system of the STO substrate. -/
def R540391999c09efdf : Record TiltReadings :=
  { value :=
      { material := "STO substrate"
        context := "interface with LVO, growth along the [110]_o direction"
        readings := [⟨"a0a0a0", .untilted, .untilted, .untilted⟩]
        source := "this paper (citing Martirosyan2025)" }
    intake := arXiv_2611_22861_intake }

/-- Tilt system of the LVO layer (two stated alternatives). -/
def R625ecea8c69a8176 : Record TiltReadings :=
  { value :=
      { material := "LVO layer"
        context := "growth along the [110]_o direction"
        readings := [⟨"a-b+c-", .antiPhase, .inPhase, .antiPhase⟩,
                     ⟨"a+b-c-", .inPhase, .antiPhase, .antiPhase⟩]
        source := "this paper (citing Martirosyan2025)" }
    intake := arXiv_2611_22861_intake }

/-- La displacement profile from the substrate interface into the first LVO layer. -/
def R75fac59259f9d53b : Record InterfaceProfile :=
  { value :=
      { quantity := "amplitude of the La displacement"
        sample := "the superlattices imaged by STEM-HAADF"
        interface := "STO/LVO substrate interface"
        layer := "first LVO layer"
        stateNearInterface := "almost suppressed"
        suppressedNearInterface := some true
        changeAwayFromInterface := some .increases
        rangeMinUnitCells := some 6
        rangeMaxUnitCells := some 8
        method := "quantified line profile of STEM-HAADF displacement maps"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- O 2p - La 5d peak energy profile from the substrate interface in [9/5]_16. -/
def R0ae2163ed32d500e : Record InterfaceProfile :=
  { value :=
      { quantity := "energy of the O 2p - La 5d hybridized peak"
        sample := "[9/5]_16 superlattice"
        interface := "STO/LVO substrate interface"
        layer := "first LVO layer"
        stateNearInterface := "higher energy near the substrate"
        suppressedNearInterface := none
        changeAwayFromInterface := some .decreases
        rangeMinUnitCells := some 5
        rangeMaxUnitCells := some 6
        method := "layer-resolved STEM-EELS, Gaussian fit of the peak"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Stated coupling length scale of the R-displacement modulation within LVO close to STO. -/
def Rff555899d73e9aec : Record InterfaceProfile :=
  { value :=
      { quantity := "coupling length scale of the R-displacement modulation"
        sample := "the superlattices"
        interface := "STO/LVO substrate interface"
        layer := "LVO close to STO"
        stateNearInterface := "not stated in this passage"
        suppressedNearInterface := none
        changeAwayFromInterface := none
        rangeMinUnitCells := some 5
        rangeMaxUnitCells := some 6
        method := "STEM-HAADF displacement profiles"
        source := "this paper" }
    intake := arXiv_2611_22861_intake }

/-- Claim 1: X-ray diffraction and reciprocal space mapping confirm both the epitaxial strain state and the high crystalline quality of the superlattices.
    Criteria the paper states: superlattice and substrate peaks vertically
    aligned at the same q_parallel indicate the superlattices are fully strained
    by STO; the presence of Laue fringes on the main peak confirms the high
    crystallinity. -/
theorem arXiv_2611_22861_claim_1 :
    R8bc34c68ad0db418.value.observed = true ∧
    Re5ec0081d59f4573.value.observed = true := by
  decide +kernel

/-- Claim 2: High-resolution scanning transmission electron microscopy further uncovers layer-resolved atomic displacements, where La3+ and Pr3+ exhibit antipolar motions modulated by the superlattice periodicity.
    The displacements are of the X5- antipolar mode; modulation is shown by
    different La and Pr amplitudes in each superlattice and by the reported
    alternation-following modulation. -/
theorem arXiv_2611_22861_claim_2 :
    R4510a132debb3e21.value.observed = true ∧
    R23c335f605880b42.value.layer ≠ R277e31a3bc4f5449.value.layer ∧
    R23c335f605880b42.value.amplitude ≠ R277e31a3bc4f5449.value.amplitude ∧
    R5b87308dc25a42fa.value.amplitude ≠ Rd19f0c7ec678988e.value.amplitude := by
  decide +kernel

/-- Claim 3: The alternate stackings of LaVO3 and PrVO3 yield a unique antiferromagnetic transition temperature, which can be tuned by adjusting their relative proportions.
    "unique": a single V spin-ordering transition at T_SO in all superlattices;
    "tuned": T_SO increases with m at n = 5 and decreases with n at m = 5. -/
theorem arXiv_2611_22861_claim_3 :
    R8d0a014bfeb491b7.value.observed = true ∧
    R8f1d2270f65b74fc.value.trend = Trend.increases ∧
    Rd870b4a6355284cc.value.trend = Trend.decreases := by
  decide +kernel

/-- Claim 4: This behavior exists despite the distinct spin ordering temperatures observed in the constituent materials.
    Two readings of "constituent materials": epitaxial thin films (cited,
    132 vs 150 K) and bulk (cited, about 142 vs 135 K); both are distinct. -/
theorem arXiv_2611_22861_claim_4 :
    R8d0a014bfeb491b7.value.observed = true ∧
    R8cf3d7cc996c458e.value.value ≠ R71b7c0481a6bbeae.value.value ∧
    R5c9a714fb4ff4baf.value.value ≠ Rcf8cf37cf31f2e5c.value.value := by
  decide +kernel

/-- Claim 5: Layer-resolved spectroscopic measurements reveal that the hybridization of La and Pr 5d orbitals with O 2p orbitals is also modulated and directly correlated to the oxygen octahedra rotations.
    Modulated: the R 5d peak shift follows the layer alternation and is higher
    in LVO than in PVO. Correlated: the peak is higher in the layer where the
    rotations (stated, not measured) are smaller.
    not stated: directly: the paper gives no test separating a direct from an indirect correlation, and the rotations are not measured. -/
theorem arXiv_2611_22861_claim_5 :
    Raeb5f072c7a90d6e.value.observed = true ∧
    Rc439a2738b7a7b47.value.largerIn = LaPrVanadateLayer.lvo ∧
    Rc00aa31b5cad9b77.value.largerIn = LaPrVanadateLayer.pvo ∧
    Rc439a2738b7a7b47.value.largerIn ≠ Rc00aa31b5cad9b77.value.largerIn := by
  decide +kernel

/-- Claim 6: Notably, the interfacial oxygen octahedra connectivity between cubic SrTiO3 substrate and orthorhombic vanadate layers significantly influences the structural distortions.
    STO has no tilts while every stated LVO tilt system has tilts; near the
    STO interface the La displacement is suppressed and increases away from
    it, and the O 2p - La 5d peak decreases in energy away from it.
    not stated: significantly: the paper gives no measure or threshold for the size of the influence. -/
theorem arXiv_2611_22861_claim_6 :
    R540391999c09efdf.value.readings.all (fun t => !t.hasRotation) = true ∧
    R625ecea8c69a8176.value.readings.all GlazerTilt.hasRotation = true ∧
    R75fac59259f9d53b.value.suppressedNearInterface = some true ∧
    R75fac59259f9d53b.value.changeAwayFromInterface = some Trend.increases ∧
    R0ae2163ed32d500e.value.changeAwayFromInterface = some Trend.decreases := by
  decide +kernel

/-- Claim 7: These distortions, almost quenched near the interface, relax over few unit cells, demonstrating how strain and interfacial effects propagate through the superlattice.
    The La displacement is almost suppressed near the STO interface and
    increases away from it; the stated ranges are 6-8 unit cells (profile
    description) and 5-6 unit cells (stated coupling length scale).
    not stated: few: the paper gives no threshold for "few" unit cells.
    not stated: demonstrating how strain and interfacial effects propagate: the paper gives no test separating strain from interfacial effects. -/
theorem arXiv_2611_22861_claim_7 :
    R75fac59259f9d53b.value.suppressedNearInterface = some true ∧
    R75fac59259f9d53b.value.changeAwayFromInterface = some Trend.increases ∧
    R75fac59259f9d53b.value.rangeMinUnitCells = some 6 ∧
    R75fac59259f9d53b.value.rangeMaxUnitCells = some 8 ∧
    Rff555899d73e9aec.value.rangeMinUnitCells = some 5 ∧
    Rff555899d73e9aec.value.rangeMaxUnitCells = some 6 := by
  decide +kernel

end Organum
