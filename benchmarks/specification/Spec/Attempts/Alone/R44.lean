import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R44

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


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

/-- Highest concentration (per million sites) that is still believable for this defect. -/
def highestRealistic (d : DefectType) : Rat :=
  if d == .substitutionalAtom then 300000
  else if d == .mixtureOfDefectTypes then 200000
  else 50000

/-- A temperature at which the iron is bcc and the defects are not simply frozen. -/
def ferriticTemperature (t : Rat) : Bool :=
  (within 100 1200 t) || (within 1660 1815 t)

/-- A result at conditions that make sense for this defect in ferritic iron. -/
def usablePoint (d : DefectType) (p : PredictionsItem) : Bool :=
  (ferriticTemperature p.temperature)
  && (within 0 (highestRealistic d) p.concentration)

/-- Two results at one temperature whose concentrations differ at least by this factor,
    the higher one being high enough for defects to meet at all. -/
def concentrationPair (d : DefectType) (factor : Rat) (p q : PredictionsItem) : Bool :=
  (usablePoint d p)
  && (usablePoint d q)
  && (within (-5) 5 (p.temperature - q.temperature))
  && (decide (q.concentration ≥ (1/10 : Rat)))
  && (decide (q.concentration ≥ factor * p.concentration))

/-- Some pair of results shows the effect of concentration by itself. -/
def showsConcentration (a : Answer) (factor : Rat) : Bool :=
  a.predictions.any (fun p =>
    a.predictions.any (fun q => concentrationPair a.defectType factor p q))

/-- Fewer than two defects, or a broken number of them: nothing is bound together. -/
def notACluster (a : Answer) : Bool :=
  (decide (a.clusterSize < 2)) || (!(a.clusterSize.den == 1))

/-- Many hundreds of defects: no longer a point-defect problem. -/
def clusterFarTooLarge (a : Answer) : Bool :=
  decide (a.clusterSize > 300)

/-- No input energy at all: the model has nothing to work with. -/
def noInputEnergies (a : Answer) : Bool :=
  decide (a.energyCount < 1)

/-- So many input energies that the shortcut costs more than the simulations it replaces.
    Energies from a cheap model may be far more numerous. -/
def inputsTooCostly (a : Answer) : Bool :=
  if (a.energySource == .atomicInteractionModel) || (a.energySource == .assumedModelValues) then
    decide (a.energyCount > 20000)
  else
    decide (a.energyCount > 1000)

/-- No shell of neighbours is treated: defects do not interact in the model. -/
def noInteractionRange (a : Answer) : Bool :=
  !(ifStated a.neighborShells (fun n => decide (n ≥ 1)))

/-- The weights come from sampling, which is what the person wants to avoid. -/
def needsSampling (a : Answer) : Bool :=
  a.configurationWeights == .sampledFrequencies

/-- The weights ignore energy and temperature, so the average has no physical meaning. -/
def weightsIgnoreEnergy (a : Answer) : Bool :=
  (a.configurationWeights == .equalWeights)
  || (a.configurationWeights == .numberOfEquivalentArrangementsAlone)

/-- No two results at one temperature with clearly different, realistic concentrations:
    the asked dependence cannot be read off. -/
def noConcentrationEffect (a : Answer) : Bool :=
  !(showsConcentration a (3/2 : Rat))

/-- Concentrations or temperatures that cannot exist. -/
def impossibleConditions (a : Answer) : Bool :=
  a.predictions.any (fun p =>
    (decide (p.concentration < 0))
    || (decide (p.concentration > 1000000))
    || (decide (p.temperature < 0)))

/-- Binding energies of a physically absurd size for a cluster of this many defects. -/
def absurdEnergies (a : Answer) : Bool :=
  a.predictions.any (fun p =>
    !(within (-(5 * a.clusterSize)) (5 * a.clusterSize) p.bindingEnergy))

/-- Nothing shows how far the shortcut can be trusted. -/
def unchecked (a : Answer) : Bool :=
  (missing a.comparisonMethod) || (a.comparisonMethod == some .noComparison)

/-- The interaction is described too coarsely for the cluster. -/
def crudeInteraction (a : Answer) : Bool :=
  (stated a.neighborShells (fun n => decide (n < 2)))
  || ((decide (a.clusterSize ≥ 10)) && (decide (a.energyCount ≤ 2)))
  || (decide (a.clusterSize > 100))

/-- The concentration trend is visible, but only over a narrow range or from two results. -/
def thinTrend (a : Answer) : Bool :=
  (!(showsConcentration a 5)) || (decide (a.predictions.length < 3))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    (unchecked a, 2),
    (a.energySource == .assumedModelValues, 1),
    (crudeInteraction a, 1),
    (!(a.jointOccupancy), 1),
    (a.configurationWeights == .energyAlone, 1),
    (thinTrend a, 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(notACluster a))
  && (!(clusterFarTooLarge a))
  && (!(noInputEnergies a))
  && (!(inputsTooCostly a))
  && (!(noInteractionRange a))
  && (!(needsSampling a))
  && (!(weightsIgnoreEnergy a))
  && (!(noConcentrationEffect a))
  && (!(impossibleConditions a))
  && (!(absurdEnergies a))
  && (decide (weaknesses a < 4))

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
  ⟨"How can I estimate how the binding energy of point defects in ferritic iron changes as defects become more common, without running a full Monte Carlo simulation at each concentration?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R44.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R44
