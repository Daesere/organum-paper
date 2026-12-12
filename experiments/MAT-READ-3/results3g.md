# MAT-READ-3g: lookup before define, 2104.10991, r1 and r2

Written for: Thomas. Subscription route, stage 1-2 of 3e reused. Two 3g arms, both with the lookup: **shared** (one definition pass over r1 and r2, as 3e had; this is the test against 3e) and **separate** (each read defines alone; it measures definition noise). The shared arm reran stages 4-6 only for numbers with a missing word (121 of 258 in r1, 171 of 259 in r2); every other number keeps 3e's result, so any difference from 3e comes from those. The lookups are the separate arm's (same inputs), with the new unit rule applied. Code `run3g.py`, `report3g.py`; full tables, every disagreement, every pick/NEW and the slot checks in `results3g_tables.md`.

## Answer

The lookup did not raise agreement. With one shared definition pass, choice agreement is 0.49 against 3e's 0.58 and translation is 53 of 91 (58%) against 59 of 105 (56%). Kept is 121 and 161 against 133 and 161. The prediction (agreement up, kept about the same) held for kept only.

Most of the fall in r1 comes from one pick. The lookup gave r1's `MolecularBenchmarkSet` (51 numbers) `W3c.PPS5Benchmark`, a word that admits only the S22 and PPS5 sets, and all 51 then ended "word not definable" because AE6, G2/148 and the other sets cannot be written in it. r2 named its test sets one by one and answered NEW for them. So a loose pick can cost a whole table, and this single read cannot say how often that happens.

| | 3e r1 | 3e r2 | shared r1 | shared r2 | separate r1 | separate r2 |
|---|---|---|---|---|---|---|
| Kept (of 258 / 259) | 133 | 161 | 121 | 161 | 95 | 181 |
| Judged "different" | 18 | 30 | 12 | 35 | 50 | 22 |
| failed check | 34 | 43 | 31 | 50 | 65 | 39 |
| word not definable | 76 | 39 | 91 | 32 | 82 | 24 |
| Missing words and units: picked / NEW | | | 2 / 10 | 6 / 31 | 3 / 9 | 6 / 31 |
| Kept among the rerun numbers | 54 of 121 | 107 of 171 | 42 of 121 | 107 of 171 | | |

| r1 vs r2 | 3e | shared | separate |
|---|---|---|---|
| choice (Jaccard over kept numbers) | 0.58 (union 182) | 0.49 (184) | 0.45 (186) |
| translation | 59 of 105 | 53 of 91 | 44 of 84 |

| First field that differs | the two words | 3e | shared | separate |
|---|---|---|---|---|
| subject | different definitions | 20 | 16 | 27 |
| property | different definitions | 8 | 4 | 0 |
| property | different names, same definition text | 18 | 18 | 13 |
| **total** | | 46 | 38 | 40 |

No first difference at method, conditions, value or unit in any arm. "Same definition text" ignores docstrings; the property pairs of that class are `Capelle2006.FundamentalGap` against `W3c.BandGap`, two fieldless structures. In the shared arm, 31 of the 38 disagreements are between two library words (22 property, 9 subject) and 7 are a subject pair with one new word.

Your note on noise applies: 3e itself kept 133 and 161, so differences of this size in kept are within what one paper and one read per arm can show.

## Lookup, unit rule, slot check

- A unit pick whose pint dimension differs from the missing unit's symbol is now treated as NEW. It rejected `Organum.Materials.U.eV` for r1's `JoulePerSquareMetre`. The rule checks dimension only: a pick of the same dimension and another scale (eV for meV) would pass it.
- Shared arm: 8 of 49 missing words and units picked, 41 NEW; 33 of 33 definitions compiled; no word failed the slot check (the separate arm sent back 3).
- Picks that look loose to me, yours to judge: `MolecularBenchmarkSet` to `PPS5Benchmark` (above); in r2 the `Htbh38`, `Nhtbh38` and `Di6` test sets to `BandGapDataset`; in r1 `AtomAndIonBenchmark` to it.

## Cost

Imputed: separate arm $2.80 (over the $1.50 soft ceiling). Shared arm $0.81 for the run that finished. An earlier attempt of the shared arm crashed in my merge code after stages 4-6; its calls are spent and were not totalled, and the finished run reused its checkpointed definitions, so the shared arm's definition cost is understated (shown as $0.02 in the tables). The usage limit did not trigger.

## Choices I made, to confirm or change

1. Lookup prompt (Haiku, one call per missing word): description, up to 6 use sites, top 15 library words of the slot with docstrings; a name outside the shortlist counts as NEW (`LOOKUP` in `run3g.py`).
2. The slot check covers every word in a slot (stage 2, pick or definition); a constant `def x : T` counts as filling what `T` fills.
3. Unit words are looked up too.
4. In the shared arm "stage 4-6 reused where possible" means: reuse 3e's result for a number with no missing word whose 3e record uses none of 3e's new words.

Not done: putting the subject pairs side by side (the next round you described).
