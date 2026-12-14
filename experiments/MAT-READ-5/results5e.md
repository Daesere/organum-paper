# MAT-READ-5e: the bench's stage-2 changes, end to end (subscription route)

**They do not move the two papers forward as they stand.** Fewer numbers are kept (499 to 381 over the four reads), neither prediction for 2104.10991's agreement holds, and calls cost almost twice as much. Two losses account for much of the drop: a 30,000-character cut in the definitions stage 4 is shown, which Sonnet's many new words run into, and one stage-2 unit vote on the band-gap table. This is one run against one run.

## What was run

- **Defaults changed** (`staged_5b.Reader5b`): Sonnet for stage 2 and the block decisions on the whole index, trimmed replies; the fill rules, prose-method rule and 3 block samples as before. The restatement is 4b2's.
- **Run** (`run5e.py`): 4d's stage-1 labels, retired words and stages 3-6; one shared definition pass; verdicts saved per call. No pause or resume.
- **Fields** (`fields4d.json`, `fields5e.json`): every judged-different record of both runs, classed by all the fields its reason faults, my reading, one reader. A fault is put in the slot whose word holds the wrong statement. The 4d classes are new for this round, so they differ from `classes4d.json`.
- **Core-field accuracy:** records written that are not judged different on value, unit, subject or property. "Unclear" verdicts (54 in 4d, 7 in 5e) count as right; the code unit check is not counted.
- **Agreement**, over numbers kept by a record in both reads: *core* is subject, property, unit and value with their fields; *strict* adds method and conditions.

## Bench, rescored (no calls)

