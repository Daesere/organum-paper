# MAT-READ-3r: cost per paper with caching and a short stage-2 index (subscription)

Written for: Thomas. 2104.10991, r1 and r2 from stage 2 on 3p's stage-1 labels, one shared definition pass, output in `~/organum-data/mat-read-3/3r`. Code: `run3r.py`, `report3r.py`, `check3r.py`. Full tables: [results3r_tables.md](results3r_tables.md), [results3r_report3d.md](results3r_report3d.md).

## Answer

**No. Cost did not fall by half, and the result is not free of loss.**

| Imputed $ per paper per read | 3q | 3r | change |
|---|---|---|---|
| At the price used in earlier reports | 1.26 | 1.06 | -16% |
| At list price (Haiku over 100k tokens) | 1.99 | 1.06 | -47% |

- **Earlier reports understate stage 2.** Haiku 5.5 costs five times more ($0.50 / $2.50 per MTok) on prompts over 100k tokens. 3q's stage-2 prompts averaged 135k, and `llm.py` priced them at the low rate. This also affects 3l, 3m and 3p.
- **The judge and the definitions are what is left:** 83% of 3r's cost. At the earlier price, halving 3q is out of reach without changing them.
- **Much of the saving at the earlier price is a side effect.** Widening fell from $0.31 to $0.08 because the writer gave up on 10 numbers instead of 63. This was not designed.
- **The records say less.** Conditions are empty (`PUnit`) in 53% and 69% of kept records (3q: 32% and 36%), and `LiteratureCopyMethod` no longer appears. The judge does not penalise an empty slot, so "judged different" and translation can look better for that reason.
- **The 15-line index hides words 3q used.** Checked by code before the run: the call shows 99% of 3q's subject words, 60% of property, 40% of method and 18% of conditions. Other query texts did no better; 40 lines reached about 70%.

The run changed three things at once (prompt layout, index, items per call), so it cannot say which one moved the quality numbers. One pair of reads also cannot separate these from noise.

## Cost per stage (both reads and the shared pass; 3q / 3r)

| stage | calls | input | cache write | cache read | output | $ earlier price | $ list |
|---|---|---|---|---|---|---|---|
| 1 labels (not rerun) | 114 / 114 | 228 / 228 | 171k / 171k | 311k / 311k | 93k / 93k | 0.07 / 0.07 | 0.07 / 0.07 |
| 2 words | 15 / 12 | 30 / 24 | 2,014k / 299k | 0 / 24k | 234k / 222k | 0.37 / 0.15 | 1.84 / 0.15 |
| definitions and widening | 20 / 18 | 40 / 36 | 216k / 214k | 0 / 23k | 22k / 18k | 0.76 / 0.72 | 0.76 / 0.72 |
| 4 records | 17 / 14 | 34 / 28 | 369k / 273k | 0 / 21k | 183k / 152k | 0.14 / 0.11 | 0.14 / 0.11 |
| 4 repairs | in row 4 / 1 | - / 2 | - / 18k | - / 0 | - / 4k | - / 0.00 | - / 0.00 |
| 5 claims | 93 / 90 | 186 / 180 | 1,354k / 130k | 0 / 1,213k | 110k / 93k | 0.22 / 0.08 | 0.22 / 0.08 |
| 6 back-translation | 16 / 16 | 32 / 32 | 58k / 57k | 0 / 0 | 36k / 33k | 0.03 / 0.02 | 0.03 / 0.02 |
| 6 judge (Sonnet) | 16 / 16 | 32 / 32 | 215k / 228k | 0 / 0 | 46k / 47k | 1.00 / 1.04 | 1.00 / 1.04 |
| **total without stage 1** | 177 / 167 | | 4,226k / 1,218k | 0 / 1,280k | | **2.52 / 2.12** | **3.99 / 2.12** |

**The sub route does show cache reads,** but only for a constant part placed in the system prompt. 3q had none, including in stage 4, where the constant part already came first in the user text. Stage 5 gains most: 88 of 90 calls read the records list from the cache.

## 3q against 3r

| r1 / r2 | 3q | 3r |
|---|---|---|
| Kept per read | 109 / 96 | 107 / 153 |
| ... in the band-gap table | 0 / 0 | 17 / 15 |
| Judged different | 38 / 51 | 41 / 11 |
| Word not definable | 1 / 0 | 5 / 0 |
| No compile after repair | 0 / 0 | 15 / 0 |
| Choice (Jaccard over kept numbers) | 0.74 | 0.64 |
| Translation | 46 of 87 (53%) | 90 of 101 (89%) |
| Kept records with empty conditions | 35 / 35 | 57 / 106 |
| Kept records with empty subject | 0 / 12 | 21 / 23 |
| Wrong-unit records among kept | 0 / 6 | 6 / 6 |
| Imputed $ per paper per read, earlier price | 1.26 | 1.06 |
| Imputed $ per paper per read, list price | 1.99 | 1.06 |

| Prediction | Result |
|---|---|
| Cost falls by over half | No: -16% at the earlier price, -47% at list |
| Mostly in stages 2 and 4 | No: stage 2, stage 5 and widening; stage 4 hardly moved |
| Quality within noise | Not shown: kept is level in r1 and up in r2, but the records carry less |

## Decisions for you

1. **Keep the caching change?** I would. It reorders the same words and needs no other choice, though its effect on quality was not measured alone. By itself it is worth about $0.17 of 3q's $2.52.
2. **Keep the 15-line index?** Not as it is. It saves real money at list price, but it hides most conditions and method words.
3. **Move the price table to two tiers?** I would, so later reports show the over-100k rate. I did not change `PRICE`.

## Choices made where the brief was silent

- The constant part goes into the system prompt (`--system-prompt-file`), after the old one-line system prompt. No other wording changed.
- "Constant part first" moved text in stage 2, stage 4, stage 5 and the definer. The judge prompts and repair prompts are unchanged.
- A number's nearest index lines are chosen on its cell name, sentence or row and caption; the method slot adds the methods section. A call shows the union over its numbers.
- At most 50 numbers per stage-2 call, and 30k tokens estimated at 3 characters per token. **The estimate was too low: 4 of 12 calls were over 30k (largest 39.5k).**
- Stage 5 runs one claim alone first, so the others can read the cache.
- Repair calls are now tallied as `s4fix`.

## Cost of this round

| | tokens | imputed $ |
|---|---|---|
| Model calls of step 4 | see the table above | 2.12 |
| This session, up to the report (Sonnet) | 54 input, 210k cache write, 4.08M cache read, 41k output | about 1.34 |

Tests: 76 pass.
