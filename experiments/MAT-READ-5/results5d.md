# MAT-READ-5d: the scorer fixed, conditions misses classed, the reply trimmed

**Trimming the reply cut output tokens by 18%, not 40%, with no visible loss in scores.** Most of Sonnet's output is not the reply: by estimate about three quarters of it is hidden reasoning, which dropping fields does not touch.

## 1. A3 and A5 rescored (5c's answers, no calls)

The scorer now accepts an index line's module before a word, and the six temperature-corrected values accept `none` as well. Acceptable share, 5c → 5d:

| Numbers | Arm | subject | property | conditions | method | mean |
|---|---|---|---|---|---|---|
| 60 old | A3 | 81 → 81 | 97 → 97 | 100 → 100 | 93 → 93 | 92.8 → 92.8 |
| 60 old | A5 | 94 → 98 | 91 → 94 | 74 → 77 | 93 → 95 | 88.1 → 91.2 |
| 20 new | A3 | 90 → 90 | 95 → 95 | 55 → 85 | 77 → 77 | 79.2 → 86.7 |
| 20 new | A5 | 95 → 95 | 90 → 95 | 58 → 82 | 72 → 77 | 78.8 → 87.1 |
| all 80 | A3 | 83 → 83 | 96 → 96 | 89 → 96 | 89 → 89 | 89.4 → 91.2 |
| all 80 | A5 | 94 → 98 | 90 → 95 | 70 → 78 | 88 → 90 | 85.7 → 90.2 |

A3 is the better arm, by 1.0 point over all 80, so step 4 ran it. That margin is smaller than the run-to-run noise.

## 2. Conditions misses (`cond5d.md`)

| Class | A3 | A5 | all |
|---|---|---|---|
| key wrong | 3 | 4 | 7 |
| answer wrong | 0 | 30 | 30 |
| both valid | 6 | 18 | 24 |

- 25 of A5's 30 wrong answers are one choice, `SpectralConditions` on the band-gap table. It is also the closest call.
- A claim behind the 20 new sets is wrong: `RydbergStateEnergyVsField.FieldSpec` does record a field size in tesla.

## 3. What the reply holds

Share of the visible reply in 5c's A3 (A5 is within 1 point on each):

| Read by a later stage, ledger or log | Share |
|---|---|
| block: `row_words`, `column_words` | 13% |
| block: `method`, `conditions`, `unit`, `symbol`, `unit_from` | 22% |
| block: `new`, `source`, `obtained`, `block`, `rows`, `columns` | 22% |
| number: `words`, `what` | 19% |
| number: `item`, `block`, `role`, `new`, the rest | 12% |

| Dropped: nothing reads it | Share |
|---|---|
| number: `alternatives` (only counted in a log) | 4% |
| block: `numbers` and `note` (never asked for) | 5% |

Shares are of characters, and the rest is brackets and spacing. Also dropped: keys with empty values (about 8% of the reply). The whole reply is only about a quarter of output tokens (206k characters against 279k tokens, at about 3 characters a token).

## 4. A3 trimmed (A3T), 3 samples, against 5c's A3

Cells: **acceptable / agreement / none-rate**.

| Numbers | Arm | subject | property | conditions | method |
|---|---|---|---|---|---|
| 60 old | A3 | 81 / 59 / 0 | 97 / 78 / 0 | 100 / 94 / 93 | 93 / 87 / 0 |
| 60 old | A3T | 83 / 47 / 0 | 96 / 67 / 0 | 99 / 79 / 87 | 99 / 99 / 0 |
| 20 new | A3 | 90 / 73 / 0 | 95 / 100 / 0 | 85 / 72 / 40 | 77 / 67 / 0 |
| 20 new | A3T | 85 / 77 / 0 | 95 / 93 / 0 | 82 / 97 / 48 | 97 / 90 / 0 |

| Arm | calls | output tokens per call | imputed $ | of it output $ | reply characters |
|---|---|---|---|---|---|
| A3 | 24 | 11,606 | 4.47 | 2.79 | 206k |
| A3T | 24 | 9,534 | 5.16 | 2.29 | 157k |

- **The higher total is scheduling, not the trim.** A3T's first two samples ran side by side and each wrote the cache (1.05M tokens written against 0.56M). With 5c's input cost and A3T's output, it would be about $3.97, 11% less. That figure is an estimate, not a measurement.
- **Not all of the token drop can be credited to the trim.** The reply shrank by 49k characters, about 16k tokens. Output fell by 50k; the rest is in the hidden part and may be run-to-run variation.
- **Method rose (89% → 98% over all 80) and subject agreement fell (63% → 55%).** Three samples per arm cannot separate either from noise.
- Reasoning effort was not set by the runner, and 5c's session setting was not recorded.

## Predictions

| Prediction | Result |
|---|---|
| Rescored, A5 at least equals A3 except on conditions | nearly: property is 1 point lower over all 80 (3 on the old 60) |
| Most conditions misses are both valid or key wrong | barely: 31 of 61; A3 9 of 9, A5 22 of 52 |
| Trimmed output costs about 40% less, scores within noise | no: output tokens −18%; no score fell by more than 5 points |

## Decisions (yours)

- **Make `trim` the default?** Recommended: yes. It is in `staged_5b.py`, off by default.
- **Next cost target:** the hidden reasoning. A round could compare reasoning-effort settings on this bench.
- **Acceptable sets:** whether to take the 7 key-wrong answers, and how to rule on `SpectralConditions` and `Arcudia2020.Conditions`. Nothing was changed for them.

Cost of the round: 24 Sonnet calls, $5.16 imputed. Session use (Sonnet): about 2.4M tokens read (2.2M cached), 35k written, about $1 imputed. All 98 harness tests and 2 scorer tests pass.

Files: `score5a.py`, `bench5c.py`, `bench5c.json`, `report5d.py`, `cond5d.py`, `cond5d.md`, `run5d.py` (`check`, `run`), `report5d_run.py`, `answers5d.json`; replies and token logs in `~/organum-data/mat-read-5/5d/`.
