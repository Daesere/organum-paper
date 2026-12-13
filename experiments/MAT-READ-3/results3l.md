# MAT-READ-3l: definer context, open fields, fields in the index, widening

Written for: Thomas. Subscription route. Both papers, r1 and r2, from stage 2, one shared definition pass, output in `~/organum-data/mat-read-3/3l`. Full tables: `results3l_tables.md`, `results3l_report3d.md`; step 1: `step1_3l.md`.

## Answer

"Word not definable" fell from 169 numbers to 18 and kept rose from 383 to 481. Agreement between reads did not stay the same: translation fell from 84% to 40% on 2104.10991 and from 83% to 67% on 2103.17110, while choice rose (0.49 to 0.65, 0.47 to 0.56).

| Prediction | Result |
|---|---|
| Word not definable falls by more than half | Held: down 89% |
| Kept rises | Held in total; fell in one of the four reads (2104.10991 r2, 158 to 148) |
| Agreement about the same | Failed: choice up, translation well down |

## Step 1 (3k, code only)

| paper, read | word not definable | new word did not compile | writer gave up |
|---|---|---|---|
| 2104.10991 r1 / r2 | 84 / 24 | 0 / 0 | 84 / 24 |
| 2103.17110 r1 / r2 | 16 / 45 | 0 / 0 | 16 / 45 |

`W3c.BenchmarkConditions` was behind 57 of the 169, mostly because it asks for a set's number that the paper never gives. The other large groups: `W3c.LiteratureCopyMethod` 18, `W3b.FunctionalSubject` 12.

## 3k against 3l

| | 2104.10991 3k | 2104.10991 3l | 2103.17110 3k | 2103.17110 3l |
|---|---|---|---|---|
| Kept, r1 / r2 | 114 / 158 | 193 / 148 | 49 / 62 | 60 / 80 |
| Judged "different" | 33 / 48 | 31 / 79 | 38 / 29 | 59 / 42 |
| Word not definable: did not compile | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| Word not definable: writer gave up | 84 / 24 | 1 / 6 | 16 / 45 | 1 / 10 |
| Numbers rewritten with a widened word | - | 12 / 10 | - | 8 / 10 |
| Of those, rescued (kept) | - | 9 / 2 | - | 2 / 1 |
| No compile after repair | 0 / 0 | 5 / 3 | 39 / 13 | 45 / 20 |
| Choice (Jaccard) | 0.49 | 0.65 | 0.47 | 0.56 |
| Translation | 73 of 87 (84%) | 50 of 125 (40%) | 29 of 35 (83%) | 31 of 46 (67%) |
| Imputed $, reads only | 2.04 | 2.55 | 1.72 | 1.94 |

Imputed $ for the whole run: 4.91 in 3k, **24.48** in 3l. Shared calls were 19.98 of it. The 61 definer calls sent about 126,000 tokens each, mostly the index, and none of it was read back from cache.

## Where the fall in give-ups came from

Mostly not from widening. The writer gave up on 49 numbers in 3l before widening, against 169 in 3k. `W3c.BenchmarkConditions`, which stage 2 chose for 86 and 40 numbers of 2104.10991 in 3k, was chosen for none in 3l, where the index line shows its two required fields.

Widening: 16 words, all compiled with no repair. 40 numbers were rewritten and 14 ended kept; 9 were still "word not definable", and the other 17 failed the check. 9 of the 49 whys named none of the number's words and were left alone (8 of them say "the method word needs the number of the cited reference").

## Why translation fell

The fall is not from the newly kept numbers. On the numbers kept by both reads in both runs:

| | 3k | 3l |
|---|---|---|
| 2104.10991 (77 numbers) | 69 agree | 28 agree |
| 2103.17110 (29 numbers) | 25 agree | 17 agree |

- **The gap words are back.** 49 of the 75 disagreements on 2104.10991. In stage 2, r1 chose `Hasnip2014.bandGap` (a `FundamentalGap`) for 32 numbers and r2 chose `Borlido2020.GeneralizedKohnShamGap` for 31; in 3k both reads used `W3c.BandGap` almost everywhere. The choices come in blocks (stage 2 answers a table at a time), so one different sample moves many numbers.
- **One new word against library words.** r1 used `W3n.SetMeanAbsoluteError`, new in this run, where r2 used `W3b.ErrorStatistic`, `W3b.MeanAbsoluteError` or `W3c.BulkModulusMAE`.
- **Two library words for one quantity** on 2103.17110: `Hong2021.ExcitonBindingEnergy` against `Arora2021.ExcitonBindingEnergy`, 11 of 15 disagreements.

I cannot say whether the member lists caused the gap-word choices. Stage 2 is also a fresh sample, and the run changes both at once.

## Two costs of the new words

- **A misleading name.** The definer made `W3n.SolidBenchmarkSet`, and stage 4 used it for molecular sets too (AE6, HC7, HB6). The judge rejected those: 33 of 2104.10991 r2's 79 "different" mention solid against molecular.
- **More compile failures on 2103.17110** (52 to 65). The largest single cause is a type mismatch on the new `W3n.MeasurementUncertainty` (16).

## Choices I made where the brief was silent

- A `why` "names a word" when it mentions one of the number's own slot words; the first one mentioned wins.
- The widening call is P3C with this in place of the descriptions: "Define a widened word of `X` (the S slot): a new name, the same slot; build it on `X` where it can be. Its records could not be written; the writer said why:", then the whys.
- Widening runs after the writer's answers and before compiling.
- A paragraph or table shared by several use sites is shown once and referred to after that.
