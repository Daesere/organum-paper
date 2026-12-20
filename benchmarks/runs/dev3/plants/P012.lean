import Organum.Core
import Organum.W3214805603

/-!
# W2133747441

Hepatic tolerance of the ethyl acetate fraction F1 of Morinda morindoides in
rabbits: serum enzyme activities and metabolite levels by dose and by week, the
tests on them, and the comparisons with normal values the paper reports. The
conclusion itself is not stated as a theorem: the paper gives no criterion for
good tolerance by the liver and does not print the normal limits it relies on.
-/

namespace Organum

/-- how this file came in. -/
def W2133747441_intake : Intake :=
  { source := "sha256:b4aa05613a2dbe4d6706f84185f8060a324cb4446b80effc861ad622d2a157ca", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+d64829367222", submitter := "organum-reader" }

/-- a number in a paper that may be misprinted: either it reads clearly, or the
    characters printed are kept with each number they can be read as. Unlike
    `PrintedNumber`, it can hold a number whose reading is in doubt. -/
inductive PrintedValue where
  | clear (number : PrintedNumber)
  | unclear (text : String) (readings : List PrintedNumber)

/-- one group of animals in a dosing experiment: its label, what it was given,
    the dose per body weight with its unit, and its animals by sex. Unlike
    `SurveyedGroup`, it is a group made by the experimenters. -/
structure DosingArm where
  label    : String
  given    : String
  dose     : Rat
  doseUnit : String
  animals  : Nat
  males    : Nat
  females  : Nat

/-- an experiment in which groups of animals are given a substance at several
    doses and are sampled over time: the animals, the substance and how it was
    made, how it was given, how animals were allocated, the groups, and the
    sampling. Unlike `SurveyedGroup`, the groups are assigned a treatment. -/
structure AnimalDosingExperiment where
  species        : String
  animalSource   : String
  males          : Nat
  females        : Nat
  ageAndWeight   : String
  housing        : String
  substance      : String
  preparation    : String
  administration : String
  weeksTreated   : Nat
  allocation     : String
  arms           : List DosingArm
  sampling       : String

/-- a laboratory measurement of one substance or enzyme activity in serum: what
    is measured, the principle of the method, the wavelength read in nanometres,
    the instrument and kits, and the unit of the result. It describes the
    measurement, not any value obtained with it. -/
structure SerumAssay where
  analyte      : String
  method       : String
  wavelengthNm : Nat
  instrument   : String
  unit         : String

/-- the mean and standard deviation printed for one serum assay, in the unit of
    that assay, with the letter marking the outcome of the post-hoc comparison
    (`none`: no letter printed). Unlike `ScoreMeanSD`, it is about a laboratory
    measurement, and the samples are named by the panel that contains it. -/
structure AssayMeanSD where
  assay  : SerumAssay
  mean   : PrintedValue
  sd     : PrintedNumber
  letter : Option String

/-- a sampling time of an experiment: its label and what period it covers. -/
structure SamplingWeek where
  label  : String
  period : String

/-- one row of a table of serum results: the experiment, the group and the
    sampling week the samples come from, the number `n` printed for the means,
    the results, what the letters beside them mean, and the place. `arm` is
    `none` when the paper does not say which groups the means combine, and
    `week` is `none` when it does not say which weeks they combine. -/
structure SerumPanelSummary where
  experiment : AnimalDosingExperiment
  arm        : Option DosingArm
  week       : Option SamplingWeek
  n          : Option Nat
  results    : List AssayMeanSD
  letterRule : String
  origin     : ValueOrigin

/-- the direction of a change as a paper reports it after a test. -/
inductive ReportedChange where
  | increased
  | decreased
  | notSignificant

/-- the p value of an analysis of variance for the effect of one factor on one
    serum assay: the factor, the method, the level below which the paper calls
    a result significant, the p value as printed, the change the paper reports,
    and any further detail it gives on the effect. -/
structure AnovaEffectTest where
  experiment : AnimalDosingExperiment
  factor     : String
  assay      : SerumAssay
  method     : String
  level      : PrintedNumber
  p          : PrintedNumber
  change     : ReportedChange
  detail     : Option String
  origin     : ValueOrigin

/-- a paper's report that its values do or do not lie within normal (reference)
    limits: the assays, which values were compared, the limits by analyte as
    lowest and highest (`none`: the paper does not print them), the works the
    limits are taken from (empty: none named there), and the reported outcome. -/
structure ReferenceLimitReport where
  experiment : AnimalDosingExperiment
  assays     : List SerumAssay
  compared   : String
  limits     : Option (List (String × Rat × Rat))
  limitsFrom : List String
  within     : Bool
  origin     : ValueOrigin

/-- a finding a paper reports in words without a number of its own: the
    experiment it is about (`none`: it is a general statement), the subject, the
    finding in the recorder's words, and where it comes from. Unlike
    `AnovaEffectTest`, it carries no test result. -/
structure WordedFinding where
  experiment : Option AnimalDosingExperiment
  subject    : String
  finding    : String
  origin     : ValueOrigin

/-- a group of six rabbits given fraction F1 at a dose in µg/kg body weight. -/
def rabbitF1Arm (label : String) (dose : Rat) : DosingArm :=
  { label := label
    given := "1 ml of a solution of fraction F1 per injection"
    dose := dose
    doseUnit := "µg/kg body weight"
    animals := 6
    males := 3
    females := 3 }

/-- group 1, the control group, given physiological fluid. -/
def rabbitF1Gp1 : DosingArm :=
  { label := "Gp1 (control)"
    given := "1 ml of MacEwen physiological fluid per injection"
    dose := 0
    doseUnit := "µg/kg body weight"
    animals := 6
    males := 3
    females := 3 }

/-- group 2, 25 µg/kg. -/
def rabbitF1Gp2 : DosingArm := rabbitF1Arm "Gp2" 25

/-- group 3, 50 µg/kg. -/
def rabbitF1Gp3 : DosingArm := rabbitF1Arm "Gp3" 50

/-- group 4, 75 µg/kg. -/
def rabbitF1Gp4 : DosingArm := rabbitF1Arm "Gp4" 75

/-- group 5, 100 µg/kg. -/
def rabbitF1Gp5 : DosingArm := rabbitF1Arm "Gp5" 100

/-- the experiment of this paper: thirty rabbits in five groups, injected with
    fraction F1 of Morinda morindoides or with physiological fluid. -/
def rabbitF1Experiment : AnimalDosingExperiment :=
  { species := "rabbit, Oryctolagus cuniculus"
    animalSource := "a rabbit farm in Bingerville, southern Ivory Coast"
    males := 15
    females := 15
    ageAndWeight := "about 3 months old, average weight 1.2 ± 0.2 kg"
    housing := "acclimatised for a month and a half at 28 ± 1 °C and 70 ± 5 % humidity; caged by sex within each group; free access to water and food"
    substance := "fraction F1 (golden yellow) of the ethyl acetate extract of the hydroalcohol extract of the leaves of Morinda morindoides (Baker) Milne-Redhead (Rubiaceae), collected in the region of Daloa, Ivory Coast"
    preparation := "dried powdered leaves extracted in distilled water at 80 °C; dry aqueous extract taken up in ethanol and water to give the hydroalcohol extract; this stirred with water and ethyl acetate to give the ethyl acetate extract; this separated on a silica gel 60 column with dichloromethane, then dichloromethane-methanol 95/5, into four fractions by colour, the first being F1"
    administration := "intraperitoneal injection of 1 ml twice a week; the concentrations for the four treated groups are printed as a list of five numbers, 30, 60, 60, 90 and 120 µg/ml, and said to be equivalent to 25, 50, 75 and 100 µg/kg"
    weeksTreated := 4
    allocation := "randomly divided into 5 groups of 6 rabbits, 3 males and 3 females each"
    arms := [rabbitF1Gp1, rabbitF1Gp2, rabbitF1Gp3, rabbitF1Gp4, rabbitF1Gp5]
    sampling := "blood from the marginal ear vein between 8 and 11 am, once a week: in the two weeks before the first treatment (S0), in the four weeks of treatment (S1 to S4) and in the two weeks after it (S5 and S6); serum stored at -20 °C until analysed" }

/-- a serum assay run on the automatic analyser used in this paper. -/
def hitachi902Assay (analyte method : String) (wavelengthNm : Nat)
    (unit : String) : SerumAssay :=
  { analyte := analyte
    method := method
    wavelengthNm := wavelengthNm
    instrument := "Hitachi 902 automatic analyser (Roche), commercial kits and certified controls from Spinreact"
    unit := unit }

/-- alanine aminotransferase activity. -/
def serumAlt : SerumAssay :=
  hitachi902Assay "alanine aminotransferase (ALT)" "kinetic, disappearance of NADH" 340 "IU/L"

/-- aspartate aminotransferase activity. -/
def serumAst : SerumAssay :=
  hitachi902Assay "aspartate aminotransferase (AST)" "kinetic, disappearance of NADH" 340 "IU/L"

/-- alkaline phosphatase activity. -/
def serumAlp : SerumAssay :=
  hitachi902Assay "alkaline phosphatase (ALP)" "kinetic, rate of p-nitrophenol formation" 405 "IU/L"

/-- gamma-glutamyltransferase activity. -/
def serumGgt : SerumAssay :=
  hitachi902Assay "gamma-glutamyltransferase (γGT)" "kinetic, rate of 2-nitro-5-aminobenzoic acid formation" 405 "IU/L"

/-- lactate dehydrogenase activity. -/
def serumLdh : SerumAssay :=
  hitachi902Assay "lactate dehydrogenase (LDH)" "kinetic, disappearance of NADPH" 340 "IU/L"

/-- total cholesterol concentration. -/
def serumTotalCholesterol : SerumAssay :=
  hitachi902Assay "total cholesterol" "colorimetric, cholesterol esterase, oxidase and peroxidase" 500 "g/L"

/-- HDL cholesterol concentration. -/
def serumHdlCholesterol : SerumAssay :=
  hitachi902Assay "HDL cholesterol" "colorimetric, cholesterol esterase, oxidase and peroxidase" 500 "g/L"

/-- triglyceride concentration. -/
def serumTriglycerides : SerumAssay :=
  hitachi902Assay "triglycerides" "colorimetric, lipase, glycerol kinase, oxidase and peroxidase" 500 "g/L"

/-- glucose concentration. -/
def serumGlucose : SerumAssay :=
  hitachi902Assay "glucose" "colorimetric, glucose oxidase and peroxidase" 500 "g/L"

/-- total protein concentration. -/
def serumTotalProtein : SerumAssay :=
  hitachi902Assay "total protein" "colorimetric, copper salts and alkaline medium" 550 "g/L"

/-- a mean and standard deviation both printed clearly with two decimals. -/
def assayTwoDecimals (assay : SerumAssay) (mean sd : Rat)
    (letter : Option String) : AssayMeanSD :=
  { assay := assay
    mean := PrintedValue.clear ⟨mean, 2⟩
    sd := ⟨sd, 2⟩
    letter := letter }

/-- what the letters in the tables of this paper mean. -/
def rabbitF1LetterRule : String :=
  "within a column, values without a common letter differ (p < 0.05); letters earlier in the alphabet mark lower values"

/-- a row of Table 3 or 4: one dose group, the weeks combined not being stated. -/
def rabbitF1DoseRow (arm : DosingArm) (place : String)
    (results : List AssayMeanSD) : SerumPanelSummary :=
  { experiment := rabbitF1Experiment
    arm := some arm
    week := none
    n := some 6
    results := results
    letterRule := rabbitF1LetterRule
    origin := ValueOrigin.thisPaper place }

/-- a row of Table 5 or 6: one sampling week, the groups combined not being
    stated. -/
def rabbitF1WeekRow (week : SamplingWeek) (place : String)
    (results : List AssayMeanSD) : SerumPanelSummary :=
  { experiment := rabbitF1Experiment
    arm := none
    week := some week
    n := some 6
    results := results
    letterRule := rabbitF1LetterRule
    origin := ValueOrigin.thisPaper place }

/-- sampling time S0. -/
def rabbitF1S0 : SamplingWeek := ⟨"S0", "the two weeks before the first treatment"⟩

/-- sampling time S1. -/
def rabbitF1S1 : SamplingWeek := ⟨"S1", "first week of treatment"⟩

/-- sampling time S2. -/
def rabbitF1S2 : SamplingWeek := ⟨"S2", "second week of treatment"⟩

/-- sampling time S3. -/
def rabbitF1S3 : SamplingWeek := ⟨"S3", "third week of treatment"⟩

/-- sampling time S4. -/
def rabbitF1S4 : SamplingWeek := ⟨"S4", "fourth week of treatment"⟩

/-- sampling time S5. -/
def rabbitF1S5 : SamplingWeek := ⟨"S5", "first week after the treatment period"⟩

/-- sampling time S6. -/
def rabbitF1S6 : SamplingWeek := ⟨"S6", "second week after the treatment period"⟩

/-- where the rows of Table 5 stand, with its one irregular unit. -/
def rabbitF1Table5 : String := "Table 5 (the AST column prints its unit as UI/L)"

/-- the factor of the tests on dose. -/
def rabbitF1DoseFactor : String := "administered dose of fraction F1, compared with the control group"

/-- the factor of the tests on time. -/
def rabbitF1TimeFactor : String := "time under weekly administration of fraction F1, compared with the initial values"

/-- a test of this paper: repeated-measures analysis of variance. -/
def rabbitF1Anova (factor : String) (assay : SerumAssay) (p : PrintedNumber)
    (change : ReportedChange) (detail : Option String) (place : String) :
    AnovaEffectTest :=
  { experiment := rabbitF1Experiment
    factor := factor
    assay := assay
    method := "analysis of variance with repeated measures, general linear model, Statistica 7.1; Newman-Keuls post-hoc test when significant"
    level := ⟨0.05, 2⟩
    p := p
    change := change
    detail := detail
    origin := ValueOrigin.thisPaper place }

/-- Table 3, control group: liver enzyme activities. -/
def R3375f591f0749ff3 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp1 "Table 3"
      [ assayTwoDecimals serumAlt 65.42 5.28 none,
        assayTwoDecimals serumAst 67.55 4.98 (some "a"),
        assayTwoDecimals serumAlp 76.55 5.11 none,
        assayTwoDecimals serumGgt 20.60 2.59 none,
        assayTwoDecimals serumLdh 106.87 4.50 none ]
    intake := W2133747441_intake }

