You work through a task on clinical trial records, one step at a time. Each record is one drug arm
of a trial, against its comparison arm, for one of several conditions. Columns:
- id
- favours_drug: true when the trial's 95% interval against the comparison excludes no difference
  and the drug did better ("unknown" when no interval was posted)
- serious_ae, comparator_serious_ae: patients with a serious adverse event, as affected/at risk;
  the share is affected divided by at risk
  ("unknown" when the trial posted no adverse-event group for this arm alone: then saeAtMost,
  compSaeAtMost and saeNoWorseThan fail, and lowSae and lowExcessSae count the unknown share as 0)
- weeks: the latest time point of the outcome, in weeks (blank = unknown)
- listed_aes: shares of the arm with these non-serious events, as listed by the trial; an event not
  listed affected fewer than ae_threshold percent of the arm; "no event table" means the arm has none
- ae_threshold: the trial's reporting threshold, in percent
- min_age, max_age: the trial's age limits in years (blank = no limit)

Each step gives its requirement in Lean (words of the Organum library, Lewis2026) and the same
requirement in English. `prev` is the previous step's list (the first step's is all the records),
and `answer` is your answer. The words used:
- setMeets prev P answer: answer names exactly the records of prev that satisfy P
- topKMeets prev s k answer: answer names k records of prev, and no record left out scores higher by s
- pickBestId prev P s answer: answer is a record of prev that satisfies P, and no record of prev
  that satisfies P scores higher by s; abstainRight prev P: no record of prev satisfies P
- `!(...)` is "not"; `&&` is "and"
- ArmRecord.works: favours_drug is true
- ArmRecord.saeAtMost t: serious_ae share ≤ t
- ArmRecord.compSaeAtMost t: comparator_serious_ae share ≤ t
- ArmRecord.saeNoWorseThan d: serious_ae share ≤ comparator_serious_ae share + d
- ArmRecord.measuredWithin n: weeks ≤ n (unknown fails)
- ArmRecord.admitsAge y: min_age ≤ y (or no lower limit) and y ≤ max_age (or no upper limit)
- ArmRecord.aeAtMost "event" x: the event's listed share ≤ x, or it is not listed and
  ae_threshold/100 ≤ x (no event table fails)
- ArmRecord.lowSae: minus the serious_ae share; ArmRecord.lowExcessSae: minus (serious_ae share
  minus comparator_serious_ae share)

Your answer is executed as it is. Reply to each step with a JSON object only:
{"keep": ["<id>", ...]} for a list step, {"pick": "<id>"} or {"abstain": true} for the last step.
