# MAT-READ-3n: what 3l's "different" verdicts are about, and what a majority-of-3 run would likely score

Written for: Thomas. Code only: no model call. Sources: the saved 3l reads and the 3m stage-2 samples.
Files: `judge3n_list.md` (all 211 records), `judge3n.md` (the 30 read), `est3n.md` (how each estimate was computed).

## Answer

- **The 211 verdicts are mostly not about subject or conditions.** Value/digits 63, subject 58, property 46, method 38, conditions 6.
- **The judge was wrong on 5 of 30.** In all 5 the record was right and the restatement the judge was shown misstated it (the judge never sees the record itself). Four turned a source citation into a comparison reference; one dropped "mean absolute error".
- **The estimates miss all three targets.** Record agreement is far below 90%, accuracy below 95%, and cost about twice $1.

## Class of each "different" verdict

| class | 2104.10991 r1 | 2104.10991 r2 | 2103.17110 r1 | 2103.17110 r2 | all |
|---|---|---|---|---|---|
| value/digits | 1 | 1 | 35 | 26 | 63 |
| unit | 0 | 0 | 0 | 0 | 0 |
| subject | 13 | 42 | 0 | 3 | 58 |
| property | 3 | 13 | 20 | 10 | 46 |
| conditions | 0 | 0 | 3 | 3 | 6 |
| method | 14 | 23 | 1 | 0 | 38 |
| obs kind | 0 | 0 | 0 | 0 | 0 |
| other | 0 | 0 | 0 | 0 | 0 |
| **total** | 31 | 79 | 59 | 42 | 211 |

The class is the first thing the reason faults, not the first word it uses ("the value 0.53 matches, but ..." is not a value complaint). The keyword pass got 134 of 211 wrong by that rule, so the table is in effect my reading.

- **2104.10991:** subject is mainly molecular test sets recorded with the new word `W3n.SolidBenchmarkSet`. Method includes 20 verdicts of the kind "reference 80 read as a comparison reference", which step 2 suggests are mostly the restatement's error.
- **2103.17110:** value/digits is largely citation numbers recorded as radii or binding energies, and ends of a range recorded as a single value.

## Step 2: 30 verdicts at seed 0

| judge right | judge wrong | unclear |
|---|---|---|
| 25 | 5 | 0 |

I counted a range end recorded as a single value as "judge right" (4 of the 30).

## Estimates against the Fig 1 targets

| measure | target | 2104.10991: estimate (low to high) | 2103.17110: estimate (low to high) |
|---|---|---|---|
| Consistency: record agreement, with field lists | >90% | 18% (17 to 18) | 31% (27 to 33) |
| Consistency: record agreement, without | >90% | 27% (27 to 27) | 51% (41 to 52) |
| Accuracy, judge-corrected | >95% | 80% (77 to 84) | 65% (61 to 72) |
| Cost per paper per read | <$1 | $2.31 to 2.34 (2.25 to 2.39) | $2.12 to 2.14 (2.04 to 2.87) |
| Kept share of numbers | none | 66% (reads 57 and 75) | 21% (reads 18 and 23) |

How each was computed:

- **Agreement:** all four majority words match between samples 1-3 and 4-6. Point: new words matched by name; low: a new word never matches; high: any two new words in a slot match. It covers words only, not unit or value, and all numbers, not just kept ones. I took this as "consistency"; I have not seen Fig 1's definition.
- **Accuracy:** 1 - different/(kept + different) from 3l (76% and 58%), with the judge-wrong share (17%, 95% interval 7% to 34%) added back. It does not count wrong records the judge passed, so true accuracy is likely lower than shown.
- **Cost:** 3l's read, plus two more stage-2 samples at 3m's price, plus definitions with the 40-line index. The definer prompts were rebuilt with a stub model: about 12,400 tokens a call against 126,000. 3l's definition pass would have cost about $2.70 instead of $19.98. Even with no definitions, a read plus two samples is $1.45 to $1.66.

**Why "voting leaves kept unchanged" may not hold:**

- The vote is taken slot by slot, so it often builds a four-word row that no single sample gave: 19% to 42% of numbers.
- Different words change what has to be defined, what the writer gives up on and what compiles.
- 3l's own two reads of 2104.10991 differ by 18 points in kept share, so one run is a weak base.

## Predictions

| Prediction | Result |
|---|---|
| Most "different" verdicts name subject or conditions, not values | Failed: 64 of 211 (30%); value/digits alone is 63 |
| Record agreement estimate 50-70% | Failed: 18% to 51% by paper and arm (17% to 52% with bounds) |