/-- Table 3, 25 µg/kg: liver enzyme activities. -/
def R09bc31cfe6fad881 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp2 "Table 3"
      [ assayTwoDecimals serumAlt 63.83 5.35 none,
        assayTwoDecimals serumAst 70.85 4.37 (some "b"),
        assayTwoDecimals serumAlp 76.14 4.71 none,
        assayTwoDecimals serumGgt 19.95 2.30 none,
        assayTwoDecimals serumLdh 106.35 4.19 none ]
    intake := W2133747441_intake }

/-- Table 3, 50 µg/kg: liver enzyme activities. -/
def R87193a6dfbebe7a5 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp3 "Table 3"
      [ assayTwoDecimals serumAlt 62.33 3.69 none,
        assayTwoDecimals serumAst 71.99 4.59 (some "b"),
        assayTwoDecimals serumAlp 74.22 5.61 none,
        assayTwoDecimals serumGgt 20.67 2.10 none,
        assayTwoDecimals serumLdh 108.67 3.53 none ]
    intake := W2133747441_intake }

/-- Table 3, 75 µg/kg: liver enzyme activities. -/
def R8a0e06e8299b4eb5 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp4 "Table 3"
      [ assayTwoDecimals serumAlt 58.67 4.90 none,
        assayTwoDecimals serumAst 71.29 4.24 (some "b"),
        assayTwoDecimals serumAlp 74.87 5.38 none,
        assayTwoDecimals serumGgt 20.52 1.99 none,
        assayTwoDecimals serumLdh 106.50 4.31 none ]
    intake := W2133747441_intake }

