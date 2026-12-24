import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_25445_intake : Intake :=
  { source := "sha256:9d8a419462016e2a7697f69340f26487dc7f095ecbef9f22005931ce487107cb", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- one of the two limbs of a tidally locked planet's terminator as seen in
    transmission. -/
inductive TerminatorLimb where
  /-- the morning (leading, western) limb, where gas arrives from the nightside. -/
  | morning
  /-- the evening (trailing, eastern) limb, where gas arrives from the dayside. -/
  | evening
  deriving DecidableEq, Repr

/-- a cloud condensate species tracked by a cloud microphysics model. -/
inductive CloudCondensate where
  /-- forsterite, Mg₂SiO₄[s]. -/
  | forsterite
  /-- corundum, Al₂O₃[s]. -/
  | corundum
  /-- titanium dioxide, TiO₂[s]. -/
  | titania
  /-- iron, Fe[s]. -/
  | iron
  deriving DecidableEq, Repr

/-- how horizontal transport enters a column cloud microphysics model. -/
inductive CloudTransportGeometry where
  /-- a single column with a static temperature profile taken at one longitude,
      with no horizontal transport (a "1-D" model). -/
  | staticColumn
  /-- a column whose temperature profile evolves in time to mimic advection
      around the equator by a zonal jet of constant speed (a pseudo-"2-D" model). -/
  | zonalAdvection
  deriving DecidableEq, Repr

/-- a set of cloud microphysics model runs, as a paper describes it. -/
structure CloudModelSet where
  /-- the cloud microphysics code. -/
  code : String
  /-- how horizontal transport enters the runs. -/
  geometry : CloudTransportGeometry
  /-- where the temperature (and wind) inputs come from. -/
  thermalInput : String
  /-- the atmospheric metallicities covered, in units of solar metallicity. -/
  metallicitiesSolar : List Rat
  /-- the vertical-mixing strengths covered. -/
  mixing : String

/-- whether a model set predicts a condensate on a limb. -/
inductive CondensatePresence where
  /-- the condensate is predicted there. -/
  | present
  /-- the condensate is predicted to be absent there. -/
  | absent
  deriving DecidableEq, Repr

/-- a reported cloud-model outcome: whether a condensate is present on a limb
    in a region of the atmosphere, for a set of runs. -/
structure LimbCondensateOutcome where
  /-- the runs the outcome holds for. -/
  models : CloudModelSet
  /-- the condensate. -/
  species : CloudCondensate
  /-- the limb. -/
  limb : TerminatorLimb
  /-- the atmospheric region the outcome refers to. -/
  region : String
  /-- the reported presence. -/
  presence : CondensatePresence

/-- which predicted condensates contribute opacity when transmission spectra are
    computed from a cloud model's output. -/
inductive CondensateOpacitySelection where
  /-- the opacity of every predicted condensate is included. -/
  | allPredicted
  /-- the opacity of every predicted condensate except `s` is included. -/
  | allPredictedExcept (s : CloudCondensate)
  deriving DecidableEq, Repr

/-- which transmission spectrum a model–data comparison is about. -/
inductive TransmissionSpectrumView where
  /-- the disk-integrated (whole-terminator) spectrum. -/
  | fullDisk
  /-- the spectrum of one limb. -/
  | limb (l : TerminatorLimb)
  deriving DecidableEq, Repr

/-- a reported qualitative verdict on a model transmission spectrum against
    observed data. -/
inductive TransmissionSpectrumVerdict where
  /-- the model's spectral features are smaller than the data's (too much cloud
      opacity). -/
  | overMuted
  /-- the model's spectral features are larger than the data's (too little
      cloud opacity). -/
  | underMuted
  /-- the observed limb is consistent with cloud-free, and the model does not
      reproduce that clear limb. -/
  | cloudFreeDataNotReproduced
  deriving DecidableEq, Repr

/-- a reported qualitative assessment of model transmission spectra against a
    data spectrum, for a set of runs and opacity selections. -/
structure LimbSpectrumAssessment where
  /-- the runs assessed. -/
  models : CloudModelSet
  /-- the opacity selections the assessment covers; empty when the paper does
      not say. -/
  opacitySelections : List CondensateOpacitySelection
  /-- which spectrum. -/
  view : TransmissionSpectrumView
  /-- the data compared against, and where they come from. -/
  data : String
  /-- how widely the verdict holds, as the paper words it. -/
  scopeAsStated : String
  /-- the verdict. -/
  verdict : TransmissionSpectrumVerdict

/-- a feature of a transmission spectrum that a model–data comparison may or
    may not match. -/
inductive TransmissionSpectralFeature where
  /-- the amplitude of the gas features in the disk-integrated spectrum. -/
  | fullDiskFeatureAmplitude
  /-- the asymmetry between deep evening-limb and shallow morning-limb features. -/
  | limbFeatureAsymmetry
  /-- the amplitude of the morning-limb features. -/
  | morningFeatureAmplitude
  /-- the overall spectral slope. -/
  | overallSpectralSlope
  deriving DecidableEq, Repr

/-- a reported feature-by-feature match of model transmission spectra to data,
    with the condensate that dominates the model cloud opacity. -/
structure SpectralFeatureMatchReport where
  /-- the runs compared. -/
  models : CloudModelSet
  /-- which condensates contribute opacity. -/
  opacitySelection : CondensateOpacitySelection
  /-- the condensate that dominates the cloud opacity in these spectra. -/
  dominantCloudOpacity : CloudCondensate
  /-- the data compared against, and where they come from. -/
  data : String
  /-- the features reported as matched. -/
  matched : List TransmissionSpectralFeature
  /-- the features reported as not matched. -/
  notMatched : List TransmissionSpectralFeature

/-- a reported comparison of a condensate quantity on one limb between runs of
    two transport geometries that otherwise share their setup. -/
structure CondensateGeometryContrast where
  /-- the condensate. -/
  species : CloudCondensate
  /-- the limb. -/
  limb : TerminatorLimb
  /-- the quantity compared. -/
  quantity : String
  /-- the runs compared and how the comparison isolates transport. -/
  scope : String
  /-- the geometry whose runs have more of the quantity. -/
  largerIn : CloudTransportGeometry
  /-- the size of the difference, as the paper words it. -/
  degreeAsStated : String

/-- a reported comparison of a cloud quantity between the two limbs within one
    set of runs. -/
structure LimbCondensateContrast where
  /-- the runs. -/
  models : CloudModelSet
  /-- the atmospheric region compared. -/
  region : String
  /-- the quantity compared. -/
  quantity : String
  /-- the limb with more of the quantity. -/
  largerOn : TerminatorLimb

/-- a reported range of evening-minus-morning limb temperature contrasts across
    a set of model atmospheres, at a stated pressure, in kelvin. -/
structure LimbTemperatureContrastRange where
  /-- the model atmospheres. -/
  models : String
  /-- the pressure level. -/
  pressure : String
  /-- the lower end of the range (K). -/
  lowK : Nat
  /-- the upper end of the range (K). -/
  highK : Nat

/-- a reported evening-minus-morning limb temperature contrast retrieved from
    observations, with asymmetric error bars, in kelvin. -/
structure RetrievedLimbTemperatureContrast where
  /-- the planet. -/
  target : String
  /-- how it was obtained. -/
  obtainedBy : String
  /-- the pressure level of the temperatures differenced. -/
  pressure : String
  /-- the central value (K). -/
  medianK : Nat
  /-- the upper error bar (K). -/
  upperErrK : Nat
  /-- the lower error bar (K). -/
  lowerErrK : Nat
  /-- where it comes from. -/
  source : String

/-- a reported bound on a fit statistic: no model of the set reaches below
    `bound` on all the listed views at once. -/
structure NoModelBelowOnAllViews where
  /-- the runs. -/
  models : CloudModelSet
  /-- the fit statistic. -/
  statistic : String
  /-- the views considered together. -/
  views : List TransmissionSpectrumView
  /-- the bound. -/
  bound : Nat

/-- the planet of this paper. -/
private def thisPlanet : String := "Kepler-12b"

/-- the thermal inputs to this paper's cloud runs. -/
private def gcmThermalInput : String :=
  "equatorially averaged temperature structures of this paper's cloud-free, drag-free RM-GCM runs, the intermediate metallicity being the average of the two GCM runs"

/-- this paper's zonally advected runs at the lowest metallicity. -/
private def lowZAdvectedRuns : CloudModelSet :=
  { code := "CARMApy (exoCARMA), this paper",
    geometry := CloudTransportGeometry.zonalAdvection,
    thermalInput := gcmThermalInput,
    metallicitiesSolar := [(0.1 : Rat)],
    mixing := "each of the three modelled vertical-mixing strengths (multiples of the fiducial Kzz profile)" }

/-- all of this paper's zonally advected runs. -/
private def allAdvectedRuns : CloudModelSet :=
  { code := "CARMApy (exoCARMA), this paper",
    geometry := CloudTransportGeometry.zonalAdvection,
    thermalInput := gcmThermalInput,
    metallicitiesSolar := [(0.1 : Rat), (0.3 : Rat), (1.0 : Rat)],
    mixing := "each of the three modelled vertical-mixing strengths (multiples of the fiducial Kzz profile)" }

/-- all of this paper's static-column runs. -/
private def allStaticRuns : CloudModelSet :=
  { code := "CARMApy (exoCARMA), this paper",
    geometry := CloudTransportGeometry.staticColumn,
    thermalInput := "static temperature profiles of single longitudes near the terminators from the same GCM structures",
    metallicitiesSolar := [(0.1 : Rat), (0.3 : Rat), (1.0 : Rat)],
    mixing := "each of the three modelled vertical-mixing strengths (multiples of the fiducial Kzz profile)" }

/-- the evening-minus-morning temperature contrast of this paper's GCM runs. -/
def R0c7c2cdd82bed47b : Record LimbTemperatureContrastRange :=
  { value :=
      { models := "this paper's cloud-free RM-GCM runs (solar and one tenth of solar metallicity, and their average), equatorial limbs",
        pressure := "approximately 10^{-3} bar",
        lowK := 350,
        highK := 450 },
    intake := arXiv_2612_25445_intake }

/-- the limb temperature contrast retrieved by Holmberg et al. from the JWST
    spectra. -/
def R4a6fbe6c335e12a0 : Record RetrievedLimbTemperatureContrast :=
  { value :=
      { target := thisPlanet,
        obtainedBy := "atmospheric retrieval on the JWST NIRSpec/PRISM morning- and evening-limb transmission spectra",
        pressure := "the 1 mbar temperatures of the three-point P-T parameterization",
        medianK := 650,
        upperErrK := 130,
        lowerErrK := 140,
        source := "Holmberg et al. (cited)" },
    intake := arXiv_2612_25445_intake }

/-- forsterite is absent from the evening limb in the lowest-metallicity
    zonally advected runs. -/
def R63db4373a30f95cf : Record LimbCondensateOutcome :=
  { value :=
      { models := lowZAdvectedRuns,
        species := CloudCondensate.forsterite,
        limb := TerminatorLimb.evening,
        region := "the evening limb as it contributes to the transmission spectrum",
        presence := CondensatePresence.absent },
    intake := arXiv_2612_25445_intake }

/-- forsterite clouds are present on the morning limb in the lowest-metallicity
    zonally advected runs. -/
def R2e9aced677503723 : Record LimbCondensateOutcome :=
  { value :=
      { models := lowZAdvectedRuns,
        species := CloudCondensate.forsterite,
        limb := TerminatorLimb.morning,
        region := "the upper atmosphere of the morning limb",
        presence := CondensatePresence.present },
    intake := arXiv_2612_25445_intake }

/-- the feature-by-feature match of the lowest-metallicity zonally advected
    spectra, without corundum opacity, to the JWST data. -/
def R687e4e4aa181f3a5 : Record SpectralFeatureMatchReport :=
  { value :=
      { models := lowZAdvectedRuns,
        opacitySelection := CondensateOpacitySelection.allPredictedExcept CloudCondensate.corundum,
        dominantCloudOpacity := CloudCondensate.forsterite,
        data := "JWST NIRSpec/PRISM full-disk, evening-limb and morning-limb spectra of Holmberg et al., averaged over both transits",
        matched := [TransmissionSpectralFeature.fullDiskFeatureAmplitude,
                    TransmissionSpectralFeature.limbFeatureAsymmetry],
        notMatched := [TransmissionSpectralFeature.morningFeatureAmplitude,
                       TransmissionSpectralFeature.overallSpectralSlope] },
    intake := arXiv_2612_25445_intake }

/-- corundum is present on the morning limb in all zonally advected runs. -/
def Rf30a41a810cc06c5 : Record LimbCondensateOutcome :=
  { value :=
      { models := allAdvectedRuns,
        species := CloudCondensate.corundum,
        limb := TerminatorLimb.morning,
        region := "the upper atmosphere, in amounts large enough to affect the transmission spectrum",
        presence := CondensatePresence.present },
    intake := arXiv_2612_25445_intake }

/-- corundum is present on the evening limb in all zonally advected runs. -/
def Ra85693d46603d22a : Record LimbCondensateOutcome :=
  { value :=
      { models := allAdvectedRuns,
        species := CloudCondensate.corundum,
        limb := TerminatorLimb.evening,
        region := "the upper atmosphere, in amounts large enough to affect the transmission spectrum",
        presence := CondensatePresence.present },
    intake := arXiv_2612_25445_intake }

/-- with all condensate opacities included, the zonally advected evening-limb
    spectra are over-muted against the data. -/
def R3869ceee7a4d0b5c : Record LimbSpectrumAssessment :=
  { value :=
      { models := allAdvectedRuns,
        opacitySelections := [CondensateOpacitySelection.allPredicted],
        view := TransmissionSpectrumView.limb TerminatorLimb.evening,
        data := "JWST NIRSpec/PRISM evening-limb spectrum of Holmberg et al., consistent with being cloud-free",
        scopeAsStated := "regardless of metallicity or mixing",
        verdict := TransmissionSpectrumVerdict.overMuted },
    intake := arXiv_2612_25445_intake }

/-- evening-limb forsterite condensed mass: less with zonal advection than in
    static columns. -/
def Rdc9892103d83bc3b : Record CondensateGeometryContrast :=
  { value :=
      { species := CloudCondensate.forsterite,
        limb := TerminatorLimb.evening,
        quantity := "condensed mass, averaged near the limb",
        scope := "this paper's zonally advected runs against static-column runs over the same parameter space and time-stepping, built to isolate the influence of the jet",
        largerIn := CloudTransportGeometry.staticColumn,
        degreeAsStated := "significantly" },
    intake := arXiv_2612_25445_intake }

/-- in the static-column runs, the evening limb has more condensed mass than the
    morning limb at low pressures. -/
def R298886096b8d5fa8 : Record LimbCondensateContrast :=
  { value :=
      { models := allStaticRuns,
        region := "low pressures, P < 10^{-2} bar",
        quantity := "condensed cloud mass",
        largerOn := TerminatorLimb.evening },
    intake := arXiv_2612_25445_intake }

/-- the static-column evening-limb spectra over-mute the data. -/
def R21e22e47b2ff566c : Record LimbSpectrumAssessment :=
  { value :=
      { models := allStaticRuns,
        opacitySelections := [],
        view := TransmissionSpectrumView.limb TerminatorLimb.evening,
        data := "JWST NIRSpec/PRISM evening-limb spectrum of Holmberg et al.",
        scopeAsStated := "in general",
        verdict := TransmissionSpectrumVerdict.overMuted },
    intake := arXiv_2612_25445_intake }

/-- no static-column run reaches below the stated reduced chi-squared on both
    limbs. -/
def Ra5c17efa9b5a3d56 : Record NoModelBelowOnAllViews :=
  { value :=
      { models := allStaticRuns,
        statistic := "reduced chi-squared against the limb spectra of Holmberg et al.",
        views := [TransmissionSpectrumView.limb TerminatorLimb.morning,
                  TransmissionSpectrumView.limb TerminatorLimb.evening],
        bound := 4 },
    intake := arXiv_2612_25445_intake }

/-- no static-column run reproduces the clear evening limb, with or without
    corundum opacity. -/
def Rb712865b53f666d6 : Record LimbSpectrumAssessment :=
  { value :=
      { models := allStaticRuns,
        opacitySelections := [CondensateOpacitySelection.allPredicted,
                              CondensateOpacitySelection.allPredictedExcept CloudCondensate.corundum],
        view := TransmissionSpectrumView.limb TerminatorLimb.evening,
        data := "JWST NIRSpec/PRISM evening-limb spectrum of Holmberg et al., clear",
        scopeAsStated := "none of the static-column runs, with or without corundum opacity",
        verdict := TransmissionSpectrumVerdict.cloudFreeDataNotReproduced },
    intake := arXiv_2612_25445_intake }

/-- Claim 1: While our GCMs cannot match the magnitude of the temperature contrast inferred from the observations, our low-metallicity microphysics models can roughly match the spectra and reproduce the asymmetric cloud coverage, as long as Mg2SiO4 is the dominant cloud species.

    "Cannot match" is stated against the retrieval's own uncertainty, as the
    paper compares in σ: the largest GCM contrast lies below the retrieved
    contrast minus its lower error bar. The low-metallicity models are the
    0.1 solar runs; with corundum opacity excluded their cloud opacity is
    dominated by forsterite; they match the full-disk feature amplitude and the
    limb asymmetry, and forsterite is absent on the evening limb and present on
    the morning limb.
    not stated: roughly match: the paper gives reduced chi-squared values only in a figure and states no threshold at which a match counts as rough. -/
theorem arXiv_2612_25445_claim_1 :
    R0c7c2cdd82bed47b.value.highK <
      R4a6fbe6c335e12a0.value.medianK - R4a6fbe6c335e12a0.value.lowerErrK ∧
    R687e4e4aa181f3a5.value.models.geometry = CloudTransportGeometry.zonalAdvection ∧
    R687e4e4aa181f3a5.value.models.metallicitiesSolar = [(0.1 : Rat)] ∧
    R687e4e4aa181f3a5.value.opacitySelection =
      CondensateOpacitySelection.allPredictedExcept CloudCondensate.corundum ∧
    R687e4e4aa181f3a5.value.dominantCloudOpacity = CloudCondensate.forsterite ∧
    TransmissionSpectralFeature.fullDiskFeatureAmplitude ∈ R687e4e4aa181f3a5.value.matched ∧
    TransmissionSpectralFeature.limbFeatureAsymmetry ∈ R687e4e4aa181f3a5.value.matched ∧
    R63db4373a30f95cf.value.models.metallicitiesSolar = [(0.1 : Rat)] ∧
    R63db4373a30f95cf.value.species = CloudCondensate.forsterite ∧
    R63db4373a30f95cf.value.limb = TerminatorLimb.evening ∧
    R63db4373a30f95cf.value.presence = CondensatePresence.absent ∧
    R2e9aced677503723.value.models.metallicitiesSolar = [(0.1 : Rat)] ∧
    R2e9aced677503723.value.species = CloudCondensate.forsterite ∧
    R2e9aced677503723.value.limb = TerminatorLimb.morning ∧
    R2e9aced677503723.value.presence = CondensatePresence.present := by
  decide +kernel

/-- Claim 2: Including predicted Al2O3 opacity produces clouds on both limbs and over-mutes the evening limb spectra.

    Stated over the zonally advected runs: corundum is present on the morning
    and the evening limb, and with all condensate opacities included the
    evening-limb spectra are over-muted against the data. -/
theorem arXiv_2612_25445_claim_2 :
    Rf30a41a810cc06c5.value.species = CloudCondensate.corundum ∧
    Rf30a41a810cc06c5.value.limb = TerminatorLimb.morning ∧
    Rf30a41a810cc06c5.value.presence = CondensatePresence.present ∧
    Ra85693d46603d22a.value.species = CloudCondensate.corundum ∧
    Ra85693d46603d22a.value.limb = TerminatorLimb.evening ∧
    Ra85693d46603d22a.value.presence = CondensatePresence.present ∧
    CondensateOpacitySelection.allPredicted ∈ R3869ceee7a4d0b5c.value.opacitySelections ∧
    R3869ceee7a4d0b5c.value.view = TransmissionSpectrumView.limb TerminatorLimb.evening ∧
    R3869ceee7a4d0b5c.value.verdict = TransmissionSpectrumVerdict.overMuted := by
  decide +kernel

/-- Claim 3: Comparisons with one-dimensional calculations show that longitudinal advection substantially depletes evening limb Mg2SiO4.

    The static-column runs (no advection, same parameter space) have more
    evening-limb forsterite condensed mass than the zonally advected runs.
    not stated: substantially: the paper says "significantly less" but gives the difference only in a figure, with no number or test. -/
theorem arXiv_2612_25445_claim_3 :
    Rdc9892103d83bc3b.value.species = CloudCondensate.forsterite ∧
    Rdc9892103d83bc3b.value.limb = TerminatorLimb.evening ∧
    Rdc9892103d83bc3b.value.largerIn = CloudTransportGeometry.staticColumn := by
  decide +kernel

/-- Claim 4: In contrast, 1-D models predict more clouds on the evening limb, strongly discrepant with the observations, demonstrating the importance of 2-D transport in the interpretation of these data.

    Two readings of "more clouds on the evening limb", both proved: more
    evening-limb forsterite than the 2-D runs (for corundum the paper reports
    the opposite), and, within the 1-D runs, more condensed mass on the evening
    than the morning limb at low pressures. Discrepant: the 1-D evening spectra
    over-mute the data and no 1-D run reproduces the clear evening limb.
    not stated: strongly: the paper gives no criterion for a strong discrepancy.
    not stated: importance: the paper gives no test of the importance of 2-D transport. -/
theorem arXiv_2612_25445_claim_4 :
    Rdc9892103d83bc3b.value.limb = TerminatorLimb.evening ∧
    Rdc9892103d83bc3b.value.largerIn = CloudTransportGeometry.staticColumn ∧
    R298886096b8d5fa8.value.models.geometry = CloudTransportGeometry.staticColumn ∧
    R298886096b8d5fa8.value.largerOn = TerminatorLimb.evening ∧
    R21e22e47b2ff566c.value.models.geometry = CloudTransportGeometry.staticColumn ∧
    R21e22e47b2ff566c.value.view = TransmissionSpectrumView.limb TerminatorLimb.evening ∧
    R21e22e47b2ff566c.value.verdict = TransmissionSpectrumVerdict.overMuted ∧
    Rb712865b53f666d6.value.models.geometry = CloudTransportGeometry.staticColumn ∧
    Rb712865b53f666d6.value.view = TransmissionSpectrumView.limb TerminatorLimb.evening ∧
    Rb712865b53f666d6.value.verdict = TransmissionSpectrumVerdict.cloudFreeDataNotReproduced := by
  decide +kernel

/-!
Claim 5: These results demonstrate the constraining power of limb-resolved measurements from JWST on cloud microphysics and atmospheric models.

No theorem: the sentence is evaluative; the paper measures no "constraining
power" and gives no criterion for it.
-/

end Organum
