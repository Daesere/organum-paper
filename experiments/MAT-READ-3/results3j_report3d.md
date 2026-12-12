Output of `report3d.py 2104.10991` with ORG3D_D set to 3j: every column headed "3d" below is the 3j run.

## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 258 | 259 | 258 | 259 |
| Kept (record or condition of record) | 8 | 26 | 120 | 161 |
| Coverage per number | 3.1% | 10.0% | 46.5% | 62.2% |
| status: condition of record | 0 | 0 | 0 | 1 |
| status: failed check | 13 | 33 | 31 | 54 |
| status: no value stated | 6 | 0 | 0 | 0 |
| status: out of scope | 0 | 5 | 15 | 15 |
| status: record | 8 | 26 | 120 | 160 |
| status: word not definable | 231 | 195 | 92 | 29 |
| Records written / judged 'different' | 21 / 0 | 59 / 0 | 146 / 14 | 210 / 39 |
| Judge 'different' rate | 0.0% | 0.0% | 9.6% | 18.6% |
| $ of the read (imputed) | 0.21 | 0.40 | 0.22 | 0.58 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.31 (union 26) | 0.48 (union 184) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 53 of 89 |

| 3d, per read | 2104.10991 r1 | 2104.10991 r2 |
|---|---|---|
| roles from stage 2 | null | null |
| word proposals | 11 | 36 |
| unit proposals | 1 | 1 |
| methods text found (chars) | 1500 | 1500 |
| cells with glued citations (counted, not split) | 0 | 0 |
| compile rounds (checked / failing) | 52/0 | 147/0 |
| records module compiled | True | True |
| unit check of records (ok / wrong / unchecked) | 37/9/100 | 88/9/113 |
| claims: proved / disproved / open / other | 2/0/0/36 | 5/0/1/32 |

Definition passes and grouping (imputed $): None; whole round: None.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T6r1c2.v1 "6.00": **failed check**; flagged by stage 6: digits
  > Monolayersb h-BN 5.80151, | 6.00152 | 4.80 | 5.39 | 5.33 | MoS2 1.86153, 1.80154, | 2.16155 | 1.83 | 1.78 | 1.80 | MoSe2 1.54156, 1.58157, | 1.55158 | 1.53 | 1.48 | 1.49 | MoTe2 1.10159,160, | 1.02161 | 1.12 | 1.08 | 1.09 | WS2 1.58162, | 1.57163 | 1.71 | 1.85 | 1.87 | WSe2 1.66164,165 | 1.41 | 1.51
- 2104.10991 r1 T3r12c2.v1 "7.31": **word not definable**; stage 4: PPS5Benchmark.SetName has only s22 and pps5, so the HTBH38 set cannot be written as the subject.
  > HTBH38i | 7.31 | 2.86 | 5.13
- 2104.10991 r2 T1r7c4.v1 "1.03": **failed check**; flagged by stage 6: judge
  > MoSe2 | 1.1 | 0.96 | 1.03 | 1.02
- 2104.10991 r2 T6r1c23.v1 "1.71": **failed check**; flagged by stage 6: judge
  > Monolayersb h-BN 5.80151, | 6.00152 | 4.80 | 5.39 | 5.33 | MoS2 1.86153, 1.80154, | 2.16155 | 1.83 | 1.78 | 1.80 | MoSe2 1.54156, 1.58157, | 1.55158 | 1.53 | 1.48 | 1.49 | MoTe2 1.10159,160, | 1.02161 | 1.12 | 1.08 | 1.09 | WS2 1.58162, | 1.57163 | 1.71 | 1.85 | 1.87 | WSe2 1.66164,165 | 1.41 | 1.51
- 2104.10991 r1 T3r16c2.v1 "0.53": **word not definable**; stage 4: PPS5Benchmark.SetName has only s22 and pps5, so the DI6 set cannot be written as the subject.
  > DI6l | 0.53 | 0.65 | 0.61
- 2104.10991 r1 S85.v2 "0.28": **word not definable**; stage 4: The value is for the PBE functional. Jana2021.Conditions2021 and the functional field of MeanAbsoluteRelativeError name only SCAN, MGGAC and rMGGAC, so PBE cannot be expressed.
  > For comparison, we also show the TPSS and PBE data which gives an overall MARE of 0.78% and 0.28%, respectively. 5
- 2104.10991 r1 S110.v7 "5,": **out of scope**; not a value: Figure number (Fig. 5)
  > [FIG. 6] Shown is the calculated versus experimental band gap for SCAN and rMGGAC functionals for 40 bulk solids considered in this work. We do not show MGGAC as its band gaps are practically same as rMGGAC. GGA PBEsol (MAE 0.25 eV/atom) 142 and TM meta- GGA semilocal functionals (MAE 0.28 eV/atom)7
- 2104.10991 r1 T4r4c4.v1 "11.0": **failed check**; no unit word from stage 2; flagged by stage 6: unit
  > MAREa | 11.3 | 48.5 | 11.0
- 2104.10991 r1 T3r21c4.v1 "3.98": **word not definable**; stage 4: PPS5Benchmark.SetName has only s22 and pps5, so the TMAE set cannot be written as the subject.
  > TMAE | 4.08 | 3.66 | 3.98
- 2104.10991 r1 T3r13c4.v1 "5.29": **word not definable**; stage 4: PPS5Benchmark.SetName has only s22 and pps5, so the NHTBH38 set cannot be written as the subject.
  > NHTBH38j | 7.88 | 4.95 | 5.29