/-- Table 3, 100 µg/kg: liver enzyme activities. -/
def R45eb51640bfd41e4 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp5 "Table 3"
      [ assayTwoDecimals serumAlt 61.17 5.19 none,
        assayTwoDecimals serumAst 70.54 5.31 (some "b"),
        assayTwoDecimals serumAlp 76.87 5.27 none,
        assayTwoDecimals serumGgt 20.35 1.85 none,
        assayTwoDecimals serumLdh 107.03 3.93 none ]
    intake := W2133747441_intake }

/-- Table 4, control group: hepatic metabolite levels. -/
def R64e292b1838dbf14 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp1 "Table 4"
      [ assayTwoDecimals serumTotalCholesterol 0.56 0.05 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.04 none,
        assayTwoDecimals serumTriglycerides 0.76 0.05 none,
        assayTwoDecimals serumGlucose 1.35 0.06 none,
        assayTwoDecimals serumTotalProtein 58.31 3.42 none ]
    intake := W2133747441_intake }

/-- Table 4, 25 µg/kg: hepatic metabolite levels. The HDL cholesterol mean is
    printed without a decimal point, so both readings are kept. -/
def R7cb243de19b9f6b7 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp2 "Table 4"
      [ assayTwoDecimals serumTotalCholesterol 0.53 0.06 (some "a"),
        { assay := serumHdlCholesterol
          mean := PrintedValue.unclear "0024" [⟨24, 0⟩, ⟨0.24, 2⟩]
          sd := ⟨0.04, 2⟩
          letter := none },
        assayTwoDecimals serumTriglycerides 0.74 0.03 none,
        assayTwoDecimals serumGlucose 1.33 0.04 none,
        assayTwoDecimals serumTotalProtein 57.48 3.38 none ]
    intake := W2133747441_intake }

