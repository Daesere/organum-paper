import Organum.Core
import Organum.arXiv_2611_13643

namespace Organum

/-- how this file came in. -/
def arXiv_2612_15039_intake : Intake :=
  { source := "sha256:68eead212c00d86b9899015201806ab6aae52b9a675a71bd99df22a7808842f0", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- The sign of a signed scalar quantity such as a displacement, a force or the
    shift of a potential minimum. `TrendDirection` says how a quantity changes
    as a control variable grows. This word says on which side of zero the
    quantity itself lies. -/
inductive QuantitySign where
  /-- greater than zero. -/
  | positive
  /-- less than zero. -/
  | negative
  /-- zero. -/
  | zero
  deriving DecidableEq, Repr

/-- A parameter of an optical pump pulse that an excitation protocol may vary. -/
inductive PulseParameter where
  /-- the photon energy. -/
  | photonEnergy
  /-- the polarization. -/
  | polarization
  /-- the temporal envelope shape. -/
  | envelope
  /-- the pulse duration. -/
  | duration
  /-- the peak electric-field amplitude. -/
  | peakFieldAmplitude
  deriving DecidableEq, Repr

/-- An optical pump-pulse protocol used across a fluence series: the fixed
    pulse properties, the fluence range, and which parameters are changed to
    vary the fluence. All parameters not listed in `variedParameters` are held
    fixed across the series. -/
structure PumpPulseProtocol where
  /-- photon energy, in eV. -/
  photonEnergyEV : Rat
  /-- polarization, as stated. -/
  polarization : String
  /-- temporal envelope, as stated. -/
  envelope : String
  /-- pulse duration, in fs, as stated. The paper does not say which width definition it uses. -/
  durationFs : Rat
  /-- lowest fluence of the series, in mJ per square centimetre. -/
  fluenceMinMilliJoulePerSqCm : Rat
  /-- highest fluence of the series, in mJ per square centimetre. -/
  fluenceMaxMilliJoulePerSqCm : Rat
  /-- the parameters changed to vary the fluence. -/
  variedParameters : List PulseParameter

/-- A signed quantity computed or measured across a pump-fluence series, as the
    paper reports its sign. It holds the sign the quantity takes at low fluence,
    the sign it takes above the fluence where it reverses, and where that
    reversal lies. -/
structure FluenceDependentSign where
  /-- the quantity whose sign is reported. -/
  quantity : String
  /-- the material system. -/
  system : String
  /-- the pump protocol of the fluence series. -/
  pulse : PumpPulseProtocol
  /-- when or how the quantity is evaluated. -/
  evaluatedAt : String
  /-- whether the fluence dependence is stated to be nonmonotonic. -/
  nonmonotonic : Bool
  /-- the sign at low fluence. -/
  signAtLowFluence : QuantitySign
  /-- the sign above the reversal. -/
  signAboveReversal : QuantitySign
  /-- the approximate reversal fluence in mJ per square centimetre, if printed (`none` = not printed). -/
  reversalFluenceApproxMilliJoulePerSqCm : Option Rat
  /-- where the reversal lies, in the paper's terms. -/
  reversalLocation : String
  /-- how the values were obtained. -/
  method : String
  /-- where the values come from. -/
  origin : String

/-- How a quantity scales with pump fluence. -/
inductive FluenceScaling where
  /-- approximately proportional to the fluence. -/
  | approximatelyLinear
  /-- appreciably nonlinear in the fluence. -/
  | nonlinear
  deriving DecidableEq, Repr

/-- A reported scaling of a quantity with pump fluence. -/
structure FluenceScalingObservation where
  /-- the quantity. -/
  quantity : String
  /-- the material system. -/
  system : String
  /-- the pump protocol of the fluence series. -/
  pulse : PumpPulseProtocol
  /-- the stated scaling. -/
  scaling : FluenceScaling
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- An energy-resolved decomposition of a photoinduced electronic force on a
    phonon mode. The force is summed over electronic states in energy
    intervals. The record holds what the paper states about the signs of the
    contributions at a low-fluence example and as the fluence grows. -/
structure EnergyResolvedForceDecomposition where
  /-- the force decomposed. -/
  force : String
  /-- the material system. -/
  system : String
  /-- the pump protocol of the fluence series. -/
  pulse : PumpPulseProtocol
  /-- the fluence of the low-fluence example, in mJ per square centimetre. -/
  exampleFluenceMilliJoulePerSqCm : Rat
  /-- half-width of the single-photon absorption window around the Fermi level, in eV. -/
  singlePhotonWindowHalfWidthEV : Rat
  /-- whether photocarriers mainly populate states within the window at the example fluence. -/
  carriersMainlyWithinWindowAtExample : Bool
  /-- the sign of the net force at the example fluence. -/
  netSignAtExample : QuantitySign
  /-- whether negative-force contributions within the window grow with fluence. -/
  negativeContributionsWithinWindowGrowWithFluence : Bool
  /-- whether higher-energy excitations further enhance the negative contributions. -/
  higherEnergyExcitationsEnhanceNegativeContributions : Bool
  /-- whether the positive response grows with fluence. -/
  positiveResponseGrowsWithFluence : Bool
  /-- whether the net driving direction eventually reverses with fluence. -/
  netDirectionEventuallyReverses : Bool
  /-- whether occupation changes extend well beyond the single-photon window, including after allowing for the pulse bandwidth. -/
  occupationChangesExtendWellBeyondWindow : Bool
  /-- what the paper says that extension points to. -/
  statedReadingOfExtension : String
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A test that replaces nonthermal photoexcited occupations with thermal ones
    of the same energy. The photoexcited potential-energy surfaces are then
    evaluated again. The record holds what the paper states about how the
    thermal result compares with the nonthermal one. -/
structure ThermalizedOccupationTest where
  /-- the material system. -/
  system : String
  /-- the occupations that are replaced. -/
  replacedOccupations : String
  /-- what replaces them. -/
  replacementOccupations : String
  /-- whether the direction of the potential-minimum shift reverses with fluence. -/
  minimumShiftDirectionReversesWithFluence : Bool
  /-- whether that reversal is stated to be similar to the nonthermal one. -/
  reversalStatedSimilarToNonthermal : Bool
  /-- whether characteristic changes in the surface shape appear. -/
  characteristicShapeChanges : Bool
  /-- whether the fluence-dependent transition regime is stated to be similar. -/
  transitionRegimeStatedSimilar : Bool
  /-- an example fluence, in mJ per square centimetre. -/
  exampleFluenceMilliJoulePerSqCm : Rat
  /-- the approximate effective electronic temperature at the example fluence, in K. -/
  effectiveElectronTemperatureApproxK : Rat
  /-- whether the barrier is strongly reduced at the example, favouring polarization switching. -/
  barrierStronglyReducedAtExample : Bool
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A feature of a potential-energy surface along a lattice coordinate. -/
inductive PESFeature where
  /-- the position of the minimum. -/
  | minimumPosition
  /-- the curvature. -/
  | curvature
  /-- the asymmetry. -/
  | asymmetry
  /-- the height of the barrier between minima. -/
  | barrierHeight
  deriving DecidableEq, Repr

/-- How photoexcitation changes a potential-energy surface along a lattice
    coordinate, as the paper reports it. It records which features change and
    through which coupling. -/
structure PhotoexcitedPESReshaping where
  /-- the material system. -/
  system : String
  /-- the lattice coordinate. -/
  coordinate : String
  /-- how the surface is constructed. -/
  construction : String
  /-- whether photoexcitation shifts the minimum. -/
  shiftsMinimum : Bool
  /-- the features stated to be reshaped through the higher-order electron–phonon coupling terms. -/
  reshapedThroughHigherOrderEPC : List PESFeature
  /-- whether the full surface, including higher-order coupling, is stated to reveal distinct trajectories including barrier crossing. -/
  revealsBarrierCrossingTrajectories : Bool
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A photoexcited potential-energy surface at one fluence or in one fluence
    regime, with the stated direction of its minimum shift and whether
    polarity switching is accessible on it (`none` = not stated). -/
structure PhotoexcitedPESAtFluence where
  /-- the material system. -/
  system : String
  /-- the fluence in mJ per square centimetre, if a single value is stated. -/
  fluenceMilliJoulePerSqCm : Option Rat
  /-- the fluence regime, in the paper's terms. -/
  fluenceRegime : String
  /-- the direction toward which the surface is shifted along the sliding coordinate. -/
  minimumShift : Option QuantitySign
  /-- whether switching between the two polar states is accessible. -/
  polaritySwitchingAccessible : Option Bool
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- A change of an electric polarity along a structural path. -/
inductive PolarityResponse where
  /-- the polarity is reduced. -/
  | suppressed
  /-- the polarity vanishes. -/
  | vanished
  /-- the polarity reverses sign. -/
  | reversed
  /-- the polarity is increased. -/
  | enhanced
  deriving DecidableEq, Repr

/-- How polarity and Weyl-point positions change along a sliding coordinate,
    computed for frozen lattice structures. The changes are given in order
    along the positive and the negative direction. The Weyl-separation trends
    are `TrendDirection` values taken as the displacement grows along that
    direction. -/
structure SlidingStructuralMap where
  /-- the material system. -/
  system : String
  /-- the sliding coordinate. -/
  coordinate : String
  /-- how polarity and Weyl points are obtained. -/
  method : String
  /-- the polarity changes along positive sliding, in order. -/
  polarityAlongPositiveSliding : List PolarityResponse
  /-- the polarity changes along negative sliding, in order. -/
  polarityAlongNegativeSliding : List PolarityResponse
  /-- the coordinate where the polarity vanishes, in amu^(1/2) Å. -/
  polarityVanishingCoordinate : Rat
  /-- the relative interlayer displacement there, in Å. -/
  polarityVanishingRelativeDisplacementAngstrom : Rat
  /-- the trend of the separation of oppositely chiral Weyl points along positive sliding. -/
  weylSeparationAlongPositiveSliding : TrendDirection
  /-- whether their relative positions interchange upon polarization reversal. -/
  weylPositionsInterchangedOnReversal : Bool
  /-- the trend of that separation along negative sliding. -/
  weylSeparationAlongNegativeSliding : TrendDirection
  /-- the coordinate of pairwise Weyl-point annihilation, in amu^(1/2) Å. -/
  weylAnnihilationCoordinate : Rat
  /-- the annihilation, as stated. -/
  weylAnnihilation : String
  /-- where it comes from. -/
  origin : String

/-- A fluence trend of an experimentally observed coherent-phonon amplitude,
    as reported from cited experiments. -/
structure ReportedAmplitudeFluenceTrend where
  /-- the quantity. -/
  quantity : String
  /-- the systems and experiments, as identified. -/
  systems : String
  /-- whether the amplitude decreases above a characteristic fluence. -/
  decreasesAboveCharacteristicFluence : Bool
  /-- whether this is stated to be contrary to linear-response expectations. -/
  contraryToLinearResponseExpectations : Bool
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- The stated level of agreement between a model trend and an experimental trend. -/
inductive AgreementKind where
  /-- qualitative agreement. -/
  | qualitative
  /-- quantitative agreement. -/
  | quantitative
  deriving DecidableEq, Repr

/-- A comparison of a computed fluence trend with an experimental one, as the
    paper states it. -/
structure ModelTrendComparison where
  /-- the computed quantity. -/
  modelQuantity : String
  /-- how the computed quantity is obtained. -/
  modelMethod : String
  /-- the experiment compared with. -/
  experiment : String
  /-- the conditions of the comparison. -/
  conditions : String
  /-- whether the computed quantity is stated to reproduce the experimental trend. -/
  reproducesTrend : Bool
  /-- the stated level of agreement. -/
  agreement : AgreementKind
  /-- where it comes from. -/
  origin : String

/-- the pump-pulse protocol of the paper's fluence series. -/
private def fluenceSeriesPulse : PumpPulseProtocol :=
  { photonEnergyEV := (1.55 : Rat)
    polarization := "x-polarized"
    envelope := "Gaussian"
    durationFs := (8.3 : Rat)
    fluenceMinMilliJoulePerSqCm := (0.04 : Rat)
    fluenceMaxMilliJoulePerSqCm := (4 : Rat)
    variedParameters := [PulseParameter.peakFieldAmplitude] }

/-- the sign of the simulated interlayer sliding displacement across the fluence series. -/
def Ra6014f9fec557d4b : Record FluenceDependentSign :=
  { value :=
      { quantity := "relative interlayer displacement Δy_diff of adjacent layers along y (antiparallel y-displacements); projection onto zone-centre phonon eigenvectors identifies the interlayer-sliding mode as the dominant excitation"
        system := "bulk Td-MoTe₂, simulated"
        pulse := fluenceSeriesPulse
        evaluatedAt := "at 0.5 ps"
        nonmonotonic := true
        signAtLowFluence := QuantitySign.positive
        signAboveReversal := QuantitySign.negative
        reversalFluenceApproxMilliJoulePerSqCm := some (1.8 : Rat)
        reversalLocation := "critical fluence F_c, where the displacement decreases toward zero before reversing sign at higher fluences"
        method := "computed: real-time time-dependent density-functional theory combined with molecular dynamics (rt-TDDFT-MD)"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the sign of the linear-coupling electronic driving force on the sliding mode across the fluence series. -/
def R6d2d86cce84e9236 : Record FluenceDependentSign :=
  { value :=
      { quantity := "electronic driving force on the sliding mode F_s^lin = minus the sum over states of the occupation change times the first-order electron–phonon coupling matrix element"
        system := "bulk Td-MoTe₂, simulated"
        pulse := fluenceSeriesPulse
        evaluatedAt := "occupations at the end of the pulse, t_0 = 40 fs"
        nonmonotonic := true
        signAtLowFluence := QuantitySign.positive
        signAboveReversal := QuantitySign.negative
        reversalFluenceApproxMilliJoulePerSqCm := none
        reversalLocation := "near the critical fluence F_c of the sliding displacement"
        method := "computed from rt-TDDFT occupation changes weighted by linear electron–phonon coupling matrix elements of the sliding mode"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the fluence scaling of the total absorbed energy. -/
def R349fd32124cb2e4d : Record FluenceScalingObservation :=
  { value :=
      { quantity := "total absorbed energy"
        system := "bulk Td-MoTe₂, simulated"
        pulse := fluenceSeriesPulse
        scaling := FluenceScaling.approximatelyLinear
        method := "computed with rt-TDDFT-MD across the fluence series (shown in the Supplemental Material)"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the energy-resolved decomposition of the linear-coupling driving force on the sliding mode. -/
def R0d35970d1399de6d : Record EnergyResolvedForceDecomposition :=
  { value :=
      { force := "linear-coupling electronic driving force on the sliding mode, summed over states in energy intervals"
        system := "bulk Td-MoTe₂, simulated"
        pulse := fluenceSeriesPulse
        exampleFluenceMilliJoulePerSqCm := (0.34 : Rat)
        singlePhotonWindowHalfWidthEV := (1.55 : Rat)
        carriersMainlyWithinWindowAtExample := true
        netSignAtExample := QuantitySign.positive
        negativeContributionsWithinWindowGrowWithFluence := true
        higherEnergyExcitationsEnhanceNegativeContributions := true
        positiveResponseGrowsWithFluence := true
        netDirectionEventuallyReverses := true
        occupationChangesExtendWellBeyondWindow := true
        statedReadingOfExtension := "the paper states that this points to nonlinear photoexcitation"
        method := "energy-resolved occupation changes at the end of the pulse from rt-TDDFT and their force contributions with linear electron–phonon coupling matrix elements"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the potential-energy surfaces evaluated with thermalized, energy-matched occupations. -/
def R62146ffbe068518c : Record ThermalizedOccupationTest :=
  { value :=
      { system := "bulk Td-MoTe₂, simulated"
        replacedOccupations := "initial nonthermal photoexcited occupations"
        replacementOccupations := "energy-matched Fermi–Dirac distributions characterized by an effective electronic temperature"
        minimumShiftDirectionReversesWithFluence := true
        reversalStatedSimilarToNonthermal := true
        characteristicShapeChanges := true
        transitionRegimeStatedSimilar := true
        exampleFluenceMilliJoulePerSqCm := (0.34 : Rat)
        effectiveElectronTemperatureApproxK := (4000 : Rat)
        barrierStronglyReducedAtExample := true
        method := "photoexcited potential-energy surfaces evaluated with the thermal occupations (Supplemental Material)"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- how photocarrier excitation reshapes the potential-energy surface along the sliding coordinate. -/
def Rcf55ece979dc0580 : Record PhotoexcitedPESReshaping :=
  { value :=
      { system := "bulk Td-MoTe₂, simulated"
        coordinate := "sliding normal coordinate Q_s"
        construction := "full Q_s-dependent surface from constrained DFT with the non-equilibrium electron occupations at the end of the pulse"
        shiftsMinimum := true
        reshapedThroughHigherOrderEPC := [PESFeature.curvature, PESFeature.asymmetry, PESFeature.barrierHeight]
        revealsBarrierCrossingTrajectories := true
        method := "constrained DFT surfaces; sliding coordinate propagated on the quasi-steady surface"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the photoexcited potential-energy surface at the intermediate fluence where polarity flipping becomes accessible. -/
def R8cae1e487f407902 : Record PhotoexcitedPESAtFluence :=
  { value :=
      { system := "bulk Td-MoTe₂, simulated"
        fluenceMilliJoulePerSqCm := some (0.34 : Rat)
        fluenceRegime := "initial regime of increasing fluence, below the critical fluence"
        minimumShift := some QuantitySign.positive
        polaritySwitchingAccessible := some true
        method := "constrained DFT surface with non-equilibrium occupations; sliding coordinate propagated on it"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the photoexcited potential-energy surface above the critical fluence. -/
def R9dac092215a91555 : Record PhotoexcitedPESAtFluence :=
  { value :=
      { system := "bulk Td-MoTe₂, simulated"
        fluenceMilliJoulePerSqCm := none
        fluenceRegime := "above the critical fluence"
        minimumShift := some QuantitySign.negative
        polaritySwitchingAccessible := none
        method := "constrained DFT surface with non-equilibrium occupations; sliding coordinate propagated on it"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the frozen-lattice map from the sliding coordinate to polarity and Weyl-point positions. -/
def R8e895e2b7e355422 : Record SlidingStructuralMap :=
  { value :=
      { system := "bulk Td-MoTe₂, frozen lattice structures"
        coordinate := "sliding normal coordinate Q_s, zero at the equilibrium T_dI phase"
        method := "polarity characterized by the relative unit-cell dipole moment Δu_z; Weyl-point positions calculated for representative frozen lattice structures"
        polarityAlongPositiveSliding := [PolarityResponse.suppressed, PolarityResponse.vanished, PolarityResponse.reversed]
        polarityAlongNegativeSliding := [PolarityResponse.enhanced]
        polarityVanishingCoordinate := (6 : Rat)
        polarityVanishingRelativeDisplacementAngstrom := (0.32 : Rat)
        weylSeparationAlongPositiveSliding := TrendDirection.decreasing
        weylPositionsInterchangedOnReversal := true
        weylSeparationAlongNegativeSliding := TrendDirection.increasing
        weylAnnihilationCoordinate := (-6 : Rat)
        weylAnnihilation := "pairwise annihilation at the Brillouin-zone boundary and a reduction from eight to four Weyl points"
        origin := "this paper" }
    intake := arXiv_2612_15039_intake }

/-- the experimentally observed decrease of the sliding amplitude above a characteristic fluence. -/
def Ra6d011573a4586ac : Record ReportedAmplitudeFluenceTrend :=
  { value :=
      { quantity := "coherent interlayer sliding amplitude"
        systems := "as reported in the cited works; the sentence does not assign materials to each citation"
        decreasesAboveCharacteristicFluence := true
        contraryToLinearResponseExpectations := true
        method := "experiment, as reported in the cited works"
        origin := "cited works: Horstmann2026, Zhang2019, Lafayette2026" }
    intake := arXiv_2612_15039_intake }

/-- the comparison of the computed time-averaged sliding distortion with the experimental trend in Td-MoTe₂. -/
def Rde157315b13ce2f6 : Record ModelTrendComparison :=
  { value :=
      { modelQuantity := "time-averaged sliding displacement Q_s,dyn* versus fluence"
        modelMethod := "sliding coordinate propagated on the quasi-steady photoexcited surface"
        experiment := "experimental trend measured in Td-MoTe₂ (Zhang2019)"
        conditions := "similar pumping conditions"
        reproducesTrend := true
        agreement := AgreementKind.qualitative
        origin := "this paper, against the cited experiment Zhang2019" }
    intake := arXiv_2612_15039_intake }

/-- Claim 1: we show that pump fluence alone can reverse coherent interlayer sliding in the polar Weyl semimetal $T_d$-MoTe$_2$

    Read as: across the simulated fluence series only the peak electric-field
    amplitude is varied. Photon energy, polarization, envelope and duration
    are held fixed. Over that series the interlayer sliding displacement is
    positive at low fluence and negative above the critical fluence. -/
theorem arXiv_2612_15039_claim_1 :
    Ra6014f9fec557d4b.value.pulse.variedParameters = [PulseParameter.peakFieldAmplitude] ∧
    Ra6014f9fec557d4b.value.signAtLowFluence = QuantitySign.positive ∧
    Ra6014f9fec557d4b.value.signAboveReversal = QuantitySign.negative := by
  decide +kernel

/-- Claim 2: Remarkably, the electronic driving force reverses even though the absorbed energy scales nearly linearly with fluence.

    Read as: the linear-coupling driving force on the sliding mode is
    nonmonotonic in fluence. It is positive at low fluence and negative above
    its reversal. The total absorbed energy is stated to be approximately
    linear in fluence. -/
theorem arXiv_2612_15039_claim_2 :
    R6d2d86cce84e9236.value.nonmonotonic = true ∧
    R6d2d86cce84e9236.value.signAtLowFluence = QuantitySign.positive ∧
    R6d2d86cce84e9236.value.signAboveReversal = QuantitySign.negative ∧
    R349fd32124cb2e4d.value.scaling = FluenceScaling.approximatelyLinear := by
  decide +kernel

/-- Claim 3: This behavior originates from nonlinear photocarrier redistribution among electronic states with oppositely signed electron-phonon couplings and persists for thermalized electronic distributions.

    Read as follows. The paper's stated basis is the displacive picture, in
    which the sign of the occupation-weighted coupling force sets the sliding
    direction. That force reverses sign. At low fluence its net value is
    positive. With growing fluence, negative contributions from other states
    grow within the single-photon window and are enhanced by higher-energy
    excitations. They compensate the growing positive part until the net
    direction reverses. The occupation changes extend well beyond the
    single-photon window, which the paper reads as nonlinear photoexcitation.
    With energy-matched thermal occupations, the direction of the
    potential-minimum shift still reverses with fluence, as in the nonthermal
    case. The sign of each state's coupling is not recorded separately. What
    is recorded is the energy-resolved force contributions of both signs. -/
theorem arXiv_2612_15039_claim_3 :
    R6d2d86cce84e9236.value.signAtLowFluence = QuantitySign.positive ∧
    R6d2d86cce84e9236.value.signAboveReversal = QuantitySign.negative ∧
    R0d35970d1399de6d.value.netSignAtExample = QuantitySign.positive ∧
    R0d35970d1399de6d.value.negativeContributionsWithinWindowGrowWithFluence = true ∧
    R0d35970d1399de6d.value.higherEnergyExcitationsEnhanceNegativeContributions = true ∧
    R0d35970d1399de6d.value.positiveResponseGrowsWithFluence = true ∧
    R0d35970d1399de6d.value.netDirectionEventuallyReverses = true ∧
    R0d35970d1399de6d.value.occupationChangesExtendWellBeyondWindow = true ∧
    R62146ffbe068518c.value.minimumShiftDirectionReversesWithFluence = true ∧
    R62146ffbe068518c.value.reversalStatedSimilarToNonthermal = true := by
  decide +kernel

/-- Claim 4: Higher-order electron-phonon coupling additionally reshapes the photoexcited potential-energy landscape, enabling one to explore distinct structural pathways toward polarity suppression, reversal, or enhancement, accompanied by Weyl-node evolution using femtosecond laser excitation.

    Read as follows. Photoexcitation shifts the surface minimum. Through the
    higher-order coupling terms it also reshapes the curvature, asymmetry and
    barrier height. The full surface reveals trajectories that include barrier
    crossing. Along positive sliding the polarity is suppressed, vanishes and
    reverses, while the Weyl-point separation decreases. Along negative
    sliding the polarity is enhanced, while the separation increases. The
    pulsed simulations select these paths. At low fluence the sliding is
    positive, and at the intermediate fluence the surface is shifted toward
    positive Q_s with polarity switching accessible. Above the critical fluence
    the surface is shifted toward negative Q_s and the sliding is negative.
    The pump pulse lasts the stated femtosecond duration. -/
theorem arXiv_2612_15039_claim_4 :
    Rcf55ece979dc0580.value.shiftsMinimum = true ∧
    Rcf55ece979dc0580.value.reshapedThroughHigherOrderEPC =
      [PESFeature.curvature, PESFeature.asymmetry, PESFeature.barrierHeight] ∧
    Rcf55ece979dc0580.value.revealsBarrierCrossingTrajectories = true ∧
    R8e895e2b7e355422.value.polarityAlongPositiveSliding =
      [PolarityResponse.suppressed, PolarityResponse.vanished, PolarityResponse.reversed] ∧
    R8e895e2b7e355422.value.polarityAlongNegativeSliding = [PolarityResponse.enhanced] ∧
    R8e895e2b7e355422.value.weylSeparationAlongPositiveSliding = TrendDirection.decreasing ∧
    R8e895e2b7e355422.value.weylSeparationAlongNegativeSliding = TrendDirection.increasing ∧
    Ra6014f9fec557d4b.value.signAtLowFluence = QuantitySign.positive ∧
    Ra6014f9fec557d4b.value.signAboveReversal = QuantitySign.negative ∧
    R8cae1e487f407902.value.minimumShift = some QuantitySign.positive ∧
    R8cae1e487f407902.value.polaritySwitchingAccessible = some true ∧
    R9dac092215a91555.value.minimumShift = some QuantitySign.negative ∧
    Ra6014f9fec557d4b.value.pulse.durationFs = (8.3 : Rat) := by
  decide +kernel

/-- Claim 5: Our results provide a microscopic explanation for the anomalous fluence-dependent suppression of coherent sliding observed experimentally and predict its reversal at higher fluences.

    Read as follows. The cited experiments report that the sliding amplitude
    decreases above a characteristic fluence, contrary to linear-response
    expectations. This is the paper's criterion for "anomalous". The computed
    time-averaged sliding distortion qualitatively reproduces the experimental
    trend in Td-MoTe₂. The simulations give positive sliding at low fluence and
    negative, reversed sliding above the critical fluence. -/
theorem arXiv_2612_15039_claim_5 :
    Ra6d011573a4586ac.value.decreasesAboveCharacteristicFluence = true ∧
    Ra6d011573a4586ac.value.contraryToLinearResponseExpectations = true ∧
    Rde157315b13ce2f6.value.reproducesTrend = true ∧
    Rde157315b13ce2f6.value.agreement = AgreementKind.qualitative ∧
    Ra6014f9fec557d4b.value.signAtLowFluence = QuantitySign.positive ∧
    Ra6014f9fec557d4b.value.signAboveReversal = QuantitySign.negative := by
  decide +kernel

end Organum
