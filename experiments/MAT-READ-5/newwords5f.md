# MAT-READ-5f step 1: the word requests of 4d and 5e

A *request* is an entry in the definition pass's input. **From empty** ones are made by code (`propose()`): the model gave no word for the slot, and each such number gets its own request to define one. **Named** ones carry a name the model gave.

| slot | paper | 4d named | 4d from empty | 5e named | 5e from empty |
|---|---|---|---|---|---|
| subject | 2104.10991 | 27 | 0 | 5 | 0 |
| subject | 2103.17110 | 18 | 0 | 16 | 0 |
| property | 2104.10991 | 5 | 0 | 5 | 0 |
| property | 2103.17110 | 10 | 0 | 19 | 0 |
| conditions | 2104.10991 | 1 | 0 | 4 | 270 |
| conditions | 2103.17110 | 9 | 16 | 16 | 156 |
| method | 2104.10991 | 0 | 0 | 8 | 0 |
| method | 2103.17110 | 6 | 5 | 19 | 1 |
| all | both | 76 | 21 | 92 | 427 |

## Does a 5e request fill a slot that 4d left empty?

| slot | 4d left it empty | 4d had a word |
|---|---|---|
| subject | 2 | 19 |
| property | 1 | 23 |
| conditions | 292 | 154 |
| method | 3 | 25 |
| all | 298 | 221 |

## What the definition pass did with them (5e)

| concept's requests | new word defined | library word reused |
|---|---|---|
| from empty only | 56 | 20 |
| named only | 40 | 12 |
| both | 3 | 1 |

## 40 random 5e requests (seed 0)

My calls, one reader. *Duplicate*: a library word, one of its constructors, or leaving the slot empty, already says it. *More specific*: a narrower version of a library word. *Genuinely new*: none does.

| call | from empty | named | all |
|---|---|---|---|
| duplicate | 24 | 7 | 31 |
| more specific | 0 | 2 | 2 |
| genuinely new | 6 | 1 | 7 |

### 1. `ConditionsForS160_v4` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BandGapConditions`

- a cited value; no condition stated: the empty slot
- asked: the conditions of: Electronic band gap of hexagonal boron nitride
- text: These systems have electronic band gap ranging from the semiconducting monolayer 2H-MoS2 (1.8 eV) and black phosphorene (BP) (1.2 eV) to their bulk systems 2H-MoS2 (1.29 eV) to wide gap insulator of h
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BandGapRangeFilter`
- the pass reused `W3c.BandGapConditions`

### 2. `ConditionsForT2r3c4_v1` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: rMGGAC lattice constant MARE
- text: Lattice constants: MARE (%) | 0.81 | 1.09 | 0.81
- nearest by the definer's search: `W3c.BandGapConditions`, `W3b.FidelitySetConditions`, `W3b.CorrelationVector`
- the pass defined `W3n.LatticeConstantBenchmarkSet`

### 3. `ConditionsForS386_v1` (2103.17110/r1, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- no condition stated: the empty slot
- asked: the conditions of: decay time of the coherent light emission, 260 fs
- text: The data is used to determine the decay time of the coherent light emission i.e. c ∗  260 fs .
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass defined `W3n.CoherentEmissionDecayConditions`

### 4. `ConditionsForT2r16c3_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC adsorption-energy MAE
- text: Adsorption energies: MAE (J/m²) | 0.51 | 0.28 | 0.31
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass reused `W3c.BenchmarkConditions`

### 5. `ConditionsForT4r6c5_v1` (2104.10991/r2, conditions, from empty): **genuinely new**

- the caption's temperature correction; no conditions word records it
- asked: the conditions of: rMGGAC phase transition pressure of Pb with SCAN temperature correction
- text: Pb | 14.0 | 22.2 | 13.7 | 13.1
- nearest by the definer's search: `Kingsbury2022.Conditions`, `W3b.AnnealingProcess`, `Wang2021.Conditions`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 6. `ConditionsForT2r14c3_v1` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC surface energy MAE
- text: Surface energies: MAE (eV) | 0.48 | 0.21 | 0.27
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass defined `W3n.SurfaceEnergyBenchmarkSet`

