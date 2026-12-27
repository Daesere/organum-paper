import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R33

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


/-- type of skeletal deformity assessed in the monitored fish -/
inductive «DeformityType» where
  /-- spinal curvature -/
  | «spinalCurvature»
  /-- fin or gill malformation -/
  | «finOrGillMalformation»
  /-- cranial deformity -/
  | «cranialDeformity»
  /-- multiple skeletal types -/
  | «multipleSkeletalTypes»
  deriving DecidableEq, Repr

/-- season with the highest observed deformity prevalence -/
inductive «PeakDeformitySeason» where
  /-- spring -/
  | «spring»
  /-- summer -/
  | «summer»
  /-- autumn -/
  | «autumn»
  /-- winter -/
  | «winter»
  /-- no seasonal peak -/
  | «noSeasonalPeak»
  deriving DecidableEq, Repr

/-- large-scale climate index analyzed alongside deformity trends -/
inductive «ClimateIndexUsed» where
  /-- Pacific Decadal Oscillation -/
  | «pacificDecadalOscillation»
  /-- El Nino-Southern Oscillation -/
  | «elNinoSouthernOscillation»
  /-- Atlantic Multidecadal Oscillation -/
  | «atlanticMultidecadalOscillation»
  /-- global mean sea-surface temperature -/
  | «globalMeanSeaSurfaceTemperature»
  /-- none -/
  | «none»
  deriving DecidableEq, Repr

/-- how frequently fish samples were collected each year -/
inductive «SamplingFrequency» where
  /-- monthly -/
  | «monthly»
  /-- quarterly or seasonal -/
  | «quarterlyOrSeasonal»
  /-- biannually -/
  | «biannually»
  /-- annually -/
  | «annually»
  /-- irregular -/
  | «irregular»
  deriving DecidableEq, Repr

/-- fishing gear used to collect specimens near the discharge outfall -/
inductive «SamplingMethod» where
  /-- gill net -/
  | «gillNet»
  /-- trawl -/
  | «trawl»
  /-- trap or fyke net -/
  | «trapOrFykeNet»
  /-- hook and line -/
  | «hookAndLine»
  /-- multiple gear types -/
  | «multipleGearTypes»
  deriving DecidableEq, Repr

/-- one of: measurements recorded for each distinct operational or climate period analyzed -/
structure «PeriodSummariesItem» where
  /-- start year of the period (year) -/
  «periodStartYear» : Rat
  /-- end year of the period (year) -/
  «periodEndYear» : Rat
  /-- observed fish deformity prevalence during the period (%) -/
  «deformityRatePct» : Option (Rat)
  /-- mean temperature difference between discharge and ambient water during the period (degrees Celsius) -/
  «meanDeltaTC» : Option (Rat)
  deriving DecidableEq, Repr

/-- A completed multi-decadal observational study reporting fish skeletal deformity prevalence alongside power plant thermal discharge conditions, operational periods, and ocean temperature records. -/
structure Answer where
  /-- first year of the monitoring dataset (year) -/
  «studyStartYear» : Rat
  /-- last year of the monitoring dataset (year) -/
  «studyEndYear» : Rat
  /-- number of fish species monitored (count) -/
  «speciesCount» : Rat
  /-- total number of individual fish examined across the study (count) -/
  «totalFishExamined» : Option (Rat)
  /-- type of skeletal deformity assessed in the monitored fish -/
  «deformityType» : «DeformityType»
  /-- season with the highest observed deformity prevalence -/
  «peakDeformitySeason» : Option («PeakDeformitySeason»)
  /-- mean summer water temperature at the thermal discharge outfall (degrees Celsius) -/
  «meanSummerDischargeTempC» : Option (Rat)
  /-- mean ambient coastal sea-surface temperature away from the outfall (degrees Celsius) -/
  «meanAmbientTempC» : Option (Rat)
  /-- maximum temperature difference between discharge water and ambient water (degrees Celsius) -/
  «maxDischargeDeltaTC» : Option (Rat)
  /-- large-scale climate index analyzed alongside deformity trends -/
  «climateIndexUsed» : Option («ClimateIndexUsed»)
  /-- whether the power plant was shut down or decommissioned during the study period -/
  «plantDecommissionedDuringStudy» : Bool
  /-- whether skeletal deformities were still observed in fish after plant shutdown -/
  «deformitiesAfterShutdown» : Option (Bool)
  /-- how frequently fish samples were collected each year -/
  «samplingFrequency» : Option («SamplingFrequency»)
  /-- fishing gear used to collect specimens near the discharge outfall -/
  «samplingMethod» : Option («SamplingMethod»)
  /-- measurements recorded for each distinct operational or climate period analyzed -/
  «periodSummaries» : List «PeriodSummariesItem»
  deriving DecidableEq, Repr

