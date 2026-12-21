import Organum.Core
import Organum.W2025910005
import Organum.W7164815919

namespace Organum

/-- how this file came in. -/
def W2971995058_intake : Intake :=
  { source := "sha256:5056c4dc26e0157e6970a383264cd92867a8da7857ff029f93b085c0ce22fabc", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+ea05bac7cbb5", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 2 and 6):

Claim 2: The level of plant cultivation activities increased with statistical significance after the program
No theorem. The paper prints no test of the total level of plant cultivation activities. It tests
only three sub-categories. Two of them rose significantly, and the third ("Experience of growing
plants", p = .082) did not. Read as "every sub-category", the sentence is refuted. Read as "some
sub-category", it is weaker than the sentence. So it cannot be stated over the records without
changing its meaning.

Claim 6: In addition, the activities can also contribute to mental connection and healthcare of residents.
No theorem. The paper measures neither mental connection between residents nor their healthcare,
and it gives no test for either.
-/

/-- The significance mark that a results table prints next to a P value, in a table that also
    prints "NS" for non-significant results. It differs from the library's
    `TableSignificanceMark`, which has no "NS" mark and uses `unmarked` for a blank cell.
    Each mark means what the table's own note says. -/
inductive TableMarkWithNS where
  /-- printed "NS" (non-significant). -/
  | ns
  /-- one asterisk printed. -/
  | oneStar
  /-- two asterisks printed. -/
  | twoStars
  /-- three asterisks printed. -/
  | threeStars
  deriving DecidableEq, Repr

/-- The letter a paper prints for a test statistic. -/
inductive PrintedTestStatisticKind where
  /-- printed as "t". -/
  | t
  /-- printed as "z". -/
  | z
  deriving DecidableEq, Repr

/-- An outcome measured in the participants of a plant cultivation (gardening) program before
    and after the program. The outcomes are:
    - the four factors of the Korean Perceived Restorativeness Scale;
    - the total score of the Korean Perceived Stress Scale;
    - the three sub-categories of a plant cultivation activity scale, named after the paper's
      results table (its methods call the third one "plant-related event");
    - salivary cortisol.
    No library word covers these instruments. -/
inductive GardeningProgramOutcome where
  /-- Perceived Restorativeness Scale, repose factor. -/
  | restorativenessRepose
  /-- Perceived Restorativeness Scale, fascination factor. -/
  | restorativenessFascination
  /-- Perceived Restorativeness Scale, coherence factor. -/
  | restorativenessCoherence
  /-- Perceived Restorativeness Scale, legibility factor. -/
  | restorativenessLegibility
  /-- Perceived Stress Scale, sum of all item scores. -/
  | perceivedStressTotal
  /-- plant cultivation activity scale, experience of growing plants. -/
  | plantCultivationExperience
  /-- plant cultivation activity scale, preference in plants and gardening. -/
  | plantPreference
  /-- plant cultivation activity scale, motivation for gardening. -/
  | gardeningMotivation
  /-- total salivary cortisol. -/
  | salivaryCortisol
  deriving DecidableEq, Repr

/-- One row of a results table for a single group of people measured twice, before and after a
    program. It holds the printed mean ± spread at each time, the printed z of a paired rank
    test, the printed P value, and the mark.
    It differs from the library's `GroupMeanWithSpread`, which holds one summary per group with
    no test. It also differs from `TwoGroupRankTestResult`, which compares two independent groups
    and carries no means. Here the same people are compared with themselves. -/
structure PairedPrePostScaleResult where
  /-- the people measured. -/
  population : String
  /-- number of participants, as printed. -/
  participants : Nat
  /-- the outcome. -/
  measure : GardeningProgramOutcome
  /-- the row label exactly as printed. -/
  printedLabel : String
  /-- the instrument. -/
  instrument : String
  /-- the response scale and how the score is formed. -/
  scale : String
  /-- the printed mean before the program. -/
  beforeMean : Rat
  /-- the printed spread before the program. -/
  beforeSpread : Rat
  /-- the printed mean after the program. -/
  afterMean : Rat
  /-- the printed spread after the program. -/
  afterSpread : Rat
  /-- what the spread is, as the column head says. -/
  spreadKind : String
  /-- the printed z statistic. -/
  zStatistic : Rat
  /-- the printed P value. -/
  p : PValueAsReported
  /-- the printed mark. -/
  mark : TableMarkWithNS
  /-- the test. -/
  test : String
  /-- where in the paper the row sits. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A before/after change in one measure of a single group, as a paper states it in a sentence.
    It holds the direction and significance the sentence states, the printed test statistic and
    P value, and the means and mean difference when the sentence prints them (`none` when not
    printed). It differs from `PairedPrePostScaleResult`, which is a table row with spreads and a
    mark. -/
structure StatedPrePostChange where
  /-- the outcome. -/
  measure : GardeningProgramOutcome
  /-- the people measured. -/
  population : String
  /-- number of people from whom samples were collected; how many entered the analysis is not stated. -/
  participants : Nat
  /-- the stated direction of change from before to after the program. -/
  direction : ReportedTrendDirection
  /-- whether the sentence states the change is statistically significant. -/
  statedSignificant : Bool
  /-- the printed mean before the program, when printed. -/
  beforeMean : Option Rat
  /-- the printed mean after the program, when printed. -/
  afterMean : Option Rat
  /-- the printed mean difference, when printed. -/
  meanDifference : Option Rat
  /-- the unit of the measure, as the methods give it. -/
  unit : Option String
  /-- the letter printed for the test statistic. -/
  statisticKind : PrintedTestStatisticKind
  /-- the printed test statistic. -/
  statistic : Rat
  /-- the printed P value. -/
  p : PValueAsReported
  /-- the test the methods name for this measure. -/
  testNamedInMethods : String
  /-- where in the paper the sentence sits. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- the participants of the study. -/
private def gardenPopulation : String :=
  "villagers recruited at village halls and community service centers in Suwon, Gyeonggi, taking part in the village gardening program hosted by Gyeonggi-do (one session a week for ten weeks); a single group, no control group described; measured at the first session and after the last session"

/-- the paired test of the tables. -/
private def wilcoxonText : String :=
  "Wilcoxon paired signed-rank test, IBM SPSS"

/-- the source of the measured figures. -/
private def gardenSource : String :=
  "this paper, measured by the authors"

/-- the PRS instrument. -/
private def prsInstrument : String :=
  "Korean version of the Perceived Restorativeness Scale (PRS) as modified by Lee and Hyun"

/-- the PRS scale. -/
private def prsScale : String :=
  "seven-point Likert items from strongly disagree to strongly agree; factor score as printed in the table"

/-- the plant cultivation scale. -/
private def plantScale : String :=
  "seven-point Likert items from strongly disagree to strongly agree; four items per sub-category; higher scores mean higher level of plant cultivation experience or perception"

/-- The significance criterion of the paper's paired tests. -/
def R99e936c5d113c150 : Record StatedSignificanceLevel :=
  { value :=
      { test := "Wilcoxon paired signed-rank test, as marked in the notes of the results tables",
        alpha := (0.05 : Rat), source := "this paper, notes of the results tables" },
    intake := W2971995058_intake }

/-- Total salivary cortisol, reading of the abstract: stated significant decrease with t and P. -/
def R3045661bb505a862 : Record StatedPrePostChange :=
  { value :=
      { measure := .salivaryCortisol, population := gardenPopulation, participants := 20,
        direction := .decreasing, statedSignificant := true,
        beforeMean := none, afterMean := none, meanDifference := none,
        unit := some "μg/dl",
        statisticKind := .t, statistic := (14.521 : Rat), p := .below (0.001 : Rat),
        testNamedInMethods := "Wilcoxon paired signed ranks test",
        placement := "abstract (repeated in the conclusion)",
        source := "this paper, saliva collected and analysed by the authors" },
    intake := W2971995058_intake }

/-- Total salivary cortisol, reading of the results section: means as printed, mean difference, z and P. -/
def Rc32fc2c7f69200a1 : Record StatedPrePostChange :=
  { value :=
      { measure := .salivaryCortisol, population := gardenPopulation, participants := 20,
        direction := .decreasing, statedSignificant := true,
        beforeMean := some (0.104 : Rat), afterMean := some (0.81 : Rat),
        meanDifference := some (0.23 : Rat),
        unit := some "μg/dl",
        statisticKind := .z, statistic := (2.048 : Rat), p := .below (0.05 : Rat),
        testNamedInMethods := "Wilcoxon paired signed ranks test",
        placement := "results section on the change in cortisol levels; as printed the after value exceeds the before value although the sentence says decreased",
        source := "this paper, saliva collected and analysed by the authors" },
    intake := W2971995058_intake }

/-- PRS repose, before and after the program. -/
def Ra4e07d14a6406db9 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .restorativenessRepose, printedLabel := "Repose",
        instrument := prsInstrument, scale := prsScale,
        beforeMean := (4.182 : Rat), beforeSpread := (1.13 : Rat),
        afterMean := (5.485 : Rat), afterSpread := (1.40 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-3.287 : Rat), p := .equals (0.001 : Rat), mark := .threeStars,
        test := wilcoxonText,
        placement := "table of changes in the Perceived Restorativeness Scale",
        source := gardenSource },
    intake := W2971995058_intake }

