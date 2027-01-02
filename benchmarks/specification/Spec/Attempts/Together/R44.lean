import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R44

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


/-- The type of point defect used in the calculation. -/
inductive «DefectType» where
  /-- vacancy -/
  | «vacancy»
  /-- interstitial atom -/
  | «interstitialAtom»
  /-- substitutional atom -/
  | «substitutionalAtom»
  /-- mixture of defect types -/
  | «mixtureOfDefectTypes»
  deriving DecidableEq, Repr

/-- Where the input energies came from. -/
inductive «EnergySource» where
  /-- first-principles calculations -/
  | «firstPrinciplesCalculations»
  /-- atomic interaction model -/
  | «atomicInteractionModel»
  /-- experimental measurements -/
  | «experimentalMeasurements»
  /-- assumed model values -/
  | «assumedModelValues»
  /-- multiple sources -/
  | «multipleSources»
  deriving DecidableEq, Repr

/-- How the method groups possible defect sites around a cluster. -/
inductive «SiteGrouping» where
  /-- by distance from the cluster -/
  | «byDistanceFromTheCluster»
  /-- by interaction energy -/
  | «byInteractionEnergy»
  /-- by crystal symmetry -/
  | «byCrystalSymmetry»
  /-- by several properties -/
  | «bySeveralProperties»
  /-- no grouping -/
  | «noGrouping»
  deriving DecidableEq, Repr

/-- What determines the relative weights assigned to different arrangements of defects. -/
inductive «ConfigurationWeights» where
  /-- energy alone -/
  | «energyAlone»
  /-- number of equivalent arrangements alone -/
  | «numberOfEquivalentArrangementsAlone»
  /-- energy and number of equivalent arrangements -/
  | «energyAndNumberOfEquivalentArrangements»
  /-- sampled frequencies -/
  | «sampledFrequencies»
  /-- equal weights -/
  | «equalWeights»
  deriving DecidableEq, Repr

/-- The reference state used to calculate binding energy. -/
inductive «BindingReference» where
  /-- isolated defects -/
  | «isolatedDefects»
  /-- separate smaller clusters -/
  | «separateSmallerClusters»
  /-- randomly distributed defects -/
  | «randomlyDistributedDefects»
  /-- another specified arrangement -/
  | «anotherSpecifiedArrangement»
  deriving DecidableEq, Repr

/-- The sign used for the binding energy when forming a cluster lowers the energy. -/
inductive «BindingSign» where
  /-- positive -/
  | «positive»
  /-- negative -/
  | «negative»
  deriving DecidableEq, Repr

/-- one of: The calculated binding energies at the conditions studied. -/
structure «PredictionsItem» where
  /-- Defect concentration in defects per million iron lattice sites. -/
  «concentration» : Rat
  /-- Temperature in kelvin. -/
  «temperature» : Rat
  /-- Calculated binding energy in electronvolts per cluster. -/
  «bindingEnergy» : Rat
  deriving DecidableEq, Repr

/-- The method used to obtain a second set of binding energies for comparison. -/
inductive «ComparisonMethod» where
  /-- low-temperature expansion -/
  | «lowTemperatureExpansion»
  /-- Monte Carlo simulation -/
  | «monteCarloSimulation»
  /-- mean-field calculation -/
  | «meanFieldCalculation»
  /-- direct enumeration -/
  | «directEnumeration»
  /-- multiple methods -/
  | «multipleMethods»
  /-- no comparison -/
  | «noComparison»
  deriving DecidableEq, Repr

