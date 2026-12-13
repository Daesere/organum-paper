# MAT-READ-3n step 2: 30 judged-"different" records of 3l (seed 0), read against the sentence

The question for each: is the record really different from what the paper says? "Judge wrong" means the record is right.
Read by Claude (Sonnet 5.5) against the sentence, table row and paragraph the judge saw; no other model call.

**Judge right 25, judge wrong 5, unclear 0.** The numbers in brackets are those of `judge3n_list.md`.

1. [99] **2104.10991/r2/S97.v43**: **judge wrong**. Reference 80 is the source of the copied value and the record stores it as such; the restatement turned it into a comparison reference.
   - sentence or row: SCAN MGGAC rMGGAC Lattice constants MAE (m˚A) 38 51 38 MARE (%) 0.81 1.09 0.81 MAE of LC20 (m˚A) 25 45 30 Bulk moduli MAE (GPa) 7.5 11.5 8.5 MARE (%) 6.3 11.2 8.8 MAE of BM20 (GPa) 4.2 10.0 4.6 Cohesive energies MAE (eV/atom) 0.19 0.36 0.30 MARE (%) 4.80 9.29 8.11 MAE of COH20 (eV/atom) 0.11 0.38 0.27 Band gaps MAE (eV) 1.1 0.8 0.5 MARE (%) 39.2 40.6 43.3 SBG31 38.1 40.7 42.6 Surface energies MAE 
   - restatement: For the adsorption energy benchmark, the wide mean absolute error of the SCAN functional, computed against reference value 80, is 0.51 J/m2.
   - judge: Ref. 80 is a citation, not a reference value; the qualifier 'wide' is also unsupported.
2. [195] **2103.17110/r2/S438.v2**: **judge right**. 4.3 is a fitted average dielectric constant of the surrounding layers, not WSe2's.
   - sentence or row: Solid lines in Fig. 17(f) are the numerical fits to the data using this model where the best fit parameters are   4.3, :  4.5 nm and ! ∗  0.2 V:.131 The A exciton binding energies determined using this treatment in various works are mentioned in Table 1.
   - restatement: The dielectric constant of monolayer WSe2 is 4.3 (dimensionless, reference 131).
   - judge: 4.3 is the average dielectric constant of the surrounding top and bottom layers, not that of monolayer WSe2.
3. [108] **2104.10991/r2/S108.v1**: **judge wrong**. The record's property word is the mean absolute error over COH41, which is what the sentence gives; the restatement dropped the error measure.
   - sentence or row: Here, the SCAN (MAE of 0.19 eV/atom) performs better than rMGGAC.
   - restatement: For the COH41 benchmark set of 41 solids, the cohesive energy value computed with the SCAN functional, per reference 109, is 0.19 eV/atom.
   - judge: 0.19 eV/atom is SCAN's mean absolute error on COH41, not a cohesive energy value, and the attribution to reference 109 is unsupported.
4. [11] **2104.10991/r1/T2r9c2.v1**: **judge right**. 7.5 is in the experimental column, yet the record attributes it to Ref. 132.
   - sentence or row: SiO2 | 7.5 | 5.2 | 2.0 | 2.6
   - restatement: For bulk SiO2, the phase transition pressure, with no conditions stated and the method attributed to reference 132, is 7.5 GPa.
   - judge: 7.5 is the experimental value for SiO2; calling it a method from Ref. 132 is unsupported and its experimental nature is lost.
5. [67] **2103.17110/r1/S475.v22**: **judge right**. The row lists exciton radii; the record says screening length.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For WSe2 encapsulated in hBN, the screening length is 1.7 nm.
   - judge: 1.7 nm is an RMS exciton radius, not a screening length.
6. [131] **2104.10991/r2/T3r5c3.v1**: **judge right**. EA13 is a molecular electron-affinity set; the record says a solid set and reaction energies.
   - sentence or row: EA13c | 3.22 | 3.16 | 4.14
   - restatement: For the EA13 solid benchmark set, the absolute error statistic for reaction energies computed with the MGGAC functional, taken from reference 80, is 3.16 kcal/mol.
   - judge: EA13 is a molecular electron-affinity set, not a solid set of reaction energies, although 3.16 matches.