/-- PRS fascination, before and after the program. -/
def Rdf26bb3a46f802a7 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .restorativenessFascination, printedLabel := "Fascination",
        instrument := prsInstrument, scale := prsScale,
        beforeMean := (4.238 : Rat), beforeSpread := (1.40 : Rat),
        afterMean := (5.413 : Rat), afterSpread := (1.03 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-2.800 : Rat), p := .equals (0.005 : Rat), mark := .twoStars,
        test := wilcoxonText,
        placement := "table of changes in the Perceived Restorativeness Scale",
        source := gardenSource },
    intake := W2971995058_intake }

/-- PRS coherence, before and after the program. -/
def R6a2e1b3a1227bad9 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .restorativenessCoherence, printedLabel := "Coherence",
        instrument := prsInstrument, scale := prsScale,
        beforeMean := (5.171 : Rat), beforeSpread := (1.30 : Rat),
        afterMean := (5.450 : Rat), afterSpread := (1.42 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-0.835 : Rat), p := .equals (0.404 : Rat), mark := .ns,
        test := wilcoxonText,
        placement := "table of changes in the Perceived Restorativeness Scale",
        source := gardenSource },
    intake := W2971995058_intake }

/-- PRS legibility, before and after the program. -/
def R1cee3dcc15098df5 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .restorativenessLegibility, printedLabel := "Legibility",
        instrument := prsInstrument, scale := prsScale,
        beforeMean := (4.800 : Rat), beforeSpread := (1.51 : Rat),
        afterMean := (5.867 : Rat), afterSpread := (1.11 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-2.371 : Rat), p := .equals (0.018 : Rat), mark := .oneStar,
        test := wilcoxonText,
        placement := "table of changes in the Perceived Restorativeness Scale",
        source := gardenSource },
    intake := W2971995058_intake }

