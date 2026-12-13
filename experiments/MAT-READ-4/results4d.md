# MAT-READ-4d: reuse on a name collision, duplicates retired

**Within-slot disagreement did not fall materially.** Blocks disagreeing on method or conditions went from 93% to 86%, and all three predictions fail. This is one run against one run.

## What was done

- **Step 1:** 21 library words are another's name plus a digit suffix, in 18 groups (step1_4d.md). Four are unit words. In two the suffix is a year, not a counter (`Conditions2021`, `Xc2011`).
- **Step 2:** a new concept named like an existing word is shown that word, and must answer REUSE or name it and state the difference. Stub tests are in `harness/tests/test_staged_4d.py`; the suite passed (95).
- **Step 3:** 14 words retired, 7 kept with a stated difference (retire4d.md). `report3d.py` counts a retired word as its earliest word.
- **Step 5:** same stage-1 labels as 4c, then judged. "Different" classes are my reading (classes4d.json).

## 2104.10991 (r1 / r2)

| | 4c | 4d |
|---|---|---|
| Records written | 225 / 182 | 235 / 231 |
| Kept | 205 / 126 | 191 / 184 |
| Judged different | 20 / 56 | 38 / 44 |
| ... subject | 6 / 3 | 6 / 13 |
| ... property | 0 / 24 | 25 / 3 |
| ... conditions | 5 / 0 | 2 / 27 |
| ... method | 0 / 4 | 0 / 0 |
| ... obs kind | 1 / 20 | 5 / 1 |
| ... unit | 0 / 3 | 0 / 0 |
| ... other | 8 / 2 | 0 / 0 |
| Blocks disagreeing, method | 11 of 13 / 11 of 12 | 12 of 13 / 10 of 12 |
| ... on which word | 11 / 10 | 10 / 10 |
| Blocks disagreeing, conditions | 10 of 13 / 10 of 12 | 7 of 13 / 6 of 12 |
| ... on which word | 7 / 7 | 2 / 6 |
| New words defined (this paper's proposals) | 20 | 13 |
| Reuses | 6 | 3 |
| Choice | 0.50 | 0.69 |
| Translation | 79 of 110 (72%) | 81 of 153 (53%) |
| Imputed $, two reads, stages 2-6 | 2.84 | 3.08 |

## 2103.17110 (r1 / r2)

| | 4c | 4d |
|---|---|---|
| Records written | 138 / 90 | 99 / 100 |
| Kept | 67 / 63 | 74 / 50 |
| Judged different | 69 / 33 | 23 / 49 |
| ... value/digits | 17 / 8 | 6 / 9 |
| ... unit | 3 / 1 | 0 / 0 |
| ... subject | 3 / 8 | 3 / 1 |
| ... property | 5 / 8 | 2 / 22 |
| ... conditions | 9 / 6 | 1 / 1 |
| ... method | 3 / 1 | 9 / 1 |
| ... obs kind | 1 / 0 | 0 / 0 |
| ... other (mostly source citation) | 28 / 1 | 2 / 15 |
| Blocks disagreeing, method | 31 of 35 / 29 of 36 | 32 of 35 / 27 of 36 |
| ... on which word | 29 / 23 | 26 / 15 |
| Blocks disagreeing, conditions | 23 of 35 / 25 of 36 | 26 of 35 / 25 of 36 |
| ... on which word | 10 / 7 | 9 / 7 |
| New words defined (this paper's proposals) | 31 | 38 |
| Reuses | 9 | 5 |
| Choice | 0.40 | 0.44 |
| Translation | 20 of 34 (59%) | 25 of 36 (69%) |
| Imputed $, two reads, stages 2-6 | 3.28 | 3.12 |

## Both papers

| | 4c | 4d |
|---|---|---|
| Blocks disagreeing, method (4 reads, of 96) | 82 (85%) | 81 (84%) |
| Blocks disagreeing, conditions | 68 (71%) | 64 (67%) |
| Blocks disagreeing, either | 89 (93%) | 83 (86%) |
| Method: on which word / only filled vs empty | 73 / 9 | 61 / 20 |
| Conditions: on which word / only filled vs empty | 31 / 37 | 24 / 40 |
| Word proposals | 190 | 97 |
| New words defined | 48 | 51 |
| Reuses | 13 | 8 |

A word defined for both papers counts under each, so the per-paper rows add to more than these.

## What the numbers show

- **Fewer splits between words, more between a word and nothing.** The total barely moved.
- **Retiring relabels none of 4c's disagreement away.** Counting 4c's retired words as earliest leaves every block count and translation figure unchanged (results4d_tables.md).
- **The collision check fired once** in 59 concepts (`LatticeConstantMAE2`, kept as different). It cannot explain any change.
- **Proposals halved, new words did not.** Grouping put fewer proposals into each concept.
- **Translation fell on 2104.10991 because of subjects:** 60 of the 72 disagreements are on subject, against 30 of 31 in 4c. One common pair is a newly named test set in one read and no subject in the other.
- **The "no correction" flip came back** in r2 (conditions, 27 verdicts).

## Faults in this round

- **Retirement leaked.** `W3b.ExcitonBindingEnergy2` is in 3 records of 4d. Its own index line was removed, but its helper type and the field types of two other words still name it. Both reports count the 3 as `Arora2021.ExcitonBindingEnergy`.
- **One retirement looks wrong.** `Choudhary2021.Xc2011` was answered REUSE `Borlido2020.Xc`, which fills no slot and, by `Xc2011`'s own docstring, lacks OptB88vdW. No 4b sample or 4c record used it. Left as answered.

## Choices made that the brief did not fix

- "4c's step-1 samples" = 4b's block samples, which 4c's step 1 read.
- Retired words are also hidden from the definer, and retired unit words from the unit list.
- A file that compiles but never states its difference is removed from the layer.

## Predictions

| Prediction | Result |
|---|---|
| New words defined fall by over half | Does not hold (48 to 51) |
| Vote disagreement falls well below 93% | Does not hold (86%) |
| Translation rises on 2104.10991 | Does not hold (72% to 53%) |

## Cost

Calls $9.35 imputed: stage 2 3.35, definitions 2.92, judge 2.34, retirement 0.15, other 0.59. Session's own tokens: about $1.3 (Sonnet; 3.0M cache read, 0.2M cache write, 0.04M output when measured).