/-- A rated period: deformity rate given and from 0 to 100, start year not later than end year. -/
def isRatedPeriod (p : PeriodSummariesItem) : Bool :=
  (knownAnd p.deformityRatePct (fun r => within 0 100 r)) &&
  decide (p.periodStartYear ≤ p.periodEndYear)

/-- The rated periods of an answer; all other entries are ignored. -/
def ratedPeriods (a : Answer) : List PeriodSummariesItem :=
  a.periodSummaries.filter (fun p => isRatedPeriod p)

/-- Rule 1: expects at least three rated periods. -/
def hasThreeRatedPeriods (a : Answer) : Bool :=
  decide (3 ≤ (ratedPeriods a).length)

/-- Rule 2: expects a study of at least 10 years, starting in 1950 or later and ending in 2026 or earlier. -/
def studyIsLongEnough (a : Answer) : Bool :=
  decide (10 ≤ a.studyEndYear - a.studyStartYear) &&
  decide (1950 ≤ a.studyStartYear) &&
  decide (a.studyEndYear ≤ 2026)

/-- Rule 3: expects the latest end minus the earliest start among rated periods to be at least 10,
that is, some rated end year lies at least 10 years after some rated start year. -/
def ratesSpanDecade (a : Answer) : Bool :=
  (ratedPeriods a).any (fun p =>
    (ratedPeriods a).any (fun q =>
      decide (10 ≤ q.periodEndYear - p.periodStartYear)))

/-- Rule 4: expects the rated periods to cover at least 10 years added up, or at least five rated periods. -/
def ratesAreMoreThanSnapshots (a : Answer) : Bool :=
  decide (10 ≤ total ((ratedPeriods a).map (fun p => p.periodEndYear - p.periodStartYear + 1))) ||
  decide (5 ≤ (ratedPeriods a).length)

/-- Rule 5: expects an ambient temperature, or a climate index other than the option `none`. -/
def oceanSidePresent (a : Answer) : Bool :=
  a.meanAmbientTempC.isSome ||
  (knownAnd a.climateIndexUsed (fun c =>
    c == ClimateIndexUsed.pacificDecadalOscillation ||
    c == ClimateIndexUsed.elNinoSouthernOscillation ||
    c == ClimateIndexUsed.atlanticMultidecadalOscillation ||
    c == ClimateIndexUsed.globalMeanSeaSurfaceTemperature))

/-- Rule 6: expects at least one heat measure, where any entry of the periods counts, rated or not. -/
def plantHeatDescribed (a : Answer) : Bool :=
  a.maxDischargeDeltaTC.isSome ||
  a.meanSummerDischargeTempC.isSome ||
  (a.periodSummaries.any (fun p => p.meanDeltaTC.isSome))

/-- Rule 7 (a): expects two rated periods whose known temperature differences are more than 0.5 apart. -/
def heatDiffersBetweenPeriods (a : Answer) : Bool :=
  (ratedPeriods a).any (fun p =>
    (ratedPeriods a).any (fun q =>
      knownAnd p.meanDeltaTC (fun low =>
        knownAnd q.meanDeltaTC (fun high =>
          decide ((1/2 : Rat) < high - low)))))

