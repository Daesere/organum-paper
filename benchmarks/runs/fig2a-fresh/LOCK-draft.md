# Fig. 2(a) fresh test: draft pre-registration (SET ASIDE 2026-12-23: Thomas chose the past-trials test, runs/fig2a-past; kept for a later confirmation)

## Why
The locked 2(a) test (50e0467) scored trials whose results were already posted by the 18 Dec
snapshot, and the model recognised 118 of 185 of them. A fresh test uses only trials whose results
are **first posted on ClinicalTrials.gov after the snapshot**. That keeps them out of everything the
Organum arms are fitted on. It does not make recognition impossible: a trial's result can be in a
journal, a press release or a conference abstract long before the registry posts it, and so in a
model's training data. So the stated arm keeps the anonymised record and the recognition flag, and
every result is reported for recognised and unrecognised trials separately.

Thomas set 2(a)'s goal as **calibration**, so the fresh test's primary question is whether the
corrected Organum rate (the shrunk rate, M = 50) is calibrated on trials it has never seen. The
locked bare rate was not (its groups were too small, so it was too extreme). Accuracy against the
other arms is secondary. The test also turns "Opus inside Organum" into a confirmatory arm.

## Data
- **Earlier trials** (what every arm is fitted on): the frozen 18 Dec snapshot. That is 7,173 rows
  (`fig2a/rows.jsonl`, sha256 c9ef9f54…), all with results first posted up to 2026-12-18. It is not
  refetched.
- **Test trials**: one new fetch of ClinicalTrials.gov API v2, on the day after the scoring date,
  with the same filter and the same extraction rules (`fetch.py`, `extract.py`, unchanged).
  - Results first posted from 2026-12-19 to the scoring date inclusive.
  - Not in the 18 Dec snapshot.
  - Every page is saved with its sha256, as before.
- **Outcome (unchanged)**: the first primary outcome's two-group, two-sided 95% CI excludes the null
  (`extract.py`).

## How many, and when
Usable trials (a two-group 95% CI on the first primary) by month of first posting, from the 18 Dec
snapshot:
- 2024: 21 to 52 a month.
- 2025: 25 to 47 a month.
- 2026: 23 to 35 a month, about **32 a month** in steady state.

### Power for the primary test (calibration of the shrunk rate)
Simulated with `fig2a/calib_power.py` (4,000 test sets per cell; output `calib-power.json`). Two tests,
two-sided at 5%:
- **Cox recalibration test**: fit outcome ~ a + b·logit(p) and test a = 0 and b = 1 together
  (likelihood ratio, 2 df). It catches predictions that are too extreme (slope b below 1) and
  predictions that are off on average (a away from 0).
- **Spiegelhalter's z**: the test used in the locked report. It catches too-extreme predictions but
  is almost blind to an average shift.

**Miscalibration as large as the locked bare rate showed.** The alternative is the real thing:
test sets of n trials are drawn from the locked rate's own 185 (prediction, outcome) pairs. On all
185 it had slope 0.25 in this fit (Cox p < 10⁻⁷, Spiegelhalter p = 0.0001).

| expected trials (scoring date) | Cox recalibration | Spiegelhalter |
|---|---|---|
| about 45 (2027-01-31) | 62% | 46% |
| about 60 (2027-02-15) | 71% | 53% |
| about 105 (2027-03-31) | **87%** | 71% |

**Milder miscalibration**, with predictions spread like the shrunk rate's (which are less extreme
than the bare rate's, so the same slope is harder to see):

| truth | n = 45 | n = 60 | n = 105 |
|---|---|---|---|
| slope 0.15 | 39% | 48% | 72% |
| slope 0.37 | 21% | 28% | 45% |
| slope 0.5 | 16% | 18% | 29% |
| average shift +0.10 | 24% | 28% | 49% |
| average shift +0.15 | 50% | 62% | 86% |

(Cox test. Spiegelhalter does a bit better on the slopes, 51% / 61% / 82% at slope 0.15, but finds an
average shift only about 5% of the time, which is its false-alarm rate.)

