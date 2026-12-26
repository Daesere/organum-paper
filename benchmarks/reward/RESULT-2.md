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

Whether training 1's numbers fit their own table better than another one can be checked with `posthoc.py`, once the saved tries
are here. That check was thought of after the result and can't change it.
