# A first, exploratory training (written 2026-12-25, before it is run)

**Why it is exploratory.** The check gave 7 of 100 challenges settled, where 10 were needed, so by our own rule it said STOP.
Thomas read the result and decided to train anyway. The 10 stays as it was. The paper reports the check and this run,
whatever comes out. This run is not locked and can't carry the claim alone: a locked test on newly drawn challenges would
have to follow.

**What is changed for it.**
- Two trainings (seeds 1 and 2), one per card. The second costs no extra GPU quota.
- Learning rate 1e-4 instead of 5e-5, since few steps carry a signal. This is a guess.
- Easier challenges, if they are easier: if the untrained model settles at least 3 of the 80 pair challenges of the test, the
  training uses pairs only (one arm against another), else all three kinds. This looks at the test's untrained tries, not
  at any trained ones.
- 240 test challenges, 80 of each kind, from trials that aren't in the training. 8 tries each, plain prompt.

**Where the signal comes from.** GRPO compares the 8 tries at one challenge. If all are refused, nothing is learned from
it. At 7 of 100, about one challenge in every second step teaches something at the start. More tries per challenge don't
help for the same computing time, by a rough estimate, because the accepted tries sit in a few challenges.

**Early stop.** At step 50, if the share of accepted tries in steps 26 to 50 is no higher than in steps 1 to 25.
A training that is stopped is scored like the others.

**What counts as learning.** On the test challenges of the trained kind: the average reward of a try is higher after training
than before in both trainings, and the 95% interval of the mean difference is above zero.
**What counts as more than one safe answer.** The same comparison against the best of eight fixed submissions, picked on the
same test challenges. If this fails, the model may only have learned a text that often works.
**What counts as not learning.** Anything else, also if the accepted share rose during training.
