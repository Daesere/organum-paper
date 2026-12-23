import Results.PartAScores -- not used: keeps the two largest files (7 and 8 GB) from being built at once
import Results.Groups
import Results.Raw.Trials1
import Results.Raw.Trials2
import Results.Raw.Trials3
import Results.Raw.Trials4
import Results.Raw.Trials5
import Results.Raw.Replies
import Results.Raw.Predictions

/-!
# Results.Locked

Fig. 2, the locked test: Organum's base rate, the registry regression and the
model's stated confidence on the 185 trials with results first posted from
1 July 2026.
-/

namespace Organum.Results
open Organum

/-- the trials posted before July 2023, in order of half-year. -/
def to2023 : List (List Trial) :=
  [trials0.value, trials1.value, trials2.value, trials3.value, trials4.value, trials5.value, trials6.value,
   trials7.value, trials8.value, trials9.value, trials10.value, trials11.value, trials12.value,
   trials13.value, trials14.value, trials15.value, trials16.value, trials17.value, trials18.value,
   trials19.value, trials20.value, trials21.value, trials22.value, trials23.value]

/-- the trials posted before September 2025. -/
def beforeSep2025 : List Trial := to2023.flatten ++ trials24.value ++ trials25.value
/-- the trials posted before January 2026. -/
def before2026 : List Trial := beforeSep2025 ++ trials26.value
/-- the earlier trials: posted before July 2026. -/
def earlier : List Trial := before2026 ++ trials27.value

/-- the 185 test trials with what was recorded about them. -/
def locked : List Case :=
  ((trials28.value.zip statedLocked.value).zip (registryLocked.value.zip foldsLocked.value)).map
    (fun x => ⟨x.1.1, x.1.2, x.2.1, 0, x.2.2⟩)

/-- every reply stands beside its own trial, and none is left over. -/
theorem locked_aligned : locked.all (fun c => c.trial.nct == c.reply.nct) = true ∧
    locked.length = trials28.value.length ∧ statedLocked.value.length = trials28.value.length := by decide +kernel

/-- Organum's likelihood in the locked test: the base rate among earlier similar trials. -/
def baseRateOf (c : Case) : Rat := baseRate (earlier.map Trial.record) c.trial.fields
/-- the corrected rate: shrunk toward the parent frame (M = 50). -/
def shrunkRateOf (c : Case) : Rat := rate earlier c.trial

theorem earlier_coded : earlier.all Trial.coded = true := by decide +kernel
theorem earlier_few : ([] : List Trial).length + earlier.length < 65536 := by decide +kernel
theorem locked_coded : locked.all (fun c => c.trial.coded) = true := by decide +kernel

/-- the counts over all earlier trials. -/
def earlierCounts : Counts := Counts.addAll earlier .zero
theorem earlierCounts_of : earlierCounts.Of earlier := by
  simpa [earlierCounts] using of_addAll earlier of_zero earlier_few

theorem base_out : locked.map baseRateOf = baseLockedOut := by
  have : locked.map baseRateOf = earlierCounts.forced (fun k => locked.map (fun c => k.base c.trial)) := by
    rw [Counts.forced_eq]
    apply List.map_congr_left
    intro c hc
    exact (base_eq earlierCounts_of (by simpa using earlier_few) earlier_coded _ (List.all_eq_true.mp locked_coded c hc)).symm
  rw [this]; decide +kernel

theorem shrunk_out : locked.map shrunkRateOf = shrunkLockedOut := by
  have : locked.map shrunkRateOf = earlierCounts.forced (fun k => locked.map (fun c => (k.frac c.trial).pair.1)) := by
    rw [Counts.forced_eq]
    apply List.map_congr_left
    intro c hc
    rw [(frac_eq _ _).2]
    exact (fast_eq earlierCounts_of (by simpa using earlier_few) earlier_coded _ (List.all_eq_true.mp locked_coded c hc)).symm
  rw [this]; decide +kernel

/-! ## The printed numbers -/

/-- earlier trials. -/
theorem earlier_n : Prints earlier.length "6,988" := by decide +kernel
/-- test trials. -/
theorem locked_n : Prints locked.length "185" := by decide +kernel

