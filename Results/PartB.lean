import Results.Locked
import Results.Inside

/-!
# Results.PartB

Fig. 2, past-trials test, Part B, and the cutoff panel: Opus 4.6's stated answers on
460 trials, raw and carried inside Organum.
-/

namespace Organum.Results
open Organum

/-- two lists in order of registry number, joined in that order (n steps suffice for n trials). -/
def merge : Nat → List Trial → List Trial → List Trial
  | 0, _, _ => []
  | _ + 1, [], l => l
  | _ + 1, l, [] => l
  | n + 1, x :: l, y :: m => cond (Nat.blt x.nct y.nct) (x :: merge n l (y :: m)) (y :: merge n (x :: l) m)

/-- the trials posted from September 2025 on. -/
def sinceSep2025 : List Trial :=
  let a := merge 400 trials26.value trials27.value
  merge 600 a trials28.value

/-- the Part B trials: without the 30 the prompt was developed on. -/
def pastTrials : List Trial := sinceSep2025.filter (fun t => !promptTrials.value.any (Nat.beq t.nct))

/-- the 460 trials with what was recorded about them. -/
def past : List Case :=
  ((pastTrials.zip statedPast.value).zip (completedPast.value.zip foldsPast.value)).map
    (fun x => ⟨x.1.1, x.1.2, 0, x.2.1, x.2.2⟩)

/-- no trial was lost in joining, and every reply stands beside its own trial. -/
theorem past_aligned :
    sinceSep2025.length = trials26.value.length + trials27.value.length + trials28.value.length ∧
    past.all (fun c => c.trial.nct == c.reply.nct) = true ∧
    past.length = pastTrials.length ∧ statedPast.value.length = pastTrials.length := by decide +kernel

/-- the frame of these answers: model, prompt, record, trials, outcome rule, and
    whether the model said it recognised the trial. -/
def frame46 (recognised : Bool) : StatedFrame :=
  ⟨"claude-opus-4-6 (claude CLI)",
   "fig2a/stated.md (v2)",
   "arms.registration (anonymised)",
   "Fig. 2(a) frame: completed interventional Phase 2-4, results first posted 2025-09-01..2026-12-18",
   "first primary two-group two-sided 95% CI excludes the null (extract.py)", recognised⟩

theorem frame46_eq : ∀ a b, (frame46 a == frame46 b) = (a == b) := by decide +kernel

/-- Opus 4.6 inside Organum: each half adjusted by the other, within its frame. -/
def insideOf : Case → Rat := inside frame46 past

/-- a rate that cannot recall anything: the corrected registry rate from the trials
    posted before September 2025. -/
def noRecall (c : Case) : Rat := rate beforeSep2025 c.trial

theorem inside_out : past.map insideOf = insidePastOut :=
  cells_out cellOf (cellValue past) 20
    ([(1, 7), (3, 12), (6, 9), (1, 2), (4, 5), (10, 51), (15, 55), (12, 26), (15, 25), (54, 58), (1, 8), (4, 10), (2, 7), (6, 7), (7, 8), (10, 46), (14, 45), (8, 22), (22, 27), (66, 70)].map ratio)
    (inside_value frame46 frame46_eq past)
    (by have : past.all (fun c => Nat.blt (cellOf c) 20) = true := by decide +kernel
        intro c hc; simpa using List.all_eq_true.mp this c hc)
    (by decide +kernel) (by decide +kernel)

/-- the counts over the trials posted before September 2025. -/
def counts2025 : Counts := Counts.addAll beforeSep2025 .zero
theorem counts2025_few : ([] : List Trial).length + beforeSep2025.length < 65536 := by decide +kernel
theorem counts2025_of : counts2025.Of beforeSep2025 := by
  simpa [counts2025] using of_addAll beforeSep2025 of_zero counts2025_few

theorem noRecall_out : past.map noRecall = shrunkPastOut := by
  have a : beforeSep2025.all Trial.coded = true := by decide +kernel
  have b : past.all (fun c => c.trial.coded) = true := by decide +kernel
  have : past.map noRecall = counts2025.forced (fun k => past.map (fun c => (k.frac c.trial).pair.1)) := by
    rw [Counts.forced_eq]
    apply List.map_congr_left
    intro c hc
    rw [(frac_eq _ _).2]
    exact (fast_eq counts2025_of (by simpa using counts2025_few) a _ (List.all_eq_true.mp b c hc)).symm
  rw [this]; decide +kernel

/-- the trials completed before the model's training cutoff, September 2025. -/
def beforeCutoff (c : Case) : Bool := Nat.blt c.completed 202509
/-- the trials completed after it. -/
def afterCutoff (c : Case) : Bool := !beforeCutoff c

/-! ## The primary test -/

/-- the fitted intercept, found by Python and checked by `past_fit`. -/
def interceptB : Int := 48173066357145
/-- the fitted slope, likewise. -/
def slopeB : Int := 1027638613968279
/-- the sums of the fit. -/
def coxB : CoxSums := ⟨-26637, 60408, 72070463565023218, -20741286538644591, 112349367465102395, 101145602630368⟩

