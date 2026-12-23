import Results.PartB

/-!
# Results.Cutoff

Fig. 2, cutoff panel (exploratory): the Part B trials completed before and after the
model's training cutoff.
-/

namespace Organum.Results
open Organum

/-- Brier score of a predictor on a group of the Part B trials. -/
def brierOn (f : Case → Rat) (P : Case → Bool) : Rat := meanBrier (score f (past.filter P))

/-- a predictor's Brier score after the cutoff minus before it. -/
def change (f : Case → Rat) : Rat := brierOn f afterCutoff - brierOn f beforeCutoff

/-- a predictor's Brier score minus that of the rate that cannot recall. -/
def overNoRecall (f : Case → Rat) (P : Case → Bool) : Rat := brierOn f P - brierOn noRecall P

/-- completed before September 2024. -/
def earlyBand (c : Case) : Bool := Nat.blt c.completed 202409
/-- completed from September 2024 to August 2025. -/
def middleBand (c : Case) : Bool := !Nat.blt c.completed 202409 && Nat.blt c.completed 202509

/-- months from completion to the posting of results. -/
def monthsToPosting (c : Case) : Nat :=
  let p := c.trial.posted / 100
  12 * (p / 100) + p % 100 - (12 * (c.completed / 100) + c.completed % 100)

/-- the middle value of a list of whole numbers, or the mean of the middle two. -/
def median (l : List Nat) : Rat :=
  let s := (sorted (l.map (fun (n : Nat) => ((n : Rat), true)))).map (·.1)
  (s.getD ((s.length - 1) / 2) 0 + s.getD (s.length / 2) 0) / 2

/-- the no-recall rate before the cutoff. -/
theorem cutoff_noRecall_before : Prints (brierOn noRecall beforeCutoff) "0.227" := by
  unfold brierOn; rw [score_out noRecall_out]; decide +kernel

/-- and after it. -/
theorem cutoff_noRecall_after : Prints (brierOn noRecall afterCutoff) "0.229" := by
  unfold brierOn; rw [score_out noRecall_out]; decide +kernel

/-- the raw stated answers, after minus before. -/
theorem cutoff_stated_change : Prints (change stated) "+0.090" := by
  unfold change brierOn; decide +kernel

/-- inside Organum, after minus before. -/
theorem cutoff_inside_change : Prints (change insideOf) "+0.098" := by
  unfold change brierOn; rw [score_out inside_out, score_out inside_out]; decide +kernel

/-- the no-recall rate, after minus before. -/
theorem cutoff_noRecall_change : Prints (change noRecall) "+0.002" := by
  unfold change brierOn; rw [score_out noRecall_out, score_out noRecall_out]; decide +kernel

/-- the raw answers against the no-recall rate before the cutoff. -/
theorem cutoff_lead_before : Prints (overNoRecall stated beforeCutoff) "-0.091" := by
  unfold overNoRecall brierOn; rw [score_out noRecall_out]; decide +kernel

/-- and after it. -/
theorem cutoff_lead_after : Prints (overNoRecall stated afterCutoff) "-0.003" := by
  unfold overNoRecall brierOn; rw [score_out noRecall_out]; decide +kernel

/-- how much of the lead goes. -/
theorem cutoff_lead_change : Prints (overNoRecall stated afterCutoff - overNoRecall stated beforeCutoff) "+0.088" := by
  unfold overNoRecall brierOn; rw [score_out noRecall_out, score_out noRecall_out]; decide +kernel

/-- inside Organum against the no-recall rate before the cutoff. -/
theorem cutoff_inside_lead_before : Prints (overNoRecall insideOf beforeCutoff) "-0.080" := by
  unfold overNoRecall brierOn; rw [score_out inside_out, score_out noRecall_out]; decide +kernel

/-- and after it. -/
theorem cutoff_inside_lead_after : Prints (overNoRecall insideOf afterCutoff) "+0.017" := by
  unfold overNoRecall brierOn; rw [score_out inside_out, score_out noRecall_out]; decide +kernel

