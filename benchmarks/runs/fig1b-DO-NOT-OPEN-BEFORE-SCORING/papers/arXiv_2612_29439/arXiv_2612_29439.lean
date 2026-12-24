import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_29439_intake : Intake :=
  { source := "sha256:0748108963aeb847c975b3340b30b4aa4bd64b40a019f9b7809fb36386f401e3", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- A unit in which a wavelength is stated. -/
inductive WavelengthUnit where
  /-- nanometre (nm) -/
  | nanometre
  /-- micrometre (µm) -/
  | micrometre

/-- A wavelength as stated, with its unit. -/
structure WavelengthValue where
  /-- the number as stated -/
  value : Rat
  /-- the unit it is stated in -/
  unit : WavelengthUnit

/-- The wavelength expressed in nanometres (1 µm = 1000 nm). -/
def WavelengthValue.toNanometres (w : WavelengthValue) : Rat :=
  match w.unit with
  | .nanometre => w.value
  | .micrometre => w.value * 1000

/-- How a reported search for a chemical species' spectral signal in a data set
    came out, as its authors state it. No detection threshold is implied beyond
    the authors' own statement. -/
inductive SignalSearchOutcome where
  /-- the authors report the signal as detected -/
  | detected
  /-- the authors report finding no signal -/
  | notDetected

/-- A reported search (e.g. by cross-correlation) for the spectral signal of
    chemical species in exoplanet data. The outcome is reported for each listed
    target and each listed species separately. `featureNear = none` means the
    search used the species' full template; `some w` means it was restricted to
    the feature (e.g. a doublet) near wavelength `w`. -/
structure SpeciesSignalSearch where
  /-- the planets searched -/
  targets : List String
  /-- the species searched for -/
  species : List String
  /-- restriction to a single feature, if any -/
  featureNear : Option WavelengthValue
  /-- the spectrograph -/
  instrument : String
  /-- the instrument wavelength setting, if stated -/
  setting : Option String
  /-- orbital phase / geometry of the observations -/
  phase : String
  /-- spectral bands covered by the data -/
  band : String
  /-- how the data were obtained, selected and processed -/
  data : String
  /-- how the search was done -/
  method : String
  /-- the reported outcome -/
  outcome : SignalSearchOutcome
  /-- where the result comes from -/
  provenance : String

/-- How the strength of an observed signal compares with a forward-model
    prediction, as reported. -/
inductive ModelStrengthComparison where
  /-- observed strength roughly matches the model -/
  | roughlyMatches
  /-- observed signal is stronger than the model predicts -/
  | strongerThanModel
  /-- observed signal is weaker than the model predicts -/
  | weakerThanModel

/-- A reported comparison of observed species signals with forward-model
    expectations, for each listed target and species separately. -/
structure SignalModelComparison where
  /-- the planets -/
  targets : List String
  /-- the species -/
  species : List String
  /-- the spectrograph -/
  instrument : String
  /-- how the comparison was made -/
  test : String
  /-- the reported result -/
  result : ModelStrengthComparison
  /-- where the result comes from -/
  provenance : String

/-- Direction of a reported velocity offset of one signal relative to others. -/
inductive VelocityOffsetSign where
  /-- no offset; signals aligned -/
  | aligned
  /-- shifted to positive (receding) velocities -/
  | redshifted
  /-- shifted to negative (approaching) velocities -/
  | blueshifted

/-- A reported velocity offset of species signals relative to reference
    species, for each listed target separately. -/
structure RelativeVelocityOffset where
  /-- the planets -/
  targets : List String
  /-- the species whose signal is offset -/
  species : List String
  /-- the species the offset is measured against -/
  reference : List String
  /-- the spectrograph -/
  instrument : String
  /-- the space in which the offset is seen -/
  frame : String
  /-- direction of the offset -/
  sign : VelocityOffsetSign
  /-- magnitude in km/s, if stated -/
  magnitudeKmPerS : Option Rat
  /-- where the result comes from -/
  provenance : String

/-- How an instrument setting covers a band or a set of lines. -/
inductive BandCoverage where
  /-- covered continuously, without gaps -/
  | continuous
  /-- the lines of interest fall largely in wavelength gaps -/
  | linesInGaps

/-- A reported statement of how an instrument (setting) covers spectral lines. -/
structure SpectralCoverage where
  /-- the spectrograph -/
  instrument : String
  /-- the wavelength setting, if any -/
  setting : Option String
  /-- the band -/
  band : String
  /-- the lines or range concerned -/
  linesOfInterest : String
  /-- the reported coverage -/
  coverage : BandCoverage
  /-- where the statement comes from -/
  provenance : String

/-- A cause that the authors state for an observed outcome. -/
structure StatedCause where
  /-- the outcome explained -/
  effect : String
  /-- the cause the authors give -/
  cause : String
  /-- where the statement comes from -/
  provenance : String

/-- A spectral feature of a species at a stated wavelength. -/
structure SpectralFeature where
  /-- the species -/
  species : String
  /-- what the feature is -/
  description : String
  /-- its wavelength as stated -/
  wavelength : WavelengthValue
  /-- where the statement comes from -/
  provenance : String

/-- Whether a search was restricted to a single feature whose wavelength differs from `w`. -/
def SpeciesSignalSearch.restrictedAwayFrom (s : SpeciesSignalSearch) (w : WavelengthValue) : Bool :=
  match s.featureNear with
  | some f => decide (f.toNanometres ≠ w.toNanometres)
  | none => false

/-- description of the archival IGRINS data used in this paper. -/
private def igrinsData : String :=
  "archival IGRINS dayside time series of pre- plus post-eclipse visits, chosen as already published high-quality data of well-characterised transiting hot or ultra-hot Jupiter systems, re-analysed uniformly and cleaned of telluric and stellar contamination with PCA-based detrending"

/-- description of the cross-correlation method used in this paper. -/
private def ccfMethod : String :=
  "cross-correlation of the detrended data with single-species templates, CCF values phase-folded into Kp-Vsys S/N maps"

/-- IGRINS dayside: H2O and CO detected on each of the three planets. -/
def R526e0a258c0074d9 : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-77Ab", "WASP-121b", "WASP-189b"],
        species := ["H2O", "CO"],
        featureNear := none,
        instrument := "IGRINS",
        setting := none,
        phase := "dayside",
        band := "H and K",
        data := igrinsData,
        method := ccfMethod,
        outcome := SignalSearchOutcome.detected,
        provenance := "this paper (re-analysis reproducing previously reported detections)" },
    intake := arXiv_2612_29439_intake }

