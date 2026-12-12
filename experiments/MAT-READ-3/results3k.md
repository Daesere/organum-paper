# MAT-READ-3k: one rule for the property slot, both papers, two reads

Written for: Thomas. Subscription route. Stage 2 onward rerun for 2104.10991 and 2103.17110, r1 and r2, one definition pass shared by the four reads (`run3d.py`), output in `~/organum-data/mat-read-3/3k`. Full tables: `results3k_tables.md`, `results3k_report3d.md`; step 2: `step2_3k.md`.

## Answer

On 2104.10991, yes: translation agreement went from 58% (3g-shared; 56% in 3e) to 84%, and disagreements from 38 to 14. On 2103.17110, no: 89% (33 of 37) in 3e against 83% (29 of 35). The first half of the prediction held; the second did not, though 4 against 6 disagreements on one read pair is too few to call a fall.

The gain on 2104.10991 is the gap words. All 51 numbers that 3g-shared's r1 gave `FundamentalGap` or `KohnShamGap` were `W3c.BandGap` in both 3k reads, at stage 2 and in the records.

Two costs on the same paper: the judge called more records "different" (33 and 48, against 12 and 35), and choice agreement did not move (0.49).

## 2104.10991

| | 3e | 3g-shared | 3k |
|---|---|---|---|
| Kept, r1 / r2 (of 258 / 259) | 133 / 161 | 121 / 161 | 114 / 158 |
| Judged "different" | 18 / 30 | 12 / 35 | 33 / 48 |
| Failed check | 34 / 43 | 31 / 50 | 42 / 59 |
| Word not definable | 76 / 39 | 91 / 32 | 84 / 24 |
| Choice (Jaccard over kept) | 0.58 | 0.49 | 0.49 |
| Translation | 59 of 105 (56%) | 53 of 91 (58%) | 73 of 87 (84%) |
| First difference: subject | 20 | 16 | 11 |
| First difference: property | 26 | 22 | 3 |

## 2103.17110

| | 3e | 3k |
|---|---|---|
| Kept, r1 / r2 (of 336 / 345) | 80 / 46 | 49 / 62 |
| Judged "different" | 36 / 47 | 38 / 29 |
| Failed check | 41 / 49 | 43 / 31 |
| Word not definable | 29 / 44 | 16 / 45 |
| No compile after repair | 1 / 14 | 39 / 13 |
| Choice (Jaccard over kept) | 0.45 | 0.47 |
| Translation | 33 of 37 (89%) | 29 of 35 (83%) |
| First difference: subject | 4 | 5 |
| First difference: property | 0 | 1 |

2103.17110 r1's 39 compile losses: in the largest groups the compiler was given a word whose constructors the shown definitions do not list (`W3c.HBNEncapsulatedHost.Encapsulant`, 11; `W3c.ExcitonGFactor.Thickness`, 6). Not fixed or traced further.

## Judged "different" on 2104.10991

The largest property groups are `W3b.ErrorStatistic` (21 of r1's 33) and `Jana2021.PhaseTransitionPressure` (14 of r2's 48), then `W3b.MeanAbsoluteError`. Several reasons read in r1 and r2: a correlation energy per electron recorded as a total correlation energy, and the bound Fx ≤ 1.174 recorded as a value. I did not check whether the new rule caused these.

## Step 2 (3g-shared, code only)

32 numbers, not the 28 in the brief: 18 `FundamentalGap` and 14 `KohnShamGap` against `W3c.BandGap`. The two reads' `what` text is identical for 12 (all `KohnShamGap`) and differs in wording for 20. Both reads name a band gap in all 32. The index lines as P2D showed them are in `step2_3k.md`.

## `alternatives` (logged, not used)

| paper, read | numbers sent to stage 2 | listed alternatives |
|---|---|---|
| 2104.10991 r1 / r2 | 258 / 259 | 183 / 204 |
| 2103.17110 r1 / r2 | 336 / 345 | 64 / 54 |

## What this comparison can and cannot say

3k differs from 3g-shared in more than the rule: stage 2 is a fresh sample; 3k has no lookup step (that is in `run3g.py`); and the definition pass now carries 3h to 3j's changes (the definer sees the nearest words and may REUSE one: 4 of 33 concepts did). The gap-word flip is a stage-2 change and fits the rule; the other differences are one run each and include model noise. 3e is the closer baseline for the pipeline (no lookup).

Imputed cost $4.91 (definition pass $1.16). One earlier attempt stopped at the weekly usage limit in stage 2 ($0.65 imputed, nothing reused).

## Done besides the rule

The sub route now refuses to start when `ANTHROPIC_API_KEY` is set, with a test (55 harness tests pass). `alternatives` is in the reply format and counted in the read's log.
