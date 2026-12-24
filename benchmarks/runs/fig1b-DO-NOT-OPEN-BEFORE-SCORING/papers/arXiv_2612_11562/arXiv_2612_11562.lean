import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_11562_intake : Intake :=
  { source := "sha256:bd8e4e18f379186917fc4b941fd2665dd6c34cf1df8f1f1b7bfd2db8a9f14ed5", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- the lattice type of a crystalline solid phase. -/
inductive LatticeStructureKind where
  /-- hexagonal close-packed. -/
  | hcp
  /-- face-centred cubic. -/
  | fcc
  /-- body-centred cubic. -/
  | bcc
  deriving DecidableEq

/-- the method that gives the electronic part of a first-principles free energy. -/
inductive ElectronicFreeEnergyMethod where
  /-- density functional theory alone (here the PBE functional). -/
  | dft
  /-- charge-self-consistent DFT combined with the finite-temperature
      Gutzwiller approximation, that is, the ghost-Gutzwiller approximation
      with one auxiliary orbital per physical orbital. -/
  | dftPlusGutzwiller
  deriving DecidableEq

/-- a first-principles free-energy model: its electronic method, and whether
    a quasi-harmonic phonon free energy is added to it. -/
structure FreeEnergyModel where
  /-- the electronic free-energy method. -/
  electronic : ElectronicFreeEnergyMethod
  /-- whether the quasi-harmonic phonon free energy is included. -/
  quasiHarmonicPhonons : Bool
  deriving DecidableEq

/-- DFT electronic free energy, without phonons. -/
def femDFT : FreeEnergyModel :=
  { electronic := .dft, quasiHarmonicPhonons := false }

/-- DFT electronic free energy plus the quasi-harmonic phonon free energy. -/
def femDFTPhonon : FreeEnergyModel :=
  { electronic := .dft, quasiHarmonicPhonons := true }

/-- charge-self-consistent DFT+GA electronic free energy, without phonons. -/
def femDFTGA : FreeEnergyModel :=
  { electronic := .dftPlusGutzwiller, quasiHarmonicPhonons := false }

/-- charge-self-consistent DFT+GA electronic free energy plus the
    quasi-harmonic phonon free energy. -/
def femDFTGAPhonon : FreeEnergyModel :=
  { electronic := .dftPlusGutzwiller, quasiHarmonicPhonons := true }

/-- a parameter of an isothermal equation of state of a solid. -/
inductive EOSParameter where
  /-- the volume at zero pressure. -/
  | equilibriumVolume
  /-- the isothermal bulk modulus at zero pressure. -/
  | zeroPressureBulkModulus
  /-- the isothermal bulk modulus at a given pressure, in GPa. -/
  | isothermalBulkModulusAtPressure (pressureGPa : Rat)
  deriving DecidableEq

/-- one equation-of-state parameter of a phase at a temperature, calculated
    with a free-energy model or taken from an experimental equation of state.
    Unlike `ModelExperimentComparison`, which holds a set of paired values,
    this holds a single value. -/
structure EOSParameterValue where
  /-- the material. -/
  material : String
  /-- the crystal phase. -/
  phase : LatticeStructureKind
  /-- the temperature, in kelvin. -/
  temperatureK : Rat
  /-- which parameter. -/
  parameter : EOSParameter
  /-- the value as printed. -/
  number : Rat
  /-- the unit of the value. -/
  unit : String
  /-- the uncertainty printed in parentheses after the value, in units of its
      last printed digit; none when no uncertainty is printed. -/
  uncertaintyLastDigits : Option Nat
  /-- the free-energy model of a calculated value; none for an experimental value. -/
  model : Option FreeEnergyModel
  /-- how the value was obtained. -/
  howObtained : String
  /-- where the value comes from. -/
  source : String

/-- how the paper's calculated room-temperature parameters are obtained. -/
def hcpRoomTemperatureFitMethod : String :=
  "third-order Birch–Murnaghan fit of the Helmholtz free energy F(V) of hcp iron computed over the paper's volume range; the bulk modulus at a given pressure is evaluated analytically from the fitted equation of state"

/-- the direction in which a reported agreement with experiment changes. -/
inductive AgreementShift where
  /-- the calculation moves closer to experiment. -/
  | closer
  /-- the calculation moves farther from experiment. -/
  | farther
  deriving DecidableEq

/-- a paper's reported direction of change in agreement with experiment when
    one free-energy model is replaced by another, for a quantity read from its
    figures. Unlike `ModelExperimentComparison`, it holds no values: only the
    direction the paper reports. -/
structure ModelStepAgreementReport where
  /-- the material. -/
  material : String
  /-- the phases the report covers. -/
  phases : List LatticeStructureKind
  /-- the temperature in kelvin, when the passage states it. -/
  temperatureK : Option Rat
  /-- the quantity compared. -/
  quantity : String
  /-- the model before the change. -/
  fromModel : FreeEnergyModel
  /-- the model after the change. -/
  toModel : FreeEnergyModel
  /-- the experiments compared with. -/
  experiments : String
  /-- the reported direction. -/
  shift : AgreementShift
  /-- how the paper judges it. -/
  basis : String

/-- the paper's report that one phase becomes more favoured relative to
    another when one free-energy model is replaced by another. -/
structure RelativeStabilityShiftReport where
  /-- the material. -/
  material : String
  /-- the temperature, in kelvin. -/
  temperatureK : Rat
  /-- the model before the change. -/
  fromModel : FreeEnergyModel
  /-- the model after the change. -/
  toModel : FreeEnergyModel
  /-- the phase reported as becoming more favoured. -/
  favouredMore : LatticeStructureKind
  /-- the phase it is favoured relative to. -/
  relativeTo : LatticeStructureKind
  /-- the phase reported as most stable after the change, if stated. -/
  mostStableAfter : Option LatticeStructureKind
  /-- how the paper judges it. -/
  basis : String

/-- a calculated pressure of a pressure-induced transition between two phases
    at a temperature. -/
structure CalculatedTransitionPressure where
  /-- the material. -/
  material : String
  /-- the phase stable below the transition pressure. -/
  lowPressurePhase : LatticeStructureKind
  /-- the phase stable above the transition pressure. -/
  highPressurePhase : LatticeStructureKind
  /-- the temperature, in kelvin. -/
  temperatureK : Rat
  /-- the free-energy model. -/
  model : FreeEnergyModel
  /-- the transition pressure as printed, in GPa. -/
  pressureGPa : Rat
  /-- how it was obtained. -/
  howObtained : String

/-- an experimental range of the pressure of a pressure-induced phase
    transition at a temperature, as a paper prints it. -/
structure MeasuredTransitionPressureRange where
  /-- the material. -/
  material : String
  /-- the phase stable below the transition. -/
  lowPressurePhase : LatticeStructureKind
  /-- the phase stable above the transition. -/
  highPressurePhase : LatticeStructureKind
  /-- the temperature, in kelvin. -/
  temperatureK : Rat
  /-- the lower end of the range, in GPa. -/
  lowerGPa : Rat
  /-- the upper end of the range, in GPa. -/
  upperGPa : Rat
  /-- how the range was obtained and where it comes from. -/
  howObtained : String

/-- a printed range of the ratio of a calculated quantity to its values from
    several experiments. -/
structure CalculatedToMeasuredRatioRange where
  /-- the quantity. -/
  quantity : String
  /-- the material. -/
  material : String
  /-- the temperature, in kelvin. -/
  temperatureK : Rat
  /-- the model of the calculated value. -/
  model : FreeEnergyModel
  /-- the smallest ratio, as printed. -/
  lower : Rat
  /-- the largest ratio, as printed. -/
  upper : Rat
  /-- how the experimental values were obtained. -/
  howObtained : String

/-- the absolute difference of two rationals. -/
def rationalDistance (a b : Rat) : Rat :=
  if a ≤ b then b - a else a - b

/-- the distance from a rational to the closed interval from `lo` to `hi`
    (zero inside it). -/
def rationalDistanceToInterval (x lo hi : Rat) : Rat :=
  if x < lo then lo - x else if hi < x then x - hi else 0

/-- `better` lies closer than `worse` to the experimental value `reference`
    of the same parameter of the same phase at the same temperature. -/
abbrev EOSValueCloserToMeasured (better worse reference : EOSParameterValue) : Prop :=
  reference.model = none ∧
  better.phase = reference.phase ∧ worse.phase = reference.phase ∧
  better.temperatureK = reference.temperatureK ∧ worse.temperatureK = reference.temperatureK ∧
  better.parameter = reference.parameter ∧ worse.parameter = reference.parameter ∧
  rationalDistance better.number reference.number < rationalDistance worse.number reference.number

/-- the report `r` covers phase `p` and says that going from model `m₁` to
    model `m₂` moves the calculation closer to experiment. -/
abbrev ReportedCloserStep (r : ModelStepAgreementReport) (p : LatticeStructureKind)
    (m₁ m₂ : FreeEnergyModel) : Prop :=
  p ∈ r.phases ∧ r.fromModel = m₁ ∧ r.toModel = m₂ ∧ r.shift = AgreementShift.closer

/-- equilibrium volume of hcp iron at room temperature, DFT. -/
def R2d9e5db808051c2b : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .equilibriumVolume, number := (10.19 : Rat),
        unit := "cubic ångström per atom", uncertaintyLastDigits := none,
        model := some femDFT, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- zero-pressure bulk modulus of hcp iron at room temperature, DFT. -/
def Rb298151db33c4f37 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .zeroPressureBulkModulus, number := (291 : Rat),
        unit := "GPa", uncertaintyLastDigits := none,
        model := some femDFT, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- isothermal bulk modulus of hcp iron at room temperature at the paper's
    comparison pressure, DFT. -/
def Rb8bfaca8dbcc5956 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .isothermalBulkModulusAtPressure (20 : Rat), number := (380 : Rat),
        unit := "GPa", uncertaintyLastDigits := none,
        model := some femDFT, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- equilibrium volume of hcp iron at room temperature, DFT+GA+phonon. -/
def R154961396c943804 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .equilibriumVolume, number := (11.10 : Rat),
        unit := "cubic ångström per atom", uncertaintyLastDigits := none,
        model := some femDFTGAPhonon, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- zero-pressure bulk modulus of hcp iron at room temperature, DFT+GA+phonon. -/
def R0eb98221d1e91632 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .zeroPressureBulkModulus, number := (213 : Rat),
        unit := "GPa", uncertaintyLastDigits := none,
        model := some femDFTGAPhonon, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- isothermal bulk modulus of hcp iron at room temperature at the paper's
    comparison pressure, DFT+GA+phonon. -/
def Rcfbf966429e6ca0d : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .isothermalBulkModulusAtPressure (20 : Rat), number := (304 : Rat),
        unit := "GPa", uncertaintyLastDigits := none,
        model := some femDFTGAPhonon, howObtained := hcpRoomTemperatureFitMethod,
        source := "this paper" },
    intake := arXiv_2612_11562_intake }