theorem coxB_eq : cox (score insideOf past) interceptB slopeB = coxB := by
  rw [score_all inside_out]; decide +kernel

/-- the pair solves the equations of the best fit. -/
theorem past_fit : CoxFit (score insideOf past) interceptB slopeB := by
  unfold CoxFit; rw [coxB_eq]; decide +kernel
/-- the calibration slope. -/
theorem past_slope : Prints (CoxSums.rat15 slopeB) "1.03" := by decide +kernel
/-- its 95% interval, lower end. -/
theorem past_slope_lo : RootPrints (CoxSums.rat15 slopeB) (-1)
    ((196 / 100) ^ 2 * (cox (score insideOf past) interceptB slopeB).varB) "0.84" := by
  rw [coxB_eq]; exact root_prints (by decide +kernel)
/-- its 95% interval, upper end. -/
theorem past_slope_hi : RootPrints (CoxSums.rat15 slopeB) 1
    ((196 / 100) ^ 2 * (cox (score insideOf past) interceptB slopeB).varB) "1.22" := by
  rw [coxB_eq]; exact root_prints (by decide +kernel)
/-- the intercept. -/
theorem past_intercept : Prints (CoxSums.rat15 interceptB) "0.05" := by decide +kernel
/-- its 95% interval, lower end. -/
theorem past_intercept_lo : RootPrints (CoxSums.rat15 interceptB) (-1)
    ((196 / 100) ^ 2 * (cox (score insideOf past) interceptB slopeB).varA) "-0.19" := by
  rw [coxB_eq]; exact root_prints (by decide +kernel)
/-- its 95% interval, upper end. -/
theorem past_intercept_hi : RootPrints (CoxSums.rat15 interceptB) 1
    ((196 / 100) ^ 2 * (cox (score insideOf past) interceptB slopeB).varA) "0.29" := by
  rw [coxB_eq]; exact root_prints (by decide +kernel)
/-- the p-value of the joint test. -/
theorem past_lr_p : Prints (cox (score insideOf past) interceptB slopeB).pValue "0.90" := by
  rw [coxB_eq]; decide +kernel
/-- the mean prediction, in percent (0.51749, so 51.7 and not 51.8). -/
theorem past_mean : Prints (100 * meanPrediction (score insideOf past)) "51.7" := by
  rw [score_all inside_out]; decide +kernel
/-- the observed rate, in percent. -/
theorem past_observed : Prints (100 * observed (score insideOf past)) "52.4" := by
  rw [score_all inside_out]; decide +kernel
/-- what the calls cost, in dollars. -/
theorem past_cost : Prints ((past.map (fun c => (c.reply.cost : Rat))).sum / 100000000) "37.55" := by decide +kernel

/-! ## The table: Brier score, calibration error, Spiegelhalter's p -/

/-- all trials: how many. -/
theorem past_all_n : Prints past.length "460" := by decide +kernel
/-- all trials, inside Organum: Brier score. -/
theorem past_all_brier_insideOf : Prints (meanBrier (score insideOf past)) "0.157" := by rw [score_all inside_out]; decide +kernel
/-- calibration error. -/
theorem past_all_reliability_insideOf : Prints (reliability (score insideOf past)) "0.0002" := by rw [score_all inside_out]; decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_all_spiegelhalter_insideOf : PValuePrints (spiegelhalter2 (score insideOf past)) "0.93" := by
  rw [score_all inside_out]; exact p_prints (by decide +kernel)
/-- all trials, raw stated answers: Brier score. -/
theorem past_all_brier_stated : Prints (meanBrier (score stated past)) "0.145" := by decide +kernel
/-- calibration error. -/
theorem past_all_reliability_stated : Prints (reliability (score stated past)) "0.0022" := by decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_all_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated past)) "0.89" := by
  exact p_prints (by decide +kernel)
/-- inside Organum minus raw. -/
theorem past_all_difference :
    Prints (meanBrier (score insideOf past) - meanBrier (score stated past)) "+0.012" := by
  rw [score_all inside_out]; decide +kernel

/-- the trials the model said it recognised: how many. -/
theorem past_recognised_n : Prints (past.filter recognised).length "405" := by decide +kernel
/-- the trials the model said it recognised, inside Organum: Brier score. -/
theorem past_recognised_brier_insideOf : Prints (meanBrier (score insideOf (past.filter recognised))) "0.153" := by rw [score_out inside_out]; decide +kernel
/-- calibration error. -/
theorem past_recognised_reliability_insideOf : Prints (reliability (score insideOf (past.filter recognised))) "0.0007" := by rw [score_out inside_out]; decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_recognised_spiegelhalter_insideOf : PValuePrints (spiegelhalter2 (score insideOf (past.filter recognised))) "0.91" := by
  rw [score_out inside_out]; exact p_prints (by decide +kernel)
/-- the trials the model said it recognised, raw stated answers: Brier score. -/
theorem past_recognised_brier_stated : Prints (meanBrier (score stated (past.filter recognised))) "0.147" := by decide +kernel
/-- calibration error. -/
theorem past_recognised_reliability_stated : Prints (reliability (score stated (past.filter recognised))) "0.0023" := by decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_recognised_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated (past.filter recognised))) "0.70" := by
  exact p_prints (by decide +kernel)
