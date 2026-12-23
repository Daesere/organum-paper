# FIG2A-DEV2 (2026-12-22): is there a better Organum setup?

Asked by Thoma after the locked run. Uses only trials whose results were first posted before
2026-07-01; none of the 185 test trials is read. Rolling origin over six half-year windows
(2023-07 to 2026-06; 1,174 scored trials), each predictor fit only on trials posted earlier.
No model calls. Code: `fig2a/dev_setups.py`. The locked result stands as reported.

| Setup | Brier | minus locked (95% bootstrap) |
|---|---|---|
| registry regression (as locked) | 0.2248 | -0.016 (-0.025, -0.006) |
| shrinkage m=50, phase > condition > intervention | 0.2284 | -0.012 (-0.019, -0.005) |
| shrinkage m=20, same chain | 0.2287 | -0.012 (-0.018, -0.005) |
| base rate on phase + condition | 0.2294 | -0.011 (-0.019, -0.003) |
| backoff to coarser frame below 30 similar | 0.2319 | -0.009 (-0.016, -0.001) |
| **base rate, phase + condition + intervention (locked)** | 0.2404 | 0 |
| base rate, all earlier trials | 0.2500 | +0.010 |

Shrinkage: each level's rate is (k + m * parent rate) / (n + m), from all trials to the finest
frame. Other frames tried (phase alone, condition alone, masking, enrolment) are in `setups.json`.

Stated confidence: the 30 saved anonymised replies give 0.082 on the dev window (0.088 on the 12
not recognised). No setup above comes near it, and recalibrating the model's stated probabilities
would need new calls on earlier trials, which the model recalls even more.

Locked run, conformal detail: 110 of 185 sets (59%) held both answers; of the 75 one-answer sets,
56 (0.747) held the true answer.

Recommendation: keep the locked result. The best certifiable change (shrinkage) gains about
0.012 Brier, still behind the regression and far behind stated confidence (0.15 gap), so it
would not change the conclusion. If wanted, it can be added as a Lean word and tested
prospectively on trials posted after 2026-12-18, labelled as a new setup.