/-- experimental equilibrium volume of hcp iron at room temperature, from
    the paper's main experimental reference. -/
def Rb73f4a0ba678aad1 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .equilibriumVolume, number := (11.08 : Rat),
        unit := "cubic ångström per atom", uncertaintyLastDigits := some 3,
        model := none,
        howObtained := "reference parameter of the published thermal equation of state, extrapolated from high-pressure isothermal P–V measurements",
        source := "Yamazaki et al. (cited), the paper's main experimental reference" },
    intake := arXiv_2612_11562_intake }

/-- experimental zero-pressure bulk modulus of hcp iron at room temperature,
    from the paper's main experimental reference. -/
def Ra83b9d1cffcf82a7 : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .zeroPressureBulkModulus, number := (202 : Rat),
        unit := "GPa", uncertaintyLastDigits := some 7,
        model := none,
        howObtained := "reference parameter of the published thermal equation of state, extrapolated from high-pressure isothermal P–V measurements",
        source := "Yamazaki et al. (cited), the paper's main experimental reference" },
    intake := arXiv_2612_11562_intake }

/-- experimental isothermal bulk modulus of hcp iron at room temperature at
    the paper's comparison pressure, from its main experimental reference. -/
def Rc1cc24f8e933a9ae : Record EOSParameterValue :=
  { value :=
      { material := "iron", phase := .hcp, temperatureK := (300 : Rat),
        parameter := .isothermalBulkModulusAtPressure (20 : Rat), number := (288 : Rat),
        unit := "GPa", uncertaintyLastDigits := none,
        model := none,
        howObtained := "evaluated by the paper from the published experimental thermal equation of state",
        source := "Yamazaki et al. (cited), the paper's main experimental reference" },
    intake := arXiv_2612_11562_intake }

