# MAT-READ-3g: lookup before define, 2104.10991, r1 and r2

Written for: Thomas. Subscription route, stage 1-2 of 3e reused, word step and stages 4-6 rerun. Each read worked on its own copy of the pre-3e layer (3b's frozen layer, 3c's unit words and pass-2 words), with its own namespace for new words (W3g1, W3g2). Output in `~/organum-data/mat-read-3/3g`; code `run3g.py`, `report3g.py`; full tables, every disagreement, every pick/NEW and the slot checks in `results3g_tables.md`.

## Answer

No. Choice agreement fell (Jaccard 0.45 against 0.58) and translation agreement fell (44 of 84, 52%, against 59 of 105, 56%). Disagreements went from 46 to 40, but out of 84 numbers kept in both reads instead of 105. Kept is about the same on average (138 against 147) but the reads are much further apart (95 and 181, against 133 and 161). The prediction (agreement up, kept about the same) held only for the average kept.

This is not a clean test of the lookup step. 3e ran one definition pass over both reads, so a concept got one name in both. In 3g each read defines alone, as the brief asked, so a new word cannot match by name. Of the 40 disagreements, 13 involve a new word on at least one side and 27 are between two library words; the second group cannot come from independent naming, but can come from anything else that differs between the reads.

| | 3e r1 | 3e r2 | 3g r1 | 3g r2 |
|---|---|---|---|---|
| Numbers | 258 | 259 | 258 | 259 |
| Kept | 133 | 161 | 95 | 181 |
| Records written | 162 | 200 | 156 | 212 |
| Judged "different" | 18 | 30 | 50 | 22 |
| failed check | 34 | 43 | 65 | 39 |
| word not definable | 76 | 39 | 82 | 24 |
| Missing words and units | | | 12 | 37 |
| picked from the library / NEW | | | 3 / 9 | 6 / 31 |
| Slot checks sent back | | | 1 | 2 |
| $ stages 4-6 | 0.69 | 0.81 | 0.86 | 0.99 |
| $ lookup and definitions | shared pass, 1.12 over 4 reads | | 0.24 | 0.71 |

| r1 vs r2 | 3e | 3g |
|---|---|---|
| choice (Jaccard over kept numbers) | 0.58 (union 182) | 0.45 (union 186) |
| translation | 59 of 105 | 44 of 84 |

| First field that differs | the two words | 3e | 3g |
|---|---|---|---|
| subject | different definitions | 20 | 27 |
| property | different definitions | 8 | 0 |
| property | different names, same definition text | 18 | 13 |
| **total** | | 46 | 40 |

(No first difference at method, conditions, value or unit in either. "Same definition text" ignores docstrings; all 13 are `Capelle2006.FundamentalGap` against `W3c.BandGap`, two fieldless structures. The unit word differs somewhere in the pair 16 times in 3e, 3 in 3g.)

Imputed cost of 3g: $2.80 (stages 4-6 $1.85, lookup and definitions $0.95), over the $1.50 soft ceiling; the usage limit did not trigger.

## What the lookup did

- 9 of 49 missing words were picked from the library, 40 answered NEW. All definitions compiled (10 of 10, 32 of 32).
- One unit pick is wrong on its face: r1's `JoulePerSquareMetre` (J/m2) was given `Organum.Materials.U.eV`, a different dimension (3 numbers). The prompt asks for "the same thing" and the code does not check a unit pick against pint. `JoulePerSquareMeter` in r2 was answered NEW.
- Some picks look loose to me and are yours to judge: the barrier-height and difference-energy test sets `Htbh38`, `Nhtbh38`, `Di6` and two band-gap sets all went to `W3b.BandGapDataset` (r2); `AtomAndIonBenchmark` went to it in r1. r1's 25-atoms-and-ions numbers then carry `BandGapDataset` while r2 names them by a functional (3 of the subject disagreements).
- The slot check sent back three words, all words the definition pass had just written (none from stage 2 or a lookup); none still failed afterwards.

## Design choices I made, for you to confirm or change

1. **Lookup prompt** (Haiku, one call per missing word): the missing word, its description, up to 6 use sites, the top 15 library words of the slot with docstrings; answer one of them or NEW with a reason. A name not in the shortlist counts as NEW. Text in `run3g.py` (`LOOKUP`).
2. **Which words the slot check covers:** every word in a slot, from stage 2, from a pick or from the definition pass, checked against the `Organum.Subject/Property/Conditions/ObsMethod` instances in the layer; `PUnit` exempt. A constant (`def x : T`) counts as filling what `T` fills, else 55 uses of `Hasnip2014.bandGap` and `kohnShamBandGap` would have been sent back although 3e compiled them.
3. **Unit words** were looked up too, among the known units.
4. **Two definition passes at most:** a second one only for words that fail the slot check after the first.

Questions for you: should a unit pick be rejected by code when its dimension differs from the proposal's symbol? And for a fair comparison, do you want a 3g arm with one definition pass shared by both reads (lookup on), or a 3e arm with separate passes (lookup off)?
