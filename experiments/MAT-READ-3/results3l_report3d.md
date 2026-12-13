## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 594 | 604 |
| Kept (record or condition of record) | 8 | 36 | 253 | 228 |
| Coverage per number | 1.3% | 6.0% | 42.6% | 37.7% |
| status: condition of lost record | 0 | 0 | 9 | 11 |
| status: condition of record | 0 | 0 | 8 | 11 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: failed check | 17 | 52 | 107 | 134 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 0 |
| status: no compile after repair | 0 | 0 | 50 | 23 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 173 | 192 |
| status: record | 8 | 36 | 245 | 217 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 2 | 16 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 351 / 90 | 348 / 121 |
| Judge 'different' rate | 0.0% | 2.6% | 25.6% | 34.8% |
| $ of the read (imputed) | 0.43 | 0.64 | 2.25 | 2.24 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.62 (union 283) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 81 of 171 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 238, "condition": 5, "not a value": 15} | {"not a value": 158, "observation": 165, "condition": 13} | {"observation": 239, "condition": 7, "not a value": 13} | {"not a value": 179, "observation": 151, "condition": 15} |
| word proposals | 9 | 24 | 11 | 11 |
| unit proposals | 1 | 1 | 1 | 2 |
| methods text found (chars) | 1500 | 0 | 1500 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 237/29; 24/23; 23/0 | 164/45; 0/0 | 230/3; 0/0 | 141/35; 15/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 97/9/126 | 16/4/99 | 99/6/122 | 19/6/96 |
| claims: proved / disproved / open / other | 4/0/0/34 | 2/1/2/55 | 2/1/1/34 | 3/4/0/51 |

Definition passes and grouping (imputed $): 19.983; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 T2r5c2.v1 "15.0": **failed check**; flagged by stage 6: judge
  > GaAs | 15.0 | 16.1 | 24.1 | 22.9
- 2104.10991 r2 T3r15c2.v1 "0.76": **failed check**; flagged by stage 6: judge
  > HB6k | 0.76 | 0.87 | 0.79
- 2104.10991 r1 T3r16c3.v1 "0.65": **failed check**; flagged by stage 6: judge
  > DI6l | 0.53 | 0.65 | 0.61
- 2103.17110 r1 S464.v1 "1": **out of scope**; not a value: part of a name: the 1s exciton state label
  > For a 2D exciton in a GaAs quantum well, Δ y  "1~# is about 2 meV at   10 T, and 7 meV at   20 T45 .
- 2103.17110 r2 S205.v4 "2,": **out of scope**; not a value: part of a formula (the 2 of WSe2)
  > [Figure 7]  Dark excitons are observed to exhibit larger g factors than the bright excitons 170,172–174,181,206 . The dark exciton g factors for the case of WSe 2, MoSe 2 and MoS 2 are found to be 9170,172,174,206,208  (approximately), 8.63 182 , and 6.5182 . From the atomic picture considering c
- 2103.17110 r2 S179.v3 "176,178,181,205,207": **out of scope**; not a value: reference numbers
  > For instance, emission lines corresponding to the dark excitons 170,182,185,204–206 , dark trions 176,178,181,205,207 , phonon replicas of spin- and momentum-forbidden dark excitons 179,180 , and phonon replicas of positive and negative dark trions 177,179,189,207,208 have been identified in monolay
- 2104.10991 r2 T3r7c4.v1 "2.74": **failed check**; flagged by stage 6: judge
  > PA8e | 1.41 | 5.59 | 2.74
- 2103.17110 r1 S475.v36 "15.45": **failed check**; flagged by stage 6: judge
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r2 S161.v2 "0.33": **word not definable**; stage 4: The method word W3c.LiteratureCopyMethod names one cited reference, but the sentence cites three (68, 135, 161) for the 0.33 value, and the source does not say which one it is copied from.
  > The g factor of electrons in GaAs quantum wells is known to change from its low temperature value of 0.44 to about 0.33 at room temperature 68,135,161 .
- 2104.10991 r2 S106.v2 "142": **out of scope**; not a value: reference number (ref. 142)
  > The performance of the rMG- GAC for BM20 is also better or comparable than the state-of-art GGA for solids, PBEsol (MAE 6.2 GPa)142 and meta-GGA revTPSS (MAE 8.7 GPa)142 and TM (MAE 4.2 GPa)77.
