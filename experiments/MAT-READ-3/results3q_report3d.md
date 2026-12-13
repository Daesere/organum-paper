## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 258 | 259 | 240 | 239 |
| Kept (record or condition of record) | 8 | 26 | 109 | 96 |
| Coverage per number | 3.1% | 10.0% | 45.4% | 40.2% |
| status: condition of lost record | 0 | 0 | 3 | 3 |
| status: failed check | 13 | 33 | 50 | 58 |
| status: no compile after repair | 0 | 0 | 0 | 3 |
| status: no unit stated | 0 | 0 | 77 | 79 |
| status: no value stated | 6 | 0 | 0 | 0 |
| status: out of scope | 0 | 5 | 0 | 0 |
| status: record | 8 | 26 | 109 | 96 |
| status: word not definable | 231 | 195 | 1 | 0 |
| Records written / judged 'different' | 21 / 0 | 59 / 0 | 159 / 38 | 154 / 51 |
| Judge 'different' rate | 0.0% | 0.0% | 23.9% | 33.1% |
| $ of the read (imputed) | 0.21 | 0.40 | 0.92 | 0.84 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.31 (union 26) | 0.74 (union 118) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 46 of 87 |

| 3d, per read | 2104.10991 r1 | 2104.10991 r2 |
|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"observation": 236, "condition": 3} |
| word proposals | 4 | 8 |
| unit proposals | 1 | 1 |
| methods text found (chars) | 922 | 922 |
| cells with glued citations (counted, not split) | 0 | 0 |
| compile rounds (checked / failing) | 159/15; 15/0 | 157/3; 0/0 |
| records module compiled | True | True |
| unit check of records (ok / wrong / unchecked) | 143/14/2 | 140/11/3 |
| claims: proved / disproved / open / other | 7/0/3/27 | 1/0/2/36 |

Definition passes and grouping (imputed $): 0.7584; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T3r9c5.v1 "0.76": **no unit stated**; no unit stated
  > Bulk TMDC [note a]: ZrSe2 | 1.2 | 0.51 | 0.80 | 0.76
- 2104.10991 r2 T3r13c2.v1 "1.10": **no unit stated**; no unit stated
  > Monolayers [note b]: MoTe2 | 1.10 [cite R159,R160], 1.02 [cite R161] | 1.12 | 1.08 | 1.09
- 2104.10991 r1 T2r14c4.v1 "0.27": **failed check**; flagged by stage 6: judge
  > Surface energies: MAE (eV) | 0.48 | 0.21 | 0.27
- 2104.10991 r2 T1r2c3.v1 "10.5": **no compile after repair**; stage 4: The property needs a CorrelationEnergyPerElectron, whose field scope has type W3b.CorrelationEnergyPerElectron.Scope. The definitions give no constructors for Scope, so the name ownSystem cannot be wr
  > MAE | 3.7 | 10.5 | 3.4
- 2104.10991 r2 T5r13c2.v1 "0.53": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): DI6 [note l] | 0.53 | 0.65 | 0.61
- 2104.10991 r2 T5r7c2.v1 "11.13": **failed check**; flagged by stage 6: judge
  > Main group thermochemistry (MGT): DC9/12 [note f] | 11.13 | 6.35 | 11.75
- 2104.10991 r2 T3r11c4.v1 "1.78": **no unit stated**; no unit stated
  > Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80
- 2104.10991 r2 S108.v1 "0.78": **failed check**; flagged by stage 6: judge
  > For comparison, we also show the TPSS and PBE data which gives an overall MARE of 0.78% and 0.28%, respectively.
- 2104.10991 r2 T5r5c2.v1 "4.43": **failed check**; flagged by stage 6: judge
  > Main group thermochemistry (MGT): IP13 [note d] | 4.43 | 8.04 | 5.73
- 2104.10991 r2 T3r6c3.v1 "1.18": **no unit stated**; no unit stated
  > Bulk TMDC [note a]: WS2 | 1.35 | 1.18 | 1.16 | 1.14