/-- the paper's report that adding electronic correlations (DFT to DFT+GA)
    brings the high-temperature compression curves of hcp and fcc iron closer
    to experiment. -/
def Rb2fcb5c09694d644 : Record ModelStepAgreementReport :=
  { value :=
      { material := "iron", phases := [.hcp, .fcc], temperatureK := some (1300 : Rat),
        quantity := "compression curve P(V)",
        fromModel := femDFT, toModel := femDFTGA,
        experiments := "Yamazaki et al. for hcp, measured at 1300 K, and Tsujino et al. for fcc, measured at 1273 K (cited)",
        shift := .closer,
        basis := "the paper's reading of its figure of calculated and measured compression curves and their pressure differences from the DFT+GA+phonon curve" },
    intake := arXiv_2612_11562_intake }

/-- the paper's report that adding phonons to DFT+GA brings the
    high-temperature compression curves of hcp and fcc iron closer to
    experiment. -/
def R89d0151e1142f04a : Record ModelStepAgreementReport :=
  { value :=
      { material := "iron", phases := [.hcp, .fcc], temperatureK := some (1300 : Rat),
        quantity := "compression curve P(V)",
        fromModel := femDFTGA, toModel := femDFTGAPhonon,
        experiments := "Yamazaki et al. for hcp, measured at 1300 K, and Tsujino et al. for fcc, measured at 1273 K (cited)",
        shift := .closer,
        basis := "the paper's reading of its figure of calculated and measured compression curves and their pressure differences from the DFT+GA+phonon curve" },
    intake := arXiv_2612_11562_intake }

