# Fig. 2(a) past-trials test, Part B: Opus 4.6 (scored once, 2026-12-23, by the locked plan)

`past.py opus` (2-fold cross-fit, seed 20261223) -> `opus.json`, `lean/PastOpus.lean` (460 theorems,
checked with `lake env lean`, no errors, standard axioms), then `past.py score` once -> `score.json`.

**Primary (B): Opus 4.6 inside Organum, all 460 trials, Cox recalibration.** Slope 1.03 [0.84, 1.22],
intercept 0.05 [-0.19, 0.29], LR test p = 0.90: no miscalibration detected. Mean prediction 51.8% against
52.4% observed; Spiegelhalter p = 0.93; reliability 0.0002.

| group | n | inside Organum: Brier / REL / Spiegelhalter p | raw stated: Brier / REL / Spiegelhalter p | Brier, inside minus stated |
|---|---|---|---|---|
| all | 460 | 0.157 / 0.0002 / 0.93 | 0.145 / 0.0022 / 0.89 | +0.012 [0.005, 0.020], p 0.0008 |
| recognised | 405 | 0.153 / 0.0007 / 0.91 | 0.147 / 0.0023 / 0.70 | +0.007 [-0.000, 0.014], p 0.07 |
| not recognised | 55 | 0.188 / 0.013 / 0.96 | 0.133 / 0.007 / 0.13 | +0.055 [0.023, 0.086], p 0.0009 |
| completed before Sep 2025 | 412 | 0.147 / 0.0005 / 0.36 | 0.136 / 0.0025 / 0.39 | +0.011 [0.004, 0.019], p 0.002 |
| completed after Sep 2025 | 48 | 0.246 / 0.018 / 0.013 | 0.226 / 0.015 / 0.029 | +0.020 [-0.009, 0.049], p 0.20 |

Reading (secondary, as locked): inside Organum is better calibrated on reliability, but less accurate
than the raw stated answers (higher Brier), most of all on the 55 unrecognised trials. Only 55 trials
were unrecognised and only 48 completed after the model's training cutoff, so those groups are small;
on the 48, both are miscalibrated (Spiegelhalter p 0.013 and 0.029) and Brier is near the base rate.
405 of 460 recognised and 412 of 460 completed before the cutoff mean most answers could rest on
published results; the test cannot separate prediction from recall there. Cost: deviations.md item 2.
