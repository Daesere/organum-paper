import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_12460_intake : Intake :=
  { source := "sha256:dcd18c81c3ddbc911309d1c2ed033fd3074bf2aa4b7967016546576b671bf153", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- A rational number as a source states it: either plainly, or qualified by
    "approximately" (≈ or ∼). -/
inductive ApproxOrExactRat where
  /-- stated without qualification -/
  | exact (q : Rat)
  /-- stated with ≈ or ∼ -/
  | approx (q : Rat)
  deriving DecidableEq

/-- A rational number as a source writes it: either as a plain decimal, or in
    scientific notation as a mantissa times ten to an integer power. Unlike
    `ApproxOrExactRat`, this records the written form, not an approximation. -/
inductive DecimalOrScientificRat where
  /-- written as a plain decimal -/
  | plain (q : Rat)
  /-- written as mantissa × 10^exponentOfTen -/
  | scientific (mantissa : Rat) (exponentOfTen : Int)
  deriving DecidableEq

/-- One of the three crystallographic axes of an orthorhombic crystal. -/
inductive OrthorhombicCrystalAxis where
  /-- the a-axis -/
  | a
  /-- the b-axis -/
  | b
  /-- the c-axis -/
  | c
  deriving DecidableEq

/-- A reported spin-reorientation transition of a magnetically ordered material:
    the two phases, the angle by which the net moment turns and how its magnitude
    changes. Fields the source does not give are `none`. -/
structure SpinReorientationReport where
  /-- the material or family of materials -/
  material : String
  /-- the phase before the transition -/
  fromPhase : String
  /-- the phase after the transition -/
  toPhase : String
  /-- angle by which the moment turns, degrees -/
  rotation_deg : Option Rat
  /-- change of the magnitude of the net moment, percent (direction not implied) -/
  momentMagnitudeChange_percent : Option Rat
  /-- whether the magnitude of the net moment is preserved across the transition -/
  preservesMomentMagnitude : Option Bool
  /-- transition temperature, K -/
  transitionTemperature_K : Option ApproxOrExactRat
  /-- width of the temperature interval of the transition, K -/
  transitionInterval_K : Option ApproxOrExactRat
  /-- regime (equilibrium, order of the transition) -/
  regime : String
  /-- where the statement comes from -/
  provenance : String

/-- For a spin-reorientation transition between two named phases, the crystal
    axis along which the net (weak ferromagnetic) moment lies in each phase. -/
structure SpinReorientationMomentAxes where
  /-- the phase before the transition -/
  fromPhase : String
  /-- the phase after the transition -/
  toPhase : String
  /-- moment axis in the phase before -/
  momentAxisInFromPhase : OrthorhombicCrystalAxis
  /-- moment axis in the phase after -/
  momentAxisInToPhase : OrthorhombicCrystalAxis

/-- The stages of a pump–probe magneto-optical (Kerr rotation) transient after one
    pump pulse: an initial change, a latency during which the signal stays
    constant, then decaying oscillations ending at a final level. -/
structure StagedKerrTransient where
  /-- samples on which the behaviour is reported -/
  samples : List String
  /-- the signal first decreases -/
  initialChangeIsDecrease : Bool
  /-- time after excitation within which the initial change happens, ps -/
  initialChangeWithin_ps : ApproxOrExactRat
  /-- the signal then stays constant during a latency period -/
  constantDuringLatency : Bool
  /-- decaying oscillations start after the latency -/
  oscillationsStartAfterLatency : Bool
  /-- the signal settles at its final level for delays beyond this, ps -/
  finalLevelBeyond_ps : Rat
  /-- magnitude of the applied field (both signs used), mT -/
  fieldMagnitude_mT : Rat
  /-- initial sample temperature, K -/
  initialTemperature_K : Rat
  /-- pump fluence values the paper states for these traces, J per square cm;
      more than one entry means the paper states different values in different places -/
  pumpFluenceReadings_J_per_cm2 : List Rat
  /-- pump photon energy, eV -/
  pumpPhotonEnergy_eV : Rat
  /-- how the signal is obtained -/
  method : String

/-- A magneto-optical hysteresis loop measured at a fixed pump–probe delay and
    compared with the equilibrium loop. Fields the source does not give are `none`. -/
structure PumpedHysteresisLoop where
  /-- sample -/
  sample : String
  /-- pump–probe delay, ps -/
  delay_ps : Rat
  /-- pump fluence, J per square cm -/
  pumpFluence_J_per_cm2 : Rat
  /-- initial sample temperature, K -/
  initialTemperature_K : Rat
  /-- the coercivity is unchanged from equilibrium -/
  coercivityUnchanged : Option Bool
  /-- the axis the net moment is aligned with -/
  momentAxis : Option OrthorhombicCrystalAxis
  /-- the saturation signal is reduced from equilibrium -/
  saturationSignalReduced : Option Bool
  /-- the loop is a superposition of the loop types of both phases of the transition -/
  superposesLoopsOfBothPhases : Option Bool

/-- Kind of optical electronic transition in a transition-metal oxide. -/
inductive OxideOpticalTransitionKind where
  /-- within the 3d shell of the metal ion (d–d, crystal-field transition) -/
  | localizedDD
  /-- from ligand 2p to metal 3d states (charge transfer) -/
  | chargeTransfer
  deriving DecidableEq

/-- Qualitative optical absorption strength at a pump photon energy, as a paper ranks it. -/
inductive PumpAbsorptionLevel where
  /-- low absorption -/
  | low
  /-- moderate absorption -/
  | moderate
  /-- strong (fundamental) absorption -/
  | strong
  deriving DecidableEq

/-- A pump photon-energy range with its optical absorption coefficient, its
    absorption level and the electronic transition it is resonant with
    (`none`: no resonant absorption). -/
structure PumpAbsorptionRange where
  /-- lower end of the photon-energy range, eV -/
  energyLow_eV : Rat
  /-- upper end of the photon-energy range, eV -/
  energyHigh_eV : Rat
  /-- lowest absorption coefficient in the range, per cm, as written -/
  absorptionLow_per_cm : DecimalOrScientificRat
  /-- highest absorption coefficient in the range, per cm, as written -/
  absorptionHigh_per_cm : DecimalOrScientificRat
  /-- absorption level -/
  level : PumpAbsorptionLevel
  /-- the electronic transition the pump is resonant with -/
  resonantWith : Option OxideOpticalTransitionKind
  /-- how the absorption coefficient was obtained -/
  absorptionProvenance : String

/-- How a pump-induced response grows with pump fluence F, as given by the power
    law fitted to it. -/
inductive PumpFluenceScaling where
  /-- proportional to F -/
  | linear
  /-- proportional to F squared -/
  | quadratic
  deriving DecidableEq

/-- Order of an optical absorption process: how many pump photons are absorbed in
    one excitation event. -/
inductive PhotonAbsorptionOrder where
  /-- one-photon absorption -/
  | one
  /-- two-photon absorption -/
  | two
  deriving DecidableEq

/-- The fluence scaling of the excitation produced by an absorption process of the
    given order in the perturbative regime: one-photon absorption scales as F,
    two-photon absorption as F squared. -/
def PhotonAbsorptionOrder.fluenceScaling : PhotonAbsorptionOrder → PumpFluenceScaling
  | .one => .linear
  | .two => .quadratic

/-- An observed fluence scaling of a pump-induced response for pump photon
    energies inside, or outside, the range of strong fundamental absorption. -/
structure FluenceScalingObservation where
  /-- the response -/
  response : String
  /-- whether the pump lies in the range of strong fundamental absorption -/
  pumpInStrongFundamentalAbsorption : Bool
  /-- the observed scaling -/
  scaling : PumpFluenceScaling

/-- The number of pump photons a paper finds needed to drive a given electronic
    transition, for pump photon energies inside or outside the range of strong
    fundamental absorption. -/
structure TransitionPhotonRequirement where
  /-- the electronic transition -/
  transition : OxideOpticalTransitionKind
  /-- whether the pump lies in the range of strong fundamental absorption -/
  pumpInStrongFundamentalAbsorption : Bool
  /-- the photon order needed -/
  order : PhotonAbsorptionOrder
  /-- on what the requirement rests -/
  basis : String

/-- The outcome of looking for a distinct feature, attributable to a named
    electronic transition, in the dependence of a response on pump photon energy. -/
structure SpectralFeatureSearch where
  /-- the response whose spectral dependence is examined -/
  response : String
  /-- the transition looked for -/
  transition : OxideOpticalTransitionKind
  /-- centre of that transition, eV -/
  transitionCenter_eV : ApproxOrExactRat
  /-- whether a distinct feature was observed -/
  distinctFeatureObserved : Bool

/-- Comparison of a measured pump-induced reduction of a magneto-optical signal
    with the reduction expected from laser heating alone. `exceedsThermalEstimate`
    is true when the measured reduction is steeper or larger than the estimate. -/
structure ThermalEstimateComparison where
  /-- the response -/
  response : String
  /-- sample -/
  sample : String
  /-- the parameter varied in the series -/
  variedParameter : String
  /-- the measured reduction is steeper or larger than the heating estimate -/
  exceedsThermalEstimate : Bool
  /-- fixed initial temperature, K -/
  fixedInitialTemperature_K : Option Rat
  /-- fixed pump fluence, J per square cm -/
  fixedPumpFluence_J_per_cm2 : Option Rat
  /-- pump photon energy, eV -/
  pumpPhotonEnergy_eV : Option Rat
  /-- how the heating estimate is made -/
  thermalEstimate : String

/-- Two pump photon energies at which the pump fluences were set so that a
    pump-induced signal takes the same value. -/
structure EqualResponsePumpPair where
  /-- sample, as named in the source -/
  sample : String
  /-- initial temperature, K -/
  initialTemperature_K : Rat
  /-- first photon energy, eV -/
  energyA_eV : Rat
  /-- fluence at the first photon energy, J per square cm -/
  fluenceA_J_per_cm2 : Rat
  /-- signal at the first photon energy, mdeg -/
  responseA_mdeg : Rat
  /-- second photon energy, eV -/
  energyB_eV : Rat
  /-- fluence at the second photon energy, J per square cm -/
  fluenceB_J_per_cm2 : Rat
  /-- signal at the second photon energy, mdeg -/
  responseB_mdeg : Rat

/-- How the outcome of pumping in the strong-absorption range compares with
    pumping at low or moderate absorption, at the same value of the latency signal. -/
structure StrongAbsorptionOutcome where
  /-- photon energy of the strong-absorption pump, eV -/
  strongAbsorptionEnergy_eV : Rat
  /-- the latency-stage signal is the same in both cases -/
  sameLatencySignal : Bool
  /-- the final-state signal is larger with strong absorption -/
  finalSignalLarger : Bool
  /-- the switched fraction is larger with strong absorption -/
  switchedFractionLarger : Bool
  /-- the temperature reached is higher with strong absorption -/
  finalTemperatureHigher : Bool

/-- In a pump-fluence series, whether the transient magnetization mismatch at the
    threshold fluence equals the equilibrium jump of the same magneto-optical
    signal at the transition temperature. -/
structure ThresholdMismatchComparison where
  /-- sample -/
  sample : String
  /-- pump photon energy, eV -/
  pumpPhotonEnergy_eV : Rat
  /-- the threshold mismatch equals the equilibrium jump -/
  equalsEquilibriumJump : Bool

/-- The point of a pump-fluence series at which a laser-induced transition is
    complete: switched fraction, magnetization mismatch, and whether the latency
    has vanished there. -/
structure CompleteSwitchingPoint where
  /-- switched fraction -/
  switchedFraction : Rat
  /-- magnetization mismatch, in units of the magneto-optical signal -/
  magnetizationMismatch : Rat
  /-- the latency reduces to zero -/
  latencyVanishes : Bool

/-- How a latency time changes along a pump-fluence series. -/
structure LatencyFluenceTrend where
  /-- the latency decreases monotonically with increasing fluence -/
  decreasesMonotonicallyWithFluence : Bool
  /-- value of the switched fraction at which the latency vanishes -/
  vanishesWhenSwitchedFractionReaches : Rat

/-- How a pump-induced magnetic final state is reached. -/
structure FinalStatePathway where
  /-- the final state is reached via magnetization precession -/
  viaPrecession : Bool
  /-- the final state holds for delays beyond this, ps -/
  finalBeyond_ps : Rat

/-- Comparison of the field dependence of a measured precession frequency with
    the calculated quasi-ferromagnetic resonance frequency of a named phase. -/
structure PrecessionFrequencyMatch where
  /-- label of the measured frequency -/
  frequencyLabel : String
  /-- the phase of the reference resonance -/
  phase : String
  /-- temperature of the reference resonance, K -/
  referenceTemperature_K : Rat
  /-- the two agree -/
  agrees : Bool

/-- Whether the effective temperature reached after pumping, obtained by matching
    the precession frequency to the equilibrium resonance frequency versus
    temperature, exceeds the transition temperature at every fluence at or above threshold. -/
structure HeatingAboveTransition where
  /-- exceeds the transition temperature for every fluence at or above threshold -/
  exceedsTransitionTemperature : Bool
  /-- how the effective temperature was obtained -/
  method : String

/-- Trends along a series of initial sample temperatures at fixed pump fluence. -/
structure InitialTemperatureSeriesTrend where
  /-- sample -/
  sample : String
  /-- fixed pump fluence, in the unit below -/
  pumpFluence : Rat
  /-- the unit of the fluence as written in the source -/
  pumpFluenceUnitAsWritten : String
  /-- the magnetization mismatch is only weakly altered -/
  mismatchWeaklyAltered : Bool
  /-- the effective final temperature grows linearly with the initial temperature -/
  finalTemperatureGrowsLinearly : Bool
  /-- the switched fraction increases with the initial temperature -/
  switchedFractionIncreases : Bool
  /-- complete switching is reached at nonzero mismatch -/
  completeSwitchingAtNonzeroMismatch : Bool

/-- The phases present in a pump-induced final state, and whether the unswitched
    phase carries a weak moment (spin canting) differing from its equilibrium value. -/
structure FinalPhaseComposition where
  /-- the phases named -/
  phases : List String
  /-- the target phase is present -/
  targetPhasePresent : Bool
  /-- the unswitched initial phase is present -/
  unswitchedPhasePresent : Bool
  /-- the unswitched phase has modified canting -/
  unswitchedPhaseCantingModified : Bool

/-- A lower bound on how long a pump-induced change persists, inferred from transients. -/
structure PersistenceLowerBound where
  /-- the change -/
  change : String
  /-- persists beyond this delay, ps -/
  persistsBeyond_ps : Rat

/-- The equilibrium spin-reorientation transition of the iron borate as the
    paper's introduction states it: a reorientation of the magnetization with a
    change of its magnitude, within a narrow temperature interval around T_SR.
    The direction of the change is not given in this sentence, and the sentence
    carries no citation. Phase labels from Sec. II A. -/
def R71140316af61a50d : Record SpinReorientationReport :=
  { value :=
      { material := "iron borate Fe₃BO₆",
        fromPhase := "Γ₂", toPhase := "Γ₄",
        rotation_deg := some 90,
        momentMagnitudeChange_percent := some 35,
        preservesMomentMagnitude := none,
        transitionTemperature_K := some (ApproxOrExactRat.exact 415),
        transitionInterval_K := some (ApproxOrExactRat.approx 1),
        regime := "equilibrium, first-order",
        provenance := "stated in the introduction of this paper, no citation on the sentence" },
    intake := arXiv_2611_12460_intake }

/-- Spin-reorientation transitions of type Γ₂ → Γ₄ in many rare-earth
    orthoferrites, as this paper describes them from a cited review: they preserve
    the magnitude of the weak magnetic moment. Angle and temperatures not given. -/
def Rdbbbfb64d003bc22 : Record SpinReorientationReport :=
  { value :=
      { material := "many rare-earth orthoferrites",
        fromPhase := "Γ₂", toPhase := "Γ₄",
        rotation_deg := none,
        momentMagnitudeChange_percent := none,
        preservesMomentMagnitude := some true,
        transitionTemperature_K := none,
        transitionInterval_K := none,
        regime := "equilibrium",
        provenance := "cited: review of spin-reorientation transitions (Belov et al.)" },
    intake := arXiv_2611_12460_intake }

/-- The staged pump–probe Kerr transient on both samples: a rapid decrease, a
    latency with constant signal, then decaying oscillations from t_SR, settling at
    a final level. The paper states two different fluences for these traces. -/
def R5e1cb0c6ef524d7c : Record StagedKerrTransient :=
  { value :=
      { samples := ["Sample A", "Sample AB"],
        initialChangeIsDecrease := true,
        initialChangeWithin_ps := ApproxOrExactRat.approx 3,
        constantDuringLatency := true,
        oscillationsStartAfterLatency := true,
        finalLevelBeyond_ps := 100,
        fieldMagnitude_mT := 200,
        initialTemperature_K := 385,
        pumpFluenceReadings_J_per_cm2 := [0.1, 0.5],
        pumpPhotonEnergy_eV := 1.2,
        method := "pump-probe rotation of the probe polarization, half-difference of signals for opposite field signs" },
    intake := arXiv_2611_12460_intake }

/-- The axes of the weak ferromagnetic moment in the two phases of the iron
    borate's spin-reorientation transition: from the a-axis to the c-axis. -/
def Rf7fc1aa3c6ec0f98 : Record SpinReorientationMomentAxes :=
  { value :=
      { fromPhase := "Γ₂", toPhase := "Γ₄",
        momentAxisInFromPhase := OrthorhombicCrystalAxis.a,
        momentAxisInToPhase := OrthorhombicCrystalAxis.c },
    intake := arXiv_2611_12460_intake }

/-- The hysteresis loop on Sample A during the latency: coercivity unchanged,
    magnetization still along the a-axis, saturation polar Kerr signal reduced. -/
def Rdf21905b70455993 : Record PumpedHysteresisLoop :=
  { value :=
      { sample := "Sample A",
        delay_ps := 3,
        pumpFluence_J_per_cm2 := 0.5,
        initialTemperature_K := 385,
        coercivityUnchanged := some true,
        momentAxis := some OrthorhombicCrystalAxis.a,
        saturationSignalReduced := some true,
        superposesLoopsOfBothPhases := none },
    intake := arXiv_2611_12460_intake }

/-- The hysteresis loop on Sample A in the final state: a superposition of the
    loop types characteristic of the Γ₂ and Γ₄ phases. -/
def Rcb056fea511e4865 : Record PumpedHysteresisLoop :=
  { value :=
      { sample := "Sample A",
        delay_ps := 200,
        pumpFluence_J_per_cm2 := 0.5,
        initialTemperature_K := 385,
        coercivityUnchanged := none,
        momentAxis := none,
        saturationSignalReduced := none,
        superposesLoopsOfBothPhases := some true },
    intake := arXiv_2611_12460_intake }

/-- The lowest-absorption pump range: no resonant absorption. How the absorption
    coefficient was obtained is not stated. -/
def R56b2d5d5ebe3bd49 : Record PumpAbsorptionRange :=
  { value :=
      { energyLow_eV := 1.2, energyHigh_eV := 1.2,
        absorptionLow_per_cm := DecimalOrScientificRat.plain 280,
        absorptionHigh_per_cm := DecimalOrScientificRat.plain 280,
        level := PumpAbsorptionLevel.low,
        resonantWith := none,
        absorptionProvenance := "not stated" },
    intake := arXiv_2611_12460_intake }

/-- The intermediate pump range scanning through the d–d transition, with
    moderate absorption. How the absorption coefficient was obtained is not stated. -/
def R1f4a7705cb8e77b1 : Record PumpAbsorptionRange :=
  { value :=
      { energyLow_eV := 1.3, energyHigh_eV := 1.85,
        absorptionLow_per_cm := DecimalOrScientificRat.plain 450,
        absorptionHigh_per_cm := DecimalOrScientificRat.plain 1050,
        level := PumpAbsorptionLevel.moderate,
        resonantWith := some OxideOpticalTransitionKind.localizedDD,
        absorptionProvenance := "not stated" },
    intake := arXiv_2611_12460_intake }

/-- The strong fundamental-absorption pump range, resonant with the 2p(O) to
    3d(Fe) charge-transfer transitions. The absorption coefficient is written as
    1.87 times ten to the fifth per cm. How it was obtained is not stated. -/
def R5fca46fceac2aef8 : Record PumpAbsorptionRange :=
  { value :=
      { energyLow_eV := 3.0, energyHigh_eV := 3.0,
        absorptionLow_per_cm := DecimalOrScientificRat.scientific 1.87 5,
        absorptionHigh_per_cm := DecimalOrScientificRat.scientific 1.87 5,
        level := PumpAbsorptionLevel.strong,
        resonantWith := some OxideOpticalTransitionKind.chargeTransfer,
        absorptionProvenance := "not stated" },
    intake := arXiv_2611_12460_intake }

/-- The fluence dependence of the latency signal Δθ_L is linear when the pump is
    in the range of strong fundamental absorption. -/
def Rdc6ca9d627773cdf : Record FluenceScalingObservation :=
  { value :=
      { response := "Δθ_L, the pump-induced Kerr-rotation change during the latency",
        pumpInStrongFundamentalAbsorption := true,
        scaling := PumpFluenceScaling.linear },
    intake := arXiv_2611_12460_intake }

/-- The fluence dependence of the latency signal Δθ_L follows minus F squared
    when the pump is outside the range of strong fundamental absorption. -/
def R4b4901bdca6ca936 : Record FluenceScalingObservation :=
  { value :=
      { response := "Δθ_L, the pump-induced Kerr-rotation change during the latency",
        pumpInStrongFundamentalAbsorption := false,
        scaling := PumpFluenceScaling.quadratic },
    intake := arXiv_2611_12460_intake }

/-- The paper's finding that, for pumps outside the strong-absorption range, the
    charge-transfer transition requires two-photon absorption. -/
def R3a98367c33ebeab7 : Record TransitionPhotonRequirement :=
  { value :=
      { transition := OxideOpticalTransitionKind.chargeTransfer,
        pumpInStrongFundamentalAbsorption := false,
        order := PhotonAbsorptionOrder.two,
        basis := "the paper's comparison of pump photon energy with the charge-transfer absorption band" },
    intake := arXiv_2611_12460_intake }

/-- The paper's finding that, for the pump resonant with the charge-transfer
    transitions, one-photon absorption takes place. -/
def R7199f065bfce821e : Record TransitionPhotonRequirement :=
  { value :=
      { transition := OxideOpticalTransitionKind.chargeTransfer,
        pumpInStrongFundamentalAbsorption := true,
        order := PhotonAbsorptionOrder.one,
        basis := "pump resonant with the charge-transfer transitions" },
    intake := arXiv_2611_12460_intake }

/-- No distinct feature in the pump-photon-energy dependence of Δθ_L could be
    attributed to the 3d–3d transition. -/
def R740b44b3453d6142 : Record SpectralFeatureSearch :=
  { value :=
      { response := "Δθ_L",
        transition := OxideOpticalTransitionKind.localizedDD,
        transitionCenter_eV := ApproxOrExactRat.approx 1.5,
        distinctFeatureObserved := false },
    intake := arXiv_2611_12460_intake }

/-- In the fluence series on Sample A, the decrease of Δθ_L is much steeper than
    that expected from thermally induced demagnetization. -/
def R360c69c499d5b84d : Record ThermalEstimateComparison :=
  { value :=
      { response := "Δθ_L",
        sample := "Sample A",
        variedParameter := "pump fluence",
        exceedsThermalEstimate := true,
        fixedInitialTemperature_K := some 385,
        fixedPumpFluence_J_per_cm2 := none,
        pumpPhotonEnergy_eV := some 1.2,
        thermalEstimate := "polar Kerr signal from critical-law demagnetization at the effective temperature reached after pumping" },
    intake := arXiv_2611_12460_intake }

/-- In the initial-temperature series on Sample A, the magnitude of Δθ_L exceeds
    that estimated from thermally induced demagnetization. -/
def R9338b854b61bab94 : Record ThermalEstimateComparison :=
  { value :=
      { response := "Δθ_L",
        sample := "Sample A",
        variedParameter := "initial temperature",
        exceedsThermalEstimate := true,
        fixedInitialTemperature_K := none,
        fixedPumpFluence_J_per_cm2 := some 0.5,
        pumpPhotonEnergy_eV := none,
        thermalEstimate := "polar Kerr signal from critical-law demagnetization at the effective temperature reached after pumping" },
    intake := arXiv_2611_12460_intake }

/-- Fluences chosen so that Δθ_L takes the same value at the high-energy end of
    the intermediate range and in the charge-transfer range. The sentence names
    the sample "Sample B"; the paper otherwise names Samples A and AB. -/
def R473e7543a7887236 : Record EqualResponsePumpPair :=
  { value :=
      { sample := "Sample B, as named in this sentence",
        initialTemperature_K := 385,
        energyA_eV := 1.85, fluenceA_J_per_cm2 := 0.160, responseA_mdeg := -3,
        energyB_eV := 3.0, fluenceB_J_per_cm2 := 0.012, responseB_mdeg := -3 },
    intake := arXiv_2611_12460_intake }

/-- With the charge-transfer pump, at the same latency signal, the final signal
    and switched fraction are much larger and the temperature reached is higher
    than at medium or low absorption. -/
def R5ff4d74d5b7a894e : Record StrongAbsorptionOutcome :=
  { value :=
      { strongAbsorptionEnergy_eV := 3.0,
        sameLatencySignal := true,
        finalSignalLarger := true,
        switchedFractionLarger := true,
        finalTemperatureHigher := true },
    intake := arXiv_2611_12460_intake }

/-- In the fluence series on Sample A, the magnetization mismatch at the
    threshold fluence equals the equilibrium jump of the magneto-optical signal at T_SR. -/
def R3ebac61f91cecfb9 : Record ThresholdMismatchComparison :=
  { value :=
      { sample := "Sample A",
        pumpPhotonEnergy_eV := 1.2,
        equalsEquilibriumJump := true },
    intake := arXiv_2611_12460_intake }

/-- Complete laser-induced switching is realized when the magnetization mismatch
    vanishes, and there the latency reduces to zero. -/
def Rc5cb24b67e8c30a6 : Record CompleteSwitchingPoint :=
  { value :=
      { switchedFraction := 1,
        magnetizationMismatch := 0,
        latencyVanishes := true },
    intake := arXiv_2611_12460_intake }

/-- The latency decreases monotonically with fluence and vanishes where the
    switched fraction reaches one. -/
def R97d96a45fe7e28ac : Record LatencyFluenceTrend :=
  { value :=
      { decreasesMonotonicallyWithFluence := true,
        vanishesWhenSwitchedFractionReaches := 1 },
    intake := arXiv_2611_12460_intake }

/-- The final state is achieved via magnetization precession. -/
def R1349db358ae37e66 : Record FinalStatePathway :=
  { value := { viaPrecession := true, finalBeyond_ps := 100 },
    intake := arXiv_2611_12460_intake }

/-- The field dependence of the precession frequency f₂ agrees with the
    calculated quasi-ferromagnetic resonance frequency of the Γ₄ phase. -/
def Rd857dbe438ff2135 : Record PrecessionFrequencyMatch :=
  { value :=
      { frequencyLabel := "f₂",
        phase := "Γ₄",
        referenceTemperature_K := 430,
        agrees := true },
    intake := arXiv_2611_12460_intake }

/-- The effective temperature reached after excitation exceeds T_SR for any
    fluence at or above threshold. -/
def R359f2eb77711c0c8 : Record HeatingAboveTransition :=
  { value :=
      { exceedsTransitionTemperature := true,
        method := "matching the precession frequency to the equilibrium resonance frequency from Brillouin light scattering versus temperature" },
    intake := arXiv_2611_12460_intake }

/-- Initial-temperature series at fixed fluence on Sample A: mismatch weakly
    altered, effective temperature grows linearly, switched fraction increases,
    complete switching at nonzero mismatch. The fluence unit is written as
    J per cm in this sentence. -/
def R1531d2eed39d096c : Record InitialTemperatureSeriesTrend :=
  { value :=
      { sample := "Sample A",
        pumpFluence := 0.5,
        pumpFluenceUnitAsWritten := "J per cm, as written in this sentence",
        mismatchWeaklyAltered := true,
        finalTemperatureGrowsLinearly := true,
        switchedFractionIncreases := true,
        completeSwitchingAtNonzeroMismatch := true },
    intake := arXiv_2611_12460_intake }

/-- The final state, after the precession has damped, is a coexistence of a Γ₂′
    phase, whose moment differs from equilibrium Γ₂, with the Γ₄ phase. -/
def R3e6f3cdc9d2c9eb4 : Record FinalPhaseComposition :=
  { value :=
      { phases := ["Γ₂′", "Γ₄"],
        targetPhasePresent := true,
        unswitchedPhasePresent := true,
        unswitchedPhaseCantingModified := true },
    intake := arXiv_2611_12460_intake }

/-- The laser-induced change of the weak-ferromagnetism parameters D and d
    persists beyond the stated delay, as the paper infers from transients. -/
def R9b290fc9ac345fc1 : Record PersistenceLowerBound :=
  { value :=
      { change := "laser-induced change of the weak-ferromagnetism parameters D and d",
        persistsBeyond_ps := 100 },
    intake := arXiv_2611_12460_intake }

/-- Claim 1: As a result, spin reorientation (SR) transition $Γ_2$ $\rightarrow$ $Γ_4$ in Fe$_3$BO$_6$ uniquely comprises 90$^\circ$ spin switching and a 35% change of weak ferromagnetic moment.

    "uniquely" is read against the comparison the paper makes: the Γ₂ → Γ₄
    transitions of orthoferrites preserve the magnitude of the weak moment. -/
theorem arXiv_2611_12460_claim_1 :
    R71140316af61a50d.value.rotation_deg = some 90 ∧
    R71140316af61a50d.value.momentMagnitudeChange_percent = some 35 ∧
    Rdbbbfb64d003bc22.value.preservesMomentMagnitude = some true := by
  decide +kernel

/-- Claim 2: Using magneto-optical pump-probe technique we reveal that the SR transition is triggered by an abrupt decrease of the weak ferromagnetic moment in the $Γ_2$ phase

    Proved: the pump-probe signal first decreases within about 3 ps, then stays
    constant during a latency while the moment remains along the a-axis (Γ₂) with
    unchanged coercivity and reduced saturation signal; oscillations start after
    the latency, and the final state contains the switched Γ₄ phase.
    not stated: triggered: the paper shows the decrease precedes the switching but gives no test separating causation from temporal order.
    not stated: abrupt: the paper calls the decrease rapid and gives its duration, but states no criterion for abruptness. -/
theorem arXiv_2611_12460_claim_2 :
    R5e1cb0c6ef524d7c.value.initialChangeIsDecrease = true ∧
    R5e1cb0c6ef524d7c.value.initialChangeWithin_ps = ApproxOrExactRat.approx 3 ∧
    R5e1cb0c6ef524d7c.value.constantDuringLatency = true ∧
    R5e1cb0c6ef524d7c.value.oscillationsStartAfterLatency = true ∧
    Rdf21905b70455993.value.momentAxis = some Rf7fc1aa3c6ec0f98.value.momentAxisInFromPhase ∧
    Rdf21905b70455993.value.coercivityUnchanged = some true ∧
    Rdf21905b70455993.value.saturationSignalReduced = some true ∧
    Rcb056fea511e4865.value.superposesLoopsOfBothPhases = some true := by
  decide +kernel

/-- Claim 3: By tuning the pump pulse phonon energy between different optical absorption ranges, we show that laser-driven impact on spin canting possesses a nonthermal character and is achieved through the charge-transfer transitions $2p\rightarrow3d$ within Fe$^{3+}$O$^{2-}_6$ octahedra rather than by localized $3d\rightarrow3d$ transitions at Fe$^{3+}$

    Nonthermal: the latency signal exceeds the heating estimate in the fluence and
    temperature series, and takes the same value at two photon energies although
    the temperature reached is higher with the charge-transfer pump.
    Charge transfer: in each absorption range the observed fluence scaling equals
    the scaling of the photon order the paper finds needed to reach the
    charge-transfer transition. Not d–d: the moderate range is resonant with the
    d–d transition (one photon, linear) yet the scaling there is quadratic, and no
    spectral feature at the d–d transition is seen. -/
theorem arXiv_2611_12460_claim_3 :
    R360c69c499d5b84d.value.exceedsThermalEstimate = true ∧
    R9338b854b61bab94.value.exceedsThermalEstimate = true ∧
    R473e7543a7887236.value.responseA_mdeg = R473e7543a7887236.value.responseB_mdeg ∧
    R5ff4d74d5b7a894e.value.sameLatencySignal = true ∧
    R5ff4d74d5b7a894e.value.finalTemperatureHigher = true ∧
    R5fca46fceac2aef8.value.level = PumpAbsorptionLevel.strong ∧
    R5fca46fceac2aef8.value.resonantWith = some OxideOpticalTransitionKind.chargeTransfer ∧
    Rdc6ca9d627773cdf.value.pumpInStrongFundamentalAbsorption = true ∧
    R7199f065bfce821e.value.transition = OxideOpticalTransitionKind.chargeTransfer ∧
    R7199f065bfce821e.value.pumpInStrongFundamentalAbsorption = true ∧
    Rdc6ca9d627773cdf.value.scaling = R7199f065bfce821e.value.order.fluenceScaling ∧
    R56b2d5d5ebe3bd49.value.level ≠ PumpAbsorptionLevel.strong ∧
    R1f4a7705cb8e77b1.value.level ≠ PumpAbsorptionLevel.strong ∧
    R4b4901bdca6ca936.value.pumpInStrongFundamentalAbsorption = false ∧
    R3a98367c33ebeab7.value.transition = OxideOpticalTransitionKind.chargeTransfer ∧
    R3a98367c33ebeab7.value.pumpInStrongFundamentalAbsorption = false ∧
    R4b4901bdca6ca936.value.scaling = R3a98367c33ebeab7.value.order.fluenceScaling ∧
    R1f4a7705cb8e77b1.value.resonantWith = some OxideOpticalTransitionKind.localizedDD ∧
    R4b4901bdca6ca936.value.scaling ≠ PhotonAbsorptionOrder.one.fluenceScaling ∧
    R740b44b3453d6142.value.transition = OxideOpticalTransitionKind.localizedDD ∧
    R740b44b3453d6142.value.distinctFeatureObserved = false := by
  decide +kernel

/-- Claim 4: The decreased weak ferromagnetic moment controls the threshold and the latency of the SR transition, as well as a final state.

    Read with the paper's laser-induced phase boundaries: the mismatch between the
    reduced moment and the Γ₄ moment equals the equilibrium jump at threshold;
    complete switching (final state fully switched) occurs where the mismatch is
    zero, and the latency, which falls monotonically with fluence, vanishes there. -/
theorem arXiv_2611_12460_claim_4 :
    R3ebac61f91cecfb9.value.equalsEquilibriumJump = true ∧
    Rc5cb24b67e8c30a6.value.switchedFraction = 1 ∧
    Rc5cb24b67e8c30a6.value.magnetizationMismatch = 0 ∧
    Rc5cb24b67e8c30a6.value.latencyVanishes = true ∧
    R97d96a45fe7e28ac.value.decreasesMonotonicallyWithFluence = true ∧
    R97d96a45fe7e28ac.value.vanishesWhenSwitchedFractionReaches = 1 := by
  decide +kernel

/-- Claim 5: The latter is achieved via the precessional switching to the $Γ_4$ phase activated by the laser-induced heating.

    Proved: the final state is reached via precession whose frequency f₂ matches
    the Γ₄ resonance; heating takes the sample above T_SR at and above threshold;
    at nearly fixed mismatch the switched fraction grows with initial temperature
    as the reached temperature grows, and with the charge-transfer pump a higher
    reached temperature gives a larger switched fraction at the same latency signal. -/
theorem arXiv_2611_12460_claim_5 :
    R1349db358ae37e66.value.viaPrecession = true ∧
    Rd857dbe438ff2135.value.agrees = true ∧
    R359f2eb77711c0c8.value.exceedsTransitionTemperature = true ∧
    R1531d2eed39d096c.value.mismatchWeaklyAltered = true ∧
    R1531d2eed39d096c.value.finalTemperatureGrowsLinearly = true ∧
    R1531d2eed39d096c.value.switchedFractionIncreases = true ∧
    R5ff4d74d5b7a894e.value.sameLatencySignal = true ∧
    R5ff4d74d5b7a894e.value.finalTemperatureHigher = true ∧
    R5ff4d74d5b7a894e.value.switchedFractionLarger = true := by
  decide +kernel

/-- Claim 6: Final state is found to be a coexistence of $Γ_4$ and $Γ_2$ phase with modified spin canting persisting even at hundreds of picoseconds.

    Proved at the recorded conditions (Sample A, the stated fluence and initial
    temperature): the loop at a delay of 200 ps superposes the loop types of both
    phases; the final state contains Γ₄ and a Γ₂′ phase with modified moment; the
    canting change persists beyond 100 ps. -/
theorem arXiv_2611_12460_claim_6 :
    Rcb056fea511e4865.value.delay_ps = 200 ∧
    Rcb056fea511e4865.value.superposesLoopsOfBothPhases = some true ∧
    R3e6f3cdc9d2c9eb4.value.targetPhasePresent = true ∧
    R3e6f3cdc9d2c9eb4.value.unswitchedPhasePresent = true ∧
    R3e6f3cdc9d2c9eb4.value.unswitchedPhaseCantingModified = true ∧
    R9b290fc9ac345fc1.value.persistsBeyond_ps = 100 := by
  decide +kernel

end Organum
