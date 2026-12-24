import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2612_04133_intake : Intake :=
  { source := "sha256:9f184f79cd42db55698b02ba3bfe3a893d27da813bc3ccfc00fa440c84526a82", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A module of the DUNE far detector. -/
inductive DuneFarDetectorModule where
  /-- the horizontal-drift module (HD) -/
  | horizontalDrift
  /-- the vertical-drift module (VD) -/
  | verticalDrift
  deriving DecidableEq, Repr

/-- How a text gives a figure: as the value itself, as a strict lower bound
    ("more than"), or as a range between two numbers. -/
inductive FigureKind where
  /-- the number is given as the value -/
  | exact
  /-- the number is given as a strict lower bound ("more than") -/
  | strictLowerBound
  /-- two numbers are given as the ends of a range -/
  | range
  deriving DecidableEq, Repr

/-- A figure as a text states it. Differs from `StatedQuantity`, which holds one
    number, by also recording whether the text gives the number as the value,
    as a strict lower bound, or as the lower end of a range (with its upper end). -/
structure StatedFigure where
  /-- how the text gives the figure -/
  kind : FigureKind
  /-- the stated number, or the lower end of a range -/
  low : StatedQuantity
  /-- the upper end, when the text gives a range -/
  high : Option StatedQuantity

/-- True when a value lies at or above the figure's low number and, when the
    figure has an upper end, at or below it (the closed range of the figure). -/
def StatedFigure.spans (f : StatedFigure) (v : Rat) : Bool :=
  decide (f.low.value ≤ v) &&
    (match f.high with
     | some h => decide (v ≤ h.value)
     | none => true)

/-- A number printed in concise uncertainty notation, such as `0.507(12)`:
    the value, and the uncertainty as printed in units of the value's last
    printed digit. Differs from `StatedQuantity` by carrying that uncertainty. -/
structure ConciseValue where
  /-- the value as printed -/
  value : Rat
  /-- the uncertainty in parentheses, in units of the last printed digit -/
  uncertaintyInLastDigits : Nat
  /-- the unit as printed -/
  unit : String

/-- Conversion of a length in centimetres to millimetres. -/
def centimetresToMillimetres (v : Rat) : Rat := v * 10

/-- A performance figure of an event reconstruction in a simulated detector:
    what is measured, in which detector module (if the text names one), for
    which reconstruction, the figure as stated, the energy range it refers to,
    whether the text says it varies with the drift coordinate, and how it was
    obtained. Differs from `InteractionModelUncertainty` by describing a
    reconstruction metric rather than a model-variation uncertainty. -/
structure ReconstructionPerformanceFigure where
  /-- the quantity measured -/
  quantity : String
  /-- the detector module, when the text names one -/
  module : Option DuneFarDetectorModule
  /-- the reconstruction the figure is for -/
  reconstruction : String
  /-- the figure as stated -/
  figure : StatedFigure
  /-- the energy variable the range refers to -/
  energyVariable : String
  /-- the lower end of the energy range, when stated -/
  energyLower : Option StatedQuantity
  /-- the upper end of the energy range, when stated -/
  energyUpper : Option StatedQuantity
  /-- whether the text says the figure varies with the drift coordinate; none when it does not say -/
  variesWithDriftCoordinate : Option Bool
  /-- the conditions the figure holds for -/
  conditions : String
  /-- how the figure was obtained -/
  method : String
  /-- where the figure comes from -/
  provenance : String

/-- Per-coordinate core widths of a double-Gaussian fit to the vertex error
    distribution, for one detector module. -/
structure VertexCoreWidths where
  /-- the detector module -/
  module : DuneFarDetectorModule
  /-- core width in the drift coordinate x -/
  coreX : ConciseValue
  /-- core width in the coordinate y -/
  coreY : ConciseValue
  /-- core width in the long coordinate z -/
  coreZ : ConciseValue
  /-- the sample the fit was made on -/
  sample : String
  /-- how the widths were obtained -/
  method : String
  /-- where the values come from -/
  provenance : String

/-- Electron reconstruction capability of the end-to-end low-energy workflow, as stated in the summary. -/
def R56c0261356d08ef5 : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "fraction of electrons from CC neutrino signals that are reconstructed"
        module := none
        reconstruction := "the end-to-end low-energy workflow; the text does not say which of the two reconstructions or which module"
        figure := { kind := FigureKind.strictLowerBound,
                    low := { value := (90 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "electron energy"
        energyLower := some { value := (4 : Rat), unit := "MeV", approximate := false }
        energyUpper := none
        variesWithDriftCoordinate := none
        conditions := "electrons from CC neutrino signals with electron energies above the stated lower end"
        method := "simulation of the DUNE Phase I far detector workspace geometries with the low-energy reconstruction"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Electron reconstruction efficiency of the final low-energy Pandora routine in the VD workspace. -/
def Rd97db171df5859a1 : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "electron reconstruction efficiency"
        module := some DuneFarDetectorModule.verticalDrift
        reconstruction := "low-energy Pandora routine with the signal-tagging and vertex CNNs and the cluster-merging BDT, retrained on a larger sample"
        figure := { kind := FigureKind.exact,
                    low := { value := (90 : Rat), unit := "percent", approximate := true },
                    high := none }
        energyVariable := "true neutrino energy"
        energyLower := some { value := (4 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (70 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "simulated signal neutrino events with radiological background in the VD workspace geometry; the text calls the efficiency flat across the range"
        method := "efficiency of reconstructed electrons with at least 50 percent purity and 50 percent completeness"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- The range of the near-threshold vertex resolution as stated in the text. -/
def R6a52a680c3da3b9a : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "vertex resolution, the core width of a double-Gaussian fit to the vertex error distribution"
        module := none
        reconstruction := "near-threshold cluster-based reconstruction"
        figure := { kind := FigureKind.range,
                    low := { value := (5 : Rat), unit := "mm", approximate := false },
                    high := some { value := (7 : Rat), unit := "mm", approximate := false } }
        energyVariable := "true neutrino energy of the simulated CC sample"
        energyLower := some { value := (4 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (30 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "across all coordinates and both geometries; the VD values carry statistical uncertainties of up to 0.6 mm from the smaller high-purity sample"
        method := "unbinned double-Gaussian fit of the reconstructed-minus-true vertex coordinate errors"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Core widths of the vertex error fit in HD, per coordinate. -/
def Rf2022250ae52d487 : Record VertexCoreWidths :=
  { value :=
      { module := DuneFarDetectorModule.horizontalDrift
        coreX := { value := (0.507 : Rat), uncertaintyInLastDigits := 12, unit := "cm" }
        coreY := { value := (0.560 : Rat), uncertaintyInLastDigits := 12, unit := "cm" }
        coreZ := { value := (0.529 : Rat), uncertaintyInLastDigits := 12, unit := "cm" }
        sample := "simulated CC neutrino interactions uniform in energy between 4 and 30 MeV; the x fit uses the high-purity flash-matched sample"
        method := "standard deviation of the core component of a double-Gaussian fit to the vertex error distribution; uncertainty on the core width from bootstrap resamplings"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Core widths of the vertex error fit in VD, per coordinate. -/
def Rabb3ecdf0be28f0f : Record VertexCoreWidths :=
  { value :=
      { module := DuneFarDetectorModule.verticalDrift
        coreX := { value := (0.53 : Rat), uncertaintyInLastDigits := 4, unit := "cm" }
        coreY := { value := (0.52 : Rat), uncertaintyInLastDigits := 6, unit := "cm" }
        coreZ := { value := (0.66 : Rat), uncertaintyInLastDigits := 4, unit := "cm" }
        sample := "simulated CC neutrino interactions uniform in energy between 4 and 30 MeV; the x fit uses the high-purity flash-matched sample"
        method := "standard deviation of the core component of a double-Gaussian fit to the vertex error distribution; uncertainty on the core width from bootstrap resamplings"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Average TPC-PDS flash-matching efficiency in HD. -/
def R0b72299c1cf9874f : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "average flash-matching efficiency, the fraction of events matched to a flash with a traceable signal contribution"
        module := some DuneFarDetectorModule.horizontalDrift
        reconstruction := "near-threshold reconstruction, TPC-PDS flash matching"
        figure := { kind := FigureKind.exact,
                    low := { value := (66 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "not stated in the passage"
        energyLower := none
        energyUpper := none
        variesWithDriftCoordinate := some true
        conditions := "minimum at the furthest distance from the PDS plane"
        method := "matching of TPC clusters to PDS flashes in simulation with the full radiological background model"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Average TPC-PDS flash-matching efficiency in VD. -/
def Rad7794a5ef9fb24d : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "average flash-matching efficiency, the fraction of events matched to a flash with a traceable signal contribution"
        module := some DuneFarDetectorModule.verticalDrift
        reconstruction := "near-threshold reconstruction, TPC-PDS flash matching"
        figure := { kind := FigureKind.exact,
                    low := { value := (35 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "not stated in the passage"
        energyLower := none
        energyUpper := none
        variesWithDriftCoordinate := some true
        conditions := "minimum at the furthest distance from the PDS plane"
        method := "matching of TPC clusters to PDS flashes in simulation with the full radiological background model"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Neutrino energy resolution with the near-threshold Selected Energy method in HD. -/
def R066978db67ca8df6 : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "neutrino energy resolution"
        module := some DuneFarDetectorModule.horizontalDrift
        reconstruction := "near-threshold reconstruction, Selected Energy method"
        figure := { kind := FigureKind.exact,
                    low := { value := (14 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "true neutrino energy"
        energyLower := some { value := (4 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (20 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "with radiological background; drift correction from the reconstructed (flash-matched) drift"
        method := "calibrated electron energy plus selected adjacent clusters, compared with the true neutrino energy"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Neutrino energy resolution with the near-threshold Selected Energy method in VD. -/
def R580d8a5a53392ec8 : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "neutrino energy resolution"
        module := some DuneFarDetectorModule.verticalDrift
        reconstruction := "near-threshold reconstruction, Selected Energy method"
        figure := { kind := FigureKind.exact,
                    low := { value := (18 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "true neutrino energy"
        energyLower := some { value := (4 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (20 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "with radiological background; drift correction from the reconstructed (flash-matched) drift"
        method := "calibrated electron energy plus selected adjacent clusters, compared with the true neutrino energy"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Neutrino energy resolution with the low-energy Pandora routine in HD. -/
def Ra57187f10471dbd7 : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "neutrino energy resolution, stable value"
        module := some DuneFarDetectorModule.horizontalDrift
        reconstruction := "low-energy Pandora routine"
        figure := { kind := FigureKind.exact,
                    low := { value := (17 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "true neutrino energy"
        energyLower := some { value := (30 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (70 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "perfect interaction time taken from simulation truth"
        method := "reconstructed electron energy plus a constant calibration for the de-excitation photons, compared with the true neutrino energy"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Neutrino energy resolution with the low-energy Pandora routine in VD. -/
def R13a863ddac21a12c : Record ReconstructionPerformanceFigure :=
  { value :=
      { quantity := "neutrino energy resolution, stable value"
        module := some DuneFarDetectorModule.verticalDrift
        reconstruction := "low-energy Pandora routine"
        figure := { kind := FigureKind.exact,
                    low := { value := (17 : Rat), unit := "percent", approximate := false },
                    high := none }
        energyVariable := "true neutrino energy"
        energyLower := some { value := (30 : Rat), unit := "MeV", approximate := false }
        energyUpper := some { value := (70 : Rat), unit := "MeV", approximate := false }
        variesWithDriftCoordinate := none
        conditions := "perfect interaction time taken from simulation truth"
        method := "reconstructed electron energy plus a constant calibration for the de-excitation photons, compared with the true neutrino energy"
        provenance := "this paper, simulation study" },
    intake := arXiv_2612_04133_intake }

/-- Claim 1: We demonstrate high electron detection efficiency
    Stated over the records: the end-to-end workflow reconstructs more than
    90 percent of electrons (electron energies above 4 MeV), and the final
    low-energy Pandora routine reaches an electron reconstruction efficiency
    of approximately 90 percent in the VD workspace.
    not stated: high: the paper gives no threshold or reference above which an electron detection efficiency counts as high. -/
theorem arXiv_2612_04133_claim_1 :
    R56c0261356d08ef5.value.figure.kind = FigureKind.strictLowerBound ∧
    R56c0261356d08ef5.value.figure.low.value = (90 : Rat) ∧
    Rd97db171df5859a1.value.figure.kind = FigureKind.exact ∧
    Rd97db171df5859a1.value.figure.low.value = (90 : Rat) ∧
    Rd97db171df5859a1.value.figure.low.approximate = true := by
  decide +kernel

/-- Claim 2: project a vertex resolution of 5-7 mm and a drift-dependent TPC-PDS matching efficiency (fraction of events matched to a flash with a traceable signal contribution) averaging 66% for HD and 35% for VD
    Stated over the records: the stated vertex-resolution range is 5 to 7 mm,
    every tabulated core width (HD and VD, x, y, z), converted from cm to mm,
    lies in that range; the average matching efficiency is 66 percent in HD and
    35 percent in VD, each stated to vary with the drift coordinate. -/
theorem arXiv_2612_04133_claim_2 :
    R6a52a680c3da3b9a.value.figure.kind = FigureKind.range ∧
    R6a52a680c3da3b9a.value.figure.low.value = (5 : Rat) ∧
    R6a52a680c3da3b9a.value.figure.high.map StatedQuantity.value = some (7 : Rat) ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rf2022250ae52d487.value.coreX.value) = true ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rf2022250ae52d487.value.coreY.value) = true ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rf2022250ae52d487.value.coreZ.value) = true ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rabb3ecdf0be28f0f.value.coreX.value) = true ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rabb3ecdf0be28f0f.value.coreY.value) = true ∧
    R6a52a680c3da3b9a.value.figure.spans (centimetresToMillimetres Rabb3ecdf0be28f0f.value.coreZ.value) = true ∧
    Rf2022250ae52d487.value.module = DuneFarDetectorModule.horizontalDrift ∧
    Rabb3ecdf0be28f0f.value.module = DuneFarDetectorModule.verticalDrift ∧
    R0b72299c1cf9874f.value.module = some DuneFarDetectorModule.horizontalDrift ∧
    R0b72299c1cf9874f.value.figure.low.value = (66 : Rat) ∧
    R0b72299c1cf9874f.value.variesWithDriftCoordinate = some true ∧
    Rad7794a5ef9fb24d.value.module = some DuneFarDetectorModule.verticalDrift ∧
    Rad7794a5ef9fb24d.value.figure.low.value = (35 : Rat) ∧
    Rad7794a5ef9fb24d.value.variesWithDriftCoordinate = some true := by
  decide +kernel

/-- Claim 3: we achieve neutrino energy resolutions of 14% and 17% for HD, and 18% and 17% for VD, respectively
    Stated over the records: Selected Energy (near-threshold) resolution 14
    percent in HD and 18 percent in VD; Pandora resolution 17 percent in both. -/
theorem arXiv_2612_04133_claim_3 :
    R066978db67ca8df6.value.module = some DuneFarDetectorModule.horizontalDrift ∧
    R066978db67ca8df6.value.figure.low.value = (14 : Rat) ∧
    Ra57187f10471dbd7.value.module = some DuneFarDetectorModule.horizontalDrift ∧
    Ra57187f10471dbd7.value.figure.low.value = (17 : Rat) ∧
    R580d8a5a53392ec8.value.module = some DuneFarDetectorModule.verticalDrift ∧
    R580d8a5a53392ec8.value.figure.low.value = (18 : Rat) ∧
    R13a863ddac21a12c.value.module = some DuneFarDetectorModule.verticalDrift ∧
    R13a863ddac21a12c.value.figure.low.value = (17 : Rat) := by
  decide +kernel

end Organum
