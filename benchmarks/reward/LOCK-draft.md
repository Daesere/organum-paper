# Training on open challenges: lock (DRAFT, never locked; closed on 2026-12-26)

Open: **prompt** (plain, or with two finished examples), **steps** (100 or fewer), the exact version of the model, and
`longest_part_hours`.

**The sentence for the paper** (approved by Thomas, 2026-12-26): "A requirement that can be stated and checked is both a
safety condition and a training signal. Organum makes the same object serve as both." That it is a safety condition follows
from Part 1 of the main claim. This test only asks whether a model learns from the signal in practice, for one model and one
kind of challenge. It doesn't show that the trained model wants what we want, only that it passes the check more often.

**Check (throwaway challenges, `throwaway/`).** The untrained model gets 8 tries at each of 100 challenges with each prompt.
The plain prompt is used if at least 10 are settled, else the one with examples by the same rule, else the test stops. It
also stops if the average reward of a try is above 0.7. If the three trainings and the tries need more than 25 hours, the
trainings are shortened equally; under 50 steps the test stops. Nothing else is changed after the check. If it fails for a
technical reason (memory, a version clash), the fix is written here before it is run again.

**Challenges.** `challenges.py train 800 reward-real-1` and `challenges.py test 300 reward-real-1`, drawn only after the
lock. No trial is in both. Nobody works out which claims are true before the test is over.

**Reward.** Only Lean's (`lean_check.py`): 0 if nothing is proved, 1 for a proof that no k works, 10/(10+k) for a proof of
the claim from k up. No reward for form or length.

**Trainings.** `settings.json`: GRPO, 8 challenges a step, 8 tries each, seeds 1, 2, 3. The last step's model is used, never
a better one from the middle. A training that stops for a technical reason starts again from the beginning with its seed.

**Scored once** (`score.py`), on 8 tries at each of the 300 test challenges, before and after each training:
1. Main: the average reward of a try, after against before. "Better" = higher in all three trainings, and the 95% interval
   of the mean difference is above zero.
2. The same, against the best of eight fixed submissions that never look at the challenge (`fixed.py`). The best one is picked
   on the test challenges themselves, which favours it.
3. The share settled in 8 tries, and the share of accepted tries with the strongest true claim, which `solve.py` works out
   only here. The share settled is no evidence alone: the eight fixed submissions together settle nearly everything.

**Reported whatever comes out**, with the reading of each result fixed in the design's table.
**Not claimed:** that the challenges are hard (`solve.py` settles them), that the model got better at Lean in general, or that
this holds for other models or kinds of challenge.

**First check (2026-12-25, Kaggle, commit 9a90736): STOP.** Of 100 throwaway challenges, 7 were settled in 8 tries with the
plain prompt (1.4% of tries accepted, average reward 0.005) and 7 with the examples (1.0%, 0.010). 10 were needed. The paper
reports this check, whatever is done next.