/-- An analytical method for estimating defect binding energies, with calculated results for a range of defect concentrations in ferritic iron. -/
structure Answer where
  /-- The type of point defect used in the calculation. -/
  «defectType» : «DefectType»
  /-- The number of defects in the cluster whose binding energy is calculated. -/
  «clusterSize» : Rat
  /-- Where the input energies came from. -/
  «energySource» : «EnergySource»
  /-- The number of distinct energy values supplied to the model. -/
  «energyCount» : Rat
  /-- How the method groups possible defect sites around a cluster. -/
  «siteGrouping» : «SiteGrouping»
  /-- The number of shells of neighboring sites treated explicitly. -/
  «neighborShells» : Option (Rat)
  /-- What determines the relative weights assigned to different arrangements of defects. -/
  «configurationWeights» : «ConfigurationWeights»
  /-- Whether the probability of a defect occupying a site depends on which nearby sites are occupied. -/
  «jointOccupancy» : Bool
  /-- Whether the total number of defects is held fixed when averaging over arrangements. -/
  «defectCountFixed» : Bool
  /-- The reference state used to calculate binding energy. -/
  «bindingReference» : «BindingReference»
  /-- The sign used for the binding energy when forming a cluster lowers the energy. -/
  «bindingSign» : «BindingSign»
  /-- The calculated binding energies at the conditions studied. -/
  «predictions» : List «PredictionsItem»
  /-- The method used to obtain a second set of binding energies for comparison. -/
  «comparisonMethod» : Option («ComparisonMethod»)
  deriving DecidableEq, Repr

/-- Rule 1, for one pair: `x` is the lower (or dilute) concentration and `y` the higher one,
both at exactly the same temperature, which is from 50 to 1250 kelvin. -/
def usablePair (x y : PredictionsItem) : Bool :=
  decide (x.temperature = y.temperature) &&
  within 50 1250 x.temperature &&
  decide (0 ≤ x.concentration) &&
  within 1 100000 y.concentration &&
  decide (2 * x.concentration ≤ y.concentration)

/-- Rule 1: expects at least one usable pair of predictions; other entries do no harm. -/
def hasConcentrationSeries (a : Answer) : Bool :=
  a.predictions.any fun x => a.predictions.any fun y => usablePair x y

/-- Rule 2: expects weights from energy and number of equivalent arrangements, or energy alone. -/
def hasPhysicalWeights (a : Answer) : Bool :=
  a.configurationWeights == ConfigurationWeights.energyAndNumberOfEquivalentArrangements ||
  a.configurationWeights == ConfigurationWeights.energyAlone

/-- Rule 3: expects no site grouping when the weights use energy alone. -/
def energyAloneOnlyUngrouped (a : Answer) : Bool :=
  !(a.configurationWeights == ConfigurationWeights.energyAlone) ||
  a.siteGrouping == SiteGrouping.noGrouping

/-- Used by rules 4 and 5: expects a comparison method that is present and is a real check. -/
def hasRealCheck (a : Answer) : Bool :=
  knownAnd a.comparisonMethod fun m =>
    m == ComparisonMethod.monteCarloSimulation ||
    m == ComparisonMethod.directEnumeration ||
    m == ComparisonMethod.lowTemperatureExpansion ||
    m == ComparisonMethod.multipleMethods

/-- Rule 4: expects joint occupancy, or else a real check. -/
def independentOccupancyChecked (a : Answer) : Bool :=
  a.jointOccupancy || hasRealCheck a

/-- Rule 5: expects energies that are not assumed model values, or else a real check. -/
def assumedEnergiesChecked (a : Answer) : Bool :=
  !(a.energySource == EnergySource.assumedModelValues) || hasRealCheck a

/-- Rule 6: expects a cluster of 2 to 30 defects. -/
def hasSmallCluster (a : Answer) : Bool :=
  within 2 30 a.clusterSize

/-- Rule 7: expects 1 to 1000 input energies. -/
def hasWorkableEnergyCount (a : Answer) : Bool :=
  within 1 1000 a.energyCount

/-- Rule 8: expects at least 2 energies when the cluster has more than 2 defects. -/
def enoughEnergiesForCluster (a : Answer) : Bool :=
  decide (a.clusterSize ≤ 2) || decide (2 ≤ a.energyCount)

/-- Rule 9: expects at least 1 neighbor shell if the number of shells is given. -/
def shellsTreatedIfCounted (a : Answer) : Bool :=
  missingOr a.neighborShells fun n => decide (1 ≤ n)