/-- Brier score of the base rate. -/
theorem locked_brier_base : Prints (meanBrier (score baseRateOf locked)) "0.241" := by
  rw [score_all base_out]; decide +kernel
/-- Brier score of the registry regression. -/
theorem locked_brier_registry : Prints (meanBrier (score registry locked)) "0.210" := by decide +kernel
/-- Brier score of the stated confidence. -/
theorem locked_brier_stated : Prints (meanBrier (score stated locked)) "0.090" := by decide +kernel
/-- always answering 0.5. -/
theorem locked_brier_half : Prints (meanBrier (score (fun _ => 1 / 2) locked)) "0.25" := by decide +kernel
/-- the base rate is worse than the regression by this much. -/
theorem locked_brier_gap_registry :
    Prints (meanBrier (score baseRateOf locked) - meanBrier (score registry locked)) "0.030" := by
  rw [score_all base_out]; decide +kernel
/-- and worse than the stated confidence by this much. -/
theorem locked_brier_gap_stated :
    Prints (meanBrier (score baseRateOf locked) - meanBrier (score stated locked)) "0.150" := by
  rw [score_all base_out]; decide +kernel

/-- the mean prediction in bin j of five. -/
def binMean (l : Scored) (j : Nat) : Rat := meanPrediction ((fifths l).getD j [])
/-- the observed rate in bin j of five. -/
def binObserved (l : Scored) (j : Nat) : Rat := observed ((fifths l).getD j [])

/-- the lowest bin: what the base rate predicted. -/
theorem locked_bin1_mean : Prints (binMean (score baseRateOf locked) 0) "0.18" := by
  rw [score_all base_out]; decide +kernel
/-- the lowest bin: what happened. -/
theorem locked_bin1_observed : Prints (binObserved (score baseRateOf locked) 0) "0.32" := by
  rw [score_all base_out]; decide +kernel
/-- the fourth bin: what the base rate predicted. -/
theorem locked_bin4_mean : Prints (binMean (score baseRateOf locked) 3) "0.63" := by
  rw [score_all base_out]; decide +kernel
/-- the fourth bin: what happened. -/
theorem locked_bin4_observed : Prints (binObserved (score baseRateOf locked) 3) "0.49" := by
  rw [score_all base_out]; decide +kernel

/-- calibration error of the base rate. -/
theorem locked_reliability_base : Prints (reliability (score baseRateOf locked)) "0.010" := by
  rw [score_all base_out]; decide +kernel
/-- calibration error of the registry regression. -/
theorem locked_reliability_registry : Prints (reliability (score registry locked)) "0.003" := by decide +kernel
/-- calibration error of the stated confidence. -/
theorem locked_reliability_stated : Prints (reliability (score stated locked)) "0.005" := by decide +kernel

/-- Spiegelhalter's test rejects the base rate. -/
theorem locked_spiegelhalter_base : PValueBelow (spiegelhalter2 (score baseRateOf locked)) (1 / 1000) := by
  rw [score_all base_out]; exact p_below (by decide +kernel)
/-- and the stated confidence. -/
theorem locked_spiegelhalter_stated : PValuePrints (spiegelhalter2 (score stated locked)) "0.006" :=
  p_prints (by decide +kernel)
/-- but not the registry regression. -/
theorem locked_spiegelhalter_registry : PValuePrints (spiegelhalter2 (score registry locked)) "0.40" :=
  p_prints (by decide +kernel)

/-- the trials the model said it recognised. -/
theorem locked_recognised : Prints (locked.filter recognised).length "118" := by decide +kernel
/-- the trials it did not. -/
theorem locked_unrecognised : Prints (locked.filter unrecognised).length "67" := by decide +kernel
/-- stated confidence on those 67. -/
theorem locked_brier_stated_67 : Prints (meanBrier (score stated (locked.filter unrecognised))) "0.138" := by
  decide +kernel
/-- the base rate on those 67. -/
theorem locked_brier_base_67 : Prints (meanBrier (score baseRateOf (locked.filter unrecognised))) "0.254" := by
  rw [score_out base_out]; decide +kernel