/-- Perceived stress (sum of all item scores), before and after the program. -/
def Raf686fc0ee791976 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .perceivedStressTotal, printedLabel := "Stress level",
        instrument := "Korean version of the Perceived Stress Scale (PSS-K) adapted by Baek",
        scale := "ten items each rated from zero (strongly disagree) to four (strongly agree); score is the sum of all item scores; higher totals mean higher perceived stress",
        beforeMean := (17.65 : Rat), beforeSpread := (5.80 : Rat),
        afterMean := (15.30 : Rat), afterSpread := (5.23 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-2.401 : Rat), p := .equals (0.016 : Rat), mark := .oneStar,
        test := wilcoxonText,
        placement := "table of changes in the level of stress",
        source := gardenSource },
    intake := W2971995058_intake }

/-- Experience of growing plants, before and after the program. -/
def R53df17ba262e9b7f : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .plantCultivationExperience, printedLabel := "Experience of growing plants",
        instrument := "plant cultivation activity scale (Jang et al.; Jeong et al.; RDA)",
        scale := plantScale,
        beforeMean := (5.10 : Rat), beforeSpread := (1.47 : Rat),
        afterMean := (5.46 : Rat), afterSpread := (0.96 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-1.737 : Rat), p := .equals (0.082 : Rat), mark := .ns,
        test := wilcoxonText,
        placement := "table of changes in the level of plant growing activities",
        source := gardenSource },
    intake := W2971995058_intake }

/-- Preference in plants and gardening, before and after the program. -/
def R95b1bc6a2fae3315 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .plantPreference, printedLabel := "Preference in plants and gardening",
        instrument := "plant cultivation activity scale (Jang et al.; Jeong et al.; RDA)",
        scale := plantScale,
        beforeMean := (4.93 : Rat), beforeSpread := (1.32 : Rat),
        afterMean := (5.54 : Rat), afterSpread := (0.99 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-2.566 : Rat), p := .equals (0.010 : Rat), mark := .twoStars,
        test := wilcoxonText,
        placement := "table of changes in the level of plant growing activities",
        source := gardenSource },
    intake := W2971995058_intake }

/-- Motivation for gardening, before and after the program. -/
def R4f1b9101fc0233a5 : Record PairedPrePostScaleResult :=
  { value :=
      { population := gardenPopulation, participants := 20,
        measure := .gardeningMotivation, printedLabel := "Motivation for gardening",
        instrument := "plant cultivation activity scale (Jang et al.; Jeong et al.; RDA)",
        scale := plantScale,
        beforeMean := (5.00 : Rat), beforeSpread := (1.15 : Rat),
        afterMean := (5.59 : Rat), afterSpread := (0.95 : Rat),
        spreadKind := "standard deviation (column head M ± SD)",
        zStatistic := (-2.349 : Rat), p := .equals (0.019 : Rat), mark := .oneStar,
        test := wilcoxonText,
        placement := "table of changes in the level of plant growing activities",
        source := gardenSource },
    intake := W2971995058_intake }

