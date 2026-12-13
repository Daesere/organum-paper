# MAT-READ-4c: one rule separating method from conditions

**The rule did not settle the block votes.** The share of blocks disagreeing on method or conditions was 89% in 4b2 and 93% in 4c.

## Step 1: what the 4b samples disagreed on

They disagreed **on which word to use within a slot, or whether to fill it at all**, hardly ever on which slot a label belongs to (samples side by side in step1_4c.txt: the 2104.10991 r2 band-gap table and 10 split blocks, seed 0).

- Over all blocks of the four reads, 85 of 96 split on method or conditions.
- Method splits: 57 between different words, 26 only filled against empty. Conditions: 34 and 32.
- A technique-named word sat in conditions in 20 of 395 sample entries, which is the only case the new rule targets.
- Much of the word choice is between near-duplicates, such as `W3b.ExperimentalConditions` and `W3c.ExperimentalConditions2`.

## Changes

- The rule, word for word, is in `staged_4c.py`. **Not in `P2D`:** the block run never calls `P2D`, so it went into the block prompt that does run.
- An empty slot now reads "none" in the restatement.

## 2104.10991 (r1 / r2)

| | 4b2 | 4c |
|---|---|---|
| Records written | 228 / 220 | 225 / 182 |
| Kept | 167 / 142 | 205 / 126 |
| ... in the band-gap table | 71 / 15 | 60 / 60 |
| Judged different | 58 / 75 | 20 / 56 |
| ... property | 45 / 12 | 0 / 24 |
| ... conditions | 0 / 46 | 5 / 0 |
| ... method | 3 / 4 | 0 / 4 |
| ... obs kind | 10 / 13 | 1 / 20 |
| ... subject | 0 / 0 | 6 / 3 |
| ... unit | 0 / 0 | 0 / 3 |
| ... value/digits, other | 0 / 0 | 8 / 2 (all other) |
| Choice | 0.44 | 0.50 |
| Translation | 68 of 95 (72%) | 79 of 110 (72%) |
| Imputed $, two reads, stages 2-6 | 3.04 | 2.84 |

## 2103.17110 (r1 / r2)

| | 4b2 | 4c |
|---|---|---|
| Records written | 104 / 116 | 138 / 90 |
| Kept | 46 / 71 | 67 / 63 |
| Judged different | 56 / 45 | 69 / 33 |
| ... value/digits | 16 / 15 | 17 / 8 |
| ... unit | 18 / 0 | 3 / 1 |
| ... subject | 0 / 1 | 3 / 8 |
| ... property | 3 / 0 | 5 / 8 |
| ... conditions | 1 / 2 | 9 / 6 |
| ... method | 7 / 4 | 3 / 1 |
| ... obs kind | 0 / 0 | 1 / 0 |
| ... other (source citation) | 11 / 23 | 28 / 1 |
| Choice | 0.31 | 0.40 |
| Translation | 22 of 27 (81%) | 20 of 34 (59%) |
| Imputed $, two reads, stages 2-6 | 3.30 | 3.28 |

Shared definition calls, both papers: $3.78 (4b2), $3.33 (4c). Classes are my reading (classes4c.json).

## Method and conditions vote disagreement

| Blocks disagreeing | 4b2 r1 | 4b2 r2 | 4c r1 | 4c r2 |
|---|---|---|---|---|
| 2104.10991 method | 12/13 | 10/12 | 11/13 | 11/12 |
| 2104.10991 conditions | 10/13 | 11/12 | 10/13 | 10/12 |
| 2103.17110 method | 33/35 | 28/36 | 31/35 | 29/36 |
| 2103.17110 conditions | 22/35 | 23/36 | 23/35 | 25/36 |

All four reads: method 86% to 85%, conditions 69% to 71%. results4c_tables.md has the per-block "either" rows.

With the rule, the samples left method empty against filled less often (26 splits to 9) and chose different words more often (57 to 73). Technique-named words in conditions did not fall (22 of 424).

## Block-level flips still happen, in other places

- **2104.10991 r2, one table:** no unit word for the block, so 45 numbers got no record.
- **2104.10991 r2:** reaction energy put on barrier and non-covalent sets (18 verdicts), and quoted values marked as simulations (20).
- **2103.17110 r1:** the block's citation or "this paper" put on rows that cite something else (28).

## Predictions

| Prediction | Result |
|---|---|
| Method/conditions vote disagreement falls by half | Does not hold (89% to 93%) |
| Both reads keep the band-gap table | Holds: 60 of 71 in each |
| Choice above 0.7 on 2104.10991 | Does not hold (0.50) |

The band-gap result is one run against one run. 4b2's 46-verdict "no correction" flip did not recur, but with votes this unstable I would not credit the rule for it.

## Cost

Calls $9.45 imputed (stage 2 3.36, definitions 3.33, judge 2.28, other 0.48). Session's own tokens this round: about $0.7 (Sonnet). This round ran in the same session as 4b and 4b2.

`report3d.py` output is in results4c_report3d.md; it compares against 3c, not 4b2.
