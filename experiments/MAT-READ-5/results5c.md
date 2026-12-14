# MAT-READ-5c: Sonnet with the 40-nearest index, on an 80-number bench

**The index cut saves nothing on Sonnet here:** A5 cost $4.53 against A3's $4.47. It halved the prompts, but output is 62% of each arm's cost, so cutting the index could not have reached a third.

Both arms: Sonnet, 3 samples of stage 2, fill rules and no-shared-method rule on. A3 has the whole index, A5 the 40 nearest lines per slot. Cells: **acceptable / agreement / none-rate**.

| Numbers | Arm | subject | property | conditions | method |
|---|---|---|---|---|---|
| 60 old | A3 | 81 / 59 / 0 | 97 / 78 / 0 | 100 / 94 / 93 | 93 / 87 / 0 |
| 60 old | A5 | 94 / 86 / 0 | 91 / 79 / 0 | 74 / 74 / 72 | 93 / 86 / 0 |
| 20 new | A3 | 90 / 73 / 0 | 95 / 100 / 0 | 55 / 72 / 40 | 77 / 67 / 0 |
| 20 new | A5 | 95 / 80 / 0 | 90 / 83 / 0 | 58 / 55 / 30 | 72 / 43 / 0 |

| Arm | calls | imputed $ | prompt tokens per call: min / median / max | output | cache write | cache read |
|---|---|---|---|---|---|---|
| A3 | 24 | 4.47 | 140k / 147k / 153k | 279k | 557k | 2,954k |
| A5 | 24 | 4.53 | 72k / 81k / 91k | 273k | 671k | 1,255k |

A3 reuses one cached index across all its samples, so its large prompts are cheap.

## Predictions
| Prediction | Result |
|---|---|
| A5 within 5 points of A3 on every slot (acceptable) | no: subject +13 and +5, property -6 and -5, conditions -26 and +3, method 0 and -5 (old and new) |
| at under a third of its cost | no: 101% |
| conditions acceptable above 80% on the 20 new | no: 55% (A3), 58% (A5) |

## Reading the gaps
- **A scorer limit hurts A5 only.** 38 of its answers put the index line's module before the word (`Reading.W3bC118.W3b.X`), which the scorer reads as a new word. With the prefix cut off (not the scoring rule, A3 has none): A5 is 98 / 94 / 77 / 95 on the old numbers and 95 / 95 / 62 / 77 on the new, acceptable share by slot.
- **Old conditions (A5):** on the band-gap table, all three samples chose functional-recording conditions words from other papers (`SpectralConditions`, `Arcudia2020.Conditions`), which the sets do not list. A whole table moves together.
- **Subject (old):** A3's lower figure is mostly its third sample answering `Jana2021.monoS` / `bulkS` on two tables, as in 5b. One table vote is larger than the 5-point margin asked for.
- **New conditions, the 14 review numbers:** A3 79%, A5 69%. Misses are "none", or field words from other classes that the sets do not list (`FieldSpec`, `MagneticFieldStrength`).
- **New conditions, the 6 table numbers:** A3 0%, A5 33%. See the first limit below.

## Limits
- **The 6 new table numbers are graded against the old ones.** They are temperature-corrected transition pressures and reject "none"; 6 old rows of the same table, under the same caption, accept it (frozen since 5a). The caption gives no temperature, so A3's "none" is defensible.
- Only one paper has real stated conditions. 2104.10991 gives 6 numbers, not 10: its only case is that one table.
- Each arm has 3 samples, and no interval is given; run-to-run block votes move tens of numbers.

## The new bench numbers
"none" is acceptable for conditions on 0 of the 20 new numbers, 59 of 60 old, 59 of 80 in all. 14 come from 2103.17110 (field, temperature, well width, doping), 6 from 2104.10991, taken in seed-2 order by hand; rules and choices are at the top of `bench5c.py`. The acceptable sets were written before any 5c call.

## Choices and changes
- The fill rules and the prose-method rule are now defaults, defined in `staged_3d.py` and applied by the block reader (4b, 4c). 3d's own per-number stage 2 has neither: it has no blocks, and it was not changed. Reruns of 4b-4d scripts now include both rules.
- `run5b.py` now switches the rules off explicitly for its A0, so it still reproduces 5a's prompts (checked, no calls).

## Decisions
- Recommended: keep the whole index on Sonnet (A3). To cut Sonnet's cost, the target is output tokens, not the index.
- Yours: whether the 6 table numbers stay as conditions cases.
- Before the next comparison: decide whether module-prefixed words and the other field and functional words should count.

Run in the same session as 4d, 5a and 5b, not a new one. Session use for this round (Sonnet): about 3.8M tokens read (3.5M cached), 40k written, about $1.1 imputed. All 98 tests pass.

Files: `bench5c.py`, `bench5c.json`, `run5c.py` (`check`, `run`), `report5c.py`, `answers5c.json`; replies and token logs in `~/organum-data/mat-read-5/5c/`.
