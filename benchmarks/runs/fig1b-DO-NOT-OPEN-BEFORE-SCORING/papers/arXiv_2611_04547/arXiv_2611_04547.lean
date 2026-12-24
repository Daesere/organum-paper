import Organum.Core
import Organum.arXiv_2612_15932

namespace Organum

/-- how this file came in. -/
def arXiv_2611_04547_intake : Intake :=
  { source := "sha256:c847c01068234ae9edadb2fc0860c53e626c49140698042807e989f63e41b434", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- ten to the power `n`, as a rational. -/
private def pow10 : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * pow10 n

/-- The two sodium thiophosphate (Na-P-S) specimens of a single-particle XPCS study,
    told apart by how they were prepared and the average symmetry they show. -/
inductive ThiophosphateSpecimen where
  /-- the ball-milled, quenched specimen with cubic average structure. -/
  | ballMilledCubic
  /-- the heat-treated, slowly annealed specimen with tetragonal structure. -/
  | heatTreatedTetragonal
  deriving DecidableEq, Repr

/-- Where in a temperature series a measurement sits: the first measurement,
    one taken after warming, or one taken after cooling from the maximum. -/
inductive ThermalBranch where
  /-- the first, pristine measurement of the series. -/
  | initial
  /-- a measurement on the warming branch. -/
  | heating
  /-- a measurement on the cooling branch. -/
  | cooling
  deriving DecidableEq, Repr

/-- A crystal symmetry class, as used for a global (average) or local structure. -/
inductive CrystalSymmetry where
  /-- cubic. -/
  | cubic
  /-- tetragonal. -/
  | tetragonal
  deriving DecidableEq, Repr

/-- A fit of a Kohlrausch-Williams-Watts (stretched or compressed exponential)
    relaxation to an XPCS correlation function of one specimen at one temperature:
    the relaxation time and the shape parameter, with their uncertainties. Differs
    from `InteractionModelUncertainty` or a throughput in that it records a fitted
    relaxation of a measured correlation function. -/
structure KWWRelaxationFit where
  /-- the specimen measured. -/
  specimen : ThiophosphateSpecimen
  /-- the specimen in words. -/
  description : String
  /-- sample temperature in kelvin. -/
  temperatureK : Rat
  /-- where the measurement sits in the temperature series. -/
  branch : ThermalBranch
  /-- upper end of the fitted delay range, in seconds. -/
  fitRangeMaxS : Rat
  /-- fitted relaxation time, in seconds. -/
  relaxationTimeS : Rat
  /-- its stated uncertainty, in seconds. -/
  relaxationTimeUncS : Rat
  /-- fitted shape parameter (dimensionless). -/
  shapeParameter : Rat
  /-- its stated uncertainty. -/
  shapeParameterUnc : Rat
  /-- `some true` when the paper says the relaxation time is only a lower bound; `none` when it does not say. -/
  statedLowerBound : Option Bool
  /-- how the fit was obtained. -/
  method : String
  /-- where the value comes from. -/
  provenance : String

/-- The acquisition window of an XPCS scan series: the temperatures it applies to,
    the frame count and timing, and the total measurement time. -/
structure XPCSAcquisitionWindow where
  /-- the specimen measured. -/
  specimen : ThiophosphateSpecimen
  /-- lowest temperature the window applies to, in kelvin. -/
  temperatureLowK : Rat
  /-- highest temperature the window applies to, in kelvin. -/
  temperatureHighK : Rat
  /-- number of frames. -/
  frames : Nat
  /-- exposure per frame, in seconds. -/
  exposureS : Rat
  /-- wait time per frame, in seconds. -/
  waitS : Rat
  /-- frame spacing, in seconds. -/
  frameSpacingS : Rat
  /-- total measurement time, in seconds. -/
  totalTimeS : Rat

/-- A structural correlation length of a specimen, in nanometres. -/
structure CorrelationLength where
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- temperature in kelvin. -/
  temperatureK : Rat
  /-- the correlation length, in nanometres. -/
  valueNm : Rat
  /-- its stated uncertainty, in nanometres. -/
  uncNm : Rat
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  provenance : String

/-- The size of the measured primary particle (the system size), in micrometres. -/
structure ParticleSize where
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- the size, in micrometres. -/
  sizeUm : Rat
  /-- true when the text marks it as approximate. -/
  approximate : Bool
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  provenance : String

/-- A finding on the global (average) and local symmetry of a material. -/
structure GlobalLocalSymmetry where
  /-- the material. -/
  specimen : ThiophosphateSpecimen
  /-- the global, average symmetry. -/
  globalSymmetry : CrystalSymmetry
  /-- the local symmetry. -/
  localSymmetry : CrystalSymmetry
  /-- where the finding comes from. -/
  provenance : String

/-- A power-law fit N proportional to A to the minus exponent, to a histogram of event
    magnitudes over a stated magnitude range. -/
structure PowerLawFit where
  /-- what was histogrammed. -/
  quantity : String
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- the fitted exponent. -/
  exponent : Rat
  /-- its stated uncertainty. -/
  exponentUnc : Rat
  /-- lower end of the fitted magnitude range. -/
  fitLow : Rat
  /-- upper end of the fitted magnitude range. -/
  fitHigh : Rat
  /-- unit of the magnitude range. -/
  rangeUnit : String
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  provenance : String

/-- A paper's reported comparison of its value with values in cited work, when the
    cited values are not printed: the outcome as reported, the cited value left unknown. -/
structure ReportedCitedAgreement where
  /-- the quantity compared. -/
  quantity : String
  /-- the system of the cited values. -/
  citedSystem : String
  /-- the cited value, if printed. -/
  citedValue : Option Rat
  /-- true when the paper reports agreement. -/
  reportedConsistent : Bool
  /-- the agreement criterion as stated. -/
  criterion : String
  /-- the cited sources. -/
  provenance : String

/-- The driving conditions of a measurement: whether it was isothermal and whether
    any external stimulus (applied field, stress) was applied. -/
structure DrivingConditions where
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- true when the measurement was isothermal. -/
  isothermal : Bool
  /-- true when an external stimulus was applied. -/
  externalStimulus : Bool
  /-- where it comes from. -/
  provenance : String

/-- A dynamical signature that a relaxation measurement can show. -/
inductive DynamicSignature where
  /-- compressed relaxation (shape parameter above one). -/
  | compressedRelaxation
  /-- recorrelations after the leading decay. -/
  | recorrelations
  /-- scale-free avalanche statistics. -/
  | scaleFreeAvalanches
  deriving DecidableEq, Repr

/-- Signatures that a paper states are absent in a specimen. -/
structure SignatureAbsence where
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- the signatures stated absent. -/
  absent : List DynamicSignature
  /-- where it comes from. -/
  provenance : String

/-- An estimate of the time a mobile ion needs to diffuse across a stated length. -/
structure DiffusionTraversalEstimate where
  /-- the diffusing carrier. -/
  carrier : String
  /-- the length traversed, in words. -/
  across : String
  /-- the estimated time, in seconds. -/
  timeS : Rat
  /-- true when marked approximate. -/
  approximate : Bool
  /-- the Haven ratio assumed, if any. -/
  havenRatio : Option Rat
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  provenance : String

/-- How a specimen was synthesized. -/
structure SampleSynthesis where
  /-- the specimen. -/
  specimen : ThiophosphateSpecimen
  /-- true when made by mechanochemical (ball) milling. -/
  mechanochemicallyMilled : Bool
  /-- true when the final step was a quench. -/
  quenched : Bool
  /-- the final step, in words. -/
  finalStep : String

/-- the ball-milled specimen, in words. -/
private def bmText : String :=
  "ball-milled cubic sodium thiophosphate, a single primary particle tracked through the annealing series"

/-- the heat-treated specimen, in words. -/
private def htText : String :=
  "heat-treated tetragonal sodium thiophosphate, a single primary particle"

/-- how the KWW fits were obtained. -/
private def kwwMethod : String :=
  "Bragg XPCS at a synchrotron coherence beamline (PETRA III); KWW fit to the leading decay of the multi-tau intensity autocorrelation of the central equal-intensity partition through the Siegert relation; uncertainty from the spread of fits to three independent time blocks of the two-time correlation divided by the square root of three"

/-- KWW fit, ball-milled cubic specimen, pristine measurement. -/
def Rdbab2b056f3d7fb4 : Record KWWRelaxationFit :=
  { value :=
      { specimen := .ballMilledCubic, description := bmText,
        temperatureK := (298 : Rat), branch := .initial,
        fitRangeMaxS := (44 : Rat),
        relaxationTimeS := (43.1 : Rat), relaxationTimeUncS := (2.9 : Rat),
        shapeParameter := (2.037 : Rat), shapeParameterUnc := (0.098 : Rat),
        statedLowerBound := none,
        method := kwwMethod, provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- KWW fit, ball-milled cubic specimen, warming branch. -/
def R0b7692b95be8ca50 : Record KWWRelaxationFit :=
  { value :=
      { specimen := .ballMilledCubic, description := bmText,
        temperatureK := (345 : Rat), branch := .heating,
        fitRangeMaxS := (224 : Rat),
        relaxationTimeS := (189.0 : Rat), relaxationTimeUncS := (13.7 : Rat),
        shapeParameter := (1.734 : Rat), shapeParameterUnc := (0.021 : Rat),
        statedLowerBound := none,
        method := kwwMethod, provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- KWW fit, ball-milled cubic specimen, warming branch. -/
def Re96a6819e0736eb7 : Record KWWRelaxationFit :=
  { value :=
      { specimen := .ballMilledCubic, description := bmText,
        temperatureK := (365 : Rat), branch := .heating,
        fitRangeMaxS := (128 : Rat),
        relaxationTimeS := (144.9 : Rat), relaxationTimeUncS := (10.5 : Rat),
        shapeParameter := (1.501 : Rat), shapeParameterUnc := (0.086 : Rat),
        statedLowerBound := none,
        method := kwwMethod, provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- KWW fit, ball-milled cubic specimen, cooling branch after the maximum temperature. -/
def R9fa6d138c7abb55b : Record KWWRelaxationFit :=
  { value :=
      { specimen := .ballMilledCubic, description := bmText,
        temperatureK := (350 : Rat), branch := .cooling,
        fitRangeMaxS := (384 : Rat),
        relaxationTimeS := (1.019 : Rat) * pow10 4, relaxationTimeUncS := (0.711 : Rat) * pow10 4,
        shapeParameter := (0.983 : Rat), shapeParameterUnc := (0.087 : Rat),
        statedLowerBound := none,
        method := kwwMethod, provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- KWW fit, heat-treated tetragonal reference specimen. -/
def R0dde9b017947c56d : Record KWWRelaxationFit :=
  { value :=
      { specimen := .heatTreatedTetragonal, description := htText,
        temperatureK := (298 : Rat), branch := .initial,
        fitRangeMaxS := (384 : Rat),
        relaxationTimeS := (2.190 : Rat) * pow10 3, relaxationTimeUncS := (0.583 : Rat) * pow10 3,
        shapeParameter := (0.664 : Rat), shapeParameterUnc := (0.146 : Rat),
        statedLowerBound := some true,
        method := kwwMethod ++ "; single partition and a free baseline in the Siegert relation, because of the narrow, nearly single-speckle Bragg peak",
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Acquisition window of the lower-temperature scans of the ball-milled specimen. -/
def R36d693d8ae582811 : Record XPCSAcquisitionWindow :=
  { value :=
      { specimen := .ballMilledCubic,
        temperatureLowK := (298 : Rat), temperatureHighK := (365 : Rat),
        frames := 900, exposureS := (0.5 : Rat), waitS := (1.5 : Rat),
        frameSpacingS := (2 : Rat), totalTimeS := (1800 : Rat) },
    intake := arXiv_2611_04547_intake }

/-- Correlation length of the pristine ball-milled specimen. -/
def R94c3353d38bf14c0 : Record CorrelationLength :=
  { value :=
      { specimen := .ballMilledCubic, temperatureK := (298 : Rat),
        valueNm := (34.2 : Rat), uncNm := (0.5 : Rat),
        method := "Scherrer relation on the width of a pseudo-Voigt fit to the azimuthally integrated cubic Bragg peak; interpreted by the paper as the mean coherent domain size of each tetragonal variant",
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Size of the measured ball-milled primary particle. -/
def R0df65ea6171010c2 : Record ParticleSize :=
  { value :=
      { specimen := .ballMilledCubic, sizeUm := (1.32 : Rat), approximate := true,
        method := "estimated from the speckle size on the detector via the Rayleigh criterion",
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Cited finding on the global and local symmetry of the ball-milled cubic material. -/
def R8957074344510c19 : Record GlobalLocalSymmetry :=
  { value :=
      { specimen := .ballMilledCubic,
        globalSymmetry := .cubic, localSymmetry := .tetragonal,
        provenance := "cited work (Krauskopf et al.), on the ball-milled cubic material, not on this particle" },
    intake := arXiv_2611_04547_intake }

/-- Power-law fit to the avalanche magnitude histogram of the ball-milled specimen. -/
def R9e8eb6e51892f2de : Record PowerLawFit :=
  { value :=
      { quantity := "avalanche magnitudes extracted from the two-time correlation matrices, all temperatures of the series pooled",
        specimen := .ballMilledCubic,
        exponent := (1.81 : Rat), exponentUnc := (0.21 : Rat),
        fitLow := (3 : Rat), fitHigh := (9.96 : Rat),
        rangeUnit := "standard deviations of the noise floor",
        method := "logarithmically binned histogram of detected events, fitted to a scale-free power law",
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Reported agreement of the avalanche exponent with cited ferroelastic-martensite values. -/
def R2a85d114c9f8f3a0 : Record ReportedCitedAgreement :=
  { value :=
      { quantity := "avalanche power-law exponent",
        citedSystem := "larger microstructural avalanches in ferroelastic martensites",
        citedValue := none,
        reportedConsistent := true,
        criterion := "within the mutually shared error bounds",
        provenance := "cited works (Sanborn et al.; Salje and Dahmen); cited values not printed in this paper" },
    intake := arXiv_2611_04547_intake }

/-- Driving conditions of the measurements on the ball-milled specimen. -/
def Rf275f2e004c3600c : Record DrivingConditions :=
  { value :=
      { specimen := .ballMilledCubic, isothermal := true, externalStimulus := false,
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Signatures stated absent in the annealed tetragonal polymorph. -/
def R2281f297c3b96b8b : Record SignatureAbsence :=
  { value :=
      { specimen := .heatTreatedTetragonal,
        absent := [.compressedRelaxation, .recorrelations, .scaleFreeAvalanches],
        provenance := "this paper" },
    intake := arXiv_2611_04547_intake }

/-- Sodium-ion traversal time estimate from the Nernst-Einstein relation. -/
def R0d7434ab396b4f1b : Record DiffusionTraversalEstimate :=
  { value :=
      { carrier := "sodium ion",
        across := "the measured ball-milled primary particle",
        timeS := (3.2 : Rat), approximate := true, havenRatio := none,
        method := "three-dimensional random walk with the Nernst-Einstein diffusivity from a room-temperature conductivity taken from cited work, all sodium ions of the cell assumed mobile",
        provenance := "this paper, estimate from cited conductivity" },
    intake := arXiv_2611_04547_intake }

/-- Sodium-ion traversal time estimate including an illustrative Haven ratio. -/
def Rf12698e89ebd148d : Record DiffusionTraversalEstimate :=
  { value :=
      { carrier := "sodium ion",
        across := "the measured ball-milled primary particle",
        timeS := (10.5 : Rat), approximate := true, havenRatio := some (0.3 : Rat),
        method := "as the Nernst-Einstein estimate, with the tracer diffusivity reduced by a representative Haven ratio for illustration",
        provenance := "this paper, estimate from cited conductivity" },
    intake := arXiv_2611_04547_intake }

/-- Synthesis of the ball-milled specimen. -/
def Rba38c278307a076d : Record SampleSynthesis :=
  { value :=
      { specimen := .ballMilledCubic, mechanochemicallyMilled := true, quenched := true,
        finalStep := "brief heat treatment in a sealed capillary, then quench in an ice bath, intended to preserve the metastable cubic phase and its milling-induced defects" },
    intake := arXiv_2611_04547_intake }

/-- Claim 1: we find that the host is not static

The paper treats a relaxation time beyond the measurement window as effectively
arrested dynamics; read accordingly: the relaxation time of the pristine ball-milled
specimen lies within the measurement window of its scan. -/
theorem arXiv_2611_04547_claim_1 :
    Rdbab2b056f3d7fb4.value.specimen = R36d693d8ae582811.value.specimen ∧
    R36d693d8ae582811.value.temperatureLowK ≤ Rdbab2b056f3d7fb4.value.temperatureK ∧
    Rdbab2b056f3d7fb4.value.temperatureK ≤ R36d693d8ae582811.value.temperatureHighK ∧
    Rdbab2b056f3d7fb4.value.relaxationTimeS < R36d693d8ae582811.value.totalTimeS := by
  decide +kernel

/-- Claim 2: The cubic phase behaves as a strain glass of three degenerate tetragonal variants whose domain walls move under residual milling stress, crossing over irreversibly to thermally activated dynamics on annealing.

Read with the paper's own tests: strain glass as a locally tetragonal, globally cubic
structure whose correlation length is below the system (particle) size; stress-driven
motion as a shape parameter above one; thermally activated dynamics as a shape
parameter of about one (at one decimal place) on the cooling branch; irreversibility
as the cooling-branch value differing from the heating-branch values at bracketing
temperatures (slower relaxation, smaller shape parameter).

not stated: three degenerate: the count and degeneracy of the variants follow from the cubic-to-tetragonal symmetry model the paper adopts; no observation tests them. -/
theorem arXiv_2611_04547_claim_2 :
    R8957074344510c19.value.globalSymmetry = .cubic ∧
    R8957074344510c19.value.localSymmetry = .tetragonal ∧
    R94c3353d38bf14c0.value.valueNm < R0df65ea6171010c2.value.sizeUm * 1000 ∧
    Rba38c278307a076d.value.mechanochemicallyMilled = true ∧
    (1 : Rat) < Rdbab2b056f3d7fb4.value.shapeParameter ∧
    R9fa6d138c7abb55b.value.branch = .cooling ∧
    WithinHalfUnit R9fa6d138c7abb55b.value.shapeParameter (1 : Rat) (1 / 10) ∧
    R0b7692b95be8ca50.value.branch = .heating ∧
    Re96a6819e0736eb7.value.branch = .heating ∧
    R0b7692b95be8ca50.value.temperatureK < R9fa6d138c7abb55b.value.temperatureK ∧
    R9fa6d138c7abb55b.value.temperatureK < Re96a6819e0736eb7.value.temperatureK ∧
    R0b7692b95be8ca50.value.relaxationTimeS < R9fa6d138c7abb55b.value.relaxationTimeS ∧
    Re96a6819e0736eb7.value.relaxationTimeS < R9fa6d138c7abb55b.value.relaxationTimeS ∧
    R9fa6d138c7abb55b.value.shapeParameter < R0b7692b95be8ca50.value.shapeParameter := by
  decide +kernel

/-- Claim 3: Rearrangements occur as scale-free avalanches, as in ferroelastic martensites but without external driving, while the tetragonal polymorph shows none of these features and relaxes fifty times more slowly.

Over the records: a power-law fit to the ball-milled avalanche magnitudes; the
paper's reported agreement of its exponent with cited martensite values (which it
does not print); isothermal measurements with no external stimulus; the three
signatures stated absent in the tetragonal polymorph; and the tetragonal to cubic
relaxation-time ratio at the same temperature rounding to fifty at the nearest ten,
the precision of the paper's approximately fifty. -/
theorem arXiv_2611_04547_claim_3 :
    R9e8eb6e51892f2de.value.specimen = .ballMilledCubic ∧
    (0 : Rat) < R9e8eb6e51892f2de.value.exponent ∧
    R2a85d114c9f8f3a0.value.reportedConsistent = true ∧
    Rf275f2e004c3600c.value.specimen = .ballMilledCubic ∧
    Rf275f2e004c3600c.value.isothermal = true ∧
    Rf275f2e004c3600c.value.externalStimulus = false ∧
    R2281f297c3b96b8b.value.specimen = .heatTreatedTetragonal ∧
    DynamicSignature.compressedRelaxation ∈ R2281f297c3b96b8b.value.absent ∧
    DynamicSignature.recorrelations ∈ R2281f297c3b96b8b.value.absent ∧
    DynamicSignature.scaleFreeAvalanches ∈ R2281f297c3b96b8b.value.absent ∧
    R0dde9b017947c56d.value.specimen = .heatTreatedTetragonal ∧
    Rdbab2b056f3d7fb4.value.specimen = .ballMilledCubic ∧
    R0dde9b017947c56d.value.temperatureK = Rdbab2b056f3d7fb4.value.temperatureK ∧
    WithinHalfUnit
      (R0dde9b017947c56d.value.relaxationTimeS / Rdbab2b056f3d7fb4.value.relaxationTimeS)
      (50 : Rat) 10 := by
  decide +kernel

/-- Claim 4: These dynamics evolve on timescales comparable to ionic diffusion across the particle.

The paper's test is agreement within roughly an order of magnitude; over the records:
the pristine relaxation time is within a factor of ten of the Haven-ratio traversal
estimate across the particle.

not stated: comparable: for the other reading, the Nernst-Einstein estimate, the ratio is about thirteen, which the paper covers only by roughly, for which it gives no tolerance. -/
theorem arXiv_2611_04547_claim_4 :
    Rdbab2b056f3d7fb4.value.specimen = .ballMilledCubic ∧
    Rdbab2b056f3d7fb4.value.relaxationTimeS / Rf12698e89ebd148d.value.timeS ≤ 10 := by
  decide +kernel

/-- Claim 5: mechanochemical synthesis yields not merely a metastable polymorph, but a stress-driven strain glass

Over the records: the mechanochemically milled specimen is globally cubic and locally
tetragonal with a correlation length below the particle size (the paper's strain-glass
test), and its pristine shape parameter is above one (the paper's stress-driven test). -/
theorem arXiv_2611_04547_claim_5 :
    Rba38c278307a076d.value.mechanochemicallyMilled = true ∧
    Rba38c278307a076d.value.specimen = Rdbab2b056f3d7fb4.value.specimen ∧
    R8957074344510c19.value.globalSymmetry = .cubic ∧
    R8957074344510c19.value.localSymmetry = .tetragonal ∧
    R94c3353d38bf14c0.value.valueNm < R0df65ea6171010c2.value.sizeUm * 1000 ∧
    (1 : Rat) < Rdbab2b056f3d7fb4.value.shapeParameter := by
  decide +kernel

end Organum
