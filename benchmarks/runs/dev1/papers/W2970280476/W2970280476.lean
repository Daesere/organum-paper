import Organum.Core
import Organum.W2100622689

namespace Organum

/-- how this file came in. -/
def W2970280476_intake : Intake :=
  { source := "sha256:79f6fc0578dd4c28bb6b49f4e358ca8cebd53a082f36aa606c07fb7f0371448c", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9702ba8aab39+organum@v0.2.0+741f6dc009ac", submitter := "organum-reader" }

/-- an outcome reported for one sample of a series, where `κ` is whatever tells the samples
    apart (a temperature, a solvent, a surface). Unlike `ScenarioOutcome`, which is tied to
    fleet effort scenarios, the samples may be of any kind. -/
structure OutcomeFor (κ : Type) (α : Type) where
  sample  : κ
  outcome : α

/-- a number printed with a half-width after the sign ±. What the half-width stands for is not
    part of the word. Unlike `PosteriorQuantiles`, it claims nothing about a distribution. -/
structure PlusMinus where
  center    : Rat
  halfWidth : Rat

/-- a number together with the paper's own word of precision before it, such as "almost" or
    "around". Unlike a plain `Rat`, it keeps a hedged number apart from an exact one. -/
structure HedgedNumber where
  hedge  : String
  number : Rat

/-- whether an analysis gave a result, or could not be done at all. Unlike an unknown in
    `ReportedFinding.unknowns`, which is something the paper leaves unsaid, `notPossible` is
    something the paper says. -/
inductive AnalysisOutcome (α : Type) where
  /-- the analysis was done and gave this result -/
  | obtained (result : α)
  /-- the paper says the analysis could not be done, for this reason -/
  | notPossible (reason : String)

/-- whether a spectral band was seen in a sample. `notObserved` does not say that the
    species behind the band is absent, only that the band was not seen. -/
inductive BandDetection where
  /-- the band or bands were seen -/
  | observed
  /-- the band or bands were not seen -/
  | notObserved

/-- a search for the same spectral bands in several samples: the positions of the bands, and
    for each sample whether they were seen. -/
structure BandSurvey (κ : Type) where
  positions : List HedgedNumber
  samples   : List (OutcomeFor κ BandDetection)

/-- a change that a paper reports in words, without a number. -/
inductive JudgedChange where
  /-- said to have increased or improved -/
  | increased
  /-- said to have increased significantly; no statistical test is implied -/
  | increasedSignificantly
  /-- said to show no obvious change -/
  | noObviousChange

/-- a likeness that a paper reports in words: what the sample is compared with, in which
    respect, and the paper's judgement. Unlike `JudgedChange`, it compares two different
    objects, not one object before and after a treatment. -/
structure JudgedLikeness where
  reference : String
  aspect    : String
  judgement : String

/-- the solvent mixed with hydrochloric acid in a solvothermal synthesis. -/
inductive GrowthSolvent where
  /-- ethanol -/
  | ethanol
  /-- ethylene glycol -/
  | ethyleneGlycol
  /-- water -/
  | water

/-- the surface of a substrate: as bought, or covered with a nanostructure grown in a solvent. -/
inductive SubstrateSurface where
  /-- no nanostructure -/
  | pristine
  /-- covered with a nanostructure grown solvothermally in this solvent -/
  | nanostructured (solvent : GrowthSolvent)

/-- the molecule that is grafted. -/
private def oximeMolecule : String :=
  "(E)-4-((hydroxyimino)methyl)benzoic acid, a bifunctional oxime with a carboxyl group as \
   tethering function for TiO2"

/-- the cantilevers used. -/
private def cantileverKind : String :=
  "tipless silicon microcantilevers (TL-NCL-50 type, NanoSensors), 7 um thick, 225 um long, \
   38 um wide, one side given a titanium seed layer before solvothermal growth of TiO2"

/-- the grafting procedure. -/
private def graftingProcedure : String :=
  "grafting on wafers: 0.010 g of the oxime dissolved in 5 mL of acetonitrile/tert-butanol (1:1), \
   TiO2 nanorod-coated wafer dipped in the solution and heated at 70 C for 24 h, then rinsed with \
   acetone and ethanol to remove residual oxime not covalently attached"

/-- how the grafting was carried over to cantilevers. -/
private def cantileverGrafting : String :=
  graftingProcedure ++ "; for cantilevers the paper says in one place that the same procedure was \
   used and in another that it was adapted and applied to microcantilevers"

/-- how the oxime loading was determined. -/
private def loadingMethod : String :=
  graftingProcedure ++ "; oxime then desorbed by dipping the sample in 3 mL of 0.01 M NaOH for \
   30 min, absorbance of the solution read at about 292 nm by UV-vis spectroscopy and converted \
   with a linear calibration (A = 17920 C, C in M), divided by the wafer area"

/-- how the resonance frequency shift was measured. -/
private def shiftMethod : String :=
  "resonance frequency recorded with the cantilever in the head of a PicoSPM AFM multimode \
   microscope, first in reference air until stable, then for 10 min in air loaded with dimethyl \
   methylphosphonate (DMMP) vapour"

/-- the conditions of the detection tests. -/
private def shiftConditions : String :=
  "500 ppm of DMMP in air, air stream of 50 mL/min, 23 C"

/-- the synthesis conditions of the temperature series. -/
private def temperatureSeries : String :=
  "1 x 1 cm2 silicon wafers with a titanium seed layer annealed at 800 C; TiO2 grown for 8 h in \
   30 mL of an equal volume mixture of hydrochloric acid and ethanol, 0.25 mL of titanium \
   tetraisopropoxide (TTIP) and 0.5 mL of triethylamine hydrochloride, only the temperature varied"

/-- the synthesis conditions of the solvent series. -/
private def solventSeries : String :=
  "silicon wafers with a seed layer; TiO2 grown at 150 C for 8 h with hydrochloric acid and \
   0.25 mL of TTIP, ethanol being replaced with ethylene glycol or water"

/-- whether the grafted molecules could be analysed on the cantilevers themselves. -/
def R3769efd991b4e181 : Record (ReportedFinding
    (List (OutcomeFor String (AnalysisOutcome String)))) :=
  { value :=
      { subject := "oxime molecules grafted on TiO2-nanostructured cantilevers; " ++ oximeMolecule
        quantity := "outcome of each kind of analysis of the grafted molecules (sample = kind of \
          analysis)"
        unit := "none"
        method := cantileverGrafting
        conditions := cantileverKind
        data := "stated by the authors for their functionalized cantilevers"
        origin := .thisPaper "Section 2.4"
        unknowns := ["which analyses were tried, if any"]
        value :=
          [ ⟨"quantitative", .notPossible "very small size of the substrate"⟩,
            ⟨"qualitative", .notPossible "very small size of the substrate"⟩ ] }
    intake := W2970280476_intake }

/-- likeness of the nanostructures on cantilevers to those on wafers. -/
def Ree7fa25708c9628f : Record (ReportedFinding
    (List (OutcomeFor GrowthSolvent JudgedLikeness))) :=
  { value :=
      { subject := "TiO2 nanostructures grown on microcantilevers, before grafting; "
          ++ cantileverKind
        quantity := "likeness to the TiO2 nanostructure grown on silicon wafers with the same \
          solvent"
        unit := "none"
        method := "scanning electron microscopy"
        conditions := "ethanol: 0.5 mL of TTIP at 150 C for 8 h"
        data := "SEM images; the paper shows examples"
        origin := .thisPaper "Section 2.4, Figure 8 (ethanol) and Figure S5 (water, ethylene glycol)"
        unknowns := ["how likeness was judged", "how many cantilevers were imaged"]
        value :=
          [ ⟨.ethanol, ⟨"TiO2 nanostructure synthesized on silicon wafers (1 x 1 cm2)",
              "morphology", "very similar"⟩⟩,
            ⟨.water, ⟨"TiO2 nanostructured wafers synthesized with the same solvent",
              "nanostructure", "highly similar"⟩⟩,
            ⟨.ethyleneGlycol, ⟨"TiO2 nanostructured wafers synthesized with the same solvent",
              "nanostructure", "highly similar"⟩⟩ ] }
    intake := W2970280476_intake }

/-- frequency shifts of cantilevers that were not functionalized with oxime. -/
def R6bc92978f3ffe242 : Record (ReportedFinding (List (OutcomeFor SubstrateSurface Rat))) :=
  { value :=
      { subject := "microcantilevers without grafted oxime; " ++ cantileverKind
        quantity := "size of the drop in resonance frequency on exposure to DMMP"
        unit := "Hz"
        method := shiftMethod
        conditions := shiftConditions ++ "; nanostructured cantilevers prepared with 0.5 mL of TTIP"
        data := "measured; tests said to be reproduced several times for each sample with good \
          reproducibility"
        origin := .thisPaper "Section 2.4 and Figure 9a"
        unknowns := ["the uncertainty of each shift",
          "whether each shift is from one run or an average"]
        value :=
          [ ⟨.pristine, 11⟩, ⟨.nanostructured .ethyleneGlycol, 256⟩,
            ⟨.nanostructured .water, 556⟩, ⟨.nanostructured .ethanol, 833⟩ ] }
    intake := W2970280476_intake }

/-- what is left open about the shift of 1319 Hz. -/
private def shift1319Unknowns : List String :=
  ["which cantilever the number belongs to: the sentence names the nanostructure synthesized in \
    water and its low amount of bound oxime, then gives 1319 Hz in accordance with a high surface \
    area and a high loading, which the paper elsewhere ascribes to the ethanol nanostructure; \
    each reading has its own record",
   "the TTIP volume used for this cantilever",
   "the uncertainty of the shift"]

/-- the shift of 1319 Hz, read as that of the functionalized ethanol-grown cantilever. -/
def Rab319c03b253dc85 : Record (ReportedFinding (OutcomeFor SubstrateSurface Rat)) :=
  { value :=
      { subject := "oxime-functionalized nanostructured microcantilever; " ++ cantileverKind
        quantity := "size of the shift in resonance frequency on exposure to DMMP; reading in \
          which the number belongs to the cantilever nanostructured in ethanol"
        unit := "Hz"
        method := shiftMethod ++ "; " ++ cantileverGrafting
        conditions := shiftConditions
        data := "measured; tests said to be reproduced several times for each sample with good \
          reproducibility"
        origin := .thisPaper "Section 2.4"
        unknowns := shift1319Unknowns
        value := ⟨.nanostructured .ethanol, 1319⟩ }
    intake := W2970280476_intake }

/-- the shift of 1319 Hz, read as that of the functionalized water-grown cantilever. -/
def Rfce9a6ee7db9d999 : Record (ReportedFinding (OutcomeFor SubstrateSurface Rat)) :=
  { value :=
      { subject := "oxime-functionalized nanostructured microcantilever; " ++ cantileverKind
        quantity := "size of the shift in resonance frequency on exposure to DMMP; reading in \
          which the number belongs to the cantilever nanostructured in water"
        unit := "Hz"
        method := shiftMethod ++ "; " ++ cantileverGrafting
        conditions := shiftConditions
        data := "measured; tests said to be reproduced several times for each sample with good \
          reproducibility"
        origin := .thisPaper "Section 2.4"
        unknowns := shift1319Unknowns
        value := ⟨.nanostructured .water, 1319⟩ }
    intake := W2970280476_intake }

/-- change of the frequency shift on functionalization, by TTIP volume. -/
def R0389555b326df57d : Record (ReportedFinding (List (OutcomeFor Rat JudgedChange))) :=
  { value :=
      { subject := "nanostructured microcantilevers with and without the oxime treatment; "
          ++ cantileverKind
        quantity := "change of the DMMP-induced frequency shift when the cantilever is \
          functionalized with oxime (sample = TTIP volume of the synthesis, in mL)"
        unit := "none (judged in words)"
        method := shiftMethod ++ "; " ++ cantileverGrafting
        conditions := shiftConditions
        data := "measured; tests said to be reproduced several times for each sample with good \
          reproducibility"
        origin := .thisPaper "Section 2.4"
        unknowns := ["the sizes of the increases", "what 'significantly' rests on",
          "the synthesis solvent, which this sentence does not name"]
        value := [ ⟨0.25, .increasedSignificantly⟩, ⟨0.5, .increasedSignificantly⟩ ] }
    intake := W2970280476_intake }

/-- change of the sensing response on functionalization, by synthesis solvent. -/
def R430828301f8c5111 : Record (ReportedFinding (List (OutcomeFor GrowthSolvent JudgedChange))) :=
  { value :=
      { subject := "nanostructured microcantilevers with and without the oxime treatment; "
          ++ cantileverKind
        quantity := "change of the response to DMMP when the cantilever is functionalized with \
          oxime (sample = synthesis solvent)"
        unit := "none (judged in words)"
        method := shiftMethod ++ "; " ++ cantileverGrafting
        conditions := shiftConditions
        data := "measured; tests said to be reproduced several times for each sample with good \
          reproducibility"
        origin := .thisPaper "Section 2.4 and Figure 9b"
        unknowns := ["the sizes of the changes", "what counts as an obvious change"]
        value :=
          [ ⟨.ethanol, .increased⟩, ⟨.ethyleneGlycol, .increased⟩,
            ⟨.water, .noObviousChange⟩ ] }
    intake := W2970280476_intake }

/-- the factor by which the grafted oxime is said to raise the sensitivity. -/
def R81e93c942cfa95f5 : Record (ReportedFinding Rat) :=
  { value :=
      { subject := "nanostructured surface with grafted oxime-terminated molecules, as a sensor"
        quantity := "factor by which the sensitivity toward organophosphorus compounds in the gas \
          phase rises with the grafted molecules ('to double the sensitivity')"
        unit := "none (ratio)"
        method := "stated in the conclusions as a summary of the detection tests; " ++ shiftMethod
        conditions := shiftConditions ++ "; DMMP is the only compound tested"
        data := "summary of the detection tests; no calculation is shown"
        origin := .thisPaper "Section 3 (Conclusions)"
        unknowns := ["which cantilevers are compared", "how closely 'double' is meant"]
        value := 2 }
    intake := W2970280476_intake }

/-- the noise of the resonance frequency. -/
def R518a028db9530dd7 : Record (ReportedFinding Rat) :=
  { value :=
      { subject := "resonance frequency of a microcantilever before adsorption of DMMP, \
          f0 = 172.42 kHz"
        quantity := "half-width of the noise, printed as ±2 Hz"
        unit := "Hz"
        method := "resonance frequency recorded with the cantilever in the head of a PicoSPM AFM \
          multimode microscope"
        conditions := "before exposure to DMMP; 23 C"
        data := "measured; selection of the cantilever not described"
        origin := .thisPaper "Section 2.4"
        unknowns := ["how the noise was evaluated", "which cantilever it was measured on"]
        value := 2 }
    intake := W2970280476_intake }

/-- Table 1: oxime loading on wafers, by synthesis temperature. -/
def R209cea6f856438a2 : Record (ReportedFinding (List (OutcomeFor Nat PlusMinus))) :=
  { value :=
      { subject := "TiO2 nanorod films on silicon wafers, not cantilevers, grafted with "
          ++ oximeMolecule
        quantity := "amount of oxime per area of wafer (sample = synthesis temperature in C)"
        unit := "nmol cm^-2"
        method := loadingMethod
        conditions := temperatureSeries
        data := "measured on the temperature series"
        origin := .thisPaper "Table 1"
        unknowns := ["what the number after ± stands for", "the number of samples"]
        value :=
          [ ⟨100, ⟨11, 4⟩⟩, ⟨120, ⟨25, 4⟩⟩, ⟨140, ⟨47, 4⟩⟩, ⟨150, ⟨70, 4⟩⟩,
            ⟨160, ⟨61, 4⟩⟩ ] }
    intake := W2970280476_intake }

/-- oxime loading on wafers, by synthesis solvent. -/
def R699e8909a34ef817 : Record (ReportedFinding (List (OutcomeFor GrowthSolvent Rat))) :=
  { value :=
      { subject := "TiO2 nanostructures on silicon wafers, not cantilevers, grafted with "
          ++ oximeMolecule
        quantity := "amount of oxime per area of wafer (sample = synthesis solvent)"
        unit := "nmol cm^-2"
        method := loadingMethod
        conditions := solventSeries
        data := "measured on the solvent series"
        origin := .thisPaper "Section 2.2"
        unknowns := ["the uncertainty, which this passage does not give"]
        value := [ ⟨.water, 8⟩, ⟨.ethyleneGlycol, 34⟩, ⟨.ethanol, 70⟩ ] }
    intake := W2970280476_intake }

/-- the highest oxime loading reported on wafers. -/
def R42b8e4ee605b88f5 : Record (ReportedFinding HedgedNumber) :=
  { value :=
      { subject := "TiO2 nanorods 9.5 um long on a silicon wafer, not a cantilever, grafted with "
          ++ oximeMolecule
        quantity := "amount of oxime per area of wafer"
        unit := "nmol cm^-2"
        method := loadingMethod
        conditions := "nanorods grown at 150 C for 8 h in 15 mL of ethanol, 15 mL of hydrochloric \
          acid and 0.5 mL of triethylamine hydrochloride, in a series with 0.25 to 3 mL of TTIP"
        data := "measured on the TTIP volume series"
        origin := .thisPaper "Section 2.3 and Figure 7a"
        unknowns := ["the uncertainty", "the TTIP volume of this sample, which the text does not \
          state", "the abstract gives 360 without 'almost'"]
        value := ⟨"almost", 360⟩ }
    intake := W2970280476_intake }

/-- Raman bands of the oxime on grafted wafers of the temperature series. -/
def R76dc10bd30754e33 : Record (ReportedFinding (BandSurvey Nat)) :=
  { value :=
      { subject := "TiO2 nanorod films on silicon wafers, not cantilevers, grafted with "
          ++ oximeMolecule
        quantity := "Raman peaks additional to those of rutile and silicon, described as typical \
          vibration bands of the COO group and of C=C from the aromatic ring (sample = synthesis \
          temperature in C)"
        unit := "cm^-1 (peak positions)"
        method := "Raman spectroscopy, excitation at 532 nm; " ++ graftingProcedure
        conditions := temperatureSeries
        data := "spectra of four grafted samples, shown beside one nongrafted sample"
        origin := .thisPaper "Section 2.1, Figure 3a and Figure S3"
        unknowns := ["the peaks of the 100 and 120 C samples are not clearly visible in Figure 3a \
          and are detailed only in the Supporting Information"]
        value :=
          { positions := [⟨"at", 1412⟩, ⟨"at", 1610⟩]
            samples := [ ⟨100, .observed⟩, ⟨120, .observed⟩, ⟨140, .observed⟩,
              ⟨160, .observed⟩ ] } }
    intake := W2970280476_intake }

/-- Raman bands of the oxime on treated wafers of the solvent series. -/
def R4e8f706d2669bf20 : Record (ReportedFinding (BandSurvey GrowthSolvent)) :=
  { value :=
      { subject := "TiO2 nanostructures on silicon wafers, not cantilevers, treated with "
          ++ oximeMolecule
        quantity := "the two Raman peaks related to the oxime molecule (sample = synthesis solvent)"
        unit := "cm^-1 (peak positions)"
        method := "Raman spectroscopy, excitation at 532 nm; " ++ graftingProcedure
        conditions := solventSeries
        data := "spectra of the functionalized solvent series"
        origin := .thisPaper "Section 2.2 and Figure 5d"
        unknowns := ["the ethanol sample is in the figure, but this passage does not describe \
          its peaks"]
        value :=
          { positions := [⟨"at", 1412⟩, ⟨"at", 1610⟩]
            samples := [ ⟨.ethyleneGlycol, .observed⟩, ⟨.water, .notObserved⟩ ] } }
    intake := W2970280476_intake }

/-- UV-vis band of the oxime desorbed from grafted wafers. -/
def Rf0ed501a5a36823c : Record (ReportedFinding (BandSurvey Nat)) :=
  { value :=
      { subject := "solutions obtained by desorption from grafted TiO2 nanorod films on silicon \
          wafers, not cantilevers; " ++ oximeMolecule
        quantity := "absorption band described as a typical aromatic pi-pi* transition (sample = \
          synthesis temperature in C)"
        unit := "nm (band position)"
        method := graftingProcedure ++ "; sample dipped in 3 mL of 0.01 M NaOH for 30 min, \
          solution observed by UV-vis spectroscopy"
        conditions := temperatureSeries
        data := "all samples of the temperature series"
        origin := .thisPaper "Section 2.1 and Figure 4b"
        unknowns := ["the text says 'all the samples' without listing them; the temperatures here \
          are those with a loading in Table 1"]
        value :=
          { positions := [⟨"around", 292⟩]
            samples := [ ⟨100, .observed⟩, ⟨120, .observed⟩, ⟨140, .observed⟩,
              ⟨150, .observed⟩, ⟨160, .observed⟩ ] } }
    intake := W2970280476_intake }

end Organum