/-- Table 4, 50 µg/kg: hepatic metabolite levels.  Taken from an earlier study that the paper cites. -/
def R188679bf47308480 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp3 "Table 4"
      [ assayTwoDecimals serumTotalCholesterol 0.53 0.05 (some "a"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.03 none,
        assayTwoDecimals serumTriglycerides 0.74 0.04 none,
        assayTwoDecimals serumGlucose 1.33 0.04 none,
        assayTwoDecimals serumTotalProtein 57.52 3.53 none ]
    intake := W2133747441_intake }

/-- Table 4, 75 µg/kg: hepatic metabolite levels. -/
def R100e7d036baff2cc : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp4 "Table 4"
      [ assayTwoDecimals serumTotalCholesterol 0.52 0.04 (some "a"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.03 none,
        assayTwoDecimals serumTriglycerides 0.76 0.04 none,
        assayTwoDecimals serumGlucose 1.34 0.07 none,
        assayTwoDecimals serumTotalProtein 57.69 3.86 none ]
    intake := W2133747441_intake }

/-- Table 4, 100 µg/kg: hepatic metabolite levels. -/
def R5f0c553252a61840 : Record SerumPanelSummary :=
  { value := rabbitF1DoseRow rabbitF1Gp5 "Table 4"
      [ assayTwoDecimals serumTotalCholesterol 0.52 0.05 (some "a"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.03 none,
        assayTwoDecimals serumTriglycerides 0.74 0.05 none,
        assayTwoDecimals serumGlucose 1.35 0.06 none,
        assayTwoDecimals serumTotalProtein 58.83 2.59 none ]
    intake := W2133747441_intake }

/-- Table 5, S0: liver enzyme activities before treatment. -/
def R2e894cb0a0d53ec9 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S0 rabbitF1Table5
      [ assayTwoDecimals serumAlt 54.96 3.80 (some "a"),
        assayTwoDecimals serumAst 60.33 4.18 (some "b"),
        assayTwoDecimals serumAlp 75.23 7.54 none,
        assayTwoDecimals serumGgt 21.10 1.93 none,
        assayTwoDecimals serumLdh 106.99 6.29 none ]
    intake := W2133747441_intake }

