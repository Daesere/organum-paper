# Fig. 2(a) past-trials test: draft pre-registration (DRAFT, not locked; Thomas confirms first)

Asked by Thomas on 2026-12-23: test calibration on past trials now, rather than wait for trials posted
after 18 Dec. This replaces the 31 March fresh test (`runs/fig2a-fresh/LOCK-draft.md`, set aside).
It was designed after the locked 2(a) run, the dev rounds and the retest. The outcomes it scores have
not been looked at by any script (listed below). One lock, one scoring run, and every result is reported.

## Goal
Calibration, as Thomas set it: do Organum's certified likelihoods match how often the event happens,
on trials they were never fitted or checked on? Accuracy is secondary.

## What earlier work touched (and so is left out)
| results first posted | used by | how |
|---|---|---|
| 2023-07-01 to 2025-06-30 | DEV2 (setup search), retest `choose` (M = 50, width cuts) | scored, rolling half-years |
| 2025-07-01 to 2026-06-30 | DEV2, retest `pre`; conformal calibration (Jul–Dec 2025); dev window (Jan–Jun 2026, 180 trials) | scored |
| Jan–Jun 2026, 30 trials (`dev30.json`) | stated prompt v1 and v2 (Opus 5.5) | the prompt was tuned on them |
| 2026-07-01 to 2026-12-18 (the 185) | locked run, retest, Opus inside Organum, power sims, fresh-test dry run | scored |
| **before 2023-07-01** | only as earlier (fitting) data for the windows above | **never scored** |

The trials posted before 2023-07-01 were fitting data when M = 50 was chosen, so the choice saw them,
but only as inputs for predicting later trials. No script has compared their own predictions with
their own outcomes. That is the one way they are not untouched.

## Part A: the corrected Organum rate (no model)
- **Trials**: every usable trial of the frozen 18 Dec rows (`fig2a/rows.jsonl`, sha256 c9ef9f54…)
  with results first posted from **2012-01-01 to 2023-06-30**: **5,079 trials** in 23 half-year
  windows. 2012 was picked so that the first window has 735 earlier trials, before any outcome was
  looked at. The 735 trials posted earlier (2008–2011) are fitting data only.
- **Prediction**: `Lewis2026.shrunkRate` with M = 50 along phase > condition > intervention, exactly
  as frozen in the retest. Each trial is predicted from the trials posted before its window opens.
  There is one `decide +kernel` certificate per trial (`lean/PastW00.lean` … `PastW22.lean`).
- **Primary test (A)**: the Cox recalibration test on all 5,079 trials, which tests intercept 0 and
  slope 1 together (likelihood ratio, 2 df, two-sided 5%), with the slope and intercept reported
  with 95% intervals.
- **Beside it**: Spiegelhalter's z, reliability in 5 equal-mass bins, observed minus mean prediction,
  and the slope by year of posting.

## Part B: an older model's own answers
- **Model**: `claude-opus-4-6`. Its training data runs to August 2025 and its reliable knowledge to
  May 2025 ([model page](https://platform.claude.com/docs/en/models/opus-4-6/overview)). It stays
  available until at least 5 Feb 2027. It is called through the same claude CLI, at effort high,
  with the same prompt (`stated.md` v2), the same anonymised record and the same recognition flag.
  The run stops if the CLI serves any other model.
- **Trials**: results first posted from **2025-09-01 to 2026-12-18**, less the 30 prompt-development
  trials: **460 trials** (records from the 18 Dec snapshot, `registrations.json.gz`).
- **Leak risk**: a result can be published before the registry posts it. 412 of the 460 had their
  primary completion before September 2025, and 192 before September 2024, so a paper could predate
  the cutoff. Only 48 completed after it. Every Part B result is therefore given for all trials, for
  recognised and unrecognised trials, and for trials that completed before or after the cutoff.
- **Opus 4.6 inside Organum**: `Lewis2026.adjustedIn` (band of fifths, (k + 1)/(n + 2)), fitted
  within each recognition frame by a 2-fold cross-fit (seed 20261223). Every trial is predicted only
  from the other fold. There is one certificate per trial (`lean/PastOpus.lean`). The method was
  designed on Opus 5.5's answers on the 185. Opus 4.6 has never been asked about any trial.
- **Primary test (B)**: the Cox recalibration test for Opus 4.6 inside Organum on all 460 trials.
- **Beside it**: the same calibration measures for Opus 4.6's raw stated answers. Accuracy is
  secondary: Brier score for inside Organum minus raw stated, with a sign-flip permutation p-value
  and a 95% paired bootstrap interval, for every group above. A missing answer counts as 0.5 and
  is counted.
- **Not tested in Part B**: the shrunk rate and the registry regression. They were already scored on
  these trials.

## Power and what a pass would rule out
Simulated (`fig2a/past_power.py`, `power.json`). The prediction spreads are taken from the locked 185
(the shrunk rate, and Opus 5.5's answers as a stand-in for Opus 4.6's).

| | n | power against the locked rate's miscalibration | power against slope 0.7 | a calibrated result rules out slopes outside | and gaps beyond |
|---|---|---|---|---|---|
| A: shrunk rate | 5,079 | 100% | 100% | 0.91 to 1.09 | ± 0.013 |
| B: Opus 4.6 inside Organum | 460 | 100% | 96% | 0.84 to 1.17 | ± 0.033 |
| B, unrecognised only (if about 300) | 300 | 100% | 83% | 0.80 to 1.22 | ± 0.04 |

Because A is so large, a statistically significant departure can be tiny. So the slope and gap with
their intervals are the result, and the p-value is reported beside them.

## Cost and who runs what
- **Here**: the records, the Part A predictions and certificates (done; the certificates are being
  checked), Opus inside Organum, the certificates and the scoring.
- **Thomas's machine**: `run_stated.sh`, which makes 3 smoke calls and then all 460. That is about
  $0.059 a call at Opus 4.6 list price ($5 / $25 per M tokens, from the locked run's token counts),
  so **about $27**. It takes about 1–2 hours in series.
- The Opus-inside-Organum arm costs nothing more, because it reuses the same answers.

## Order
1. Thomas reviews this and says LOCKED; `lock.json` records the sha256 of the code, the rows, the
   records, `shrunk.json` and `completion.json`.
2. Thomas runs `run_stated.sh` and pushes `stated/`.
3. Here: `past.py opus`, every certificate checked, then `past.py score` once. It refuses unless
   LOCKED and unchanged.
4. Report: every number above, whatever it is.
