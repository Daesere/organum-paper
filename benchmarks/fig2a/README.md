# Fig. 2(a): calibration on clinical trials

Outcome (Thoma, 2026-12-21): whether a trial's posted two-sided 95% CI on its first primary
outcome excludes the null (1 for a ratio, 0 for a difference). Chosen over "favours the treatment"
because registry records often do not say which arm was subtracted from which, so no fixed rule
can code a direction; this outcome needs no model and no hand coding.

```
python fetch.py SNAP                         # ClinicalTrials.gov API v2, gzipped pages + sha256 manifest
python extract.py SNAP rows.jsonl            # one row per usable trial, drop counts printed
python arms.py base   rows.jsonl CUTOFF base.json
python arms.py reg    rows.jsonl CUTOFF reg.json
python arms.py regs   rows.jsonl SNAP registrations.json.gz   # registration records, committed
python arms.py stated rows.jsonl CUTOFF registrations.json.gz OUT_DIR [--only ids.json]   # needs the claude CLI signed in
python arms.py lean   rows.jsonl CUTOFF base.json Fig2a.lean [--only ids.json]
lake env lean Fig2a.lean                     # from the repo root: kernel-checks every prediction
python score.py rows.jsonl CUTOFF CAL_FROM base.json reg.json OUT_DIR/stated.json score.json
```

- Snapshot: API dataTimestamp 2026-12-18T10:00:05, 37,425 completed interventional Phase 2-4
  trials with results; pages and hashes in `runs/fig2a-dev/snapshot-manifest.json` (pages kept in
  the project files, `fig2a/snapshot-2026-12-18/`). `rows.jsonl` holds the 7,173 usable rows.
- Organum's prediction is `Lewis2026.baseRate` (share of earlier similar trials whose result
  excluded the null; all earlier trials when none is similar), `similar` = same phase, top-level
  MeSH condition class and registry intervention type(s). Each prediction gets a kernel-checked
  theorem `p_NCT… : baseRate earlier x = q` (`decide +kernel`, standard axioms only).
- Registry baseline: L2 logistic regression (scikit-learn 1.10, alpha = 1) on phase, condition
  class, intervention, enrolment bin, sponsor class and masking, fit on all earlier trials.
- Stated confidence: Opus, `stated.md`, the registration record only (protocol section without
  post-start status dates and references), CLI default sampling (the model takes no temperature).
- `registrations.json.gz`: the registration record of each of the 365 rows posted from 2026-01-01
  on (dev window and test), as the API serves it now (fields can be updated after registration,
  e.g. actual enrolment); the stated arm sees only this.