/-- Table 5, S1: liver enzyme activities. -/
def Rbe02395bffeb73ec : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S1 rabbitF1Table5
      [ assayTwoDecimals serumAlt 72.30 5.40 (some "d"),
        assayTwoDecimals serumAst 63.17 5.78 (some "b"),
        assayTwoDecimals serumAlp 75.87 7.30 none,
        assayTwoDecimals serumGgt 20.93 2.63 none,
        assayTwoDecimals serumLdh 108.43 4.13 none ]
    intake := W2133747441_intake }

/-- Table 5, S2: liver enzyme activities. -/
def R00efe36470bb70d8 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S2 rabbitF1Table5
      [ assayTwoDecimals serumAlt 95.73 7.09 (some "f"),
        assayTwoDecimals serumAst 86.70 8.21 (some "d"),
        assayTwoDecimals serumAlp 74.90 5.96 none,
        assayTwoDecimals serumGgt 20.87 2.79 none,
        assayTwoDecimals serumLdh 107.60 4.40 none ]
    intake := W2133747441_intake }

/-- Table 5, S3: liver enzyme activities. -/
def Rafbe4ee041cfc6ab : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S3 rabbitF1Table5
      [ assayTwoDecimals serumAlt 98.47 6.57 (some "g"),
        assayTwoDecimals serumAst 88.27 4.42 (some "d"),
        assayTwoDecimals serumAlp 75.17 5.52 none,
        assayTwoDecimals serumGgt 20.20 2.31 none,
        assayTwoDecimals serumLdh 106.87 3.85 none ]
    intake := W2133747441_intake }

/-- Table 5, S4: liver enzyme activities. -/
def Rd9f226589867650b : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S4 rabbitF1Table5
      [ assayTwoDecimals serumAlt 88.47 5.08 (some "e"),
        assayTwoDecimals serumAst 81.67 5.94 (some "c"),
        assayTwoDecimals serumAlp 74.63 4.15 none,
        assayTwoDecimals serumGgt 20.07 1.91 none,
        assayTwoDecimals serumLdh 107.57 3.14 none ]
    intake := W2133747441_intake }

/-- Table 5, S5: liver enzyme activities after treatment. -/
def R36661326c1193f14 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S5 rabbitF1Table5
      [ assayTwoDecimals serumAlt 66.43 5.33 (some "c"),
        assayTwoDecimals serumAst 60.60 4.90 (some "b"),
        assayTwoDecimals serumAlp 76.63 4.11 none,
        assayTwoDecimals serumGgt 19.83 1.95 none,
        assayTwoDecimals serumLdh 107.00 4.15 none ]
    intake := W2133747441_intake }

/-- Table 5, S6: liver enzyme activities after treatment. The ALT mean is
    printed with one decimal. -/
def R660b2be2e3c18f63 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S6 rabbitF1Table5
      [ { assay := serumAlt
          mean := PrintedValue.clear ⟨58.1, 1⟩
          sd := ⟨5.50, 2⟩
          letter := some "b" },
        assayTwoDecimals serumAst 52.37 3.86 (some "a"),
        assayTwoDecimals serumAlp 77.67 3.47 none,
        assayTwoDecimals serumGgt 19.93 2.23 none,
        assayTwoDecimals serumLdh 105.13 3.51 none ]
    intake := W2133747441_intake }

/-- Table 6, S0: hepatic metabolite levels before treatment. -/
def R2c910a3fb797750d : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S0 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.49 0.08 (some "a"),
        assayTwoDecimals serumHdlCholesterol 0.22 0.03 none,
        assayTwoDecimals serumTriglycerides 0.75 0.06 none,
        assayTwoDecimals serumGlucose 1.23 0.04 (some "a"),
        assayTwoDecimals serumTotalProtein 57.47 3.50 none ]
    intake := W2133747441_intake }

