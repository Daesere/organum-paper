# Result of the second exploratory training (Kaggle Version 4, 2026-12-26, commit 9d5a30b): NO SUCCESS

Copied from the `summary.json` that Thomas sent. 200 test challenges, 8 tries each.

| | Before | Training 1 | Training 2 |
| --- | --- | --- | --- |
| Average reward of a try | 0.0247 | 0.0780 | 0.0607 |
| Tries accepted | 4.6% | 17.1% | 10.0% |
| Challenges settled in 8 tries | 15.5% (10% needed) | 32.5% | 10.0% |
| Exact changes proved | 0 | 0 | 0 |
| Different claims among the accepted | 8 | 79 | 2 |
| Steps done | | 179 (time limit, 9.0 h) | 200 (7.1 h) |

- **1. Against before:** +0.045, 95% interval 0.031 to 0.060, both trainings higher. Holds.
- **2. Against the best fixed answer** (`Between 21 40`, 0.11): -0.041, interval -0.075 to -0.007, both trainings lower. Fails.
- By `SECOND-RUN.md`, only 1 holding means: the model learned to write acceptable proofs, not to read the table.
- **Training 2** ended on one answer: 159 of its 160 accepted tries are `Between 75 125`, which is true for 20 of the 200 challenges.
- **Training 1** varies its numbers, mostly 25 to 35 and 60 to 75. The variety is no sign of reading: always answering
  `Between 35 70` would earn 0.087, and always copying the prompt's example, `Between 40 75`, 0.082. Both are more than it earned.
- Before training, 67 of the 74 accepted tries are the prompt's example.

## After the fact: the numbers don't fit their own table

This check was thought of after the result (`posthoc.py`, on the saved tries in `second-tries/`). The 8 tries of each challenge
are given to another challenge at random, 10,000 times. The claims are judged by arithmetic, whether or not the proof was accepted.

| | On their own table | On another table, average | Shuffles that do as well or better |
| --- | --- | --- | --- |
| Before | 0.038 | 0.035 | 12% |
| Training 1 | 0.081 | 0.086 | 93% |
| Training 2 | 0.061 | 0.061 | 89% |

So there is no sign that training 1's varied numbers come from the table. Before training, 624 of the 746 readable claims were the
prompt's example. After training 2, 1,594 of 1,600 are `Between 75 125`.

## Decision

Thomas, 2026-12-26: the training runs don't go in the paper. "We failed at RL but that doesn't mean no setup works." Later that
day Thomas chose to look a bit further (`SETUPS.md`). This folder keeps the record of all of them, with the failed check.