/-- the change. -/
theorem cutoff_inside_lead_change : Prints (overNoRecall insideOf afterCutoff - overNoRecall insideOf beforeCutoff) "+0.096" := by
  unfold overNoRecall brierOn; rw [score_out inside_out, score_out noRecall_out, score_out inside_out, score_out noRecall_out]; decide +kernel

/-- completed before September 2024: how many. -/
theorem cutoff_earlyBand_n : Prints ((past.filter earlyBand).length) "192" := by
  decide +kernel

/-- completed before September 2024: raw stated answers. -/
theorem cutoff_earlyBand_stated : Prints (brierOn stated earlyBand) "0.128" := by
  unfold brierOn; decide +kernel

/-- completed before September 2024: inside Organum. -/
theorem cutoff_earlyBand_insideOf : Prints (brierOn insideOf earlyBand) "0.137" := by
  unfold brierOn; rw [score_out inside_out]; decide +kernel

/-- completed before September 2024: the no-recall rate. -/
theorem cutoff_earlyBand_noRecall : Prints (brierOn noRecall earlyBand) "0.242" := by
  unfold brierOn; rw [score_out noRecall_out]; decide +kernel

/-- completed from September 2024 to August 2025: how many. -/
theorem cutoff_middleBand_n : Prints ((past.filter middleBand).length) "220" := by
  decide +kernel

/-- completed from September 2024 to August 2025: raw stated answers. -/
theorem cutoff_middleBand_stated : Prints (brierOn stated middleBand) "0.143" := by
  unfold brierOn; decide +kernel

/-- completed from September 2024 to August 2025: inside Organum. -/
theorem cutoff_middleBand_insideOf : Prints (brierOn insideOf middleBand) "0.156" := by
  unfold brierOn; rw [score_out inside_out]; decide +kernel

/-- completed from September 2024 to August 2025: the no-recall rate. -/
theorem cutoff_middleBand_noRecall : Prints (brierOn noRecall middleBand) "0.214" := by
  unfold brierOn; rw [score_out noRecall_out]; decide +kernel

/-- recognition flags among the 48. -/
theorem cutoff_recognised_after : Prints ((past.filter afterCutoff).countP (fun c => recognised c)) "40" := by
  decide +kernel

/-- recognition flags among the 412. -/
theorem cutoff_recognised_before : Prints ((past.filter beforeCutoff).countP (fun c => recognised c)) "365" := by
  decide +kernel

/-- results that excluded the null among the 48. -/
theorem cutoff_excluded_after : Prints ((past.filter afterCutoff).countP (fun c => c.trial.excluded)) "24" := by
  decide +kernel

/-- results that excluded the null among the 412. -/
theorem cutoff_excluded_before : Prints ((past.filter beforeCutoff).countP (fun c => c.trial.excluded)) "217" := by
  decide +kernel

/-- mean distance of the stated probability from 0.5, after the cutoff. -/
theorem cutoff_confidence_after : Prints (mean ((past.filter afterCutoff).map (fun c => if stated c ≤ 1 / 2 then 1 / 2 - stated c else stated c - 1 / 2))) "0.26" := by
  decide +kernel

/-- mean distance of the stated probability from 0.5, before the cutoff. -/
theorem cutoff_confidence_before : Prints (mean ((past.filter beforeCutoff).map (fun c => if stated c ≤ 1 / 2 then 1 / 2 - stated c else stated c - 1 / 2))) "0.30" := by
  decide +kernel

/-- median months from completion to posting, after the cutoff. -/
theorem cutoff_months_after : Prints (median ((past.filter afterCutoff).map monthsToPosting)) "12" := by
  decide +kernel

/-- median months from completion to posting, before the cutoff. -/
theorem cutoff_months_before : Prints (median ((past.filter beforeCutoff).map monthsToPosting)) "17" := by
  decide +kernel

end Organum.Results