/-- Expects an answer that meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  hasConcentrationSeries a &&
  hasPhysicalWeights a &&
  energyAloneOnlyUngrouped a &&
  independentOccupancyChecked a &&
  assumedEnergiesChecked a &&
  hasSmallCluster a &&
  hasWorkableEnergyCount a &&
  enoughEnergiesForCluster a &&
  shellsTreatedIfCounted a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «defectType» := «DefectType».«interstitialAtom», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«atomicInteractionModel», «energyCount» := (12 : Rat), «siteGrouping» := «SiteGrouping».«byCrystalSymmetry», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«negative», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (-7 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (-13 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (500 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (-11 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (2000 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (-9 / 100 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«noComparison») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«multipleSources», «energyCount» := (15 : Rat), «siteGrouping» := «SiteGrouping».«byInteractionEnergy», «neighborShells» := some ((6 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«separateSmallerClusters», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (50 : Rat), «temperature» := (700 : Rat), «bindingEnergy» := (17 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (200 : Rat), «temperature» := (700 : Rat), «bindingEnergy» := (8 / 25 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (700 : Rat), «bindingEnergy» := (7 / 25 : Rat) } : «PredictionsItem»), ({ «concentration» := (5000 : Rat), «temperature» := (700 : Rat), «bindingEnergy» := (23 / 100 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«lowTemperatureExpansion») } : Answer),
   ({ «defectType» := «DefectType».«mixtureOfDefectTypes», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«multipleSources», «energyCount» := (15 : Rat), «siteGrouping» := «SiteGrouping».«bySeveralProperties», «neighborShells» := some ((6 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (54 / 125 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (419 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (177 / 500 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (433 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (429 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (201 / 500 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«multipleMethods») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (4 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (34 : Rat), «siteGrouping» := «SiteGrouping».«bySeveralProperties», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (861 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (5000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (859 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (10000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (857 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (25000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (427 / 5000 : Rat) } : «PredictionsItem»), ({ «concentration» := (50000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (171 / 2000 : Rat) } : «PredictionsItem»), ({ «concentration» := (100000 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (863 / 10000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«monteCarloSimulation») } : Answer),
   ({ «defectType» := «DefectType».«interstitialAtom», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«atomicInteractionModel», «energyCount» := (26 : Rat), «siteGrouping» := «SiteGrouping».«noGrouping», «neighborShells» := some ((2 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAlone», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«negative», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (-713 / 500 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (-1431 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (500 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (-1449 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (-1463 / 1000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (8 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (11 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (21 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (19 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (3 / 20 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«monteCarloSimulation») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«atomicInteractionModel», «energyCount» := (4 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := false, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«negative», «predictions» := [({ «concentration» := (100 : Rat), «temperature» := (750 : Rat), «bindingEnergy» := (-599 / 5000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (750 : Rat), «bindingEnergy» := (-1181 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (5000 : Rat), «temperature» := (750 : Rat), «bindingEnergy» := (-139 / 1250 : Rat) } : «PredictionsItem»), ({ «concentration» := (20000 : Rat), «temperature» := (750 : Rat), «bindingEnergy» := (-927 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (50000 : Rat), «temperature» := (750 : Rat), «bindingEnergy» := (-357 / 5000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«meanFieldCalculation») } : Answer),
   ({ «defectType» := «DefectType».«mixtureOfDefectTypes», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (14 : Rat), «siteGrouping» := «SiteGrouping».«bySeveralProperties», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := false, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (17 / 25 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (33 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (63 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (29 / 50 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«meanFieldCalculation») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«experimentalMeasurements», «energyCount» := (5 : Rat), «siteGrouping» := «SiteGrouping».«noGrouping», «neighborShells» := none, «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«separateSmallerClusters», «bindingSign» := «BindingSign».«negative», «predictions» := [({ «concentration» := (1 / 10 : Rat), «temperature» := (800 : Rat), «bindingEnergy» := (-41 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (1 : Rat), «temperature» := (800 : Rat), «bindingEnergy» := (-2 / 5 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (800 : Rat), «bindingEnergy» := (-19 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (800 : Rat), «bindingEnergy» := (-7 / 20 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (4 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (14 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((3 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«separateSmallerClusters», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (31 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (500 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (27 / 50 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «defectType» := «DefectType».«vacancy», «clusterSize» := (1 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (7 : Rat), «siteGrouping» := «SiteGrouping».«byInteractionEnergy», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (0 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (0 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (0 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (0 : Rat) } : «PredictionsItem»), ({ «concentration» := (10000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (0 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«atomicInteractionModel», «energyCount» := (7 : Rat), «siteGrouping» := «SiteGrouping».«byCrystalSymmetry», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«numberOfEquivalentArrangementsAlone», «jointOccupancy» := true, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«negative», «predictions» := [({ «concentration» := (50 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (-3 / 20 : Rat) } : «PredictionsItem»), ({ «concentration» := (200 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (-7 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (-3 / 25 : Rat) } : «PredictionsItem»), ({ «concentration» := (5000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (-1 / 10 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (22 : Rat), «siteGrouping» := «SiteGrouping».«byCrystalSymmetry», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (1959 / 5000 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (244 / 625 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (3773 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (10000 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (1543 / 5000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (3 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (11 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((3 : Rat)), «configurationWeights» := «ConfigurationWeights».«equalWeights», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (21 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (2 / 5 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (19 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (650 : Rat), «bindingEnergy» := (7 / 20 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«meanFieldCalculation») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (9 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (7 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (10 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (13 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (11 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (1400 : Rat), «bindingEnergy» := (2 / 25 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«lowTemperatureExpansion») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (8 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«sampledFrequencies», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (10 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (21 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (19 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (500 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (17 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (3 / 20 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«noComparison») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«atomicInteractionModel», «energyCount» := (6 : Rat), «siteGrouping» := «SiteGrouping».«byDistanceFromTheCluster», «neighborShells» := some ((4 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := false, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (100 : Rat), «temperature» := (2500 : Rat), «bindingEnergy» := (1749 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (2500 : Rat), «bindingEnergy» := (1741 / 10000 : Rat) } : «PredictionsItem»), ({ «concentration» := (10000 : Rat), «temperature» := (2500 : Rat), «bindingEnergy» := (333 / 2000 : Rat) } : «PredictionsItem»), ({ «concentration» := (50000 : Rat), «temperature» := (2500 : Rat), «bindingEnergy» := (691 / 5000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«meanFieldCalculation») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (10 : Rat), «siteGrouping» := «SiteGrouping».«byCrystalSymmetry», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (100 : Rat), «temperature» := (300 : Rat), «bindingEnergy» := (23 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (21 / 100 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (700 : Rat), «bindingEnergy» := (9 / 50 : Rat) } : «PredictionsItem»), ({ «concentration» := (100 : Rat), «temperature» := (900 : Rat), «bindingEnergy» := (3 / 20 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«lowTemperatureExpansion») } : Answer),
   ({ «defectType» := «DefectType».«vacancy», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (9 : Rat), «siteGrouping» := «SiteGrouping».«byInteractionEnergy», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := true, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«positive», «predictions» := [({ «concentration» := (1000 : Rat), «temperature» := (300 : Rat), «bindingEnergy» := (121 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (400 : Rat), «bindingEnergy» := (29 / 200 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (500 : Rat), «bindingEnergy» := (159 / 1000 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (600 : Rat), «bindingEnergy» := (21 / 125 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (800 : Rat), «bindingEnergy» := (22 / 125 : Rat) } : «PredictionsItem»), ({ «concentration» := (1000 : Rat), «temperature» := (1000 : Rat), «bindingEnergy» := (179 / 1000 : Rat) } : «PredictionsItem»)], «comparisonMethod» := some («ComparisonMethod».«directEnumeration») } : Answer),
   ({ «defectType» := «DefectType».«substitutionalAtom», «clusterSize» := (2 : Rat), «energySource» := «EnergySource».«firstPrinciplesCalculations», «energyCount» := (10 : Rat), «siteGrouping» := «SiteGrouping».«byCrystalSymmetry», «neighborShells» := some ((5 : Rat)), «configurationWeights» := «ConfigurationWeights».«energyAndNumberOfEquivalentArrangements», «jointOccupancy» := true, «defectCountFixed» := false, «bindingReference» := «BindingReference».«isolatedDefects», «bindingSign» := «BindingSign».«negative», «predictions» := [], «comparisonMethod» := some («ComparisonMethod».«noComparison») } : Answer)]

/-- How can I estimate how the binding energy of point defects in ferritic iron changes as defects become more common, without running a full Monte Carlo simulation at each concentration? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I estimate how the binding energy of point defects in ferritic iron changes as defects become more common, without running a full Monte Carlo simulation at each concentration?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R44.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R44