/-- Table 6, S1: hepatic metabolite levels. -/
def R5963358bccc46be2 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S1 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.54 0.07 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.24 0.04 none,
        assayTwoDecimals serumTriglycerides 0.74 0.05 none,
        assayTwoDecimals serumGlucose 1.29 0.06 (some "b"),
        assayTwoDecimals serumTotalProtein 58.57 4.52 none ]
    intake := W2133747441_intake }

/-- Table 6, S2: hepatic metabolite levels. -/
def R2779b520e7a97eca : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S2 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.53 0.06 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.24 0.04 none,
        assayTwoDecimals serumTriglycerides 0.74 0.04 none,
        assayTwoDecimals serumGlucose 1.40 0.08 (some "b"),
        assayTwoDecimals serumTotalProtein 58.83 3.03 none ]
    intake := W2133747441_intake }

/-- Table 6, S3: hepatic metabolite levels. -/
def R57e16e9ff0f59d49 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S3 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.56 0.03 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.03 none,
        assayTwoDecimals serumTriglycerides 0.76 0.05 none,
        assayTwoDecimals serumGlucose 1.38 0.05 (some "b"),
        assayTwoDecimals serumTotalProtein 58.73 3.81 none ]
    intake := W2133747441_intake }

/-- Table 6, S4: hepatic metabolite levels. -/
def R2f99907416619cea : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S4 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.54 0.05 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.04 none,
        assayTwoDecimals serumTriglycerides 0.76 0.05 none,
        assayTwoDecimals serumGlucose 1.35 0.06 (some "b"),
        assayTwoDecimals serumTotalProtein 58.13 3.30 none ]
    intake := W2133747441_intake }

/-- Table 6, S5: hepatic metabolite levels after treatment. -/
def Rdbd8d0f2c06f022d : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S5 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.53 0.06 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.22 0.03 none,
        assayTwoDecimals serumTriglycerides 0.74 0.04 none,
        assayTwoDecimals serumGlucose 1.36 0.07 (some "b"),
        assayTwoDecimals serumTotalProtein 57.17 3.39 none ]
    intake := W2133747441_intake }

/-- Table 6, S6: hepatic metabolite levels after treatment. -/
def R3ff4de399bbf2675 : Record SerumPanelSummary :=
  { value := rabbitF1WeekRow rabbitF1S6 "Table 6"
      [ assayTwoDecimals serumTotalCholesterol 0.53 0.05 (some "b"),
        assayTwoDecimals serumHdlCholesterol 0.23 0.04 none,
        assayTwoDecimals serumTriglycerides 0.75 0.05 none,
        assayTwoDecimals serumGlucose 1.37 0.06 (some "b"),
        assayTwoDecimals serumTotalProtein 56.87 4.70 none ]
    intake := W2133747441_intake }

/-- effect of dose on AST: p = 0.006, increased. -/
def R07856b4ec60ec4b9 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumAst ⟨0.006, 3⟩ .increased
      (some "the effect did not depend on the concentration of the fraction")
      "Results text on Table 3"
    intake := W2133747441_intake }

/-- effect of dose on ALT: p = 0.15597. -/
def R1aa275c0e6e39ed2 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumAlt ⟨0.15597, 5⟩ .notSignificant none
      "Results text on Table 3"
    intake := W2133747441_intake }

/-- effect of dose on ALP: p = 0.52953. -/
def R67bd32c0eca9bfe8 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumAlp ⟨0.52953, 5⟩ .notSignificant none
      "Results text on Table 3"
    intake := W2133747441_intake }

/-- effect of dose on γGT: p = 0.80844. -/
def R15cc9f6024d9995d : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumGgt ⟨0.80844, 5⟩ .notSignificant none
      "Results text on Table 3"
    intake := W2133747441_intake }

/-- effect of dose on LDH: p = 0.0845. -/
def R9a706fb648236f91 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumLdh ⟨0.0845, 4⟩ .notSignificant none
      "Results text on Table 3"
    intake := W2133747441_intake }

/-- effect of dose on total cholesterol: p = 0.02207, decreased. -/
def Rd1e3f39593d208bb : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumTotalCholesterol ⟨0.02207, 5⟩ .decreased none
      "Results text on Table 4"
    intake := W2133747441_intake }

/-- effect of dose on HDL cholesterol: p = 0.15415. -/
def Rb36cc62ea1a9eaf6 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumHdlCholesterol ⟨0.15415, 5⟩ .notSignificant none
      "Results text on Table 4"
    intake := W2133747441_intake }

