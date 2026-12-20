import Organum.Core
import Organum.W3214805603

/-!
# W7118091147

A low-cost potentiostat compared with a commercial one (Sensit Smart) in a
4-cycle cyclic voltammetry test: the eight rows of Table 3. The abstract gives
the average relative accuracy as 91 % (anodic peak) and 95 % (cathodic peak).
The values of the single cycles refute this: for the cathodic peak their
average is about 97 %, whichever end of the table holds the average column and
whether accuracies or currents are averaged.
-/

namespace Organum

/-- how this file came in. -/
def W7118091147_intake : Intake :=
  { source := "sha256:55478f85e783c2399f917fba603f4974aaf795618df3c43f3ea53cd21ce91fa3", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+c506143e96a9", submitter := "organum-reader" }

/-- an instrument as a paper describes it: its name, who made it, and what is
    said of its construction and measuring range (`none`: nothing is said).
    Unlike `SerumAssay`, it describes a device, not a measurement made with it. -/
structure DescribedInstrument where
  name         : String
  maker        : String
  construction : Option String

/-- a test in which a tested instrument and a reference instrument measure the
    same quantities in repeated runs: the two instruments, the measuring method,
    the sample, the sensor, each statement the paper makes on the number of runs
    (they may disagree), and the settings by name (`none`: the paper does not
    state that setting for this test). Unlike `AnimalDosingExperiment`, it
    compares instruments, not treatments. -/
structure InstrumentComparisonTest where
  tested        : DescribedInstrument
  reference     : DescribedInstrument
  method        : String
  sample        : String
  sensor        : String
  runStatements : List String
  settings      : List (String × Option String)

/-- what a row of an instrument comparison shows: the reading of the tested
    instrument, the reading of the reference instrument, the relative accuracy
    (tested reading divided by reference reading), or the relative error
    (absolute difference of the readings divided by the reference reading). -/
inductive ComparisonQuantity where
  | testedReading
  | referenceReading
  | relativeAccuracy
  | relativeError

/-- the heading of a column in a table of repeated runs: the run with a given
    number, or the average. -/
inductive RunHeading where
  | run (number : Nat)
  | average

/-- one row of a table of repeated runs in an instrument comparison: the test,
    the signal measured, the quantity shown, its unit, the numbers in printed
    order, every order of the column headings the text supports, and the place.
    Unlike `SerumPanelSummary`, it holds the single runs, and it leaves open
    which column is which when the text does. -/
structure RepeatedRunRow where
  test     : InstrumentComparisonTest
  signal   : String
  quantity : ComparisonQuantity
  unit     : String
  cells    : List PrintedNumber
  layouts  : List (List RunHeading)
  origin   : ValueOrigin

/-- the values that stand under run headings, for a given order of headings;
    the value under the average heading is left out. -/
def valuesUnderRuns : List RunHeading → List PrintedNumber → List Rat
  | RunHeading.run _ :: hs, c :: cs => c.value :: valuesUnderRuns hs cs
  | RunHeading.average :: hs, _ :: cs => valuesUnderRuns hs cs
  | _, _ => []

/-- the arithmetic mean of the single runs of a row, for a given order of
    headings. It is calculated from the runs, unlike the number printed under
    the average heading. -/
def RepeatedRunRow.meanOfRuns (r : RepeatedRunRow) (layout : List RunHeading) : Rat :=
  (valuesUnderRuns layout r.cells).foldl (· + ·) 0 /
    ((valuesUnderRuns layout r.cells).length : Rat)

/-- the relative accuracy, in per cent, of the mean reading of a tested
    instrument against the mean reading of a reference instrument. Unlike
    `RepeatedRunRow.meanOfRuns` of an accuracy row, it averages the readings
    first and divides afterwards. -/
def accuracyOfMeanReadings (tested reference : RepeatedRunRow)
    (layout : List RunHeading) : Rat :=
  100 * (tested.meanOfRuns layout / reference.meanOfRuns layout)

/-- the number `x` agrees with the printed number `p` to the decimals printed:
    it lies within half a unit of the last printed decimal. -/
abbrev AgreesAsPrinted (x : Rat) (p : PrintedNumber) : Prop :=
  p.value - 1 / ((2 * 10 ^ p.decimals : Nat) : Rat) ≤ x ∧
    x ≤ p.value + 1 / ((2 * 10 ^ p.decimals : Nat) : Rat)

/-- the potentiostat built in this paper. -/
def flexensEsp32Potentiostat : DescribedInstrument :=
  { name := "low-cost potentiostat of this paper"
    maker := "the authors"
    construction := some "ESP32 microcontroller module, external 16-bit ADC module ADS1115 and 12-bit DAC module MCP4725; voltage sweep range ±1.5 V with about 800 µV resolution, current input range ±580 µA with about 23.5 nA resolution" }

/-- the commercial potentiostat used as reference. -/
def sensitSmartPotentiostat : DescribedInstrument :=
  { name := "Sensit Smart"
    maker := "PalmSens BV"
    construction := none }

/-- the 4-cycle cyclic voltammetry comparison of this paper. -/
def potentiostatCvComparison : InstrumentComparisonTest :=
  { tested := flexensEsp32Potentiostat
    reference := sensitSmartPotentiostat
    method := "cyclic voltammetry (CV), consecutive cycles"
    sample := "potassium ferricyanide electrolyte, as the section on the experimental tests says; the section on the comparison does not name the sample"
    sensor := "screen-printed carbon electrode (Zimmer & Peacock HVSPE Carbon)"
    runStatements :=
      [ "Methods: the multi-cycle CV test was performed for 5 cycles",
        "Results and Table 3: the test had 4 consecutive cycles" ]
    settings :=
      [ ("scan rate", none),
        ("electrolyte concentration", none),
        ("sweep voltage range", none),
        ("how the peak current was read from the voltammogram", none),
        ("whether both instruments measured the same electrode and solution", none) ] }

/-- the two orders of headings the text of Table 3 supports: the average after
    the four cycles, or before them. -/
def fourCycleLayouts : List (List RunHeading) :=
  [ [RunHeading.run 1, RunHeading.run 2, RunHeading.run 3, RunHeading.run 4, RunHeading.average],
    [RunHeading.average, RunHeading.run 1, RunHeading.run 2, RunHeading.run 3, RunHeading.run 4] ]

/-- the anodic peak current. -/
def cvAnodicPeak : String := "anodic (oxidation) peak current, Ianodic"

/-- the cathodic peak current. -/
def cvCathodicPeak : String := "cathodic (reduction) peak current, Icathodic"

/-- a row of Table 3 of this paper, its five numbers printed with one decimal. -/
def potentiostatTable3Row (signal : String) (quantity : ComparisonQuantity)
    (unit : String) (a b c d e : Rat) : RepeatedRunRow :=
  { test := potentiostatCvComparison
    signal := signal
    quantity := quantity
    unit := unit
    cells := [⟨a, 1⟩, ⟨b, 1⟩, ⟨c, 1⟩, ⟨d, 1⟩, ⟨e, 1⟩]
    layouts := fourCycleLayouts
    origin := ValueOrigin.thisPaper "Table 3" }

/-- Table 3: anodic peak current read by the potentiostat of this paper. -/
def R11e611a9e767f109 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvAnodicPeak .testedReading "µA" 39.8 41.5 41.4 43.4 39.6
    intake := W7118091147_intake }