/-- the paper's report that electronic correlations (DFT to DFT+GA) reduce
    the overestimated stiffness of hcp and fcc iron in the isothermal bulk
    modulus against pressure. -/
def R629e469fd013edd8 : Record ModelStepAgreementReport :=
  { value :=
      { material := "iron", phases := [.hcp, .fcc], temperatureK := none,
        quantity := "isothermal bulk modulus against pressure, B_T(P), at the temperature of the corresponding compression curves",
        fromModel := femDFT, toModel := femDFTGA,
        experiments := "experimental thermal equations of state: Yamazaki, Dewaele and Fei et al. for hcp; Tsujino, Sakamaki, Campbell and Komabayashi et al. for fcc (cited)",
        shift := .closer,
        basis := "the paper's reading of its figure of calculated bulk moduli against the experimental equations of state" },
    intake := arXiv_2612_11562_intake }

/-- the paper's report that adding phonons to DFT+GA further decreases the
    isothermal bulk modulus of hcp and fcc iron toward the experimental
    equations of state. -/
def R8f6009f67e4e29f9 : Record ModelStepAgreementReport :=
  { value :=
      { material := "iron", phases := [.hcp, .fcc], temperatureK := none,
        quantity := "isothermal bulk modulus against pressure, B_T(P), at the temperature of the corresponding compression curves",
        fromModel := femDFTGA, toModel := femDFTGAPhonon,
        experiments := "experimental thermal equations of state: Yamazaki, Dewaele and Fei et al. for hcp; Tsujino, Sakamaki, Campbell and Komabayashi et al. for fcc (cited)",
        shift := .closer,
        basis := "the paper's reading of its figure of calculated bulk moduli against the experimental equations of state" },
    intake := arXiv_2612_11562_intake }

/-- the paper's report that electronic correlations (DFT to DFT+GA) make
    fcc iron more favoured relative to hcp iron in the Gibbs free-energy
    difference. -/
def R83d86e7dfc637c4a : Record RelativeStabilityShiftReport :=
  { value :=
      { material := "iron", temperatureK := (1300 : Rat),
        fromModel := femDFT, toModel := femDFTGA,
        favouredMore := .fcc, relativeTo := .hcp, mostStableAfter := some .hcp,
        basis := "Gibbs free-energy difference of fcc and hcp iron against pressure computed in this paper; the passage states no pressure range for the remaining hcp stability" },
    intake := arXiv_2612_11562_intake }

