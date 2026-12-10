## Words per source (1c: slot words, library from scratch)

| Rank | Source | Compiled | Repairs | Words | Types | New slot types | …in a slot that already had a type | “New because” lines | Reused words | Lookups | Cost $ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | birds-eye-dft-2006 | yes | 0 | 15 | 14 | 10 | 0 | 0 | 0 | 0 | 0.0172 |
| 2 | dft-solid-state-2014 | yes | 0 | 6 | 4 | 3 | 3 | 2 | 8 | 1 | 0.0145 |
| 3 | oqmd-accuracy-2015 | yes | 2 | 10 | 3 | 2 | 2 | 1 | 11 | 1 | 0.0226 |
| 4 | dft-plus-u-2018 | yes | 1 | 6 | 4 | 2 | 2 | 1 | 6 | 1 | 0.0162 |
| 5 | periodic-systems-basics-2019 | yes | 1 | 10 | 8 | 6 | 6 | 2 | 8 | 1 | 0.0185 |
| 6 | collinear-magnetic-order-2019 | yes | 0 | 9 | 8 | 6 | 6 | 0 | 18 | 1 | 0.0149 |
| 7 | gga-band-gap-benchmark-2020 | yes | 1 | 4 | 3 | 2 | 2 | 1 | 6 | 1 | 0.0195 |
| 8 | practical-intro-dft-2020 | yes | 1 | 11 | 6 | 5 | 5 | 2 | 11 | 2 | 0.0179 |
| 9 | energy-corrections-mp2020-2021 | yes | 2 | 10 | 9 | 8 | 8 | 2 | 7 | 2 | 0.0250 |
| 10 | ht-magnetic-materials-2021 | yes | 1 | 10 | 10 | 8 | 8 | 3 | 6 | 1 | 0.0305 |
| 11 | mixing-scheme-2022 | yes | 2 | 6 | 5 | 3 | 3 | 1 | 7 | 2 | 0.0230 |
| 12 | electrons-magnetism-lectures-2024 | yes | 0 | 11 | 10 | 3 | 3 | 4 | 0 | 2 | 0.0286 |
| | **Total** | 12/12 | 11 | 108 | 84 | 58 | 48 | 19 | 88 | 15 | 0.2483 |

Types filling each slot in the frozen library: {'conditions': 12, 'method': 9, 'property': 31, 'subject': 6}
Types without a slot instance (support types): 26 

## Merges (words only)

1 groups proposed, 0 dropped (named a type), cost $0.0112.

| Kept | Replaced | Result | The model's one-line reason |
|---|---|---|---|
| S03_oqmd_accuracy_2015:Kirklin2015.oqmdMethod | S05_periodic_systems_basics_2019:Kratzer2019.kohnShamBrillouinZone | merged | Each is the value `.dft .kohnSham` of type `Hasnip2014.Method`, naming the self-consistent Kohn-Sham route. |
| S03_oqmd_accuracy_2015:Kirklin2015.oqmdMethod | S07_gga_band_gap_benchmark_2020:Borlido2020.kohnShamEigenvalueGap | merged | Each is the value `.dft .kohnSham` of type `Hasnip2014.Method`, naming the self-consistent Kohn-Sham route. |

## Papers: old library → 1b → 1c (1c = reading 1 of 2)

