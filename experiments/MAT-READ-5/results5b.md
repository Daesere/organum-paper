# MAT-READ-5b: five stage-2 variants on the 60-number bench (subscription route)

Each arm: 3 samples of stage 2 alone (3 block calls, vote, numbers call, per paper). Cells: **acceptable / agreement / none-rate**.

| Arm | subject | property | conditions | method | calls | imputed $ |
|---|---|---|---|---|---|---|
| A0: 4d's stage 2 | 47 / 19 / 21 | 88 / 46 / 1 | 62 / 23 / 46 | 79 / 67 / 16 | 25 | 1.37 |
| A1: fill rules | 72 / 25 / 2 | 93 / 75 / 2 | 99 / 97 / 97 | 80 / 80 / 0 | 25 | 1.19 |
| A2: A1 + no shared method in prose | 69 / 28 / 1 | 93 / 81 / 1 | 83 / 64 / 81 | 72 / 41 / 3 | 24 | 0.99 |
| A3: A2 on Sonnet | 80 / 66 / 0 | 95 / 87 / 0 | 99 / 98 / 89 | 99 / 97 / 0 | 24 | 4.18 |
| A4: A2 + 40-nearest index | 70 / 44 / 1 | 84 / 74 / 1 | 96 / 64 / 81 | 82 / 65 / 1 | 24 | 0.20 |

No number went unanswered. 122 calls, $7.94 imputed (1.40M output tokens).

## What the arms show
- **A1 helps.** Subject acceptable +25 points, property agreement +29, method none-rate 16% to 0%, method agreement +13 (acceptable flat).
- **A2 works where it acts, in prose** (20 numbers): method 47 / 47 to 90 / 77 against A1. Its lower overall method and conditions figures are all on table numbers, which A2's code does not touch: the block vote there differed by sample (in the band-gap table's third sample, column words were lost and about 20 numbers took the block's method).
- **A3 is the best arm** on every slot, at about 4 times A2's cost. Its band-gap-table subject (67%) is one sample answering `Jana2021.monoS` / `bulkS`, which the acceptable set does not list (set unchanged).
- **A4 is 1/5 of A2's cost** (prompts of 70-77k tokens, under Haiku's 100k price step). Subject agreement and method are higher than A2's overall, property acceptable is lower (84 vs 93), and on prose alone subject and method are lower (60 vs 72, 72 vs 90).

## Predictions
| Prediction | Result |
|---|---|
| A1 cuts none-rate on conditions and method | method yes; conditions no, it rose 46% to 97% |
| A1 raises agreement on conditions and method | yes (23 to 97, 67 to 80); conditions agrees on "none" |
| A2 raises method acceptable share | in prose yes (47 to 90); overall no (80 to 72, table noise) |
| A3 beats A2 on subject | yes (80 / 66 vs 69 / 28) |
| A4 between A2 and A3 | subject and method yes; property acceptable below both |

## Limits
- **Conditions cannot be judged on this bench.** "none" is acceptable for 59 of the 60 numbers, so always answering none would score 98%. The one number that needs a condition was right in every arm.
- **A0's two halves** (30 numbers each, alternating within stratum) differ by more than 10 points on: property agreement (39 vs 53), method acceptable (88 vs 71), method none-rate (10 vs 21).
- **The real noise is larger than the halves show.** The halves share the same block votes, and one table vote moves tens of numbers. A0 also sits below 4d's own final answers on the bench (acceptable 54 / 87 / 75 / 84, agreement 27 / 65 / 52 / 82, from 2 samples).

## Choices made here
- A1's rules sit before the "property is the quantity" paragraph. 4a's "Never give \"none\"" sentence on observation words is unchanged and contradicts them in part.
- A2 is done in code: a list of method names (`staged_5b.NAMED`, plus "experiment/measured" beside a computed method) finds paragraphs naming two or more; their voted block method is dropped before the numbers call and the merge. 9 bench blocks are affected.
- A4's cut is the union over a paper's batch of the 40 nearest lines per slot (409 and 642 of 1547 lines). An acceptable library word stayed listed for every bench number and slot that has one.

## Decisions
- Recommended: keep the fill rules and the prose-method rule.
- Open, yours: whether Sonnet's gain is worth about 4 times the stage-2 cost; A4's cut with Sonnet was not tried.
- Before the next comparison: add bench numbers that need a condition, and use more than 3 samples or repeat the arm, because of the table-vote noise.

Run in the same session as MAT-READ-4d and 5a, not a new one. Session use for this round (Sonnet): about 1.2M tokens read (1.1M cached), 24k written, about $0.55 imputed up to this report.

Files: `run5b.py` (`check`, `run`), `report5b.py`, `answers5b.json`; replies and token logs in `~/organum-data/mat-read-5/5b/`.