/-- IGRINS dayside: Na emission detected on WASP-121b and on WASP-189b. -/
def R334fe598e871af44 : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-121b", "WASP-189b"],
        species := ["Na"],
        featureNear := none,
        instrument := "IGRINS",
        setting := none,
        phase := "dayside",
        band := "H and K",
        data := igrinsData,
        method := ccfMethod,
        outcome := SignalSearchOutcome.detected,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- IGRINS dayside: no Na signal found on WASP-77Ab. -/
def Ra974f44caae405da : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-77Ab"],
        species := ["Na"],
        featureNear := none,
        instrument := "IGRINS",
        setting := none,
        phase := "dayside",
        band := "H and K",
        data := igrinsData,
        method := ccfMethod,
        outcome := SignalSearchOutcome.notDetected,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- Negative injection: H2O and CO signal strengths roughly match model expectations. -/
def R6ca7bfe612ccf286 : Record SignalModelComparison :=
  { value :=
      { targets := ["WASP-77Ab", "WASP-121b", "WASP-189b"],
        species := ["H2O", "CO"],
        instrument := "IGRINS",
        test := "negative injection of each planet's eclipse-depth forward model, scaled to known planetary and stellar parameters, at its Kp and Vsys",
        result := ModelStrengthComparison.roughlyMatches,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- Negative injection: Na signals only partially cancelled, i.e. stronger than expected. -/
def R87e20a7ec666c5c8 : Record SignalModelComparison :=
  { value :=
      { targets := ["WASP-121b", "WASP-189b"],
        species := ["Na"],
        instrument := "IGRINS",
        test := "negative injection of each planet's eclipse-depth forward model, scaled to known planetary and stellar parameters, at its Kp and Vsys; the injected model only partially cancels the Na signal",
        result := ModelStrengthComparison.strongerThanModel,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- Na signals redshifted relative to H2O and CO in cross-correlation space; magnitude not stated. -/
def R4f5a7b856e6192d2 : Record RelativeVelocityOffset :=
  { value :=
      { targets := ["WASP-121b", "WASP-189b"],
        species := ["Na"],
        reference := ["H2O", "CO"],
        instrument := "IGRINS",
        frame := "systemic velocity in Kp-Vsys cross-correlation space, relative to the other detected species",
        sign := VelocityOffsetSign.redshifted,
        magnitudeKmPerS := none,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- Na doublet near 2.207 µm alone: detected on WASP-121b and on WASP-189b. -/
def Rd5ef4aa5b645e392 : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-121b", "WASP-189b"],
        species := ["Na"],
        featureNear := some { value := 2.207, unit := WavelengthUnit.micrometre },
        instrument := "IGRINS",
        setting := none,
        phase := "dayside",
        band := "H and K",
        data := igrinsData,
        method := ccfMethod,
        outcome := SignalSearchOutcome.detected,
        provenance := "this paper (individual doublet analysis)" },
    intake := arXiv_2612_29439_intake }

/-- Na doublet near 2.337 µm alone: detected on WASP-121b and on WASP-189b. -/
def R3b22fcfdcd74a8ca : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-121b", "WASP-189b"],
        species := ["Na"],
        featureNear := some { value := 2.337, unit := WavelengthUnit.micrometre },
        instrument := "IGRINS",
        setting := none,
        phase := "dayside",
        band := "H and K",
        data := igrinsData,
        method := ccfMethod,
        outcome := SignalSearchOutcome.detected,
        provenance := "this paper (individual doublet analysis)" },
    intake := arXiv_2612_29439_intake }

/-- IGRINS covers the K band continuously. -/
def R6b9834484126895f : Record SpectralCoverage :=
  { value :=
      { instrument := "IGRINS",
        setting := none,
        band := "K",
        linesOfInterest := "the whole K band",
        coverage := BandCoverage.continuous,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- CRIRES+ K2166: the Na near-infrared doublets fall largely in detector wavelength gaps. -/
def Rb3d4a42a4aed3a66 : Record SpectralCoverage :=
  { value :=
      { instrument := "CRIRES+",
        setting := some "K2166",
        band := "K",
        linesOfInterest := "Na near-infrared doublets near 2.207 and 2.337 µm",
        coverage := BandCoverage.linesInGaps,
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- CRIRES+ K2166 dayside data of WASP-121b: no evidence of any Na signal. -/
def Ra107899eacb497ef : Record SpeciesSignalSearch :=
  { value :=
      { targets := ["WASP-121b"],
        species := ["Na"],
        featureNear := none,
        instrument := "CRIRES+",
        setting := some "K2166",
        phase := "dayside",
        band := "K",
        data := "readily available reduced CRIRES+ dayside data from Pelletier et al., previously analysed",
        method := ccfMethod,
        outcome := SignalSearchOutcome.notDetected,
        provenance := "this paper's analysis of data from Pelletier et al." },
    intake := arXiv_2612_29439_intake }

/-- The authors' stated cause for the CRIRES+ Na non-detection on WASP-121b. -/
def Re2d4dc323ac463ae : Record StatedCause :=
  { value :=
      { effect := "no Na signal in the CRIRES+ K2166 dayside data of WASP-121b",
        cause := "key observable near-infrared Na features fall in detector gaps of the K2166 wavelength setting",
        provenance := "this paper" },
    intake := arXiv_2612_29439_intake }

/-- The Na doublet at 589 nm, where Na has its strongest opacity. -/
def Racf01dfbd9c698ca : Record SpectralFeature :=
  { value :=
      { species := "Na",
        description := "doublet at the wavelengths where Na has its strongest opacity",
        wavelength := { value := 589, unit := WavelengthUnit.nanometre },
        provenance := "background stated in this paper's introduction" },
    intake := arXiv_2612_29439_intake }

/-- Claim 1: In addition to H$_2$O and CO detected on all three planets, we find Na emission signals in the atmospheres of the ultra-hot Jupiters WASP-121\,b and WASP-189\,b, but not in the hot Jupiter WASP-77\,A\,b. -/
theorem arXiv_2612_29439_claim_1 :
    R526e0a258c0074d9.value.species = ["H2O", "CO"] ∧
    R526e0a258c0074d9.value.targets = ["WASP-77Ab", "WASP-121b", "WASP-189b"] ∧
    R526e0a258c0074d9.value.outcome = SignalSearchOutcome.detected ∧
    R334fe598e871af44.value.species = ["Na"] ∧
    R334fe598e871af44.value.targets = ["WASP-121b", "WASP-189b"] ∧
    R334fe598e871af44.value.phase = "dayside" ∧
    R334fe598e871af44.value.outcome = SignalSearchOutcome.detected ∧
    Ra974f44caae405da.value.species = ["Na"] ∧
    Ra974f44caae405da.value.targets = ["WASP-77Ab"] ∧
    Ra974f44caae405da.value.outcome = SignalSearchOutcome.notDetected :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 2: While H$_2$O and CO are well-matched by forward models, the observed Na signals are both stronger than expected and redshifted. -/
theorem arXiv_2612_29439_claim_2 :
    R6ca7bfe612ccf286.value.species = ["H2O", "CO"] ∧
    R6ca7bfe612ccf286.value.targets = ["WASP-77Ab", "WASP-121b", "WASP-189b"] ∧
    R6ca7bfe612ccf286.value.result = ModelStrengthComparison.roughlyMatches ∧
    R87e20a7ec666c5c8.value.species = ["Na"] ∧
    R87e20a7ec666c5c8.value.targets = ["WASP-121b", "WASP-189b"] ∧
    R87e20a7ec666c5c8.value.result = ModelStrengthComparison.strongerThanModel ∧
    R4f5a7b856e6192d2.value.species = ["Na"] ∧
    R4f5a7b856e6192d2.value.targets = ["WASP-121b", "WASP-189b"] ∧
    R4f5a7b856e6192d2.value.reference = ["H2O", "CO"] ∧
    R4f5a7b856e6192d2.value.sign = VelocityOffsetSign.redshifted :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: While the continuous wavelength coverage of IGRINS enables two prominent Na near-infrared doublets at 2.207 and 2.337\,$μ$m to be detected, similar observations with CRIRES+ in K2166 mode notably cannot reproduce the Na detection on WASP-121b due to key spectral features falling in wavelength gaps.
not stated: prominent: the paper gives no test for which Na features count as prominent.
not stated: key: the paper gives no test for which Na features count as key. -/
theorem arXiv_2612_29439_claim_3 :
    R6b9834484126895f.value.instrument = "IGRINS" ∧
    R6b9834484126895f.value.coverage = BandCoverage.continuous ∧
    Rd5ef4aa5b645e392.value.instrument = "IGRINS" ∧
    Rd5ef4aa5b645e392.value.featureNear = some (WavelengthValue.mk 2.207 WavelengthUnit.micrometre) ∧
    Rd5ef4aa5b645e392.value.outcome = SignalSearchOutcome.detected ∧
    R3b22fcfdcd74a8ca.value.instrument = "IGRINS" ∧
    R3b22fcfdcd74a8ca.value.featureNear = some (WavelengthValue.mk 2.337 WavelengthUnit.micrometre) ∧
    R3b22fcfdcd74a8ca.value.outcome = SignalSearchOutcome.detected ∧
    Ra107899eacb497ef.value.instrument = "CRIRES+" ∧
    Ra107899eacb497ef.value.setting = some "K2166" ∧
    Ra107899eacb497ef.value.targets = ["WASP-121b"] ∧
    Ra107899eacb497ef.value.species = ["Na"] ∧
    Ra107899eacb497ef.value.outcome = SignalSearchOutcome.notDetected ∧
    Rb3d4a42a4aed3a66.value.setting = some "K2166" ∧
    Rb3d4a42a4aed3a66.value.coverage = BandCoverage.linesInGaps ∧
    Re2d4dc323ac463ae.value.cause = "key observable near-infrared Na features fall in detector gaps of the K2166 wavelength setting" :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 4: Dayside observations of Na spectral features in the near-infrared provide an alternative avenue for probing Na in exoplanets beyond the 589\,nm doublet. -/
theorem arXiv_2612_29439_claim_4 :
    Rd5ef4aa5b645e392.value.phase = "dayside" ∧
    Rd5ef4aa5b645e392.value.species = ["Na"] ∧
    Rd5ef4aa5b645e392.value.outcome = SignalSearchOutcome.detected ∧
    Rd5ef4aa5b645e392.value.restrictedAwayFrom Racf01dfbd9c698ca.value.wavelength = true ∧
    R3b22fcfdcd74a8ca.value.phase = "dayside" ∧
    R3b22fcfdcd74a8ca.value.species = ["Na"] ∧
    R3b22fcfdcd74a8ca.value.outcome = SignalSearchOutcome.detected ∧
    R3b22fcfdcd74a8ca.value.restrictedAwayFrom Racf01dfbd9c698ca.value.wavelength = true :=
  ⟨rfl, rfl, rfl, by decide +kernel, rfl, rfl, rfl, by decide +kernel⟩

end Organum
