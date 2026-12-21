import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3046196661_intake : Intake :=
  { source := "sha256:b80b94afbeba916ff4da488d4b9607d07edb598c2d0013aa890f0528a632c88e", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4db4e3623195", submitter := "organum-reader" }

/-- Where an experiment on tumour cells was run. `cellCulture`: cells treated in culture
    (in vitro). `xenograftMice`: human tumour cells grown as subcutaneous xenografts in mice
    and treated in the animal (in vivo). -/
inductive InVitroOrXenograft where
  /-- cultured cells treated in vitro. -/
  | cellCulture
  /-- tumour xenografts in mice treated in vivo. -/
  | xenograftMice
  deriving DecidableEq, Repr

/-- The variable along which a paper reports a trend: the dose or concentration of the
    agent, or the length of exposure to it. -/
inductive TrendAxis where
  /-- the dose or concentration of the agent. -/
  | dose
  /-- the length of exposure to the agent. -/
  | exposureTime
  deriving DecidableEq, Repr

/-- The direction in which a measured quantity moves as the trend variable increases. -/
inductive QualitativeDirection where
  /-- the quantity goes up. -/
  | increased
  /-- the quantity goes down. -/
  | decreased
  deriving DecidableEq, Repr

/-- A molecule whose expression a tumour study reports: the anti-apoptotic protein Bcl-2,
    vascular endothelial growth factor (VEGF), or the apoptotic protease caspase-3. -/
inductive ApoptosisAngiogenesisMolecule where
  /-- Bcl-2. -/
  | bclTwo
  /-- vascular endothelial growth factor. -/
  | vegf
  /-- caspase-3. -/
  | caspaseThree
  deriving DecidableEq, Repr

/-- How an expression level was read out: messenger RNA by reverse transcription
    quantitative PCR, protein by western blot, or protein in tissue sections by
    immunohistochemical staining. -/
inductive ExpressionAssayReadout where
  /-- mRNA level by RT-qPCR. -/
  | messengerRna
  /-- protein level by western blot. -/
  | proteinImmunoblot
  /-- protein in tissue sections by immunohistochemistry. -/
  | tissueImmunostaining
  deriving DecidableEq, Repr

/-- A trend that a paper states in words, without numbers: as the dose (or the exposure
    time) increased, a measured quantity went up or down. It differs from the library's
    `GroupMeanWithSpread`, which holds a printed group mean: here only the stated direction
    is kept, because the numbers are only in figures. `none` marks what the text does not
    say. -/
structure ReportedQualitativeTrend where
  /-- whether the experiment was in culture or in xenograft mice. -/
  system : InVitroOrXenograft
  /-- the cells or tissue measured. -/
  material : String
  /-- how the quantity was measured. -/
  assay : String
  /-- the quantity measured. -/
  measured : String
  /-- the molecule, when the quantity is an expression level. -/
  target : Option ApoptosisAngiogenesisMolecule
  /-- the expression readout, when the quantity is an expression level. -/
  readout : Option ExpressionAssayReadout
  /-- doses, exposure and timing as the paper gives them. -/
  conditions : String
  /-- the variable the trend runs along. -/
  along : TrendAxis
  /-- the direction the quantity moves as that variable increases. -/
  direction : QualitativeDirection
  /-- whether the paper describes the change as gradual or incremental. `false` means
      it is not so described, not that it is not gradual. -/
  describedGradual : Bool
  /-- whether the dose series includes an untreated group, when the paper says. -/
  seriesIncludesUntreatedControl : Option Bool
  /-- whether the paper states the treated groups differ significantly from the
      untreated group; `none` when it states no test for this comparison. -/
  significantVersusControl : Option Bool
  /-- the P-value bound the paper states for this result, if any. -/
  statedPBelow : Option Rat
  /-- where the finding comes from. -/
  source : String
  deriving Repr

/-- A group of cell-cycle phases as read by DNA-content flow cytometry. -/
inductive CellCyclePhaseGroup where
  /-- the G0/G1 phase. -/
  | restingOrFirstGap
  /-- the S phase. -/
  | synthesis
  /-- the G2/M phase. -/
  | secondGapOrMitosis
  deriving DecidableEq, Repr

/-- A cell-cycle result stated in words: the phase in which treated cells are said to be
    arrested, and the phases whose share of cells is said to rise or fall. -/
structure CellCyclePhaseShift where
  /-- whether the experiment was in culture or in xenograft mice. -/
  system : InVitroOrXenograft
  /-- the cells measured. -/
  material : String
  /-- how the cell cycle was measured. -/
  assay : String
  /-- doses and timing as the paper gives them. -/
  conditions : String
  /-- the phase in which cells are said to be arrested, if any. -/
  arrestedPhase : Option CellCyclePhaseGroup
  /-- phases whose share of cells is said to increase. -/
  increasedPhases : List CellCyclePhaseGroup
  /-- phases whose share of cells is said to decrease. -/
  decreasedPhases : List CellCyclePhaseGroup
  /-- where the finding comes from. -/
  source : String
  deriving Repr

/-- The outcome of comparing treated groups with the untreated group. -/
inductive VersusControlOutcome where
  /-- the treated groups are lower than the untreated group. -/
  | belowControl
  /-- the treated groups are higher than the untreated group. -/
  | aboveControl
  /-- no significant difference from the untreated group. -/
  | noSignificantDifference
  deriving DecidableEq, Repr

/-- A comparison of treated groups with the untreated group stated in words, without
    numbers. Unlike `ReportedQualitativeTrend` it states no direction along a dose series,
    only where all treated groups stand relative to the untreated group. -/
structure ReportedVersusControl where
  /-- whether the experiment was in culture or in xenograft mice. -/
  system : InVitroOrXenograft
  /-- the cells or tissue measured. -/
  material : String
  /-- how the quantity was measured. -/
  assay : String
  /-- the quantity compared. -/
  measured : String
  /-- doses and timing as the paper gives them. -/
  conditions : String
  /-- the stated outcome. -/
  outcome : VersusControlOutcome
  /-- whether the paper states the difference is significant; `none` when not stated. -/
  significantVersusControl : Option Bool
  /-- where the finding comes from. -/
  source : String
  deriving Repr

/-- A serum chemistry marker of liver or kidney function. -/
inductive SerumChemistryMarker where
  /-- alanine aminotransferase (ALT). -/
  | alanineAminotransferase
  /-- aspartate aminotransferase (AST). -/
  | aspartateAminotransferase
  /-- creatinine (Cr). -/
  | creatinine
  /-- blood urea nitrogen (BUN). -/
  | bloodUreaNitrogen
  deriving DecidableEq, Repr

/-- A stated significance comparison of serum chemistry markers between treated animals
    and the untreated group, with the purpose the paper gives for measuring them. -/
structure SerumChemistryControlTest where
  /-- the animals tested. -/
  population : String
  /-- the markers the comparison covers. -/
  markers : List SerumChemistryMarker
  /-- why the paper says the markers were measured. -/
  statedPurpose : String
  /-- sampling and comparison as the paper gives them. -/
  conditions : String
  /-- the stated outcome. -/
  outcome : VersusControlOutcome
  /-- the bound the paper states that all P values exceed, if any. -/
  statedPAbove : Option Rat
  /-- the test used for this comparison, when the paper names it. -/
  test : Option String
  /-- where the finding comes from. -/
  source : String
  deriving Repr

/-- One serum marker's printed mean and spread in one group. -/
structure SerumChemistryValue where
  /-- the marker. -/
  marker : SerumChemistryMarker
  /-- the unit as printed in the column head. -/
  unitAsPrinted : String
  /-- the printed mean. -/
  mean : Rat
  /-- the printed spread after the plus-minus sign. -/
  spread : Rat
  deriving Repr

/-- One row of a table of serum chemistry by treatment group in mice. The dose is kept
    as printed in the table, and separately as given in the methods, since the two may
    differ. -/
structure SerumChemistryGroupRow where
  /-- the animals. -/
  population : String
  /-- the dose printed in the table's dose column. -/
  doseAsPrinted : Rat
  /-- the unit of the dose column as printed. -/
  doseUnitAsPrinted : String
  /-- the dose of this group as the methods give it, in mg/kg/day. -/
  doseInMethods : Option Rat
  /-- how the dose readings relate. -/
  doseNote : String
  /-- number of mice in the group, as printed. -/
  mice : Nat
  /-- the printed marker values. -/
  values : List SerumChemistryValue
  /-- what the spread is, as the table states. -/
  spreadKind : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The trend runs along `v` and the quantity falls. -/
abbrev TrendFallsAlong (r : ReportedQualitativeTrend) (v : TrendAxis) : Prop :=
  r.along = v ∧ r.direction = .decreased

/-- The trend runs along `v` and the quantity rises. -/
abbrev TrendRisesAlong (r : ReportedQualitativeTrend) (v : TrendAxis) : Prop :=
  r.along = v ∧ r.direction = .increased

/-- The paper describes the change as gradual or incremental. -/
abbrev TrendGradual (r : ReportedQualitativeTrend) : Prop :=
  r.describedGradual = true

/-- The trend is reported along the dose. Every trend has a direction, so the quantity
    is reported to change with dose. -/
abbrev TrendRunsAlongDose (r : ReportedQualitativeTrend) : Prop :=
  r.along = .dose

/-- The quantity falls with dose over a dose series that includes the untreated group,
    so every treated group lies below the untreated group. -/
abbrev FallsBelowUntreatedByTrend (r : ReportedQualitativeTrend) : Prop :=
  TrendFallsAlong r .dose ∧ r.seriesIncludesUntreatedControl = some true

/-- The quantity rises with dose over a dose series that includes the untreated group,
    so every treated group lies above the untreated group. -/
abbrev RisesAboveUntreatedByTrend (r : ReportedQualitativeTrend) : Prop :=
  TrendRisesAlong r .dose ∧ r.seriesIncludesUntreatedControl = some true

/-- The cells are reported arrested in phase `p`. -/
abbrev ArrestPhaseIs (r : CellCyclePhaseShift) (p : CellCyclePhaseGroup) : Prop :=
  r.arrestedPhase = some p

/-- Marker `m` is covered by the comparison, and the comparison found no significant
    difference from the untreated group. -/
abbrev SerumMarkerNotSignificantlyChanged (r : SerumChemistryControlTest)
    (m : SerumChemistryMarker) : Prop :=
  r.outcome = .noSignificantDifference ∧ m ∈ r.markers

/-- MTT assay: proliferation of cultured cells against 2-ME dose. -/
def Rea0c4bd520047b7a : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "MTT assay (absorbance of dissolved formazan)",
        measured := "cell proliferation", target := none, readout := none,
        conditions := "2-ME at 0, 10, 20 and 40 µmol/l, read after 24 h of exposure",
        along := .dose, direction := .decreased, describedGradual := false,
        seriesIncludesUntreatedControl := some true, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- MTT assay: proliferation of cultured cells against exposure time. -/
def R9e10c4c9147d3e21 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "MTT assay (absorbance of dissolved formazan)",
        measured := "cell proliferation", target := none, readout := none,
        conditions := "2-ME at 0, 10, 20 and 40 µmol/l, read after 24, 36 or 48 h of exposure",
        along := .exposureTime, direction := .decreased, describedGradual := false,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Flow cytometry: cell-cycle distribution of cultured cells after 2-ME. -/
def Rd4783171c46808de : Record CellCyclePhaseShift :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "propidium iodide staining and flow cytometry",
        conditions := "2-ME at 0, 10, 20 or 40 µM, analysed after 2 days of culture",
        arrestedPhase := some .restingOrFirstGap,
        increasedPhases := [.restingOrFirstGap],
        decreasedPhases := [.synthesis, .secondGapOrMitosis],
        source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Flow cytometry: early apoptosis rate of cultured cells against 2-ME dose. -/
def R8f12662679e7a366 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "annexin V-FITC and propidium iodide double staining, flow cytometry",
        measured := "early apoptosis rate", target := none, readout := none,
        conditions := "2-ME at 0, 10, 20 or 40 µM for 24 h",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := some true,
        statedPBelow := some 0.05, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Flow cytometry: late apoptosis rate of cultured cells against 2-ME dose. -/
def R299b29cbb802a97b : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "annexin V-FITC and propidium iodide double staining, flow cytometry",
        measured := "late apoptosis rate", target := none, readout := none,
        conditions := "2-ME at 0, 10, 20 or 40 µM for 24 h",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := some true,
        statedPBelow := some 0.05, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- RT-qPCR: Bcl-2 mRNA in cultured cells against 2-ME dose. -/
def R9957d67ee9e7e677 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "reverse transcription-quantitative PCR with beta-actin as internal reference gene",
        measured := "Bcl-2 mRNA expression level", target := some .bclTwo, readout := some .messengerRna,
        conditions := "different doses of 2-ME, not given in the text; exposure 24 h according to the results text, while the RT-qPCR methods state that cells were collected after 48 h",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- RT-qPCR: VEGF mRNA in cultured cells against 2-ME dose. -/
def Rcd6f3370ed8cde3e : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "reverse transcription-quantitative PCR with beta-actin as internal reference gene",
        measured := "VEGF mRNA expression level", target := some .vegf, readout := some .messengerRna,
        conditions := "different doses of 2-ME, not given in the text; exposure 24 h according to the results text, while the RT-qPCR methods state that cells were collected after 48 h",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- RT-qPCR: caspase-3 mRNA in cultured cells against 2-ME dose. -/
def R44ef9af8a1e02b06 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "reverse transcription-quantitative PCR with beta-actin as internal reference gene",
        measured := "caspase-3 mRNA expression level", target := some .caspaseThree, readout := some .messengerRna,
        conditions := "different doses of 2-ME, not given in the text; exposure 24 h according to the results text, while the RT-qPCR methods state that cells were collected after 48 h",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Western blot: Bcl-2 protein in cultured cells against 2-ME dose. -/
def R7a960b1d717a1d97 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "western blotting with beta-actin as reference protein, band densitometry",
        measured := "Bcl-2 protein expression level", target := some .bclTwo, readout := some .proteinImmunoblot,
        conditions := "different doses of 2-ME, not given in the text, for 24 h",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Western blot: VEGF protein in cultured cells against 2-ME dose. -/
def Re8c2910b1529a140 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "western blotting with beta-actin as reference protein, band densitometry",
        measured := "VEGF protein expression level", target := some .vegf, readout := some .proteinImmunoblot,
        conditions := "different doses of 2-ME, not given in the text, for 24 h",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Western blot: caspase-3 protein in cultured cells against 2-ME dose. -/
def Rbd995672cdf41990 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .cellCulture, material := "human MG63 osteosarcoma cells in culture",
        assay := "western blotting with beta-actin as reference protein, band densitometry",
        measured := "caspase-3 protein expression level", target := some .caspaseThree, readout := some .proteinImmunoblot,
        conditions := "different doses of 2-ME, not given in the text, for 24 h",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := none, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Xenografts: growth of transplanted tumours in treated groups versus the untreated group. -/
def R2eda100b87b5502a : Record ReportedVersusControl :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "tumor volume computed from the longest and shortest diameters, measured repeatedly during drug administration",
        measured := "growth of transplanted tumors",
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days; each treated group compared with the untreated group",
        outcome := .belowControl, significantVersusControl := none,
        source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Xenografts: tumour weight in treated groups versus the untreated group. -/
def R8ab042b698f1da02 : Record ReportedVersusControl :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "tumor weighing after sacrifice at the end of drug administration",
        measured := "tumor weight",
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days; each treated group compared with the untreated group",
        outcome := .belowControl, significantVersusControl := none,
        source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Immunohistochemistry: Bcl-2 in xenograft tumour tissue against 2-ME dose. -/
def R0629eaa458f286af : Record ReportedQualitativeTrend :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "immunohistochemical staining of tumor sections",
        measured := "Bcl-2 expression in tumor tissue", target := some .bclTwo, readout := some .tissueImmunostaining,
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Immunohistochemistry: VEGF in xenograft tumour tissue against 2-ME dose. -/
def R9f02bcd488f1facd : Record ReportedQualitativeTrend :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "immunohistochemical staining of tumor sections",
        measured := "VEGF expression in tumor tissue", target := some .vegf, readout := some .tissueImmunostaining,
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days",
        along := .dose, direction := .decreased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Immunohistochemistry: caspase-3 in xenograft tumour tissue against 2-ME dose. -/
def R278e2d4c8b247193 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "immunohistochemical staining of tumor sections",
        measured := "caspase-3 expression in tumor tissue", target := some .caspaseThree, readout := some .tissueImmunostaining,
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := none,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- TUNEL: apoptotic cells in xenograft tumours against 2-ME dose. -/
def Ra3bf853cfb6329c7 : Record ReportedQualitativeTrend :=
  { value :=
      { system := .xenograftMice,
        material := "subcutaneous osteosarcoma xenograft tumors in male BALB/c nude mice",
        assay := "TUNEL staining of tumor sections, brown-stained nuclei counted in random fields",
        measured := "number of apoptotic cells in xenograft tumors", target := none, readout := none,
        conditions := "2-ME at 0, 10, 20 or 40 mg/kg/day for 30 consecutive days",
        along := .dose, direction := .increased, describedGradual := true,
        seriesIncludesUntreatedControl := some true, significantVersusControl := some true,
        statedPBelow := none, source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Serum ALT, AST, Cr and BUN: treated groups compared with the untreated group. -/
def R887a828b028bd29b : Record SerumChemistryControlTest :=
  { value :=
      { population := "male BALB/c nude mice bearing subcutaneous osteosarcoma xenografts",
        markers := [.alanineAminotransferase, .aspartateAminotransferase, .creatinine, .bloodUreaNitrogen],
        statedPurpose := "to evaluate the effects of 2-ME on liver and kidney function",
        conditions := "serum collected at the end of drug administration; the 2-ME groups compared with the untreated group",
        outcome := .noSignificantDifference, statedPAbove := some 0.05, test := none,
        source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Serum chemistry table, untreated group. -/
def Rf1ca1df9721b309d : Record SerumChemistryGroupRow :=
  { value :=
      { population := "male BALB/c nude mice bearing subcutaneous osteosarcoma xenografts",
        doseAsPrinted := 0, doseUnitAsPrinted := "mg/kg", doseInMethods := some 0,
        doseNote := "the table prints 0; the methods give 0 mg/kg/day; the table footnote describes this group as treated with saline",
        mice := 8,
        values := [
          { marker := .alanineAminotransferase, unitAsPrinted := "µ/l", mean := 24.60, spread := 2.98 },
          { marker := .aspartateAminotransferase, unitAsPrinted := "µ/l", mean := 107.75, spread := 13.46 },
          { marker := .bloodUreaNitrogen, unitAsPrinted := "µmol/l", mean := 4.82, spread := 0.52 },
          { marker := .creatinine, unitAsPrinted := "µmol/l", mean := 18.39, spread := 4.08 }],
        spreadKind := "standard deviation", source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Serum chemistry table, second group. -/
def Rc382b229a9776976 : Record SerumChemistryGroupRow :=
  { value :=
      { population := "male BALB/c nude mice bearing subcutaneous osteosarcoma xenografts",
        doseAsPrinted := 10, doseUnitAsPrinted := "mg/kg", doseInMethods := some 10,
        doseNote := "the table prints the same dose as the methods give in mg/kg/day",
        mice := 8,
        values := [
          { marker := .alanineAminotransferase, unitAsPrinted := "µ/l", mean := 24.43, spread := 2.18 },
          { marker := .aspartateAminotransferase, unitAsPrinted := "µ/l", mean := 109.07, spread := 14.75 },
          { marker := .bloodUreaNitrogen, unitAsPrinted := "µmol/l", mean := 5.49, spread := 0.69 },
          { marker := .creatinine, unitAsPrinted := "µmol/l", mean := 20.25, spread := 4.57 }],
        spreadKind := "standard deviation", source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Serum chemistry table, third group. -/
def R72a49c1ff7e6dc12 : Record SerumChemistryGroupRow :=
  { value :=
      { population := "male BALB/c nude mice bearing subcutaneous osteosarcoma xenografts",
        doseAsPrinted := 20, doseUnitAsPrinted := "mg/kg", doseInMethods := some 20,
        doseNote := "the table prints the same dose as the methods give in mg/kg/day",
        mice := 8,
        values := [
          { marker := .alanineAminotransferase, unitAsPrinted := "µ/l", mean := 24.74, spread := 3.43 },
          { marker := .aspartateAminotransferase, unitAsPrinted := "µ/l", mean := 102.18, spread := 16.76 },
          { marker := .bloodUreaNitrogen, unitAsPrinted := "µmol/l", mean := 4.04, spread := 0.83 },
          { marker := .creatinine, unitAsPrinted := "µmol/l", mean := 19.43, spread := 5.45 }],
        spreadKind := "standard deviation", source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Serum chemistry table, highest-dose group (dose printed differently from the methods). -/
def Rca7ec0849d878d01 : Record SerumChemistryGroupRow :=
  { value :=
      { population := "male BALB/c nude mice bearing subcutaneous osteosarcoma xenografts",
        doseAsPrinted := 30, doseUnitAsPrinted := "mg/kg", doseInMethods := some 40,
        doseNote := "the table prints 30 in the dose column; the methods and the table footnote give 40 mg/kg/day for the highest-dose group",
        mice := 8,
        values := [
          { marker := .alanineAminotransferase, unitAsPrinted := "µ/l", mean := 25.19, spread := 2.57 },
          { marker := .aspartateAminotransferase, unitAsPrinted := "µ/l", mean := 111.59, spread := 19.51 },
          { marker := .bloodUreaNitrogen, unitAsPrinted := "µmol/l", mean := 5.35, spread := 0.44 },
          { marker := .creatinine, unitAsPrinted := "µmol/l", mean := 21.95, spread := 4.42 }],
        spreadKind := "standard deviation", source := "this paper, measured by the authors" },
    intake := W3046196661_intake }

/-- Claim 1: The results of the present study demonstrated that 2-ME inhibited the proliferation of OS cells in a time- and dose-dependent manner, induced G2/M phase cell cycle arrest and early apoptosis.

    Negation proved. Proliferation falls with dose and with exposure time, and early
    apoptosis rises with dose, as the records say. But the cell-cycle record reports the
    cells arrested in G0/G1, with the G2/M share decreased. The discussion agrees, saying
    more cells were in G0/G1. So the arrest is not in G2/M, and the claim's conjunction fails. -/
theorem W3046196661_claim_1 :
    ¬ (TrendFallsAlong Rea0c4bd520047b7a.value .dose ∧
       TrendFallsAlong R9e10c4c9147d3e21.value .exposureTime ∧
       ArrestPhaseIs Rd4783171c46808de.value .secondGapOrMitosis ∧
       TrendRisesAlong R8f12662679e7a366.value .dose) := by
  decide +kernel

/-- Claim 2: As the concentration of 2-ME increased, the RNA and protein expression levels of VEGF and Bcl-2 decreased gradually, whereas the expression of caspase-3 increased gradually.

    Over the cultured-cell records: Bcl-2 and VEGF mRNA (RT-qPCR) and protein (western
    blot) fall gradually with dose. Caspase-3 expression, read at both levels as the
    sentence's parallel with "RNA and protein" suggests, rises gradually with dose. -/
theorem W3046196661_claim_2 :
    R9957d67ee9e7e677.value.target = some .bclTwo ∧ R9957d67ee9e7e677.value.readout = some .messengerRna ∧
    TrendFallsAlong R9957d67ee9e7e677.value .dose ∧ TrendGradual R9957d67ee9e7e677.value ∧
    Rcd6f3370ed8cde3e.value.target = some .vegf ∧ Rcd6f3370ed8cde3e.value.readout = some .messengerRna ∧
    TrendFallsAlong Rcd6f3370ed8cde3e.value .dose ∧ TrendGradual Rcd6f3370ed8cde3e.value ∧
    R7a960b1d717a1d97.value.target = some .bclTwo ∧ R7a960b1d717a1d97.value.readout = some .proteinImmunoblot ∧
    TrendFallsAlong R7a960b1d717a1d97.value .dose ∧ TrendGradual R7a960b1d717a1d97.value ∧
    Re8c2910b1529a140.value.target = some .vegf ∧ Re8c2910b1529a140.value.readout = some .proteinImmunoblot ∧
    TrendFallsAlong Re8c2910b1529a140.value .dose ∧ TrendGradual Re8c2910b1529a140.value ∧
    R44ef9af8a1e02b06.value.target = some .caspaseThree ∧ R44ef9af8a1e02b06.value.readout = some .messengerRna ∧
    TrendRisesAlong R44ef9af8a1e02b06.value .dose ∧ TrendGradual R44ef9af8a1e02b06.value ∧
    Rbd995672cdf41990.value.target = some .caspaseThree ∧ Rbd995672cdf41990.value.readout = some .proteinImmunoblot ∧
    TrendRisesAlong Rbd995672cdf41990.value .dose ∧ TrendGradual Rbd995672cdf41990.value := by
  decide +kernel

/-- Claim 3: In addition, tumor growth in nude mice was suppressed by 2-ME with no toxic side effects observed in the liver or kidney.

    "Suppressed" is read as the paper reports it: all 2-ME groups had slower tumour growth
    and lower tumour weights than the untreated group. "No toxic side effects observed in
    the liver or kidney" uses the paper's own test. Serum ALT, AST, Cr and BUN were measured
    to evaluate liver and kidney function, and none differed significantly from the
    untreated group (all P above 0.05). -/
theorem W3046196661_claim_3 :
    R2eda100b87b5502a.value.system = .xenograftMice ∧ R2eda100b87b5502a.value.outcome = .belowControl ∧
    R8ab042b698f1da02.value.system = .xenograftMice ∧ R8ab042b698f1da02.value.outcome = .belowControl ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .alanineAminotransferase ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .aspartateAminotransferase ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .creatinine ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .bloodUreaNitrogen := by
  decide +kernel

/-- Claim 4: Immunohistochemistry demonstrated that the expression levels of Bcl-2 and VEGF were significantly lower, and those of caspase-3 were significantly higher in test mice compared with the control group.

    Proved part: in xenograft tumour tissue, Bcl-2 and VEGF staining fell with 2-ME dose,
    and caspase-3 staining rose with dose, over a dose series that starts at the untreated
    group (0 mg/kg/day). So the treated groups lie below (Bcl-2, VEGF) or above (caspase-3)
    the untreated group.
    not stated: significantly: the paper reports no significance test or P value for the immunohistochemistry comparison; its general criterion of P below 0.05 is not applied to these results anywhere in the text. -/
theorem W3046196661_claim_4 :
    R0629eaa458f286af.value.system = .xenograftMice ∧ R0629eaa458f286af.value.target = some .bclTwo ∧
    R0629eaa458f286af.value.readout = some .tissueImmunostaining ∧
    FallsBelowUntreatedByTrend R0629eaa458f286af.value ∧
    R9f02bcd488f1facd.value.system = .xenograftMice ∧ R9f02bcd488f1facd.value.target = some .vegf ∧
    R9f02bcd488f1facd.value.readout = some .tissueImmunostaining ∧
    FallsBelowUntreatedByTrend R9f02bcd488f1facd.value ∧
    R278e2d4c8b247193.value.system = .xenograftMice ∧ R278e2d4c8b247193.value.target = some .caspaseThree ∧
    R278e2d4c8b247193.value.readout = some .tissueImmunostaining ∧
    RisesAboveUntreatedByTrend R278e2d4c8b247193.value := by
  decide +kernel

/-- Claim 5: TUNEL staining of xenograft tumors revealed that with increased 2-ME concentration, the number of apoptotic cells also gradually increased.

    The TUNEL record of xenograft tumours: the number of apoptotic cells rises with 2-ME
    dose, and the paper describes the rise as gradual. -/
theorem W3046196661_claim_5 :
    Ra3bf853cfb6329c7.value.system = .xenograftMice ∧
    TrendRisesAlong Ra3bf853cfb6329c7.value .dose ∧
    TrendGradual Ra3bf853cfb6329c7.value := by
  decide +kernel

/-- Claim 6: Thus, 2-ME effectively inhibited the proliferation and induced apoptosis of MG63 OS cells in vitro and in vivo with no obvious side effects.

    Proved part. In vitro, MTT proliferation falls with dose, and early apoptosis rises with
    dose, significantly against the untreated group. In vivo, the paper's measure of
    proliferation is tumour growth, which is slower than the untreated group. TUNEL
    apoptotic cells rise with dose, significantly against the untreated group. Serum ALT,
    AST, Cr and BUN do not differ significantly from the untreated group.
    not stated: effectively: the paper gives no criterion for when an inhibition or induction counts as effective.
    not stated: no obvious side effects: the paper's only side-effect test is the serum ALT, AST, Cr and BUN comparison with the untreated group; it tests no other side effects and gives no criterion for "obvious". -/
theorem W3046196661_claim_6 :
    Rea0c4bd520047b7a.value.system = .cellCulture ∧ TrendFallsAlong Rea0c4bd520047b7a.value .dose ∧
    R8f12662679e7a366.value.system = .cellCulture ∧ TrendRisesAlong R8f12662679e7a366.value .dose ∧
    R8f12662679e7a366.value.significantVersusControl = some true ∧
    R2eda100b87b5502a.value.system = .xenograftMice ∧ R2eda100b87b5502a.value.outcome = .belowControl ∧
    Ra3bf853cfb6329c7.value.system = .xenograftMice ∧ TrendRisesAlong Ra3bf853cfb6329c7.value .dose ∧
    Ra3bf853cfb6329c7.value.significantVersusControl = some true ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .alanineAminotransferase ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .aspartateAminotransferase ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .creatinine ∧
    SerumMarkerNotSignificantlyChanged R887a828b028bd29b.value .bloodUreaNitrogen := by
  decide +kernel

/-- Claim 7: The mechanism of the anticancer effect of 2-ME may be associated with the actions of Bcl-2, VEGF and caspase-3.

    Proved part: the association the paper reports. The expression of each of Bcl-2, VEGF
    and caspase-3 is reported to change with 2-ME dose, in culture (mRNA and protein) and in
    xenograft tissue (immunohistochemistry).
    not stated: mechanism: the paper does no experiment (knockdown, overexpression or inhibition) that tests whether these proteins mediate the anticancer effect.
    not stated: may be: a hedged hypothesis with no test in the paper. -/
theorem W3046196661_claim_7 :
    R9957d67ee9e7e677.value.target = some .bclTwo ∧ TrendRunsAlongDose R9957d67ee9e7e677.value ∧
    R7a960b1d717a1d97.value.target = some .bclTwo ∧ TrendRunsAlongDose R7a960b1d717a1d97.value ∧
    R0629eaa458f286af.value.target = some .bclTwo ∧ TrendRunsAlongDose R0629eaa458f286af.value ∧
    Rcd6f3370ed8cde3e.value.target = some .vegf ∧ TrendRunsAlongDose Rcd6f3370ed8cde3e.value ∧
    Re8c2910b1529a140.value.target = some .vegf ∧ TrendRunsAlongDose Re8c2910b1529a140.value ∧
    R9f02bcd488f1facd.value.target = some .vegf ∧ TrendRunsAlongDose R9f02bcd488f1facd.value ∧
    R44ef9af8a1e02b06.value.target = some .caspaseThree ∧ TrendRunsAlongDose R44ef9af8a1e02b06.value ∧
    Rbd995672cdf41990.value.target = some .caspaseThree ∧ TrendRunsAlongDose Rbd995672cdf41990.value ∧
    R278e2d4c8b247193.value.target = some .caspaseThree ∧ TrendRunsAlongDose R278e2d4c8b247193.value := by
  decide +kernel

end Organum
