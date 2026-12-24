import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_41475_intake : Intake :=
  { source := "sha256:24b11c8871a0eb793d6fcc3b73a9c5c07ee232c8c152b2862760f5e58a82cabb", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- A closed range `[low, high]` of a quantity as a paper prints it ("a--b"). The record that
    holds it gives the quantity and its unit. -/
structure PrintedRange where
  /-- lower end of the printed range -/
  low : Rat
  /-- upper end of the printed range -/
  high : Rat

/-- A value printed in scientific notation, `mantissa × 10^exponent`, kept in the form the paper
    prints it. -/
structure PowerOfTenValue where
  /-- the printed mantissa -/
  mantissa : Rat
  /-- the printed power of ten -/
  exponent : Int

/-- `10 ^ n` as a rational number. -/
private def tenPow41475 : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPow41475 n

/-- the rational value of a number printed in scientific notation. -/
def PowerOfTenValue.toRat (x : PowerOfTenValue) : Rat :=
  match x.exponent with
  | Int.ofNat n => x.mantissa * tenPow41475 n
  | Int.negSucc n => x.mantissa / tenPow41475 (n + 1)

/-- A quantity paired with the grid level it belongs to: for example the number of runs at one
    redox state, or a threshold at one redox state. `level` is the grid value and `amount` what
    the paper reports at that level. -/
structure LevelEntry (α β : Type) where
  /-- the grid level -/
  level : α
  /-- the quantity reported at that level -/
  amount : β

/-- Counts of runs at successive levels of an ordered grid axis, from a lowest level upward:
    `countsAscending` lists the count at `lowestLevel` first and then the counts at each higher
    grid level in ascending order. Unlike a list of `LevelEntry`, only the lowest level is held;
    the higher levels are those of the grid. -/
structure CountsFromLevelUp where
  /-- the lowest grid level counted -/
  lowestLevel : Nat
  /-- counts at the lowest level and each higher grid level, ascending -/
  countsAscending : List Nat

/-- sum of a list of natural numbers. -/
private def sumNat41475 : List Nat → Nat
  | [] => 0
  | n :: ns => n + sumNat41475 ns

/-- How a run of a planet-evolution simulation grid ended. -/
inductive RunEndOutcome where
  /-- the run stopped because its atmosphere was lost (surface pressure fell below the stop value) -/
  | escapeStop
  /-- the run reached the end age of the grid with its atmosphere -/
  | reachedEndAge
  deriving DecidableEq

/-- Which side of a bound on mantle oxygen fugacity (ΔIW) a set of runs lies on. -/
inductive RedoxSide where
  /-- runs with ΔIW at or below the bound -/
  | atOrBelow
  /-- runs with ΔIW at or above the bound -/
  | atOrAbove
  deriving DecidableEq

/-- Outcome counts of a planet-evolution simulation grid: cases set up, cases completed (not
    failed numerically), completed runs reaching the end age, and completed runs ending on the
    escape stop. -/
structure GridOutcomeCounts where
  /-- number of cases in the grid -/
  cases : Nat
  /-- number of cases that completed -/
  completed : Nat
  /-- completed runs that reached the end age -/
  reachedEndAge : Nat
  /-- completed runs that ended on the escape stop -/
  escapeStop : Nat

/-- One row of a table of simulation end states grouped by mantle oxygen fugacity (ΔIW, in log10
    units relative to the iron–wüstite buffer). Mixing ratios are volume mixing ratios averaged
    over the runs that reach the end age; the density is their median final bulk density in
    g cm⁻³. -/
structure RedoxEndStateRow where
  /-- mantle oxygen fugacity offset from the IW buffer (log10 units) -/
  deltaIW : Int
  /-- runs reaching the end age -/
  nReachedEndAge : Nat
  /-- runs ending on the escape stop -/
  nEscapeStop : Nat
  /-- median end time of the escape-stop runs, Gyr -/
  medianEscapeEndGyr : Rat
  /-- mean H₂O volume mixing ratio of the runs reaching the end age -/
  meanH2O : Rat
  /-- mean H₂ volume mixing ratio of the runs reaching the end age -/
  meanH2 : Rat
  /-- mean CH₄ volume mixing ratio of the runs reaching the end age -/
  meanCH4 : Rat
  /-- mean CO₂ volume mixing ratio of the runs reaching the end age -/
  meanCO2 : Rat
  /-- median final bulk density of the runs reaching the end age, g cm⁻³ -/
  medianFinalDensityGcc : Rat
  /-- runs reaching the end age with a partially molten mantle -/
  nPartiallyMolten : Nat
  /-- runs meeting the density and H₂O constraints -/
  nConsistent : Nat
  /-- of the consistent runs, those also meeting the CH₄ upper limit -/
  nConsistentWithCH4Limit : Nat

/-- The number of completed runs in a range of mantle oxygen fugacity (ΔIW at or below, or at or
    above, a bound) and how many of them had a given end outcome. -/
structure RedoxRangeOutcomeCount where
  /-- which side of the bound the runs lie on -/
  side : RedoxSide
  /-- the ΔIW bound (log10 units relative to the IW buffer) -/
  boundDeltaIW : Int
  /-- completed runs in the range -/
  completed : Nat
  /-- the end outcome counted -/
  outcome : RunEndOutcome
  /-- runs with that outcome -/
  count : Nat

/-- Counts of runs passing filters on their end state: all runs filtered, those within the
    density interval, those meeting the water limit, and those meeting both. -/
structure EndStateFilterCounts where
  /-- runs filtered -/
  runs : Nat
  /-- runs within the density interval -/
  densityConsistent : Nat
  /-- runs meeting the water limit -/
  waterConsistent : Nat
  /-- runs meeting both -/
  both : Nat

/-- A set of simulation runs with the printed ranges of their final bulk density (g cm⁻³) and
    final atmospheric H₂O volume mixing ratio. -/
structure RunSetRanges where
  /-- number of runs in the set -/
  count : Nat
  /-- range of final bulk density, g cm⁻³ -/
  densityGcc : PrintedRange
  /-- range of final H₂O volume mixing ratio -/
  h2oVMR : PrintedRange

/-- The mean atmospheric composition of a set of runs, in percent by volume, with the bound on
    each minor species and the range of the H₂O percentage over individual runs. -/
structure MeanAtmospherePercent where
  /-- mean H₂O, percent by volume -/
  h2O : Rat
  /-- mean H₂, percent by volume -/
  h2 : Rat
  /-- mean CH₄, percent by volume -/
  ch4 : Rat
  /-- each of CO, CO₂, NH₃ and H₂S is below this mean percentage -/
  minorEachBelow : Rat
  /-- range of the H₂O percentage over the individual runs -/
  individualH2O : PrintedRange

/-- An estimate printed as `central^{+plus}_{-minus}`. -/
structure AsymmetricEstimate where
  /-- central value -/
  central : Rat
  /-- upper uncertainty -/
  plus : Rat
  /-- lower uncertainty -/
  minus : Rat

/-- How a set of runs splits under an upper limit on a quantity, by a grid axis printed in
    powers of ten: the passing runs and the largest log10 grid value among them, the failing runs
    and the smallest log10 grid value among them, and the least value of the tested quantity
    among the failing runs. -/
structure GridSplitByLimit where
  /-- runs meeting the limit -/
  passCount : Nat
  /-- largest log10 grid value among the passing runs -/
  passMaxLog10 : Int
  /-- runs failing the limit -/
  failCount : Nat
  /-- smallest log10 grid value among the failing runs -/
  failMinLog10 : Int
  /-- least value of the tested quantity among the failing runs -/
  failLeastValue : PowerOfTenValue

/-- A set of runs with its count, its counts by mantle redox state (ΔIW), the range of initial
    hydrogen inventory (ppmw of the mantle; the upper end, the top of the grid axis, kept in the
    power-of-ten form in which the grid gives it), and the printed ranges of final bulk density
    (g cm⁻³) and final H₂O volume mixing ratio. -/
structure RunSetByRedoxSummary where
  /-- number of runs -/
  count : Nat
  /-- number of runs at each ΔIW -/
  perRedox : List (LevelEntry Int Nat)
  /-- lower end of initial hydrogen inventory, ppmw of the mantle mass -/
  hydrogenPpmwLow : Rat
  /-- upper end of initial hydrogen inventory (the grid maximum), ppmw of the mantle mass -/
  hydrogenPpmwHigh : PowerOfTenValue
  /-- range of final bulk density, g cm⁻³ -/
  densityGcc : PrintedRange
  /-- range of final H₂O volume mixing ratio -/
  h2oVMR : PrintedRange

/-- Densities of a set of runs that reflate (density falls below the initial value): their
    mantle ΔIW, C/H mass ratio, present-day density (g cm⁻³), present-to-initial density ratio
    and initial density (g cm⁻³). -/
structure ReflatedRunsDensities where
  /-- mantle ΔIW of all runs in the set -/
  deltaIW : Int
  /-- C/H mass ratio of all runs in the set -/
  chMassRatio : Rat
  /-- present-day bulk density range, g cm⁻³ -/
  presentDensityGcc : PrintedRange
  /-- range of present-day density divided by initial density -/
  presentToInitial : PrintedRange
  /-- initial bulk density range, g cm⁻³ -/
  initialDensityGcc : PrintedRange

/-- The consistent runs at one C/H mass ratio: how many there are, whether all of them reflate,
    and the ranges of their atmospheric CH₄ (percent by volume) and H₂O (volume fraction). -/
structure CarbonLevelConsistentRuns where
  /-- the C/H mass ratio -/
  chMassRatio : Rat
  /-- consistent runs at that C/H -/
  consistentCount : Nat
  /-- whether all of these runs are reflating -/
  allReflating : Bool
  /-- range of atmospheric CH₄, percent by volume -/
  ch4Percent : PrintedRange
  /-- range of atmospheric H₂O, volume fraction -/
  h2oFraction : PrintedRange

/-- a component with share `share` of a mixture whose shares sum to `total` (1 for volume mixing
    ratios, 100 for percent) dominates it: its share exceeds that of all other components
    together. -/
abbrev DominantComponent (total share : Rat) : Prop := share > total - share

/-- two components with shares `a` and `b` of a mixture whose shares sum to `total` are its two
    main constituents: each exceeds the share of all other components together. Unlike
    `DominantComponent`, neither component need exceed half. -/
abbrev TwoMainComponents (total a b : Rat) : Prop := a > total - a - b ∧ b > total - a - b

/-- a mantle oxygen fugacity offset ΔIW lies within one log unit of the iron–wüstite buffer.
    This is the paper's own gloss of "near the IW buffer": "within about one log unit of the IW
    buffer". -/
abbrev WithinOneLogUnitOfIW (d : Int) : Prop := -1 ≤ d ∧ d ≤ 1

/-- Outcomes of this paper's PROTEUS simulation grid for GJ 9827 d: cases set up, completed,
    reaching the present age (the system's central age), and ending on the escape stop. -/
def Re62e87dded6c2b40 : Record GridOutcomeCounts :=
  { value := { cases := 945, completed := 942, reachedEndAge := 436, escapeStop := 506 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R59e3136d6eb88e6e : Record RedoxEndStateRow :=
  { value := { deltaIW := -4, nReachedEndAge := 3, nEscapeStop := 101, medianEscapeEndGyr := 0.0016,
               meanH2O := 0.01, meanH2 := 0.79, meanCH4 := 0.20, meanCO2 := 0.00,
               medianFinalDensityGcc := 1.47, nPartiallyMolten := 0, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R9da3768e86b4b230 : Record RedoxEndStateRow :=
  { value := { deltaIW := -3, nReachedEndAge := 3, nEscapeStop := 100, medianEscapeEndGyr := 0.0098,
               meanH2O := 0.02, meanH2 := 0.78, meanCH4 := 0.20, meanCO2 := 0.00,
               medianFinalDensityGcc := 1.44, nPartiallyMolten := 0, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def Re0893acb3b8b56f3 : Record RedoxEndStateRow :=
  { value := { deltaIW := -2, nReachedEndAge := 6, nEscapeStop := 99, medianEscapeEndGyr := 0.11,
               meanH2O := 0.06, meanH2 := 0.75, meanCH4 := 0.18, meanCO2 := 0.00,
               medianFinalDensityGcc := 1.72, nPartiallyMolten := 0, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R0ed3540b046051e1 : Record RedoxEndStateRow :=
  { value := { deltaIW := -1, nReachedEndAge := 42, nEscapeStop := 63, medianEscapeEndGyr := 0.20,
               meanH2O := 0.23, meanH2 := 0.74, meanCH4 := 0.03, meanCO2 := 0.00,
               medianFinalDensityGcc := 1.74, nPartiallyMolten := 18, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R52472dda33bedbb8 : Record RedoxEndStateRow :=
  { value := { deltaIW := 0, nReachedEndAge := 63, nEscapeStop := 42, medianEscapeEndGyr := 0.68,
               meanH2O := 0.49, meanH2 := 0.48, meanCH4 := 0.02, meanCO2 := 0.00,
               medianFinalDensityGcc := 2.86, nPartiallyMolten := 44, nConsistent := 59,
               nConsistentWithCH4Limit := 33 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R5b8e5035ce48e78e : Record RedoxEndStateRow :=
  { value := { deltaIW := 1, nReachedEndAge := 67, nEscapeStop := 38, medianEscapeEndGyr := 0.91,
               meanH2O := 0.74, meanH2 := 0.23, meanCH4 := 0.01, meanCO2 := 0.01,
               medianFinalDensityGcc := 3.50, nPartiallyMolten := 54, nConsistent := 9,
               nConsistentWithCH4Limit := 5 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R03f7e63db1d2b451 : Record RedoxEndStateRow :=
  { value := { deltaIW := 2, nReachedEndAge := 84, nEscapeStop := 21, medianEscapeEndGyr := 0.65,
               meanH2O := 0.89, meanH2 := 0.09, meanCH4 := 0.00, meanCO2 := 0.01,
               medianFinalDensityGcc := 3.75, nPartiallyMolten := 77, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R86a5623795bb7674 : Record RedoxEndStateRow :=
  { value := { deltaIW := 3, nReachedEndAge := 84, nEscapeStop := 21, medianEscapeEndGyr := 0.79,
               meanH2O := 0.95, meanH2 := 0.03, meanCH4 := 0.00, meanCO2 := 0.02,
               medianFinalDensityGcc := 3.85, nPartiallyMolten := 77, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Row of this paper's table of GJ 9827 d grid end states by mantle redox state (PROTEUS
    simulations; mixing ratios are means and the density the median over runs reaching the
    present age). -/
def R3b8dcacf8c9f2fe0 : Record RedoxEndStateRow :=
  { value := { deltaIW := 4, nReachedEndAge := 84, nEscapeStop := 21, medianEscapeEndGyr := 0.83,
               meanH2O := 0.97, meanH2 := 0.01, meanCH4 := 0.00, meanCO2 := 0.02,
               medianFinalDensityGcc := 3.88, nPartiallyMolten := 75, nConsistent := 0,
               nConsistentWithCH4Limit := 0 },
    intake := arXiv_2611_41475_intake }

/-- Completed runs of this paper's GJ 9827 d grid with reduced mantles (ΔIW at or below the
    bound) and how many of them lost their atmosphere (ended on the escape stop). -/
def Rfb30eef0b04d068e : Record RedoxRangeOutcomeCount :=
  { value := { side := RedoxSide.atOrBelow, boundDeltaIW := -2, completed := 311,
               outcome := RunEndOutcome.escapeStop, count := 299 },
    intake := arXiv_2611_41475_intake }

/-- Completed runs of this paper's GJ 9827 d grid with oxidised mantles (ΔIW at or above the
    bound) and how many of them retained their atmosphere to the present age. -/
def R3db0088bc8705ccd : Record RedoxRangeOutcomeCount :=
  { value := { side := RedoxSide.atOrAbove, boundDeltaIW := 2, completed := 315,
               outcome := RunEndOutcome.reachedEndAge, count := 252 },
    intake := arXiv_2611_41475_intake }

/-- The 1σ interval of the bulk density of GJ 9827 d (g cm⁻³) that this paper uses as the density
    criterion for its runs, from the measurement of Passegger et al. (2024). -/
def Rd302ce56f202670b : Record PrintedRange :=
  { value := { low := 1.695, high := 3.183 },
    intake := arXiv_2611_41475_intake }

/-- Of the runs of this paper's GJ 9827 d grid that reach the present age: those within the 1σ
    density interval, those meeting the JWST H₂O lower limit, and those meeting both. -/
def Ra1eedbcd5f418edb : Record EndStateFilterCounts :=
  { value := { runs := 436, densityConsistent := 98, waterConsistent := 382, both := 68 },
    intake := arXiv_2611_41475_intake }

/-- Numbers of runs consistent with the density and water constraints in this paper's GJ 9827 d
    grid at the initial hydrogen inventories (ppmw of the mantle mass) above the lower bound:
    the lowest of these levels, and the counts at it and at the two higher grid levels
    (printed as 15 905 and 40 000 ppmw), in ascending order of level. -/
def R5ea8ab8bf1054b05 : Record CountsFromLevelUp :=
  { value := { lowestLevel := 6325, countsAscending := [27, 24, 17] },
    intake := arXiv_2611_41475_intake }

/-- The runs of this paper's GJ 9827 d grid consistent with the density and water constraints:
    ranges of their final bulk density (g cm⁻³) and H₂O volume mixing ratio. -/
def R2825e7b6b2df4a0c : Record RunSetRanges :=
  { value := { count := 68, densityGcc := { low := 2.50, high := 3.16 },
               h2oVMR := { low := 0.40, high := 0.77 } },
    intake := arXiv_2611_41475_intake }

/-- Mean atmospheric composition (percent by volume, at the present age) of the runs of this
    paper's GJ 9827 d grid consistent with the density and water constraints, with the range of
    the H₂O percentage over individual runs. -/
def R04ee9e43a1c249b9 : Record MeanAtmospherePercent :=
  { value := { h2O := 52, h2 := 45, ch4 := 2, minorEachBelow := 0.3,
               individualH2O := { low := 40, high := 77 } },
    intake := arXiv_2611_41475_intake }

/-- Range of the atmospheric mean molecular weight (g mol⁻¹) of the runs of this paper's
    GJ 9827 d grid consistent with the density and water constraints. -/
def R6768fc207c4a5af8 : Record PrintedRange :=
  { value := { low := 9.6, high := 14.6 },
    intake := arXiv_2611_41475_intake }

/-- Mean molecular weight (g mol⁻¹) of the atmosphere of GJ 9827 d retrieved from JWST/NIRISS
    transmission spectroscopy with an H₂/He background gas, by Piaulet-Ghorayeb et al. (2024),
    as cited here; the uncertainties bound the two-sided interval of that retrieval. -/
def R76b7f38430064924 : Record AsymmetricEstimate :=
  { value := { central := 9.84, plus := 4.51, minus := 4.64 },
    intake := arXiv_2611_41475_intake }

/-- How the runs of this paper's GJ 9827 d grid consistent with the density and water
    constraints split under the JWST CH₄ upper limits, by initial C/H mass ratio (grid in powers
    of ten); the least final CH₄ volume mixing ratio among the failing runs. -/
def Rd30697e0cbd402b7 : Record GridSplitByLimit :=
  { value := { passCount := 38, passMaxLog10 := -3, failCount := 30, failMinLog10 := -2,
               failLeastValue := { mantissa := 3.0, exponent := -4 } },
    intake := arXiv_2611_41475_intake }

/-- The C/H mass ratio at which the CH₄ volume mixing ratio of the consistent runs reaches the
    JWST upper limit, at each mantle ΔIW, obtained in this paper by interpolating the near-linear
    scaling of CH₄ with C/H across its grid. -/
def R0ff6797646cf7ff8 : Record (List (LevelEntry Int PowerOfTenValue)) :=
  { value := [{ level := 0, amount := { mantissa := 1.6, exponent := -3 } },
              { level := 1, amount := { mantissa := 8, exponent := -3 } }],
    intake := arXiv_2611_41475_intake }

/-- Upper limit on the atmospheric CH₄ volume mixing ratio of GJ 9827 d from the JWST/NIRISS
    retrieval with no assumed background gas (agnostic), by Piaulet-Ghorayeb et al. (2024), as
    cited here. -/
def Rd693a7a7d5e7fe50 : Record PowerOfTenValue :=
  { value := { mantissa := 2.5, exponent := -4 },
    intake := arXiv_2611_41475_intake }

/-- The runs of this paper's GJ 9827 d grid that meet the density, water and CH₄ constraints:
    their count by mantle ΔIW, their initial hydrogen inventory (ppmw of the mantle) from 6325 up
    to the top of the grid's hydrogen axis (given by the grid as 4×10^4 ppmw), and the ranges of
    their final density (g cm⁻³) and final H₂O volume mixing ratio. -/
def R269cdfe510efe1de : Record RunSetByRedoxSummary :=
  { value := { count := 38,
               perRedox := [{ level := 0, amount := 33 }, { level := 1, amount := 5 }],
               hydrogenPpmwLow := 6325,
               hydrogenPpmwHigh := { mantissa := 4, exponent := 4 },
               densityGcc := { low := 2.56, high := 3.16 },
               h2oVMR := { low := 0.47, high := 0.77 } },
    intake := arXiv_2611_41475_intake }

/-- The reflating runs of this paper's GJ 9827 d grid that are also consistent with the density
    and water constraints: their mantle ΔIW, C/H mass ratio, present-day density, ratio of
    present-day to initial density, and initial density. -/
def Ree0efae3738c54cf : Record ReflatedRunsDensities :=
  { value := { deltaIW := 0, chMassRatio := 1,
               presentDensityGcc := { low := 2.66, high := 3.04 },
               presentToInitial := { low := 0.79, high := 0.81 },
               initialDensityGcc := { low := 3.31, high := 3.81 } },
    intake := arXiv_2611_41475_intake }

/-- The runs of this paper's GJ 9827 d grid consistent with the density and water constraints at
    the highest C/H mass ratio of the grid: their number, that all of them reflate, and the
    ranges of their atmospheric CH₄ (percent) and H₂O (fraction) at the present age. -/
def R066b9781c6492b25 : Record CarbonLevelConsistentRuns :=
  { value := { chMassRatio := 1, consistentCount := 8, allReflating := true,
               ch4Percent := { low := 12, high := 19 },
               h2oFraction := { low := 0.40, high := 0.42 } },
    intake := arXiv_2611_41475_intake }

/-- the nine rows of the end-state-by-redox table of this paper, ΔIW from −4 to +4. -/
def arXiv_2611_41475_redoxRows : List RedoxEndStateRow :=
  [R59e3136d6eb88e6e.value, R9da3768e86b4b230.value, Re0893acb3b8b56f3.value,
   R0ed3540b046051e1.value, R52472dda33bedbb8.value, R5b8e5035ce48e78e.value,
   R03f7e63db1d2b451.value, R86a5623795bb7674.value, R3b8dcacf8c9f2fe0.value]

/-- Claim 1: Nearly half of the completed runs retain an atmosphere to the present age.
    Proved: 436 of the 942 completed runs reach the present age (retaining their atmosphere),
    the rest ending on the escape stop.
    not stated: nearly half: the paper gives no criterion for how close to one half a share must be. -/
theorem arXiv_2611_41475_claim_1 :
    Re62e87dded6c2b40.value.reachedEndAge = 436 ∧
    Re62e87dded6c2b40.value.completed = 942 ∧
    Re62e87dded6c2b40.value.reachedEndAge + Re62e87dded6c2b40.value.escapeStop =
      Re62e87dded6c2b40.value.completed := by
  decide +kernel

/-- Claim 2: Mantle redox controls the outcome: at $f$O$_2 \le Δ$IW$-2$ most runs lose their atmosphere and survivors keep H$_2$-CH$_4$ envelopes, whereas oxidised mantles ($\ge Δ$IW$+2$) retain H$_2$O-dominated envelopes that are too dense.
    Read as: more than half of the reduced runs end on the escape stop; at each ΔIW ≤ −2 the mean
    survivor H₂ and CH₄ are the two main components; more than half of the oxidised runs reach the
    present age, and at each ΔIW ≥ +2 the mean H₂O dominates, the median final density lies above
    the upper end of the 1σ density interval and no run is consistent.
    not stated: controls: the paper gives no test of control beyond the outcomes tabulated by redox state. -/
theorem arXiv_2611_41475_claim_2 :
    (Rfb30eef0b04d068e.value.side = RedoxSide.atOrBelow ∧
      Rfb30eef0b04d068e.value.boundDeltaIW = -2 ∧
      Rfb30eef0b04d068e.value.outcome = RunEndOutcome.escapeStop ∧
      2 * Rfb30eef0b04d068e.value.count > Rfb30eef0b04d068e.value.completed) ∧
    ([R59e3136d6eb88e6e.value, R9da3768e86b4b230.value, Re0893acb3b8b56f3.value].all
      (fun r => decide (r.deltaIW ≤ -2 ∧ TwoMainComponents 1 r.meanH2 r.meanCH4))) = true ∧
    (R3db0088bc8705ccd.value.side = RedoxSide.atOrAbove ∧
      R3db0088bc8705ccd.value.boundDeltaIW = 2 ∧
      R3db0088bc8705ccd.value.outcome = RunEndOutcome.reachedEndAge ∧
      2 * R3db0088bc8705ccd.value.count > R3db0088bc8705ccd.value.completed) ∧
    ([R03f7e63db1d2b451.value, R86a5623795bb7674.value, R3b8dcacf8c9f2fe0.value].all
      (fun r => decide (r.deltaIW ≥ 2 ∧ DominantComponent 1 r.meanH2O ∧
        r.medianFinalDensityGcc > Rd302ce56f202670b.value.high ∧ r.nConsistent = 0))) = true := by
  decide +kernel

/-- Claim 3: Sixty-eight runs satisfy the density and water constraints, all at $Δ$IW$\pm0$ or $+1$ with $\ge$6325 ppmw H.
    Proved: 68 runs meet both; the per-ΔIW consistent counts sum to 68 and are nonzero only at
    ΔIW 0 and +1; the consistent counts at the hydrogen grid levels from 6325 ppmw upward sum to
    68, so every consistent run has at least 6325 ppmw H. -/
theorem arXiv_2611_41475_claim_3 :
    Ra1eedbcd5f418edb.value.both = 68 ∧
    sumNat41475 (arXiv_2611_41475_redoxRows.map (·.nConsistent)) = Ra1eedbcd5f418edb.value.both ∧
    arXiv_2611_41475_redoxRows.all
      (fun r => r.nConsistent == 0 || r.deltaIW == 0 || r.deltaIW == 1) = true ∧
    sumNat41475 R5ea8ab8bf1054b05.value.countsAscending = Ra1eedbcd5f418edb.value.both ∧
    R5ea8ab8bf1054b05.value.lowestLevel ≥ 6325 := by
  decide +kernel

/-- Claim 4: They end with bulk densities of 2.50-3.16 g cm$^{-3}$ and mixed atmospheres of on average 52% H$_2$O, 45% H$_2$ and 2% CH$_4$.
    "Mixed" is read as H₂O and H₂ being the two main components of the mean atmosphere. -/
theorem arXiv_2611_41475_claim_4 :
    R2825e7b6b2df4a0c.value.count = Ra1eedbcd5f418edb.value.both ∧
    R2825e7b6b2df4a0c.value.densityGcc.low = 2.50 ∧
    R2825e7b6b2df4a0c.value.densityGcc.high = 3.16 ∧
    R04ee9e43a1c249b9.value.h2O = 52 ∧ R04ee9e43a1c249b9.value.h2 = 45 ∧
    R04ee9e43a1c249b9.value.ch4 = 2 ∧
    TwoMainComponents 100 R04ee9e43a1c249b9.value.h2O R04ee9e43a1c249b9.value.h2 := by
  decide +kernel

/-- Claim 5: The CH$_4$ upper limit requires C/H $\le 10^{-2}$.
    Proved: the passing and failing consistent runs together are all 68; every passing run has
    C/H at most 10^(−3) ≤ 10^(−2); the least CH₄ among failing runs exceeds the agnostic limit;
    the interpolated thresholds at ΔIW 0 and +1 are both ≤ 10^(−2). -/
theorem arXiv_2611_41475_claim_5 :
    Rd30697e0cbd402b7.value.passCount + Rd30697e0cbd402b7.value.failCount =
      Ra1eedbcd5f418edb.value.both ∧
    Rd30697e0cbd402b7.value.passMaxLog10 ≤ -2 ∧
    Rd693a7a7d5e7fe50.value.toRat < Rd30697e0cbd402b7.value.failLeastValue.toRat ∧
    R0ff6797646cf7ff8.value.all (fun e => decide (e.amount.toRat ≤ 1 / 100)) = true := by
  decide +kernel

/-- Claim 6: Several matching runs undergo reflation, a >5% density decrease driven by late outgassing of light species (Cesario et al. 2026), which predicts 12-19% atmospheric CH$_4$.
    Uses the paper's criterion "We call a run reflating if its density falls more than 5\% below its own initial value at any time."
    Proved: all 8 consistent runs at C/H = 1 reflate; the reflated consistent runs (also at
    C/H = 1) have present-to-initial density ratios at most 0.81 < 0.95; their CH₄ is 12–19%.
    not stated: several: the paper gives no test for how many runs count as several.
    not stated: driven by late outgassing of light species: the paper reports only that the density drop coincides with a change in composition and attributes part of it to thermochemistry; it gives no test of the cause. -/
theorem arXiv_2611_41475_claim_6 :
    R066b9781c6492b25.value.consistentCount = 8 ∧
    R066b9781c6492b25.value.allReflating = true ∧
    Ree0efae3738c54cf.value.chMassRatio = R066b9781c6492b25.value.chMassRatio ∧
    Ree0efae3738c54cf.value.presentToInitial.high < 1 - 5 / 100 ∧
    R066b9781c6492b25.value.ch4Percent.low = 12 ∧
    R066b9781c6492b25.value.ch4Percent.high = 19 := by
  decide +kernel

/-- Claim 7: A magma-ocean origin can explain GJ 9827 d if its mantle equilibrated near the iron-wüstite buffer and it formed with $\sim$1 wt% H and C/H $\lesssim 10^{-3}$-$10^{-2}$ by mass.
    "Can explain" is read as: runs meeting all three constraints exist. "Near the buffer" uses the
    paper's gloss "within about one log unit of the IW buffer"; "∼1 wt% H" uses its gloss
    "of order 1~wt\% of hydrogen ($\ge 6325$~ppmw of the mantle)".
    Proved: 38 runs meet all constraints, all within one log unit of IW, with ≥ 6325 ppmw H and
    C/H at most 10^(−3) ≤ 10^(−2). -/
theorem arXiv_2611_41475_claim_7 :
    R269cdfe510efe1de.value.count > 0 ∧
    sumNat41475 (R269cdfe510efe1de.value.perRedox.map (·.amount)) = R269cdfe510efe1de.value.count ∧
    R269cdfe510efe1de.value.perRedox.all (fun e => decide (WithinOneLogUnitOfIW e.level)) = true ∧
    R269cdfe510efe1de.value.hydrogenPpmwLow ≥ 6325 ∧
    Rd30697e0cbd402b7.value.passCount = R269cdfe510efe1de.value.count ∧
    Rd30697e0cbd402b7.value.passMaxLog10 ≤ -2 := by
  decide +kernel

/-- Claim 8: The atmosphere is a mixed H$_2$O-H$_2$ envelope rather than pure steam, consistent with JWST retrievals assuming an H$_2$/He background.
    Proved: H₂O and H₂ are the two main components of the mean atmosphere of the consistent runs;
    no consistent run exceeds 77% H₂O, so none is pure steam; the model mean-molecular-weight
    range overlaps the H₂/He-background retrieval interval (its upper end 14.6 lies above the
    interval's upper end 14.35).
    not stated: consistent: the paper gives no test of consistency between a model range and a retrieved interval. -/
theorem arXiv_2611_41475_claim_8 :
    TwoMainComponents 100 R04ee9e43a1c249b9.value.h2O R04ee9e43a1c249b9.value.h2 ∧
    R04ee9e43a1c249b9.value.individualH2O.high < 100 ∧
    R6768fc207c4a5af8.value.low ≤ R76b7f38430064924.value.central + R76b7f38430064924.value.plus ∧
    R76b7f38430064924.value.central - R76b7f38430064924.value.minus ≤ R6768fc207c4a5af8.value.high := by
  decide +kernel

end Organum
