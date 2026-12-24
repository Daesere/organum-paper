import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_21836_intake : Intake :=
  { source := "sha256:7ee4a8ab55eacfcbb363d33838af3c83484e93045fc4a184d56fac7bd5a4f88b", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+86bd79120805", submitter := "organum-reader" }

/-- The direction along which the external magnetic field is swept in a hysteresis
    measurement or simulation of a magnetic bilayer. -/
inductive SweptFieldDirection where
  /-- field perpendicular to the film plane -/
  | outOfPlane
  /-- field in the film plane, along the in-plane easy axis -/
  | inPlaneEasyAxis
  /-- field in the film plane, along the in-plane hard axis -/
  | inPlaneHardAxis
  deriving DecidableEq

/-- Parameters of an effective atomistic spin model of two coupled atomic layers
    (a bottom and a top layer) used to simulate hysteresis loops. -/
structure TwoLayerSpinModelParameters where
  /-- what each layer is modelled as -/
  layers : String
  /-- nearest-neighbour intralayer exchange in both layers, in meV -/
  intralayerExchange_meV : Rat
  /-- on-site in-plane easy-axis anisotropy of the top layer along x, in micro-eV -/
  topAnisotropyX_ueV : Rat
  /-- on-site anisotropy of the top layer along z (negative: hard axis), in micro-eV -/
  topAnisotropyZ_ueV : Rat
  /-- on-site out-of-plane easy-axis anisotropy of the bottom layer, in micro-eV -/
  bottomAnisotropyZ_ueV : Rat
  /-- which atom pairs carry the interlayer exchange and interlayer DMI -/
  interlayerPairs : String

/-- Parameters of the atomistic two-layer spin model set in this paper for the
    hysteresis simulations of the Co/Ir/Co/Pt system. -/
def R760d290a582fa11b : Record TwoLayerSpinModelParameters :=
  { value :=
      { layers := "two triangular atomic layers, top and bottom Co"
        intralayerExchange_meV := 20
        topAnisotropyX_ueV := 0.5
        topAnisotropyZ_ueV := -10
        bottomAnisotropyZ_ueV := 3
        interlayerPairs := "pairs of atoms directly above each other; interlayer exchange and interlayer DMI values varied between simulations" }
    intake := arXiv_2612_21836_intake }

/-- What atomistic out-of-plane hysteresis simulations show about the role of the
    interlayer DMI in the chiral exchange bias, with the model regime they hold for. -/
structure SimulatedChiralBiasRoleOfIlDmi where
  /-- model parameters of the simulations -/
  regime : TwoLayerSpinModelParameters
  /-- how the field was swept -/
  fieldSweep : String
  /-- the simulations show the interlayer DMI is necessary for the chiral exchange bias -/
  ilDmiNecessaryForChiralExchangeBias : Bool
  /-- the simulations show the interlayer DMI determines the sign of the exchange bias -/
  ilDmiDeterminesExchangeBiasSign : Bool

/-- The finding of this paper's atomistic simulations on the role of the interlayer DMI
    in the out-of-plane chiral exchange bias. -/
def Re4e8927e690c4060 : Record SimulatedChiralBiasRoleOfIlDmi :=
  { value :=
      { regime :=
          { layers := "two triangular atomic layers, top and bottom Co"
            intralayerExchange_meV := 20
            topAnisotropyX_ueV := 0.5
            topAnisotropyZ_ueV := -10
            bottomAnisotropyZ_ueV := 3
            interlayerPairs := "pairs of atoms directly above each other; interlayer exchange and interlayer DMI values varied between simulations" }
        fieldSweep := "out-of-plane field swept from one saturation direction to the opposite and back"
        ilDmiNecessaryForChiralExchangeBias := true
        ilDmiDeterminesExchangeBiasSign := true }
    intake := arXiv_2612_21836_intake }

/-- A pair of out-of-plane (polar Kerr) hysteresis loops of a perpendicular layer, one
    recorded after saturating an adjacent in-plane layer along each of its two opposite
    easy-axis directions, with whether the loops are shifted along the field axis and
    whether the two shifts have opposite sign. Which loop shifts which way is not part
    of the value. -/
structure PerpendicularLoopPairByTopLayerState where
  /-- the sample -/
  sample : String
  /-- Ir spacer thickness at the measured spot, nm -/
  irThickness_nm : Rat
  /-- bottom Co thickness at the measured spot, nm -/
  bottomCoThickness_nm : Rat
  /-- how the top layer was prepared before each loop -/
  topLayerPreparation : String
  /-- the instrument and signal -/
  probe : String
  /-- whether the instrument gives spatially resolved loops -/
  spatiallyResolved : Bool
  /-- direction of the swept field -/
  sweptField : SweptFieldDirection
  /-- both loops are shifted along the field axis -/
  bothLoopsShifted : Bool
  /-- the shifts have opposite sign for opposite top-layer magnetizations -/
  shiftsOfOppositeSign : Bool

/-- The paper's criterion for chiral exchange bias of a perpendicular layer: under an
    out-of-plane field sweep both loops are shifted and the shifts have opposite sign
    for the two opposite in-plane states of the adjacent layer (a unidirectional shift
    set by that state). -/
def PerpendicularLoopPairByTopLayerState.showsChiralExchangeBias
    (p : PerpendicularLoopPairByTopLayerState) : Bool :=
  decide (p.sweptField = .outOfPlane) && p.bothLoopsShifted && p.shiftsOfOppositeSign

/-- Polar Kerr loops of the bottom Co layer at one spot of the Co/Ir/Co/Pt sample after
    saturating the top Co layer along its two opposite easy-axis directions. -/
def R4c127f3a74b41366 : Record PerpendicularLoopPairByTopLayerState :=
  { value :=
      { sample := "epitaxial Co/Ir/Co/Pt heterostructure grown by molecular-beam epitaxy"
        irThickness_nm := 0.6
        bottomCoThickness_nm := 1.7
        topLayerPreparation := "top Co layer saturated along each of its two opposite directions parallel to the in-plane easy axis"
        probe := "polar Kerr loops from a wide-field Kerr microscope, sensitive to the bottom Co layer"
        spatiallyResolved := true
        sweptField := .outOfPlane
        bothLoopsShifted := true
        shiftsOfOppositeSign := true }
    intake := arXiv_2612_21836_intake }

/-- A layer thickness as a paper states it: approximately a value, at most a value,
    or at least a value (nm). -/
inductive StatedThickness_nm where
  /-- approximately this thickness -/
  | approximately (t : Rat)
  /-- this thickness or less -/
  | atMost (t : Rat)
  /-- this thickness or more -/
  | atLeast (t : Rat)

/-- The number a stated thickness is given relative to. -/
def StatedThickness_nm.nominal : StatedThickness_nm → Rat
  | .approximately t => t
  | .atMost t => t
  | .atLeast t => t

/-- A reported exchange-bias field: a value in mT, or reported only as negligible. -/
inductive ExchangeBiasReading where
  /-- a signed value in mT -/
  | field_mT (v : Rat)
  /-- reported as negligible, no value -/
  | negligible

/-- Whether a reported point is stated as an extremum of the thickness dependence. -/
inductive ReadingExtremum where
  /-- stated as a maximum -/
  | maximum
  /-- stated as a minimum -/
  | minimum
  /-- not stated as an extremum -/
  | notAnExtremum

/-- One point of a measured exchange-bias field versus spacer thickness. -/
structure ExchangeBiasVsSpacerPoint where
  /-- the sample -/
  sample : String
  /-- bottom Co thickness, nm -/
  bottomCoThickness_nm : Rat
  /-- how the top layer was prepared -/
  topLayerPreparation : String
  /-- what quantity is reported and how -/
  quantity : String
  /-- the Ir spacer thickness as stated -/
  irThickness : StatedThickness_nm
  /-- the reported exchange-bias field -/
  reading : ExchangeBiasReading
  /-- whether the point is stated as an extremum -/
  extremum : ReadingExtremum

/-- whether a reading is a strictly positive field. -/
def ExchangeBiasReading.isPositive : ExchangeBiasReading → Bool
  | .field_mT v => decide (0 < v)
  | .negligible => false

/-- whether a reading is a strictly negative field. -/
def ExchangeBiasReading.isNegative : ExchangeBiasReading → Bool
  | .field_mT v => decide (v < 0)
  | .negligible => false

/-- whether a reading is reported as negligible. -/
def ExchangeBiasReading.isNegligible : ExchangeBiasReading → Bool
  | .field_mT _ => false
  | .negligible => true

/-- absolute value of a rational. -/
private def ratMagnitude (v : Rat) : Rat := if v < 0 then -v else v

/-- whether the first reading is a field of strictly smaller magnitude than the second. -/
def ExchangeBiasReading.smallerMagnitudeThan : ExchangeBiasReading → ExchangeBiasReading → Bool
  | .field_mT u, .field_mT v => decide (ratMagnitude u < ratMagnitude v)
  | _, _ => false

/-- whether two readings are fields of opposite sign. -/
def ExchangeBiasReading.oppositeSigns (x y : ExchangeBiasReading) : Bool :=
  (x.isPositive && y.isNegative) || (x.isNegative && y.isPositive)

/-- The paper's stated inference: a sign change of the measured exchange bias between two
    points indicates a reversal of the interlayer DMI vector, given that simulations show
    the interlayer DMI determines the sign of the exchange bias. -/
def indicatesIlDmiReversal (rule : SimulatedChiralBiasRoleOfIlDmi)
    (a b : ExchangeBiasVsSpacerPoint) : Bool :=
  rule.ilDmiDeterminesExchangeBiasSign && a.reading.oppositeSigns b.reading

/-- Measured exchange-bias field at the positive maximum of its Ir thickness dependence. -/
def R33d4f73f255da470 : Record ExchangeBiasVsSpacerPoint :=
  { value :=
      { sample := "epitaxial Co/Ir/Co/Pt heterostructure, stepped Ir spacer"
        bottomCoThickness_nm := 1.4
        topLayerPreparation := "top Co layer saturated into a single-domain state by an in-plane field along the easy axis before the polar Kerr loops"
        quantity := "exchange-bias field: shift of the polar Kerr loop centre from zero field, from the two reversal fields of the bottom Co layer"
        irThickness := .approximately 0.3
        reading := .field_mT 20
        extremum := .maximum }
    intake := arXiv_2612_21836_intake }

/-- Measured exchange-bias field at the negative minimum of its Ir thickness dependence. -/
def R8c6001c6ae87ba7d : Record ExchangeBiasVsSpacerPoint :=
  { value :=
      { sample := "epitaxial Co/Ir/Co/Pt heterostructure, stepped Ir spacer"
        bottomCoThickness_nm := 1.4
        topLayerPreparation := "top Co layer saturated into a single-domain state by an in-plane field along the easy axis before the polar Kerr loops"
        quantity := "exchange-bias field: shift of the polar Kerr loop centre from zero field, from the two reversal fields of the bottom Co layer"
        irThickness := .approximately 0.6
        reading := .field_mT (-5)
        extremum := .minimum }
    intake := arXiv_2612_21836_intake }

/-- Measured exchange-bias field at large Ir thickness, reported as negligible. -/
def Rfe0eb59109d7bf13 : Record ExchangeBiasVsSpacerPoint :=
  { value :=
      { sample := "epitaxial Co/Ir/Co/Pt heterostructure, stepped Ir spacer"
        bottomCoThickness_nm := 1.4
        topLayerPreparation := "top Co layer saturated into a single-domain state by an in-plane field along the easy axis before the polar Kerr loops"
        quantity := "exchange-bias field: shift of the polar Kerr loop centre from zero field, from the two reversal fields of the bottom Co layer"
        irThickness := .atLeast 2.3
        reading := .negligible
        extremum := .notAnExtremum }
    intake := arXiv_2612_21836_intake }

/-- Qualitative trends of interlayer couplings versus spacer thickness reported from
    first-principles calculations, with the model structure used. -/
structure FirstPrinciplesInterlayerTrend where
  /-- the computed structure -/
  structureModel : String
  /-- how the symmetry was broken to obtain a finite interlayer DMI -/
  symmetryBreaking : String
  /-- the interlayer exchange shows an oscillatory decay with spacer thickness -/
  iecShowsOscillatoryDecay : Bool
  /-- the interlayer DMI shows an oscillatory decay with spacer thickness -/
  ilDmiShowsOscillatoryDecay : Bool
  /-- the interlayer DMI changes sign with spacer thickness -/
  ilDmiChangesSign : Bool

/-- First-principles trends of the interlayer exchange and interlayer DMI with Ir
    thickness reported in this paper. -/
def R608dc006bb41ad3a : Record FirstPrinciplesInterlayerTrend :=
  { value :=
      { structureModel := "a single Co atomic layer on varying numbers of Ir atomic layers on bulk hcp Co"
        symmetryBreaking := "atoms of the lowest Ir atomic layer shifted from hcp stacking to the bridge position"
        iecShowsOscillatoryDecay := true
        ilDmiShowsOscillatoryDecay := true
        ilDmiChangesSign := true }
    intake := arXiv_2612_21836_intake }

/-- How a simulated quantity compares with a reference value. -/
inductive ComparedWithReference where
  /-- larger than the reference -/
  | above
  /-- smaller than the reference -/
  | below
  /-- equal to the reference -/
  | equal
  deriving DecidableEq

/-- How the sign of the interlayer exchange affects the simulated exchange-bias field,
    compared with the interlayer DMI effective field of the macrospin model. -/
structure SimulatedIecEffectOnExchangeBias where
  /-- model parameters of the simulations -/
  regime : TwoLayerSpinModelParameters
  /-- the reference the exchange bias is compared with -/
  reference : String
  /-- exchange bias for antiferromagnetic interlayer exchange, relative to the reference -/
  antiferromagneticIec : ComparedWithReference
  /-- exchange bias for ferromagnetic interlayer exchange, relative to the reference -/
  ferromagneticIec : ComparedWithReference

/-- This paper's simulated effect of the interlayer exchange on the exchange bias. -/
def Rb071daa84a88d52b : Record SimulatedIecEffectOnExchangeBias :=
  { value :=
      { regime :=
          { layers := "two triangular atomic layers, top and bottom Co"
            intralayerExchange_meV := 20
            topAnisotropyX_ueV := 0.5
            topAnisotropyZ_ueV := -10
            bottomAnisotropyZ_ueV := 3
            interlayerPairs := "pairs of atoms directly above each other; interlayer exchange and interlayer DMI values varied between simulations" }
        reference := "interlayer DMI effective field of the macrospin model for two perpendicular layers"
        antiferromagneticIec := .above
        ferromagneticIec := .below }
    intake := arXiv_2612_21836_intake }

/-- Where a hysteresis loop comes from. -/
inductive LoopProvenance where
  /-- measured by Kerr microscopy -/
  | measuredMoke
  /-- computed by atomistic spin dynamics -/
  | simulatedAtomistic

/-- Shape of the in-plane magnetization component transverse to the field during an
    in-plane reversal. -/
inductive TransverseResponsePattern where
  /-- symmetric peaks of opposite sign (butterfly or peak-and-valley): no preferred rotation -/
  | oppositeSignPeaks
  /-- peaks of one sign on both branches (possibly one dominant) -/
  | peaksOfOneSign
  /-- a single pronounced peak -/
  | singlePeak
  /-- an open loop -/
  | openLoop
  /-- no transverse component -/
  | absent
  deriving DecidableEq

/-- The paper's reading of a transverse pattern: peaks of one sign or a single peak, in
    place of symmetric opposite-sign peaks, show a preferred rotation sense. -/
def TransverseResponsePattern.showsPreferredRotation : TransverseResponsePattern → Bool
  | .peaksOfOneSign => true
  | .singlePeak => true
  | _ => false

/-- Interlayer coupling parameters of a two-layer spin model, in micro-eV. -/
structure IlCouplingParameters where
  /-- interlayer exchange (negative: antiferromagnetic) -/
  iec_ueV : Rat
  /-- x component of the interlayer DMI vector -/
  dx_ueV : Rat
  /-- y component of the interlayer DMI vector -/
  dy_ueV : Rat

/-- A hysteresis loop of an in-plane layer under an in-plane field: whether the loop of the
    component along the field is shifted from zero field, and the pattern of the transverse
    component, with conditions. -/
structure InPlaneLoopObservation where
  /-- measured or simulated -/
  provenance : LoopProvenance
  /-- Ir spacer thickness, nm, when measured -/
  irThickness_nm : Option Rat
  /-- out-of-plane field used to saturate the bottom layer first, mT, when measured -/
  bottomSaturationField_mT : Option Rat
  /-- model parameters, when simulated -/
  regime : Option TwoLayerSpinModelParameters
  /-- interlayer parameters, when simulated -/
  interlayer : Option IlCouplingParameters
  /-- direction of the swept field -/
  sweptField : SweptFieldDirection
  /-- the loop of the component along the field is shifted from zero field -/
  parallelLoopShifted : Bool
  /-- pattern of the transverse component -/
  transverse : TransverseResponsePattern

/-- Measured top Co layer loops with the field along the easy axis, after saturating the
    bottom Co layer perpendicular. -/
def R50ceb0ccbcb13c39 : Record InPlaneLoopObservation :=
  { value :=
      { provenance := .measuredMoke
        irThickness_nm := some 1.5
        bottomSaturationField_mT := some 300
        regime := none
        interlayer := none
        sweptField := .inPlaneEasyAxis
        parallelLoopShifted := true
        transverse := .peaksOfOneSign }
    intake := arXiv_2612_21836_intake }

/-- Measured top Co layer loops with the field along the hard axis, after saturating the
    bottom Co layer perpendicular. -/
def Rde15f105577289e1 : Record InPlaneLoopObservation :=
  { value :=
      { provenance := .measuredMoke
        irThickness_nm := some 1.5
        bottomSaturationField_mT := some 300
        regime := none
        interlayer := none
        sweptField := .inPlaneHardAxis
        parallelLoopShifted := true
        transverse := .singlePeak }
    intake := arXiv_2612_21836_intake }

/-- Simulated top-layer loops with the field along the easy axis. -/
def Rf5cdc91ee3f31f37 : Record InPlaneLoopObservation :=
  { value :=
      { provenance := .simulatedAtomistic
        irThickness_nm := none
        bottomSaturationField_mT := none
        regime := some
          { layers := "two triangular atomic layers, top and bottom Co"
            intralayerExchange_meV := 20
            topAnisotropyX_ueV := 0.5
            topAnisotropyZ_ueV := -10
            bottomAnisotropyZ_ueV := 3
            interlayerPairs := "pairs of atoms directly above each other" }
        interlayer := some { iec_ueV := -(0.3 : Rat), dx_ueV := 0.3, dy_ueV := 0.3 }
        sweptField := .inPlaneEasyAxis
        parallelLoopShifted := true
        transverse := .peaksOfOneSign }
    intake := arXiv_2612_21836_intake }

/-- Simulated top-layer loops with the field along the hard axis, stated to reproduce the
    measured hard-axis response. -/
def Rcbdc1d4bd9fa46f0 : Record InPlaneLoopObservation :=
  { value :=
      { provenance := .simulatedAtomistic
        irThickness_nm := none
        bottomSaturationField_mT := none
        regime := some
          { layers := "two triangular atomic layers, top and bottom Co"
            intralayerExchange_meV := 20
            topAnisotropyX_ueV := 0.5
            topAnisotropyZ_ueV := -10
            bottomAnisotropyZ_ueV := 3
            interlayerPairs := "pairs of atoms directly above each other" }
        interlayer := some { iec_ueV := -(0.3 : Rat), dx_ueV := 0.3, dy_ueV := 0.3 }
        sweptField := .inPlaneHardAxis
        parallelLoopShifted := true
        transverse := .singlePeak }
    intake := arXiv_2612_21836_intake }

/-- Comparison of top-layer in-plane loops after saturating the bottom perpendicular
    layer up and then down. -/
structure BottomLayerReversalComparison where
  /-- Ir spacer thickness, nm -/
  irThickness_nm : Rat
  /-- what was measured -/
  probe : String
  /-- reversing the bottom layer reverses the sign of the easy-axis loop shift -/
  easyAxisLoopShiftSignReverses : Bool
  /-- reversing the bottom layer moves the dominant transverse feature to the opposite field branch -/
  dominantTransverseFeatureMovesToOppositeBranch : Bool

/-- Effect of reversing the bottom Co layer on the top Co layer loops (Supplemental Materials). -/
def R6606833d4d1a7d9f : Record BottomLayerReversalComparison :=
  { value :=
      { irThickness_nm := 1.5
        probe := "longitudinal and transverse Kerr loops of the top Co layer after saturating the bottom Co layer up and then down"
        easyAxisLoopShiftSignReverses := true
        dominantTransverseFeatureMovesToOppositeBranch := true }
    intake := arXiv_2612_21836_intake }

/-- A simulated in-plane field sweep in which the bottom-layer perpendicular anisotropy is
    reduced so that its magnetization can flip, with what is seen. -/
structure BottomLayerFlipSimulation where
  /-- model parameters, with the reduced bottom anisotropy -/
  regime : TwoLayerSpinModelParameters
  /-- the bottom anisotropy before reduction, micro-eV -/
  bottomAnisotropyReducedFrom_ueV : Rat
  /-- the field sweep -/
  sweptField : String
  /-- the interlayer DMI is nonzero in the simulation -/
  ilDmiNonzero : Bool
  /-- the bottom-layer magnetization flips during the loop -/
  bottomLayerFlipsDuringLoop : Bool
  /-- the loop of the component along the field is shifted from zero field -/
  parallelLoopShifted : Bool
  /-- the transverse loop is open -/
  transverseLoopOpen : Bool

/-- This paper's simulation with reduced bottom-layer anisotropy. -/
def R7d6950a00012c30e : Record BottomLayerFlipSimulation :=
  { value :=
      { regime :=
          { layers := "two triangular atomic layers, top and bottom Co"
            intralayerExchange_meV := 20
            topAnisotropyX_ueV := 0.5
            topAnisotropyZ_ueV := -10
            bottomAnisotropyZ_ueV := 1
            interlayerPairs := "pairs of atoms directly above each other" }
        bottomAnisotropyReducedFrom_ueV := 3
        sweptField := "in-plane field sweep of the top-layer loops"
        ilDmiNonzero := true
        bottomLayerFlipsDuringLoop := true
        parallelLoopShifted := false
        transverseLoopOpen := true }
    intake := arXiv_2612_21836_intake }

/-- Claim 1: Spatially resolved magneto-optical Kerr effect measurements reveal a chiral exchange bias for out-of-plane fields - that provides direct evidence of the IL-DMI.
Proved: the spatially resolved polar Kerr loops under an out-of-plane field are both shifted, with opposite shifts for the two opposite top-layer states, which is the paper's criterion for chiral exchange bias.
not stated: direct evidence: the paper calls the shift the hallmark of chiral exchange bias explainable by the IL-DMI, but gives no test of what makes evidence direct. -/
theorem arXiv_2612_21836_claim_1 :
    R4c127f3a74b41366.value.spatiallyResolved = true ∧
    R4c127f3a74b41366.value.sweptField = .outOfPlane ∧
    R4c127f3a74b41366.value.showsChiralExchangeBias = true := by
  decide +kernel

/-- Claim 2: The measured chiral exchange bias exhibits a damped oscillatory dependence on Ir thickness and reverses sign, revealing a reversal of the direction of the IL-DMI coupling vector.
Proved: the measured exchange bias is positive at the thinner recorded Ir thickness and negative at the thicker one; its magnitude at the negative minimum is smaller than at the positive maximum and it is negligible from a still larger thickness (damping); by the paper's stated inference (simulations show the IL-DMI determines the sign of the exchange bias) the sign change indicates a reversal of the IL-DMI vector.
not stated: oscillatory: only one sign change is given in numbers; the further oscillations are shown only in Fig. 5(a), with no values and no criterion for oscillation. -/
theorem arXiv_2612_21836_claim_2 :
    R33d4f73f255da470.value.reading.oppositeSigns R8c6001c6ae87ba7d.value.reading = true ∧
    R33d4f73f255da470.value.irThickness.nominal < R8c6001c6ae87ba7d.value.irThickness.nominal ∧
    R8c6001c6ae87ba7d.value.reading.smallerMagnitudeThan R33d4f73f255da470.value.reading = true ∧
    Rfe0eb59109d7bf13.value.reading.isNegligible = true ∧
    R8c6001c6ae87ba7d.value.irThickness.nominal < Rfe0eb59109d7bf13.value.irThickness.nominal ∧
    indicatesIlDmiReversal Re4e8927e690c4060.value R33d4f73f255da470.value R8c6001c6ae87ba7d.value = true := by
  decide +kernel

/-- Claim 3: First-principles calculations qualitatively reproduce the oscillatory decay and sign change of the IL-DMI.
Proved: the first-principles IL-DMI shows an oscillatory decay and a sign change with Ir thickness, and the measured exchange bias also changes sign.
not stated: qualitatively: the paper gives no criterion for qualitative reproduction, and the first-principles values appear only in Fig. 6. -/
theorem arXiv_2612_21836_claim_3 :
    R608dc006bb41ad3a.value.ilDmiShowsOscillatoryDecay = true ∧
    R608dc006bb41ad3a.value.ilDmiChangesSign = true ∧
    R33d4f73f255da470.value.reading.oppositeSigns R8c6001c6ae87ba7d.value.reading = true := by
  decide +kernel

/-- Claim 4: Atomistic simulations establish that the exchange-bias field is not determined by the IL-DMI alone: antiferromagnetic interlayer exchange enhances the bias, whereas ferromagnetic exchange reduces it relative to the IL-DMI effective field in the parameter regime studied.
Proved over the simulation record (whose regime is the recorded model parameters): the simulated exchange bias lies above the IL-DMI effective field for antiferromagnetic and below it for ferromagnetic interlayer exchange, so it differs from that field. -/
theorem arXiv_2612_21836_claim_4 :
    Rb071daa84a88d52b.value.antiferromagneticIec = .above ∧
    Rb071daa84a88d52b.value.ferromagneticIec = .below ∧
    Rb071daa84a88d52b.value.antiferromagneticIec ≠ .equal ∧
    Rb071daa84a88d52b.value.ferromagneticIec ≠ .equal := by
  decide +kernel

/-- Claim 5: The measurements further reveal reciprocal biasing of the hysteresis loop for in-plane external field, while the simulations account for the loop shifts and the preferred transversal spin orientation during the reversal.
Proved: the measured easy- and hard-axis in-plane loops are shifted, the easy-axis shift reverses sign with the bottom layer (reciprocal origin), the transverse responses show a preferred rotation, and the simulated loops have the same shifts and transverse patterns. -/
theorem arXiv_2612_21836_claim_5 :
    R50ceb0ccbcb13c39.value.sweptField = .inPlaneEasyAxis ∧
    R50ceb0ccbcb13c39.value.parallelLoopShifted = true ∧
    Rde15f105577289e1.value.sweptField = .inPlaneHardAxis ∧
    Rde15f105577289e1.value.parallelLoopShifted = true ∧
    R6606833d4d1a7d9f.value.easyAxisLoopShiftSignReverses = true ∧
    R50ceb0ccbcb13c39.value.transverse.showsPreferredRotation = true ∧
    Rde15f105577289e1.value.transverse.showsPreferredRotation = true ∧
    Rf5cdc91ee3f31f37.value.sweptField = R50ceb0ccbcb13c39.value.sweptField ∧
    Rf5cdc91ee3f31f37.value.parallelLoopShifted = R50ceb0ccbcb13c39.value.parallelLoopShifted ∧
    Rf5cdc91ee3f31f37.value.transverse = R50ceb0ccbcb13c39.value.transverse ∧
    Rcbdc1d4bd9fa46f0.value.sweptField = Rde15f105577289e1.value.sweptField ∧
    Rcbdc1d4bd9fa46f0.value.parallelLoopShifted = Rde15f105577289e1.value.parallelLoopShifted ∧
    Rcbdc1d4bd9fa46f0.value.transverse = Rde15f105577289e1.value.transverse := by
  decide +kernel

/-- Claim 6: The simulations also show that exchange bias can vanish despite finite IL-DMI when the perpendicular magnetization of the bottom layer reverses during the in-plane field sweep.
Proved: in the simulation with reduced bottom anisotropy the IL-DMI is nonzero, the bottom layer flips during the loop, and the loop is not shifted. -/
theorem arXiv_2612_21836_claim_6 :
    R7d6950a00012c30e.value.ilDmiNonzero = true ∧
    R7d6950a00012c30e.value.bottomLayerFlipsDuringLoop = true ∧
    R7d6950a00012c30e.value.parallelLoopShifted = false := by
  decide +kernel

end Organum