| Rank | Paper | Records | Grounded | Grounded-altered caught | MP named / checkable / matched | Repairs | Not-fitting | Cost $ (1c: both readings) |
|---|---|---|---|---|---|---|---|---|
| 13 | 1311.5943 | 60 → 65 → 0 | 59/60 → 65/65 → 0/0 | 36/59 → 40/65 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 0 → 1 | 13 → 14 → 12 | 0.018 → 0.028 → 0.025 |
| 14 | 2008.08781 | 23 → 4 → 0 | 22/23 → 0/4 → 0/0 | 6/22 → 0/0 → 0/0 | 1/0/0 → 2/0/0 → 0/0/0 | 1 → 2 → 1 | 13 → 10 → 15 | 0.019 → 0.023 → 0.026 |
| 15 | 2008.06838 | 189 → 243 → 0 | 139/189 → 211/243 → 0/0 | 38/139 → 48/211 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 1 → 1 → 0 | 18 → 14 → 16 | 0.036 → 0.040 → 0.034 |
| 16 | 2007.11027 | 83 → 83 → 0 | 83/83 → 83/83 → 0/0 | 48/83 → 48/83 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 1 → 1 | 11 → 14 → 17 | 0.017 → 0.115 → 0.027 |
| 17 | 2005.04338 | 14 → 2 → 0 | 14/14 → 2/2 → 0/0 | 0/14 → 0/2 → 0/0 | 0/0/0 → 2/0/0 → 0/0/0 | 1 → 3 → 0 | 9 → 14 → 9 | 0.017 → 0.025 → 0.014 |
| 18 | 2103.00984 | 29 → 43 → 0 | 29/29 → 7/43 → 0/0 | 8/29 → 5/7 → 0/0 | 3/0/0 → 3/0/0 → 0/0/0 | 1 → 1 → 0 | 13 → 14 → 19 | 0.024 → 0.041 → 0.030 |
| 19 | 2103.09652 | 55 → 76 → 0 | 47/55 → 63/76 → 0/0 | 39/47 → 39/63 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 1 → 2 → 1 | 13 → 11 → 13 | 0.023 → 0.038 → 0.023 |
| 20 | 2103.13795 | 20 → 0 → 0 | 14/20 → 0/0 → 0/0 | 2/14 → 0/0 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 0 → 1 | 7 → 10 → 11 | 0.012 → 0.014 → 0.013 |
| 21 | 2103.17110 | 1 → 28 → 0 | 1/1 → 23/28 → 0/0 | 1/1 → 3/23 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 1 → 2 → 1 | 16 → 27 → 13 | 0.024 → 0.047 → 0.022 |
| 22 | 2104.00291 | 8 → 8 → 0 | 8/8 → 8/8 → 0/0 | 3/8 → 3/8 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 1 → 1 | 16 → 15 → 10 | 0.015 → 0.025 → 0.017 |
| 23 | 2102.12215 | 14 → 23 → 0 | 12/14 → 21/23 → 0/0 | 10/12 → 13/21 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 2 → 1 | 11 → 15 → 15 | 0.019 → 0.040 → 0.016 |
| 24 | 2011.10139 | 378 → 294 → 0 | 331/378 → 236/294 → 0/0 | 111/331 → 80/236 → 0/0 | 0/0/0 → 288/36/1 → 0/0/0 | 0 → 2 → 0 | 9 → 10 → 6 | 0.021 → 0.037 → 0.017 |
| 25 | 2012.09314 | 14 → 12 → 0 | 14/14 → 12/12 → 0/0 | 13/14 → 11/12 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 1 → 0 | 11 → 14 → 11 | 0.016 → 0.025 → 0.018 |
| 26 | 2104.10991 | 74 → 93 → 0 | 57/74 → 91/93 → 0/0 | 10/57 → 25/91 → 0/0 | 48/0/0 → 2/0/0 → 0/0/0 | 0 → 1 → 1 | 8 → 14 → 12 | 0.014 → 0.033 → 0.024 |
| 27 | 2105.11319 | 26 → 1 → 0 | 12/26 → 1/1 → 0/0 | 10/12 → 0/1 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 0 → 1 → 1 | 9 → 13 → 20 | 0.014 → 0.100 → 0.017 |
| 28 | 2012.10778 | 11 → 23 → 0 | 11/11 → 19/23 → 0/0 | 3/11 → 7/19 → 0/0 | 4/0/0 → 0/0/0 → 0/0/0 | 1 → 3 → 2 | 9 → 13 → 15 | 0.016 → 0.038 → 0.028 |
| 29 | 2103.07957 | 0 → 0 → 0 | 0/0 → 0/0 → 0/0 | 0/0 → 0/0 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 1 → 0 → 1 | 7 → 9 → 9 | 0.009 → 0.015 → 0.012 |
| 30 | 2103.00608 | 38 → 37 → 0 | 34/38 → 37/37 → 0/0 | 25/34 → 26/37 → 0/0 | 2/0/0 → 1/0/0 → 0/0/0 | 1 → 2 → 1 | 8 → 12 → 13 | 0.020 → 0.033 → 0.023 |
| 31 | 2107.07028 | 17 → 17 → 0 | 17/17 → 17/17 → 0/0 | 6/17 → 5/17 → 0/0 | 0/0/0 → 0/0/0 → 0/0/0 | 1 → 2 → 1 | 14 → 14 → 9 | 0.021 → 0.031 → 0.023 |
| 32 | 2101.11902 | 2 → 2 → 0 | 2/2 → 2/2 → 0/0 | 0/2 → 0/2 → 0/0 | 2/0/0 → 2/0/0 → 0/0/0 | 0 → 1 → 1 | 6 → 11 → 8 | 0.008 → 0.018 → 0.016 |
| | **Total** | 1056 → 1054 → 0 | 906/1056 → 898/1054 → 0/0 | 369/906 → 353/898 → 0/0 | 60/0/0 → 300/36/1 → 0/0/0 | 10 → 28 → 16 | 221 → 268 → 253 | 0.362 → 0.764 → 0.425 |

