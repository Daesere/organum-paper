import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7214274932_intake : Intake :=
  { source := "sha256:7e30d1a4903f34f458e8bc1fa3626b340e12e1bee2a10a76c81a41fe96f70362", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Words of the claims that the paper gives no test for (all in claim 4):

not stated: essential: only two alternative preparations were compared; the paper gives no test that pre-formation is necessary in general.
not stated: high: the paper gives no threshold for a high DET efficiency; it compares output currents only.
not stated: owing to the favorable adsorption orientation of HRP on AuNPs and reduced risk of enzyme denaturation: the paper measures neither orientation nor denaturation; it offers these causes only as "probably".
-/

/-- How an enzyme is brought onto an electrode support. No library word covers
    enzyme immobilization routes. -/
inductive EnzymeImmobilizationRoute where
  /-- the enzyme is first adsorbed on nanoparticles in dispersion, and the preformed
      enzyme-nanoparticle complexes are then applied to the support. -/
  | preformedEnzymeNanoparticleComplex
  /-- the enzyme solution is applied directly to the support, with no nanoparticles. -/
  | enzymeDirectlyOnSupport
  /-- nanoparticles are applied to the support first, and the enzyme solution is applied afterwards. -/
  | enzymeAfterNanoparticleDeposition
  deriving DecidableEq, Repr

/-- The conductive support carrying an immobilized enzyme layer. -/
inductive ElectrodeSupport where
  /-- a bare indium-tin oxide (ITO) glass electrode. -/
  | bareITO
  /-- multi-walled carbon nanotubes heat-fixed on an alkylsilane-treated ITO electrode. -/
  | mwcntOnSilanizedITO
  deriving DecidableEq, Repr

/-- How an enzyme electrode was built: the route, the support, and the loadings as stated.
    `none` means the paper gives no value. -/
structure EnzymeElectrodeBuild where
  /-- how the enzyme was immobilized. -/
  route : EnzymeImmobilizationRoute
  /-- the support. -/
  support : ElectrodeSupport
  /-- the enzyme. -/
  enzyme : String
  /-- the nanoparticles used, if any. -/
  nanoparticle : Option String
  /-- loading of nanoparticles (or nanocomplex particles) per geometrical area, in `particleLoadingUnit`. -/
  particleLoading : Option Rat
  /-- the unit of `particleLoading`. -/
  particleLoadingUnit : String
  /-- loading of enzyme molecules per geometrical area, in `enzymeLoadingUnit`. -/
  enzymeLoading : Option Rat
  /-- the unit of `enzymeLoading`. -/
  enzymeLoadingUnit : String
  deriving Repr

/-- A reference electrode against which a potential is stated. -/
inductive ReferenceElectrode where
  /-- silver/silver chloride electrode filled with saturated KCl. -/
  | agAgClSaturatedKCl
  deriving DecidableEq, Repr

/-- The buffering agent of an aqueous working solution. -/
inductive BufferingAgent where
  /-- phosphate buffer. -/
  | phosphate
  /-- another buffer, named. -/
  | other (name : String)
  deriving DecidableEq, Repr

/-- The conditions under which electrodes were operated amperometrically at a fixed potential. -/
structure AmperometricOperatingCondition where
  /-- the electrodes operated. -/
  electrodes : String
  /-- the applied potential, in volts against `reference`. -/
  appliedPotentialV : Rat
  /-- the reference electrode. -/
  reference : ReferenceElectrode
  /-- the buffer of the working solution. -/
  buffer : BufferingAgent
  /-- the buffer concentration in mol per litre, when stated. -/
  bufferConcentrationMolPerL : Option Rat
  /-- the pH of the working solution. -/
  pH : Rat
  /-- the temperature as stated. -/
  temperature : String
  /-- where the conditions come from. -/
  source : String
  deriving Repr

/-- The direction of a faradaic current. -/
inductive CurrentDirection where
  /-- cathodic (reduction) current. -/
  | reduction
  /-- anodic (oxidation) current. -/
  | oxidation
  deriving DecidableEq, Repr

/-- A stated upper bound on the time for an electrode current to reach a new steady
    state after a step change of analyte concentration. -/
structure StatedSettlingTimeBound where
  /-- the electrodes concerned. -/
  electrodes : String
  /-- the analyte added. -/
  analyte : String
  /-- the direction of the current, when stated with the bound. -/
  direction : Option CurrentDirection
  /-- what starts the transient. -/
  trigger : String
  /-- whether the solution was continuously stirred, when stated. -/
  continuousStirring : Option Bool
  /-- stirring rate in revolutions per second, when stated. -/
  stirringRateRevPerSecond : Option Rat
  /-- whether the stirring rate is stated as approximate ("ca."). -/
  stirringRateApproximate : Bool
  /-- the stated bound, in seconds. -/
  withinSeconds : Rat
  /-- what the paper says limits the response time, when stated. -/
  statedLimitation : Option String
  /-- the operating conditions. -/
  conditions : String
  /-- where the bound comes from. -/
  source : String
  deriving Repr

/-- The current a control electrode gives, as the paper states it in words. -/
inductive StatedControlCurrent where
  /-- the paper states no current was observed. -/
  | noneObserved
  /-- the paper states the current was negligible. -/
  | negligible
  /-- the paper states a current was observed. -/
  | observed
  deriving DecidableEq, Repr

/-- The response of a control electrode, carrying no enzyme, to an analyte, as stated. -/
structure ControlElectrodeResponse where
  /-- the control electrode. -/
  electrode : String
  /-- its support. -/
  support : ElectrodeSupport
  /-- whether it carries enzyme. -/
  carriesEnzyme : Bool
  /-- the analyte. -/
  analyte : String
  /-- the process whose current is reported. -/
  process : String
  /-- the stated outcome. -/
  outcome : StatedControlCurrent
  /-- the conditions. -/
  conditions : String
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- The linear sensitivity of an enzyme electrode: the stated slope of its calibration
    curve in a low-concentration region. -/
structure LinearSensitivityResult where
  /-- the electrode. -/
  build : EnzymeElectrodeBuild
  /-- the analyte. -/
  analyte : String
  /-- how the paper defines the sensitivity. -/
  definition : String
  /-- upper end of the low-concentration region in µmol per litre, when stated. -/
  lowRegionUpperBoundMicromolPerL : Option Rat
  /-- where the upper end of the region is stated. -/
  lowRegionBoundBasis : String
  /-- the sensitivity value. -/
  sensitivity : Rat
  /-- its unit. -/
  unit : String
  /-- the measurement conditions. -/
  conditions : String
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- A limit of detection stated for an electrode. -/
structure DetectionLimitEstimate where
  /-- the electrode. -/
  build : EnzymeElectrodeBuild
  /-- the analyte. -/
  analyte : String
  /-- the limit of detection. -/
  lod : Rat
  /-- its unit. -/
  unit : String
  /-- how it was estimated; `none` when not stated. -/
  method : Option String
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- An output quantity of a sensor electrode. -/
inductive ElectrodeOutputQuantity where
  /-- the output current to the analyte. -/
  | outputCurrent
  /-- the linear sensitivity (calibration slope in the low concentration region). -/
  | linearSensitivity
  deriving DecidableEq, Repr

/-- How a quantity depends on a loaded amount, as a paper states it in words. Differs from
    the library's `ReportedTrendDirection` (increasing/decreasing) by also covering a
    roughly proportional rise and a nearly flat dependence. -/
inductive StatedLoadingDependence where
  /-- the quantity rises with the loaded amount. -/
  | increasing
  /-- the quantity rises roughly in proportion to the loaded amount. -/
  | roughlyProportional
  /-- the quantity is almost independent of the loaded amount. -/
  | almostIndependent
  deriving DecidableEq, Repr

/-- A stated dependence of an electrode output on the loaded amount of its functional unit. -/
structure LoadingDependenceStatement where
  /-- the quantity. -/
  quantity : ElectrodeOutputQuantity
  /-- the immobilization route. -/
  route : EnzymeImmobilizationRoute
  /-- the support. -/
  support : ElectrodeSupport
  /-- the stated dependence. -/
  dependence : StatedLoadingDependence
  /-- the loading up to which the dependence is stated, when given, in `loadingUnit`. -/
  loadingUpTo : Option Rat
  /-- whether that bound is stated as approximate. -/
  loadingBoundApproximate : Bool
  /-- the loading unit. -/
  loadingUnit : String
  /-- where the underlying values are shown. -/
  basis : String
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- An electron microscopy technique. -/
inductive ElectronMicroscopyTechnique where
  /-- transmission electron microscopy. -/
  | transmission
  /-- field emission scanning electron microscopy. -/
  | scanningFieldEmission
  deriving DecidableEq, Repr

/-- The arrangement of immobilized particles seen in microscopy, as stated. -/
inductive ObservedParticleArrangement where
  /-- particles lie apart, not contacting each other. -/
  | separateWithoutMutualContact
  /-- particles are aggregated. -/
  | aggregated
  deriving DecidableEq, Repr

/-- A microscopic observation of how particles are arranged on a support at a given loading. -/
structure ParticleArrangementObservation where
  /-- the techniques used. -/
  techniques : List ElectronMicroscopyTechnique
  /-- what was imaged with each technique. -/
  specimen : String
  /-- the immobilization route. -/
  route : EnzymeImmobilizationRoute
  /-- the support. -/
  support : ElectrodeSupport
  /-- the loading, in `loadingUnit`. -/
  particleLoading : Rat
  /-- the loading unit. -/
  loadingUnit : String
  /-- the stated arrangement. -/
  arrangement : ObservedParticleArrangement
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- A magnitude relation between two outputs, as stated in words. -/
inductive StatedMagnitudeRelation where
  /-- an order of magnitude lower. -/
  | orderOfMagnitudeLower
  /-- of a similar order. -/
  | similarOrder
  deriving DecidableEq, Repr

/-- A stated comparison of the output of one electrode with that of a reference electrode. -/
structure StatedOutputComparison where
  /-- the electrode compared. -/
  subject : EnzymeElectrodeBuild
  /-- the electrode it is compared with. -/
  reference : EnzymeElectrodeBuild
  /-- the quantity compared. -/
  quantity : ElectrodeOutputQuantity
  /-- the stated relation of the subject to the reference. -/
  relation : StatedMagnitudeRelation
  /-- where the underlying values are shown. -/
  basis : String
  /-- where it comes from. -/
  source : String
  deriving Repr

/-- unit of nanocomplex or nanoparticle loading used in this paper. -/
private def w7214ParticleUnit : String :=
  "10^11 particles per cm^2 of geometrical electrode area"

/-- unit of enzyme loading used in this paper. -/
private def w7214EnzymeUnit : String :=
  "10^12 HRP molecules per cm^2 of geometrical electrode area"

/-- unit of linear sensitivity. -/
private def w7214SensitivityUnit : String :=
  "A cm^-2 L mol^-1 (per geometrical electrode area)"

/-- unit of the limit of detection. -/
private def w7214LodUnit : String := "µmol L^-1"

/-- the source of the measurements. -/
private def w7214Source : String :=
  "this paper, measured by the authors"

/-- the conditions of the hydrogen peroxide calibrations. -/
private def w7214Calibration : String :=
  "amperometry at +0.20 V vs. Ag/AgCl (saturated KCl) in pH 6.8 phosphate buffer (0.10 mol/L) at room temperature, stepwise additions of hydrogen peroxide stock under stirring"

/-- Operating conditions of the electrodes. -/
def R8139c5eb7acb93e4 : Record AmperometricOperatingCondition :=
  { value :=
      { electrodes := "HRP-AuNP nanocomplex electrodes and the other HRP electrodes of the study",
        appliedPotentialV := 0.20, reference := .agAgClSaturatedKCl,
        buffer := .phosphate, bufferConcentrationMolPerL := some 0.10, pH := 6.8,
        temperature := "room temperature", source := w7214Source },
    intake := W7214274932_intake }

/-- Time to a new steady state after hydrogen peroxide additions, from the experimental section. -/
def R6149ac608404db81 : Record StatedSettlingTimeBound :=
  { value :=
      { electrodes := "the biosensor electrodes of the study",
        analyte := "hydrogen peroxide", direction := none,
        trigger := "successive addition of aliquots of hydrogen peroxide stock solution to the working buffer",
        continuousStirring := some true, stirringRateRevPerSecond := some 5,
        stirringRateApproximate := true, withinSeconds := 30,
        statedLimitation := some "mainly limited by the stirring of the solution",
        conditions := w7214Calibration, source := w7214Source },
    intake := W7214274932_intake }

/-- Time to the stationary reduction current, from the results section. -/
def Ra4a37bae4280c04e : Record StatedSettlingTimeBound :=
  { value :=
      { electrodes := "all the nanocomplex-carrying electrodes, on bare and on MWCNT-carrying ITO",
        analyte := "hydrogen peroxide", direction := some CurrentDirection.reduction,
        trigger := "each step addition of the stock hydrogen peroxide solution",
        continuousStirring := none, stirringRateRevPerSecond := none,
        stirringRateApproximate := false, withinSeconds := 10,
        statedLimitation := some "dominantly governed by the mixing and equalization of the solution",
        conditions := w7214Calibration, source := w7214Source },
    intake := W7214274932_intake }

/-- Bare ITO without nanocomplex: no direct electrolysis current of hydrogen peroxide. -/
def R7d3d7d20bfcdf7aa : Record ControlElectrodeResponse :=
  { value :=
      { electrode := "ITO electrode without nanocomplex", support := .bareITO,
        carriesEnzyme := false, analyte := "hydrogen peroxide",
        process := "direct electrolysis of hydrogen peroxide", outcome := .noneObserved,
        conditions := w7214Calibration, source := w7214Source },
    intake := W7214274932_intake }

/-- MWCNT/ITO without nanocomplex: no direct electrolysis current of hydrogen peroxide. -/
def R1bf22a1d1d93aa36 : Record ControlElectrodeResponse :=
  { value :=
      { electrode := "MWCNT/ITO electrode without nanocomplex", support := .mwcntOnSilanizedITO,
        carriesEnzyme := false, analyte := "hydrogen peroxide",
        process := "direct electrolysis of hydrogen peroxide", outcome := .noneObserved,
        conditions := w7214Calibration, source := w7214Source },
    intake := W7214274932_intake }

/-- Linear sensitivity of the nanocomplex/MWCNT electrode at the loading where it is stated. -/
def R8d81c638ad19da6a : Record LinearSensitivityResult :=
  { value :=
      { build :=
          { route := .preformedEnzymeNanoparticleComplex, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := some "gold nanoparticles",
            particleLoading := some 22, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := none, enzymeLoadingUnit := w7214EnzymeUnit },
        analyte := "hydrogen peroxide",
        definition := "slope of the linear region in the low concentration region",
        lowRegionUpperBoundMicromolPerL := some 20,
        lowRegionBoundBasis := "stated in the abstract only; the body does not restate the upper end of the region",
        sensitivity := 5.5, unit := w7214SensitivityUnit,
        conditions := w7214Calibration, source := w7214Source },
    intake := W7214274932_intake }

/-- Limit of detection of the nanocomplex/MWCNT electrode. -/
def Rde22288a22a92574 : Record DetectionLimitEstimate :=
  { value :=
      { build :=
          { route := .preformedEnzymeNanoparticleComplex, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := some "gold nanoparticles",
            particleLoading := some 22, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := none, enzymeLoadingUnit := w7214EnzymeUnit },
        analyte := "hydrogen peroxide", lod := 0.03, unit := w7214LodUnit,
        method := none, source := w7214Source },
    intake := W7214274932_intake }

/-- Output current against nanocomplex loading on bare ITO. -/
def R6cf150da83c09abf : Record LoadingDependenceStatement :=
  { value :=
      { quantity := .outputCurrent, route := .preformedEnzymeNanoparticleComplex,
        support := .bareITO, dependence := .almostIndependent,
        loadingUpTo := none, loadingBoundApproximate := false, loadingUnit := w7214ParticleUnit,
        basis := "calibration curves shown only in a figure", source := w7214Source },
    intake := W7214274932_intake }

/-- Output current against nanocomplex loading on MWCNT/ITO. -/
def R7a3be6597c451e71 : Record LoadingDependenceStatement :=
  { value :=
      { quantity := .outputCurrent, route := .preformedEnzymeNanoparticleComplex,
        support := .mwcntOnSilanizedITO, dependence := .increasing,
        loadingUpTo := none, loadingBoundApproximate := false, loadingUnit := w7214ParticleUnit,
        basis := "calibration curves shown only in a figure", source := w7214Source },
    intake := W7214274932_intake }

/-- Linear sensitivity against nanocomplex loading on MWCNT/ITO. -/
def R0ac581d5895c99ac : Record LoadingDependenceStatement :=
  { value :=
      { quantity := .linearSensitivity, route := .preformedEnzymeNanoparticleComplex,
        support := .mwcntOnSilanizedITO, dependence := .roughlyProportional,
        loadingUpTo := some 10, loadingBoundApproximate := true, loadingUnit := w7214ParticleUnit,
        basis := "sensitivities shown only in a figure", source := w7214Source },
    intake := W7214274932_intake }

/-- Electron microscopy of the nanocomplex/MWCNT layer at the lowest loading. -/
def R701d45904e5fb8eb : Record ParticleArrangementObservation :=
  { value :=
      { techniques := [ElectronMicroscopyTechnique.transmission,
                       ElectronMicroscopyTechnique.scanningFieldEmission],
        specimen := "TEM: the nanocomplex/MWCNT layer peeled off the base electrode; SEM: the nanocomplex/MWCNT-carrying electrode itself",
        route := .preformedEnzymeNanoparticleComplex, support := .mwcntOnSilanizedITO,
        particleLoading := 1.9, loadingUnit := w7214ParticleUnit,
        arrangement := .separateWithoutMutualContact, source := w7214Source },
    intake := W7214274932_intake }

/-- HRP applied after AuNP deposition on MWCNT, compared with the nanocomplex/MWCNT electrode. -/
def R9f87668d70dd2643 : Record StatedOutputComparison :=
  { value :=
      { subject :=
          { route := .enzymeAfterNanoparticleDeposition, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := some "gold nanoparticles",
            particleLoading := some 1.9, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := some 2.9, enzymeLoadingUnit := w7214EnzymeUnit },
        reference :=
          { route := .preformedEnzymeNanoparticleComplex, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := some "gold nanoparticles",
            particleLoading := some 1.9, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := some 2.9, enzymeLoadingUnit := w7214EnzymeUnit },
        quantity := .outputCurrent, relation := .orderOfMagnitudeLower,
        basis := "calibration graph shown only in a figure", source := w7214Source },
    intake := W7214274932_intake }

/-- HRP adsorbed directly on MWCNT, compared with the nanocomplex/MWCNT electrode. -/
def Rc88d4f6a94a4798e : Record StatedOutputComparison :=
  { value :=
      { subject :=
          { route := .enzymeDirectlyOnSupport, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := none,
            particleLoading := none, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := some 2.9, enzymeLoadingUnit := w7214EnzymeUnit },
        reference :=
          { route := .preformedEnzymeNanoparticleComplex, support := .mwcntOnSilanizedITO,
            enzyme := "horseradish peroxidase", nanoparticle := some "gold nanoparticles",
            particleLoading := some 1.9, particleLoadingUnit := w7214ParticleUnit,
            enzymeLoading := some 2.9, enzymeLoadingUnit := w7214EnzymeUnit },
        quantity := .outputCurrent, relation := .orderOfMagnitudeLower,
        basis := "calibration graph shown only in a figure", source := w7214Source },
    intake := W7214274932_intake }

/-- Claim 1: The biosensors gave DET response to H2O2 at +0.20 V vs. Ag/AgCl under continuous stirring conditions in a pH 6.8 phosphate buffer within 30 s.

    The electrodes were run at +0.20 V vs. Ag/AgCl in pH 6.8 phosphate buffer. Under
    continuous stirring the current reached a new steady state within 30 s, and the
    nanocomplex electrodes gave a reduction current reaching the stationary state within
    10 s. The response is read as DET by the paper's own test: under the same conditions,
    the ITO and MWCNT/ITO electrodes without enzyme gave no current from direct
    electrolysis of H2O2. -/
theorem W7214274932_claim_1 :
    R8139c5eb7acb93e4.value.appliedPotentialV = 0.20 ∧
    R8139c5eb7acb93e4.value.reference = .agAgClSaturatedKCl ∧
    R8139c5eb7acb93e4.value.buffer = .phosphate ∧
    R8139c5eb7acb93e4.value.pH = 6.8 ∧
    R6149ac608404db81.value.continuousStirring = some true ∧
    ¬ ((30 : Rat) < R6149ac608404db81.value.withinSeconds) ∧
    Ra4a37bae4280c04e.value.direction = some CurrentDirection.reduction ∧
    ¬ ((30 : Rat) < Ra4a37bae4280c04e.value.withinSeconds) ∧
    R7d3d7d20bfcdf7aa.value.support = .bareITO ∧
    R7d3d7d20bfcdf7aa.value.carriesEnzyme = false ∧
    R7d3d7d20bfcdf7aa.value.outcome = .noneObserved ∧
    R1bf22a1d1d93aa36.value.support = .mwcntOnSilanizedITO ∧
    R1bf22a1d1d93aa36.value.carriesEnzyme = false ∧
    R1bf22a1d1d93aa36.value.outcome = .noneObserved := by
  decide +kernel

/-- Claim 2: The linear sensitivity in the low H2O2 concentration region (up to 20 μmol L -1 ) increased with the amount of nanocomplex introduced up to 5.5 A cm -2 L mol -1 (LOD down to 0.03 μmol L -1 ), in contrast to direct immobilization on bare ITO electrodes, where the response was almost independent of the loaded amount.

    On MWCNT/ITO the output current is stated to increase with the nanocomplex loading,
    and the linear sensitivity is stated to rise roughly proportionally up to about
    10 x 10^11 cm^-2. At 22 x 10^11 cm^-2 the linear sensitivity is 5.5 A cm^-2 L mol^-1
    and the LOD is 0.03 µmol L^-1. On bare ITO the output current is stated to be almost
    independent of the loading. The 20 µmol L^-1 upper end of the low region is stated
    only in the abstract. Sensitivities at the other loadings are shown only in a figure. -/
theorem W7214274932_claim_2 :
    R8d81c638ad19da6a.value.build.route = .preformedEnzymeNanoparticleComplex ∧
    R8d81c638ad19da6a.value.build.support = .mwcntOnSilanizedITO ∧
    R8d81c638ad19da6a.value.lowRegionUpperBoundMicromolPerL = some 20 ∧
    R8d81c638ad19da6a.value.build.particleLoading = some 22 ∧
    R8d81c638ad19da6a.value.sensitivity = 5.5 ∧
    Rde22288a22a92574.value.build.support = .mwcntOnSilanizedITO ∧
    Rde22288a22a92574.value.build.particleLoading = some 22 ∧
    Rde22288a22a92574.value.lod = 0.03 ∧
    R7a3be6597c451e71.value.quantity = .outputCurrent ∧
    R7a3be6597c451e71.value.route = .preformedEnzymeNanoparticleComplex ∧
    R7a3be6597c451e71.value.support = .mwcntOnSilanizedITO ∧
    R7a3be6597c451e71.value.dependence = .increasing ∧
    R0ac581d5895c99ac.value.quantity = .linearSensitivity ∧
    R0ac581d5895c99ac.value.route = .preformedEnzymeNanoparticleComplex ∧
    R0ac581d5895c99ac.value.support = .mwcntOnSilanizedITO ∧
    R0ac581d5895c99ac.value.dependence = .roughlyProportional ∧
    R6cf150da83c09abf.value.quantity = .outputCurrent ∧
    R6cf150da83c09abf.value.route = .preformedEnzymeNanoparticleComplex ∧
    R6cf150da83c09abf.value.support = .bareITO ∧
    R6cf150da83c09abf.value.dependence = .almostIndependent := by
  decide +kernel

/-- Claim 3: Electron microscopic observations confirmed that the nanocomplexes were individually distributed on MWCNTs in the low-loading region, consistent with effective electrical wiring to the base electrode.

    TEM and SEM at a loading of 1.9 x 10^11 cm^-2 show the nanocomplexes on the MWCNTs
    without contacting each other. The paper's criterion for wiring is the linear
    sensitivity rising in proportion to loading, which it reads as almost all loaded
    nanocomplexes being wired. That holds below about 10 x 10^11 cm^-2, and the imaged
    loading lies below this bound. -/
theorem W7214274932_claim_3 :
    R701d45904e5fb8eb.value.techniques =
      [ElectronMicroscopyTechnique.transmission, ElectronMicroscopyTechnique.scanningFieldEmission] ∧
    R701d45904e5fb8eb.value.route = .preformedEnzymeNanoparticleComplex ∧
    R701d45904e5fb8eb.value.support = .mwcntOnSilanizedITO ∧
    R701d45904e5fb8eb.value.arrangement = .separateWithoutMutualContact ∧
    R0ac581d5895c99ac.value.quantity = .linearSensitivity ∧
    R0ac581d5895c99ac.value.support = .mwcntOnSilanizedITO ∧
    R0ac581d5895c99ac.value.dependence = .roughlyProportional ∧
    R0ac581d5895c99ac.value.loadingUpTo = some 10 ∧
    R701d45904e5fb8eb.value.particleLoading < 10 := by
  decide +kernel

/-- Claim 4: Comparison with electrodes prepared by direct adsorption of HRP onto MWCNT and AuNP/MWCNT systems demonstrated that pre-formation of the HRP-AuNP nanocomplex is essential for achieving high DET efficiency, owing to the favorable adsorption orientation of HRP on AuNPs and reduced risk of enzyme denaturation.

    Proved part: the same HRP and AuNP amounts were loaded on MWCNT in each case. The HRP
    applied onto AuNP-decorated MWCNT and the HRP adsorbed directly on MWCNT both give an
    output current stated to be an order of magnitude lower than the pre-formed
    nanocomplex on MWCNT.
    not stated: essential: only two alternative preparations were compared; the paper gives no test that pre-formation is necessary in general.
    not stated: high: the paper gives no threshold for a high DET efficiency; it compares output currents only.
    not stated: owing to the favorable adsorption orientation of HRP on AuNPs and reduced risk of enzyme denaturation: the paper measures neither orientation nor denaturation; it offers these causes only as "probably". -/
theorem W7214274932_claim_4 :
    R9f87668d70dd2643.value.subject.route = .enzymeAfterNanoparticleDeposition ∧
    R9f87668d70dd2643.value.subject.support = .mwcntOnSilanizedITO ∧
    R9f87668d70dd2643.value.reference.route = .preformedEnzymeNanoparticleComplex ∧
    R9f87668d70dd2643.value.reference.support = .mwcntOnSilanizedITO ∧
    R9f87668d70dd2643.value.subject.enzymeLoading = R9f87668d70dd2643.value.reference.enzymeLoading ∧
    R9f87668d70dd2643.value.subject.particleLoading = R9f87668d70dd2643.value.reference.particleLoading ∧
    R9f87668d70dd2643.value.quantity = .outputCurrent ∧
    R9f87668d70dd2643.value.relation = .orderOfMagnitudeLower ∧
    Rc88d4f6a94a4798e.value.subject.route = .enzymeDirectlyOnSupport ∧
    Rc88d4f6a94a4798e.value.subject.support = .mwcntOnSilanizedITO ∧
    Rc88d4f6a94a4798e.value.reference.route = .preformedEnzymeNanoparticleComplex ∧
    Rc88d4f6a94a4798e.value.reference.support = .mwcntOnSilanizedITO ∧
    Rc88d4f6a94a4798e.value.subject.enzymeLoading = Rc88d4f6a94a4798e.value.reference.enzymeLoading ∧
    Rc88d4f6a94a4798e.value.quantity = .outputCurrent ∧
    Rc88d4f6a94a4798e.value.relation = .orderOfMagnitudeLower := by
  decide +kernel

end Organum