/-- effect of dose on triglycerides: p = 0.67285. -/
def Rebfc117200238693 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumTriglycerides ⟨0.67285, 5⟩ .notSignificant none
      "Results text on Table 4"
    intake := W2133747441_intake }

/-- effect of dose on glucose: p = 0.10389. -/
def R9f67133df2e3d42d : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumGlucose ⟨0.10389, 5⟩ .notSignificant none
      "Results text on Table 4"
    intake := W2133747441_intake }

/-- effect of dose on total protein: p = 0.65492. -/
def R9562650816ab5bb7 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1DoseFactor serumTotalProtein ⟨0.65492, 5⟩ .notSignificant none
      "Results text on Table 4"
    intake := W2133747441_intake }

/-- effect of time on ALT: p = 0.000, increased to a maximum in week three. -/
def Rdab1685dee0e013f : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumAlt ⟨0.000, 3⟩ .increased
      (some "gradual increase until the third week, when the maximum 98.47 ± 6.57 was reached; the text says there were no further changes after that")
      "Results text on Table 5"
    intake := W2133747441_intake }

/-- effect of time on AST: p = 0.000, increased to a maximum in week three. -/
def Ra6528423cdf841dc : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumAst ⟨0.000, 3⟩ .increased
      (some "gradual increase until the third week, when the maximum 88.27 ± 4.42 was reached; the text says there were no further changes after that")
      "Results text on Table 5"
    intake := W2133747441_intake }

/-- effect of time on ALP: p = 0.2257. -/
def Rb4250f4d3363538f : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumAlp ⟨0.2257, 4⟩ .notSignificant none
      "Results text on Table 5"
    intake := W2133747441_intake }

/-- effect of time on γGT: p = 0.0874. -/
def R56950927eafaa005 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumGgt ⟨0.0874, 4⟩ .notSignificant none
      "Results text on Table 5"
    intake := W2133747441_intake }

/-- effect of time on LDH: p = 0.14310. -/
def R2136a8dc6b49225e : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumLdh ⟨0.14310, 5⟩ .notSignificant none
      "Results text on Table 5"
    intake := W2133747441_intake }

/-- effect of time on total cholesterol: p = 0.0001, increased. -/
def Ra497fbb68e9c2855 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumTotalCholesterol ⟨0.0001, 4⟩ .increased none
      "Results text on Table 6"
    intake := W2133747441_intake }

/-- effect of time on glucose: p = 0.000, increased. -/
def R9e3f37a306f6d6e8 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumGlucose ⟨0.000, 3⟩ .increased none
      "Results text on Table 6"
    intake := W2133747441_intake }

/-- effect of time on HDL cholesterol: p = 0.2615. -/
def R3196c347c95dff26 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumHdlCholesterol ⟨0.2615, 4⟩ .notSignificant none
      "Results text on Table 6"
    intake := W2133747441_intake }

/-- effect of time on triglycerides: p = 0.06311. -/
def Rd335553a0a0d2edd : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumTriglycerides ⟨0.06311, 5⟩ .notSignificant none
      "Results text on Table 6"
    intake := W2133747441_intake }

/-- effect of time on total protein: p = 0.1038. -/
def Rfbe42a092a5fdb71 : Record AnovaEffectTest :=
  { value := rabbitF1Anova rabbitF1TimeFactor serumTotalProtein ⟨0.1038, 4⟩ .notSignificant none
      "Results text on Table 6"
    intake := W2133747441_intake }

/-- the reference for normal rabbit values cited as 16. -/
def medirabbitReference : String :=
  "Medirabbit.com, reference values of blood biochemistry, 2004 (reference 16)"

/-- the reference for normal rabbit values cited as 17. -/
def founzegueReference : String :=
  "Founzegue et al., serum biochemical parameters of rabbits of Ivory Coast, Sciences et Nature 2007, 4(1): 37-43 (reference 17)"

/-- the changes of all the parameters are reported to be within normal limits. -/
def R60ec986dc533fb00 : Record ReferenceLimitReport :=
  { value :=
      { experiment := rabbitF1Experiment
        assays := [serumAlt, serumAst, serumAlp, serumGgt, serumLdh,
          serumTotalCholesterol, serumHdlCholesterol, serumTriglycerides,
          serumGlucose, serumTotalProtein]
        compared := "the changes observed during the study"
        limits := none
        limitsFrom := []
        within := true
        origin := .thisPaper "abstract, Results" }
    intake := W2133747441_intake }

/-- the aminotransferase increases are reported to be within standard values. -/
def Rf40d59594e793d28 : Record ReferenceLimitReport :=
  { value :=
      { experiment := rabbitF1Experiment
        assays := [serumAlt, serumAst]
        compared := "the increases observed"
        limits := none
        limitsFrom := [medirabbitReference]
        within := true
        origin := .thisPaper "Discussion, hepatic tissue integrity" }
    intake := W2133747441_intake }