### 7. `ConditionsForT4r6c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.ExperimentalConditions2`

- no condition stated: the empty slot
- asked: the conditions of: Experimental phase transition pressure of Pb
- text: Pb | 14.0 | 22.2 | 13.7 | 13.1
- nearest by the definer's search: `W3c.ExperimentalConditions2`, `W3c.TransitionPressure`, `W3b.FidelitySetConditions`
- the pass reused `W3c.ExperimentalConditions2`

### 8. `ConditionsForT4r4c4_v1` (2104.10991/r2, conditions, from empty): **genuinely new**

- temperature correction, as 5
- asked: the conditions of: MGGAC phase transition pressure of SiC with SCAN temperature correction
- text: SiC | 100.0 | 69.1 | 69.2 | 61.6
- nearest by the definer's search: `Kingsbury2022.Conditions`, `W3b.AnnealingProcess`, `Wang2021.Conditions`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 9. `ConditionsForT5r6c3_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC MAE on PA8
- text: Main group thermochemistry (MGT): PA8 [note e] | 1.41 | 5.59 | 2.74
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass defined `W3n.Pa8BenchmarkSet`

### 10. `layers` (2103.17110/r2, conditions, named): **duplicate** of `W3b.Thickness.layers`

- an existing constructor, asked for as a new word
- asked: W3b.Thickness.layers: Measured interlayer exciton g factor of bilayer MoS2
- text: Magneto-reflectance spectra of a bilayer MoS 2 measured by us are presented in Figure 12(c) where an interlayer exciton g factor of 37.8 ± 0.3 is obtained.
- nearest by the definer's search: `W3b.Thickness`, `W3c.TmdcLayerThickness`, `W3c.ExperimentalConditions2`
- the pass reused `W3b.Thickness`

### 11. `SpinOrbitCorrectionApplied` (2104.10991/r2, conditions, named): **more specific** of `Rademaker2020.Conditions`

