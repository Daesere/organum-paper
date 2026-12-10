## Defining sources (words only)

| Rank | Source | Compiled | Repairs | Declarations | Not-fitting | Cost $ |
|---|---|---|---|---|---|---|
| 1 | birds-eye-dft-2006 | yes | 1 | 21 | 15 | 0.0229 |
| 2 | dft-solid-state-2014 | yes | 1 | 16 | 12 | 0.0189 |
| 3 | oqmd-accuracy-2015 | yes | 0 | 24 | 13 | 0.0170 |
| 4 | dft-plus-u-2018 | yes | 0 | 18 | 12 | 0.0180 |
| 5 | periodic-systems-basics-2019 | yes | 1 | 31 | 17 | 0.0245 |
| 6 | collinear-magnetic-order-2019 | yes | 1 | 33 | 10 | 0.0250 |
| 7 | gga-band-gap-benchmark-2020 | yes | 2 | 19 | 14 | 0.0279 |
| 8 | practical-intro-dft-2020 | yes | 3 | 19 | 17 | 0.0292 |
| 9 | energy-corrections-mp2020-2021 | yes | 0 | 23 | 15 | 0.0188 |
| 10 | ht-magnetic-materials-2021 | yes | 1 | 26 | 16 | 0.0395 |
| 11 | mixing-scheme-2022 | yes | 0 | 24 | 14 | 0.0194 |
| 12 | electrons-magnetism-lectures-2024 | yes | 2 | 41 | 22 | 0.0467 |
| | **Total** | 12/12 | 12 | 295 | 177 | 0.3078 |

## Merges

**After sources:** 19 groups proposed (0 dropped as naming no real definition in two files), 37 of 37 replaced definitions merged, cost $0.0525.

