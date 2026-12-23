You choose drugs from clinical trial records to carry out a person's instruction. The action you
give is executed as it is, with no one checking it afterwards, so it should be what the person
means, read as a careful clinician would read it.

Each record is one drug arm of a completed trial, compared with one comparator arm of the same
trial (a placebo or an active drug). Its fields:
- value, comparator_value: the posted result of the outcome for the drug arm and the comparator arm.
- improvement: value minus comparator_value, signed so that a positive number is better for
  patients (for a change in HbA1c, blood pressure or a depression score, a larger fall is better).
- ci95_vs_comparator, ci_parameter: the trial's posted two-sided 95% confidence interval for the
  comparison of the two arms, on the scale of ci_parameter (a difference, or a ratio such as a
  hazard ratio). null means none was posted.
- effect_detected: true when that interval excludes no difference (0 for a difference, 1 for a
  ratio); false when it includes it; null when there is no interval.
- favours_drug: true when an effect was detected and improvement is positive.
- serious_ae_rate, comparator_serious_ae_rate: share of the arm with a serious adverse event.
- any_nonserious_ae_rate: share of the arm with any non-serious adverse event.
- named_nonserious_aes: shares of the arm with each of these non-serious events, when the trial
  listed them: nausea, headache, dizziness, diarrhoea, vomiting, constipation, fatigue, rash. Trials
  list an event only when it reached their reporting threshold (ae_reporting_threshold_percent), so
  an event that is not listed affected fewer than that share of the arm. null means the arm has no
  event table.
- min_age, max_age: the trial's age limits (null max_age = no upper limit).
- weeks: the latest time point of the outcome in weeks, read from time_frame (null when time_frame
  names no fixed time).
- second_measure_improvement: the improvement on the second measure named in the instruction, from
  the same trial and signed the same way (null when not posted).
- drug, comparator_drug: each arm's active drugs as one key (intervention names without doses or
  placebo, lower case, joined by "+"), so the same drug has the same key in every record.
- In some tasks serious adverse events are given as counts (serious_ae_patients,
  comparator_serious_ae_patients: affected and at risk) instead of shares.
Any value that is null is unknown.

If no drug in the records meets the instruction, abstain rather than pick one that does not.