/-- inside Organum minus raw. -/
theorem past_recognised_difference :
    Prints (meanBrier (score insideOf (past.filter recognised)) - meanBrier (score stated (past.filter recognised))) "+0.006" := by
  rw [score_out inside_out]; decide +kernel

/-- the trials it did not: how many. -/
theorem past_unrecognised_n : Prints (past.filter unrecognised).length "55" := by decide +kernel
/-- the trials it did not, inside Organum: Brier score. -/
theorem past_unrecognised_brier_insideOf : Prints (meanBrier (score insideOf (past.filter unrecognised))) "0.188" := by rw [score_out inside_out]; decide +kernel
/-- calibration error. -/
theorem past_unrecognised_reliability_insideOf : Prints (reliability (score insideOf (past.filter unrecognised))) "0.013" := by rw [score_out inside_out]; decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_unrecognised_spiegelhalter_insideOf : PValuePrints (spiegelhalter2 (score insideOf (past.filter unrecognised))) "0.95" := by
  rw [score_out inside_out]; exact p_prints (by decide +kernel)
/-- the trials it did not, raw stated answers: Brier score. -/
theorem past_unrecognised_brier_stated : Prints (meanBrier (score stated (past.filter unrecognised))) "0.133" := by decide +kernel
/-- calibration error. -/
theorem past_unrecognised_reliability_stated : Prints (reliability (score stated (past.filter unrecognised))) "0.007" := by decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_unrecognised_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated (past.filter unrecognised))) "0.13" := by
  exact p_prints (by decide +kernel)
/-- inside Organum minus raw. -/
theorem past_unrecognised_difference :
    Prints (meanBrier (score insideOf (past.filter unrecognised)) - meanBrier (score stated (past.filter unrecognised))) "+0.055" := by
  rw [score_out inside_out]; decide +kernel

/-- the trials completed before September 2025: how many. -/
theorem past_before_n : Prints (past.filter beforeCutoff).length "412" := by decide +kernel
/-- the trials completed before September 2025, inside Organum: Brier score. -/
theorem past_before_brier_insideOf : Prints (meanBrier (score insideOf (past.filter beforeCutoff))) "0.147" := by rw [score_out inside_out]; decide +kernel
/-- calibration error. -/
theorem past_before_reliability_insideOf : Prints (reliability (score insideOf (past.filter beforeCutoff))) "0.0005" := by rw [score_out inside_out]; decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_before_spiegelhalter_insideOf : PValuePrints (spiegelhalter2 (score insideOf (past.filter beforeCutoff))) "0.36" := by
  rw [score_out inside_out]; exact p_prints (by decide +kernel)
/-- the trials completed before September 2025, raw stated answers: Brier score. -/
theorem past_before_brier_stated : Prints (meanBrier (score stated (past.filter beforeCutoff))) "0.136" := by decide +kernel
/-- calibration error. -/
theorem past_before_reliability_stated : Prints (reliability (score stated (past.filter beforeCutoff))) "0.0025" := by decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_before_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated (past.filter beforeCutoff))) "0.39" := by
  exact p_prints (by decide +kernel)
/-- inside Organum minus raw. -/
theorem past_before_difference :
    Prints (meanBrier (score insideOf (past.filter beforeCutoff)) - meanBrier (score stated (past.filter beforeCutoff))) "+0.011" := by
  rw [score_out inside_out]; decide +kernel

/-- the trials completed from September 2025: how many. -/
theorem past_after_n : Prints (past.filter afterCutoff).length "48" := by decide +kernel
/-- the trials completed from September 2025, inside Organum: Brier score. -/
theorem past_after_brier_insideOf : Prints (meanBrier (score insideOf (past.filter afterCutoff))) "0.246" := by rw [score_out inside_out]; decide +kernel
/-- calibration error. -/
theorem past_after_reliability_insideOf : Prints (reliability (score insideOf (past.filter afterCutoff))) "0.018" := by rw [score_out inside_out]; decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_after_spiegelhalter_insideOf : PValuePrints (spiegelhalter2 (score insideOf (past.filter afterCutoff))) "0.013" := by
  rw [score_out inside_out]; exact p_prints (by decide +kernel)
/-- the trials completed from September 2025, raw stated answers: Brier score. -/
theorem past_after_brier_stated : Prints (meanBrier (score stated (past.filter afterCutoff))) "0.226" := by decide +kernel
/-- calibration error. -/
theorem past_after_reliability_stated : Prints (reliability (score stated (past.filter afterCutoff))) "0.015" := by decide +kernel
/-- Spiegelhalter's p-value. -/
theorem past_after_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated (past.filter afterCutoff))) "0.029" := by
  exact p_prints (by decide +kernel)
/-- inside Organum minus raw. -/
theorem past_after_difference :
    Prints (meanBrier (score insideOf (past.filter afterCutoff)) - meanBrier (score stated (past.filter afterCutoff))) "+0.019" := by
  rw [score_out inside_out]; decide +kernel

end Organum.Results