/-- fcc–hcp transition pressure of iron from DFT+phonon. -/
def Rce0915bafaa7f270 : Record CalculatedTransitionPressure :=
  { value :=
      { material := "iron", lowPressurePhase := .fcc, highPressurePhase := .hcp,
        temperatureK := (1300 : Rat), model := femDFTPhonon,
        pressureGPa := (-10.6 : Rat),
        howObtained := "pressure where the computed Gibbs free energies of fcc and hcp iron cross, from fitted Helmholtz free energies, in this paper" },
    intake := arXiv_2612_11562_intake }

/-- fcc–hcp transition pressure of iron from DFT+GA+phonon. -/
def R82544270db56f756 : Record CalculatedTransitionPressure :=
  { value :=
      { material := "iron", lowPressurePhase := .fcc, highPressurePhase := .hcp,
        temperatureK := (1300 : Rat), model := femDFTGAPhonon,
        pressureGPa := (25.54 : Rat),
        howObtained := "pressure where the computed Gibbs free energies of fcc and hcp iron cross, from fitted Helmholtz free energies, in this paper" },
    intake := arXiv_2612_11562_intake }

/-- experimental range of the fcc–hcp transition pressure of iron. -/
def Re4443d26a3da7656 : Record MeasuredTransitionPressureRange :=
  { value :=
      { material := "iron", lowPressurePhase := .fcc, highPressurePhase := .hcp,
        temperatureK := (1300 : Rat),
        lowerGPa := (28.9 : Rat), upperGPa := (33.8 : Rat),
        howObtained := "range indicated by the paper from cited experimental fcc–hcp phase boundaries (Yamazaki, Kubo, Komabayashi, Saxena et al.)" },
    intake := arXiv_2612_11562_intake }

/-- ratio of the calculated slope of the fcc–hcp transition pressure with
    temperature to the experimental slopes. -/
def R2dfd5076d3e0b8ce : Record CalculatedToMeasuredRatioRange :=
  { value :=
      { quantity := "slope of the fcc–hcp transition pressure with temperature, dP_tr/dT",
        material := "iron", temperatureK := (1300 : Rat), model := femDFTGAPhonon,
        lower := (1.74 : Rat), upper := (2.06 : Rat),
        howObtained := "experimental slopes extracted by the paper from the reported experimental phase transition lines and equations of state of the cited studies" },
    intake := arXiv_2612_11562_intake }

/-- Claim 1: Combining the electronic free energies obtained from charge-self-consistent DFT+GA with quasi-harmonic phonon contributions, we obtain the equations of state for both the hcp and fcc phases of iron in substantially better agreement with experiments.

    Better agreement is taken relative to DFT, the method the paper sets out
    to correct. For hcp iron at room temperature, DFT+GA+phonon is closer than
    DFT to the paper's main experimental reference (Yamazaki et al.) in the
    equilibrium volume, the zero-pressure bulk modulus and the bulk modulus at
    the comparison pressure. The pressure derivative of the bulk modulus, which
    the paper says "changes only slightly", is not part of this test. For both
    phases at high temperature, the paper reports that each step, DFT to
    DFT+GA and DFT+GA to DFT+GA+phonon, moves the compression curve and the
    bulk modulus closer to experiment.
    not stated: substantially: the paper gives no threshold for how large an improvement counts as substantial. -/
