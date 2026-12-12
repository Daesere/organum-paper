# MAT-READ-3e (subscription): two papers, two reads, and the definitions ablation

Written for: Thomas. Everything ran on the subscription (`ORG_ROUTE=sub`, no API key in the environment), output in `~/organum-data/mat-read-3/3e`. Main run: 2104.10991 and 2103.17110, r1 and r2, all stages, imputed $4.38 (definition pass $1.12 of it). Old-defs arm: 2104.10991 r1 with `ORG3D_DEFS=old ORG3D_REUSE=1` on 3e r1's stage 2 and words, imputed $0.25. The usage limit never triggered. You gave the weekly allowance as about 5% of max and enough for the run, which is below the 20% stop in the brief; I went on because of that answer. Subscription % used was not measured (no figure in `claude -p` replies).

Code changes of this round (921e6dd): `reference_count` also reads lists in the form "196 G. Kresse ..." (both papers use it; it returned 0 before, so `unglue` never ran); `unglue` needs 2 or 3 extra digits; `ORG3D_DEFS=old`; report3d counts kept numbers one by one. The new `report3e.py` makes the per-paper tables. Tables as printed: `results3e_tables.md` (per paper) and `results3e_report3d.md` (report3d on both papers, both reads; its "3d" columns are 3e here).

## 2104.10991

| | 3c r1 | 3d r1 (API) | 3e r1 | 3e r2 | 3e r1 old defs |
|---|---|---|---|---|---|
| Numbers | 258 | 258 | 258 | 259 | 258 |
| Kept | 8 | 19 | 133 | 161 | 33 |
| Kept % | 3.1% | 7.4% | 51.6% | 62.2% | 12.8% |
| Records written | 21 | 27 | 162 | 200 | 39 |
| Judged different | 0 | 8 | 18 | 30 | 0 |
| failed check | 13 | 8 | 34 | 43 | 6 |
| no compile after repair | 0 | 195 | 0 | 0 | 177 |
| word not definable | 231 | 16 | 76 | 39 | 22 |
| out of scope | 0 | 16 | 15 | 15 | 15 |
| condition of lost record | 0 | 4 | 0 | 1 | 5 |
| unglued cells | n/a | 0 | 7 | 7 | 7 |
| Imputed $ | 0.21 | 0.31 | 0.84 | 0.98 | 0.25 |

## 2103.17110

| | 3c r1 | 3e r1 | 3e r2 |
|---|---|---|---|
| Numbers | 336 | 336 | 345 |
| Kept | 0 | 80 | 46 |
| Kept % | 0.0% | 23.8% | 13.3% |
| Records written | 0 | 119 | 91 |
| Judged different | 0 | 36 | 47 |
| failed check | 4 | 41 | 49 |
| no compile after repair | 0 | 1 | 14 |
| word not definable | 259 | 29 | 44 |
| out of scope | 0 | 174 | 181 |
| condition of lost record | 0 | 11 | 11 |
| Imputed $ | 0.22 | 0.76 | 0.69 |

(3c r1's other losses on 2103.17110 were "no compile after 3 rounds" 54, "no value stated" 17 and "duplicate" 2.)

2103.17110: "not a value" is 174 of 336 numbers in r1 (51.8%) and 181 of 345 in r2 (52.5%), and no methods heading was found (methods chars 0, both reads).

## Agreement, r1 against r2 (kept numbers; translation among numbers kept by a record in both)

| | choice (Jaccard) | translation (same property type, unit word, value) |
|---|---|---|
| 2104.10991 | 0.58 (union 182) | 59 of 105 |
| 2103.17110 | 0.45 (union 85) | 33 of 37 |
| both papers (report3d) | 0.54 (union 267) | 92 of 142 (3c: 0.22, 8 of 8) |

## Answers

**How much of the gain is the definitions fix.** On the same stage 2 and words (3e r1, same route), the new definitions keep 133 and the old ones 33 of 258; 177 numbers fail to compile with the old ones against 0 with the new. So the definitions account for about 100 kept numbers. The route cannot explain much: the API run's 19 kept to the old-defs arm's 33 is +14, and that step also changed the words (3e's own stage 2 and definitions). The gain is not from the route.

**Predictions.** 2104.10991 stays above 50% kept (51.6% and 62.2%): held, r1 only just. The old-defs arm loses most of it to "no compile after repair" (177): held. 2103.17110 is lower (23.8%, 13.3%): held, driven by half its numbers being "not a value" and by r2 losing 14 to "no compile".

**Read to read.** 2104.10991 r1 and r2 differ by 28 kept numbers (133 against 161) and by 37 in "word not definable" (76 against 39): the definition pass is not stable between reads. The judge calls 11% (r1) and 15% (r2) of 2104.10991's records different, and 30% (r1) and 52% (r2) of 2103.17110's.

**1. 170 against 174.** The report counted kept numbers as distinct (candidate, digits) pairs, so numbers of one sentence with the same digits merged. The four are in S97: S97.v3 "38" (same digits as v1), S97.v43 "0.51" (as v2 "51"), S97.v6 "0.81" (as v4), S97.v37 "0.48" (as v22 "4.80"). The bug was in the report's count; it now counts numbers one by one (the (candidate, digits) key stays for the r1-r2 comparison, where it is wanted). Corrected: 174 kept in that rerun.

**2. Unglue.** In 2104.10991's table T6 the seven cells T6r1c2 "6.00152", c7 "2.16155", c12 "1.55158", c17 "1.02161", c22 "1.57163", c31 "1.44166", c36 "1.12167" have 5 decimals where the table's other cells have 2 (T6: 24 cells with 2 decimals, 7 with 5; 77% share). The rule held for all seven (suffix 152 to 167, the paper has 198 references). The code missed them because `reference_count` returned 0: the reference list is written "196 G. Kresse ..." with no brackets or dot, and the paper has no "References" heading. 2103.17110 has the same list form (301 entries). Fixed in `reference_count`; the 3e reads split all seven (value 6.00, 2.16, 1.55, ...). In 2103.17110 the fix would also have split "0.275" and "0.175" (T2r1c9, c30; a 2-decimal table, suffix 5 within the 301 references), which are real values; I therefore made `unglue` require 2 or 3 extra digits, which leaves the cost that a glued single-digit reference (1 to 9) is not split. Cells like "1.10159,160," carry a trailing comma and are still dropped by the parser (counted as 0 glued cells in this paper).

**3. Compile losses (reported, not fixed).** In 3c's second definition pass `W3c.MGGACFunctional` was defined as a bare method word with `instance : Organum.ObsMethod MGGACFunctional`, and nothing else. Stage 2 (the reused first 3d run) named it as the subject of the S26, S27 and S65 numbers, and `Organum.Subject W3c.MGGACFunctional` has no instance. For the T2r2/T2r3 pressure cells, `W3c.TransitionPressure` was defined with `instance : Organum.Conditions TransitionPressure` only (its docstring says it "fills the conditions slot"); stage 2 gave it as the property, and the message is `Check.lean:211:21: error(lean.synthInstanceFailed): failed to synthesize instance of type class Organum.Property W3c.TransitionPressure`. In both cases a word defined for one slot was used in another by stage 2; 3e's own words no longer fail this way (0 "no compile" in 3e r1 and r2 of 2104.10991).