/-- Table 3: cathodic peak current read by the potentiostat of this paper. -/
def R433bcf97bd988c89 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvCathodicPeak .testedReading "µA" (-39.4) (-38.6) (-38.4) (-38.6) (-38.9)
    intake := W7118091147_intake }

/-- Table 3: anodic peak current read by the Sensit Smart. -/
def Rca814c2e480cccc2 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvAnodicPeak .referenceReading "µA" 44.4 43.7 47.4 48.3 43.5
    intake := W7118091147_intake }

/-- Table 3: cathodic peak current read by the Sensit Smart. -/
def R607b0194e7e68012 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvCathodicPeak .referenceReading "µA" (-41.2) (-38.2) (-39.4) (-39.7) (-40.8)
    intake := W7118091147_intake }

/-- Table 3: relative accuracy of the anodic peak current. -/
def R97b769835ece0862 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvAnodicPeak .relativeAccuracy "%" 89.6 94.0 87.2 89.8 91.1
    intake := W7118091147_intake }

/-- Table 3: relative accuracy of the cathodic peak current. -/
def R1ebb7079b47616b9 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvCathodicPeak .relativeAccuracy "%" 95.6 99.1 97.5 97.1 95.0
    intake := W7118091147_intake }

/-- Table 3: relative error of the anodic peak current. -/
def Rdbed1484c983af82 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvAnodicPeak .relativeError "%" 10.4 5.0 12.7 10.2 8.9
    intake := W7118091147_intake }

/-- Table 3: relative error of the cathodic peak current. -/
def Rbb3c855765871ad2 : Record RepeatedRunRow :=
  { value := potentiostatTable3Row cvCathodicPeak .relativeError "%" 4.4 0.9 2.5 2.9 4.0
    intake := W7118091147_intake }

/-- the negation of the claim. The claim says that the average relative accuracy
    of the cyclic voltammetry test was 91 % for the anodic and 95 % for the
    cathodic peak current. Under neither order of the columns of Table 3 do the
    four cycles give these two averages, to the whole per cent printed, whether
    the relative accuracies of the cycles are averaged or the relative accuracy
    of the averaged currents is taken. -/
theorem W7118091147_claim :
    ¬ ∃ layout ∈ R97b769835ece0862.value.layouts,
      (AgreesAsPrinted (R97b769835ece0862.value.meanOfRuns layout) ⟨91, 0⟩ ∧
        AgreesAsPrinted (R1ebb7079b47616b9.value.meanOfRuns layout) ⟨95, 0⟩) ∨
      (AgreesAsPrinted
          (accuracyOfMeanReadings R11e611a9e767f109.value Rca814c2e480cccc2.value layout) ⟨91, 0⟩ ∧
        AgreesAsPrinted
          (accuracyOfMeanReadings R433bcf97bd988c89.value R607b0194e7e68012.value layout) ⟨95, 0⟩) := by
  decide +kernel

end Organum
