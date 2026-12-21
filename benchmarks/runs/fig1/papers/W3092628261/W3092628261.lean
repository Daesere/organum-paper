import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3092628261_intake : Intake :=
  { source := "sha256:d0bc22a4c266681616708a8d57d68512ee31d7c4e70b8022044ecfc8011a200f", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+18538653772d", submitter := "organum-reader" }

/-- The genotype of a group of mice in a study of the RIG-I like receptor adaptor MAVS: wild
    type mice, or mice lacking MAVS. No library word covers mouse genotypes. -/
inductive MavsGenotype where
  /-- wild type mice. -/
  | wildtype
  /-- mice deficient in MAVS. -/
  | mavsDeficient
  deriving DecidableEq, Repr

/-- The infection history of mice when an observation is made in an RSV infection study.
    `primary`: after a single infection. `reinfection d`: after a second infection given `d`
    days after the first. No library word covers infection schedules. -/
inductive RsvInfectionPhase where
  /-- after one infection. -/
  | primary
  /-- after a second infection given this many days after the first. -/
  | reinfection (daysAfterPrimary : Nat)
  deriving DecidableEq, Repr

/-- The unit in which a time after infection is stated. -/
inductive PostInfectionTimeUnit where
  /-- hours after infection. -/
  | hours
  /-- days after infection. -/
  | days
  deriving DecidableEq, Repr

/-- A stretch of time after the most recent infection, from `first` to `last` with both ends
    included, in `unit`. A single time point has `first = last`. -/
structure PostInfectionWindow where
  /-- start of the window. -/
  first : Nat
  /-- end of the window. -/
  last : Nat
  /-- unit of both ends. -/
  unit : PostInfectionTimeUnit
  deriving DecidableEq, Repr

/-- the start of a window, in hours after infection. -/
def PostInfectionWindow.firstHour (w : PostInfectionWindow) : Nat :=
  match w.unit with
  | .hours => w.first
  | .days => w.first * 24

/-- the end of a window, in hours after infection. -/
def PostInfectionWindow.lastHour (w : PostInfectionWindow) : Nat :=
  match w.unit with
  | .hours => w.last
  | .days => w.last * 24

/-- window `a` ends before window `b` starts. -/
def PostInfectionWindow.endsBefore (a b : PostInfectionWindow) : Bool :=
  decide (a.lastHour < b.firstHour)

/-- How a measure in MAVS-deficient mice stands relative to wild type mice, as a paper states
    it in words. It differs from the library's `ReportedTrendDirection`, which is a trend of a
    measure against a predictor, not a comparison of two groups. -/
inductive StatedRelativeLevel where
  /-- higher in the MAVS-deficient mice. -/
  | higher
  /-- lower in the MAVS-deficient mice. -/
  | lower
  /-- the same or not different. -/
  | similar
  deriving DecidableEq, Repr

/-- A statement that a set of inflammatory mediators was detected in a tissue, in each of the
    listed genotypes, over a window after infection. The levels themselves are shown only in
    figures. -/
structure StatedMediatorDetection where
  /-- the mediators, as the paper names them. -/
  mediators : List String
  /-- what was measured for them. -/
  readout : String
  /-- the genotypes in which they were detected. -/
  genotypes : List MavsGenotype
  /-- the infection history. -/
  phase : RsvInfectionPhase
  /-- when they were detected. -/
  window : PostInfectionWindow
  /-- the tissue. -/
  tissue : String
  /-- how they were measured. -/
  method : String
  /-- the animals. -/
  animals : String
  /-- where the values are shown. -/
  basis : String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- A statement comparing the size of a later peak of mediators with an earlier one in one
    genotype, with the window of each peak. -/
structure StatedPeakSizeComparison where
  /-- the mediators compared. -/
  mediators : String
  /-- the genotype. -/
  genotype : MavsGenotype
  /-- the window of the later peak. -/
  laterPeak : PostInfectionWindow
  /-- the window of the earlier peak. -/
  earlierPeak : PostInfectionWindow
  /-- whether the paper states the later peak is smaller. -/
  laterSmaller : Bool
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- A statement of whether an immune response at a time after infection depends on signaling
    through MAVS. -/
structure StatedMavsDependence where
  /-- the response. -/
  response : String
  /-- the mediators named. -/
  mediators : List String
  /-- the infection history. -/
  phase : RsvInfectionPhase
  /-- when the response occurs. -/
  window : PostInfectionWindow
  /-- whether the response is stated to depend on MAVS signaling. -/
  dependentOnMavs : Bool
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- The day after infection at which a response peaks, as a paper takes it from cited work. -/
structure CitedResponsePeak where
  /-- the response. -/
  response : String
  /-- the infection history. -/
  phase : RsvInfectionPhase
  /-- the day of the peak, in days after infection. -/
  dayPostInfection : Nat
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A comparison of one measure between MAVS-deficient and wild type mice, as the paper states
    it in words. `mavsDeficientRelativeToWildtype` is `none` when the paper states only the
    significance. `statedSignificant` is `none` when the text says nothing on significance. -/
structure StatedGenotypeComparison where
  /-- the measure. -/
  measure : String
  /-- the tissue or sample. -/
  tissue : String
  /-- the infection history. -/
  phase : RsvInfectionPhase
  /-- when it was measured, counted from the most recent infection. -/
  timing : PostInfectionWindow
  /-- how the MAVS-deficient mice stand relative to the wild type mice. -/
  mavsDeficientRelativeToWildtype : Option StatedRelativeLevel
  /-- whether the text states the difference is significant. -/
  statedSignificant : Option Bool
  /-- how the measure was obtained. -/
  method : String
  /-- the animals. -/
  animals : String
  /-- where the values are shown. -/
  basis : String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- A range of percentages stated for one genotype. -/
structure GenotypePercentRange where
  /-- the measure. -/
  measure : String
  /-- the tissue. -/
  tissue : String
  /-- the genotype. -/
  genotype : MavsGenotype
  /-- the infection history. -/
  phase : RsvInfectionPhase
  /-- when it was measured. -/
  timing : PostInfectionWindow
  /-- lower end of the stated range, in percent. -/
  lowPercent : Nat
  /-- upper end of the stated range, in percent. -/
  highPercent : Nat
  /-- how the measure was obtained. -/
  method : String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- the mice of the study. -/
private def rsvMice : String :=
  "gender- and age-matched wild type and MAVS-deficient mice bred under specific pathogen-free conditions, infected intranasally with plaque-purified human RSV"

/-- where the values are shown. -/
private def statedInText : String :=
  "stated in the results text; the values are shown only in figures"

/-- the source of measured observations. -/
private def thisPaperMeasured : String :=
  "this paper, measured by the authors"

/-- flow cytometry of T cells. -/
private def flowCounts : String :=
  "flow cytometry of isolated cells stained for cell surface markers"

/-- intracellular staining after peptide restimulation. -/
private def peptideStaining : String :=
  "ex vivo restimulation with the RSV M peptide, intracellular staining for granzyme B and IFN-gamma, flow cytometry"

/-- Second peak of lung mediators in both genotypes, primary infection. -/
def Raf15f96770a2716c : Record StatedMediatorDetection :=
  { value :=
      { mediators := ["Tnfa", "Il6", "Il1b", "CCL2"],
        readout := "relative gene expression of Tnfa, Il6 and Il1b; protein of CCL2",
        genotypes := [.wildtype, .mavsDeficient],
        phase := .primary,
        window := { first := 5, last := 7, unit := .days },
        tissue := "lung",
        method := "quantitative RT-PCR of lung tissue for the genes and Luminex of lung homogenate for the chemokine, in a time course of the primary infection",
        animals := rsvMice, basis := statedInText, source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- The second peak is smaller than the first peak in wild type mice. -/
def Rb3f7d072dcbbec95 : Record StatedPeakSizeComparison :=
  { value :=
      { mediators := "the mediators of the second peak (lung cytokine gene expression and chemokine protein)",
        genotype := .wildtype,
        laterPeak := { first := 5, last := 7, unit := .days },
        earlierPeak := { first := 18, last := 24, unit := .hours },
        laterSmaller := true,
        source := "this paper's figure together with previously published work of the authors' group" },
    intake := W3092628261_intake }

/-- The early innate mediators depend on MAVS signaling, as previously published. -/
def R51656dd53dd1fce9 : Record StatedMavsDependence :=
  { value :=
      { response := "rapid and transient induction of early innate immune mediators",
        mediators := ["type I IFNs", "IL-6", "TNF-alpha"],
        phase := .primary,
        window := { first := 18, last := 24, unit := .hours },
        dependentOnMavs := true,
        source := "cited works, previously published" },
    intake := W3092628261_intake }

/-- The discussion's reading of the second peak: a wider window, in wild type mice. -/
def Rcfc24d8d30670d9b : Record StatedMediatorDetection :=
  { value :=
      { mediators := ["CCL2", "CXCL1", "CXCL9", "CXCL10"],
        readout := "chemokines as listed in the discussion; the discussion also lists pro-inflammatory cytokines and immune cells",
        genotypes := [.wildtype],
        phase := .primary,
        window := { first := 4, last := 9, unit := .days },
        tissue := "lung",
        method := "time course of the primary infection",
        animals := rsvMice, basis := "stated in the discussion; the values are shown only in figures",
        source := "this paper, confirming previously described cited work" },
    intake := W3092628261_intake }

/-- The day taken as the peak of the T cell response, from cited work. -/
def Re434a086e0c693d0 : Record CitedResponsePeak :=
  { value :=
      { response := "T cell response", phase := .primary, dayPostInfection := 8,
        source := "cited works" },
    intake := W3092628261_intake }

/-- CXCL1 in the second peak: more prominent in MAVS-deficient mice. -/
def R4eda7a9ef064bd23 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "induction of CXCL1", tissue := "lung", phase := .primary,
        timing := { first := 4, last := 5, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := none,
        method := "quantitative RT-PCR of lung tissue relative to the housekeeping gene Gapdh",
        animals := rsvMice, basis := statedInText, source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Lung CD4+ T cells, primary infection. -/
def R83632a9d761e9d4e : Record StatedGenotypeComparison :=
  { value :=
      { measure := "number of CD4+ T cells", tissue := "lung tissue", phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := some true,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Lung CD8+ T cells, primary infection. -/
def R50cf7250ce6d92dc : Record StatedGenotypeComparison :=
  { value :=
      { measure := "number of CD8+ T cells", tissue := "lung tissue", phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := some true,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Airway T cell recruitment, primary infection. -/
def R3aa3f4d6eb4da8f2 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "T cells recruited", tissue := "airways (bronchoalveolar lavage cells)",
        phase := .primary, timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .similar, statedSignificant := none,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Tetramer positive CD8+ T cells in the lung, primary infection. -/
def Raa612069edc05703 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "percentage and number of M tetramer positive CD8+ T cells",
        tissue := "lung tissue", phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .similar, statedSignificant := none,
        method := "tetramer staining and flow cytometry", animals := rsvMice,
        basis := statedInText, source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- GzmB+ fraction of CD8+ T cells in MAVS-deficient mice, primary infection. -/
def R3d98e2556bb77def : Record GenotypePercentRange :=
  { value :=
      { measure := "percentage of CD8+ T cells expressing GzmB", tissue := "airway and lungs",
        genotype := .mavsDeficient, phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        lowPercent := 40, highPercent := 50, method := peptideStaining,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- GzmB+ fraction of CD8+ T cells in wild type mice, primary infection. -/
def Ra3121c7706a48716 : Record GenotypePercentRange :=
  { value :=
      { measure := "percentage of CD8+ T cells expressing GzmB", tissue := "airway and lungs",
        genotype := .wildtype, phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        lowPercent := 30, highPercent := 40, method := peptideStaining,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Number of GzmB+ CD8+ T cells in the lung, primary infection. -/
def R313b1ba5044b0033 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "number of GzmB+ CD8+ T cells after ex vivo peptide restimulation",
        tissue := "lung tissue", phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := some true,
        method := peptideStaining, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- IFN-gamma capacity of CD8+ T cells, primary infection. -/
def Rda02552307c5d28d : Record StatedGenotypeComparison :=
  { value :=
      { measure := "capacity of CD8+ T cells to produce IFN-gamma after ex vivo peptide restimulation",
        tissue := "lung and airways", phase := .primary,
        timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := none, statedSignificant := some false,
        method := peptideStaining, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Granzyme B in airway fluid, primary infection. -/
def Rc34043396bea73e9 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "granzyme B level", tissue := "bronchoalveolar lavage fluid",
        phase := .primary, timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := some true,
        method := "ELISA", animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- IFN-gamma in airway fluid, primary infection. -/
def Rbd27c7a3810d6ed2 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "IFN-gamma level", tissue := "bronchoalveolar lavage fluid",
        phase := .primary, timing := { first := 8, last := 8, unit := .days },
        mavsDeficientRelativeToWildtype := some .higher, statedSignificant := some true,
        method := "ELISA", animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Lung CD4+ T cells after re-infection. -/
def R5a4498c00ca22d8d : Record StatedGenotypeComparison :=
  { value :=
      { measure := "absolute number of CD4+ T cells", tissue := "lung tissue",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := none,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Lung CD8+ T cells after re-infection. -/
def Rfd3f32c42a1b93ac : Record StatedGenotypeComparison :=
  { value :=
      { measure := "absolute number of CD8+ T cells", tissue := "lung tissue",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := none,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Airway T cells after re-infection. -/
def R4ce1941187cc24ac : Record StatedGenotypeComparison :=
  { value :=
      { measure := "expansion/recruitment of T cells", tissue := "airways",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .similar, statedSignificant := none,
        method := flowCounts, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Lung M-tetramer positive cells after re-infection. -/
def R0874aedce4bee5bf : Record StatedGenotypeComparison :=
  { value :=
      { measure := "M-tetramer positive cells", tissue := "lung",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := none,
        method := "tetramer staining and flow cytometry", animals := rsvMice,
        basis := statedInText, source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- IFN-gamma secreted by lung cells upon peptide stimulation after re-infection. -/
def Rb8efc05babafb1b3 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "IFN-gamma secreted by lung cells upon CD8+ T cell peptide stimulation",
        tissue := "lung single-cell suspensions",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := none,
        method := "lung cells restimulated with the RSV M peptide at several concentrations; IFN-gamma in the supernatants by ELISA",
        animals := rsvMice, basis := statedInText, source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- GzmB+ CD8+ T cells after re-infection. -/
def R897c923ee615d957 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "frequency and number of GzmB+ CD8+ T cells after short peptide restimulation",
        tissue := "lung tissue and airways",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := some true,
        method := peptideStaining, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Multifunctional (IFN-gamma and GzmB) CD8+ T cells after re-infection. -/
def R55c9c0e13d991364 : Record StatedGenotypeComparison :=
  { value :=
      { measure := "frequency and number of multifunctional (IFN-gamma and GzmB) CD8+ T cells after short peptide restimulation",
        tissue := "lung tissue and airways",
        phase := .reinfection 21, timing := { first := 4, last := 4, unit := .days },
        mavsDeficientRelativeToWildtype := some .lower, statedSignificant := some true,
        method := peptideStaining, animals := rsvMice, basis := statedInText,
        source := thisPaperMeasured },
    intake := W3092628261_intake }

/-- Claim 1: We describe a second peak of pro-inflammatory mediators during the primary immune response to RSV that coincides with the arrival of T cells into the lung.

    Proved part: during the primary infection of wild type mice, lung Tnfa, Il6 and Il1b
    expression and CCL2 protein are detected on days 5 to 7. This window is the paper's
    second peak, which comes after the first peak at 18 to 24 hours.
    not stated: coincides with the arrival of T cells into the lung: the paper counts lung T cells only on day 8 of the primary infection and gives no time course of T cell arrival and no criterion for coinciding. Day 8, which it takes from cited work as the T cell peak, lies outside the days 5 to 7 of its results reading of the second peak and inside the days 4 to 9 of its discussion reading. -/
theorem W3092628261_claim_1 :
    Raf15f96770a2716c.value.phase = .primary ∧
    MavsGenotype.wildtype ∈ Raf15f96770a2716c.value.genotypes ∧
    Raf15f96770a2716c.value.window = { first := 5, last := 7, unit := .days } ∧
    Rb3f7d072dcbbec95.value.genotype = .wildtype ∧
    Rb3f7d072dcbbec95.value.laterPeak = Raf15f96770a2716c.value.window ∧
    Rb3f7d072dcbbec95.value.earlierPeak.endsBefore Rb3f7d072dcbbec95.value.laterPeak = true := by
  decide +kernel

/-- Claim 2: This second peak of cytokines/chemokines is regulated differently than the early peak and is largely independent of signaling via MAVS.

    Proved part: the second-peak mediators are detected in MAVS-deficient mice on days 5 to
    7. The early mediators of the first 18 to 24 hours are stated, from cited work, to
    depend on MAVS signaling. The early window ends before the second starts.
    not stated: largely: the paper gives no measure of how much of the second peak is independent of MAVS; it compares levels only in figures. -/
theorem W3092628261_claim_2 :
    Raf15f96770a2716c.value.phase = .primary ∧
    MavsGenotype.mavsDeficient ∈ Raf15f96770a2716c.value.genotypes ∧
    R51656dd53dd1fce9.value.phase = .primary ∧
    R51656dd53dd1fce9.value.dependentOnMavs = true ∧
    R51656dd53dd1fce9.value.window.endsBefore Raf15f96770a2716c.value.window = true := by
  decide +kernel

/-- Claim 3: This was concurrent with Mavs−/− mice mounting a strong T cell response to primary RSV infection, with robust IFN-γ; and Granzyme B production.

    (The genotype mark is written here with the minus sign U+2212, as the paper prints it.
    The claim list writes it with ASCII hyphens, which would end this comment.)

    Proved part: on day 8 of the primary infection, MAVS-deficient mice have significantly
    more CD4+ and CD8+ T cells in the lung tissue than wild type mice, and significantly
    more GzmB+ CD8+ T cells there. They also have significantly higher granzyme B and
    IFN-gamma levels in the airway fluid.
    not stated: strong: the paper gives no criterion for a strong T cell response.
    not stated: robust: the paper gives no criterion for robust production; the IFN-gamma capacity of CD8+ T cells did not differ significantly between genotypes.
    not stated: concurrent: the T cells are measured only on day 8, outside the days 5 to 7 of the results reading of the second peak and inside the days 4 to 9 of the discussion reading; the paper gives no criterion for concurrence. -/
theorem W3092628261_claim_3 :
    R83632a9d761e9d4e.value.measure = "number of CD4+ T cells" ∧
    R83632a9d761e9d4e.value.phase = .primary ∧
    R83632a9d761e9d4e.value.mavsDeficientRelativeToWildtype = some .higher ∧
    R83632a9d761e9d4e.value.statedSignificant = some true ∧
    R50cf7250ce6d92dc.value.measure = "number of CD8+ T cells" ∧
    R50cf7250ce6d92dc.value.phase = .primary ∧
    R50cf7250ce6d92dc.value.mavsDeficientRelativeToWildtype = some .higher ∧
    R50cf7250ce6d92dc.value.statedSignificant = some true ∧
    R313b1ba5044b0033.value.phase = .primary ∧
    R313b1ba5044b0033.value.mavsDeficientRelativeToWildtype = some .higher ∧
    R313b1ba5044b0033.value.statedSignificant = some true ∧
    Rc34043396bea73e9.value.measure = "granzyme B level" ∧
    Rc34043396bea73e9.value.phase = .primary ∧
    Rc34043396bea73e9.value.mavsDeficientRelativeToWildtype = some .higher ∧
    Rc34043396bea73e9.value.statedSignificant = some true ∧
    Rbd27c7a3810d6ed2.value.measure = "IFN-gamma level" ∧
    Rbd27c7a3810d6ed2.value.phase = .primary ∧
    Rbd27c7a3810d6ed2.value.mavsDeficientRelativeToWildtype = some .higher ∧
    Rbd27c7a3810d6ed2.value.statedSignificant = some true := by
  decide +kernel

/-- Claim 4: However, after RSV re-infection, Mavs−/− mice showed fewer CD4+ and CD8+ short term memory T cells and their capacity to produce IFN-γ; and Granzyme B, was decreased.

    (The genotype mark is written here with the minus sign U+2212, as the paper prints it.
    The claim list writes it with ASCII hyphens, which would end this comment.)

    Four days after a re-infection given 21 days after the primary one, MAVS-deficient mice
    have fewer CD4+ and CD8+ T cells in the lung tissue than wild type mice. The text states
    the direction, not its significance; in the airways the numbers were similar. Their lung
    cells secrete less IFN-gamma upon CD8+ T cell peptide stimulation. The frequency and
    number of GzmB+ CD8+ T cells, and of multifunctional (IFN-gamma and GzmB) CD8+ T cells,
    are significantly reduced. -/
theorem W3092628261_claim_4 :
    R5a4498c00ca22d8d.value.measure = "absolute number of CD4+ T cells" ∧
    R5a4498c00ca22d8d.value.phase = .reinfection 21 ∧
    R5a4498c00ca22d8d.value.mavsDeficientRelativeToWildtype = some .lower ∧
    Rfd3f32c42a1b93ac.value.measure = "absolute number of CD8+ T cells" ∧
    Rfd3f32c42a1b93ac.value.phase = .reinfection 21 ∧
    Rfd3f32c42a1b93ac.value.mavsDeficientRelativeToWildtype = some .lower ∧
    Rb8efc05babafb1b3.value.phase = .reinfection 21 ∧
    Rb8efc05babafb1b3.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R897c923ee615d957.value.phase = .reinfection 21 ∧
    R897c923ee615d957.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R897c923ee615d957.value.statedSignificant = some true ∧
    R55c9c0e13d991364.value.phase = .reinfection 21 ∧
    R55c9c0e13d991364.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R55c9c0e13d991364.value.statedSignificant = some true := by
  decide +kernel

/-- Claim 5: In sum, cytosolic recognition of RSV is important not only for initiating innate anti-viral responses but also for generating or maintaining efficient, short term T cell memory responses.

    Proved part: the early innate mediators are stated, from cited work, to depend on MAVS,
    the adaptor of the cytosolic RIG-I like receptors. After re-infection, MAVS-deficient
    mice have fewer lung CD4+ and CD8+ T cells than wild type mice, and significantly fewer
    GzmB+ and multifunctional CD8+ T cells.
    not stated: important: the paper gives no criterion for importance.
    not stated: generating or maintaining: the paper does not test whether the deficit arises in the generation, the maintenance or the re-activation of memory T cells; its discussion names re-activation as an alternative.
    not stated: efficient: the paper gives no criterion for an efficient memory response. -/
theorem W3092628261_claim_5 :
    R51656dd53dd1fce9.value.dependentOnMavs = true ∧
    R5a4498c00ca22d8d.value.phase = .reinfection 21 ∧
    R5a4498c00ca22d8d.value.mavsDeficientRelativeToWildtype = some .lower ∧
    Rfd3f32c42a1b93ac.value.phase = .reinfection 21 ∧
    Rfd3f32c42a1b93ac.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R897c923ee615d957.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R897c923ee615d957.value.statedSignificant = some true ∧
    R55c9c0e13d991364.value.mavsDeficientRelativeToWildtype = some .lower ∧
    R55c9c0e13d991364.value.statedSignificant = some true := by
  decide +kernel

end Organum
