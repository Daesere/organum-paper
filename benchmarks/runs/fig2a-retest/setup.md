# FIG2A-RETEST setup (committed before the 185 test trials are analysed)

Asked by Thoma on 2026-12-22: Organum's rate should carry its uncertainty, and the test should
show whether the predictions get better as that uncertainty shrinks. This is exploratory. The
locked Fig. 2(a) result stands as reported, and the 185 test outcomes have already been seen.

- Predictor: `Lewis2026.shrunkRate` with M = 50, plus its stated width `WidthWithin` (normal
  95% half-width on n + M trials, n = similar earlier trials). M was chosen by Brier on windows
  2023-07 to 2025-06 (794 trials, each predicted from trials posted before it; `retest_choose_m.py`).
  Brier was flat for M from 35 to 75.
- Width groups: cut points 0.067 and 0.105 (tertiles over the same 794 trials), giving narrow,
  middle and wide groups (`fig2a/retest_setup.json`).
- Main measure per group: the calibration slope, b in logit P(y) = a + b logit(p), where 1 means
  the spread is right and below 1 means the predictions are too extreme, with a 95% bootstrap
  interval. Also per group: count, mean prediction, observed rate (Wilson), and their gap.
  Per-trial Brier is reported but is not the measure here.
- Small-group check: the same measures for the locked base rate and the shrunk rate, grouped by
  similar-group size (n < 30, 30-99, >= 100).
- Runs: `pre` covers windows 2025-07 to 2026-06 (380 earlier trials, not used to choose M or the
  cut points; `pre.json`, already run). `test` covers the 185 test trials (`test.json`, to run
  after this commit). The two are reported separately.
- Lean: `Fig2aRetest.lean` has 185 certificates (rate, similar count, width) and checks in 6.5
  minutes using the standard axioms. It reads registry fields only.