- spin-orbit correction, with its functional and source
- asked: A computed band gap with a separately calculated spin-orbit coupling correction applied; fields: correctionFunctional (the functional giving the correction, here PBE, if stated), reference (cited sour
- text: Bulk TMDC [note a]: HfS2 | 1.96 | 1.29 | 1.51 | 1.50
- nearest by the definer's search: `W3b.ChemicalPotentialCondition`, `Rademaker2020.Conditions`, `Borlido2020.Conditions`
- the pass defined `W3n.SpinOrbitCorrectionApplied`

### 12. `ConditionsForS466_v3` (2103.17110/r2, conditions, from empty): **duplicate** of `W3b.Thickness`

- no condition stated: the empty slot (the well is the subject)
- asked: the conditions of: lower end of the reduced mass range of heavy-hole excitons in GaAs quantum wells
- text: This is because the exciton reduced masses in TMDCs are much larger than in III-V semiconductors ( 0.15 in monolayer WS 2221 compared to 0.04 – 0.08 for heavy hole excitons in GaAs QWs 46,47 ), while 
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3b.Thickness`, `W3c.BandGapConditions`
- the pass defined `W3n.GaAsQuantumWellHeavyHoleExcitonConditions`

### 13. `ConditionsForT2r8c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: SCAN cohesive-energy MAE
- text: Cohesive energies: MAE (eV/atom) | 0.19 | 0.36 | 0.30
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `Kingsbury2022.Conditions`
- the pass defined `W3n.CohesiveEnergyBenchmarkSet`

### 14. `ConditionsForS466_v6` (2103.17110/r2, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- no condition stated: the empty slot (out-of-plane is part of the property)
- asked: the conditions of: out-of-plane dielectric constant of monolayer WS2
- text: This is because the exciton reduced masses in TMDCs are much larger than in III-V semiconductors ( 0.15 in monolayer WS 2221 compared to 0.04 – 0.08 for heavy hole excitons in GaAs QWs 46,47 ), while 
- nearest by the definer's search: `W3b.ExperimentalConditions`, `W3b.FidelitySetConditions`, `W3b.DefectStateConditions`
- the pass defined `W3n.OutOfPlaneDirectionConditions`

### 15. `WSe2` (2103.17110/r1, subject, named): **duplicate** of `W3b.MonolayerCompound.WSe2`

- an existing constructor
- asked: W3b.MonolayerCompound.WSe2: magnetic field (17 T) in which Rydberg states up to 11s were observed in monolayer WSe2
- text: Recently, Rydberg states up to 11s have been observed in hBN-encapsulated monolayer WSe 2 in moderately large magnetic fields of 17 T131 (see Figure 17 (e) and (f)).
- nearest by the definer's search: `W3b.MonolayerClass.Family`, `W3b.MonolayerCompound`, `W3c.FiveSState`
- the pass defined `W3n.MonolayerWSe2`

### 16. `ConditionsForT2r13c3_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC band-gap relative error on SBG31
- text: Band gaps: SBG31 | 38.1 | 40.7 | 42.6
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass defined `W3n.Sbg31BenchmarkSet`

### 17. `ConditionsForS475_v20` (2103.17110/r2, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- no condition stated: the empty slot (encapsulation is in the subject)
- asked: the conditions of: 1s exciton radius of hBN-encapsulated monolayer WSe2
- text: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3b.Thickness`, `W3c.BandGapConditions`
- the pass defined `W3n.Exciton1sState`

### 18. `ConditionsForT4r7c5_v1` (2104.10991/r1, conditions, from empty): **genuinely new**

- temperature correction, as 5
- asked: the conditions of: rMGGAC phase transition pressure of C
- text: C | 3.7 | 8.3 | 7.7 | 6.5
- nearest by the definer's search: `W3c.TransitionPressure`, `W3b.FidelitySetConditions`, `W3b.DefectStateConditions`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 19. `bulk` (2103.17110/r1, conditions, named): **duplicate** of `W3b.Thickness.bulk`

- an existing constructor
- asked: W3b.Thickness.bulk: predicted order of the exciton binding energy in bulk TMDCs
- text: The ab initio theory calculations predict that the binding energies in this case could be of the order of 1 eV for monolayers 126,221,224 , and 0.1 eV for bulk TMDCs 143,199 .
- nearest by the definer's search: `W3b.Thickness`, `W3c.TmdcLayerThickness`, `W3b.RydbergAssignment`
- the pass reused `W3b.Thickness`

### 20. `CrI3` (2103.17110/r1, subject, named): **duplicate** of `W3b.LayeredMagnet.CrI3`

- an existing constructor
- asked: W3b.LayeredMagnet.CrI3: Curie temperature of monolayer CrI3, about 45 K
- text: Research in the area of layered materials got another boost in 2017 with the discovery of a ferromagnetic ordered state in monolayers of Cr-trihalide CrI 3 (Curie Temperature  45 K)113 , and bilayers
- nearest by the definer's search: `W3c.Cr2Ge2Te6Bilayer`, `W3b.MonolayerClass`, `W3b.LayeredMagnet`
- the pass defined `W3n.CrI3`

### 21. `ConditionsForT5r14c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: SCAN MAE on PPS5
- text: Non-covalent interactions (NCI): PPS5 [note m] | 0.72 | 0.67 | 1.19
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass defined `W3n.Pps5BenchmarkSet`

### 22. `ConditionsForT4r3c3_v1` (2104.10991/r2, conditions, from empty): **genuinely new**

- temperature correction, as 5
- asked: the conditions of: SCAN temperature-corrected phase transition pressure of Ge
- text: Ge | 10.6 | 10.4 | 15.8 | 13.7
- nearest by the definer's search: `W3b.DefectStateConditions`, `W3c.TransitionPressure`, `W3b.AnnealingProcess`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 23. `layers` (2103.17110/r1, conditions, named): **duplicate** of `W3b.Thickness.layers`

- an existing constructor
- asked: W3b.Thickness.layers: Curie temperature of monolayer CrI3, about 45 K
- text: Research in the area of layered materials got another boost in 2017 with the discovery of a ferromagnetic ordered state in monolayers of Cr-trihalide CrI 3 (Curie Temperature  45 K)113 , and bilayers
- nearest by the definer's search: `W3b.Thickness`, `W3c.TmdcLayerThickness`, `Pal2021.ThermalConditions`
- the pass reused `W3b.Thickness`

### 24. `ConditionsForT5r5c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: SCAN MAE on IP13
- text: Main group thermochemistry (MGT): IP13 [note d] | 4.43 | 8.04 | 5.73
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass defined `W3n.Ip13BenchmarkSet`

### 25. `ConditionsForT2r8c3_v1` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC cohesive energy MAE
- text: Cohesive energies: MAE (eV/atom) | 0.19 | 0.36 | 0.30
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass defined `W3n.CohesiveEnergyBenchmarkSet`

### 26. `ConditionsForT4r9c3_v1` (2104.10991/r1, conditions, from empty): **genuinely new**

- temperature correction, as 5
- asked: the conditions of: SCAN phase transition pressure of SiO2
- text: SiO2 | 7.5 | 5.2 | 2.0 | 2.6
- nearest by the definer's search: `W3c.TransitionPressure`, `W3b.FidelitySetConditions`, `W3b.DefectStateConditions`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 27. `PercentDeviation` (2103.17110/r2, property, named): **duplicate** of `W3c.PercentDeviation`

- the word itself
- asked: Reading.W3cC98.W3c.PercentDeviation: largest percent deviation between experimental and ab initio exciton reduced mass, for MoSe2
- text: The disagreement is the strongest for MoSe 2 (up to 70% deviation) where the calculations predict a value of 0.27 V: 163 .
- nearest by the definer's search: `W3c.PercentDeviation`, `W3b.ExcitonPopulationFraction`, `Hong2021.ExcitonSplitting`
- the pass reused `W3c.PercentDeviation`

### 28. `ConditionsForT3r10c5_v1` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BandGapConditions`

- monolayer is in the subject
- asked: the conditions of: rMGGAC band gap of monolayer h-BN
- text: Monolayers [note b]: h-BN | 5.80 [cite R151], 6.00 [cite R152] | 4.80 | 5.39 | 5.33
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.Thickness`
- the pass reused `W3c.BandGapConditions`

### 29. `ConditionsForT2r16c4_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: rMGGAC adsorption-energy MAE
- text: Adsorption energies: MAE (J/m²) | 0.51 | 0.28 | 0.31
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass reused `W3c.BenchmarkConditions`

### 30. `ConditionsForT2r1c35_v1` (2103.17110/r1, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- its environment field has hBN-encapsulated
- asked: the conditions of: A exciton binding energy of hBN-encapsulated 1L WS2
- text: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/M
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.RydbergAssignment`
- the pass reused `W3b.ExperimentalConditions`

### 31. `ConditionsForS188_v2` (2103.17110/r1, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- its field-direction field has in-plane
- asked: the conditions of: in-plane g factor of conduction electrons in MoS2, MoSe2 and WSe2
- text: As a result, the dark excitons acquire some oscillator strength from the bright excitons leading to their emission in the out-of-plane direction 204,205 . $∥ has been determined to be about 2 for MoS
- nearest by the definer's search: `W3c.BandGapConditions`, `W3c.BenchmarkConditions`, `W3b.ZeroFieldConditions`
- the pass reused `W3b.ExperimentalConditions`

### 32. `ValleyGFactorContribution` (2103.17110/r1, property, named): **more specific** of `W3b.GFactor`

- the valley term of a g factor
- asked: The part of a band or exciton g factor that comes from the valley magnetic moment; dimensionless, with no further fields.
- text: The valley term was found to significantly contribute to the energies of the conduction and valence band states with a g factor of $@  1.5 ± 0.5 for the two materials 146 .
- nearest by the definer's search: `W3b.LightLikeContribution`, `W3c.InterlayerExcitonGFactor`, `W3c.LowerConductionBandGFactor`
- the pass defined `W3n.ValleyGFactorContribution`

### 33. `ConditionsForT2r12c3_v1` (2104.10991/r2, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC band gap MARE
- text: Band gaps: MARE (%) | 39.2 | 40.6 | 43.3
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.ChemicalBalance`
- the pass defined `W3n.BandGapBenchmarkSet`

### 34. `AppliedMagneticField` (2103.17110/r1, conditions, named): **genuinely new**

- a field strength in tesla as a condition; ExperimentalConditions records only a direction
- asked: The applied magnetic field at which a value holds, with a field for its strength in tesla.
- text: For instance, the binding energy of the 11~ exciton in Figure 17(f) is 1.2 meV , which is much smaller than the Landau quantization energy of 8.69 meV at 15 T. Therefore, we are in the high-field limi
- nearest by the definer's search: `W3b.ZeroFieldConditions`, `W3c.MagneticFieldStrength`, `W3b.ExperimentalConditions`
- the pass defined `W3n.AppliedMagneticField`

### 35. `ConditionsForT4r8c5_v1` (2104.10991/r2, conditions, from empty): **genuinely new**

- temperature correction, as 5
- asked: the conditions of: rMGGAC phase transition pressure of BN with SCAN temperature correction
- text: BN | 5.0 | 6.1 | 4.4 | 3.7
- nearest by the definer's search: `Kingsbury2022.Conditions`, `W3b.AnnealingProcess`, `Wang2021.Conditions`
- the pass defined `W3n.ComputedPhaseTransitionPressureConditions`

### 36. `ConditionsForT5r15c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: SCAN MAE on CT7
- text: Non-covalent interactions (NCI): CT7 [note n] | 2.99 | 2.18 | 1.60
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass reused `W3c.BenchmarkConditions`

### 37. `ConditionsForT2r11c2_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: SCAN band-gap MAE
- text: Band gaps: MAE (eV) | 1.1 | 0.8 | 0.5
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `Kingsbury2022.Conditions`
- the pass defined `W3n.BandGapBenchmarkSet`

### 38. `ConditionsForT5r12c3_v1` (2104.10991/r1, conditions, from empty): **duplicate** of `W3c.BenchmarkConditions`

- no condition stated: the empty slot
- asked: the conditions of: MGGAC MAE on HB6
- text: Non-covalent interactions (NCI): HB6 [note k] | 0.76 | 0.87 | 0.79
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3c.BenchmarkConditions`
- the pass defined `W3n.Hb6BenchmarkSet`

### 39. `ConditionsForT2r1c38_v1` (2103.17110/r1, conditions, from empty): **duplicate** of `W3b.ExperimentalConditions`

- its environment field has hBN-encapsulated
- asked: the conditions of: A exciton binding energy of hBN-encapsulated 1L WS2
- text: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/M
- nearest by the definer's search: `W3b.FidelitySetConditions`, `W3c.BandGapConditions`, `W3b.RydbergAssignment`
- the pass reused `W3b.ExperimentalConditions`

### 40. `ExcitonRadiusState` (2103.17110/r2, property, named): **duplicate** of `W3c.ExcitonRadiusState`

- the word itself
- asked: Reading.W3cC103.W3c.ExcitonRadiusState: 1s exciton radius of monolayer WS2 on SiO2
- text: Material X⁄ (nm) X¥ (nm) 1s 2s 3s 1s 1L WS 2 on SiO 2 1.53 142 - - 1.16 142 1L hBN/MoS 2/hBN 1.2 202 - - - 1L hBN/MoSe 2/hBN 1.1 202 - - - 1L hBN/WS 2/hBN 1.8 202 , 2287 5 – 8287 - - 1L hBN/WSe 2/hBN 
- nearest by the definer's search: `Arora2021.ExcitonRadius`, `Hong2021.ExcitonBindingEnergy`, `Hong2021.ExcitonSplitting`
- the pass reused `W3c.ExcitonRadiusState`