/-- the registry regression on those 67. -/
theorem locked_brier_registry_67 : Prints (meanBrier (score registry (locked.filter unrecognised))) "0.216" := by
  decide +kernel
/-- Spiegelhalter's test of the stated confidence on those 67. -/
theorem locked_spiegelhalter_stated_67 :
    PValuePrints (spiegelhalter2 (score stated (locked.filter unrecognised))) "0.31" := p_prints (by decide +kernel)
/-- and on the 118 recognised. -/
theorem locked_spiegelhalter_stated_118 :
    PValuePrints (spiegelhalter2 (score stated (locked.filter recognised))) "0.008" := p_prints (by decide +kernel)

/-! ### The corrected rate on the same trials (exploratory) -/

/-- Brier score of the corrected rate. -/
theorem retest_brier : Prints (meanBrier (score shrunkRateOf locked)) "0.220" := by
  rw [score_all shrunk_out]; decide +kernel
/-- its calibration error. -/
theorem retest_reliability : Prints (reliability (score shrunkRateOf locked)) "0.0015" := by
  rw [score_all shrunk_out]; decide +kernel
/-- Spiegelhalter's test of it. -/
theorem retest_spiegelhalter : PValuePrints (spiegelhalter2 (score shrunkRateOf locked)) "0.60" := by
  rw [score_all shrunk_out]; exact p_prints (by decide +kernel)
/-- its sharpness. -/
theorem retest_resolution : Prints (resolution (score shrunkRateOf locked)) "0.026" := by
  rw [score_all shrunk_out]; decide +kernel
/-- the sharpness of the stated confidence. -/
theorem locked_resolution_stated : Prints (resolution (score stated locked)) "0.154" := by decide +kernel
/-- the corrected rate on the 67 unrecognised trials. -/
theorem retest_brier_67 : Prints (meanBrier (score shrunkRateOf (locked.filter unrecognised))) "0.217" := by
  rw [score_out shrunk_out]; decide +kernel

/-! ### Conformal sets -/

/-- the calibration trials: posted from January to June 2026, each predicted by the
    base rate over the trials posted before 2026. -/
def calibration : Scored :=
  trials27.value.map (fun t => (baseRate (before2026.map Trial.record) t.fields, t.excluded))

/-- the counts over the trials posted before 2026. -/
def counts2026 : Counts := Counts.addAll before2026 .zero
theorem counts2026_few : ([] : List Trial).length + before2026.length < 65536 := by decide +kernel
theorem counts2026_of : counts2026.Of before2026 := by
  simpa [counts2026] using of_addAll before2026 of_zero counts2026_few

theorem threshold_eq : threshold calibration = 2 / 3 := by
  have a : before2026.all Trial.coded = true := by decide +kernel
  have b : trials27.value.all Trial.coded = true := by decide +kernel
  have : calibration = counts2026.forced (fun k => trials27.value.map (fun t => (k.base t, t.excluded))) := by
    rw [Counts.forced_eq]
    apply List.map_congr_left
    intro t ht
    rw [base_eq counts2026_of (by simpa using counts2026_few) a _ (List.all_eq_true.mp b t ht)]
  rw [this]; decide +kernel

/-- the share of sets that hold the true answer. -/
theorem locked_coverage :
    Prints ((covered (threshold calibration) (score baseRateOf locked) : Rat) / locked.length) "0.897" := by
  rw [threshold_eq, score_all base_out]; decide +kernel
/-- the share of sets that hold both answers. -/
theorem locked_both : Prints (100 * (bothAnswers (threshold calibration) (score baseRateOf locked) : Rat) / locked.length) "59" := by
  rw [threshold_eq, score_all base_out]; decide +kernel
/-- the sets with one answer. -/
theorem locked_one : Prints (locked.length - bothAnswers (threshold calibration) (score baseRateOf locked) : Rat) "75" := by
  rw [threshold_eq, score_all base_out]; decide +kernel
/-- how many of those are right. -/
theorem locked_one_right : Prints (oneRight (threshold calibration) (score baseRateOf locked)) "56" := by
  rw [threshold_eq, score_all base_out]; decide +kernel

end Organum.Results
