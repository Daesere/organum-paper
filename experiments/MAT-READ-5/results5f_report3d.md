## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 576 | 584 |
| Kept (record or condition of record) | 8 | 36 | 263 | 302 |
| Coverage per number | 1.3% | 6.0% | 45.7% | 51.7% |
| status: condition of lost record | 0 | 0 | 4 | 6 |
| status: condition of record | 0 | 0 | 10 | 10 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: end of range of lost record | 0 | 0 | 1 | 1 |
| status: end of range of record | 0 | 0 | 7 | 7 |
| status: failed check | 17 | 52 | 72 | 78 |
| status: no compile after 3 rounds | 54 | 130 | 1 | 1 |
| status: no unit stated | 0 | 0 | 1 | 0 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 174 | 180 |
| status: record | 8 | 36 | 253 | 292 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 53 | 9 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 324 / 57 | 369 / 68 |
| Judge 'different' rate | 0.0% | 2.6% | 17.6% | 18.4% |
| $ of the read (imputed) | 0.43 | 0.64 | 6.25 | 6.38 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.67 (union 331) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 153 of 216 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 237, "condition": 3} | {"not a value": 174, "observation": 151, "condition": 11} | {"observation": 236, "condition": 3} | {"not a value": 180, "observation": 152, "condition": 13} |
| word proposals | 232 | 108 | 132 | 119 |
| unit proposals | 1 | 0 | 1 | 0 |
| methods text found (chars) | 922 | 0 | 922 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 185/1; 1/1; 1/1; 1/1 | 140/0 | 229/0 | 141/1; 1/1; 1/1; 1/1 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 151/6/27 | 24/8/108 | 151/3/75 | 24/8/108 |
| claims: proved / disproved / open / other | 5/0/1/31 | 3/1/1/55 | 8/0/0/31 | 5/2/0/51 |

Definition passes and grouping (imputed $): 0.474; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2103.17110 r2 S157.v2 "1.7": **no compile after 3 rounds**; unit_from: text
  > One puzzle which is a topic of discussion in the community is that the g factor of A excitons in MoS2 monolayer encapsulated with hBN has been found to deviate significantly from the value of 4,182,201,202 where the values as low as 1.7 are obtained 201 .
- 2103.17110 r2 S205.v4 "2,": **out of scope**; unit_from: text; not a value: part of the formula WSe2
  > [Figure 7]  Dark excitons are observed to exhibit larger g factors than the bright excitons 170,172–174,181,206 . The dark exciton g factors for the case of WSe 2, MoSe 2 and MoS 2 are found to be 9170,172,174,206,208  (approximately), 8.63 182 , and 6.5182 . From the atomic picture considering c
- 2104.10991 r1 T3r11c3.v1 "1.83": **word not definable**; the definition of its method, conditions word did not compile
  > Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80
- 2103.17110 r1 S475.v9 "202": **out of scope**; not a value: citation number 202
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r2 S427.v5 "131": **out of scope**; not a value: citation number
  > In Figure 16(d), the high-field limit (  ≫ 1) of 9s, 10s and 11s Rydberg states in hBN-encapsulated WSe 2 monolayer is used to determine a reduced mass of 0.2 V: 131 .
- 2103.17110 r2 S334.v3 "257": **out of scope**; not a value: reference number
  > At a certain critical density ([  3.0 \ 10 R cm in Ref. 257), the system is reported to undergo a ferromagnetic-to-paramagnetic first-order phase transition 257 .
- 2103.17110 r2 S184.v5 "168,170": **out of scope**; not a value: reference numbers
  > [Figure 5] , the dark excitons in TMDC monolayers exhibit a fine structure doublet due to an exchange interaction which mixes the valleys and leads to a splitting H M 1 meV 170,181,206 . The low-energy state is dipole forbidden (N symmetry), while the higher state (“gray” exciton with NG symmetry) 
- 2103.17110 r1 S498.v7 "2": **out of scope**; not a value: part of the formula WSe2
  > [Figure 19] (a) Hysteresis loops of monolayer (1L), 2L and 3L thick layered magnet CrI 3, measured using MOKE spectroscopy. Y§ is the measured Kerr rotation. (b) Heterostructure made from 10 nm CrI 3 and monolayer WSe 2 sandwiched between thin layers of hBN. An exchange field of about 13 T has been 
- 2103.17110 r2 S315.v2 "146,": **out of scope**; not a value: reference number
  > [Figure 3] (a) and (b). In Ref. 146, the authors assumed a Boltzmann distribution of carriers (low-doping-density regime) in the conduction bands of doped monolayers of WS 2 and MoSe 2, and studied the valley polarization of trions in the magnetic field. It was used to determine the lower conduction
- 2104.10991 r2 T5r18c4.v1 "3.98": **failed check**; flagged by stage 6: judge
  > Non-covalent interactions (NCI): TMAE | 4.08 | 3.66 | 3.98
