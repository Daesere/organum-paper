# FIG2A-REAL (locked 2026-12-21, commit 50e0467)

185 test trials (results first posted 2026-07-01 to 2026-12-18), all used; 6,988 earlier trials.
Outcome: the first primary outcome's two-group, two-sided 95% CI excludes the null. 101 of the 185
(0.546) did. No pass/fail threshold; reported as it came out. No deviations from the lock.

| Arm | Brier |
|---|---|
| Organum base rate (`baseRate`, 185 kernel-checked certificates) | 0.2405 |
| Registry regression | 0.2104 |
| Model's stated confidence (anonymised record) | 0.0904 |
| (constant 0.5, for scale) | 0.25 |

- Organum minus registry: +0.030 (95% paired bootstrap +0.008 to +0.054; permutation p = 0.012).
- Organum minus stated: +0.150 (95% +0.113 to +0.187; p < 0.001).
- The model said it recognised 118 of 185 trials. Recognised: stated 0.063, Organum 0.233,
  registry 0.207. Not recognised (67): stated 0.138, Organum 0.254, registry 0.216.
- Conformal 90% sets (Organum arm, 180 calibration trials): coverage 0.897; 59% of sets hold
  both labels.
- Reliability (5 equal-mass bins, mean prediction -> observed): Organum 0.18->0.32, 0.40->0.46,
  0.55->0.62, 0.63->0.49, 0.81->0.84; registry 0.26->0.27, 0.41->0.46, 0.54->0.49, 0.62->0.70,
  0.74->0.81; stated 0.12->0.11, 0.23->0.11, 0.53->0.54, 0.87->0.97, 0.96->1.00.
- Cost: stated arm $8.68 (subscription, imputed at API prices), CLI 2.1.353; the two other arms
  cost nothing. Lean check of the 185 certificates: 88 s, axioms propext, Classical.choice,
  Quot.sound.

Reading: Organum's base rate is checkable and traceable to recorded trials, but on this frame it
is less accurate than both baselines. The stated arm's advantage is partly memory: the model
recognised most trials even anonymised, and most test trials finished before its cut-off. It
still led on the trials it did not recognise, where recall cannot be ruled out either.
