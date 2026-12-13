## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 576 | 584 |
| Kept (record or condition of record) | 8 | 36 | 268 | 186 |
| Coverage per number | 1.3% | 6.0% | 46.5% | 31.8% |
| status: condition of lost record | 0 | 0 | 8 | 7 |
| status: condition of record | 0 | 0 | 0 | 4 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: end of range of lost record | 0 | 0 | 3 | 4 |
| status: end of range of record | 0 | 0 | 4 | 3 |
| status: failed check | 17 | 52 | 102 | 148 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 1 |
| status: no compile after repair | 0 | 0 | 0 | 39 |
| status: no unit stated | 0 | 0 | 3 | 6 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 178 | 183 |
| status: record | 8 | 36 | 268 | 182 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 10 | 7 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 363 / 89 | 272 / 89 |
| Judge 'different' rate | 0.0% | 2.6% | 24.5% | 32.7% |
| $ of the read (imputed) | 0.43 | 0.64 | 3.17 | 2.96 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.47 (union 306) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 99 of 144 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"not a value": 178, "observation": 146, "condition": 12} | {"observation": 236, "condition": 3} | {"not a value": 183, "observation": 149, "condition": 13} |
| word proposals | 89 | 23 | 22 | 56 |
| unit proposals | 1 | 0 | 0 | 0 |
| methods text found (chars) | 922 | 0 | 922 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 225/0 | 138/7; 7/0 | 183/1; 1/1; 1/1; 1/1 | 129/43; 4/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 148/0/77 | 18/12/108 | 108/0/74 | 18/7/65 |
| claims: proved / disproved / open / other | 6/0/1/30 | 6/0/2/52 | 4/1/1/33 | 2/0/2/54 |

Definition passes and grouping (imputed $): 3.3314; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T4r5c3.v1 "16.1": **failed check**; flagged by stage 6: judge
  > GaAs | 15.0 | 16.1 | 24.1 | 22.9
- 2103.17110 r2 S97.v2 "8": **end of range of record**; unit_from: text
  > The light- hole exciton g factor stays between 6 to 8 for this range of well widths 150 .
- 2103.17110 r1 S96.v6 "25": **failed check**; condition of S96.v4, not written into its conditions
  > For instance, the heavy- hole exciton g factor in GaAs QW is negative for small well widths (about 2 for a well width of 2 nm), while it changes sign for a well width of around 6 nm, and approaches a value of about +1 for large well widths ( 2 25 nm)136,150 .
- 2103.17110 r1 S475.v32 "7.7": **failed check**; flagged by stage 6: judge
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r2 S247.v2 "13": **end of range of lost record**; 
  > On the other hand, a few works identify dark trion phonon replicas on the basis of their specific g factors (lying between 9 and 13 ), their emission energy positions with respect to the dark trions and their chirality using magneto PL spectroscopy (see Figure 10) 177,179,207,208 .
- 2103.17110 r2 S205.v12 "8": **out of scope**; unit_from: text; not a value: figure number (Figure 8)
  > [Figure 7]  Dark excitons are observed to exhibit larger g factors than the bright excitons 170,172–174,181,206 . The dark exciton g factors for the case of WSe 2, MoSe 2 and MoS 2 are found to be 9170,172,174,206,208  (approximately), 8.63 182 , and 6.5182 . From the atomic picture considering c
- 2104.10991 r2 T5r14c4.v1 "1.19": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): PPS5 [note m] | 0.72 | 0.67 | 1.19
- 2104.10991 r2 T1r2c4.v1 "3.4": **failed check**; flagged by stage 6: judge
  > MAE | 3.7 | 10.5 | 3.4
- 2103.17110 r2 S205.v1 "7": **out of scope**; unit_from: text; not a value: figure number (Figure 7)
  > [Figure 7]  Dark excitons are observed to exhibit larger g factors than the bright excitons 170,172–174,181,206 . The dark exciton g factors for the case of WSe 2, MoSe 2 and MoS 2 are found to be 9170,172,174,206,208  (approximately), 8.63 182 , and 6.5182 . From the atomic picture considering c
- 2104.10991 r2 S108.v2 "0.28": **word not definable**; stage 4: W3c.MeanAbsoluteRelativeError's functional field is Jana2021.MetaXc2021, which has no PBE constructor, so PBE cannot be named. Its benchmarked field type is also undefined.
  > For comparison, we also show the TPSS and PBE data which gives an overall MARE of 0.78% and 0.28%, respectively.