7. [125] **2104.10991/r2/T3r3c3.v1**: **judge right**. AE6 is a molecular atomization set; the record says a solid set and reaction energies.
   - sentence or row: AE6a | 3.43 | 5.24 | 4.64
   - restatement: For the AE6 solid benchmark set, the absolute error statistic for reaction energies computed with the MGGAC functional, taken from reference 80, is 5.24 kcal/mol.
   - judge: AE6 is a molecular atomization-energy set, not a solid set of reaction energies, although 5.24 matches.
8. [104] **2104.10991/r2/S104.v1**: **judge wrong**. Ref. 109 is the source of the SCAN values and the record stores it as such; the restatement made it a comparison reference.
   - sentence or row: Our benchmark values are also close to that of the SCAN where the later gives MAE of 7.5 GPa.
   - restatement: For the 41-solid BM41 bulk modulus set, the mean absolute error of the SCAN functional, computed against reference value 109, is 7.5 GPa.
   - judge: 7.5 GPa matches, but citation number 109 is presented as a reference value.
9. [201] **2103.17110/r2/S482.v6**: **judge right**. 2.0 is a length in nm; the record says a binding energy in eV.
   - sentence or row: 17 1L hBN/MoTe 2/hBN 1.3 202 - - - Bulk WSe 2 on Al 2O3 2.0 144 4.3 144 Bulk MoTe 2 on SiO 2 1.2 143 4.8 143 - -
   - restatement: For unencapsulated bulk WSe2 on Al2O3, the exciton binding energy is 2.0 eV.
   - judge: The 2.0 is a length in nm (exciton radius) in this table, not a binding energy in eV.
10. [78] **2103.17110/r1/S475.v35**: **judge right**. 129 is a citation number recorded as a radius.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For monolayer WSe2 encapsulated in hBN, the exciton radius is 129 nm.
   - judge: 129 is a reference number, not a radius.
11. [123] **2104.10991/r2/T2r9c2.v1**: **judge right**. 7.5 is experimental; the record attributes it to Ref. 132.
   - sentence or row: SiO2 | 7.5 | 5.2 | 2.0 | 2.6
   - restatement: For bulk SiO2, the phase transition pressure, with no stated conditions and taken from reference 132, is 7.5 GPa.
   - judge: 7.5 is the experimental value, but this is dropped, and the Ref. 132 attribution is unsupported.
12. [92] **2104.10991/r2/S59.v3**: **judge right**. The table gives error per electron; the record says system correlation energy.
   - sentence or row: [FIG. 2] Exchange-correlation energy in the low-density limit for spin-polarized one electron Gaussian density. TABLE I. Error statistics (mean absolute error (MAE) and mean absolute relative error (MARE)) of the correlation en- ergy per electron (Ec/N in mHa) for 25 atoms and ions. Full results are reported in Ref.132. Error SCAN MGGAC rMGGAC MAE 3.7 10.5 3.4 MAREa 11.3 48.5 11.0 a) computed with
   - restatement: For the SCAN functional, the absolute error in system correlation energy over 25 systems including hydrogen, computed with SCAN, is 3.7 mHa.
   - judge: The 3.7 mHa is the MAE of correlation energy per electron (Ec/N), not of the system correlation energy.
13. [150] **2104.10991/r2/T3r12c4.v1**: **judge right**. HTBH38 is a molecular barrier set; the record's subject word is a solid benchmark set.
   - sentence or row: HTBH38i | 7.31 | 2.86 | 5.13
   - restatement: On the 38-system HTBH38 solid benchmark set, the mean absolute error over the whole set for the other computed quantity, using the RMGGAC functional and RMGGAC as the method, is 5.13 kcal/mol.
   - judge: 5.13 matches rMGGAC, but HTBH38 is a molecular hydrogen-transfer barrier set, not a solid benchmark.
14. [56] **2103.17110/r1/S475.v3**: **judge right**. The row lists exciton radii; the record says screening length.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For monolayer WS2 on unencapsulated SiO2, the screening length is 1.53 nm in the Jana2021 solid record.
   - judge: 1.53 nm is an RMS exciton radius, not a screening length.
