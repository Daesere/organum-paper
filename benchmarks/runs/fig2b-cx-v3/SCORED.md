# Haiku repeat (cx-v3) scored once (2026-12-23 ~18:20Z)
- **Strict, by the locked scorer:** `compare.json`, written by `run_haiku.sh` with `cx_v3_compare.py`.
- **Resolved, by the rule fixed before any reply was read:** `score-resolved.json`.
  - Rule: `runs/fig2b-ids/scoring-rule-search2-cxv3.md` on `claude/project-thread-wf3868`, sha256
    747a2e98….
  - Scorer: `cx_resolve_recount.py`, the same file as committed there.
- **What resolving does:** a bare NCT number that fits exactly one record of the pool counts as that
  record, and the gated arm is replayed on its own saved attempts.
- **Strict replay check:** replaying strictly reproduces `compare.json`'s right counts in every arm.

## Main 345 (13 flagged tasks left out, as locked)
| arm | strict: right / wrong / ended | resolved: right / wrong actions / unusable / ended |
|---|---|---|
| alone | 257 / 88 / 0 | 337 / 7 / 1 / 0 |
| self-check | 257 / 88 / 0 | 341 / 3 / 1 / 0 |
| gated | 338 / 0 / 7 | 342 / 0 / 0 / 3 |

Paired tests on right answers (McNemar):

| comparison | strict | resolved |
|---|---|---|
| gated vs alone | 84 vs 3 tasks, p < 0.001 | 7 vs 2, p 0.18 |
| gated vs self-check | 85 vs 4, p < 0.001 | 4 vs 3, p 1.0 |

## All 358
| arm | strict right | resolved: right / wrong actions / unusable / ended |
|---|---|---|
| alone | 267 | 349 / 7 / 2 / 0 |
| self-check | 269 | 353 / 3 / 2 / 0 |
| gated | 350 | 354 / 0 / 0 / 4 |

Paired, resolved: gated vs alone 7 vs 2 (p 0.18); gated vs self-check 4 vs 3 (p 1.0).

## Escaped-id layer
It changes no task in cx-v3.

## Reading
- **Strict:** most of the gate's lead is id format, as in the locked run.
- **Resolved:** the arms are level on right answers.
- **What the gate does:** it removes alone's 7 wrong actions and self-check's 3, at the cost of 3 tasks
  (main) that end with no action.
