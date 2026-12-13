## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 258 | 259 | 240 | 239 |
| Kept (record or condition of record) | 8 | 26 | 107 | 153 |
| Coverage per number | 3.1% | 10.0% | 44.6% | 64.0% |
| status: condition of lost record | 0 | 0 | 3 | 3 |
| status: failed check | 13 | 33 | 47 | 21 |
| status: no compile after repair | 0 | 0 | 15 | 0 |
| status: no unit stated | 0 | 0 | 63 | 62 |
| status: no value stated | 6 | 0 | 0 | 0 |
| status: out of scope | 0 | 5 | 0 | 0 |
| status: record | 8 | 26 | 107 | 153 |
| status: word not definable | 231 | 195 | 5 | 0 |
| Records written / judged 'different' | 21 / 0 | 59 / 0 | 154 / 41 | 174 / 11 |
| Judge 'different' rate | 0.0% | 0.0% | 26.6% | 6.3% |
| $ of the read (imputed) | 0.21 | 0.40 | 0.68 | 0.72 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.31 (union 26) | 0.64 (union 159) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 90 of 101 |

| 3d, per read | 2104.10991 r1 | 2104.10991 r2 |
|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"observation": 236, "condition": 3} |
| word proposals | 11 | 12 |
| unit proposals | 1 | 1 |
| methods text found (chars) | 922 | 922 |
| cells with glued citations (counted, not split) | 0 | 0 |
| compile rounds (checked / failing) | 169/15; 0/0 | 174/0 |
| records module compiled | True | True |
| unit check of records (ok / wrong / unchecked) | 128/6/20 | 143/11/20 |
| claims: proved / disproved / open / other | 3/0/3/31 | 3/0/1/35 |

Definition passes and grouping (imputed $): 0.7212; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T5r18c2.v1 "4.08": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): TMAE | 4.08 | 3.66 | 3.98
- 2104.10991 r1 T4r4c2.v1 "100.0": **failed check**; flagged by stage 6: judge
  > SiC | 100.0 | 69.1 | 69.2 | 61.6
- 2104.10991 r2 T3r10c4.v1 "5.39": **no unit stated**; no unit stated
  > Monolayers [note b]: h-BN | 5.80 [cite R151], 6.00 [cite R152] | 4.80 | 5.39 | 5.33
- 2104.10991 r1 T4r8c5.v1 "3.7": **failed check**; flagged by stage 6: judge
  > BN | 5.0 | 6.1 | 4.4 | 3.7
- 2104.10991 r1 T2r2c3.v1 "51": **no compile after repair**; stage 4: The conditions slot is typed W3c.LatticeConstantMAE.Benchmark, and no Organum.Conditions instance is declared for that type in the definitions. The compiler error is about the type, so changing the va
  > Lattice constants: MAE (mÅ) | 38 | 51 | 38
- 2104.10991 r1 T3r8c3.v1 "1.12": **no unit stated**; no unit stated
  > Bulk TMDC [note a]: ZrS2 | 1.68 | 1.12 | 1.38 | 1.36
- 2104.10991 r1 T5r18c2.v1 "4.08": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): TMAE | 4.08 | 3.66 | 3.98
- 2104.10991 r1 T5r7c2.v1 "11.13": **failed check**; flagged by stage 6: judge
  > Main group thermochemistry (MGT): DC9/12 [note f] | 11.13 | 6.35 | 11.75
- 2104.10991 r1 T4r6c5.v1 "13.1": **failed check**; flagged by stage 6: judge
  > Pb | 14.0 | 22.2 | 13.7 | 13.1
- 2104.10991 r2 T3r11c4.v1 "1.78": **no unit stated**; no unit stated
  > Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80
