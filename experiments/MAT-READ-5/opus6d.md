# MAT-READ-6d: entities declared once, a fixed menu of value shapes and relations

2026-12-14. Subscription route. Core: [Entity.lean](../../Organum/Core/Entity.lean), tested in [OrganumTest/Entity.lean](../../OrganumTest/Entity.lean). Spec: [task6d.md](task6d.md) (6b's plus the one added paragraph). Scripts: build6d.py, run6d.py, records6d.py, judge6d.py; hand picks in match6d.json. Replies and outputs: `~/organum-data/mat-read-5/6d/`. Two Opus reads (R1, R2) of 6b's eight sections from L0, against 6b's two Opus reads.

## Result

**The predictions failed. The two reads agree no more than in 6b, and accuracy is lower.**

- **Core agreement is 60%, as in 6b**, counting a narrower word as agreement. With identical words only, it fell from 19% to 0%.
- **Accuracy fell.** Core record right: 90% and 84%, against 95% and 95%. Each read has one systematic error.
- **The subject-word figures cannot be compared with 6b's.** Neither read used a library word for the kind of an entity. Each wrote its own catch-all `EntityKind` list, so the word judge compared one list with another, not one subject with another.
- **Formulas always agree; the free-text fields do not.** Where both reads gave a formula (198 pairs), it was the same in all 198. Phase and label were worded freely, so whole entities match or nest in only 33% of pairs.
- **The fixed menus held.** Paired observations got the same value shape in 94% of cases, and no record used the old `Obs`.

## The table

Pairs of numbers are read 1 / read 2. Agreement figures are over paired observations: 364 in 6b, 356 in 6d.

| Measure | 6b Opus | 6d |
|---|---|---|
| **Accuracy (6c field judge, the 100 sampled observations)** | | |
| Sampled observations found and judged | 87 / 83 | 84 / 83 |
| **Core record right** (subject, property, value, unit) | **95% / 95%** | **90% / 84%** |
| subject right | 98% / 100% | 100% / 88% |
| value right | 100% / 98% | 93% / 100% |
| method right (plus empty and nothing stated) | 61% (+37) / 88% (+11) | 93% (+4) / 93% (+6) |
| conditions right (plus empty and nothing stated) | 86% (+11) / 84% (+13) | 37% (+62) / 71% (+28) |
| **Agreement between the two reads: same / narrower / different** | | |
| Subject word (see above) | 35 / 28 / 37% | 0 / 72 / 28% |
| Entity, by identifying fields | 31 / 23 / 46% | 14 / 19 / 67% |
| Property word | 37 / 62 / 1% | 60 / 40 / 0% |
| Value (same number) | 96% | 87% |
| Unit (same dimension) | 98% | 98% |
| **Core agreement**, narrower counted (identical only) | **60% (19%)** | **60% (0%)** |
| Core agreement, entity also not different | 52% | 22% |
| Value shape the same | not recorded | 94% |
| **Records** | | |
| Observations | 470 / 442 | 487 / 433 |
| …with no number (category or trend) | 0 / 0 | 114 / 72 |
| Sections compiling first time, of 8 (after one repair) | 8 / 8 | 7 / 8 (8 / 8) |
| **Shapes used** | | |
| point / statistic / category | not applicable | 215, 128, 103 / 217, 111, 68 |
| parameter / trend / interval / bound | | 12, 11, 6, 5 / 12, 4, 7, 8 |
| count / series point / comparison | | 5, 2, 0 / 4, 2, 0 |
| **Relations used** | free-form | |
| compared with / part of / series of | | 149, 78, 8 / 145, 80, 22 |
| repeats / derived from / same entity | | 4, 4, 6 / 12, 4, 0 |
| **New declarations** (words; not entities) | 72 / 79 | 85 / 74 |
| Entities declared by name | not applicable | 126 / 120 |
| **Cost per read**, CLI $ (output tokens) | 11.70 / 11.63 (262k / 257k) | 10.41 / 11.79 (307k / 256k) |

**Entity matching across whole papers**, not only paired observations: the reads have 153 and 152 distinct entities. 32 match on formula, phase and label; 53 more match with one holding more than the other.

The entity row for 6b applies the same code to the strings and constructors inside 6b's subject values. 6b had no entity fields, so read that row as a rough baseline.

## Why accuracy fell

| Read | Core records wrong | Cause |
|---|---|---|
| R1 | 8 of 84 | 6 are one error: R1 reused a unit it had defined in an earlier section (10⁷ Pa) for the transition-pressure table but stored the numbers as if it were 10⁸ Pa. All six judged values from that table are 10 times too small. The other 2 are row labels that are swapped in the paper itself |
| R2 | 13 of 83 | 9 are one choice: R2 typed single samples, such as hBN-encapsulated WSe2, as `materialGroup` |

The same unit error accounts for 32 of the 48 value disagreements. Outside that table, the values agree in 95% of pairs.

Conditions "right" fell while "empty and nothing stated" rose. My inference is that what 6b put in conditions now sits in the entity's phase and label; I did not check this record by record.

## Ten subject disagreements, R1 against R2

I picked these by hand to cover the sections and the kinds of difference; they are not a random draw. Only 6 and 7 are about different things. In 5 the two reads cite different tables. The other seven name one thing two ways. Fields are shown as kind; formula; phase; label.

| # | Quote (section) | R1 | R2 |
|---|---|---|---|
| 1 | "b₁c = 0.0285764" (corr) | `functional`; label SCAN | `densityFunctional`; label SCAN |
| 2 | "MARE (%) 4.80 (SCAN)" (results) | `benchmarkSet`; "41 solids (Table II)" | `testSet`; "41 solids (LC, BM, COH)" |
| 3 | "MoSe2 0.96 (SCAN, bulk)" (solids) | `solid`; MoSe2; "bulk TMDC" | `solid`; MoSe2; "bulk"; "bulk TMDC" |
| 4 | "Pb … 13.7" (pressure) | `solid`; Pb | `solid`; Pb; label "solid under pressure-induced phase transition" |
| 5 | "TMAE & 4.08" (thermochemistry) | `benchmarkSet`; "all 16 molecular test sets of Table VI (TMAE)" | `testSet`; "the 16 molecular test sets of Table V" |
| 6 | "g_v = 1.5 ± 0.5 for the two materials" (2.1.1) | `materialGroup`; "WS2 and MoSe2 monolayers of Ref. 146" | `material`; WS2; monolayer; "Koperski et al. (ref146)" |
| 7 | dark-exciton line identifications (2.1.1) | `monolayer`; WSe2 | `emissionLines`; "dark exciton, dark trion and phonon-replica lines…" |
| 8 | "Table 1: MoS2 221 202" (2.3) | `monolayer`; MoS2; "hBN/MoS2/hBN monolayer"; "Table 1 row" | `materialGroup`; MoS2; monolayer; "Table 1 row: 1L hBN/MoS2/hBN" |
| 9 | "Rydberg excitons up to n = 4" (2.3) | `monolayer`; WSe2; "hBN-encapsulated monolayer"; "Ref. 129 sample (Fig. 17b)" | `material`; WSe2; monolayer; "hBN-encapsulated, Stier et al. 2018 (ref129)" |
| 10 | "g factors close to −4" (2.1.1) | `materialGroup`; "monolayer TMDCs (most works)" | `materialGroup`; "monolayer TMDCs" |

## What this points to

The shapes and relations are closed menus in the core, and the reads used them alike. The entity's kind and its phase and label are open, and that is where they diverge. A closed menu of entity kinds, and a rule for what goes in phase and in label, would be the next things to try. Both are core design, which this round was not to decide.

## Choices I made in the core

| Choice | Note |
|---|---|
| A new record type, `Organum.Report` | `Organum.Obs` is unchanged, so the frozen words still compile |
| For a statistic over a set, the subject is the set | |
| "Trend or fit parameter" is two constructors, `parameter` and `trend` | A trend can be stated with no number |
| "Count or proportion" is one constructor with an optional total | |
| Relations are a separate list, by entity and observation numbers | `derivedFrom` is no longer a field of the record |

## Departures and limits

| What | Why, and what it touches |
|---|---|
| R2's six new words from the transition-pressure section were not carried forward | Their module did not compile: the splitting code taken from 6b cut a doc comment. R2's four later sections did not see them |
| Some entities were not carried forward as entities | Those built by a helper function or held in a list, not declared by name. They are counted in the distinct-entity figures |
| Entities carry forward within a paper only; words across both | An entity is declared once per paper |
| Category and trend records cannot be paired or sampled | Pairing and the sample go by number, as in 6b and 6c. 186 records are outside the agreement and accuracy figures |
| The judges were not revalidated on the new record form | 6c's planted-error test was on `Obs` records |
| Judge prompts are 6c's, unchanged | The field prompt says a value is an integer; the record shows the shape around it |
| The extractor needed a higher recursion limit | The first listing silently missed records. After the fix, all 16 sections' record counts equal the replies' |
| Drawn numbers picked by hand | match6d.json, as in 6b |

## Cost and tokens

Recorded model calls: $28.89 CLI, imputed (two Opus reads $22.20, 17 calls; Sonnet judges $6.69, 209 calls). Nothing was billed to the API.

This session (Sonnet 5.5), up to writing this report: about 54k output, 195k cache write, 4.2M cache read, about $1.45 at the harness's price table.
