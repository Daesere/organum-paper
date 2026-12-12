## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 594 | 604 |
| Kept (record or condition of record) | 8 | 36 | 163 | 220 |
| Coverage per number | 1.3% | 6.0% | 27.4% | 36.4% |
| status: condition of lost record | 0 | 0 | 13 | 13 |
| status: condition of record | 0 | 0 | 2 | 5 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: failed check | 17 | 52 | 85 | 90 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 0 |
| status: no compile after repair | 0 | 0 | 39 | 13 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 194 | 199 |
| status: record | 8 | 36 | 161 | 215 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 100 | 69 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 243 / 71 | 302 / 77 |
| Judge 'different' rate | 0.0% | 2.6% | 29.2% | 25.5% |
| $ of the read (imputed) | 0.43 | 0.64 | 1.73 | 2.02 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.49 (union 253) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 102 of 122 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 238, "condition": 5, "not a value": 15} | {"not a value": 172, "observation": 152, "condition": 12} | {"observation": 239, "condition": 5, "not a value": 15} | {"not a value": 184, "observation": 148, "condition": 13} |
| word proposals | 8 | 15 | 12 | 17 |
| unit proposals | 1 | 0 | 1 | 1 |
| methods text found (chars) | 1500 | 0 | 1500 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 154/19; 19/0 | 128/42; 3/0 | 212/24; 24/0 | 103/22; 9/6; 6/6; 6/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 75/3/76 | 17/8/64 | 94/6/112 | 18/6/66 |
| claims: proved / disproved / open / other | 5/2/2/29 | 4/2/1/53 | 2/2/2/32 | 3/0/2/53 |

Definition passes and grouping (imputed $): 1.1577; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2103.17110 r1 S475.v34 "14.3": **no compile after repair**; stage 4: W3c.HBNEncapsulatedHost.Encapsulant has no constructors in the given definitions.
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r2 S475.v26 "2.7": **no compile after repair**; stage 4: The subject is W3n.MonolayerTmdcSample, whose compound field has type MonolayerTmdcSample.Compound and whose environment field has type MonolayerTmdcSample.Environment. Neither of these types is among
  > Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
- 2103.17110 r1 T2r1c7.v1 "142": **out of scope**; stage 4: In the table row, 142 follows 410 in the same citation pattern as the other entries (value then reference number), so it reads as the reference number 142 and not a second binding energy. It is not wr
  > Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | ,
- 2104.10991 r1 S97.v24 "8.11": **word not definable**; stage 4: W3c.BenchmarkConditions.setName needs the COH41 set's number in the paper's list of sets (SetName.id : Nat), and the text names COH41 without giving a number.
  > SCAN MGGAC rMGGAC Lattice constants MAE (m˚A) 38 51 38 MARE (%) 0.81 1.09 0.81 MAE of LC20 (m˚A) 25 45 30 Bulk moduli MAE (GPa) 7.5 11.5 8.5 MARE (%) 6.3 11.2 8.8 MAE of BM20 (GPa) 4.2 10.0 4.6 Cohesive energies MAE (eV/atom) 0.19 0.36 0.30 MARE (%) 4.80 9.29 8.11 MAE of COH20 (eV/atom) 0.11 0.38 0.
- 2103.17110 r1 S264.v4 "12": **out of scope**; not a value: A figure number (Figure 12(b)).
  > This was used as a fingerprint in the discovery of interlayer excitons in the reflectance spectrum of a 2H-stacked bulk TMDC (g factor of 34 ± 0.5 in bulk MoTe 2, see Figure 12(b))143 , and later on in a bilayer and trilayer 2H-MoS 2239 .
- 2104.10991 r2 T4r4c3.v1 "48.5": **failed check**; no unit word from stage 2; no record could be written (number, unit word or types)
  > MAREa | 11.3 | 48.5 | 11.0
- 2104.10991 r2 T1r11c2.v1 "1.2": **failed check**; flagged by stage 6: judge
  > ZrSe2 | 1.2 | 0.51 | 0.80 | 0.76
- 2103.17110 r1 S484.v2 "70": **failed check**; flagged by stage 6: judge
  > The disagreement is the strongest for MoSe 2 (up to 70% deviation) where the calculations predict a value of 0.27 V: 163 .
- 2103.17110 r2 S491.v1 "2017": **out of scope**; not a value: Year of discovery (2017).
  > Research in the area of layered materials got another boost in 2017 with the discovery of a ferromagnetic ordered state in monolayers of Cr-trihalide CrI 3 (Curie Temperature  45 K)113 , and bilayers of Cr 2Ge 2Te 6 (  30 K)115 .
- 2103.17110 r1 S386.v1 "260": **failed check**; flagged by stage 6: judge
  > The data is used to determine the decay time of the coherent light emission i.e. c ∗  260 fs .
