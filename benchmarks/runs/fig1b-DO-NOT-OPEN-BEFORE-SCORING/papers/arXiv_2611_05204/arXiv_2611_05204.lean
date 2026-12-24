import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_05204_intake : Intake :=
  { source := "sha256:2b1970ba2dab02bc9c28d4679deb32caa3f08cf5e5e44ea6cdd6a909f23de969", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- A range that a paper states as the typical spread of a quantity over a set of
    runs or events ("typically lasts between `lower` and `upper` `unit`"). It is a
    summary stated by the authors, not a measured minimum and maximum. -/
structure StatedTypicalRange where
  /-- the quantity the range is about -/
  quantity    : String
  /-- the runs or events the range summarises -/
  population  : String
  /-- lower end of the stated typical range -/
  lower       : Rat
  /-- upper end of the stated typical range -/
  upper       : Rat
  /-- unit of `lower` and `upper` -/
  unit        : String
  /-- whether the paper qualifies the range as approximate -/
  approximate : Bool
  /-- what the paper says the value depends on -/
  dependsOn   : List String
  /-- how the values were obtained -/
  obtainedBy  : String
  /-- where the value comes from -/
  source      : String

/-- The three dust density morphologies of the exocomet transit models: a narrow
    tail (after a fragment of 73P), a fan-shaped coma with broad tail (after 29P),
    and a spherically symmetric tail-free cloud (after 17P/Holmes in outburst). -/
inductive ExocometDustMorphology where
  /-- compact coma with a long, narrow dust tail -/
  | narrowTail
  /-- dense coma in a diffuse envelope extending preferentially to one side -/
  | fanTail
  /-- spherically symmetric two-Gaussian dust cloud without a tail -/
  | tailFree
  deriving DecidableEq, Repr

/-- The three grain-size distributions of the exocomet models (power law with
    q = 3.5). The paper describes them as the intervals 0.1–0.3 μm, 0.3–1.0 μm and
    1.0–3.0 μm, while its figures label them 200 nm, 650 nm and 2 μm; this word
    names the three cases without choosing between the two labellings. -/
inductive ExocometGrainSizeCase where
  /-- the smallest-grain case (0.1–0.3 μm interval; labelled 200 nm in figures) -/
  | small
  /-- the intermediate case (0.3–1.0 μm interval; labelled 650 nm in figures) -/
  | medium
  /-- the largest-grain case (1.0–3.0 μm interval; labelled 2 μm in figures) -/
  | large
  deriving DecidableEq, Repr

/-- The four homogeneous dust materials of the exocomet models. -/
inductive HomogeneousDustMaterial where
  /-- amorphous carbon (Zubko et al. optical constants) -/
  | amorphousCarbon
  /-- graphite (Draine optical constants) -/
  | graphite
  /-- amorphous olivine, 50% Mg -/
  | amorphousOlivine
  /-- amorphous pyroxene, 70% Mg -/
  | amorphousPyroxene
  deriving DecidableEq, Repr

/-- Chromatic observables of a dusty transit used to compare dust models. -/
inductive ChromaticTransitDiagnostic where
  /-- the relation between colour difference (band minus reference band) and
      brightness change in the reference band during the transit -/
  | colourExtinctionRelation
  /-- the slope of a linear fit to that relation, as a function of band central
      wavelength -/
  | colourSlopeVersusWavelength
  deriving DecidableEq, Repr

/-- A reported grouping of model dust materials by the similarity of a chromatic
    diagnostic, with the configurations over which the authors report that the
    materials within each group behave similarly and that the groups are
    distinguishable. The judgements are the authors' as reported; `criterion`
    holds the test they state, if any. -/
structure DustMaterialGroupingFinding where
  /-- band the colours are taken relative to -/
  referenceBand : String
  /-- diagnostics the grouping is read from -/
  basis : List ChromaticTransitDiagnostic
  /-- first reported group -/
  groupA : List HomogeneousDustMaterial
  /-- second reported group -/
  groupB : List HomogeneousDustMaterial
  /-- configurations for which within-group behaviour is reported similar -/
  reportedSimilarWithinGroups : ExocometDustMorphology → ExocometGrainSizeCase → Bool
  /-- configurations for which the two groups are reported distinguishable -/
  reportedGroupsDistinguishable : ExocometDustMorphology → ExocometGrainSizeCase → Bool
  /-- the quantitative criterion for "similar"/"distinguishable", if stated -/
  criterion : Option String
  /-- how the finding was obtained -/
  obtainedBy : String
  /-- where it comes from -/
  source : String

/-- Direction of a reported effect of an operation on a quantity. -/
inductive EffectDirection where
  /-- the quantity becomes larger -/
  | increases
  /-- the quantity becomes smaller -/
  | decreases
  deriving DecidableEq, Repr

/-- A reported qualitative effect of a data-processing operation on a quantity,
    with its stated trade-off; no magnitude of the effect is given. -/
structure ReportedMethodEffect where
  /-- the operation -/
  operation : String
  /-- the quantity affected -/
  quantity : String
  /-- the direction of the effect -/
  direction : EffectDirection
  /-- what is given up, if stated -/
  tradeOff : Option String
  /-- how the effect is established -/
  obtainedBy : String
  /-- where it comes from -/
  source : String

/-- A reported example of the significance a transit-like dimming of a given
    amplitude reaches, with the integration time and bands as the paper words them. -/
structure ReportedDetectionSignificance where
  /-- lower end of the dimming amplitude -/
  signalLower : Rat
  /-- upper end of the dimming amplitude -/
  signalUpper : Rat
  /-- unit of the amplitude -/
  signalUnit : String
  /-- significance reached -/
  significance : Rat
  /-- unit of the significance -/
  significanceUnit : String
  /-- whether the significance is stated as approximate -/
  approximate : Bool
  /-- integration time, as the paper words it -/
  integrationTime : String
  /-- bands in which it holds, as the paper words it -/
  bands : String
  /-- the source SED used, if stated with the value -/
  targetSED : Option String
  /-- how it was obtained -/
  obtainedBy : String
  /-- where it comes from -/
  source : String

/-- Spectral regimes of an instrument's coverage. -/
inductive SpectralRegime where
  /-- visible light -/
  | visible
  /-- infrared -/
  | infrared
  deriving DecidableEq, Repr

/-- The wavelength coverage of an instrument as stated, and whether the regimes
    are measured simultaneously. -/
structure InstrumentSpectralCoverage where
  /-- the instrument or mission -/
  instrument : String
  /-- whether the regimes are measured at the same time -/
  simultaneous : Bool
  /-- the regimes covered -/
  regimes : List SpectralRegime
  /-- short-wavelength end -/
  lowerWavelength : Rat
  /-- long-wavelength end -/
  upperWavelength : Rat
  /-- wavelength unit -/
  unit : String
  /-- whether the ends are stated as approximate -/
  approximate : Bool
  /-- where it comes from -/
  source : String

/-- Typical duration of the modelled exocomet transit events. -/
def R274cbfd32eb5c0c1 : Record StatedTypicalRange :=
  { value :=
      { quantity := "duration of the modelled exocomet transit events"
        population := "radiative-transfer exocomet transit models of this paper (narrow-tail, fan-tail and tail-free dust morphologies; solar-like star; edge-on central transit on a circular orbit)"
        lower := 1
        upper := 2
        unit := "day"
        approximate := true
        dependsOn := ["exocomet morphology", "viewing geometry"]
        obtainedBy := "radiative-transfer simulations, optical-depth maps convolved with the limb-darkened stellar disk"
        source := "this paper" }
    intake := arXiv_2611_05204_intake }

/-- Typical relative magnitude variation of the modelled exocomet transit events. -/
def R041179f5acbefaa5 : Record StatedTypicalRange :=
  { value :=
      { quantity := "relative magnitude variation of the modelled exocomet transit events"
        population := "radiative-transfer exocomet transit models of this paper (narrow-tail, fan-tail and tail-free dust morphologies; solar-like star; edge-on central transit on a circular orbit)"
        lower := 2
        upper := 3
        unit := "mmag"
        approximate := true
        dependsOn := []
        obtainedBy := "radiative-transfer simulations, optical-depth maps convolved with the limb-darkened stellar disk"
        source := "this paper" }
    intake := arXiv_2611_05204_intake }

/-- The authors' grouping of the four dust materials from the colour slopes
    relative to VISPhot, over all morphologies and grain sizes modelled. -/
def R513df335dddd0a91 : Record DustMaterialGroupingFinding :=
  { value :=
      { referenceBand := "VISPhot"
        basis := [ChromaticTransitDiagnostic.colourExtinctionRelation,
                  ChromaticTransitDiagnostic.colourSlopeVersusWavelength]
        groupA := [HomogeneousDustMaterial.amorphousCarbon, HomogeneousDustMaterial.graphite]
        groupB := [HomogeneousDustMaterial.amorphousOlivine, HomogeneousDustMaterial.amorphousPyroxene]
        reportedSimilarWithinGroups := fun _ _ => true
        reportedGroupsDistinguishable := fun _ _ => true
        criterion := none
        obtainedBy := "linear fits to the colour-brightness curves of the modelled light curves, slopes compared as a function of synthetic-band central wavelength"
        source := "this paper" }
    intake := arXiv_2611_05204_intake }

/-- Reported effect of binning the simulated Ariel measurements over broader
    wavelength intervals on the signal-to-noise ratio. -/
def R1407961543e58bec : Record ReportedMethodEffect :=
  { value :=
      { operation := "binning the simulated Ariel measurements over broader wavelength intervals (synthetic photometric bands)"
        quantity := "signal-to-noise ratio"
        direction := EffectDirection.increases
        tradeOff := some "spectral resolution"
        obtainedBy := "ArielRad noise simulations, per-bin SNR combined with photon weights within each synthetic band"
        source := "this paper" }
    intake := arXiv_2611_05204_intake }

/-- Reported significance of a few-mmag dimming at integration times of a few
    minutes, from the detection-significance heatmaps. -/
def Rf9ce0a45d75e8e1b : Record ReportedDetectionSignificance :=
  { value :=
      { signalLower := 2
        signalUpper := 3
        signalUnit := "mmag"
        significance := 5
        significanceUnit := "sigma"
        approximate := true
        integrationTime := "a few minutes"
        bands := "several of the considered bands"
        targetSED := none
        obtainedBy := "detection-significance heatmaps as a function of dimming amplitude and integration time, from ArielRad-based synthetic-band signal-to-noise ratios"
        source := "this paper" }
    intake := arXiv_2611_05204_intake }

/-- Ariel's simultaneous visible and infrared coverage, as cited from the mission
    definition paper. -/
def R1d29c004ec184eb9 : Record InstrumentSpectralCoverage :=
  { value :=
      { instrument := "Ariel"
        simultaneous := true
        regimes := [SpectralRegime.visible, SpectralRegime.infrared]
        lowerWavelength := (0.5 : Rat)
        upperWavelength := (7.8 : Rat)
        unit := "micrometre"
        approximate := true
        source := "cited: Tinetti et al." }
    intake := arXiv_2611_05204_intake }

/-- Claim 1: The modelled events typically last 1-2 days and produce photometric variations of a few millimagnitudes.
    The stated typical duration range is 1 to 2 days and the stated typical
    relative magnitude variation is 2 to 3 mmag.
    not stated: few: the paper gives no general test for "a few millimagnitudes"; the theorem proves its stated typical values of approximately 2-3 mmag. -/
theorem arXiv_2611_05204_claim_1 :
    R274cbfd32eb5c0c1.value.unit = "day" ∧
    R274cbfd32eb5c0c1.value.lower = 1 ∧
    R274cbfd32eb5c0c1.value.upper = 2 ∧
    R041179f5acbefaa5.value.unit = "mmag" ∧
    R041179f5acbefaa5.value.lower = 2 ∧
    R041179f5acbefaa5.value.upper = 3 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: In particular, colour variations relative to the VISPhot band and their wavelength-dependent slopes separate the considered compositions into two broad groups: carbonaceous dust and graphite, and olivine and pyroxene.
    The reported grouping, read from the colour relations relative to VISPhot and
    the wavelength dependence of their fitted slopes, puts amorphous carbon and
    graphite in one group and olivine and pyroxene in the other. -/
theorem arXiv_2611_05204_claim_3 :
    R513df335dddd0a91.value.referenceBand = "VISPhot" ∧
    R513df335dddd0a91.value.basis =
      [ChromaticTransitDiagnostic.colourExtinctionRelation,
       ChromaticTransitDiagnostic.colourSlopeVersusWavelength] ∧
    R513df335dddd0a91.value.groupA =
      [HomogeneousDustMaterial.amorphousCarbon, HomogeneousDustMaterial.graphite] ∧
    R513df335dddd0a91.value.groupB =
      [HomogeneousDustMaterial.amorphousOlivine, HomogeneousDustMaterial.amorphousPyroxene] :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Claim 4: While the compositions within each group show similar behaviour, the two groups remain distinguishable across the dust morphologies and grain sizes considered.
    For every modelled morphology and grain-size case, the authors report
    within-group similarity and between-group distinguishability.
    not stated: similar: the paper gives no quantitative criterion for similarity of the slope-wavelength relations; the theorem rests on the authors' reported judgement.
    not stated: distinguishable: the paper gives no quantitative criterion for separating the groups; the theorem rests on the authors' reported judgement. -/
theorem arXiv_2611_05204_claim_4 :
    (∀ m g, R513df335dddd0a91.value.reportedSimilarWithinGroups m g = true) ∧
    (∀ m g, R513df335dddd0a91.value.reportedGroupsDistinguishable m g = true) :=
  ⟨fun _ _ => rfl, fun _ _ => rfl⟩

/-- Claim 5: Integrating over broad synthetic photometric bands substantially improves the signal-to-noise ratio, allowing millimagnitude-level signals to be detected with short integration times for sufficiently bright targets.
    Binning over broader wavelength intervals is reported to increase the
    signal-to-noise ratio, and a 2-3 mmag signal is reported to reach
    approximately 5 sigma at integration times of a few minutes.
    not stated: substantially: the paper prints no size of the SNR gain from binning.
    not stated: short: the paper gives no threshold for a short integration time beyond the wording "a few minutes".
    not stated: sufficiently bright: the paper gives no brightness limit.
    not stated: detected: the paper states no detection threshold in sigma; the theorem proves the reported approximate significance. -/
theorem arXiv_2611_05204_claim_5 :
    R1407961543e58bec.value.quantity = "signal-to-noise ratio" ∧
    R1407961543e58bec.value.direction = EffectDirection.increases ∧
    Rf9ce0a45d75e8e1b.value.signalUnit = "mmag" ∧
    Rf9ce0a45d75e8e1b.value.signalLower = 2 ∧
    Rf9ce0a45d75e8e1b.value.signalUpper = 3 ∧
    Rf9ce0a45d75e8e1b.value.significance = 5 ∧
    Rf9ce0a45d75e8e1b.value.significanceUnit = "sigma" ∧
    Rf9ce0a45d75e8e1b.value.integrationTime = "a few minutes" :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 6: Ariel's simultaneous optical-to-infrared coverage therefore offers the possibility not only of detecting exocomet transits, but also of characterising their chromatic signatures and constraining broad classes of dust properties.
    Ariel covers visible and infrared simultaneously (cited); a 2-3 mmag dimming
    reaches approximately 5 sigma in its synthetic bands; and the modelled colour
    slopes separate carbon-graphite from olivine-pyroxene.
    not stated: characterising: the paper reports no Ariel precision for the colour or slope signals, only for the transit dimming. -/
theorem arXiv_2611_05204_claim_6 :
    R1d29c004ec184eb9.value.simultaneous = true ∧
    R1d29c004ec184eb9.value.regimes = [SpectralRegime.visible, SpectralRegime.infrared] ∧
    Rf9ce0a45d75e8e1b.value.signalUnit = "mmag" ∧
    Rf9ce0a45d75e8e1b.value.significance = 5 ∧
    R513df335dddd0a91.value.groupA =
      [HomogeneousDustMaterial.amorphousCarbon, HomogeneousDustMaterial.graphite] ∧
    R513df335dddd0a91.value.groupB =
      [HomogeneousDustMaterial.amorphousOlivine, HomogeneousDustMaterial.amorphousPyroxene] :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

end Organum