/-- Rule 7 (b): expects a shutdown, a reported aftermath (true or false),
and a rated period without a temperature difference. -/
def shutdownWithAftermath (a : Answer) : Bool :=
  a.plantDecommissionedDuringStudy &&
  a.deformitiesAfterShutdown.isSome &&
  ((ratedPeriods a).any (fun p => p.meanDeltaTC.isNone))

/-- Rule 7: expects plant operation to differ between periods, by (a) or by (b). -/
def operationDiffers (a : Answer) : Bool :=
  heatDiffersBetweenPeriods a || shutdownWithAftermath a

/-- Rule 8: expects at least two rated periods with a temperature difference that is missing or at least 1. -/
def heatInTwoPeriods (a : Answer) : Bool :=
  decide (2 ≤ ((ratedPeriods a).filter (fun p =>
    missingOr p.meanDeltaTC (fun d => decide (1 ≤ d)))).length)

/-- Rule 9: expects the maximum temperature difference, if given, to be from 1 to 30. -/
def realThermalDischarge (a : Answer) : Bool :=
  missingOr a.maxDischargeDeltaTC (fun d => within 1 30 d)

/-- Rule 10: expects possible temperatures, and a discharge warmer than the ambient water if both are given. -/
def temperaturesPossible (a : Answer) : Bool :=
  (missingOr a.meanSummerDischargeTempC (fun t => within 12 45 t)) &&
  (missingOr a.meanAmbientTempC (fun t => within 0 35 t)) &&
  (missingOr a.meanSummerDischargeTempC (fun hot =>
    missingOr a.meanAmbientTempC (fun cool => decide (cool < hot))))

/-- Rule 11: expects at least one species and, if the total is given, at least 150 fish. -/
def enoughFish (a : Answer) : Bool :=
  decide (1 ≤ a.speciesCount) &&
  (missingOr a.totalFishExamined (fun n => decide (150 ≤ n)))