**What a calibrated result could rule out.** If the shrunk rate is in fact calibrated, the median
95% intervals are:

| n | calibration slope | observed minus mean prediction |
|---|---|---|
| 45 | 0.03 to 2.05 | ± 0.14 |
| 60 | 0.16 to 1.89 | ± 0.12 |
| 105 | **0.37 to 1.67** | **± 0.09** |

So only at about 105 trials does a calibrated result rule out the slope the locked rate showed
(0.25 in this fit; the retest report's binned fit gave 0.15 on these trials and 0.37 on the earlier ones). At 45 or 60 it rules out almost nothing about the slope. The
false-alarm rate is 5% at every n, as it should be.

On the 185 locked trials (looked at after the lock, so not evidence for the fresh test), the shrunk
rate had slope 1.13 (se 0.25), Cox p = 0.71, Spiegelhalter p = 0.60.

### Power for the secondary comparisons (accuracy)
From the locked run's per-trial Brier differences (80% power, two-sided 5%):
- Shrunk Organum against stated, on unrecognised trials (gap 0.079, sd 0.209): about 55 trials.
- Shrunk Organum against the registry regression (gap 0.010, sd 0.099): about 820 trials, out of
  reach, so reported, not powered.

### Suggested date
**2027-03-31 (about 105 trials)**, because calibration is the primary question and that is the
first date at which a calibrated result rules out the locked rate's kind of miscalibration (87%
power against it). 2027-02-15 (about 60) is enough for the accuracy comparison against stated (about
80%) but gives only 71% for the primary test. Thomas picks the date before the lock.

The date is fixed, not the count: whatever arrives by that date is the test set, so there is no
stopping when the result looks good.

## Arms (the current, corrected setup)
1. **Organum, shrunk rate**: `Lewis2026.shrunkRate`, M = 50, along phase > + condition >
   + intervention, fitted on the earlier trials. One `decide +kernel` certificate per test trial.
2. **Registry regression**: as locked (L2 logistic, scikit-learn 1.10.0, alpha 1.0).
3. **Stated**: claude-opus-5-5, the same prompt (`stated.md` v2, anonymised record) and the same
   client as the locked run, with the recognition flag. Recognition is still possible (results
   published elsewhere first), so every stated result is reported for recognised and unrecognised
   trials separately, and the main stated comparison is on unrecognised trials.
4. **Opus inside Organum**: `Lewis2026.adjusted`, which is band-of-fifths (k + 1)/(n + 2).
   - Bands are fitted on the 185 locked test trials' stated answers and outcomes. That frame is
     this model, this prompt and the 2(a) kind of trial.
   - The fit is then applied to the fresh stated answers. Nothing is fitted on the fresh trials.
5. **Reference**: the locked bare base rate (`baseRate`), to show what the shrinkage fixed.

## Scoring
- **Primary**: calibration of the shrunk rate on the fresh trials. The Cox recalibration test (a = 0
  and b = 1 together, likelihood ratio, 2 df), with the slope b and the intercept a reported with
  95% intervals.
- **Beside the primary**, for every arm: Spiegelhalter's z, reliability in 5 equal-mass bins, and
  observed minus mean prediction with its 95% interval.
- **Secondary (accuracy)**: Brier score per arm. Differences between arms by two-sided sign-flip
  permutation (10,000, seed fixed at lock) and a 95% paired bootstrap: Organum (shrunk) against
  stated, Opus inside Organum against stated, Organum against the registry.
- Every stated-arm result (calibration and accuracy) is given for all trials, recognised trials and
  unrecognised trials.
- No pass/fail threshold, as in the locked 2(a) test. Every result is reported.

## Cost and who runs what
- Stated calls: about 105 × $0.05, so about $5, on Thomas's machine (about $3 at 60).
- Everything else runs here: the fetch, the rows, the certificates and the scoring.

## To build before the lock
- A test-window option for `arms.py` and `score.py` (posted from / to).
- `adjusted` bands frozen from the locked 185 (`opus_in_organum.py`, a "fit once, apply" mode).
- A lock file with the code hashes, the seed and the scoring date.
