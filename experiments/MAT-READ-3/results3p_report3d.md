<!-- MAT-READ-3p: report3d.py run on ORG3D_D=~/organum-data/mat-read-3/3p. Its "3d" columns are 3p. Its "3c" columns are not comparable here: 3p relabelled from stage 1, and 2104.10991 is read from LaTeX. -->
## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 560 | 572 |
| Kept (record or condition of record) | 8 | 36 | 194 | 202 |
| Coverage per number | 1.3% | 6.0% | 34.6% | 35.3% |
| status: condition of lost record | 0 | 0 | 4 | 8 |
| status: condition of record | 0 | 0 | 9 | 8 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: failed check | 17 | 52 | 153 | 160 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 0 |
| status: no compile after repair | 0 | 0 | 30 | 25 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 161 | 171 |
| status: record | 8 | 36 | 185 | 194 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 18 | 6 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 337 / 109 | 353 / 108 |
| Judge 'different' rate | 0.0% | 2.6% | 32.3% | 30.6% |
| $ of the read (imputed) | 0.43 | 0.64 | 2.16 | 2.21 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.65 (union 235) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 90 of 148 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"observation": 149, "condition": 10, "not a value": 161} | {"observation": 236, "condition": 3} | {"not a value": 171, "observation": 148, "condition": 14} |
| word proposals | 7 | 13 | 4 | 19 |
| unit proposals | 1 | 1 | 1 | 0 |
| methods text found (chars) | 922 | 0 | 922 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 222/0 | 145/30; 0/0 | 236/6; 0/0 | 142/19; 0/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 99/47/76 | 20/8/87 | 104/50/76 | 17/2/104 |
| claims: proved / disproved / open / other | 9/0/2/26 | 4/1/4/51 | 4/2/1/32 | 5/1/2/45 |

Definition passes and grouping (imputed $): 2.3926; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T2r9c3.v1 "9.29": **failed check**; flagged by stage 6: unit
  > Cohesive energies: MARE (%) | 4.80 | 9.29 | 8.11
- 2104.10991 r2 T3r12c2.v2 "1.58": **failed check**; flagged by stage 6: judge
  > Monolayers [note b]: MoSe2 | 1.54 [cite R156], 1.58 [cite R157], 1.55 [cite R158] | 1.53 | 1.48 | 1.49
- 2104.10991 r1 T2r13c4.v1 "42.6": **failed check**; no unit word from stage 2; flagged by stage 6: unit
  > Band gaps: SBG31 | 38.1 | 40.7 | 42.6
- 2103.17110 r1 S425.v4 "129": **out of scope**; not a value: citation number (Ref. 129)
  > Fitting a nearly linear shift of 3s and 4s excitons at high magnetic fields in Figure 17(b) (moderately high-field limit i.e. ~1 or slightly larger), the authors determine an upper limit on the exciton reduced mass equal to 0.23 V: 129 (V: is the free electron mass).
- 2103.17110 r2 S167.v1 "-4": **failed check**; flagged by stage 6: judge
  > Koperski et al. found that many of these PL lines have anomalous g factors ranging from -4 to -13 146 .
- 2103.17110 r2 S97.v1 "6": **failed check**; flagged by stage 6: judge
  > The light- hole exciton g factor stays between 6 to 8 for this range of well widths 150 .
- 2104.10991 r2 T2r17c2.v1 "42.1": **failed check**; flagged by stage 6: unit
  > Adsorption energies: MARE (%) | 42.1 | 23.7 | 24.3
- 2103.17110 r1 S475.v16 "2287": **out of scope**; not a value: Extraction run-together of the 2s radius value 2 nm with citation 287, so no standalone value is present
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2104.10991 r2 T5r16c4.v1 "1.61": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): S22 [note o] | 0.92 | 1.20 | 1.61
- 2104.10991 r2 T1r2c2.v1 "3.7": **no compile after repair**; stage 4: The property needs `W3b.ErrorStatistic.Benchmarked.correlationEnergy` applied to a `W3b.CorrelationEnergyPerElectron`, and that structure's field `scope` has type `W3b.CorrelationEnergyPerElectron.Sco
  > MAE | 3.7 | 10.5 | 3.4
