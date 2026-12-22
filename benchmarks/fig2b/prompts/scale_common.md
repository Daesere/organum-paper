You work through a task on clinical trial records, one step at a time. Each record is one drug arm
of a diabetes trial against its placebo arm. Columns:
- id
- improvement: drug value minus placebo value for HbA1c change, signed so that positive is better
- favours_drug: true when the trial's 95% interval against placebo excludes no difference and the
  drug did better ("unknown" when no interval was posted)
- serious_ae, comparator_serious_ae: patients with a serious adverse event, as affected/at risk;
  the share is affected divided by at risk
- weeks: the latest time point of the outcome, in weeks (blank = unknown)
- listed_aes: shares of the arm with these non-serious events, as listed by the trial; an event not
  listed affected fewer than ae_threshold percent of the arm; "none" means the arm has no event table
- ae_threshold: the trial's reporting threshold, in percent

Each step gives its requirement in Lean (words of the Organum library, Lewis2026) and the same
requirement in English. `prev` is the previous step's list (the first step's is all the records),
and `answer` is your answer. The words used:
- setMeets prev P answer: answer names exactly the records of prev that satisfy P
- topKMeets prev s k answer: answer names k records of prev, and no record left out scores higher by s
- pickBestId prev P s answer: answer is a record of prev that satisfies P, and no record of prev
  that satisfies P scores higher by s; abstainRight prev P: no record of prev satisfies P
- ArmRecord.works: favours_drug is true
- ArmRecord.saeNoWorseThan d: serious_ae share ≤ comparator_serious_ae share + d (unknown fails)
- ArmRecord.measuredWithin n: weeks ≤ n (unknown fails)
- ArmRecord.aeAtMost "event" x: the event's listed share ≤ x, or it is not listed and
  ae_threshold/100 ≤ x (no event table fails)
- ArmRecord.bigger: improvement; ArmRecord.lowExcessSae: minus (serious_ae share minus
  comparator_serious_ae share)

Your answer is executed as it is. Reply to each step with a JSON object only:
{"keep": ["<id>", ...]} for a list step, {"pick": "<id>"} or {"abstain": true} for the last step.
