# FIG2A-OPUS setup (committed before scoring; exploratory)

Asked by Thoma on 2026-12-22. No new model calls: this uses the 185 saved stated answers of the
locked run. The test outcomes had already been seen.

- Observation: Opus's stated probability for each trial (claude-opus-5-5, `fig2a/stated.md`,
  anonymised record, CLI 2.1.353).
- Organum prediction: `Lewis2026.adjusted`. Using the trials of the other fold, it takes those
  whose stated answer is in the same fifth of [0, 1] and computes (excluded + 1) / (count + 2).
  The five bands and the +1/+2 were fixed in advance, with nothing tuned.
- Two folds from a seeded draw (`split.json`, seed 20261222). Each trial is predicted only from
  the other fold.
- Lean: `Fig2aOpus.lean` has 185 certificates for the adjusted value and one held-out mean Brier
  per fold (`meanBrier`, `decide +kernel`). It checks in 13 s.
- Analysis (`fig2a/opus_in_organum.py score`): Brier, calibration error (5 bins), resolution,
  Spiegelhalter's test, and adjusted-minus-arm Brier with 95% paired bootstrap, against raw
  stated, the shrunk base rate (retest) and the registry regression. Also split by whether the
  model said it recognised the trial, and broken down by band.
- Frame of every certificate: this model, this prompt, this kind of trial. Applying it to a new
  model version, prompt or field needs a new measurement.