15. [130] **2104.10991/r2/T3r5c2.v1**: **judge right**. EA13 is molecular, not a solid set of reaction energies.
   - sentence or row: EA13c | 3.22 | 3.16 | 4.14
   - restatement: For the EA13 solid benchmark set, the absolute error statistic for reaction energies computed with the SCAN functional, taken from reference 80, is 3.22 kcal/mol.
   - judge: EA13 is a molecular electron-affinity set, not a solid set of reaction energies, although 3.22 matches.
16. [36] **2103.17110/r1/S98.v2**: **judge right**. 30.4 is a garbled 0.4; a g factor of 30.4 is not in the paper.
   - sentence or row: The g factor of electrons has been studied extensively as a function of well width and it increases monotonically from the bulk GaAs value of 0.44 to about 30.4 with reducing well thickness to 3 nm 133,155,156 .
   - restatement: For electrons in a 3 nm GaAs quantum well, the g-factor is 30.4 (dimensionless), according to reference 133.
   - judge: '30.4' is evidently a garbled symbol before 0.4 (likely +0.4); a g factor of 30.4 is not what the sentence means.
17. [73] **2103.17110/r1/S475.v29**: **judge right**. 129 is a citation number recorded as a radius.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For WSe2 encapsulated in hBN, the exciton radius is 129 nm.
   - judge: 129 is a reference number, not a radius in nm.
18. [196] **2103.17110/r2/S466.v3**: **judge right**. The sentence gives 0.04 to 0.08; the record states 0.04 as the value.
   - sentence or row: This is because the exciton reduced masses in TMDCs are much larger than in III-V semiconductors ( 0.15 in monolayer WS 2221 compared to 0.04 – 0.08 for heavy hole excitons in GaAs QWs 46,47 ), while their out-of-plane dielectric constants  are smaller (4.13 in monolayer WS 2289 versus 12.5 in GaAs 46 ).
   - restatement: The heavy-hole exciton reduced mass in a GaAs quantum well is 0.04 (dimensionless, reference 46).
   - judge: The sentence gives a range of 0.04 to 0.08, and the restatement presents its lower end as the value.
19. [25] **2104.10991/r1/T3r20c3.v1**: **judge wrong**. Ref. 80 is the source citation and is stored as such; WATER27 and the MGGAC value are right. The restatement misread the reference.
   - sentence or row: WATER27p | 7.99 | 5.76 | 4.72
   - restatement: For the WATER27 molecular benchmark set (27 molecules), the mean absolute error of the interaction energy computed with the MGGAC functional against a reference of 80 is 5.76 kcal/mol.
   - judge: The value 5.76 matches, but 'against a reference of 80' misreads the source citation as the comparison reference.
20. [159] **2104.10991/r2/T3r16c4.v1**: **judge right**. DI6 is a non-covalent molecular set; the record says a solid set.
   - sentence or row: DI6l | 0.53 | 0.65 | 0.61
   - restatement: For the DI6 solid benchmark set of 6 systems, the whole-set mean absolute error relative to a computed reference, using the rMGGAC functional, is 0.61 kcal/mol.
   - judge: 0.61 matches rMGGAC, but DI6 is a non-covalent set, not a solid one.
21. [65] **2103.17110/r1/S475.v20**: **judge right**. The row lists exciton radii; the record says screening length.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For WSe2 encapsulated in hBN, the screening length is 1.7 nm.
   - judge: 1.7 nm is an RMS exciton radius, not a screening length.
22. [137] **2104.10991/r2/T3r7c3.v1**: **judge right**. PA8 is molecular, not a solid benchmark.
   - sentence or row: PA8e | 1.41 | 5.59 | 2.74
   - restatement: On the 8-system PA8 solid benchmark set, the mean absolute error over the whole set for the other computed quantity, using the MGGAC functional and reference 80, is 5.59 kcal/mol.
   - judge: 5.59 matches MGGAC, but PA8 is a molecular proton-affinity set, not a solid benchmark.
23. [181] **2103.17110/r2/S167.v2**: **judge right**. -13 (the sentence has -4 to -13 over many lines) is recorded as one g factor.
   - sentence or row: Koperski et al. found that many of these PL lines have anomalous g factors ranging from -4 to -13 146 .
   - restatement: For other quasiparticles in TMDC monolayers, with no experimental conditions given, the g-factor from reference 146 is -13 (dimensionless).
   - judge: -13 is one end of a -4 to -13 range for many PL lines in WS2 and WSe2, not a single g factor.
