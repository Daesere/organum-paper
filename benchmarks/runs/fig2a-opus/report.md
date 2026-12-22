# FIG2A-OPUS report (exploratory, 2026-12-22)

Setup committed before scoring, at 26dc16b (`setup.md`). The locked result stands as reported.
The 185 outcomes had been seen before this analysis.

| Arm (185 trials) | Brier | Calibration error | Resolution | Spiegelhalter p |
|---|---|---|---|---|
| Organum, adjusted Opus (cross-fit) | 0.099 | 0.0007 | 0.145 | 0.53 (passes) |
| Opus stated, raw | 0.090 | 0.0052 | 0.154 | 0.006 (fails) |
| Organum, shrunk base rate | 0.220 | 0.0015 | 0.026 | 0.60 |
| Registry regression | 0.210 | 0.0034 | 0.036 | 0.40 |

- Adjusted minus raw stated, Brier: +0.008 (95% -0.002 to +0.019). Adjusting does not improve
  Brier; it gives up a little sharpness, because five bands are coarse, in exchange for
  calibration.
- Adjusted minus shrunk base rate: -0.121 (-0.154 to -0.087). Adjusted minus registry: -0.112
  (-0.142 to -0.079).
- By band, raw Opus was underconfident at the ends and overconfident in band 1: stated 0.25 ->
  observed 0.14 (n=37), stated 0.93 -> observed 0.99 (n=71). The adjustment moves these to
  0.17 and 0.96.
- Recognised (118): adjusted 0.068 vs raw 0.063. Not recognised (67): adjusted 0.152 vs raw
  0.138, shrunk rate 0.217, registry 0.216.

Memory: the measured reliability is a rate over trials the model may partly recall (118 of 185
recognised, most finished before its cut-off). On truly new trials it is likely lower. The
unrecognised subset (Brier 0.15) is a rough guide to that, not a bound.

Frame: each certificate covers claude-opus-5-5 with `stated.md` on the 2(a) trial frame. A new
model version, prompt or field needs measuring again.

Lean: `Fig2aOpus.lean` has 185 adjusted values and two held-out fold Brier scores, all
`decide +kernel`. It checks in 13 s.

## Framed analysis (separately labelled; setup 219fe9d committed before scoring)

Recognised and unrecognised are separate frames (`StatedFrame`, `adjustedIn`). Each trial is
predicted only from its own frame's trials in the other fold, and all arms are scored on the same
trials. Brier with 95% bootstrap interval:

| Frame | Organum carrying Opus | Opus raw | Shrunk base rate | Registry |
|---|---|---|---|---|
| Not recognised (67) | 0.157 (0.111-0.208) | 0.138 (0.096-0.183) | 0.217 (0.187-0.248) | 0.216 (0.178-0.255) |
| Recognised (118) | 0.068 (0.041-0.098) | 0.063 (0.041-0.089) | 0.222 | 0.207 |
| Pooled (185) | 0.100 (0.075-0.127) | 0.090 (0.069-0.115) | 0.220 | 0.210 |

In the unrecognised frame, the closer match to new trials, the measured reliability of Opus
inside Organum is a Brier of 0.157 (interval 0.111 to 0.208). That is still better than the
shrunk base rate (0.217), but the intervals come close. The calibration test passes in every
frame for the framed arm (p 0.48, 0.21, 0.16); raw Opus fails in the recognised frame (p =
0.008). Adjusting again does not beat raw Opus on Brier. Lean: `Fig2aOpusFrames.lean`, 185
`adjustedIn` certificates and two per-frame held-out Brier scores, 22 s.