Compiled: old 20/20, 1b 20/20, 1c reading 1 20/20, reading 2 19/20. Without repair: old 10, 1b 3, 1c reading 1 5 (reading 2: 8).

## Do records use library words? (1c, both readings)

| Paper | Reading | Records | Library subject | Library conditions | Both | Conditions empty (PUnit) | Own types defined | Imports |
|---|---|---|---|---|---|---|---|---|
| 1311.5943 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1311.5943 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2008.08781 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2008.08781 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2008.06838 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2008.06838 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2007.11027 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2007.11027 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2005.04338 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2005.04338 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.00984 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.00984 | 2 | 2 | 2 | 2 | 2 | 0 | 0 | 3 |
| 2103.09652 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.09652 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.13795 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.13795 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.17110 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.17110 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2104.00291 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2104.00291 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2102.12215 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2102.12215 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2011.10139 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2011.10139 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2012.09314 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 3 |
| 2012.09314 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2104.10991 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2104.10991 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2105.11319 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2105.11319 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2012.10778 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2012.10778 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.07957 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.07957 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.00608 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2103.00608 | 2 | did not compile | | | | | | |
| 2107.07028 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2107.07028 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 2101.11902 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| 2101.11902 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| | **Total** | 2 | 2 (100%) | 2 (100%) | 2 (100%) | 0 | 0 | |

## Consistency between the two readings (1c)

| Paper | Records 1 / 2 | Same value (of union) | …same subject | …same conditions | …all three (of union) | Old: same value / 1b: same value (5 reruns) |
|---|---|---|---|---|---|---|
| 1311.5943 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | 29% / 65% |
| 2008.08781 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2008.06838 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2007.11027 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2005.04338 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | 64% / 0% |
| 2103.00984 | 0 / 2 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2103.09652 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2103.13795 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2103.17110 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | 100% / 5% |
| 2104.00291 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2102.12215 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2011.10139 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2012.09314 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | 86% / 100% |
| 2104.10991 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2105.11319 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2012.10778 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2103.07957 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | 0% / 0% |
| 2103.00608 | a reading did not compile | | | | | |
| 2107.07028 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| 2101.11902 | 0 / 0 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) |  |
| **Total** | 0 / 2 | 0 (0%) | 0 (0%) | 0 (0%) | 0 (0%) | |

## Cost and tokens

Sources $0.248; merge $0.011; papers (40 readings) $0.425; total $0.684. Tokens: {'input_tokens': 502, 'output_tokens': 453849, 'cache_write_tokens': 2992526, 'cache_read_tokens': 8318742}
Index: 103 lines for the frozen library. Lookups by papers: 34.

## Gaps the sources leave (from the papers' own Not-fitting lines)

- subject: 6 types: Capelle2006.CoulombSystem, Hasnip2014.Crystal, Kratzer2019.Slab, Horton2019.Ordering, Wang2021.Species, Ralph2026.Metal
- property: 31 types: Capelle2006.ElectronAffinity, Capelle2006.FundamentalGap, Capelle2006.GroundStateEnergy, Capelle2006.IonizationEnergy, Capelle2006.KohnShamGap, Capelle2006.XcDiscontinuity, Capelle2006.XcEnergy, Kirklin2015.FormationEnergy, Kratzer2019.AtomicForce, Kratzer2019.FermiEnergy, Kratzer2019.FreeEnergy, Kratzer2019.ZeroEnergy, Horton2019.AtomicMoment, Horton2019.EnumerationIndex …
- conditions: 12 types: Capelle2006.DftConditions, Hasnip2014.Conditions, Kirklin2015.Conditions, Tolba2018.UConditions, Kratzer2019.Conditions, Horton2019.Conditions, Borlido2020.Conditions, Rademaker2020.Conditions, Wang2021.Conditions, Zhang2021.Conditions, Kingsbury2022.Conditions, Ralph2026.Conditions
- method: 9 types: Capelle2006.DftMethod, Hasnip2014.Method, Tolba2018.Method, Horton2019.Method, Rademaker2020.Method, Wang2021.Method, Zhang2021.Method, Kingsbury2022.Method, Ralph2026.Method

Not-fitting lines naming a slot (both readings): {'subject': 167, 'property': 163, 'conditions': 30, 'method': 39}; lines in total: 495.
Records written in 40 readings: 2 ; readings that wrote none: 38 of 39 compiled.