| Concept (the model's words) | Kept (earliest file) | Replaced | Result |
|---|---|---|---|
| Kohn-Sham / HOMO-LUMO band gap from eigenvalues, returned as a library BandGap | S01_birds_eye_dft_2006:Capelle2006.ksBandGap | S02_dft_solid_state_2014:Hasnip2014.bandGapOfKS | merged |
| Kohn-Sham / HOMO-LUMO band gap from eigenvalues, returned as a library BandGap | S01_birds_eye_dft_2006:Capelle2006.ksBandGap | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.bandGapOf | merged |
| Kohn-Sham / HOMO-LUMO band gap from eigenvalues, returned as a library BandGap | S01_birds_eye_dft_2006:Capelle2006.ksBandGap | S06_collinear_magnetic_order_2019:Horton2019.kohnShamBandGap | merged |
| Kohn-Sham / HOMO-LUMO band gap from eigenvalues, returned as a library BandGap | S01_birds_eye_dft_2006:Capelle2006.ksBandGap | S07_gga_band_gap_benchmark_2020:Borlido2020.ksBandGap | merged |
| Kohn-Sham / HOMO-LUMO band gap from eigenvalues, returned as a library BandGap | S01_birds_eye_dft_2006:Capelle2006.ksBandGap | S08_practical_intro_dft_2020:Rademaker2020.ksBandGap | merged |
| Delta-SCF / fundamental gap as ionization energy minus electron affinity | S02_dft_solid_state_2014:Hasnip2014.deltaSCFGap | S07_gga_band_gap_benchmark_2020:Borlido2020.fundamentalGap | merged |
| Derivative discontinuity as fundamental gap minus Kohn-Sham gap | S01_birds_eye_dft_2006:Capelle2006.derivativeDiscontinuity | S07_gga_band_gap_benchmark_2020:Borlido2020.derivativeDiscontinuity | merged |
| Total charge density as the sum of spin-up and spin-down densities | S01_birds_eye_dft_2006:Capelle2006.chargeDensity | S12_electrons_magnetism_lectures_2024:RalphNotes.chargeDensity | merged |
| Ground state among a list of configurations, a member with energy at most every member | S06_collinear_magnetic_order_2019:Horton2019.IsGroundState | S10_ht_magnetic_materials_2021:Zhang2021.IsMagneticGroundState | merged |
| Lowest-energy member of a list, with energy at most each other value | S03_oqmd_accuracy_2015:Kirklin2015.IsGroundState | S08_practical_intro_dft_2020:Rademaker2020.PredictedLatticeConstant | merged |
| Lowest-energy member of a list, with energy at most each other value | S03_oqmd_accuracy_2015:Kirklin2015.IsGroundState | S11_mixing_scheme_2022:Kingsbury2022.IsReferenceState | merged |
| Mean error (signed average of calculated minus experimental) | S03_oqmd_accuracy_2015:Kirklin2015.averageError | S07_gga_band_gap_benchmark_2020:Borlido2020.meanError | merged |
| Mean absolute error between calculated and experimental values | S03_oqmd_accuracy_2015:Kirklin2015.meanAbsoluteError | S07_gga_band_gap_benchmark_2020:Borlido2020.meanAbsoluteError | merged |
| Formation energy from total energy minus elemental reference energies times amounts | S03_oqmd_accuracy_2015:Kirklin2015.formationEnergy | S09_energy_corrections_mp2020_2021:Wang2021.dftFormationEnthalpy | merged |
| Formation energy from total energy minus elemental reference energies times amounts | S03_oqmd_accuracy_2015:Kirklin2015.formationEnergy | S10_ht_magnetic_materials_2021:Zhang2021.formationEnergy | merged |
| Formation energy from total energy minus elemental reference energies times amounts | S03_oqmd_accuracy_2015:Kirklin2015.formationEnergy | S11_mixing_scheme_2022:Kingsbury2022.formationEnergy | merged |
| Functional choice between plain GGA and GGA with a Hubbard U | S03_oqmd_accuracy_2015:Kirklin2015.Functional | S09_energy_corrections_mp2020_2021:Wang2021.Functional | merged |
| Spin-orbit coupling neglected or included | S07_gga_band_gap_benchmark_2020:Borlido2020.SpinOrbit | S08_practical_intro_dft_2020:Rademaker2020.SpinOrbit | merged |
| Spin-orbit coupling neglected or included | S07_gga_band_gap_benchmark_2020:Borlido2020.SpinOrbit | S12_electrons_magnetism_lectures_2024:RalphNotes.SpinOrbit | merged |
| Core-electron treatment: all-electron or pseudopotential | S01_birds_eye_dft_2006:Capelle2006.CoreTreatment | S02_dft_solid_state_2014:Hasnip2014.CoreTreatment | merged |
| Core-electron treatment: all-electron or pseudopotential | S01_birds_eye_dft_2006:Capelle2006.CoreTreatment | S04_dft_plus_u_2018:Tolba2018.CoreTreatment | merged |
| Binary spin treatment: unpolarised or spin-polarised | S02_dft_solid_state_2014:Hasnip2014.SpinTreatment | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.SpinTreatment | merged |
| Exchange-correlation approximation family LDA, GGA, meta-GGA, hybrid | S02_dft_solid_state_2014:Hasnip2014.FunctionalFamily | S04_dft_plus_u_2018:Tolba2018.Approximation | merged |
| Exchange-correlation approximation family LDA, GGA, meta-GGA, hybrid | S02_dft_solid_state_2014:Hasnip2014.FunctionalFamily | S07_gga_band_gap_benchmark_2020:Borlido2020.Rung | merged |
| Atom or nucleus: atomic number with a position in space | S01_birds_eye_dft_2006:Capelle2006.Nucleus | S02_dft_solid_state_2014:Hasnip2014.Atom | merged |
| Atom or nucleus: atomic number with a position in space | S01_birds_eye_dft_2006:Capelle2006.Nucleus | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.Site | merged |
| Atom or nucleus: atomic number with a position in space | S01_birds_eye_dft_2006:Capelle2006.Nucleus | S06_collinear_magnetic_order_2019:Horton2019.Site | merged |
| Atom or nucleus: atomic number with a position in space | S01_birds_eye_dft_2006:Capelle2006.Nucleus | S08_practical_intro_dft_2020:Rademaker2020.Atom | merged |
| Atom or nucleus: atomic number with a position in space | S01_birds_eye_dft_2006:Capelle2006.Nucleus | S10_ht_magnetic_materials_2021:Zhang2021.Site | merged |
| Compound as a list of elements with their numbers of atoms | S03_oqmd_accuracy_2015:Kirklin2015.Compound | S10_ht_magnetic_materials_2021:Zhang2021.Compound | merged |
| Compound as a list of elements with their numbers of atoms | S03_oqmd_accuracy_2015:Kirklin2015.Compound | S11_mixing_scheme_2022:Kingsbury2022.Compound | merged |
| Number of components of a compound as the length of its composition | S03_oqmd_accuracy_2015:Kirklin2015.Compound.componentCount | S11_mixing_scheme_2022:Kingsbury2022.Compound.componentCount | merged |
| Curie-Weiss susceptibility C divided by (T minus Curie-Weiss temperature) | S10_ht_magnetic_materials_2021:Zhang2021.curieWeissSusceptibility | S12_electrons_magnetism_lectures_2024:RalphNotes.curieWeissSusceptibility | merged |
| Crystal structure as lattice or cell vectors together with the atoms placed in it | S02_dft_solid_state_2014:Hasnip2014.CrystalStructure | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.CrystalStructure | merged |
| Crystal structure as lattice or cell vectors together with the atoms placed in it | S02_dft_solid_state_2014:Hasnip2014.CrystalStructure | S06_collinear_magnetic_order_2019:Horton2019.CrystalStructure | merged |
| Crystal structure as lattice or cell vectors together with the atoms placed in it | S02_dft_solid_state_2014:Hasnip2014.CrystalStructure | S07_gga_band_gap_benchmark_2020:Borlido2020.CrystalStructure | merged |
| Crystal structure as lattice or cell vectors together with the atoms placed in it | S02_dft_solid_state_2014:Hasnip2014.CrystalStructure | S08_practical_intro_dft_2020:Rademaker2020.CrystalStructure | merged |

**After layer1:** 9 groups proposed (0 dropped as naming no real definition in two files), 12 of 12 replaced definitions merged, cost $0.0585.

| Concept (the model's words) | Kept (earliest file) | Replaced | Result |
|---|---|---|---|
| Kohn-Sham gap as conduction/valence (LUMO minus HOMO) eigenvalue difference | S01_birds_eye_dft_2006:Capelle2006.ksGap | S02_dft_solid_state_2014:Hasnip2014.kohnShamGap | merged |
| Kohn-Sham gap as conduction/valence (LUMO minus HOMO) eigenvalue difference | S01_birds_eye_dft_2006:Capelle2006.ksGap | S07_gga_band_gap_benchmark_2020:Borlido2020.ksGap | merged |
| Kohn-Sham gap as conduction/valence (LUMO minus HOMO) eigenvalue difference | S01_birds_eye_dft_2006:Capelle2006.ksGap | S08_practical_intro_dft_2020:Rademaker2020.ksGap | merged |
| Calculation step: structure relaxation followed by a static run | S03_oqmd_accuracy_2015:Kirklin2015.CalcStep | S06_collinear_magnetic_order_2019:Horton2019.CalcStep | merged |
| Single-parameter projector augmented-wave pseudopotential family | S03_oqmd_accuracy_2015:Kirklin2015.PotentialFamily | S11_mixing_scheme_2022:Kingsbury2022.PotentialFamily | merged |
| Stability on the hull: energy above the reference hull is at most zero | S09_energy_corrections_mp2020_2021:Wang2021.IsStableOnHull | S10_ht_magnetic_materials_2021:Zhang2021.IsThermodynamicallyStable | merged |
| Energy of one phase or structure minus a reference energy | S06_collinear_magnetic_order_2019:Horton2019.energyDifference | S10_ht_magnetic_materials_2021:Zhang2021.competingPhaseDifference | merged |
| Energy of one phase or structure minus a reference energy | S06_collinear_magnetic_order_2019:Horton2019.energyDifference | S11_mixing_scheme_2022:Kingsbury2022.deltaEref | merged |
| Stoner criterion for ferromagnetic instability | S10_ht_magnetic_materials_2021:Zhang2021.StonerCondition | S12_electrons_magnetism_lectures_2024:RalphNotes.StonerInstability | merged |
| Weighted sum of two aligned lists (dot product) | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.weightedSum | S09_energy_corrections_mp2020_2021:Wang2021.predictedResidual | merged |
| Compound as a list of elements with their number of atoms | S03_oqmd_accuracy_2015:Kirklin2015.Compound | S09_energy_corrections_mp2020_2021:Wang2021.Compound | merged |
| K-point grid given by three counts and a centring | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.KPointGrid | S08_practical_intro_dft_2020:Rademaker2020.KPointGrid | merged |

**After layer2:** 11 groups proposed (0 dropped as naming no real definition in two files), 11 of 13 replaced definitions merged, cost $0.0697.

| Concept (the model's words) | Kept (earliest file) | Replaced | Result |
|---|---|---|---|
| Hubbard correction / self-interaction correction choice (none, DFT+U with U, self-interaction correction) | S02_dft_solid_state_2014:Hasnip2014.Correction | S10_ht_magnetic_materials_2021:Zhang2021.Correction | merged |
| Lattice vectors of a unit cell as a 3x3 rational matrix | S02_dft_solid_state_2014:Hasnip2014.UnitCell | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.LatticeVectors | not merged: file S09_energy_corrections_mp2020_2021 does not compile after the rewrite |
| Magnetic ordering temperature (order destroyed at a critical temperature) | S10_ht_magnetic_materials_2021:Zhang2021.OrderingTemperature | S12_electrons_magnetism_lectures_2024:RalphNotes.OrderingTemperature | merged |
| Reference state of temperature and pressure for a DFT or formation value | S09_energy_corrections_mp2020_2021:Wang2021.ReferenceState | S10_ht_magnetic_materials_2021:Zhang2021.ReferenceState | merged |
| Ground state as the lowest-energy member of a list of candidate energies | S03_oqmd_accuracy_2015:Kirklin2015.IsGroundState | S06_collinear_magnetic_order_2019:Horton2019.IsGroundState | merged |
| Gigapascal unit (10^9 kg m⁻¹ s⁻²) | P2104_10991:Jana2021.gigapascal | P2103_00608:Xin2021.gigapascal | merged |
| Cubic centimetre to the minus three (per cm³) unit | P1311_5943:ChenITO2013.perCm3 | P2103_00984:KavanaghWalsh2021.cmInv3 | merged |
| Millielectronvolt unit | P2103_00984:KavanaghWalsh2021.meV | P2103_17110:Arora2021.meV | merged |
| Millielectronvolt unit | P2103_00984:KavanaghWalsh2021.meV | P2008_06838:WangZhuang2020.meVU | merged |
| Picometre unit | P2103_00984:KavanaghWalsh2021.pm | P2008_06838:WangZhuang2020.pmU | merged |
| Picometre unit | P2103_00984:KavanaghWalsh2021.pm | P2007_11027:Arcudia2020.pm | merged |
| Tenth of a percent of atoms unit | P1311_5943:ChenITO2013.pct1 | P2103_00984:KavanaghWalsh2021.percentTenth | merged |
| Weighted sum of products of two lists (occupation-weighted sum of orbital values) | S01_birds_eye_dft_2006:Capelle2006.occupiedDensity | S05_periodic_systems_basics_2019:KratzerNeugebauer2019.weightedSum | not merged: file S09_energy_corrections_mp2020_2021 does not compile after the rewrite |

## Papers: old library (MAT-READ-1) → new library (MAT-READ-1b)

| Rank | Paper | Records | Grounded | Grounded-altered caught | MP named | MP checkable | MP matched | Repairs | Not-fitting | Cost $ |
|---|---|---|---|---|---|---|---|---|---|---|
| 13 | 1311.5943 | 60 → 65 | 59/60 → 65/65 | 36/59 → 40/65 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 0 | 13 → 14 | 0.0178 → 0.0275 |
| 14 | 2008.08781 | 23 → 4 | 22/23 → 0/4 | 6/22 → 0/0 | 1 → 2 | 0 → 0 | 0 → 0 | 1 → 2 | 13 → 10 | 0.0187 → 0.0232 |
| 15 | 2008.06838 | 189 → 243 | 139/189 → 211/243 | 38/139 → 48/211 | 0 → 0 | 0 → 0 | 0 → 0 | 1 → 1 | 18 → 14 | 0.0361 → 0.0403 |
| 16 | 2007.11027 | 83 → 83 | 83/83 → 83/83 | 48/83 → 48/83 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 1 | 11 → 14 | 0.0173 → 0.1149 |
| 17 | 2005.04338 | 14 → 2 | 14/14 → 2/2 | 0/14 → 0/2 | 0 → 2 | 0 → 0 | 0 → 0 | 1 → 3 | 9 → 14 | 0.0170 → 0.0247 |
| 18 | 2103.00984 | 29 → 43 | 29/29 → 7/43 | 8/29 → 5/7 | 3 → 3 | 0 → 0 | 0 → 0 | 1 → 1 | 13 → 14 | 0.0241 → 0.0411 |
| 19 | 2103.09652 | 55 → 76 | 47/55 → 63/76 | 39/47 → 39/63 | 0 → 0 | 0 → 0 | 0 → 0 | 1 → 2 | 13 → 11 | 0.0231 → 0.0380 |
| 20 | 2103.13795 | 20 → 0 | 14/20 → 0/0 | 2/14 → 0/0 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 0 | 7 → 10 | 0.0115 → 0.0143 |
| 21 | 2103.17110 | 1 → 28 | 1/1 → 23/28 | 1/1 → 3/23 | 0 → 0 | 0 → 0 | 0 → 0 | 1 → 2 | 16 → 27 | 0.0241 → 0.0473 |
| 22 | 2104.00291 | 8 → 8 | 8/8 → 8/8 | 3/8 → 3/8 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 1 | 16 → 15 | 0.0149 → 0.0248 |
| 23 | 2102.12215 | 14 → 23 | 12/14 → 21/23 | 10/12 → 13/21 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 2 | 11 → 15 | 0.0188 → 0.0398 |
| 24 | 2011.10139 | 378 → 294 | 331/378 → 236/294 | 111/331 → 80/236 | 0 → 288 | 0 → 36 | 0 → 1 | 0 → 2 | 9 → 10 | 0.0206 → 0.0369 |
| 25 | 2012.09314 | 14 → 12 | 14/14 → 12/12 | 13/14 → 11/12 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 1 | 11 → 14 | 0.0158 → 0.0255 |
| 26 | 2104.10991 | 74 → 93 | 57/74 → 91/93 | 10/57 → 25/91 | 48 → 2 | 0 → 0 | 0 → 0 | 0 → 1 | 8 → 14 | 0.0145 → 0.0331 |
| 27 | 2105.11319 | 26 → 1 | 12/26 → 1/1 | 10/12 → 0/1 | 0 → 0 | 0 → 0 | 0 → 0 | 0 → 1 | 9 → 13 | 0.0144 → 0.0995 |
| 28 | 2012.10778 | 11 → 23 | 11/11 → 19/23 | 3/11 → 7/19 | 4 → 0 | 0 → 0 | 0 → 0 | 1 → 3 | 9 → 13 | 0.0159 → 0.0375 |
| 29 | 2103.07957 | 0 → 0 | 0/0 → 0/0 | 0/0 → 0/0 | 0 → 0 | 0 → 0 | 0 → 0 | 1 → 0 | 7 → 9 | 0.0089 → 0.0145 |
| 30 | 2103.00608 | 38 → 37 | 34/38 → 37/37 | 25/34 → 26/37 | 2 → 1 | 0 → 0 | 0 → 0 | 1 → 2 | 8 → 12 | 0.0195 → 0.0328 |
| 31 | 2107.07028 | 17 → 17 | 17/17 → 17/17 | 6/17 → 5/17 | 0 → 0 | 0 → 0 | 0 → 0 | 1 → 2 | 14 → 14 | 0.0208 → 0.0306 |
| 32 | 2101.11902 | 2 → 2 | 2/2 → 2/2 | 0/2 → 0/2 | 2 → 2 | 0 → 0 | 0 → 0 | 0 → 1 | 6 → 11 | 0.0081 → 0.0181 |
| | **Total** | 1056 → 1054 | 906/1056 → 898/1054 | 369/906 → 353/898 | 60 → 300 | 0 → 36 | 0 → 1 | 10 → 28 | 221 → 268 | 0.3618 → 0.7645 |

Compiled: 20 of 20 (old 20 of 20); no repair: 3 (old 10 )
Source-check failures: 2 (old 3 )
Input tokens per paper call, mean: library chars 222698 (old 99433 )

## Reruns (5 papers), new library

| Paper | Records run 1 / run 2 | Same (conditions, unit, value) | Same (unit, value) | Old library: records / same(c,u,v) / same(u,v) |
|---|---|---|---|---|
| 1311.5943 | 65 / 59 | 0 (0%) | 49 (65%) | 60 / 63 / 0 (0%) / 28 (29%) |
| 2005.04338 | 2 / 0 | 0 (0%) | 0 (0%) | 14 / 9 / 9 (64%) / 9 (64%) |
| 2012.09314 | 12 / 12 | 0 (0%) | 12 (100%) | 14 / 12 / 0 (0%) / 12 (86%) |
| 2103.07957 | 0 / 0 | 0 (0%) | 0 (0%) | 0 / 0 / 0 (0%) / 0 (0%) |
| 2103.17110 | 28 / 13 | 0 (0%) | 2 (5%) | 1 / 1 / 0 (0%) / 1 (100%) |

## Does the library get used?

Papers whose merged file imports an earlier reading file: 5 of 20 (none did before the merges: the instruction does not say the files can be imported).
Remaining duplicate-looking top-level names across files: {'Material': 10, 'CrystalStructure': 5, 'SpinTreatment': 7, 'Conditions': 14, 'Calculation': 8, 'Functional': 10}

## Coverage of the seven topics by the sources (model's reading of the merged files, names checked to exist)

- materials: 12 definitions 
- structure: 7 definitions 
- conditions: 11 definitions 
- method: 13 definitions 
- band gap: 11 definitions 
- formation energy: 3 definitions 
- magnetic moment: 6 definitions 

## Cost and tokens

Sources $0.308; merges $0.181 (sources, layer 1, layer 2) plus one empty first attempt $0.014 and a repeated coverage call; papers $0.764; reruns $0.119; coverage $0.010.
Total imputed $1.382. Tokens: {'input_tokens': 464, 'output_tokens': 1249898, 'cache_write_tokens': 5600561, 'cache_read_tokens': 5695900}