24. [155] **2104.10991/r2/T3r15c3.v1**: **judge right**. HB6 is molecular, not a solid benchmark.
   - sentence or row: HB6k | 0.76 | 0.87 | 0.79
   - restatement: On the 6-system HB6 solid benchmark set, the mean absolute error over the whole set for the other computed quantity, using the MGGAC functional and reference 80, is 0.87 kcal/mol.
   - judge: 0.87 matches MGGAC, but HB6 is a molecular hydrogen-bonding (non-covalent) set, not a solid benchmark.
25. [38] **2103.17110/r1/S103.v3**: **judge right**. 500 meV is the upper end of 150 to 500 meV, recorded as the splitting.
   - sentence or row: In the case of TMDCs, strong spin-orbit interaction leads to a splitting of the conduction ( Δ ) and valence ( Δ ) bands as shown in Figure 2(b). Δ is of the order of few meVs to a few 10s of meVs, while Δ ranges from about 150 meV to 500 meV 162–165 .
   - restatement: For monolayer transition-metal dichalcogenides, the valence-band spin-orbit splitting is 500 meV, according to reference 162.
   - judge: 500 meV is only the upper end of a 150–500 meV range across TMDCs, not the splitting.
26. [80] **2103.17110/r1/S475.v37**: **judge right**. 131 is a citation number recorded as a radius.
   - sentence or row: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 1.7 202 , 1.7 129 , 1.75 131 , 2.7 291 6.6 129 , 6.8 131 , 7.7 291 14.3 129 , 15.45 131 -
   - restatement: For monolayer WSe2 encapsulated in hBN, the exciton radius is 131 nm.
   - judge: 131 is a reference number, not a radius.
27. [26] **2104.10991/r1/T3r21c2.v1**: **judge right**. TMAE is a total error over sets; the record makes it a set, with the quantity 'interaction energy'.
   - sentence or row: TMAE | 4.08 | 3.66 | 3.98
   - restatement: For the TMAE molecular benchmark set (size not specified), the mean absolute error of the interaction energy computed with the SCAN functional against a reference of 80 is 4.08 kcal/mol.
   - judge: TMAE reads as a total MAE, not a molecular benchmark set, and ref. 80 is not the comparison reference.
28. [19] **2104.10991/r1/T3r17c3.v1**: **judge wrong**. Ref. 80 is the source citation and is stored as such; PPS5 and 0.67 are right. The restatement misread the reference.
   - sentence or row: PPS5m | 0.72 | 0.67 | 1.19
   - restatement: For the PPS5 molecular benchmark set (5 molecules), the mean absolute error of the energy computed with the MGGAC functional against a reference of 80 is 0.67 kcal/mol.
   - judge: The value 0.67 matches, but 'against a reference of 80' misreads the source citation as the comparison reference.
29. [176] **2103.17110/r2/S103.v3**: **judge right**. 500 meV is the upper end of 150 to 500 meV, recorded as the splitting.
   - sentence or row: In the case of TMDCs, strong spin-orbit interaction leads to a splitting of the conduction ( Δ ) and valence ( Δ ) bands as shown in Figure 2(b). Δ is of the order of few meVs to a few 10s of meVs, while Δ ranges from about 150 meV to 500 meV 162–165 .
   - restatement: For the valence band of TMDC-class monolayers of unspecified family, the spin-orbit splitting from reference 162 is 500 meV.
   - judge: 500 meV is the upper end of a 150–500 meV range across TMDCs, not the splitting itself.
30. [85] **2103.17110/r1/S482.v13**: **judge right**. 143 is a citation number recorded as a binding energy.
   - sentence or row: 17 1L hBN/MoTe 2/hBN 1.3 202 - - - Bulk WSe 2 on Al 2O3 2.0 144 4.3 144 Bulk MoTe 2 on SiO 2 1.2 143 4.8 143 - -
   - restatement: For bulk MoTe2 on SiO2 without encapsulation, the exciton binding energy is 143 meV.
   - judge: 143 is a reference number, not a binding energy.
