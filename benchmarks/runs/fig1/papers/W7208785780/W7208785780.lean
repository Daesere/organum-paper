import Organum.Core
import Organum.W2025910005

namespace Organum

/-- how this file came in. -/
def W7208785780_intake : Intake :=
  { source := "sha256:26fbf73f4fe2a9b15f910c8feb1307b0d41d90f19a312bf195701010240bf718", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+08d351e09490", submitter := "organum-reader" }

/-!
Claim of this paper with no theorem (claim 13):

Claim 13: Although black tea and Turkish coffee were the most commonly consumed caffeinated beverages, it has been suggested that the higher amount consumed in a single serving of modern instant coffees might also affect caffeine use disorder scores.
No theorem. The main clause is a suggestion ("might also affect"). The paper reports no serving
sizes and no measure of the amount consumed per serving of any beverage, so the suggested effect
cannot be stated over its records.
-/

/-- The gender of an adult study participant as a study records it. The library's
    `LearnerGender` makes the same distinction but is defined for students only. -/
inductive AdultParticipantGender where
  /-- recorded as a woman. -/
  | woman
  /-- recorded as a man. -/
  | man
  deriving DecidableEq, Repr

/-- A P value as a paper states it. It differs from the library's `PValueAsReported`, which
    covers only an exact value and an upper bound. This word also covers a lower bound
    (printed as "p > b") and the case where the paper prints no P value at all. -/
inductive PValueAsStated where
  /-- the paper prints the P value itself. -/
  | equals (p : Rat)
  /-- the paper prints only that P is below this bound. -/
  | below (bound : Rat)
  /-- the paper prints only that P is above this bound. -/
  | above (bound : Rat)
  /-- the paper prints no P value for this result. -/
  | notPrinted
  deriving DecidableEq, Repr

/-- A caffeine-containing food or beverage that a dietary study asks about. -/
inductive CaffeinatedItem where
  /-- black tea. -/
  | blackTea
  /-- Turkish coffee. -/
  | turkishCoffee
  /-- filter coffee. -/
  | filterCoffee
  /-- espresso. -/
  | espresso
  /-- instant coffee. -/
  | instantCoffee
  deriving DecidableEq, Repr

/-- A quantity that a caffeine study reports, under the name the paper prints for it.
    The paper names only one instrument for withdrawal, the Caffeine Withdrawal Scale. It does
    not say how its "caffeine use disorder score" relates to that scale, so the two names are
    kept apart. -/
inductive CaffeineOutcomeLabel where
  /-- printed as "caffeine withdrawal scale score" or "caffeine withdrawal score". -/
  | withdrawalScaleScore
  /-- printed as "caffeine use disorder score" or "disorder score". -/
  | useDisorderScore
  /-- printed as "average daily caffeine consumption". -/
  | dailyCaffeineConsumption
  /-- printed as "consumption levels", without saying consumption of what. -/
  | consumptionLevels
  deriving DecidableEq, Repr

/-- A group of Ramadan fasters by how long they fasted, under the paper's group labels. The
    paper does not define the duration variable or list all of its groups. Only the groups
    whose means it prints are named here. -/
inductive RamadanFastingDurationGroup where
  /-- printed as "those who fasted for less than seven days". -/
  | lessThanSevenDays
  /-- printed as "those who fasted for thirty days". -/
  | thirtyDays
  deriving DecidableEq, Repr

/-- A group of participants of a caffeine study whose mean a paper prints. -/
inductive CaffeineStudyGroup where
  /-- participants of one gender. -/
  | gender (g : AdultParticipantGender)
  /-- participants in one fasting-duration group. -/
  | fastingDuration (d : RamadanFastingDurationGroup)
  deriving DecidableEq, Repr

/-- What a reported difference or association relates the outcome to. -/
inductive CaffeineStudyFactor where
  /-- gender (women and men). -/
  | gender
  /-- BMI groups; the cut-offs are not stated. -/
  | bmiGroup
  /-- duration of fasting. -/
  | fastingDuration
  /-- frequency of consumption of an item. -/
  | consumptionFrequency (item : CaffeinatedItem)
  /-- amount of an item consumed daily. -/
  | dailyAmountConsumed (item : CaffeinatedItem)
  /-- amount of an item consumed, with no time base printed. -/
  | amountConsumed (item : CaffeinatedItem)
  deriving DecidableEq, Repr

/-- A paper's statement that a group's mean is the lowest or the highest among the groups of
    one grouping, when the other groups' means are not printed. -/
inductive StatedExtremeAmongGroups where
  /-- stated as the lowest. -/
  | lowest
  /-- stated as the highest. -/
  | highest
  deriving DecidableEq, Repr

/-- What a paper says in words about a difference or association it tests. -/
inductive StatedAssociationVerdict where
  /-- stated as (statistically) significant. -/
  | significant
  /-- stated as having no (statistically) significant difference or relationship. -/
  | notSignificant
  /-- stated as "no correlation was found", without the word significant. -/
  | noCorrelationFound
  /-- no verdict in words; only a P value and/or a direction. -/
  | noVerdict
  deriving DecidableEq, Repr

/-- A group mean of a caffeine measure with the "±" figure as printed. The paper does not say
    whether that figure is a standard deviation. -/
structure CaffeineGroupSummary where
  /-- the quantity summarised. -/
  measure : CaffeineOutcomeLabel
  /-- the group. -/
  group : CaffeineStudyGroup
  /-- number of participants in the group, when printed. -/
  sampleSize : Option Nat
  /-- the people studied. -/
  population : String
  /-- how the quantity was measured. -/
  instrument : String
  /-- the unit as printed, when printed. -/
  unit : Option String
  /-- the printed mean. -/
  mean : Rat
  /-- the printed "±" figure. -/
  spread : Rat
  /-- what the "±" figure is; `none` when not stated. -/
  spreadKind : Option String
  /-- whether the paper states this mean is the lowest or highest of its grouping. -/
  statedExtreme : Option StatedExtremeAmongGroups
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A difference between groups or an association with a factor that a caffeine study reports,
    with what the paper prints for it. -/
structure CaffeineReportedAssociation where
  /-- the outcome. -/
  outcome : CaffeineOutcomeLabel
  /-- the factor. -/
  factor : CaffeineStudyFactor
  /-- the people studied. -/
  population : String
  /-- the test, when the paper ties one to this result. -/
  test : Option String
  /-- what the paper says about its tests in general. -/
  testNote : String
  /-- the printed coefficient, when printed. -/
  coefficient : Option Rat
  /-- the kind of coefficient, when stated. -/
  coefficientKind : Option String
  /-- the P value as stated. -/
  p : PValueAsStated
  /-- what the paper says in words. -/
  verdict : StatedAssociationVerdict
  /-- the direction the paper states, when it states one. -/
  direction : Option ReportedTrendDirection
  /-- anything else the paper says about this result. -/
  note : String
  /-- where the result comes from. -/
  source : String
  deriving Repr

/-- A paper's statement that one item is the most consumed, with its scope as printed. -/
structure StatedMostConsumedItem where
  /-- the item. -/
  item : CaffeinatedItem
  /-- among what the item is the most consumed, as the paper words it. -/
  scope : String
  /-- the measure of consumption behind the ranking; `none` when not stated. -/
  basis : Option String
  /-- the people studied. -/
  population : String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- The share of participants who consume an item, kept as the paper writes it in words. -/
structure ParticipantShareInWords where
  /-- the item. -/
  item : CaffeinatedItem
  /-- the share as the paper writes it. -/
  shareInWords : String
  /-- the unit as the paper writes it. -/
  unitInWords : String
  /-- what counts as consuming the item. -/
  criterion : String
  /-- the people studied. -/
  population : String
  /-- how consumption was assessed. -/
  method : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- `true` when a coefficient is printed and is above zero. -/
def OptionalCoefficientPositive (c : Option Rat) : Bool :=
  match c with
  | some r => decide (0 < r)
  | none => false

/-- the people studied. -/
private def ramadanCaffeinePopulation : String :=
  "adults living in Istanbul who regularly observe the Ramadan fast, recruited by snowball sampling; when during or around Ramadan the data were collected is not stated"

/-- the withdrawal instrument. -/
private def withdrawalInstrument : String :=
  "Caffeine Withdrawal Scale"

/-- the instrument behind the caffeine use disorder score. -/
private def useDisorderInstrument : String :=
  "not stated: the paper names only the Caffeine Withdrawal Scale and does not say how the caffeine use disorder score relates to it"

/-- the consumption instrument. -/
private def consumptionInstrument : String :=
  "food frequency questionnaire on caffeine-containing foods; how daily caffeine intake was computed is not stated"

/-- what the paper says about its tests. -/
private def caffeineTestNote : String :=
  "the paper lists the Mann-Whitney U test, Kruskal-Wallis analysis, and Spearman's correlation coefficient for relationships between continuous variables, without saying which gives this result"

/-- the source. -/
private def caffeineSource : String :=
  "this paper (conference abstract), measured by the authors"

/-- Caffeine withdrawal scale score, women. -/
def R3e6e0907d16f37b9 : Record CaffeineGroupSummary :=
  { value :=
      { measure := .withdrawalScaleScore, group := .gender .woman, sampleSize := some 151,
        population := ramadanCaffeinePopulation, instrument := withdrawalInstrument,
        unit := none, mean := 14.87, spread := 4.05, spreadKind := none,
        statedExtreme := none, source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine withdrawal scale score, men. -/
def Rb2109f0751629c91 : Record CaffeineGroupSummary :=
  { value :=
      { measure := .withdrawalScaleScore, group := .gender .man, sampleSize := some 149,
        population := ramadanCaffeinePopulation, instrument := withdrawalInstrument,
        unit := none, mean := 13.84, spread := 4.22, spreadKind := none,
        statedExtreme := none, source := caffeineSource },
    intake := W7208785780_intake }

/-- Gender difference in the caffeine withdrawal scale score. -/
def Rc554ad9033db45e3 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .withdrawalScaleScore, factor := .gender,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .equals 0.003,
        verdict := .significant, direction := none,
        note := "stated as higher in women than in men",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Average daily caffeine consumption, men. -/
def R0d5afecbe2a4545b : Record CaffeineGroupSummary :=
  { value :=
      { measure := .dailyCaffeineConsumption, group := .gender .man, sampleSize := some 149,
        population := ramadanCaffeinePopulation, instrument := consumptionInstrument,
        unit := some "mg", mean := 50.89, spread := 49.55, spreadKind := none,
        statedExtreme := none, source := caffeineSource },
    intake := W7208785780_intake }

/-- Average daily caffeine consumption, women. -/
def R45686ca421a317bb : Record CaffeineGroupSummary :=
  { value :=
      { measure := .dailyCaffeineConsumption, group := .gender .woman, sampleSize := some 151,
        population := ramadanCaffeinePopulation, instrument := consumptionInstrument,
        unit := some "mg", mean := 38.12, spread := 43.88, spreadKind := none,
        statedExtreme := none, source := caffeineSource },
    intake := W7208785780_intake }

/-- Gender difference in average daily caffeine consumption. -/
def R01fed932b5c2af70 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .dailyCaffeineConsumption, factor := .gender,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .equals 0.01,
        verdict := .significant, direction := none,
        note := "stated as higher in men than in women",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Consumption levels between BMI groups. -/
def R2d849b380e432790 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .consumptionLevels, factor := .bmiGroup,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .above 0.05,
        verdict := .notSignificant, direction := none,
        note := "the sentence follows the report of average daily caffeine consumption; it does not say of what the consumption levels are, nor how BMI groups were formed",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine withdrawal score against duration of fasting. -/
def Rc94242c0a6fcd73d : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .withdrawalScaleScore, factor := .fastingDuration,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .below 0.001,
        verdict := .noVerdict, direction := some .decreasing,
        note := "no test statistic printed; how duration of fasting was measured is not stated",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine use disorder score, group that fasted for thirty days. -/
def Reeebca673dd926f6 : Record CaffeineGroupSummary :=
  { value :=
      { measure := .useDisorderScore, group := .fastingDuration .thirtyDays, sampleSize := none,
        population := ramadanCaffeinePopulation, instrument := useDisorderInstrument,
        unit := none, mean := 12.85, spread := 2.85, spreadKind := none,
        statedExtreme := some .lowest, source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine use disorder score, group that fasted for less than seven days. -/
def Rf917eb203e4b98ce : Record CaffeineGroupSummary :=
  { value :=
      { measure := .useDisorderScore, group := .fastingDuration .lessThanSevenDays,
        sampleSize := none,
        population := ramadanCaffeinePopulation, instrument := useDisorderInstrument,
        unit := none, mean := 15.73, spread := 6.04, spreadKind := none,
        statedExtreme := some .highest, source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine use disorder score against frequency of black tea consumption. -/
def Re019a9977426eac4 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .useDisorderScore, factor := .consumptionFrequency .blackTea,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .above 0.05,
        verdict := .noCorrelationFound, direction := none,
        note := "no coefficient printed",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Black tea stated as the most consumed beverage. -/
def Rf014a6e93670ea3c : Record StatedMostConsumedItem :=
  { value :=
      { item := .blackTea,
        scope := "beverage, as printed; whether among caffeinated beverages only is not stated",
        basis := none, population := ramadanCaffeinePopulation, source := caffeineSource },
    intake := W7208785780_intake }

/-- Share of participants who consume Turkish coffee. -/
def R89d457ba9d5736f8 : Record ParticipantShareInWords :=
  { value :=
      { item := .turkishCoffee, shareInWords := "Eighty-six",
        unitInWords := "per cent of participants",
        criterion := "not stated: the paper does not say what frequency or amount counts as consuming",
        population := ramadanCaffeinePopulation,
        method := "food frequency questionnaire on caffeine-containing foods",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Disorder score against daily amount of Turkish coffee. -/
def R88b78e69fd6b796e : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .useDisorderScore, factor := .dailyAmountConsumed .turkishCoffee,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := none, coefficientKind := none, p := .notPrinted,
        verdict := .notSignificant, direction := none,
        note := "no coefficient and no P value printed",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine use disorder score against daily amount of filter coffee. -/
def R649eddcf27990c66 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .useDisorderScore, factor := .dailyAmountConsumed .filterCoffee,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := some 0.21, coefficientKind := none, p := .equals 0.001,
        verdict := .noVerdict, direction := some .increasing,
        note := "a single P value is printed for the filter coffee and espresso coefficients together; the kind of r is not tied to this result",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Caffeine use disorder score against daily amount of espresso. -/
def R1e9212097946b328 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .useDisorderScore, factor := .dailyAmountConsumed .espresso,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := some 0.19, coefficientKind := none, p := .equals 0.001,
        verdict := .noVerdict, direction := some .increasing,
        note := "a single P value is printed for the filter coffee and espresso coefficients together; the kind of r is not tied to this result",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Disorder score against amount of instant coffee consumed. -/
def R453a665e05562a84 : Record CaffeineReportedAssociation :=
  { value :=
      { outcome := .useDisorderScore, factor := .amountConsumed .instantCoffee,
        population := ramadanCaffeinePopulation, test := none, testNote := caffeineTestNote,
        coefficient := some 0.13, coefficientKind := none, p := .equals 0.02,
        verdict := .noVerdict, direction := some .increasing,
        note := "the rise is described as slight; no time base for the amount is printed",
        source := caffeineSource },
    intake := W7208785780_intake }

/-- Claim 1: The caffeine withdrawal scale score was statistically significantly higher in women (14.87 ± 4.05) than in men (13.84 ± 4.22) (p = 0.003). -/
theorem W7208785780_claim_1 :
    R3e6e0907d16f37b9.value.measure = .withdrawalScaleScore ∧
    R3e6e0907d16f37b9.value.group = .gender .woman ∧
    R3e6e0907d16f37b9.value.mean = (14.87 : Rat) ∧
    R3e6e0907d16f37b9.value.spread = (4.05 : Rat) ∧
    Rb2109f0751629c91.value.measure = .withdrawalScaleScore ∧
    Rb2109f0751629c91.value.group = .gender .man ∧
    Rb2109f0751629c91.value.mean = (13.84 : Rat) ∧
    Rb2109f0751629c91.value.spread = (4.22 : Rat) ∧
    Rb2109f0751629c91.value.mean < R3e6e0907d16f37b9.value.mean ∧
    Rc554ad9033db45e3.value.outcome = .withdrawalScaleScore ∧
    Rc554ad9033db45e3.value.factor = .gender ∧
    Rc554ad9033db45e3.value.p = .equals (0.003 : Rat) ∧
    Rc554ad9033db45e3.value.verdict = .significant := by
  decide +kernel

/-- Claim 2: The average daily caffeine consumption of men (50.89 ± 49.55 mg) was significantly higher than that of women (38.12 ± 43.88 mg) (p = 0.01). -/
theorem W7208785780_claim_2 :
    R0d5afecbe2a4545b.value.measure = .dailyCaffeineConsumption ∧
    R0d5afecbe2a4545b.value.group = .gender .man ∧
    R0d5afecbe2a4545b.value.mean = (50.89 : Rat) ∧
    R0d5afecbe2a4545b.value.spread = (49.55 : Rat) ∧
    R0d5afecbe2a4545b.value.unit = some "mg" ∧
    R45686ca421a317bb.value.measure = .dailyCaffeineConsumption ∧
    R45686ca421a317bb.value.group = .gender .woman ∧
    R45686ca421a317bb.value.mean = (38.12 : Rat) ∧
    R45686ca421a317bb.value.spread = (43.88 : Rat) ∧
    R45686ca421a317bb.value.unit = some "mg" ∧
    R45686ca421a317bb.value.mean < R0d5afecbe2a4545b.value.mean ∧
    R01fed932b5c2af70.value.outcome = .dailyCaffeineConsumption ∧
    R01fed932b5c2af70.value.factor = .gender ∧
    R01fed932b5c2af70.value.p = .equals (0.01 : Rat) ∧
    R01fed932b5c2af70.value.verdict = .significant :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, by decide +kernel, rfl, rfl, rfl, rfl⟩

/-- Claim 3: There was no significant difference in consumption levels between BMI groups (p > 0.05). -/
theorem W7208785780_claim_3 :
    R2d849b380e432790.value.outcome = .consumptionLevels ∧
    R2d849b380e432790.value.factor = .bmiGroup ∧
    R2d849b380e432790.value.p = .above (0.05 : Rat) ∧
    R2d849b380e432790.value.verdict = .notSignificant := by
  decide +kernel

/-- Claim 4: The caffeine withdrawal score decreased as the duration of fasting increased (p < 0.001). -/
theorem W7208785780_claim_4 :
    Rc94242c0a6fcd73d.value.outcome = .withdrawalScaleScore ∧
    Rc94242c0a6fcd73d.value.factor = .fastingDuration ∧
    Rc94242c0a6fcd73d.value.direction = some .decreasing ∧
    Rc94242c0a6fcd73d.value.p = .below (0.001 : Rat) := by
  decide +kernel

/-- Claim 5: The average caffeine use disorder score was lowest among those who fasted for thirty days (12.85 ± 2.85), while it was highest among those who fasted for less than seven days (15.73 ± 6.04).

    The other fasting-duration groups' means are not printed. "Lowest" and "highest" are the
    paper's stated positions of these two groups, and the two printed means are in that order. -/
theorem W7208785780_claim_5 :
    Reeebca673dd926f6.value.measure = .useDisorderScore ∧
    Reeebca673dd926f6.value.group = .fastingDuration .thirtyDays ∧
    Reeebca673dd926f6.value.mean = (12.85 : Rat) ∧
    Reeebca673dd926f6.value.spread = (2.85 : Rat) ∧
    Reeebca673dd926f6.value.statedExtreme = some .lowest ∧
    Rf917eb203e4b98ce.value.measure = .useDisorderScore ∧
    Rf917eb203e4b98ce.value.group = .fastingDuration .lessThanSevenDays ∧
    Rf917eb203e4b98ce.value.mean = (15.73 : Rat) ∧
    Rf917eb203e4b98ce.value.spread = (6.04 : Rat) ∧
    Rf917eb203e4b98ce.value.statedExtreme = some .highest ∧
    Reeebca673dd926f6.value.mean < Rf917eb203e4b98ce.value.mean := by
  decide +kernel

/-- Claim 6: No correlation was found between the frequency of consumption of black tea, the most consumed beverage, and the caffeine use disorder score (p > 0.05). -/
theorem W7208785780_claim_6 :
    Re019a9977426eac4.value.outcome = .useDisorderScore ∧
    Re019a9977426eac4.value.factor = .consumptionFrequency .blackTea ∧
    Re019a9977426eac4.value.p = .above (0.05 : Rat) ∧
    Re019a9977426eac4.value.verdict = .noCorrelationFound ∧
    Rf014a6e93670ea3c.value.item = .blackTea := by
  decide +kernel

/-- Claim 7: Eighty-six per cent of participants consume Turkish coffee

    The share is printed in words and is kept as printed. -/
theorem W7208785780_claim_7 :
    R89d457ba9d5736f8.value.item = .turkishCoffee ∧
    R89d457ba9d5736f8.value.shareInWords = "Eighty-six" ∧
    R89d457ba9d5736f8.value.unitInWords = "per cent of participants" :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 8: no statistically significant relationship was found between the amount of Turkish coffee consumed daily and the disorder score. -/
theorem W7208785780_claim_8 :
    R88b78e69fd6b796e.value.outcome = .useDisorderScore ∧
    R88b78e69fd6b796e.value.factor = .dailyAmountConsumed .turkishCoffee ∧
    R88b78e69fd6b796e.value.verdict = .notSignificant := by
  decide +kernel

/-- Claim 9: As the amount of filter coffee and espresso consumed daily increased, the caffeine use disorder score increased (r=0.21 and r=0.19, p=0.001).

    Both coefficients are positive and both associations are stated as increasing. The single
    printed P value is attached to each. -/
theorem W7208785780_claim_9 :
    R649eddcf27990c66.value.outcome = .useDisorderScore ∧
    R649eddcf27990c66.value.factor = .dailyAmountConsumed .filterCoffee ∧
    R649eddcf27990c66.value.coefficient = some (0.21 : Rat) ∧
    OptionalCoefficientPositive R649eddcf27990c66.value.coefficient = true ∧
    R649eddcf27990c66.value.direction = some .increasing ∧
    R649eddcf27990c66.value.p = .equals (0.001 : Rat) ∧
    R1e9212097946b328.value.outcome = .useDisorderScore ∧
    R1e9212097946b328.value.factor = .dailyAmountConsumed .espresso ∧
    R1e9212097946b328.value.coefficient = some (0.19 : Rat) ∧
    OptionalCoefficientPositive R1e9212097946b328.value.coefficient = true ∧
    R1e9212097946b328.value.direction = some .increasing ∧
    R1e9212097946b328.value.p = .equals (0.001 : Rat) := by
  decide +kernel

/-- Claim 10: As the amount of instant coffee consumed increased, the disorder score rised slightly (r=0.13, p=0.02).

    Proved part: the coefficient is positive (0.13), the association is stated as increasing,
    and p = 0.02.
    not stated: slightly: the paper gives no criterion for when a rise or a coefficient counts as slight. -/
theorem W7208785780_claim_10 :
    R453a665e05562a84.value.outcome = .useDisorderScore ∧
    R453a665e05562a84.value.factor = .amountConsumed .instantCoffee ∧
    R453a665e05562a84.value.coefficient = some (0.13 : Rat) ∧
    OptionalCoefficientPositive R453a665e05562a84.value.coefficient = true ∧
    R453a665e05562a84.value.direction = some .increasing ∧
    R453a665e05562a84.value.p = .equals (0.02 : Rat) := by
  decide +kernel

/-- Claim 11: Women experience more caffeine withdrawal symptoms during Ramadan fasting.

    Read over the study's Ramadan fasters. The paper measures withdrawal symptoms with the
    Caffeine Withdrawal Scale. The women's mean score is above the men's, and the paper states
    that the difference is statistically significant. The paper does not state when during
    Ramadan the scale was applied. -/
theorem W7208785780_claim_11 :
    R3e6e0907d16f37b9.value.measure = .withdrawalScaleScore ∧
    R3e6e0907d16f37b9.value.group = .gender .woman ∧
    Rb2109f0751629c91.value.measure = .withdrawalScaleScore ∧
    Rb2109f0751629c91.value.group = .gender .man ∧
    Rb2109f0751629c91.value.mean < R3e6e0907d16f37b9.value.mean ∧
    Rc554ad9033db45e3.value.outcome = .withdrawalScaleScore ∧
    Rc554ad9033db45e3.value.factor = .gender ∧
    Rc554ad9033db45e3.value.verdict = .significant := by
  decide +kernel

/-- Claim 12: It has been observed that those who fast regularly experience less caffeine dependence or withdrawal symptoms.

    All participants regularly observe the Ramadan fast. "Those who fast regularly" is
    therefore read, as in the paper's results, as those who fasted for the whole month (thirty
    days) rather than fewer days. Under this reading, the caffeine withdrawal score is stated to
    decrease as the duration of fasting increases (p < 0.001). The thirty-day group is stated
    to have the lowest caffeine use disorder score, and its mean is below that of the group that
    fasted less than seven days. -/
theorem W7208785780_claim_12 :
    Rc94242c0a6fcd73d.value.factor = .fastingDuration ∧
    Rc94242c0a6fcd73d.value.direction = some .decreasing ∧
    Rc94242c0a6fcd73d.value.p = .below (0.001 : Rat) ∧
    Reeebca673dd926f6.value.group = .fastingDuration .thirtyDays ∧
    Reeebca673dd926f6.value.statedExtreme = some .lowest ∧
    Rf917eb203e4b98ce.value.group = .fastingDuration .lessThanSevenDays ∧
    Reeebca673dd926f6.value.mean < Rf917eb203e4b98ce.value.mean := by
  decide +kernel

end Organum