/-- Claim 1: As the result of comparatively analyzing the saliva collected before and after the program, the total cortisol level, which is a stress hormone, decreased with statistical significance after the program (t=14.521, p <.001).

    The theorem rests on the abstract's report, which the conclusion repeats. It is the only
    place that prints t = 14.521. That report states a significant decrease with p < .001, and
    p < .001 meets the paper's criterion of p < .05.

    The results section gives a second reading of the same comparison, recorded separately:
    - before 0.104 μg/dl and after 0.81 μg/dl, which as printed is a rise;
    - a mean difference of 0.23 μg/dl;
    - z = 2.048, p < .05.

    The methods name the Wilcoxon test, not a t test, for cortisol. -/
theorem W2971995058_claim_1 :
    R3045661bb505a862.value.measure = .salivaryCortisol ∧
    R3045661bb505a862.value.direction = .decreasing ∧
    R3045661bb505a862.value.statedSignificant = true ∧
    R3045661bb505a862.value.statisticKind = .t ∧
    R3045661bb505a862.value.statistic = (14.521 : Rat) ∧
    R3045661bb505a862.value.p = .below (0.001 : Rat) ∧
    ReportedPValueBelowLevel R3045661bb505a862.value.p R99e936c5d113c150.value.alpha = true := by
  decide +kernel

/-- Claim 3: the PRS increased with statistical significance in the three elements of repose, fascination and legibility excluding coherence.

    Repose, fascination and legibility each have a higher mean after the program than before,
    with a printed P below the paper's level of .05. Coherence has a printed P (.404) that is not
    below .05. -/
theorem W2971995058_claim_3 :
    Ra4e07d14a6406db9.value.measure = .restorativenessRepose ∧
    Ra4e07d14a6406db9.value.beforeMean < Ra4e07d14a6406db9.value.afterMean ∧
    ReportedPValueBelowLevel Ra4e07d14a6406db9.value.p R99e936c5d113c150.value.alpha = true ∧
    Rdf26bb3a46f802a7.value.measure = .restorativenessFascination ∧
    Rdf26bb3a46f802a7.value.beforeMean < Rdf26bb3a46f802a7.value.afterMean ∧
    ReportedPValueBelowLevel Rdf26bb3a46f802a7.value.p R99e936c5d113c150.value.alpha = true ∧
    R1cee3dcc15098df5.value.measure = .restorativenessLegibility ∧
    R1cee3dcc15098df5.value.beforeMean < R1cee3dcc15098df5.value.afterMean ∧
    ReportedPValueBelowLevel R1cee3dcc15098df5.value.p R99e936c5d113c150.value.alpha = true ∧
    R6a2e1b3a1227bad9.value.measure = .restorativenessCoherence ∧
    ReportedPValueBelowLevel R6a2e1b3a1227bad9.value.p R99e936c5d113c150.value.alpha = false := by
  decide +kernel

/-- Claim 4: In addition, as the result of examining the change in the stress level of participants with the sum of all item scores, it was found that the stress level decreased with statistical significance ( p <.05) from 17.65 points to 15.30 points after the program.

    The PSS-K total (the sum of all item scores) has a mean of 17.65 before and 15.30 after the
    program. Its printed P (.016) is below the paper's level of .05. -/
theorem W2971995058_claim_4 :
    Raf686fc0ee791976.value.measure = .perceivedStressTotal ∧
    Raf686fc0ee791976.value.beforeMean = (17.65 : Rat) ∧
    Raf686fc0ee791976.value.afterMean = (15.30 : Rat) ∧
    Raf686fc0ee791976.value.afterMean < Raf686fc0ee791976.value.beforeMean ∧
    R99e936c5d113c150.value.alpha = (0.05 : Rat) ∧
    ReportedPValueBelowLevel Raf686fc0ee791976.value.p R99e936c5d113c150.value.alpha = true := by
  decide +kernel

/-- Claim 5: Hence, plant cultivation activities in the village community have positive effects such as attention restoration or stress relief.

    Proved part: over the program, the participants' PRS repose score rose significantly
    (p below .05). The paper ties this rise to attention restoration theory. Their PSS-K total
    stress score fell significantly (p below .05).
    not stated: have positive effects: the study measures one group before and after the program with no control group, and the paper gives no test that separates the program's effect from other change over the ten weeks. -/
theorem W2971995058_claim_5 :
    Ra4e07d14a6406db9.value.measure = .restorativenessRepose ∧
    Ra4e07d14a6406db9.value.beforeMean < Ra4e07d14a6406db9.value.afterMean ∧
    ReportedPValueBelowLevel Ra4e07d14a6406db9.value.p R99e936c5d113c150.value.alpha = true ∧
    Raf686fc0ee791976.value.measure = .perceivedStressTotal ∧
    Raf686fc0ee791976.value.afterMean < Raf686fc0ee791976.value.beforeMean ∧
    ReportedPValueBelowLevel Raf686fc0ee791976.value.p R99e936c5d113c150.value.alpha = true := by
  decide +kernel

end Organum
