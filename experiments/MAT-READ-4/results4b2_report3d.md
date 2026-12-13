## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 576 | 584 |
| Kept (record or condition of record) | 8 | 36 | 212 | 210 |
| Coverage per number | 1.3% | 6.0% | 36.8% | 36.0% |
| status: condition of lost record | 0 | 0 | 7 | 7 |
| status: condition of record | 0 | 0 | 0 | 1 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: end of range of lost record | 0 | 0 | 6 | 5 |
| status: end of range of record | 0 | 0 | 1 | 3 |
| status: failed check | 17 | 52 | 134 | 139 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 0 |
| status: no compile after repair | 0 | 0 | 9 | 4 |
| status: no unit stated | 0 | 0 | 17 | 13 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 188 | 186 |
| status: record | 8 | 36 | 212 | 209 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 2 | 17 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 332 / 114 | 336 / 120 |
| Judge 'different' rate | 0.0% | 2.6% | 34.3% | 35.7% |
| $ of the read (imputed) | 0.43 | 0.64 | 3.13 | 3.21 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.41 (union 298) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 90 of 122 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"not a value": 188, "observation": 139, "condition": 9} | {"observation": 236, "condition": 3} | {"not a value": 186, "observation": 146, "condition": 13} |
| word proposals | 15 | 58 | 16 | 32 |
| unit proposals | 1 | 0 | 1 | 1 |
| methods text found (chars) | 922 | 0 | 922 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 233/7; 2/0 | 108/20; 16/0 | 220/3; 3/0 | 120/9; 5/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 149/3/76 | 15/8/81 | 151/3/66 | 22/8/86 |
| claims: proved / disproved / open / other | 1/0/0/36 | 4/1/0/55 | 1/0/0/38 | 1/1/3/53 |

Definition passes and grouping (imputed $): 3.7845; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T3r6c4.v1 "1.16": **failed check**; unit_from: text; flagged by stage 6: judge
  > Bulk TMDC [note a]: WS2 | 1.35 | 1.18 | 1.16 | 1.14
- 2104.10991 r2 T3r14c4.v1 "1.85": **failed check**; unit_from: text; flagged by stage 6: judge
  > Monolayers [note b]: WS2 | 1.58 [cite R162], 1.57 [cite R163] | 1.71 | 1.85 | 1.87
- 2104.10991 r1 T5r6c2.v1 "1.41": **failed check**; flagged by stage 6: judge
  > Main group thermochemistry (MGT): PA8 [note e] | 1.41 | 5.59 | 2.74
- 2103.17110 r1 S438.v2 "4.3": **no unit stated**; no unit stated
  > Solid lines in Fig. 17(f) are the numerical fits to the data using this model where the best fit parameters are   4.3, :  4.5 nm and ! ∗  0.2 V:.131 The A exciton binding energies determined using this treatment in various works are mentioned in Table 1.
- 2103.17110 r2 S184.v4 "170,206": **out of scope**; not a value: citation numbers 170, 206
  > [Figure 5] , the dark excitons in TMDC monolayers exhibit a fine structure doublet due to an exchange interaction which mixes the valleys and leads to a splitting H M 1 meV 170,181,206 . The low-energy state is dipole forbidden (N symmetry), while the higher state (“gray” exciton with NG symmetry) 
- 2103.17110 r2 S142.v4 "3.84": **word not definable**; unit_from: text; stage 4: The subject word names only the hBN-encapsulated WSe2 host, and the g-factor word carries no band. The sentence's band identity (the second conduction-band value) cannot be recorded.
  > 6 bands as 0.86 ± 0.1 (3.84 ± 0.1) and for the top valence band as 6.1 ± 0.1189 in an hBN-encapsulated WSe 2 monolayer.
- 2104.10991 r2 T3r11c4.v1 "1.78": **failed check**; unit_from: text; flagged by stage 6: judge
  > Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80
- 2103.17110 r1 S475.v17 "5": **out of scope**; not a value: part of a garbled reference range in the table text
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r2 S126.v3 "146": **out of scope**; unit_from: text; not a value: citation (ref 146)
  > The valley term was found to significantly contribute to the energies of the conduction and valence band states with a g factor of $@  1.5 ± 0.5 for the two materials 146 .
- 2104.10991 r2 T1r2c4.v1 "3.4": **failed check**; flagged by stage 6: judge
  > MAE | 3.7 | 10.5 | 3.4
