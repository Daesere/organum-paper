# Result of the third exploratory training (Kaggle, 2026-12-27): SUCCESS, by the rule in `THIRD-RUN.md`

From `third-tries/summary.json`, the file that Thomas sent. 200 test challenges, 4 tries each. **Not yet recounted from the tries themselves.**

| | Before | Training 1 | Training 2 |
| --- | --- | --- | --- |
| Tries that prove the exact change | 78 of 800 (9.75%) | 782 of 800 (97.75%) | 791 of 800 (98.9%) |
| Average reward of a try | 0.099 | 0.978 | 0.990 |
| Tries accepted by Lean | 10.9% | 97.9% | 99.1% |
| Different claims among the accepted | 60 | 116 | 117 |
| Replies without a complete theorem | 31.4% | 0.5% | 0.1% |
| Steps done, until the time limit | | 73 (6.8 h) | 89 (6.8 h) |

- **Against before:** +0.885, 95% interval 0.862 to 0.906, both trainings higher. Holds.
- **Against the best fixed answer** (`Between 41 50`, 0.057): +0.927, interval 0.903 to 0.948, both higher. Holds.
- **Way of asking:** "work", the one with the least help. The prompt asks for the numbers to be worked out first. Its example shows a
  finished claim and proof, and not the arithmetic.

This run was exploratory. Its rule for success was written before it was run. It follows two trainings whose models did not learn to
use the table (`RESULT-1.md`, `RESULT-2.md`) and two checks without training that said STOP (the first check, and check 1 in `SETUPS.md`).

## What a sceptic would ask

**Was the entry rule applied as written?** Yes. The first way of asking whose average reward lies between 0.10 and 0.80 is used.
"Work" had 0.109 on 48 practice challenges, 192 tries. That is a narrow pass: on the test, the same untrained model earned 0.099. Had it missed,
the rule would have chosen "worked" (0.219), so a training would have followed either way, but with the arithmetic shown.

**Are the test challenges new?** The trials are: 52 in the test, 100 in the training, none in both. The arithmetic mostly isn't. Only the
two differences matter for the answer, and 167 of the 200 test challenges have the same two differences as some challenge in the
training's pool of 3,000. The answer itself occurs in the pool for 193.

**So could the model have learned a table of answers?** Not as the main explanation. The trainings were given at most 584 and 712 different
challenges of the 3,000. `unseen.py` finds which ones they can have been. The summary doesn't say which tries failed, so below **all**
failures are counted against each row; the real shares are the same or higher.

| Test challenges where | Training 1, exact in at least | Training 2, exact in at least |
| --- | --- | --- |
| the two differences were not in the training | 282 of 300 (94.0%), 75 challenges | 283 of 292 (96.9%), 73 challenges |
| the answer was not in the training | 90 of 108 (83.3%), 27 challenges | 83 of 92 (90.2%), 23 challenges |
| the division has a remainder | 330 of 348 (94.8%), 87 challenges | 339 of 348 (97.4%), 87 challenges |

Which challenges were given is worked out, not read from a log: each level's list is shuffled with the training's seed, new challenges are taken
from its end in order, and the summary says how many tries each level got. Repeats are counted as new, and 16 are added per level, so the list
can only be too long. Without this step, counting all 3,000 as seen, 33 test challenges have new differences, and the bounds are 114 of 132 (86%)
and 123 of 132 (93%). `tries.jsonl` will settle it.

All are within the range of numbers seen in training. Nothing was tested outside it. This check was thought of after the result.

**Can the reward be earned without solving the challenge?** We found no way. We write the statement, the model's text is only the proof below
it, and Lean refuses false claims. The full reward needs hi = lo + 1, which is true at one place only. The best fixed answer earns 0.057.
22 ways to cheat were refused before the run (`test_check.py`). The models' numbers earn 0.98 and 0.99 on their own table and 0.012 on another one.

**Was the untrained model just badly asked?** Partly, and this is the strongest objection.
- It already knew the method. Its accepted replies set up the inequality and divide, as the trained ones do.
- 31% of its replies had no complete theorem within 1,000 tokens. Even if all of these had been right, it would have been exact in
  41% of the tries at most.
- With the first words of the arithmetic written for it, the same untrained model was exact in 43% of tries (48 practice challenges, not the
  test). So the training did more than better asking did, in the ways we tried.

**Does it need Lean?** The run doesn't show that. The answer is one division, and a short program finds it. A training with
that program's answers as the reward was not run, and might do as well. What is true is that the reward was computed without
the right answer: Lean checked the claim, and the claim's own numbers set the reward. The right answer was only used for the scoring. The practice
pairs were drawn so that an exact change exists.

## What it supports

- A small open model (Qwen3-1.7B), with Lean's check as its only reward, came to prove the right number reliably on challenges from unseen
  trials, on free hardware, in two trainings out of two.
- It learned to carry out a method it already had, reliably and to the end. It did not have to be shown the arithmetic.

## What it doesn't support

- That the model learned a new method, or to reason about data in general. This is one kind of challenge, with one step of arithmetic.
- That Lean's reward is better than another reward, or that it is needed.
- That levels, matchmaker, steep reward, model or longer limit made the difference. They were changed together.
- Anything about harder challenges, other kinds, other models, or what the model got worse at.

## Before it is used anywhere

1. **Recount from every try**, with Lean again, on another machine. Files needed: `before.jsonl`, and `after.jsonl` and `tries.jsonl` of both trainings.
   `tries.jsonl` also shows which challenges were really given, so the bounds above become exact counts.
2. **Not planned, only described:** the saved adapters could be tried on challenges with larger numbers than in training, and on a different
   kind of claim. A training with the program's answer as the reward would show whether Lean's check costs anything as a signal. Each needs a new run.

## Draft for the paper (not used; whether it goes in is Thomas's decision)

> In an exploratory test, we trained a small open model (Qwen3-1.7B) with Lean's check as its only reward. Asked for the exact weight
> at which one trial arm stops doing more harm than another, it proved the right one in 10% of tries before training, and in 98% and 99% after
> two separate trainings, on 200 comparisons from trials not used in training. The rule for success was written before this run, but
> the run followed two trainings that failed and two checks that stopped, and it covers one model and one narrow kind of
> challenge, whose answer a short program can also compute.