/-- the changes of total cholesterol and glucose are reported to be within
    standard values. -/
def Rb7ea1540f26f508d : Record ReferenceLimitReport :=
  { value :=
      { experiment := rabbitF1Experiment
        assays := [serumTotalCholesterol, serumGlucose]
        compared := "the slight changes in level"
        limits := none
        limitsFrom := []
        within := true
        origin := .thisPaper "Discussion, hepatic metabolism" }
    intake := W2133747441_intake }

/-- the initial enzyme levels of the control group are reported to conform to
    normal values. -/
def Rf93b37e4d71a6a18 : Record ReferenceLimitReport :=
  { value :=
      { experiment := rabbitF1Experiment
        assays := [serumAlt, serumAst, serumAlp, serumGgt, serumLdh]
        compared := "the initial levels found for the control group"
        limits := none
        limitsFrom := [medirabbitReference, founzegueReference]
        within := true
        origin := .thisPaper "Discussion, hepatic tissue integrity" }
    intake := W2133747441_intake }

/-- the metabolite levels before treatment are reported to agree with published
    values. -/
def Racdf86793c51607b : Record ReferenceLimitReport :=
  { value :=
      { experiment := rabbitF1Experiment
        assays := [serumTotalCholesterol, serumHdlCholesterol,
          serumTriglycerides, serumGlucose, serumTotalProtein]
        compared := "the values obtained before treatment with F1 began"
        limits := none
        limitsFrom := [medirabbitReference, founzegueReference]
        within := true
        origin := .thisPaper "Discussion, hepatic metabolism" }
    intake := W2133747441_intake }

/-- the abstract's report of which parameters increased. -/
def R19eb8b29ea1d8814 : Record WordedFinding :=
  { value :=
      { experiment := some rabbitF1Experiment
        subject := "AST and ALT activities, total cholesterol and glucose concentrations"
        finding := "slightly higher after administration of the fraction than their initial values"
        origin := .thisPaper "abstract, Results" }
    intake := W2133747441_intake }

/-- the abstract's report of which parameters did not change; it names total
    cholesterol here as well as among those that increased. -/
def Rdd2d3018ac993e86 : Record WordedFinding :=
  { value :=
      { experiment := some rabbitF1Experiment
        subject := "protein, glyceride, total cholesterol and HDL cholesterol levels, and ALP, γGT and LDH activities"
        finding := "no significant change (p > 0.05)"
        origin := .thisPaper "abstract, Results" }
    intake := W2133747441_intake }

/-- the course of the aminotransferases as the discussion reports it. -/
def R351a971ce4037b88 : Record WordedFinding :=
  { value :=
      { experiment := some rabbitF1Experiment
        subject := "aminotransferase levels"
        finding := "rose during the first 3 weeks of treatment, then went back to their initial values with further treatment"
        origin := .thisPaper "Discussion, hepatic tissue integrity" }
    intake := W2133747441_intake }

/-- the changes of the metabolites as the discussion reports them. -/
def R4d641c76eea9c448 : Record WordedFinding :=
  { value :=
      { experiment := some rabbitF1Experiment
        subject := "total cholesterol, glucose, HDL cholesterol, triglycerides and total protein"
        finding := "among these metabolites only total cholesterol and glucose rose slightly; the others did not change"
        origin := .thisPaper "Discussion, hepatic metabolism" }
    intake := W2133747441_intake }

/-- the changes of total cholesterol and glucose are reported to follow neither
    dose nor time. -/
def R0c6f7cc9bdf98950 : Record WordedFinding :=
  { value :=
      { experiment := some rabbitF1Experiment
        subject := "the slight changes in total cholesterol and glucose levels"
        finding := "dependent on neither dose nor time"
        origin := .thisPaper "Discussion, hepatic metabolism" }
    intake := W2133747441_intake }

/-- cited: what a rise of liver enzymes in plasma reflects. -/
def Rea17320863c788e2 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "a rise of ALT, AST, ALP, γGT and LDH activities in plasma"
        finding := "mainly due to these enzymes leaking from the liver cytosol into the blood, which reflects liver damage and disturbed liver function"
        origin := .citedWork "Schmidt E, Schmidt FW. Manuel d'enzymologie clinique, 1973, p 76 (reference 15)" }
    intake := W2133747441_intake }

/-- cited: what liver damage does to metabolite levels. -/
def R4f305d0191f4ef71 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "the liver and the levels of glucose, lipids and proteins"
        finding := "the liver takes part in their metabolism and regulation, and any damage to it would raise their levels"
        origin := .citedWork "Xavier L. Nutrition clinique et métabolisme, 1999; 13(4): 225-231 (reference 19)" }
    intake := W2133747441_intake }

end Organum
