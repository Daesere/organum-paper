# MAT-READ-3j: the definer shown the nearest library words, 2104.10991, r1 and r2

Written for: Thomas. Subscription route. Stages 1-2 and lookups as 3g-shared; one shared definition pass, seeded with 3g-shared's grouping
of 33 concepts so that only the definer differs; stages 4-6 for the same 121 and 171 numbers. Full tables: `results3j_tables.md`.

## Answer

Showing the definer the nearest words cut new words from 33 to 30 and left translation agreement where it was. Kept is about the same.
The prediction held for new words and kept, not for agreement.

Agreement could hardly move: 28 of 3j's 36 disagreements are `FundamentalGap` (18) or `KohnShamGap` (10) against `W3c.BandGap`. Those
words are chosen at stage 2, which was reused, so the definer never sees them.

| r1 / r2 | 3g-shared | 3j |
|---|---|---|
| Kept (of 258 / 259) | 121 / 161 | 120 / 161 |
| Judged "different" | 12 / 35 | 14 / 39 |
| Word not definable | 91 / 32 | 92 / 29 |
| New words defined (and unit words) | 33 (1) | 30 (1) |
| Concepts answered with REUSE | n/a | 4 |
| Choice (Jaccard) | 0.49 (union 184) | 0.48 (union 184) |
| Translation, strict | 53 of 91 (58%) | 53 of 89 (60%) |
| Translation, compatible | no mechanism | no mechanism |
| Subject differs, numbers in both | 37 of 91 | 31 of 89 |

One run per arm. Stages 4-6 are fresh model samples, so differences of a few numbers are noise.

## Reuses

| concept asked for | slot | reused | proposals | uses |
|---|---|---|---|---|
| FunctionalSubject2 | subject | `W3b.FunctionalSubject` | 2 | 23 |
| Monolayer2DCompound | subject | `Jana2021.Solid2021` | 1 | 8 |
| BandGapMAE | property | `W3b.MeanAbsoluteError` | 1 | 3 |
| CorrelationEnergyMAE | property | `W3b.ErrorStatistic` | 1 | 3 |

34 concepts went to the definer: the 33, and one sent back by the slot check (`W3j.Hc7TestSet` had no instance). No new word was logged
as an exact duplicate. Whether each reuse is right is not judged here.

## Relation between property words (step 3): none exists, none built

`Organum.Property` is an empty marker class, and no theorem, predicate or class relates two property words, in the core or in the source
and paper files. Options, for you to choose:

1. A list of compatible pairs in the report code, each with the methods it holds for. No Lean change; nothing checks it.
2. A class or predicate in `Organum/Core` relating two property words under a method, one instance per stated pair.
3. One general word with the definition as a field, as `Organum.Materials.BandGap` takes a `Method`. Changes library words.
4. A coercion from the narrower word to the broader one. States one direction only.

Which gaps are compatible is a physics question this round does not answer. The library also has `Borlido2020.GeneralizedKohnShamGap`.

## Cost

64 model calls, as 3g-shared (threshold 96). Imputed $1.68. The usage limit did not trigger.

## Choices I made, to confirm or change

1. Nearest words: structures and inductives with the slot's instance, as the library stood before the pass, ranked by shared words of
   concept name and descriptions against word name and docstring.
2. The `REUSE` sentences added to P3C are `NEAR` in `staged_new.py`. A name outside the eight is refused and asked again.
3. A reused word is written directly in the records; no new name is made for it.
4. The grouping was seeded from 3g-shared, which the brief did not ask for.
5. `ANTHROPIC_API_KEY` was set in the shell; every run removed it first.