The 7 "key wrong" answers and both answers for `SpectralConditions` and `Arcudia2020.Conditions` are now accepted (`bench5c.py`). A3T (5d's trimmed replies) is unchanged: subject 84, property 96, conditions 95, method 98, mean 93.2%. A3 (5c) moves from 91.2% to 91.6% (conditions 96 to 98).

## 2104.10991 (r1 / r2)

| | 4d | 5e |
|---|---|---|
| Records written | 235 / 231 | 134 / 229 |
| Kept | 191 / 184 | 96 / 190 |
| Judged different | 38 / 44 | 35 / 39 |
| ... faulting subject | 6 / 13 | 0 / 4 |
| ... faulting property | 28 / 3 | 18 / 0 |
| ... faulting conditions | 2 / 27 | 7 / 18 |
| ... faulting method | 0 / 0 | 16 / 17 |
| ... faulting obs kind | 5 / 1 | 0 / 1 |
| ... faulting source | 2 / 1 | 0 / 1 |
| ... faulting value or unit | 0 / 0 | 0 / 0 |
| Core-field accuracy | 87% / 93% | 87% / 98% |
| Choice (Jaccard over kept numbers) | 0.69 | 0.48 |
| Agreement, core | 24% (36 of 153) | 27% (24 of 90) |
| Agreement, core, words only | 42% | 60% |
| Agreement, strict | 22% | 27% |
| Agreement, translation (4d's measure) | 53% | 60% |
| $ per read, stages 2-6, list price | 1.57 / 1.51 | 2.73 / 2.94 |

## 2103.17110 (r1 / r2)

| | 4d | 5e |
|---|---|---|
| Records written | 99 / 100 | 86 / 30 |
| Kept | 74 / 50 | 68 / 27 |
| Judged different | 23 / 49 | 17 / 3 |
| ... faulting value | 7 / 9 | 6 / 1 |
| ... faulting subject | 4 / 6 | 1 / 1 |
| ... faulting property | 4 / 23 | 5 / 0 |
| ... faulting conditions | 0 / 3 | 2 / 1 |
| ... faulting method | 9 / 1 | 8 / 0 |
| ... faulting obs kind | 3 / 0 | 0 / 0 |
| ... faulting source | 4 / 22 | 0 / 0 |
| ... faulting unit | 0 / 0 | 0 / 0 |
| Core-field accuracy | 85% / 62% | 86% / 93% |
| Choice (Jaccard over kept numbers) | 0.44 | 0.38 |
| Agreement, core | 14% (5 of 36) | 88% (23 of 26) |
| Agreement, core, words only | 14% | 88% |
| Agreement, strict | 6% | 88% |
| Agreement, translation (4d's measure) | 69% | 96% |
| $ per read, stages 2-6, list price | 1.57 / 1.55 | 3.13 / 2.86 |

## Ledger: every number by final reason

| 2104.10991 | 4d r1 | 4d r2 | 5e r1 | 5e r2 |
|---|---|---|---|---|
| record | 191 | 184 | 93 | 187 |
| condition of record | 0 | 0 | 3 | 3 |
| judge: different (incl. with unit) | 38 | 44 | 35 | 39 |
| no unit stated | 1 | 3 | 72 | 0 |
| no compile after repair | 1 | 0 | 27 | 0 |
| word not definable | 0 | 0 | 4 | 7 |
| other checks | 9 | 8 | 6 | 3 |
| all | 240 | 239 | 240 | 239 |

| 2103.17110 | 4d r1 | 4d r2 | 5e r1 | 5e r2 |
|---|---|---|---|---|
| record, condition or end of range of record | 74 | 50 | 68 | 27 |
| out of scope | 180 | 187 | 174 | 180 |
| no compile after repair | 13 | 29 | 55 | 110 |
| judge: different (incl. with unit, vacuous) | 23 | 49 | 17 | 3 |
| condition or end of range of a lost record | 13 | 17 | 15 | 21 |
| no unit stated | 17 | 0 | 0 | 0 |
| word not definable | 6 | 2 | 1 | 4 |
| other checks | 10 | 11 | 6 | 0 |
| all | 336 | 345 | 336 | 345 |

Unsplit reasons are in `results5e_tables.md`.

## Why the numbers look like this

- **Stage 4 was not shown all the definitions.** `defs_text` cuts at 30,000 characters and puts helper types last. All 192 of 5e's no-compile numbers were in batches whose definitions ran to 37,000-81,000 characters (4d: 36 of 43 in such batches). In 2103.17110's first batch of each read, `CarrierState.Host` starts past the cut, and the writer's reasons name it and others as undeclared. How many would compile with all definitions shown is not measured.
- **Sonnet proposes many more new words:** 519 proposals and 99 new words against 97 and 51. More distinct words per batch means longer definitions, and the definition pass cost $5.92 against $3.00.
- **One unit vote cost 72 numbers.** The band-gap table's block unit was voted "unstated" in r1 (2 samples of 3) and eV in r2 (2 of 3).
- **2103.17110's 88% is on the survivors.** r2 lost 110 numbers to compile failures, and only 26 numbers are compared.
- **2104.10991's core faults are mostly one field.** 18 of 22 are barrier heights or interaction energies recorded as `reactionEnergy`. Its 33 method faults are Q-Chem, basis and grid settings the judge found unsupported.
- **Agreement is still held down by subjects and properties.** On 2104.10991 about half the core disagreements are fields inside the same words (core 27% against 60% on words only).

## Predictions

| Prediction | Result |
|---|---|
| Choice and core agreement above 80% on 2104.10991 | Does not hold (0.48, 27%) |
| Judged different falls by over a third | Holds in count only (154 to 94); records written fell too, and the share went 23% to 20%. On 2104.10991 the count fell 10% |
| 2103.17110 stays lower | Choice yes (0.38 against 0.48); agreement no (88% against 27%, on 26 numbers) |

## Decisions (yours)

- **Show stage 4 every definition it needs.** Recommended: raise or remove the cut and rerun stages 4-6 on the saved stage 2 and words. It needs a runner change (3d's reuse path does not carry the block fields). My rough estimate is $3 to $5 of calls. Until then, 5e says little about kept counts.
- **Sonnet for stage 2:** not settled by this run.

## Cost

5e's calls: $17.59 imputed at list price (reads 11.66, shared definitions and grouping 5.92), against $9.20 for the same parts of 4d. Session's own tokens (Sonnet), measured before this report was written: 4.4M cache read, 0.25M cache write, 0.04M output, about $1.5.

Files: `run5e.py`, `report5e.py`, `rescore5e.py`, `results5e_tables.md`, `judge5e_list.md`, `fields4d.json`, `fields5e.json`; reads, replies and token logs in `~/organum-data/mat-read-5/5e/`.
