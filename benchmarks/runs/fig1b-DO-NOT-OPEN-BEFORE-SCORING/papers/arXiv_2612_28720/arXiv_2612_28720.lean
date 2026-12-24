import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_28720_intake : Intake :=
  { source := "sha256:cab85d36da7341a572ae58f4123a35c8cedfd20c199bf72a2eae2c99ab3adc01", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+9f37c28e6f9d", submitter := "organum-reader" }

/-- A number as a paper prints it. It has one of three forms: a `±` uncertainty,
an approximation sign (`≈`, "approximately") with no uncertainty, or a bare value
with neither. The unit is given by the field that holds the number. -/
inductive ReportedNumber where
  /-- `central ± uncertainty`. -/
  | plusMinus (central uncertainty : Rat)
  /-- `≈ central`, with no stated uncertainty. -/
  | approx (central : Rat)
  /-- `central` as printed, with no uncertainty and no approximation sign. -/
  | bare (central : Rat)

/-- The central value of a reported number. -/
def ReportedNumber.central : ReportedNumber → Rat
  | .plusMinus c _ => c
  | .approx c => c
  | .bare c => c

/-- The lower end of the stated `±` interval. It is unknown when no uncertainty is stated. -/
def ReportedNumber.lowerEnd : ReportedNumber → Option Rat
  | .plusMinus c u => some (c - u)
  | _ => none

/-- The upper end of the stated `±` interval. It is unknown when no uncertainty is stated. -/
def ReportedNumber.upperEnd : ReportedNumber → Option Rat
  | .plusMinus c u => some (c + u)
  | _ => none

/-- `a` lies above `b` beyond the stated uncertainties of both, meaning their `±`
intervals do not overlap. It is false when either number has no stated uncertainty. -/
def ReportedNumber.clearlyAbove (a b : ReportedNumber) : Bool :=
  match a.lowerEnd, b.upperEnd with
  | some l, some h => decide (h < l)
  | _, _ => false

/-- The lower end of the stated `±` interval is positive. It is false when no
uncertainty is stated. -/
def ReportedNumber.clearlyPositive (a : ReportedNumber) : Bool :=
  match a.lowerEnd with
  | some l => decide (0 < l)
  | none => false

/-- Two `±` numbers agree "within experimental uncertainty": their difference is
at most the sum of their uncertainties, so the intervals overlap. It is false when
either number has no stated uncertainty. -/
def ReportedNumber.agreeWithinUncertainty (a b : ReportedNumber) : Bool :=
  match a, b with
  | .plusMinus x u, .plusMinus y v => decide (x - y ≤ u + v) && decide (y - x ≤ u + v)
  | _, _ => false

/-- An optional reported number is stated and has a positive central value. -/
def positiveIfStated : Option ReportedNumber → Bool
  | some v => decide (0 < v.central)
  | none => false

/-- A surface on which benzene adsorption or motion is reported, either in this
paper or in work it cites. -/
inductive TwoDLayerSurface where
  /-- exfoliated graphite. -/
  | graphite
  /-- a monolayer of graphene grown on a Ni(111) crystal. -/
  | grapheneOnNickel
  /-- a monolayer of hexagonal boron nitride grown on a Ni(111) crystal. -/
  | hBNOnNickel
  deriving DecidableEq

/-- A two-dimensional layer, considered either free-standing or on a support. -/
inductive TwoDLayer where
  /-- graphene. -/
  | graphene
  /-- hexagonal boron nitride. -/
  | hexagonalBoronNitride
  deriving DecidableEq

/-- Where a reported value comes from. -/
inductive ReportOrigin where
  /-- measured or computed in the paper itself. -/
  | thisPaper
  /-- taken from cited work, identified by the paper's citation keys. -/
  | cited (keys : List String)

/-- A commensurate overlayer `(√n × √n)Rθ°`, with `n` and the rotation `θ`
written in whole degrees as the paper prints them. -/
structure RootRotatedOverlayer where
  /-- `n` in `√n`. -/
  rootOf : Nat
  /-- rotation angle in degrees. -/
  rotationDeg : Nat
  deriving DecidableEq

/-- A reported ordered overlayer of an adsorbate on a surface. -/
structure OverlayerStructureReport where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- nominal coverage in monolayers (ML), if stated. -/
  coverageML : Option ReportedNumber
  /-- how the structure was determined, if stated. -/
  method : Option String
  /-- the overlayer structure. -/
  overlayer : RootRotatedOverlayer
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- The shape of a quasi-elastic dephasing rate `α` as a function of the parallel
momentum transfer `ΔK`. -/
inductive DephasingRateShape where
  /-- α follows an approximately parabolic dependence, `α = D ΔK²`. -/
  | approxParabolic
  /-- α varies oscillatorily with ΔK. -/
  | oscillatory
  deriving DecidableEq

/-- A mechanism of lateral surface diffusion. -/
inductive SurfaceDiffusionMechanism where
  /-- continuous (Brownian) diffusion. -/
  | continuousBrownian
  /-- thermally activated jumps between discrete adsorption sites. -/
  | thermallyActivatedJump
  deriving DecidableEq

/-- The mechanism a shape of `α(ΔK)` is characteristic of, by the paper's stated
criterion. An "approximately parabolic dependence" indicates continuous Brownian
diffusion. An oscillatory dependence is "characteristic of thermally activated
jumps between discrete adsorption sites". -/
def DephasingRateShape.characteristicMechanism : DephasingRateShape → SurfaceDiffusionMechanism
  | .approxParabolic => .continuousBrownian
  | .oscillatory => .thermallyActivatedJump

/-- A reported shape of the dephasing rate `α(ΔK)` for an adsorbate on a surface. -/
structure DephasingShapeReport where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- nominal coverage in ML, if stated. -/
  coverageML : Option ReportedNumber
  /-- measurement technique, if stated. -/
  method : Option String
  /-- which decay rate of the measured signal is meant, if stated. -/
  rateDefinition : Option String
  /-- the reported shape. -/
  shape : DephasingRateShape
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- An apparent activation energy from an Arrhenius fit `α(T) = α₀ exp(−Eₐ/k_B T)`
of HeSE dephasing rates. -/
structure ArrheniusActivationReport where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- nominal coverage in ML. -/
  coverageML : Option ReportedNumber
  /-- parallel momentum transfer of the measurement in Å⁻¹. It is unknown when the passage does not give it. -/
  momentumTransferPerAngstrom : Option Rat
  /-- the apparent activation energy Eₐ in meV. -/
  activationEnergy_meV : ReportedNumber
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- A Chudley–Elliott fit of dephasing rates with jumps to the first three
neighbour-site shells. It gives the jump probabilities `p₁, p₂, p₃` in percent, the mean
residence time `τ` in ns, and an optional momentum-independent offset `C` in ns⁻¹. -/
structure ChudleyElliottThreeShellFit where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- nominal coverage in ML. -/
  coverageML : Option ReportedNumber
  /-- which dephasing rates were fitted. -/
  fittedRates : String
  /-- first-shell jump probability (%). -/
  p1Percent : ReportedNumber
  /-- second-shell jump probability (%). -/
  p2Percent : ReportedNumber
  /-- third-shell jump probability (%). -/
  p3Percent : ReportedNumber
  /-- mean residence time τ (ns). -/
  residenceTime_ns : ReportedNumber
  /-- momentum-independent offset `C` (ns⁻¹) as ΔK → 0, if stated. -/
  offsetC_perNs : Option ReportedNumber
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- How de Gennes narrowing appears in a measured coherent dephasing rate `α(ΔK)`,
in the paper's wording. -/
inductive DeGennesNarrowingAppearance where
  /-- a "pronounced peak--dip structure". -/
  | pronouncedPeakDip
  /-- a "much weaker indication of de Gennes narrowing". -/
  | weakIndication
  deriving DecidableEq

/-- A reported appearance of de Gennes narrowing for an adsorbate on a surface. -/
structure DeGennesReport where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- nominal coverage in ML, if stated. -/
  coverageML : Option ReportedNumber
  /-- how the feature appears. -/
  appearance : DeGennesNarrowingAppearance
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- How the de Gennes narrowing feature in `α(ΔK)` changes across a series of
increasing coverages. -/
structure CorrelationFeatureCoverageSeries where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- the nominal coverages measured, in ML, in increasing order. -/
  coveragesML : List ReportedNumber
  /-- the feature becomes more pronounced as coverage increases. -/
  prominenceIncreases : Bool
  /-- the feature shifts towards larger ΔK as coverage increases. -/
  shiftsToLargerMomentumTransfer : Bool
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- The paper's criterion for repulsive intermolecular interactions. The feature's
increasing prominence and its shift towards higher momentum transfer with
increasing coverage are evidence of repulsion. -/
def CorrelationFeatureCoverageSeries.evidencesRepulsion (s : CorrelationFeatureCoverageSeries) : Bool :=
  s.prominenceIncreases && s.shiftsToLargerMomentumTransfer

/-- A reported directional dependence of molecular motion, in the paper's wording. -/
inductive DirectionalDependence where
  /-- a "pronounced directional dependence" (anisotropy). -/
  | pronounced
  /-- no directional dependence reported. -/
  | notReported
  deriving DecidableEq

/-- A reported directional dependence of an adsorbate's motion on a surface. -/
structure DirectionalDependenceReport where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the surface. -/
  surface : TwoDLayerSurface
  /-- how it was obtained. -/
  method : String
  /-- what was reported. -/
  appearance : DirectionalDependence
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- The size of one quantity relative to another, as a paper words it without
printing a number. -/
inductive WordedRatio where
  /-- "approximately an order of magnitude larger". -/
  | aboutAnOrderOfMagnitudeLarger
  /-- larger, with no size given. -/
  | larger
  /-- smaller, with no size given. -/
  | smaller
  deriving DecidableEq

/-- A computed friction coefficient of an adsorbate on a 2D layer supported on
Ni(111), compared with the same layer free-standing. -/
structure SupportedVsFreeStandingFriction where
  /-- the adsorbed molecule. -/
  adsorbate : String
  /-- the 2D layer. -/
  layer : TwoDLayer
  /-- the computed quantity. -/
  quantity : String
  /-- how it was computed. -/
  method : String
  /-- simulation temperature (K). -/
  temperatureK : Rat
  /-- independent replicas per surface. -/
  replicasPerSurface : Nat
  /-- the Ni(111)-supported value relative to the free-standing value. -/
  supportedRelativeToFreeStanding : WordedRatio
  /-- where the report comes from. -/
  origin : ReportOrigin

/-- Benzene overlayer on exfoliated graphite, from cited work. -/
def Rd54ec9365699c7e0 : Record OverlayerStructureReport :=
  { value := { adsorbate := "benzene", surface := .graphite, coverageML := none,
               method := none, overlayer := { rootOf := 7, rotationDeg := 19 },
               origin := .cited ["Bahn2014"] },
    intake := arXiv_2612_28720_intake }

/-- Benzene overlayer on graphene/Ni(111), observed by helium diffraction. -/
def R5af86c69e27852cc : Record OverlayerStructureReport :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coverageML := some (.bare 1),
               method := some "one-dimensional and two-dimensional helium diffraction scans",
               overlayer := { rootOf := 7, rotationDeg := 19 },
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Benzene overlayer on h-BN/Ni(111), observed by helium diffraction. -/
def R3da6a86baa8ef9ee : Record OverlayerStructureReport :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               coverageML := some (.bare 1),
               method := some "one-dimensional and two-dimensional helium diffraction scans",
               overlayer := { rootOf := 7, rotationDeg := 19 },
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Shape of α(ΔK) for benzene on graphite, from cited work. -/
def R45dc39a122de7753 : Record DephasingShapeReport :=
  { value := { adsorbate := "benzene", surface := .graphite, coverageML := none,
               method := some "helium and neutron scattering linewidth broadening measurements",
               rateDefinition := none, shape := .approxParabolic,
               origin := .cited ["Hedgeland2009", "CalvoAlmazan2014"] },
    intake := arXiv_2612_28720_intake }

/-- Shape of α(ΔK) for benzene on graphene/Ni(111), measured by HeSE. -/
def Rfb13067534b5bbe3 : Record DephasingShapeReport :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coverageML := some (.approx 0.2),
               method := some "helium spin-echo (HeSE) spectroscopy",
               rateDefinition := some "decay rate of the slower ISF component; an additional fast component within the first approximately 45 ps is not used",
               shape := .oscillatory, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Shape of α(ΔK) for benzene on h-BN/Ni(111), measured by HeSE. -/
def R9c99e20b6c8562bd : Record DephasingShapeReport :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               coverageML := some (.approx 0.2),
               method := some "helium spin-echo (HeSE) spectroscopy",
               rateDefinition := some "decay rate of a single exponential describing the measured ISF decay",
               shape := .oscillatory, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Apparent activation energy for benzene on graphene/Ni(111). -/
def R80fa04e47c3d6d30 : Record ArrheniusActivationReport :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coverageML := some (.approx 0.2), momentumTransferPerAngstrom := none,
               activationEnergy_meV := .plusMinus 27 4, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Apparent activation energy for benzene on h-BN/Ni(111). -/
def Rbb519bb0d4607c08 : Record ArrheniusActivationReport :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               coverageML := some (.approx 0.2), momentumTransferPerAngstrom := none,
               activationEnergy_meV := .plusMinus 29 3, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Chudley–Elliott fit for benzene on graphene/Ni(111). -/
def Rbc8140cfb31f5ddc : Record ChudleyElliottThreeShellFit :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coverageML := some (.approx 0.2),
               fittedRates := "incoherent dephasing rates, obtained from the measured coherent HeSE rates by removing the contribution of intermolecular correlations",
               p1Percent := .plusMinus 64 6, p2Percent := .plusMinus 24 8,
               p3Percent := .plusMinus 12 10, residenceTime_ns := .bare 0.13,
               offsetC_perNs := none, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Chudley–Elliott fit for benzene on h-BN/Ni(111). -/
def R6f301a268ed488e9 : Record ChudleyElliottThreeShellFit :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               coverageML := some (.approx 0.2),
               fittedRates := "measured HeSE dephasing rates",
               p1Percent := .plusMinus 66 13, p2Percent := .approx 0,
               p3Percent := .plusMinus 34 11, residenceTime_ns := .bare 0.16,
               offsetC_perNs := some (.approx 4), origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- de Gennes narrowing for benzene on graphene/Ni(111). -/
def Rb8b8ba796b21d6b3 : Record DeGennesReport :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coverageML := some (.approx 0.2), appearance := .pronouncedPeakDip,
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- de Gennes narrowing for benzene on h-BN/Ni(111). -/
def R2aa975a387f091da : Record DeGennesReport :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               coverageML := some (.approx 0.2), appearance := .weakIndication,
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Coverage dependence of the de Gennes feature for benzene on graphene/Ni(111). -/
def R2fc3503a2056081c : Record CorrelationFeatureCoverageSeries :=
  { value := { adsorbate := "benzene", surface := .grapheneOnNickel,
               coveragesML := [.approx 0.1, .approx 0.2, .approx 0.6],
               prominenceIncreases := true, shiftsToLargerMomentumTransfer := true,
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Directional dependence of benzene motion on h-BN/Ni(111). -/
def R0df2f9a27bcc6e97 : Record DirectionalDependenceReport :=
  { value := { adsorbate := "benzene", surface := .hBNOnNickel,
               method := "HeSE measurements analysed with the Chudley--Elliott model",
               appearance := .pronounced, origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Friction of benzene on graphene: Ni(111)-supported compared with free-standing. -/
def R31e83bd8b8bcd173 : Record SupportedVsFreeStandingFriction :=
  { value := { adsorbate := "benzene", layer := .graphene,
               quantity := "area-normalised lateral friction coefficient of one benzene molecule",
               method := "equilibrium Green--Kubo calculations from molecular dynamics with a fine-tuned MACE potential",
               temperatureK := 200, replicasPerSurface := 20,
               supportedRelativeToFreeStanding := .aboutAnOrderOfMagnitudeLarger,
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Friction of benzene on h-BN: Ni(111)-supported compared with free-standing. -/
def R518a534b31282eeb : Record SupportedVsFreeStandingFriction :=
  { value := { adsorbate := "benzene", layer := .hexagonalBoronNitride,
               quantity := "area-normalised lateral friction coefficient of one benzene molecule",
               method := "equilibrium Green--Kubo calculations from molecular dynamics with a fine-tuned MACE potential",
               temperatureK := 200, replicasPerSurface := 20,
               supportedRelativeToFreeStanding := .aboutAnOrderOfMagnitudeLarger,
               origin := .thisPaper },
    intake := arXiv_2612_28720_intake }

/-- Claim 1: Despite forming the same commensurate molecular overlayer as on graphite, both supported interfaces exhibit thermally activated jump diffusion, in contrast to the previously established continuous Brownian motion on graphite.

The mechanism is read from the shape of α(ΔK) by the paper's stated criterion. -/
theorem arXiv_2612_28720_claim_1 :
    R5af86c69e27852cc.value.overlayer = Rd54ec9365699c7e0.value.overlayer ∧
    R3da6a86baa8ef9ee.value.overlayer = Rd54ec9365699c7e0.value.overlayer ∧
    Rfb13067534b5bbe3.value.shape.characteristicMechanism = SurfaceDiffusionMechanism.thermallyActivatedJump ∧
    R9c99e20b6c8562bd.value.shape.characteristicMechanism = SurfaceDiffusionMechanism.thermallyActivatedJump ∧
    R45dc39a122de7753.value.shape.characteristicMechanism = SurfaceDiffusionMechanism.continuousBrownian := by
  decide +kernel

/-- Claim 2: Moreover, despite nearly identical activation barriers, the two supported 2D materials display contrasting microscopic dynamics, revealing differences in diffusion pathways and intermolecular correlations.

"Nearly identical" uses the paper's test: agreement within experimental uncertainty.
The difference in pathways is that the third-shell jump probabilities differ beyond
their uncertainties. The difference in correlations is that de Gennes narrowing
appears differently on the two surfaces. -/
theorem arXiv_2612_28720_claim_2 :
    R80fa04e47c3d6d30.value.activationEnergy_meV.agreeWithinUncertainty
        Rbb519bb0d4607c08.value.activationEnergy_meV = true ∧
    R6f301a268ed488e9.value.p3Percent.clearlyAbove Rbc8140cfb31f5ddc.value.p3Percent = true ∧
    Rb8b8ba796b21d6b3.value.appearance ≠ R2aa975a387f091da.value.appearance := by
  decide +kernel

/-- Claim 3: On graphene, diffusion is dominated by short-range hopping and pronounced collective correlations associated with repulsive intermolecular interactions, whereas h-BN supports anisotropic motion, longer-range jumps and an additional confined-motion component.

On graphene, "dominated by short-range hopping" means the first-shell probability
exceeds the second- and third-shell probabilities beyond their uncertainties.
Repulsion uses the paper's coverage-series criterion. On h-BN, the third-shell
probability is positive beyond its uncertainty. The confined-motion component uses
the paper's criterion of a finite offset C as ΔK → 0. -/
theorem arXiv_2612_28720_claim_3 :
    Rbc8140cfb31f5ddc.value.p1Percent.clearlyAbove Rbc8140cfb31f5ddc.value.p2Percent = true ∧
    Rbc8140cfb31f5ddc.value.p1Percent.clearlyAbove Rbc8140cfb31f5ddc.value.p3Percent = true ∧
    Rb8b8ba796b21d6b3.value.appearance = DeGennesNarrowingAppearance.pronouncedPeakDip ∧
    R2fc3503a2056081c.value.evidencesRepulsion = true ∧
    R0df2f9a27bcc6e97.value.appearance = DirectionalDependence.pronounced ∧
    R6f301a268ed488e9.value.p3Percent.clearlyPositive = true ∧
    positiveIfStated R6f301a268ed488e9.value.offsetC_perNs = true := by
  decide +kernel

/-- Claim 4: Calculations further reveal a substantial influence of the supporting Ni substrate on molecular friction.

For both layers, the computed friction on the Ni(111)-supported layer is reported as
about an order of magnitude larger than on the free-standing layer.
not stated: substantial: the paper gives no threshold for a substantial influence on friction; it only words the ratio as about an order of magnitude. -/
theorem arXiv_2612_28720_claim_4 :
    R31e83bd8b8bcd173.value.supportedRelativeToFreeStanding = WordedRatio.aboutAnOrderOfMagnitudeLarger ∧
    R518a534b31282eeb.value.supportedRelativeToFreeStanding = WordedRatio.aboutAnOrderOfMagnitudeLarger := by
  decide +kernel

end Organum