theorem arXiv_2612_11562_claim_1 :
    R2d9e5db808051c2b.value.model = some femDFT ∧
    Rb298151db33c4f37.value.model = some femDFT ∧
    Rb8bfaca8dbcc5956.value.model = some femDFT ∧
    R154961396c943804.value.model = some femDFTGAPhonon ∧
    R0eb98221d1e91632.value.model = some femDFTGAPhonon ∧
    Rcfbf966429e6ca0d.value.model = some femDFTGAPhonon ∧
    EOSValueCloserToMeasured R154961396c943804.value R2d9e5db808051c2b.value Rb73f4a0ba678aad1.value ∧
    EOSValueCloserToMeasured R0eb98221d1e91632.value Rb298151db33c4f37.value Ra83b9d1cffcf82a7.value ∧
    EOSValueCloserToMeasured Rcfbf966429e6ca0d.value Rb8bfaca8dbcc5956.value Rc1cc24f8e933a9ae.value ∧
    ReportedCloserStep Rb2fcb5c09694d644.value .hcp femDFT femDFTGA ∧
    ReportedCloserStep Rb2fcb5c09694d644.value .fcc femDFT femDFTGA ∧
    ReportedCloserStep R89d0151e1142f04a.value .hcp femDFTGA femDFTGAPhonon ∧
    ReportedCloserStep R89d0151e1142f04a.value .fcc femDFTGA femDFTGAPhonon ∧
    ReportedCloserStep R629e469fd013edd8.value .hcp femDFT femDFTGA ∧
    ReportedCloserStep R629e469fd013edd8.value .fcc femDFT femDFTGA ∧
    ReportedCloserStep R8f6009f67e4e29f9.value .hcp femDFTGA femDFTGAPhonon ∧
    ReportedCloserStep R8f6009f67e4e29f9.value .fcc femDFTGA femDFTGAPhonon := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  all_goals decide +kernel

/-- Claim 2: Electronic correlations also stabilize fcc iron relative to hcp iron and noticeably improve the predicted fcc-hcp transition pressure compared with DFT calculations including phonon contributions, while quantitative differences remain in the temperature dependence of the phase boundary.

    Stabilisation: the paper reports that going from DFT to DFT+GA makes fcc
    more favoured relative to hcp. Improvement: at the one temperature with a
    printed experimental range, the DFT+GA+phonon transition pressure lies
    closer to that range than the DFT+phonon one. Remaining differences: the
    smallest printed ratio of the calculated to the experimental slope
    dP_tr/dT exceeds one, so the calculated slope differs from every
    experimental slope.
    not stated: noticeably: the paper gives no threshold for how large an improvement in the transition pressure counts as noticeable. -/
theorem arXiv_2612_11562_claim_2 :
    R83d86e7dfc637c4a.value.fromModel = femDFT ∧
    R83d86e7dfc637c4a.value.toModel = femDFTGA ∧
    R83d86e7dfc637c4a.value.favouredMore = LatticeStructureKind.fcc ∧
    R83d86e7dfc637c4a.value.relativeTo = LatticeStructureKind.hcp ∧
    Rce0915bafaa7f270.value.model = femDFTPhonon ∧
    R82544270db56f756.value.model = femDFTGAPhonon ∧
    Rce0915bafaa7f270.value.temperatureK = Re4443d26a3da7656.value.temperatureK ∧
    R82544270db56f756.value.temperatureK = Re4443d26a3da7656.value.temperatureK ∧
    Rce0915bafaa7f270.value.lowPressurePhase = Re4443d26a3da7656.value.lowPressurePhase ∧
    R82544270db56f756.value.lowPressurePhase = Re4443d26a3da7656.value.lowPressurePhase ∧
    Rce0915bafaa7f270.value.highPressurePhase = Re4443d26a3da7656.value.highPressurePhase ∧
    R82544270db56f756.value.highPressurePhase = Re4443d26a3da7656.value.highPressurePhase ∧
    rationalDistanceToInterval R82544270db56f756.value.pressureGPa
        Re4443d26a3da7656.value.lowerGPa Re4443d26a3da7656.value.upperGPa <
      rationalDistanceToInterval Rce0915bafaa7f270.value.pressureGPa
        Re4443d26a3da7656.value.lowerGPa Re4443d26a3da7656.value.upperGPa ∧
    R2dfd5076d3e0b8ce.value.model = femDFTGAPhonon ∧
    (1 : Rat) < R2dfd5076d3e0b8ce.value.lower := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  all_goals decide +kernel

/-!
Claim 3: These results reinforce the importance of strong electronic correlation effects at planetary interior conditions and establish DFT+GA as a useful computational approach for investigating these systems.

No theorem: the sentence is evaluative and programmatic, with no measured
quantity or stated criterion in the paper.
not stated: importance: the paper gives no criterion by which an effect counts as important at planetary interior conditions.
not stated: useful: the paper gives no criterion for usefulness and measures no computational cost.
not stated: establish: the paper gives no test for what would establish the method as an approach for these systems.
-/

end Organum