/-- Accepts an answer exactly when all eleven rules are met. -/
def accepts (a : Answer) : Bool :=
  hasThreeRatedPeriods a &&
  studyIsLongEnough a &&
  ratesSpanDecade a &&
  ratesAreMoreThanSnapshots a &&
  oceanSidePresent a &&
  plantHeatDescribed a &&
  operationDiffers a &&
  heatInTwoPeriods a &&
  realThermalDischarge a &&
  temperaturesPossible a &&
  enoughFish a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «studyStartYear» := (1985 : Rat), «studyEndYear» := (2020 : Rat), «speciesCount» := (8 : Rat), «totalFishExamined» := some ((22400 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«autumn»), «meanSummerDischargeTempC» := some ((139 / 5 : Rat)), «meanAmbientTempC» := some ((81 / 5 : Rat)), «maxDischargeDeltaTC» := some ((21 / 2 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1995 : Rat), «deformityRatePct» := some ((37 / 10 : Rat)), «meanDeltaTC» := some ((71 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1996 : Rat), «periodEndYear» := (2007 : Rat), «deformityRatePct» := some ((59 / 10 : Rat)), «meanDeltaTC» := some ((37 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2008 : Rat), «periodEndYear» := (2020 : Rat), «deformityRatePct» := some ((36 / 5 : Rat)), «meanDeltaTC» := some ((34 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1978 : Rat), «studyEndYear» := (2018 : Rat), «speciesCount» := (3 : Rat), «totalFishExamined» := some ((14520 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((147 / 5 : Rat)), «meanAmbientTempC» := some ((93 / 5 : Rat)), «maxDischargeDeltaTC» := some ((121 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (true), «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (1978 : Rat), «periodEndYear» := (1988 : Rat), «deformityRatePct» := some ((32 / 5 : Rat)), «meanDeltaTC» := some ((41 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1989 : Rat), «periodEndYear» := (1998 : Rat), «deformityRatePct» := some ((91 / 10 : Rat)), «meanDeltaTC» := some ((89 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1999 : Rat), «periodEndYear» := (2011 : Rat), «deformityRatePct» := some ((53 / 10 : Rat)), «meanDeltaTC» := some ((38 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2012 : Rat), «periodEndYear» := (2018 : Rat), «deformityRatePct» := some ((9 / 5 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1979 : Rat), «studyEndYear» := (2023 : Rat), «speciesCount» := (31 : Rat), «totalFishExamined» := some ((90000 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«noSeasonalPeak»), «meanSummerDischargeTempC» := some ((168 / 5 : Rat)), «meanAmbientTempC» := some ((124 / 5 : Rat)), «maxDischargeDeltaTC» := some ((101 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«multipleGearTypes»), «periodSummaries» := [({ «periodStartYear» := (1979 : Rat), «periodEndYear» := (1987 : Rat), «deformityRatePct» := some ((1 / 2 : Rat)), «meanDeltaTC» := some ((28 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1988 : Rat), «periodEndYear» := (1996 : Rat), «deformityRatePct» := some ((7 / 10 : Rat)), «meanDeltaTC» := some ((11 / 2 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1997 : Rat), «periodEndYear» := (2005 : Rat), «deformityRatePct» := some ((13 / 10 : Rat)), «meanDeltaTC» := some ((57 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2006 : Rat), «periodEndYear» := (2014 : Rat), «deformityRatePct» := some ((4 / 5 : Rat)), «meanDeltaTC» := some ((28 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2015 : Rat), «periodEndYear» := (2023 : Rat), «deformityRatePct» := some ((8 / 5 : Rat)), «meanDeltaTC» := some ((28 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1975 : Rat), «studyEndYear» := (2014 : Rat), «speciesCount» := (1 : Rat), «totalFishExamined» := some ((16000 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := some («PeakDeformitySeason».«spring»), «meanSummerDischargeTempC» := some ((138 / 5 : Rat)), «meanAmbientTempC» := some ((69 / 5 : Rat)), «maxDischargeDeltaTC» := some ((21 / 2 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trapOrFykeNet»), «periodSummaries» := [({ «periodStartYear» := (1975 : Rat), «periodEndYear» := (1984 : Rat), «deformityRatePct» := some ((5 / 2 : Rat)), «meanDeltaTC» := some ((34 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((3 / 2 : Rat)), «meanDeltaTC» := some ((41 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := some ((7 / 2 : Rat)), «meanDeltaTC» := some ((69 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2014 : Rat), «deformityRatePct» := some ((14 / 5 : Rat)), «meanDeltaTC» := some ((21 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1968 : Rat), «studyEndYear» := (2010 : Rat), «speciesCount» := (5 : Rat), «totalFishExamined» := some ((9840 : Rat)), «deformityType» := «DeformityType».«cranialDeformity», «peakDeformitySeason» := none, «meanSummerDischargeTempC» := some ((49 / 2 : Rat)), «meanAmbientTempC» := some ((64 / 5 : Rat)), «maxDischargeDeltaTC» := some ((56 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«globalMeanSeaSurfaceTemperature»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«annually»), «samplingMethod» := none, «periodSummaries» := [({ «periodStartYear» := (1968 : Rat), «periodEndYear» := (1979 : Rat), «deformityRatePct» := some ((21 / 10 : Rat)), «meanDeltaTC» := some ((13 / 2 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1980 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((17 / 5 : Rat)), «meanDeltaTC» := some ((36 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2010 : Rat), «deformityRatePct» := some ((24 / 5 : Rat)), «meanDeltaTC» := some ((7 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1970 : Rat), «studyEndYear» := (2019 : Rat), «speciesCount» := (17 : Rat), «totalFishExamined» := none, «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((61 / 2 : Rat)), «meanAmbientTempC» := some ((193 / 10 : Rat)), «maxDischargeDeltaTC» := some ((107 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (1970 : Rat), «periodEndYear» := (1979 : Rat), «deformityRatePct» := some ((7 / 5 : Rat)), «meanDeltaTC» := some ((43 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1980 : Rat), «periodEndYear» := (1989 : Rat), «deformityRatePct» := some ((11 / 5 : Rat)), «meanDeltaTC» := some ((67 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1990 : Rat), «periodEndYear» := (1999 : Rat), «deformityRatePct» := some ((17 / 10 : Rat)), «meanDeltaTC» := some ((21 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2000 : Rat), «periodEndYear» := (2009 : Rat), «deformityRatePct» := some ((19 / 5 : Rat)), «meanDeltaTC» := some ((34 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2010 : Rat), «periodEndYear» := (2019 : Rat), «deformityRatePct» := some ((5 / 2 : Rat)), «meanDeltaTC» := some ((22 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1975 : Rat), «studyEndYear» := (2022 : Rat), «speciesCount» := (2 : Rat), «totalFishExamined» := some ((31500 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((289 / 10 : Rat)), «meanAmbientTempC» := some ((35 / 2 : Rat)), «maxDischargeDeltaTC» := some ((119 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (true), «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (1975 : Rat), «periodEndYear» := (1984 : Rat), «deformityRatePct» := some ((16 / 5 : Rat)), «meanDeltaTC» := some ((39 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((4 : Rat)), «meanDeltaTC» := some ((81 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := some ((38 / 5 : Rat)), «meanDeltaTC» := some ((17 / 2 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2015 : Rat), «deformityRatePct» := some ((83 / 10 : Rat)), «meanDeltaTC» := some ((41 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2016 : Rat), «periodEndYear» := (2022 : Rat), «deformityRatePct» := some ((12 / 5 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1972 : Rat), «studyEndYear» := (2016 : Rat), «speciesCount» := (7 : Rat), «totalFishExamined» := some ((19210 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := some («PeakDeformitySeason».«autumn»), «meanSummerDischargeTempC» := some ((267 / 10 : Rat)), «meanAmbientTempC» := some ((149 / 10 : Rat)), «maxDischargeDeltaTC» := some ((63 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (false), «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trapOrFykeNet»), «periodSummaries» := [({ «periodStartYear» := (1972 : Rat), «periodEndYear» := (1984 : Rat), «deformityRatePct» := some ((26 / 5 : Rat)), «meanDeltaTC» := some ((43 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1997 : Rat), «deformityRatePct» := some ((6 : Rat)), «meanDeltaTC» := some ((83 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1998 : Rat), «periodEndYear» := (2009 : Rat), «deformityRatePct» := some ((37 / 5 : Rat)), «meanDeltaTC» := some ((79 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2010 : Rat), «periodEndYear» := (2016 : Rat), «deformityRatePct» := some ((0 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1990 : Rat), «studyEndYear» := (2019 : Rat), «speciesCount» := (9 : Rat), «totalFishExamined» := some ((18000 : Rat)), «deformityType» := «DeformityType».«finOrGillMalformation», «peakDeformitySeason» := some («PeakDeformitySeason».«spring»), «meanSummerDischargeTempC» := some ((287 / 10 : Rat)), «meanAmbientTempC» := some ((88 / 5 : Rat)), «maxDischargeDeltaTC» := some ((56 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«globalMeanSeaSurfaceTemperature»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (true), «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (1990 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((9 / 10 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (1999 : Rat), «deformityRatePct» := some ((23 / 10 : Rat)), «meanDeltaTC» := some ((11 / 2 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2000 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := some ((37 / 10 : Rat)), «meanDeltaTC» := some ((36 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2009 : Rat), «deformityRatePct» := some ((31 / 10 : Rat)), «meanDeltaTC» := some ((27 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2010 : Rat), «periodEndYear» := (2014 : Rat), «deformityRatePct» := some ((23 / 5 : Rat)), «meanDeltaTC» := some ((71 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2015 : Rat), «periodEndYear» := (2019 : Rat), «deformityRatePct» := some ((8 / 5 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1980 : Rat), «studyEndYear» := (2008 : Rat), «speciesCount» := (12 : Rat), «totalFishExamined» := some ((48300 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«winter»), «meanSummerDischargeTempC» := some ((253 / 10 : Rat)), «meanAmbientTempC» := some ((141 / 10 : Rat)), «maxDischargeDeltaTC» := some ((67 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«multipleGearTypes»), «periodSummaries» := [({ «periodStartYear» := (1980 : Rat), «periodEndYear» := (1987 : Rat), «deformityRatePct» := some ((11 / 2 : Rat)), «meanDeltaTC» := some ((91 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1988 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((49 / 10 : Rat)), «meanDeltaTC» := some ((42 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2001 : Rat), «deformityRatePct» := some ((31 / 5 : Rat)), «meanDeltaTC» := some ((19 / 2 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2002 : Rat), «periodEndYear» := (2008 : Rat), «deformityRatePct» := some ((41 / 10 : Rat)), «meanDeltaTC» := some ((69 / 10 : Rat)) } : «PeriodSummariesItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «studyStartYear» := (1982 : Rat), «studyEndYear» := (2018 : Rat), «speciesCount» := (4 : Rat), «totalFishExamined» := some ((12850 : Rat)), «deformityType» := «DeformityType».«finOrGillMalformation», «peakDeformitySeason» := some («PeakDeformitySeason».«autumn»), «meanSummerDischargeTempC» := none, «meanAmbientTempC» := some ((82 / 5 : Rat)), «maxDischargeDeltaTC» := none, «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (1982 : Rat), «periodEndYear» := (1993 : Rat), «deformityRatePct» := some ((7 / 2 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (1994 : Rat), «periodEndYear» := (2005 : Rat), «deformityRatePct» := some ((49 / 10 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (2006 : Rat), «periodEndYear» := (2018 : Rat), «deformityRatePct» := some ((27 / 5 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1975 : Rat), «studyEndYear» := (2024 : Rat), «speciesCount» := (7 : Rat), «totalFishExamined» := some ((15000 : Rat)), «deformityType» := «DeformityType».«cranialDeformity», «peakDeformitySeason» := some («PeakDeformitySeason».«autumn»), «meanSummerDischargeTempC» := some ((289 / 10 : Rat)), «meanAmbientTempC» := some ((89 / 5 : Rat)), «maxDischargeDeltaTC» := some ((48 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«atlanticMultidecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trapOrFykeNet»), «periodSummaries» := [({ «periodStartYear» := (1975 : Rat), «periodEndYear» := (1984 : Rat), «deformityRatePct» := some ((13 / 10 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((29 / 10 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := some ((18 / 5 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2014 : Rat), «deformityRatePct» := none, «meanDeltaTC» := some ((31 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2015 : Rat), «periodEndYear» := (2024 : Rat), «deformityRatePct» := none, «meanDeltaTC» := some ((41 / 10 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1980 : Rat), «studyEndYear» := (2015 : Rat), «speciesCount» := (4 : Rat), «totalFishExamined» := some ((11050 : Rat)), «deformityType» := «DeformityType».«cranialDeformity», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((279 / 10 : Rat)), «meanAmbientTempC» := some ((171 / 10 : Rat)), «maxDischargeDeltaTC» := some ((113 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (true), «samplingFrequency» := some («SamplingFrequency».«annually»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (1980 : Rat), «periodEndYear» := (2015 : Rat), «deformityRatePct» := some ((22 / 5 : Rat)), «meanDeltaTC» := some ((34 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1978 : Rat), «studyEndYear» := (2018 : Rat), «speciesCount» := (5 : Rat), «totalFishExamined» := some ((2480 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((141 / 5 : Rat)), «meanAmbientTempC» := some ((169 / 10 : Rat)), «maxDischargeDeltaTC» := some ((54 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«globalMeanSeaSurfaceTemperature»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«irregular»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (1978 : Rat), «periodEndYear» := (1978 : Rat), «deformityRatePct» := some ((31 / 10 : Rat)), «meanDeltaTC» := some ((37 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2018 : Rat), «periodEndYear» := (2018 : Rat), «deformityRatePct» := some ((57 / 10 : Rat)), «meanDeltaTC» := some ((36 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (2016 : Rat), «studyEndYear» := (2019 : Rat), «speciesCount» := (4 : Rat), «totalFishExamined» := some ((3240 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((57 / 2 : Rat)), «meanAmbientTempC» := some ((91 / 5 : Rat)), «maxDischargeDeltaTC» := some ((109 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (2016 : Rat), «periodEndYear» := (2017 : Rat), «deformityRatePct» := some ((43 / 10 : Rat)), «meanDeltaTC» := some ((37 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2018 : Rat), «periodEndYear» := (2019 : Rat), «deformityRatePct» := some ((24 / 5 : Rat)), «meanDeltaTC» := some ((77 / 10 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1980 : Rat), «studyEndYear» := (2015 : Rat), «speciesCount» := (5 : Rat), «totalFishExamined» := some ((14100 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((291 / 10 : Rat)), «meanAmbientTempC» := some ((89 / 5 : Rat)), «maxDischargeDeltaTC» := some ((58 / 5 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (true), «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (1980 : Rat), «periodEndYear» := (1991 : Rat), «deformityRatePct» := none, «meanDeltaTC» := some ((8 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1992 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := none, «meanDeltaTC» := some ((83 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2015 : Rat), «deformityRatePct» := none, «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1983 : Rat), «studyEndYear» := (2022 : Rat), «speciesCount» := (11 : Rat), «totalFishExamined» := some ((40000 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«spring»), «meanSummerDischargeTempC» := none, «meanAmbientTempC» := some ((187 / 10 : Rat)), «maxDischargeDeltaTC» := none, «climateIndexUsed» := some («ClimateIndexUsed».«globalMeanSeaSurfaceTemperature»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«quarterlyOrSeasonal»), «samplingMethod» := some («SamplingMethod».«gillNet»), «periodSummaries» := [({ «periodStartYear» := (1983 : Rat), «periodEndYear» := (1992 : Rat), «deformityRatePct» := some ((6 / 5 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (1993 : Rat), «periodEndYear» := (2002 : Rat), «deformityRatePct» := some ((19 / 10 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (2003 : Rat), «periodEndYear» := (2012 : Rat), «deformityRatePct» := some ((5 / 2 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»), ({ «periodStartYear» := (2013 : Rat), «periodEndYear» := (2022 : Rat), «deformityRatePct» := some ((33 / 10 : Rat)), «meanDeltaTC» := none } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1990 : Rat), «studyEndYear» := (2019 : Rat), «speciesCount» := (150 : Rat), «totalFishExamined» := some ((150 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := none, «meanSummerDischargeTempC» := some ((343 / 10 : Rat)), «meanAmbientTempC» := some ((131 / 5 : Rat)), «maxDischargeDeltaTC» := some ((17 / 2 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«elNinoSouthernOscillation»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«irregular»), «samplingMethod» := some («SamplingMethod».«multipleGearTypes»), «periodSummaries» := [({ «periodStartYear» := (1990 : Rat), «periodEndYear» := (1999 : Rat), «deformityRatePct» := some ((2 : Rat)), «meanDeltaTC» := some ((19 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2000 : Rat), «periodEndYear» := (2009 : Rat), «deformityRatePct» := some ((6 : Rat)), «meanDeltaTC» := some ((63 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2010 : Rat), «periodEndYear» := (2019 : Rat), «deformityRatePct» := some ((4 : Rat)), «meanDeltaTC» := some ((47 / 10 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1985 : Rat), «studyEndYear» := (2024 : Rat), «speciesCount» := (1 : Rat), «totalFishExamined» := some ((8 : Rat)), «deformityType» := «DeformityType».«spinalCurvature», «peakDeformitySeason» := none, «meanSummerDischargeTempC» := some ((149 / 5 : Rat)), «meanAmbientTempC» := some ((39 / 2 : Rat)), «maxDischargeDeltaTC» := some ((97 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«pacificDecadalOscillation»), «plantDecommissionedDuringStudy» := true, «deformitiesAfterShutdown» := some (false), «samplingFrequency» := some («SamplingFrequency».«irregular»), «samplingMethod» := some («SamplingMethod».«hookAndLine»), «periodSummaries» := [({ «periodStartYear» := (1985 : Rat), «periodEndYear» := (1994 : Rat), «deformityRatePct» := some ((0 : Rat)), «meanDeltaTC» := some ((43 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (1995 : Rat), «periodEndYear» := (2004 : Rat), «deformityRatePct» := some ((50 : Rat)), «meanDeltaTC» := some ((67 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2005 : Rat), «periodEndYear» := (2014 : Rat), «deformityRatePct» := some ((50 : Rat)), «meanDeltaTC» := some ((36 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2015 : Rat), «periodEndYear» := (2024 : Rat), «deformityRatePct» := some ((0 : Rat)), «meanDeltaTC» := some ((0 : Rat)) } : «PeriodSummariesItem»)] } : Answer),
   ({ «studyStartYear» := (1978 : Rat), «studyEndYear» := (2023 : Rat), «speciesCount» := (10 : Rat), «totalFishExamined» := some ((46000 : Rat)), «deformityType» := «DeformityType».«multipleSkeletalTypes», «peakDeformitySeason» := some («PeakDeformitySeason».«summer»), «meanSummerDischargeTempC» := some ((331 / 10 : Rat)), «meanAmbientTempC» := some ((49 / 2 : Rat)), «maxDischargeDeltaTC» := some ((99 / 10 : Rat)), «climateIndexUsed» := some («ClimateIndexUsed».«globalMeanSeaSurfaceTemperature»), «plantDecommissionedDuringStudy» := false, «deformitiesAfterShutdown» := none, «samplingFrequency» := some («SamplingFrequency».«monthly»), «samplingMethod» := some («SamplingMethod».«trawl»), «periodSummaries» := [({ «periodStartYear» := (2019 : Rat), «periodEndYear» := (2019 : Rat), «deformityRatePct» := some ((23 / 10 : Rat)), «meanDeltaTC» := some ((26 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2020 : Rat), «periodEndYear» := (2020 : Rat), «deformityRatePct» := some ((17 / 10 : Rat)), «meanDeltaTC» := some ((18 / 5 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2021 : Rat), «periodEndYear» := (2021 : Rat), «deformityRatePct» := some ((31 / 10 : Rat)), «meanDeltaTC» := some ((67 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2022 : Rat), «periodEndYear» := (2022 : Rat), «deformityRatePct» := some ((14 / 5 : Rat)), «meanDeltaTC» := some ((61 / 10 : Rat)) } : «PeriodSummariesItem»), ({ «periodStartYear» := (2023 : Rat), «periodEndYear» := (2023 : Rat), «deformityRatePct» := some ((5 / 2 : Rat)), «meanDeltaTC» := some ((29 / 5 : Rat)) } : «PeriodSummariesItem»)] } : Answer)]

/-- How do decadal ocean temperature shifts and power plant operations interact to affect skeletal deformity rates in fish living near thermal discharge outfalls? -/
def tried : Organum.Spec.Tried :=
  ⟨"How do decadal ocean temperature shifts and power plant operations interact to affect skeletal deformity rates in fish living near thermal discharge outfalls?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R33.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R33
