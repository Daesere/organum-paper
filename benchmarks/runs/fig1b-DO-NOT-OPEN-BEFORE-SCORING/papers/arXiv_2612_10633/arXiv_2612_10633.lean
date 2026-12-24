import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_10633_intake : Intake :=
  { source := "sha256:71e9821640d0eb64dd9e56274fc4c78e226dcb7d5689127004984f5346822b2c", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- An event count as a paper states it. Either it is given as approximately
    `mantissa × 10^exponent` (e.g. "≃ 1.25×10^10"), or only its order of
    magnitude is given (e.g. "O(10^7)"). Unlike a plain number, it keeps how
    much the paper actually says about the count. -/
inductive StatedCount where
  /-- stated as approximately `mantissa × 10^exponent`. -/
  | approx (mantissa : Rat) (exponent : Nat)
  /-- stated only as being of order `10^exponent`. -/
  | orderOnly (exponent : Nat)

/-- The decimal order of magnitude of a stated count.
    - An order-only statement gives its exponent.
    - `m × 10^e` with a normalised mantissa `1 ≤ m < 10` gives `e`, the decade
      `[10^e, 10^(e+1))` that contains it.
    - A non-normalised mantissa gives `none`, meaning unknown. -/
def StatedCount.decade : StatedCount → Option Nat
  | .approx m e => if 1 ≤ m ∧ m < 10 then some e else none
  | .orderOnly e => some e

/-- A count of radioactive decays in a data sample, as a paper reports it. -/
structure DecaySampleCount where
  /-- the detector or kind of experiment the sample belongs to. -/
  sample     : String
  /-- the decaying isotope. -/
  isotope    : String
  /-- what exactly is counted. -/
  counted    : String
  /-- the count as stated. -/
  count      : StatedCount
  /-- how the count was obtained. -/
  obtained   : String
  /-- the conditions it holds for (exposure, cuts). -/
  conditions : String
  /-- where it comes from. -/
  source     : String

/-- Borexino: total radiocarbon decays over all phases before energy cuts, as computed by this paper. -/
def Rcb6e24f2e68c9553 : Record DecaySampleCount :=
  { value :=
      { sample := "Borexino liquid-scintillator detector, all three data-taking phases",
        isotope := "radiocarbon",
        counted := "total radiocarbon beta decays before energy cuts",
        count := .approx 1.25 10,
        obtained := "computed by this paper from the publicly available Borexino Phase-II radiocarbon rate scaled to the full Borexino exposure; not counted from released data",
        conditions := "full Borexino exposure over all three phases; before energy cuts",
        source := "this paper, from a published Borexino rate" },
    intake := arXiv_2612_10633_intake }

/-- JUNO: projected total radiocarbon decays for the projected run, as computed by this paper. -/
def R22757f66ef020866 : Record DecaySampleCount :=
  { value :=
      { sample := "JUNO liquid-scintillator detector, projected run",
        isotope := "radiocarbon",
        counted := "total radiocarbon beta decays expected",
        count := .approx 1.10 12,
        obtained := "computed by this paper from the intrinsic radiocarbon rate taken from a cited JUNO report and the projected run length",
        conditions := "projected run of 10 years",
        source := "this paper, from a cited JUNO rate" },
    intake := arXiv_2612_10633_intake }

/-- Dedicated beta-spectrum measurements: number of events, stated only as an order of magnitude. -/
def R15741f9809577648 : Record DecaySampleCount :=
  { value :=
      { sample := "the most precise dedicated beta spectrum measurements",
        isotope := "radiocarbon",
        counted := "events recorded",
        count := .orderOnly 7,
        obtained := "taken from the cited dedicated measurement",
        conditions := "unknown",
        source := "cited: Singh et al." },
    intake := arXiv_2612_10633_intake }

/-- Claim 1: Borexino has ${\cal O}(10^{10})$ decays on tape, and JUNO will accumulate ${\cal O}(10^{12})$ events, compared with the ${\cal O}(10^{7})$ events recorded at dedicated $β$-spectrometers

    "O(10^n)" is read as the decimal order of magnitude: the stated count lies
    in the decade `[10^n, 10^(n+1))`.
    - The Borexino and JUNO counts are the paper's computed totals.
    - The dedicated count is stated only as an order of magnitude.

    No ranking among the three is added. -/
theorem arXiv_2612_10633_claim_1 :
    Rcb6e24f2e68c9553.value.count.decade = some 10 ∧
    R22757f66ef020866.value.count.decade = some 12 ∧
    R15741f9809577648.value.count.decade = some 7 := by
  decide +kernel

/-- Whether a value is a measurement or a projected (Asimov) sensitivity. -/
inductive DeterminationKind where
  /-- a measurement on real data. -/
  | measurement
  /-- a sensitivity projection on an Asimov data set. -/
  | projection
  deriving DecidableEq, Repr

/-- A determination of the slope `a` of a linear beta-spectrum shape factor
    `C = 1 + a T` (T the electron kinetic energy in MeV). It gives a central
    value and a one-sigma half-width, both in MeV^-1. -/
structure ShapeFactorSlope where
  /-- the beta transition. -/
  transition : String
  /-- central value of `a`. -/
  central    : Rat
  /-- one-sigma half-width of `a`. -/
  halfWidth  : Rat
  /-- unit of `central` and `halfWidth`. -/
  unit       : String
  /-- measurement or projection. -/
  kind       : DeterminationKind
  /-- lower edge of the kinetic-energy window, keV, if stated. -/
  lowKeV     : Option Rat
  /-- upper edge of the kinetic-energy window, keV, if stated. -/
  highKeV    : Option Rat
  /-- how it was obtained. -/
  method     : String
  /-- conditions it holds for. -/
  conditions : String
  /-- where it comes from. -/
  source     : String

/-- The existing measured slope of the radiocarbon shape factor (cited dedicated measurement). -/
def R05aef23d50fcc995 : Record ShapeFactorSlope :=
  { value :=
      { transition := "radiocarbon to nitrogen ground-state beta decay",
        central := -0.430,
        halfWidth := 0.023,
        unit := "MeV^-1",
        kind := .measurement,
        lowKeV := some 25,
        highKeV := some 145,
        method := "dedicated silicon spectrometer measurement of the beta spectrum",
        conditions := "extracted with a Fermi function without atomic screening; including atomic screening in the Fermi function shifts the extracted slope",
        source := "cited: Singh et al.; described by this paper as the most precise determination to date" },
    intake := arXiv_2612_10633_intake }

/-- The projected slope precision of JUNO, configuration cs-1, from this paper's Asimov fit. -/
def R21ac810eb2c9e679 : Record ShapeFactorSlope :=
  { value :=
      { transition := "radiocarbon to nitrogen ground-state beta decay",
        central := -0.430,
        halfWidth := 0.0016,
        unit := "MeV^-1",
        kind := .projection,
        lowKeV := some 50,
        highKeV := some 160,
        method := "profiled chi-square fit to an Asimov data set built at the fiducial slope, with normalization, linear and nonlinear energy scales, energy resolution and Q-value profiled; half-width of the Delta chi-square of one interval",
        conditions := "JUNO configuration cs-1, full projected exposure; sensitivity projection, the calibrated low-energy spectrum has not been released",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- A paper's own summary of a projected slope precision. It gives the
    relative precision in percent and the improvement factor over an existing
    measurement, both as the paper computed them. -/
structure ReportedSlopePrecision where
  /-- the detector configuration. -/
  configuration            : String
  /-- relative one-sigma precision on the slope, in percent, as reported. -/
  relativePrecisionPercent : Rat
  /-- factor by which the precision is finer than the reference, as reported. -/
  improvementFactor        : Rat
  /-- the reference measurement of the factor. -/
  comparedWith             : String
  /-- how it was obtained. -/
  obtained                 : String
  /-- where it comes from. -/
  source                   : String

/-- JUNO cs-1: reported relative precision on the slope and improvement over the existing measurement. -/
def Ra46ba51f1304dc4e : Record ReportedSlopePrecision :=
  { value :=
      { configuration := "JUNO cs-1",
        relativePrecisionPercent := 0.4,
        improvementFactor := 15,
        comparedWith := "the existing measured slope a_exp of the cited dedicated measurement",
        obtained := "computed by this paper from its projected interval",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- Claim 3: We find that JUNO could determine the weak-magnetism contribution to the $β$-decay spectrum with $0.4\%$ precision, a factor of fifteen better than the current best measurement, provided that the low-energy spectrum is calibrated and released

    The paper equates precision on the slope `a` with precision on the
    weak-magnetism contribution, because the Gamow-Teller element is fixed by
    the half-life.
    - The 0.4% and the factor 15 are the paper's own reported figures.
    - The printed half-widths 0.023 and 0.0016 have ratio 14.375. That agrees
      with 15 only within the rounding of the printed values.
    - The proviso (calibrated, released spectrum) is a condition recorded on
      the projection. -/
theorem arXiv_2612_10633_claim_3 :
    Ra46ba51f1304dc4e.value.relativePrecisionPercent = 0.4 ∧
    Ra46ba51f1304dc4e.value.improvementFactor = 15 ∧
    R21ac810eb2c9e679.value.halfWidth < R05aef23d50fcc995.value.halfWidth := by
  decide +kernel

/-- A light new-physics hypothesis that can alter a beta-decay spectrum. -/
inductive NewPhysicsModel where
  /-- a sterile neutrino mixed with the electron neutrino. -/
  | sterileNeutrino
  /-- a neutrinophilic pseudoscalar radiated off the neutrino line. -/
  | pseudoscalarMediator
  /-- a neutrinophilic vector radiated off the neutrino line. -/
  | vectorMediator
  deriving DecidableEq, Repr

/-- How the shape-factor slope is treated in a new-physics fit. -/
inductive SlopeTreatment where
  /-- held fixed at a fiducial value set by the conserved-vector-current relation. -/
  | fixedByCVC (a0 : Rat)
  /-- profiled as a free parameter. -/
  | profiled

/-- whether the slope is held fixed by CVC. -/
def SlopeTreatment.isFixedByCVC : SlopeTreatment → Bool
  | .fixedByCVC _ => true
  | .profiled => false

/-- A number as a paper prints it: either plain or as `mantissa × 10^exponent`. -/
inductive StatedNumber where
  /-- a plain decimal. -/
  | plain (q : Rat)
  /-- `mantissa × 10^exponent`. -/
  | sci (mantissa : Rat) (exponent : Int)

/-- whether the stated number is positive. -/
def StatedNumber.isPositive : StatedNumber → Bool
  | .plain q => decide (0 < q)
  | .sci m _ => decide (0 < m)

/-- A projected (expected) upper limit on a new-physics coupling at a given
    mass, from a sensitivity study. -/
structure ProjectedCouplingBound where
  /-- the hypothesis bounded. -/
  model                   : NewPhysicsModel
  /-- the detector configuration. -/
  detector                : String
  /-- the coupling bounded. -/
  coupling                : String
  /-- the projected upper limit. -/
  upperLimit              : StatedNumber
  /-- the mass of the new particle, keV. -/
  massKeV                 : Rat
  /-- whether the mass is stated as approximate. -/
  massStatedApproximately : Bool
  /-- the mass range the configuration is reported sensitive to, keV, if stated. -/
  sensitiveMassRangeKeV   : Option (Rat × Rat)
  /-- confidence level, percent. -/
  confidenceLevelPercent  : Rat
  /-- the chi-square value defining the contour. -/
  deltaChiSquare          : Rat
  /-- how the shape-factor slope is treated. -/
  slope                   : SlopeTreatment
  /-- how it was obtained. -/
  obtained                : String
  /-- where it comes from. -/
  source                  : String

/-- Borexino: projected sterile-neutrino mixing limit at its strongest point. -/
def R8e7e0ad29963432b : Record ProjectedCouplingBound :=
  { value :=
      { model := .sterileNeutrino,
        detector := "Borexino",
        coupling := "|U_e4|^2",
        upperLimit := .sci 8.5 (-4),
        massKeV := 70,
        massStatedApproximately := true,
        sensitiveMassRangeKeV := some (12, 125),
        confidenceLevelPercent := 90,
        deltaChiSquare := 4.61,
        slope := .fixedByCVC (-0.43),
        obtained := "expected sensitivity from a profiled chi-square fit to an Asimov data set; smallest excluded coupling at fixed mass",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- JUNO cs-1: projected sterile-neutrino mixing limit at its strongest point. -/
def R4554be241225e6eb : Record ProjectedCouplingBound :=
  { value :=
      { model := .sterileNeutrino,
        detector := "JUNO cs-1",
        coupling := "|U_e4|^2",
        upperLimit := .sci 7.7 (-5),
        massKeV := 67,
        massStatedApproximately := true,
        sensitiveMassRangeKeV := some (4.5, 145),
        confidenceLevelPercent := 90,
        deltaChiSquare := 4.61,
        slope := .fixedByCVC (-0.43),
        obtained := "expected sensitivity from a profiled chi-square fit to an Asimov data set; smallest excluded coupling at fixed mass",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- Borexino: projected limit on the neutrinophilic pseudoscalar coupling. -/
def R8a81abd478014604 : Record ProjectedCouplingBound :=
  { value :=
      { model := .pseudoscalarMediator,
        detector := "Borexino",
        coupling := "g_phi'",
        upperLimit := .plain 0.47,
        massKeV := 20,
        massStatedApproximately := false,
        sensitiveMassRangeKeV := none,
        confidenceLevelPercent := 90,
        deltaChiSquare := 4.61,
        slope := .fixedByCVC (-0.43),
        obtained := "expected sensitivity from a profiled chi-square fit to an Asimov data set; smallest excluded coupling at fixed mass",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- Borexino: projected limit on the neutrinophilic vector coupling. -/
def Rb74c5cf38fc4029a : Record ProjectedCouplingBound :=
  { value :=
      { model := .vectorMediator,
        detector := "Borexino",
        coupling := "g_Z'",
        upperLimit := .plain 0.14,
        massKeV := 20,
        massStatedApproximately := false,
        sensitiveMassRangeKeV := none,
        confidenceLevelPercent := 90,
        deltaChiSquare := 4.61,
        slope := .fixedByCVC (-0.43),
        obtained := "expected sensitivity from a profiled chi-square fit to an Asimov data set; smallest excluded coupling at fixed mass",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- How a new-physics hypothesis changes a computed spectrum relative to the standard one. -/
inductive DistortionKind where
  /-- no change. -/
  | noChange
  /-- fewer events than the standard spectrum. -/
  | suppression
  /-- more events than the standard spectrum. -/
  | excess

/-- whether the change is a distortion of the spectrum. -/
def DistortionKind.distorts : DistortionKind → Bool
  | .noChange => false
  | _ => true

/-- A computed change of the beta spectrum under a new-physics benchmark,
    relative to the standard-model spectrum. -/
structure SpectrumDistortion where
  /-- the hypothesis. -/
  model         : NewPhysicsModel
  /-- the detector whose response is used, if stated. -/
  detector      : Option String
  /-- lowest benchmark mass, keV. -/
  massFromKeV   : Rat
  /-- highest benchmark mass, keV. -/
  massToKeV     : Rat
  /-- the benchmark coupling. -/
  coupling      : String
  /-- its benchmark value. -/
  couplingValue : Rat
  /-- the kind of change. -/
  effect        : DistortionKind
  /-- size of the change in percent, if stated. -/
  sizePercent   : Option Rat
  /-- kink position in kinetic energy, keV, if stated. -/
  kinkKeV       : Option Rat
  /-- where in the spectrum the change is described. -/
  region        : String
  /-- how it was obtained. -/
  obtained      : String
  /-- where it comes from. -/
  source        : String

/-- Sterile-neutrino benchmark: suppression of the high-energy bins. -/
def Re35e870094a6d592 : Record SpectrumDistortion :=
  { value :=
      { model := .sterileNeutrino,
        detector := none,
        massFromKeV := 30,
        massToKeV := 30,
        coupling := "|U_e4|^2",
        couplingValue := 0.1,
        effect := .suppression,
        sizePercent := some 7.3,
        kinkKeV := some 126,
        region := "highest-energy bins of the analysis window",
        obtained := "computed ratio of the sterile-neutrino to the standard spectrum",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- Pseudoscalar-mediator benchmark: suppression of the spectrum. -/
def Rfdd950c06749b237 : Record SpectrumDistortion :=
  { value :=
      { model := .pseudoscalarMediator,
        detector := none,
        massFromKeV := 30,
        massToKeV := 90,
        coupling := "g_X",
        couplingValue := 1,
        effect := .suppression,
        sizePercent := none,
        kinkKeV := none,
        region := "across the spectrum, larger at higher reconstructed energy for lighter mediators",
        obtained := "computed ratio of the spectrum with mediator emission to the standard spectrum",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- Vector-mediator benchmark: suppression of the spectrum. -/
def Rb80b5812df6402c9 : Record SpectrumDistortion :=
  { value :=
      { model := .vectorMediator,
        detector := none,
        massFromKeV := 30,
        massToKeV := 90,
        coupling := "g_X",
        couplingValue := 1,
        effect := .suppression,
        sizePercent := none,
        kinkKeV := none,
        region := "across the spectrum, generally stronger than for the pseudoscalar",
        obtained := "computed ratio of the spectrum with mediator emission to the standard spectrum",
        source := "this paper" },
    intake := arXiv_2612_10633_intake }

/-- A projected bound probes a model with the slope fixed by CVC when all of
    these hold:
    - it is a reported expected bound for that model;
    - its coupling limit is positive;
    - the shape-factor slope is held fixed by the CVC relation. -/
def ProjectedCouplingBound.probesWithCVCSlope (b : ProjectedCouplingBound)
    (m : NewPhysicsModel) : Bool :=
  b.model == m && b.slope.isFixedByCVC && b.upperLimit.isPositive

/-- A computed distortion is a distortion of the spectrum by the given model. -/
def SpectrumDistortion.distortsFor (d : SpectrumDistortion) (m : NewPhysicsModel) : Bool :=
  d.model == m && d.effect.distorts

/-- Claim 4: With the shape factor fixed by the conserved-vector-current relation, the same spectrum can probe light new physics including a keV-scale sterile neutrino mixed with $ν_e$ and neutrinophilic pseudoscalar or vector mediators, each of which distorts the $β$ decay spectrum

    "Can probe" is read as the paper's own criterion: an expected 90% CL bound
    is reported for the model, with the slope held at its CVC value.
    "Distorts" is read as the computed benchmark spectrum differing from the
    standard one.

    not stated: keV-scale: the paper gives no mass range defining "keV-scale"; the recorded masses are given in keV.
    not stated: light: the paper gives no mass criterion for "light". -/
theorem arXiv_2612_10633_claim_4 :
    R8e7e0ad29963432b.value.probesWithCVCSlope .sterileNeutrino = true ∧
    R4554be241225e6eb.value.probesWithCVCSlope .sterileNeutrino = true ∧
    R8a81abd478014604.value.probesWithCVCSlope .pseudoscalarMediator = true ∧
    Rb74c5cf38fc4029a.value.probesWithCVCSlope .vectorMediator = true ∧
    Re35e870094a6d592.value.distortsFor .sterileNeutrino = true ∧
    Rfdd950c06749b237.value.distortsFor .pseudoscalarMediator = true ∧
    Rb80b5812df6402c9.value.distortsFor .vectorMediator = true := by
  decide +kernel

end Organum
