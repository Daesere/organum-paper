import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_08789_intake : Intake :=
  { source := "sha256:86391207799d5eb39a3d81de79d2111f315f71a99277999d209dc397e0f14fb9", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- A lateral-shape class of flakes of a layered transition-metal dichalcogenide grown
    together on one substrate. It names a population class of flakes, not one flake. No
    library word names flake shape classes. -/
inductive TmdFlakeMorphology where
  /-- triangular flakes. -/
  | triangular
  /-- tricorn flakes. -/
  | tricorn
  /-- star-shaped flakes. -/
  | star
  deriving DecidableEq, Repr

/-- The geometric outline seen in a micrograph of a flake. Unlike `TmdFlakeMorphology`,
    which names a population class, this names the observed edge and arm features. -/
inductive FlakeOutline where
  /-- three approximately straight edges. -/
  | threeStraightEdges
  /-- three principal tips separated by concave edges. -/
  | threeTipsConcaveEdges
  /-- six arms extending from a common central region. -/
  | sixArmsFromCommonCenter
  deriving DecidableEq, Repr

/-- The outline shown by the flakes of each morphology class, as observed in microscopy. -/
structure MorphologyOutlineObservation where
  /-- how the outlines were observed. -/
  method : String
  /-- the outline shown by the flakes of each class. -/
  outline : TmdFlakeMorphology → FlakeOutline

/-- A composition statistic over a population of flakes of one morphology: a central value
    with the spread among the flakes. Unlike a single-flake reading, it summarizes several
    flakes of one class. -/
structure FlakePopulationComposition where
  /-- the morphology class of the population. -/
  morphology : TmdFlakeMorphology
  /-- the quantity measured. -/
  quantity : String
  /-- the unit of the central value and the spread. -/
  unit : String
  /-- how the quantity was measured. -/
  method : String
  /-- how many flakes and positions were sampled. -/
  sampling : String
  /-- the central value as reported. -/
  centralValue : Rat
  /-- the reported spread. -/
  spread : Rat
  /-- what the spread is. -/
  spreadKind : String
  /-- limitations the paper states for the value. -/
  caveat : String

/-- An element whose contribution to a calculated phonon density of states is projected out. -/
inductive PdosElement where
  /-- molybdenum. -/
  | Mo
  /-- vanadium. -/
  | V
  /-- sulfur. -/
  | S
  deriving DecidableEq, Repr

/-- A sublattice of a layered metal dichalcogenide: the metal sites or the chalcogen sites. -/
inductive DichalcogenideSublattice where
  /-- the transition-metal sites. -/
  | metal
  /-- the chalcogen (here sulfur) sites. -/
  | chalcogen
  deriving DecidableEq, Repr

/-- The sublattice an element occupies in a Mo-V-S dichalcogenide alloy. -/
def PdosElement.sublattice : PdosElement → DichalcogenideSublattice
  | .Mo => .metal
  | .V => .metal
  | .S => .chalcogen

/-- Whether a list of elements contains one on the given sublattice. -/
def involvesSublattice (es : List PdosElement) (s : DichalcogenideSublattice) : Bool :=
  es.any (fun e => decide (e.sublattice = s))

/-- A comparison of calculated element-projected phonon densities of states between model
    alloys of lower and higher V metal-site fraction. The fractions are kept as numerators
    over a common denominator, as the paper writes them. No library word covers it. -/
structure ProjectedPdosComparison where
  /-- the calculation method. -/
  method : String
  /-- the model structures. -/
  model : String
  /-- the common denominator of the V metal-site fractions of the models. -/
  vFractionDenominator : Nat
  /-- numerators of the lower V metal-site fractions compared. -/
  lowerVNumerators : List Nat
  /-- numerators of the higher V metal-site fractions compared. -/
  higherVNumerators : List Nat
  /-- elements whose projected density of states is reported as redistributed. -/
  redistributedProjections : List PdosElement
  /-- wavenumber bands where V contributions become more pronounced at higher V fraction. -/
  enhancedVBands : List (Rat × Rat)
  /-- unit of the bands. -/
  bandUnit : String

/-- A qualitative observation of which flake classes show an increased prominence of a
    Raman band, with the band's known disorder sensitivity and its provenance. -/
structure DisorderBandProminence where
  /-- the band. -/
  band : String
  /-- approximate band position. -/
  approxPosition : Rat
  /-- unit of the position. -/
  positionUnit : String
  /-- where the band's disorder sensitivity comes from. -/
  disorderSensitivity : String
  /-- measurement conditions. -/
  conditions : String
  /-- how observed. -/
  method : String
  /-- the classes in which the band is reported as increasingly prominent. -/
  increasedProminenceIn : List TmdFlakeMorphology

/-- Which flake classes show a pronounced in-plane Raman anisotropy in polarization-resolved
    Raman spectroscopy, as reported. -/
structure InPlaneRamanAnisotropyObservation where
  /-- measurement conditions. -/
  conditions : String
  /-- how observed. -/
  method : String
  /-- whether a pronounced in-plane Raman anisotropy is observed for each class. -/
  pronouncedIn : TmdFlakeMorphology → Bool

/-- A component of a fitted photoluminescence spectrum. -/
inductive PLEmissionComponent where
  /-- broad low-energy emission. -/
  | LX
  /-- A-exciton-related emission. -/
  | AX
  /-- B-exciton-related emission. -/
  | BX
  /-- trion-related emission. -/
  | TX
  deriving DecidableEq, Repr

/-- The fitted parameters of one component of a photoluminescence spectrum of one flake. -/
structure PLFitComponent where
  /-- the morphology of the flake. -/
  morphology : TmdFlakeMorphology
  /-- the component. -/
  component : PLEmissionComponent
  /-- peak energy, eV. -/
  peakEnergy : Rat
  /-- standard error of the peak energy, eV. -/
  peakEnergySE : Rat
  /-- full width at half maximum, meV. -/
  fwhm : Rat
  /-- standard error of the width, meV. -/
  fwhmSE : Rat
  /-- integrated area, arbitrary units times eV. -/
  area : Rat
  /-- standard error of the area, same unit. -/
  areaSE : Rat
  /-- units and uncertainty meaning. -/
  units : String
  /-- the fit model. -/
  fitModel : String
  /-- measurement conditions. -/
  conditions : String

/-- The effective low-energy photoluminescence tail energy of one flake: the inverse slope of a
    linear fit of the log of PL intensity over squared photon energy in a fixed window. It
    characterizes broadening of the emission profile and differs from an absorption-derived
    Urbach energy. -/
structure PLTailEnergy where
  /-- the morphology of the flake. -/
  morphology : TmdFlakeMorphology
  /-- the fitted tail energy. -/
  tailEnergy : Rat
  /-- its uncertainty. -/
  tailEnergySE : Rat
  /-- unit. -/
  unit : String
  /-- lower end of the fit window, eV. -/
  fitWindowLow : Rat
  /-- upper end of the fit window, eV. -/
  fitWindowHigh : Rat
  /-- how obtained. -/
  method : String
  /-- measurement conditions. -/
  conditions : String
  /-- limitations stated by the paper. -/
  caveat : String

/-- A kind of spatially resolved map of a flake region. -/
inductive SpatialMapKind where
  /-- AFM topography. -/
  | afmTopography
  /-- Raman map of the low-frequency intensity ratio. -/
  | ramanLowFrequencyRatio
  /-- KPFM contact-potential-difference map. -/
  | kpfmContactPotential
  deriving DecidableEq, Repr

/-- A qualitative, visually judged relation between the internal patterns of two maps. -/
inductive PatternRelation where
  /-- internal patterns closely resemble each other. -/
  | closelyResembling
  /-- regions of spatial contrast correspond between the maps. -/
  | spatiallyCorresponding
  deriving DecidableEq, Repr

/-- A reported visual comparison of the internal patterns of one map with other maps. -/
structure MapPatternComparison where
  /-- the map. -/
  map : SpatialMapKind
  /-- the maps it is compared with. -/
  comparedWith : List SpatialMapKind
  /-- the reported relation. -/
  relation : PatternRelation
  /-- what the map shows. -/
  quantity : String
  /-- which flakes. -/
  flakes : String
  /-- measurement conditions. -/
  conditions : String

/-- A reported geometric character of the internal patterns in a set of maps. -/
structure MapPatternGeometry where
  /-- the maps the patterns are in. -/
  maps : List SpatialMapKind
  /-- whether the patterns extend from the flake center towards its edges and tips. -/
  extendsFromCenterTowardEdgesAndTips : Bool
  /-- which flakes. -/
  flakes : String

/-- Outlines of the triangular, tricorn and star-shaped V-containing flakes. -/
def Rc397c41e9b6295a7 : Record MorphologyOutlineObservation :=
  { value :=
      { method := "optical microscopy of V-containing Mo-S flakes grown together on a single substrate"
        outline := (fun m => match m with
          | .triangular => .threeStraightEdges
          | .tricorn => .threeTipsConcaveEdges
          | .star => .sixArmsFromCommonCenter) }
    intake := arXiv_2612_08789_intake }

/-- EDX relative V content of the triangular flakes. -/
def R8468e5180ee1cad0 : Record FlakePopulationComposition :=
  { value :=
      { morphology := .triangular
        quantity := "relative V content, atomic fraction of V in the total metal content, V/(Mo+V)"
        unit := "at.%"
        method := "SEM energy-dispersive X-ray spectroscopy, point measurements averaged per flake"
        sampling := "eight flakes of this morphology, five positions averaged per flake"
        centralValue := 13.5
        spread := 3.0
        spreadKind := "standard deviation among the flakes of the group"
        caveat := "semi-quantitative; Mo L-alpha and S K-alpha overlap limits absolute composition; not interpreted as metal-site fraction" }
    intake := arXiv_2612_08789_intake }

/-- EDX relative V content of the tricorn flakes. -/
def R4b01fbe04907f97d : Record FlakePopulationComposition :=
  { value :=
      { morphology := .tricorn
        quantity := "relative V content, atomic fraction of V in the total metal content, V/(Mo+V)"
        unit := "at.%"
        method := "SEM energy-dispersive X-ray spectroscopy, point measurements averaged per flake"
        sampling := "eight flakes of this morphology, five positions averaged per flake"
        centralValue := 38.9
        spread := 4.3
        spreadKind := "standard deviation among the flakes of the group"
        caveat := "semi-quantitative; Mo L-alpha and S K-alpha overlap limits absolute composition; not interpreted as metal-site fraction" }
    intake := arXiv_2612_08789_intake }

/-- EDX relative V content of the star-shaped flakes. -/
def R992f1158b8e7cf24 : Record FlakePopulationComposition :=
  { value :=
      { morphology := .star
        quantity := "relative V content, atomic fraction of V in the total metal content, V/(Mo+V)"
        unit := "at.%"
        method := "SEM energy-dispersive X-ray spectroscopy, point measurements averaged per flake"
        sampling := "eight flakes of this morphology, five positions averaged per flake"
        centralValue := 60.9
        spread := 5.5
        spreadKind := "standard deviation among the flakes of the group"
        caveat := "semi-quantitative; Mo L-alpha and S K-alpha overlap limits absolute composition; not interpreted as metal-site fraction" }
    intake := arXiv_2612_08789_intake }

/-- Calculated element-projected phonon densities of states compared between lower and higher
    V fractions of the model alloys. -/
def Rad1215e97b809205 : Record ProjectedPdosComparison :=
  { value :=
      { method := "spin-polarized DFT+U phonon calculations of this paper"
        model := "monolayer Mo-V-S alloy special quasirandom structures with substitutional disorder on the metal sublattice"
        vFractionDenominator := 12
        lowerVNumerators := [2, 3]
        higherVNumerators := [9, 10]
        redistributedProjections := [.Mo, .S]
        enhancedVBands := [(330, 340), (380, 390)]
        bandUnit := "cm^-1" }
    intake := arXiv_2612_08789_intake }

/-- Prominence of the disorder-sensitive LA(M) Raman band across the flake classes. -/
def Rf463efba8f930122 : Record DisorderBandProminence :=
  { value :=
      { band := "LA(M), longitudinal acoustic branch near the M point of the Brillouin zone"
        approxPosition := 225
        positionUnit := "cm^-1"
        disorderSensitivity := "previously established as disorder-sensitive in monolayer material in cited work (Mignuzzi et al.)"
        conditions := "4 K, 532 nm excitation, representative flakes"
        method := "Raman spectroscopy"
        increasedProminenceIn := [.tricorn, .star] }
    intake := arXiv_2612_08789_intake }

/-- Which flake classes show a pronounced in-plane Raman anisotropy. -/
def Rb32e861a18f6aaa6 : Record InPlaneRamanAnisotropyObservation :=
  { value :=
      { conditions := "room temperature, 532 nm excitation, basal-plane backscattering"
        method := "polarization-resolved Raman spectroscopy in parallel and crossed configurations"
        pronouncedIn := (fun m => decide (m = .star)) }
    intake := arXiv_2612_08789_intake }

/-- Fitted A-exciton-related PL component of the triangular flake. -/
def R7c9579af4470b010 : Record PLFitComponent :=
  { value :=
      { morphology := .triangular, component := .AX
        peakEnergy := 1.8647, peakEnergySE := 0.0004
        fwhm := 104.2, fwhmSE := 1.2
        area := 259.79, areaSE := 4.64
        units := "energy eV, FWHM meV, area arb. units times eV; uncertainties one standard error of the fit"
        fitModel := "Gaussian components LX, AX, BX"
        conditions := "4 K, 488 nm excitation, representative flake" }
    intake := arXiv_2612_08789_intake }

/-- Fitted B-exciton-related PL component of the triangular flake. -/
def R62595d1a3cb22d10 : Record PLFitComponent :=
  { value :=
      { morphology := .triangular, component := .BX
        peakEnergy := 2.0123, peakEnergySE := 0.0009
        fwhm := 170.5, fwhmSE := 1.8
        area := 285.61, areaSE := 3.03
        units := "energy eV, FWHM meV, area arb. units times eV; uncertainties one standard error of the fit"
        fitModel := "Gaussian components LX, AX, BX"
        conditions := "4 K, 488 nm excitation, representative flake" }
    intake := arXiv_2612_08789_intake }

/-- Fitted A-exciton-related PL component of the tricorn flake. -/
def R5908596d99e75e39 : Record PLFitComponent :=
  { value :=
      { morphology := .tricorn, component := .AX
        peakEnergy := 1.8708, peakEnergySE := 0.0008
        fwhm := 91.4, fwhmSE := 2.9
        area := 34.94, areaSE := 2.83
        units := "energy eV, FWHM meV, area arb. units times eV; uncertainties one standard error of the fit"
        fitModel := "Gaussian components LX, AX, BX"
        conditions := "4 K, 488 nm excitation, representative flake" }
    intake := arXiv_2612_08789_intake }

/-- Fitted B-exciton-related PL component of the tricorn flake. -/
def R6369e4fd376411f6 : Record PLFitComponent :=
  { value :=
      { morphology := .tricorn, component := .BX
        peakEnergy := 2.0110, peakEnergySE := 0.0012
        fwhm := 159.1, fwhmSE := 2.5
        area := 66.12, areaSE := 1.11
        units := "energy eV, FWHM meV, area arb. units times eV; uncertainties one standard error of the fit"
        fitModel := "Gaussian components LX, AX, BX"
        conditions := "4 K, 488 nm excitation, representative flake" }
    intake := arXiv_2612_08789_intake }

/-- Fitted B-exciton-related PL component of the star-shaped flake. -/
def Re0e9288e39a20eee : Record PLFitComponent :=
  { value :=
      { morphology := .star, component := .BX
        peakEnergy := 1.9917, peakEnergySE := 0.0076
        fwhm := 213.8, fwhmSE := 12.5
        area := 25.98, areaSE := 2.16
        units := "energy eV, FWHM meV, area arb. units times eV; uncertainties one standard error of the fit"
        fitModel := "Gaussian components LX and BX only; no independently resolved AX component"
        conditions := "4 K, 488 nm excitation, representative flake" }
    intake := arXiv_2612_08789_intake }

/-- Effective PL tail energy of the triangular flake. -/
def R8771cf9f9f99b782 : Record PLTailEnergy :=
  { value :=
      { morphology := .triangular
        tailEnergy := 35.2, tailEnergySE := 1.1, unit := "meV"
        fitWindowLow := 1.65, fitWindowHigh := 1.70
        method := "inverse slope of a linear fit of the log of PL intensity over squared photon energy; uncertainty propagated from the standard error of the slope"
        conditions := "4 K, 488 nm excitation"
        caveat := "no thermal correction; emitting population temperature not determined; distinct from absorption-derived Urbach energy" }
    intake := arXiv_2612_08789_intake }

/-- Effective PL tail energy of the tricorn flake. -/
def Rb8b4e32079776a28 : Record PLTailEnergy :=
  { value :=
      { morphology := .tricorn
        tailEnergy := 73, tailEnergySE := 12, unit := "meV"
        fitWindowLow := 1.65, fitWindowHigh := 1.70
        method := "inverse slope of a linear fit of the log of PL intensity over squared photon energy; uncertainty propagated from the standard error of the slope"
        conditions := "4 K, 488 nm excitation"
        caveat := "no thermal correction; emitting population temperature not determined; distinct from absorption-derived Urbach energy" }
    intake := arXiv_2612_08789_intake }

/-- Effective PL tail energy of the star-shaped flake. -/
def Rd8ec6461bcc7767f : Record PLTailEnergy :=
  { value :=
      { morphology := .star
        tailEnergy := 69, tailEnergySE := 14, unit := "meV"
        fitWindowLow := 1.65, fitWindowHigh := 1.70
        method := "inverse slope of a linear fit of the log of PL intensity over squared photon energy; uncertainty propagated from the standard error of the slope"
        conditions := "4 K, 488 nm excitation"
        caveat := "no thermal correction; emitting population temperature not determined; distinct from absorption-derived Urbach energy" }
    intake := arXiv_2612_08789_intake }

/-- Raman intensity-ratio maps compared with AFM topography maps. -/
def Rc96d5bcbab552c3d : Record MapPatternComparison :=
  { value :=
      { map := .ramanLowFrequencyRatio
        comparedWith := [.afmTopography]
        relation := .closelyResembling
        quantity := "relative contribution of the low-frequency phonons, including disorder-activated modes, to the overall Raman response; not calibrated as local V concentration"
        flakes := "isolated triangular flake and a region of flakes of different morphologies; resemblance particularly in tricorn and star-shaped flakes"
        conditions := "room temperature, 532 nm excitation" }
    intake := arXiv_2612_08789_intake }

/-- KPFM contact-potential-difference maps compared with the topographic and Raman maps. -/
def R42dfdeb23c685e37 : Record MapPatternComparison :=
  { value :=
      { map := .kpfmContactPotential
        comparedWith := [.afmTopography, .ramanLowFrequencyRatio]
        relation := .spatiallyCorresponding
        quantity := "contact potential difference referenced to the minimum of each map"
        flakes := "isolated triangular flake and a region of flakes of different morphologies"
        conditions := "PeakForce KPFM, dual-pass, lift height 30 nm, ambient air, room temperature" }
    intake := arXiv_2612_08789_intake }

/-- Direction of the internal patterns in the AFM, Raman and KPFM maps. -/
def Rd88ab2e7d8a8ef1b : Record MapPatternGeometry :=
  { value :=
      { maps := [.afmTopography, .ramanLowFrequencyRatio, .kpfmContactPotential]
        extendsFromCenterTowardEdgesAndTips := true
        flakes := "mapped flakes; topographic variations weak in the isolated triangle, more pronounced in tricorn and star-shaped flakes" }
    intake := arXiv_2612_08789_intake }

/-- Claim 1: Here, we show that increasing V incorporation in MoS$_2$ is followed by a morphological evolution from triangular to tricorn and six-armed star-shaped flakes.

    Proved part: the EDX relative V content rises from the triangular to the tricorn to the
    star-shaped population, and the star-shaped flakes have six arms from a common center.
    not stated: followed by: the flakes were characterized after growth and the paper says their shapes cannot be assigned to successive stages of a single growth trajectory; it gives no test of temporal or causal order.
    not stated: evolution: the paper gives no test that one morphology develops into another; it only compares coexisting populations. -/
theorem arXiv_2612_08789_claim_1 :
    R8468e5180ee1cad0.value.morphology = .triangular ∧
    R4b01fbe04907f97d.value.morphology = .tricorn ∧
    R992f1158b8e7cf24.value.morphology = .star ∧
    R8468e5180ee1cad0.value.centralValue < R4b01fbe04907f97d.value.centralValue ∧
    R4b01fbe04907f97d.value.centralValue < R992f1158b8e7cf24.value.centralValue ∧
    Rc397c41e9b6295a7.value.outline .star = .sixArmsFromCommonCenter := by
  decide +kernel

/-- Claim 2: Combining Raman spectroscopy with density functional theory calculations, we observe a redistribution of phonon states involving both the metal and sulfur sublattices, followed by enhanced disorder-related scattering and the emergence of in-plane anisotropy.

    Proved part: the calculated projected densities of states reported as redistributed include
    an element on the metal sublattice (Mo) and one on the chalcogen sublattice (S); the
    disorder-sensitive LA(M) band is reported as increasingly prominent in tricorn and star flakes;
    a pronounced in-plane Raman anisotropy is absent in triangular and tricorn flakes and present
    in the star-shaped flake.
    not stated: followed by: the DFT model compositions are not assigned to the flake populations, so the paper gives no test of an order between the calculated redistribution and the measured effects. -/
theorem arXiv_2612_08789_claim_2 :
    involvesSublattice Rad1215e97b809205.value.redistributedProjections .metal = true ∧
    involvesSublattice Rad1215e97b809205.value.redistributedProjections .chalcogen = true ∧
    TmdFlakeMorphology.tricorn ∈ Rf463efba8f930122.value.increasedProminenceIn ∧
    TmdFlakeMorphology.star ∈ Rf463efba8f930122.value.increasedProminenceIn ∧
    Rb32e861a18f6aaa6.value.pronouncedIn .triangular = false ∧
    Rb32e861a18f6aaa6.value.pronouncedIn .tricorn = false ∧
    Rb32e861a18f6aaa6.value.pronouncedIn .star = true := by
  decide +kernel

/-- Claim 3: These structural modifications lead to strong quenching of excitonic emission and increasing energetic disorder, in agreement with a broader distribution of localized electronic states.

    Proved part: the fitted A-exciton area falls from the triangular to the tricorn flake, the
    fitted B-exciton area falls from triangular to tricorn to star, and the PL tail energy (the
    paper's measure of energetic disorder) is larger in the tricorn and in the star flake than in
    the triangular flake. The paper states the increase as from the triangle to both other
    flakes; the tricorn and star values themselves are close.
    not stated: strong: the paper gives no threshold for strong quenching of the excitonic components.
    not stated: lead to: the paper gives no test of causation between structural modifications and the optical changes; it reports co-occurrence.
    not stated: in agreement with a broader distribution of localized electronic states: the distribution of localized states is an interpretation; the paper measures no such distribution. -/
theorem arXiv_2612_08789_claim_3 :
    R7c9579af4470b010.value.component = .AX ∧ R7c9579af4470b010.value.morphology = .triangular ∧
    R5908596d99e75e39.value.component = .AX ∧ R5908596d99e75e39.value.morphology = .tricorn ∧
    R62595d1a3cb22d10.value.component = .BX ∧ R62595d1a3cb22d10.value.morphology = .triangular ∧
    R6369e4fd376411f6.value.component = .BX ∧ R6369e4fd376411f6.value.morphology = .tricorn ∧
    Re0e9288e39a20eee.value.component = .BX ∧ Re0e9288e39a20eee.value.morphology = .star ∧
    R5908596d99e75e39.value.area < R7c9579af4470b010.value.area ∧
    R6369e4fd376411f6.value.area < R62595d1a3cb22d10.value.area ∧
    Re0e9288e39a20eee.value.area < R6369e4fd376411f6.value.area ∧
    R8771cf9f9f99b782.value.tailEnergy < Rb8b4e32079776a28.value.tailEnergy ∧
    R8771cf9f9f99b782.value.tailEnergy < Rd8ec6461bcc7767f.value.tailEnergy := by
  decide +kernel

/-- Claim 4: Spatially resolved Raman spectroscopy and Kelvin probe force microscopy show directional variations in lattice dynamics and surface potential that correlate with topographic inhomogeneities observed by atomic force microscopy, suggesting preferential V incorporation along specific growth directions.

    Proved part: the Raman intensity-ratio maps closely resemble the AFM topography maps, the
    KPFM contact-potential maps correspond spatially to the topographic and Raman variations, and
    the internal patterns in these maps extend from the flake center towards edges and tips. The
    correspondence is the paper's visual one; no correlation coefficient is computed.
    not stated: suggesting preferential V incorporation along specific growth directions: the paper measures neither local V content in the maps (the Raman ratio is not calibrated as V concentration) nor growth directions; it is a hedged inference. -/
theorem arXiv_2612_08789_claim_4 :
    Rc96d5bcbab552c3d.value.map = .ramanLowFrequencyRatio ∧
    SpatialMapKind.afmTopography ∈ Rc96d5bcbab552c3d.value.comparedWith ∧
    Rc96d5bcbab552c3d.value.relation = .closelyResembling ∧
    R42dfdeb23c685e37.value.map = .kpfmContactPotential ∧
    SpatialMapKind.afmTopography ∈ R42dfdeb23c685e37.value.comparedWith ∧
    R42dfdeb23c685e37.value.relation = .spatiallyCorresponding ∧
    SpatialMapKind.ramanLowFrequencyRatio ∈ Rd88ab2e7d8a8ef1b.value.maps ∧
    SpatialMapKind.kpfmContactPotential ∈ Rd88ab2e7d8a8ef1b.value.maps ∧
    Rd88ab2e7d8a8ef1b.value.extendsFromCenterTowardEdgesAndTips = true := by
  decide +kernel

end Organum
