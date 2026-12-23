# FIG2A-RETEST report (exploratory, 2026-12-22)

Setup committed first, at a3b6257 (`setup.md`). The locked Fig. 2(a) result stands as reported.
The 185 test outcomes had already been seen, so the test-trial numbers are exploratory. The
earlier-trial numbers (380 trials, July 2025 to June 2026) were not used to choose anything.

## Small groups made the locked rate too extreme
Calibration slope (1 = right spread, below 1 = too extreme), with 95% bootstrap intervals:

| Similar trials | Locked rate, earlier trials | Locked rate, test trials | Shrunk rate, earlier | Shrunk rate, test |
|---|---|---|---|---|
| under 30 | 0.37 (0.18 to 0.65), n=123 | 0.15 (-0.06 to 0.42), n=57 | 1.05 (0.47 to 1.76) | 1.18 (0.20 to 2.43) |
| 30 to 99 | 0.11 (-0.57 to 0.84), n=89 | 1.05 (-0.35 to 2.94), n=31 | 0.10 (-0.70 to 0.93) | 1.13 (-0.72 to 3.53) |
| 100 or more | 1.19 (0.74 to 1.81), n=168 | 0.96 (0.39 to 1.57), n=97 | 1.21 (0.75 to 1.84) | 1.01 (0.42 to 1.64) |

The explanation holds: in both sets the locked rate is clearly too extreme only where fewer than
30 similar trials back it, and shrinkage removes that. The 30 to 99 band is too small to read.

## Shrunk rate on the 185 test trials (exploratory)
Brier 0.220 (locked 0.241, registry 0.210, stated 0.090). Calibration error 0.0015 (locked
0.0104, registry 0.0034, stated 0.0052). Spiegelhalter test passes (p = 0.60; locked failed,
p < 0.001). Bins (mean prediction -> observed): 0.31->0.35, 0.41->0.43, 0.54->0.51, 0.61->0.62,
0.74->0.81. Its sharpness (resolution 0.026) stays far below the stated arm's (0.154).

## Does accuracy improve as the stated width narrows? Not shown at this size
Calibration slope by width group (cut points 0.067 and 0.105, chosen before):

| Width | Earlier trials | Test trials |
|---|---|---|
| narrow | 0.98 (0.42 to 1.64), n=137 | 1.25 (0.57 to 2.22), n=78 |
| middle | 1.13 (0.54 to 1.84), n=130 | 1.11 (-0.05 to 2.51), n=54 |
| wide | 0.82 (0.16 to 1.66), n=113 | 0.78 (-0.31 to 2.08), n=53 |

All groups are consistent with calibrated, and the intervals overlap. Once the rate is shrunk,
the stated width does not visibly separate better from worse predictions here. Showing that
trend would need far more trials per group, or comparing the locked unshrunk rate, which is the
one whose error depends on group size.

## Lean
`Fig2aRetest.lean` holds 185 certificates, each stating the shrunk rate, the similar count and the
width (`shrunkRate`, `similarCount`, `WidthWithin`, `decide +kernel`). It checks in 6.5 minutes
with the standard axioms. Words are in `Lewis2026.lean`.
