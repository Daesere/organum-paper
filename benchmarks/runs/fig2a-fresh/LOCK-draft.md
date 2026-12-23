# Fig. 2(a) fresh test: draft pre-registration (DRAFT, not locked; Thomas confirms first)

## Why
The locked 2(a) test (50e0467) scored trials whose results were already posted by the 18 Dec
snapshot, and the model recognised 118 of 185 of them. A fresh test uses only trials whose results
are **first posted after the snapshot**. They are past every model's training data and past
everything the Organum arms are fitted on, so recognition is impossible. It also turns the fixes
found after the lock into a confirmatory test: the shrunk rate (M = 50) and "Opus inside Organum".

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

Power, from the locked run's per-trial Brier differences (80% power, two-sided 5%):
- Shrunk Organum against stated, on unrecognised trials (gap 0.079, sd 0.209): about **55 trials**.
  This is the comparison the fresh test is for.
- Shrunk Organum against the registry regression (gap 0.010, sd 0.099): about 820 trials. That is
  out of reach, so it is reported, not powered.

| scoring date (fixed in advance; no peeking) | expected usable trials | power, Organum vs stated |
|---|---|---|
| 2027-01-31 | about 45 | about 70% |
| **2027-02-15** (suggested) | about 60 | about 80% |
| 2027-03-31 | about 105 | about 95%, and enough to test calibration |

The date is fixed, not the count: whatever arrives by that date is the test set, so there is no
stopping when the result looks good.

## Arms (the current, corrected setup)
1. **Organum, shrunk rate**: `Lewis2026.shrunkRate`, M = 50, along phase > + condition >
   + intervention, fitted on the earlier trials. One `decide +kernel` certificate per test trial.
2. **Registry regression**: as locked (L2 logistic, scikit-learn 1.10.0, alpha 1.0).
3. **Stated**: claude-opus-5-5, the same prompt (`stated.md` v2, anonymised record) and the same
   client as the locked run. The recognition flag is reported and should be about 0.
4. **Opus inside Organum**: `Lewis2026.adjusted`, which is band-of-fifths (k + 1)/(n + 2).
   - Bands are fitted on the 185 locked test trials' stated answers and outcomes. That frame is
     this model, this prompt and the 2(a) kind of trial.
   - The fit is then applied to the fresh stated answers. Nothing is fitted on the fresh trials.
5. **Reference**: the locked bare base rate (`baseRate`), to show what the shrinkage fixed.

## Scoring
- Brier score per arm.
- Differences between arms: two-sided sign-flip permutation (10,000, seed fixed at lock) and a 95%
  paired bootstrap.
- **Main comparison**: Organum (shrunk) against stated. **Secondary**: Opus inside Organum against
  stated, and Organum against the registry.
- **Calibration**: reliability in 5 equal-mass bins, and Spiegelhalter's z per arm.
- No pass/fail threshold, as in the locked 2(a) test. Every result is reported.

## Cost and who runs what
- Stated calls: about 60 × $0.05, so about $3, on Thomas's machine.
- Everything else runs here: the fetch, the rows, the certificates and the scoring.

## To build before the lock
- A test-window option for `arms.py` and `score.py` (posted from / to).
- `adjusted` bands frozen from the locked 185 (`opus_in_organum.py`, a "fit once, apply" mode).
- A lock file with the code hashes, the seed and the scoring date.
