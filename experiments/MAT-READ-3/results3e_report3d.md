## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991, 2103.17110; reads: r1, r2

| Measure | 3c r1 | 3c r2 | 3d r1 | 3d r2 |
|---|---|---|---|---|
| Numbers (data or both) | 594 | 604 | 594 | 604 |
| Kept (record or condition of record) | 8 | 36 | 213 | 207 |
| Coverage per number | 1.3% | 6.0% | 35.9% | 34.3% |
| status: condition of lost record | 0 | 0 | 11 | 12 |
| status: condition of record | 0 | 0 | 1 | 4 |
| status: duplicate of item | 2 | 6 | 0 | 0 |
| status: failed check | 17 | 52 | 75 | 92 |
| status: no compile after 3 rounds | 54 | 130 | 0 | 0 |
| status: no compile after repair | 0 | 0 | 1 | 14 |
| status: no value stated | 23 | 14 | 0 | 0 |
| status: out of scope | 0 | 5 | 189 | 196 |
| status: record | 8 | 36 | 212 | 203 |
| status: record, other number of the sentence | 0 | 3 | 0 | 0 |
| status: word not definable | 490 | 358 | 105 | 83 |
| Records written / judged 'different' | 21 / 0 | 78 / 2 | 281 / 54 | 291 / 77 |
| Judge 'different' rate | 0.0% | 2.6% | 19.2% | 26.5% |
| $ of the read (imputed) | 0.43 | 0.64 | 1.60 | 1.66 |

| Agreement r1 vs r2 | 3c | 3d |
|---|---|---|
| Choice (Jaccard over kept numbers) | 0.22 (union 36) | 0.54 (union 267) |
| Translation (same property type, unit word and value, numbers kept by a record in both) | 8 of 8 | 92 of 142 |

| 3d, per read | 2104.10991 r1 | 2103.17110 r1 | 2104.10991 r2 | 2103.17110 r2 |
|---|---|---|---|---|
| roles from stage 2 | {"observation": 238, "condition": 5, "not a value": 15} | {"not a value": 174, "observation": 149, "condition": 13} | {"observation": 239, "condition": 5, "not a value": 15} | {"not a value": 181, "observation": 149, "condition": 15} |
| word proposals | 11 | 16 | 36 | 19 |
| unit proposals | 1 | 1 | 1 | 0 |
| methods text found (chars) | 1500 | 0 | 1500 | 0 |
| cells with glued citations (counted, not split) | 0 | 0 | 0 | 0 |
| compile rounds (checked / failing) | 162/8; 8/8; 8/0 | 120/9; 8/0 | 200/3; 3/0 | 105/22; 8/0 |
| records module compiled | True | True | True | True |
| unit check of records (ok / wrong / unchecked) | 58/6/98 | 17/7/95 | 88/9/103 | 14/3/74 |
| claims: proved / disproved / open / other | 2/0/0/36 | 4/2/1/53 | 5/0/1/32 | 6/4/1/47 |

Definition passes and grouping (imputed $): 1.1231; whole round: 0.0.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r2 S65.v3 "0,": **failed check**; condition of S65.v2, not written into its conditions
  > In both panels, the rs = 0 represents the exchange-only (high-density) limit, and we observe that MGGAC (rMGGAC) enhancement factor is independent on s (F MGGAC x = 1.174 for α = 0, and F MGGAC x = 1 for α = 1).
- 2103.17110 r2 T2r1c9.v1 "0.275": **failed check**; flagged by stage 6: judge
  > Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | ,
- 2104.10991 r2 S106.v5 "4.2": **word not definable**; stage 4: TM (Tao-Mo) is not in Jana2021.MetaXc2021, so FunctionalTag cannot express the conditions.
  > The performance of the rMG- GAC for BM20 is also better or comparable than the state-of-art GGA for solids, PBEsol (MAE 6.2 GPa)142 and meta-GGA revTPSS (MAE 8.7 GPa)142 and TM (MAE 4.2 GPa)77.
- 2104.10991 r1 S97.v43 "0.51": **word not definable**; stage 4: Kratzer2019.Slab needs the bulk crystal and the number of layers for the CO-adsorption surface. The sentence and methods give neither.
  > SCAN MGGAC rMGGAC Lattice constants MAE (m˚A) 38 51 38 MARE (%) 0.81 1.09 0.81 MAE of LC20 (m˚A) 25 45 30 Bulk moduli MAE (GPa) 7.5 11.5 8.5 MARE (%) 6.3 11.2 8.8 MAE of BM20 (GPa) 4.2 10.0 4.6 Cohesive energies MAE (eV/atom) 0.19 0.36 0.30 MARE (%) 4.80 9.29 8.11 MAE of COH20 (eV/atom) 0.11 0.38 0.
- 2103.17110 r1 S334.v4 "257": **out of scope**; not a value: Citation number (Ref. 257)
  > At a certain critical density ([  3.0 \ 10 R cm in Ref. 257), the system is reported to undergo a ferromagnetic-to-paramagnetic first-order phase transition 257 .
- 2103.17110 r2 S167.v3 "146": **out of scope**; not a value: citation reference 146
  > Koperski et al. found that many of these PL lines have anomalous g factors ranging from -4 to -13 146 .
- 2103.17110 r2 S109.v1 "4": **failed check**; flagged by stage 6: judge
  > For monolayer TMDCs, most of the works report the ‘bright’ A and B exciton g factors close to 4 using magnetoreflectance, transmittance and PL at liquid He temperatures, for out-of-plane applied magnetic
- 2104.10991 r2 S97.v32 "40.6": **failed check**; flagged by stage 6: judge
  > SCAN MGGAC rMGGAC Lattice constants MAE (m˚A) 38 51 38 MARE (%) 0.81 1.09 0.81 MAE of LC20 (m˚A) 25 45 30 Bulk moduli MAE (GPa) 7.5 11.5 8.5 MARE (%) 6.3 11.2 8.8 MAE of BM20 (GPa) 4.2 10.0 4.6 Cohesive energies MAE (eV/atom) 0.19 0.36 0.30 MARE (%) 4.80 9.29 8.11 MAE of COH20 (eV/atom) 0.11 0.38 0.
- 2103.17110 r1 S465.v1 "2,": **out of scope**; not a value: Part of the formula WS2.
  > However, in a layered semiconductor such as a monolayer WS 2, this is extremely small for the A excitons ( M 1.5 meV at 65 T)142 .
- 2103.17110 r2 S98.v1 "0.44": **failed check**; flagged by stage 6: judge
  > The g factor of electrons has been studied extensively as a function of well width and it increases monotonically from the bulk GaAs value of 0.44 to about 30.4 with reducing well thickness to 3 nm 133,155,156 .
