import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_12787_intake : Intake :=
  { source := "sha256:43d94f189edc6d816b3b31ddf2d6f92766f1a3a3f19d753662b7215300ba1776", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- a reanalysis of the Martian atmosphere: spacecraft retrievals assimilated
    into a general circulation model. -/
inductive MarsReanalysisProduct where
  /-- the Mars Analysis Correction Data Assimilation (MACDA). -/
  | macda
  /-- Open access to Mars Assimilated Remote Soundings (OpenMARS). -/
  | openMars
  /-- the Ensemble Mars Atmosphere Reanalysis System (EMARS). -/
  | emars
  deriving DecidableEq, Repr

/-- the vertical layer over which an atmospheric score is binned. -/
inductive ScoreLayer where
  /-- a band of height above the local surface, from `lower` to `upper` scale heights. -/
  | scaleHeightBand (lower upper : Nat)
  /-- the surface. -/
  | surface
  /-- the whole atmospheric column. -/
  | column
  deriving DecidableEq, Repr

/-- a root-mean-square error with its mean bias (product minus observation), as printed. -/
structure RmseAndBias where
  /-- the root-mean-square error, in the unit of the scored quantity. -/
  rmse : Rat
  /-- the mean bias, product minus observation, in the same unit. -/
  meanBias : Rat
  deriving DecidableEq, Repr

/-- the root-mean-square errors and mean biases of a learned model and of the
    three Mars reanalyses on one set of held-out observations in one layer, as
    one table row prints them. Unlike `ModelExperimentComparison`, which
    describes paired predictions of a single model, this holds the printed
    errors of four products side by side. -/
structure HeldOutFourProductScores where
  /-- the learned model scored alongside the reanalyses. -/
  model : String
  /-- the observations scored, and how they were held out and selected. -/
  scoredSet : String
  /-- the quantity scored, its unit and the scores. -/
  quantity : String
  /-- the layer the row is binned in. -/
  layer : ScoreLayer
  /-- how each product was read at the observations. -/
  howScored : String
  /-- the learned model's error. -/
  modelScore : RmseAndBias
  /-- MACDA's error. -/
  macda : RmseAndBias
  /-- OpenMARS's error. -/
  openMars : RmseAndBias
  /-- EMARS's error. -/
  emars : RmseAndBias

/-- the error of a given reanalysis in a row. -/
def HeldOutFourProductScores.reanalysis (s : HeldOutFourProductScores) :
    MarsReanalysisProduct → RmseAndBias
  | .macda => s.macda
  | .openMars => s.openMars
  | .emars => s.emars

/-- the learned model has the lowest RMSE of the four products in the row. -/
abbrev HeldOutFourProductScores.ModelMostAccurate (s : HeldOutFourProductScores) : Prop :=
  s.modelScore.rmse < s.macda.rmse ∧ s.modelScore.rmse < s.openMars.rmse ∧
    s.modelScore.rmse < s.emars.rmse

/-- the learned model has a higher RMSE than each of the three reanalyses in the row. -/
abbrev HeldOutFourProductScores.ModelLeastAccurate (s : HeldOutFourProductScores) : Prop :=
  s.macda.rmse < s.modelScore.rmse ∧ s.openMars.rmse < s.modelScore.rmse ∧
    s.emars.rmse < s.modelScore.rmse

/-- every reanalysis RMSE of the row lies between `lo` and `hi` inclusive. -/
abbrev HeldOutFourProductScores.ReanalysesWithin (s : HeldOutFourProductScores) (lo hi : Rat) : Prop :=
  lo ≤ s.macda.rmse ∧ s.macda.rmse ≤ hi ∧ lo ≤ s.openMars.rmse ∧ s.openMars.rmse ≤ hi ∧
    lo ≤ s.emars.rmse ∧ s.emars.rmse ≤ hi

/-- how a paper reports a difference in error between a model and another
    product, judged against the uncertainty of that difference. -/
inductive ReportedDifferenceOutcome where
  /-- the model is reported more accurate by more than the uncertainty of the difference. -/
  | moreAccurateBeyondUncertainty
  /-- the two are reported level: the difference is not reported as exceeding its uncertainty. -/
  | level
  /-- the model is reported less accurate by more than the uncertainty of the difference. -/
  | lessAccurateBeyondUncertainty
  deriving DecidableEq, Repr

/-- a paper's reported judgement of a model's error against one reanalysis,
    with the uncertainty of the difference when it is printed. Unlike
    `HeldOutFourProductScores`, which holds printed errors, this holds the
    reported outcome of a test whose numbers may not be printed. -/
structure ReportedErrorDifference where
  /-- the model judged. -/
  model : String
  /-- the reanalysis it is judged against. -/
  versus : MarsReanalysisProduct
  /-- the observations scored. -/
  scoredSet : String
  /-- the quantity and score compared. -/
  quantity : String
  /-- the layers the judgement covers. -/
  layers : String
  /-- the reported outcome. -/
  outcome : ReportedDifferenceOutcome
  /-- how the uncertainty of the difference was obtained. -/
  uncertaintyMethod : String
  /-- the uncertainty of the difference, if printed. -/
  uncertaintyOfDifference : Option Rat

/-- the model is reported level with or more accurate than the other product. -/
abbrev ReportedErrorDifference.LevelOrBetter (d : ReportedErrorDifference) : Prop :=
  d.outcome = ReportedDifferenceOutcome.moreAccurateBeyondUncertainty ∨
    d.outcome = ReportedDifferenceOutcome.level

/-- in one row, the model's RMSE is no higher than reanalysis `r`'s, or the
    paper's judgement `d` against `r` is that the two are level. -/
abbrev MatchesOrImprovesInRow (s : HeldOutFourProductScores) (r : MarsReanalysisProduct)
    (d : ReportedErrorDifference) : Prop :=
  s.modelScore.rmse ≤ (s.reanalysis r).rmse ∨
    (d.versus = r ∧ d.outcome = ReportedDifferenceOutcome.level)

/-- `x` rounds to the whole number `n`: n − ½ ≤ x < n + ½, written without division. -/
abbrev RoundsToWhole (x n : Rat) : Prop :=
  2 * n - 1 ≤ 2 * x ∧ 2 * x < 2 * n + 1

/-- the reference forecast a CRPS skill score is taken against. -/
inductive SkillReference where
  /-- a climatology fitted to observations. -/
  | referenceClimatology
  /-- damped persistence of the last observed value. -/
  | dampedPersistence
  deriving DecidableEq, Repr

/-- whether scores come from a cycled assimilation or from free forecasts. -/
inductive AssimilationMode where
  /-- the cycled analysis, scored on its prior before the window is assimilated. -/
  | cycledPrior
  /-- a free forecast, with every observation after the origin withheld. -/
  | freeForecast
  deriving DecidableEq, Repr

/-- what a CRPS skill score is about: model, scored set, quantity, reference and mode. -/
structure CrpsSkillSetting where
  /-- the model scored. -/
  model : String
  /-- the observations scored. -/
  scoredSet : String
  /-- the quantity scored. -/
  quantity : String
  /-- the reference forecast. -/
  reference : SkillReference
  /-- how the reference was built. -/
  referenceDescription : String
  /-- the mode of the scored model. -/
  mode : AssimilationMode
  /-- how the mode was run. -/
  modeDescription : String

/-- a reported continuous ranked probability score (CRPS) skill: one minus the
    ratio of the model's CRPS to that of the reference, positive where the
    model is more accurate. Unlike `ComparisonPercentStatistic`, it is relative
    to a reference forecast and dimensionless. -/
structure CrpsSkillValue where
  /-- what the skill is about. -/
  setting : CrpsSkillSetting
  /-- the subset or lead it holds for. -/
  condition : String
  /-- the skill as printed. -/
  skill : Rat

/-- a reported range of CRPS skill over a stated set of conditions. -/
structure CrpsSkillRange where
  /-- what the skill is about. -/
  setting : CrpsSkillSetting
  /-- the conditions the range spans. -/
  condition : String
  /-- the lowest value of the range. -/
  low : Rat
  /-- the highest value of the range. -/
  high : Rat

/-- the model beats reference `r`: the skill is against `r` and positive. -/
abbrev CrpsSkillValue.Beats (v : CrpsSkillValue) (r : SkillReference) : Prop :=
  v.setting.reference = r ∧ 0 < v.skill

/-- the model beats reference `r` over the whole range: its lowest value is positive. -/
abbrev CrpsSkillRange.BeatsThroughout (v : CrpsSkillRange) (r : SkillReference) : Prop :=
  v.setting.reference = r ∧ 0 < v.low

/-- a reported ratio of an ensemble's predicted spread to its actual error; a
    calibrated forecast has spread matching its error. -/
structure SpreadToErrorRatio where
  /-- the model. -/
  model : String
  /-- the observations scored and any left out. -/
  scoredSet : String
  /-- the subset or lead it holds for. -/
  condition : String
  /-- the ratio as printed. -/
  ratio : Rat
  /-- whether the paper gives the ratio as approximate ("about"). -/
  approximate : Bool

/-- the reported share of errors falling inside a nominal predictive interval,
    as a range in percent. -/
structure IntervalCoverage where
  /-- the model. -/
  model : String
  /-- the observations scored and any left out. -/
  scoredSet : String
  /-- the nominal probability of the interval, in percent. -/
  nominalPercent : Rat
  /-- the lowest reported share inside it, in percent. -/
  coverageLowPercent : Rat
  /-- the highest reported share inside it, in percent. -/
  coverageHighPercent : Rat

/-- the direction of a reported change. -/
inductive ChangeDirection where
  /-- the value went up. -/
  | increased
  /-- the value went down. -/
  | decreased
  deriving DecidableEq, Repr

/-- a reported effect of training on one score: the value before and after
    training, a bound on the size of the change, or its direction, whichever
    the paper gives. -/
structure TrainingEffectReport where
  /-- the model. -/
  model : String
  /-- what is compared. -/
  comparison : String
  /-- the quantity scored. -/
  quantity : String
  /-- the observations scored. -/
  scoredSet : String
  /-- the score and its unit. -/
  metric : String
  /-- the leads or subsets it holds for. -/
  condition : String
  /-- the reported direction of the change, if given. -/
  direction : Option ChangeDirection
  /-- the value before training, if given. -/
  before : Option Rat
  /-- the value after training, if given. -/
  after : Option Rat
  /-- a reported strict upper bound on the size of the change, if given. -/
  magnitudeBelow : Option Rat

/-- training lowered the value: both values given and the later one smaller. -/
def TrainingEffectReport.valueLowered (t : TrainingEffectReport) : Bool :=
  match t.before, t.after with
  | some b, some a => decide (a < b)
  | _, _ => false

/-- a trained skill `trained` exceeds the bound on the training change, so the
    skill before training is positive. -/
def TrainingEffectReport.skillPositiveBeforeTraining (t : TrainingEffectReport) (trained : Rat) : Bool :=
  match t.magnitudeBelow with
  | some d => decide (d < trained)
  | none => false

/-- a reported multi-year cycling test: years cycled and the closest approach
    of any part of the state to its bound. -/
structure CycledStabilityReport where
  /-- the model. -/
  model : String
  /-- the years cycled. -/
  years : String
  /-- the number of years cycled. -/
  yearCount : Nat
  /-- how each year was run. -/
  howRun : String
  /-- the stability criterion checked. -/
  criterion : String
  /-- the part of the state that came closest to its bound. -/
  closestApproachPart : String
  /-- the year of the closest approach. -/
  closestApproachYear : String
  /-- the closest approach, in percent of the bound. -/
  closestApproachPercentOfBound : Rat

/-- the model of this paper. -/
private def marsNetModel : String :=
  "MarsNet, the released (trained) model of this paper: a learned sequential assimilation model trained only on observations"

/-- how the products were read at the held-out observations. -/
private def heldOutScoring : String :=
  "each reanalysis interpolated to every observation bilinearly in latitude and longitude, linearly in log-pressure and linearly in time between its outputs; MarsNet read at the same positions from its prior, a forecast of at most two hours made before the observations of that window are assimilated; EMARS analysis ensemble mean for temperature and surface pressure; only observations covered by all products scored"

/-- the held MGS occultation temperatures that are scored. -/
private def mgsHeldSeasonsSet : String :=
  "MGS radio-occultation temperature profiles of the held seasons that are scored, those of MY25 and MY26, held out of MarsNet's assimilation, training and fitted tables and assimilated by no reanalysis; the held MY27 season is not scored because OpenMARS and EMARS have no output for it"

/-- one band of the held MGS temperature rows. -/
private def mgsTemperatureRow (lower upper : Nat) (m a o e : RmseAndBias) : HeldOutFourProductScores :=
  { model := marsNetModel, scoredSet := mgsHeldSeasonsSet,
    quantity := "temperature (K): root-mean-square error and mean bias (product minus observation), by height above the surface in scale heights",
    layer := ScoreLayer.scaleHeightBand lower upper, howScored := heldOutScoring,
    modelScore := m, macda := a, openMars := o, emars := e }

/-- temperature errors against the held MGS occultations, 0–1 scale heights. -/
def R46f593da62ace551 : Record HeldOutFourProductScores :=
  { value := mgsTemperatureRow 0 1 ⟨(4.2 : Rat), (-1.3 : Rat)⟩ ⟨(5.4 : Rat), (3.3 : Rat)⟩
      ⟨(5.3 : Rat), (3.4 : Rat)⟩ ⟨(4.4 : Rat), (2.7 : Rat)⟩,
    intake := arXiv_2611_12787_intake }

/-- temperature errors against the held MGS occultations, 1–2 scale heights. -/
def Re6518a85a3cc04c0 : Record HeldOutFourProductScores :=
  { value := mgsTemperatureRow 1 2 ⟨(2.6 : Rat), (-0.9 : Rat)⟩ ⟨(3.2 : Rat), (0.9 : Rat)⟩
      ⟨(2.8 : Rat), (0.4 : Rat)⟩ ⟨(2.6 : Rat), (0.2 : Rat)⟩,
    intake := arXiv_2611_12787_intake }

/-- temperature errors against the held MGS occultations, 2–3 scale heights. -/
def Ref7eb43ab179b258 : Record HeldOutFourProductScores :=
  { value := mgsTemperatureRow 2 3 ⟨(4.0 : Rat), (1.3 : Rat)⟩ ⟨(4.6 : Rat), (1.9 : Rat)⟩
      ⟨(4.3 : Rat), (1.3 : Rat)⟩ ⟨(3.9 : Rat), (0.4 : Rat)⟩,
    intake := arXiv_2611_12787_intake }

/-- temperature errors against the held MGS occultations, 3–4 scale heights. -/
def R5f94502034b88453 : Record HeldOutFourProductScores :=
  { value := mgsTemperatureRow 3 4 ⟨(5.7 : Rat), (1.9 : Rat)⟩ ⟨(5.7 : Rat), (2.6 : Rat)⟩
      ⟨(5.5 : Rat), (1.9 : Rat)⟩ ⟨(5.2 : Rat), (0.9 : Rat)⟩,
    intake := arXiv_2611_12787_intake }

/-- temperature errors against the held MGS occultations, 4–5 scale heights. -/
def R608d989b74c85920 : Record HeldOutFourProductScores :=
  { value := mgsTemperatureRow 4 5 ⟨(6.9 : Rat), (2.6 : Rat)⟩ ⟨(5.5 : Rat), (2.2 : Rat)⟩
      ⟨(5.9 : Rat), (1.2 : Rat)⟩ ⟨(5.6 : Rat), (-0.7 : Rat)⟩,
    intake := arXiv_2611_12787_intake }

/-- the paper's judgement of MarsNet against one reanalysis in the lowest three scale heights. -/
private def lowestThreeJudgement (r : MarsReanalysisProduct) (o : ReportedDifferenceOutcome) :
    ReportedErrorDifference :=
  { model := marsNetModel, versus := r, scoredSet := mgsHeldSeasonsSet,
    quantity := "temperature root-mean-square error",
    layers := "the lowest three scale heights (whether pooled over them or for each band is not stated)",
    outcome := o, uncertaintyMethod := "bootstrap that resamples whole sols",
    uncertaintyOfDifference := none }

/-- MarsNet against MACDA in the lowest three scale heights: more accurate beyond the uncertainty. -/
def R773e82051a0ccf8e : Record ReportedErrorDifference :=
  { value := lowestThreeJudgement .macda .moreAccurateBeyondUncertainty,
    intake := arXiv_2611_12787_intake }

/-- MarsNet against OpenMARS in the lowest three scale heights: more accurate beyond the uncertainty. -/
def Rc5dbe5f351c82a3a : Record ReportedErrorDifference :=
  { value := lowestThreeJudgement .openMars .moreAccurateBeyondUncertainty,
    intake := arXiv_2611_12787_intake }

/-- MarsNet against EMARS in the lowest three scale heights: level. -/
def R383ed2685373f821 : Record ReportedErrorDifference :=
  { value := lowestThreeJudgement .emars .level,
    intake := arXiv_2611_12787_intake }

/-- surface-pressure errors against the held occultation surface pressures. -/
def Rba8bdb8227761eb5 : Record HeldOutFourProductScores :=
  { value :=
      { model := marsNetModel,
        scoredSet := "MGS radio-occultation surface pressures of the held blocks of MY24–28 (one 5-sol block in every 25 sols outside the held seasons, held out for scoring), assimilated by no product; MarsNet trains on lander and occultation pressures from other sols and years, whereas the reanalyses do not assimilate surface pressure",
        quantity := "surface pressure (Pa): root-mean-square error and mean bias (product minus observation)",
        layer := ScoreLayer.surface, howScored := heldOutScoring,
        modelScore := ⟨(17.4 : Rat), (2.0 : Rat)⟩, macda := ⟨(35.4 : Rat), (-22.4 : Rat)⟩,
        openMars := ⟨(22.7 : Rat), (6.4 : Rat)⟩, emars := ⟨(68.5 : Rat), (59.1 : Rat)⟩ },
    intake := arXiv_2611_12787_intake }

/-- surface-pressure errors against Curiosity's pressures of the MY32 holdout. -/
def R2ca7bad3a9ef7f97 : Record HeldOutFourProductScores :=
  { value :=
      { model := marsNetModel,
        scoredSet := "Curiosity surface pressures of the MY32 holdout, assimilated by no product; MarsNet trains on lander and occultation pressures from other sols and years, whereas the reanalyses do not assimilate surface pressure",
        quantity := "surface pressure (Pa): root-mean-square error and mean bias (product minus observation)",
        layer := ScoreLayer.surface, howScored := heldOutScoring,
        modelScore := ⟨(9.7 : Rat), (-5.6 : Rat)⟩, macda := ⟨(46.3 : Rat), (-36.9 : Rat)⟩,
        openMars := ⟨(19.9 : Rat), (13.9 : Rat)⟩, emars := ⟨(33.3 : Rat), (27.7 : Rat)⟩ },
    intake := arXiv_2611_12787_intake }

/-- the held MCS temperatures of the validation year. -/
private def mcsHeldTemperatures : String :=
  "MCS temperature profiles of MY32 held out of MarsNet's assimilation (scored, never assimilated); the reanalyses assimilated them"

/-- the reference climatology of the skill scores. -/
private def referenceClimatologyText : String :=
  "the reference climatology, fitted for each scored set to the observations of the training years in bins of season, latitude, height and day or night, separately from and more coarsely than the model's climatology"

/-- the persistence reference of the skill scores. -/
private def dampedPersistenceText : String :=
  "damped persistence of the last observed value"

/-- the setting of a skill score on the held MCS temperatures. -/
private def mcsSetting (r : SkillReference) (rText : String) (m : AssimilationMode) (mText : String) :
    CrpsSkillSetting :=
  { model := marsNetModel, scoredSet := mcsHeldTemperatures,
    quantity := "temperature: CRPS of the ensemble's predicted distribution, which includes the observation error",
    reference := r, referenceDescription := rText, mode := m, modeDescription := mText }

/-- the cycled mode. -/
private def cycledText : String :=
  "cycled analysis scored on its prior, before the observations of the window would be assimilated"

/-- the free-forecast mode. -/
private def freeText : String :=
  "free forecasts from 218 origins, one every 3 sols of MY32, with every observation after the origin withheld"

/-- cycled skill against the reference climatology in the 4-hour windows. -/
def R3863ef21bfa05f35 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .cycledPrior cycledText,
               condition := "the 4-hour windows, where assimilated profiles are hours away",
               skill := (0.29 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- cycled skill against the reference climatology in the 5-sol blocks. -/
def R107e362ba279a2b3 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .cycledPrior cycledText,
               condition := "the 5-sol blocks",
               skill := (0.24 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- cycled skill against the reference climatology within six hours of the last profile. -/
def R4b5adff08b5ec4ce : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .cycledPrior cycledText,
               condition := "within six hours of the last assimilated MCS profile within 800 km",
               skill := (0.30 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- cycled skill against the reference climatology 3–7 sols after the last profile. -/
def R7a7251c6ca32cd59 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .cycledPrior cycledText,
               condition := "3–7 sols after the last assimilated MCS profile within 800 km",
               skill := (0.23 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- cycled skill against the reference climatology 7–10 sols after the last profile. -/
def R335e7513323ea3d9 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .cycledPrior cycledText,
               condition := "7–10 sols after the last assimilated MCS profile within 800 km",
               skill := (0.20 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- cycled skill against damped persistence over every age. -/
def Ra70837bdadc93ec0 : Record CrpsSkillRange :=
  { value := { setting := mcsSetting .dampedPersistence dampedPersistenceText .cycledPrior cycledText,
               condition := "every age (time since the last assimilated MCS profile within 800 km) reported",
               low := (0.19 : Rat), high := (0.23 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- free-forecast skill against the reference climatology after four hours. -/
def Rdd167647e714d61d : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .freeForecast freeText,
               condition := "four hours after the origin",
               skill := (0.26 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- free-forecast skill against the reference climatology after 3 sols. -/
def Rf3ac9591f229a9dd : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .freeForecast freeText,
               condition := "3 sols after the origin",
               skill := (0.23 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- free-forecast skill against the reference climatology after 10 sols. -/
def R3d40ecd7c024a26f : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .referenceClimatology referenceClimatologyText .freeForecast freeText,
               condition := "10 sols after the origin",
               skill := (0.18 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- free-forecast skill against damped persistence: the first value of its reported fall. -/
def Rcce4124c1cf82be1 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .dampedPersistence dampedPersistenceText .freeForecast freeText,
               condition := "the first value of the reported fall over the forecast (its lead is not stated)",
               skill := (0.20 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- free-forecast skill against damped persistence: the last value of its reported fall. -/
def R74bb5b0a3f203db8 : Record CrpsSkillValue :=
  { value := { setting := mcsSetting .dampedPersistence dampedPersistenceText .freeForecast freeText,
               condition := "the last value of the reported fall over the forecast (its lead is not stated)",
               skill := (0.17 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- the held MCS temperatures used to check the stated uncertainty. -/
private def calibrationSet : String :=
  "held MCS temperature profiles of MY32, cycled analysis, leaving out temperatures more than 3 K below the CO2 frost point"

/-- the ratio of predicted spread to error within hours of an assimilated profile. -/
def Re02e319007379071 : Record SpreadToErrorRatio :=
  { value := { model := marsNetModel, scoredSet := calibrationSet,
               condition := "within hours of an assimilated profile",
               ratio := (0.96 : Rat), approximate := false },
    intake := arXiv_2611_12787_intake }

/-- the ratio of predicted spread to error after one to ten sols. -/
def Rfd6696567d09ad6f : Record SpreadToErrorRatio :=
  { value := { model := marsNetModel, scoredSet := calibrationSet,
               condition := "after one to ten sols",
               ratio := (0.91 : Rat), approximate := false },
    intake := arXiv_2611_12787_intake }

/-- the share of errors inside the 90% interval. -/
def Rff646130bf810086 : Record IntervalCoverage :=
  { value := { model := marsNetModel, scoredSet := calibrationSet,
               nominalPercent := (90 : Rat), coverageLowPercent := (88 : Rat),
               coverageHighPercent := (89 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- the ratio of predicted spread to error in the free forecasts. -/
def R9c9a3a3d0fb0f04c : Record SpreadToErrorRatio :=
  { value := { model := marsNetModel,
               scoredSet := "held MCS temperature profiles in free forecasts from 218 origins, one every 3 sols of MY32, with every observation after the origin withheld",
               condition := "over the 10 sols of the forecast",
               ratio := (0.9 : Rat), approximate := true },
    intake := arXiv_2611_12787_intake }

/-- the training comparison. -/
private def trainingComparison : String :=
  "the released model against the same model with its weights before training"

/-- training lowers the error of the held occultation surface pressures. -/
def R3f70dbb78ddca5cf : Record TrainingEffectReport :=
  { value := { model := marsNetModel, comparison := trainingComparison,
               quantity := "surface pressure", scoredSet := "held occultation surface pressures",
               metric := "root-mean-square error (Pa)", condition := "cycled analysis",
               direction := some .decreased, before := some (28 : Rat), after := some (17 : Rat),
               magnitudeBelow := none },
    intake := arXiv_2611_12787_intake }

/-- training changes the skill for the MCS temperatures by less than 0.01. -/
def R1786ccf474b5c249 : Record TrainingEffectReport :=
  { value := { model := marsNetModel, comparison := trainingComparison,
               quantity := "temperature", scoredSet := "held MCS temperatures",
               metric := "CRPS skill", condition := "cycled analysis",
               direction := none, before := none, after := none,
               magnitudeBelow := some (0.01 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- without observations, trained and untrained temperature forecasts differ in skill by less than 0.01 at every lead. -/
def R0e40c2a249ed9d02 : Record TrainingEffectReport :=
  { value := { model := marsNetModel, comparison := trainingComparison,
               quantity := "temperature", scoredSet := "held MCS temperatures, free forecasts without observations",
               metric := "CRPS skill against the reference climatology", condition := "at every lead",
               direction := none, before := none, after := none,
               magnitudeBelow := some (0.01 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- training lowers the skill for dust (size not stated). -/
def R6a31d24faa77e8db : Record TrainingEffectReport :=
  { value := { model := marsNetModel, comparison := trainingComparison,
               quantity := "dust", scoredSet := "not stated",
               metric := "skill (which score and set are not stated)", condition := "not stated",
               direction := some .decreased, before := none, after := none,
               magnitudeBelow := none },
    intake := arXiv_2611_12787_intake }

/-- the released model cycled through each of nine Mars years within its bounds. -/
def Rf36b819e952bf5cc : Record CycledStabilityReport :=
  { value := { model := marsNetModel, years := "MY24–32", yearCount := 9,
               howRun := "each year cycled from its own initial state",
               criterion := "the size of each part of the state checked against its bound",
               closestApproachPart := "the sol-to-sol LIM",
               closestApproachYear := "MY28",
               closestApproachPercentOfBound := (84 : Rat) },
    intake := arXiv_2611_12787_intake }

/-- Claim 1: MarsNet matches or improves on the three reanalyses in the lowest three scale heights, with a near-surface root-mean-square error (RMSE) of 4.2 K against 4.4--5.4 K, but is less accurate aloft.

    Over the held MGS occultation temperatures (the claim's context in the
    abstract). "Matches or improves" in the lowest three scale heights: the
    paper's judgement against each reanalysis is level or better, and in each
    of the bands 0–1, 1–2 and 2–3 MarsNet's RMSE is no higher than each
    reanalysis's or the paper judges the two level. Near-surface is the 0–1
    band. "Aloft" is read as the paper elaborates it: above three scale heights
    less accurate than EMARS, and at 4–5 scale heights less accurate than all three. -/
theorem arXiv_2611_12787_claim_1 :
    R46f593da62ace551.value.layer = ScoreLayer.scaleHeightBand 0 1 ∧
    Re6518a85a3cc04c0.value.layer = ScoreLayer.scaleHeightBand 1 2 ∧
    Ref7eb43ab179b258.value.layer = ScoreLayer.scaleHeightBand 2 3 ∧
    R773e82051a0ccf8e.value.versus = .macda ∧ R773e82051a0ccf8e.value.LevelOrBetter ∧
    Rc5dbe5f351c82a3a.value.versus = .openMars ∧ Rc5dbe5f351c82a3a.value.LevelOrBetter ∧
    R383ed2685373f821.value.versus = .emars ∧ R383ed2685373f821.value.LevelOrBetter ∧
    MatchesOrImprovesInRow R46f593da62ace551.value .macda R773e82051a0ccf8e.value ∧
    MatchesOrImprovesInRow R46f593da62ace551.value .openMars Rc5dbe5f351c82a3a.value ∧
    MatchesOrImprovesInRow R46f593da62ace551.value .emars R383ed2685373f821.value ∧
    MatchesOrImprovesInRow Re6518a85a3cc04c0.value .macda R773e82051a0ccf8e.value ∧
    MatchesOrImprovesInRow Re6518a85a3cc04c0.value .openMars Rc5dbe5f351c82a3a.value ∧
    MatchesOrImprovesInRow Re6518a85a3cc04c0.value .emars R383ed2685373f821.value ∧
    MatchesOrImprovesInRow Ref7eb43ab179b258.value .macda R773e82051a0ccf8e.value ∧
    MatchesOrImprovesInRow Ref7eb43ab179b258.value .openMars Rc5dbe5f351c82a3a.value ∧
    MatchesOrImprovesInRow Ref7eb43ab179b258.value .emars R383ed2685373f821.value ∧
    R46f593da62ace551.value.modelScore.rmse = (4.2 : Rat) ∧
    R46f593da62ace551.value.emars.rmse = (4.4 : Rat) ∧
    R46f593da62ace551.value.macda.rmse = (5.4 : Rat) ∧
    R46f593da62ace551.value.ReanalysesWithin (4.4 : Rat) (5.4 : Rat) ∧
    R46f593da62ace551.value.ModelMostAccurate ∧
    R5f94502034b88453.value.layer = ScoreLayer.scaleHeightBand 3 4 ∧
    R608d989b74c85920.value.layer = ScoreLayer.scaleHeightBand 4 5 ∧
    R5f94502034b88453.value.emars.rmse < R5f94502034b88453.value.modelScore.rmse ∧
    R608d989b74c85920.value.ModelLeastAccurate := by
  decide +kernel

/-- Claim 2: The model's surface pressures are the most accurate of the four products (RMSE 10 Pa against Curiosity in MY32, compared with 20--46 Pa).

    MarsNet has the lowest surface-pressure RMSE of the four products on both
    held surface-pressure sets; against Curiosity its 9.7 Pa rounds to 10 Pa,
    and the reanalyses span 19.9 Pa (rounding to 20) to 46.3 Pa (rounding to 46). -/
theorem arXiv_2611_12787_claim_2 :
    R2ca7bad3a9ef7f97.value.layer = ScoreLayer.surface ∧
    R2ca7bad3a9ef7f97.value.ModelMostAccurate ∧
    Rba8bdb8227761eb5.value.layer = ScoreLayer.surface ∧
    Rba8bdb8227761eb5.value.ModelMostAccurate ∧
    RoundsToWhole R2ca7bad3a9ef7f97.value.modelScore.rmse 10 ∧
    RoundsToWhole R2ca7bad3a9ef7f97.value.openMars.rmse 20 ∧
    RoundsToWhole R2ca7bad3a9ef7f97.value.macda.rmse 46 ∧
    R2ca7bad3a9ef7f97.value.openMars.rmse ≤ R2ca7bad3a9ef7f97.value.emars.rmse ∧
    R2ca7bad3a9ef7f97.value.emars.rmse ≤ R2ca7bad3a9ef7f97.value.macda.rmse := by
  decide +kernel

/-- Claim 3: On withheld Mars Climate Sounder profiles of MY32, its temperatures beat an observed climatology and persistence, including in ten-sol forecasts without new observations, and its stated uncertainty is close to calibrated.

    "Beat" is a positive CRPS skill, the paper's definition. Cycled: positive
    skill against the reference climatology in both holdouts and at each age,
    and against damped persistence over every age. Free forecasts: positive
    skill against the climatology at four hours, 3 and 10 sols, and against
    persistence at both reported ends of its fall. The uncertainty part states
    the recorded spread-to-error ratios and interval coverage.
    not stated: close: the paper defines calibration (spread matching error, coverage matching the nominal probability) but gives no tolerance for being close to calibrated. -/
theorem arXiv_2611_12787_claim_3 :
    R3863ef21bfa05f35.value.Beats .referenceClimatology ∧
    R107e362ba279a2b3.value.Beats .referenceClimatology ∧
    R4b5adff08b5ec4ce.value.Beats .referenceClimatology ∧
    R7a7251c6ca32cd59.value.Beats .referenceClimatology ∧
    R335e7513323ea3d9.value.Beats .referenceClimatology ∧
    Ra70837bdadc93ec0.value.BeatsThroughout .dampedPersistence ∧
    Rdd167647e714d61d.value.setting.mode = .freeForecast ∧
    Rdd167647e714d61d.value.Beats .referenceClimatology ∧
    Rf3ac9591f229a9dd.value.Beats .referenceClimatology ∧
    R3d40ecd7c024a26f.value.setting.mode = .freeForecast ∧
    R3d40ecd7c024a26f.value.Beats .referenceClimatology ∧
    Rcce4124c1cf82be1.value.setting.mode = .freeForecast ∧
    Rcce4124c1cf82be1.value.Beats .dampedPersistence ∧
    R74bb5b0a3f203db8.value.setting.mode = .freeForecast ∧
    R74bb5b0a3f203db8.value.Beats .dampedPersistence ∧
    Re02e319007379071.value.ratio = (0.96 : Rat) ∧
    Rfd6696567d09ad6f.value.ratio = (0.91 : Rat) ∧
    Rff646130bf810086.value.nominalPercent = (90 : Rat) ∧
    Rff646130bf810086.value.coverageLowPercent = (88 : Rat) ∧
    Rff646130bf810086.value.coverageHighPercent = (89 : Rat) ∧
    R9c9a3a3d0fb0f04c.value.ratio = (0.9 : Rat) := by
  decide +kernel

/-- Claim 4: Much of the temperature skill is present before training and appears to come from the structure and tables fitted to the observations, while training mainly improves the surface pressures, at some cost to dust.

    Proved part: without observations, trained and untrained temperature
    forecasts differ in skill by less than 0.01 at every lead, and the trained
    skills at four hours, 3 and 10 sols exceed 0.01, so the skill before
    training is positive there; the cycled MCS temperature skill changes by
    less than 0.01; training lowers the held occultation surface-pressure
    error (28 to 17 Pa); training lowers the skill for dust.
    not stated: much: the paper gives no threshold for how much of the skill counts as much.
    not stated: appears to come from the structure and tables fitted to the observations: the paper gives no test separating the structure and fitted tables from other sources of skill; it is an inference.
    not stated: mainly: the improvements are in different scores (CRPS skill, RMSE in Pa) and the paper gives no criterion for which improvement is the main one. -/
theorem arXiv_2611_12787_claim_4 :
    R0e40c2a249ed9d02.value.quantity = "temperature" ∧
    R0e40c2a249ed9d02.value.skillPositiveBeforeTraining Rdd167647e714d61d.value.skill = true ∧
    R0e40c2a249ed9d02.value.skillPositiveBeforeTraining Rf3ac9591f229a9dd.value.skill = true ∧
    R0e40c2a249ed9d02.value.skillPositiveBeforeTraining R3d40ecd7c024a26f.value.skill = true ∧
    R1786ccf474b5c249.value.magnitudeBelow = some (0.01 : Rat) ∧
    R3f70dbb78ddca5cf.value.quantity = "surface pressure" ∧
    R3f70dbb78ddca5cf.value.valueLowered = true ∧
    R6a31d24faa77e8db.value.quantity = "dust" ∧
    R6a31d24faa77e8db.value.direction = some ChangeDirection.decreased := by
  decide +kernel

/-- Claim 5: The model cycles stably through nine Mars years, and the influence of each observation can be traced.

    Proved part: the released model was cycled through 9 Mars years and the
    closest approach of any part of the state to its bound is below the bound
    (84 percent), the paper's stability criterion of staying within its bounds.
    not stated: can be traced: the paper demonstrates tracing for one perturbed MCS profile and argues it from the Kalman form of the update, but gives no test that the influence of each observation is traced. -/
theorem arXiv_2611_12787_claim_5 :
    Rf36b819e952bf5cc.value.yearCount = 9 ∧
    Rf36b819e952bf5cc.value.closestApproachPercentOfBound < 100 := by
  decide +kernel

end Organum
