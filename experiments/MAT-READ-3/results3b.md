## MAT-READ-3b: broad candidates, stage 2 not a gate, one shared frozen layer, two reads of every paper (column 3b) against MAT-READ-3's S-new

Reference for both columns: the 3259 candidates of the broad rule (any sentence with a number or a comparison, any numeric table cell outside a header row) holding 10775 numbers, 20 papers. S-new (MAT-READ-3) is re-scored on this reference from its saved results: its candidates are a subset of these (same ids). Counts are means of r1 and r2 unless noted. Round spend by phase (imputed $): {"build": 6.1344, "read_r1": 2.8857, "read_r2": 2.5752, "opus": 0.2921, "sonnet_r1": 3.842, "sonnet_r2": 3.442}, total 19.17 of the $20 ceiling.

| Measure | S-new | 3b |
|---|---|---|
| Papers done (r1/r2) | 20/20 | 20/20 |
| Candidates in the run (values) | 835 (1319) | 3259 (10775) |
| Ledger items | 924 | 3391 |
| Records | 137 | 270 |
| Claim proveds | 0.0 | 9.5 |
| Claim disproveds | 0.5 | 1.0 |
| Claim opens | 0.0 | 6.0 |
| Reason: duplicate of item | 80.0 | 5.5 |
| Reason: failed check | 60.5 | 194.0 |
| Reason: figure only | 12.0 | 3.5 |
| Reason: no compile after 3 rounds | 33.5 | 103.0 |
| Reason: no majority | 9.0 | 40.0 |
| Reason: no value stated | 17.5 | 166.5 |
| Reason: out of scope | 441.5 | 2114.5 |
| Reason: word not definable | 206.0 | 659.0 |
| Items with no status | 0.0 | 0.0 |
| Coverage per number, record or decided claim | 0.8% | 1.7% |
| Coverage per number, by a record | 0.8% | 1.5% |
| Choice agreement r1 vs r2, records and claims (Jaccard over candidate ids used) | 0.22 (union 99) | 0.30 (union 153) |
| Translation agreement on candidates both runs used | 0.50 (of 22) | 0.89 (of 45) |
| Judge 'different' rate (records) | 101/274 = 36.9% | 200/540 = 37.0% |
| Planted errors caught | S-new r1 plants: 50/50 records, 6/7 claims (MAT-READ-3) | not run in 3b (not asked) |
| $ per paper per read (imputed; the layer is not included) | 0.056 | 0.136 |
| $ per paper including the layer (3b: build pass and layer once, shared by both reads) | 0.150 | 0.289 |
| $ total, both runs (3b: reads plus build pass and layer) | 6.00 | 11.57 |


### Stage-1 label agreement, apart from record choice

Label agreement is on the majority label of each candidate in r1 and r2 (a 'no majority' counts as a label); kappa is Cohen's kappa over those labels; 'in' = labelled data, both or claim. Record-level choice agreement (main table) is a different measure: which candidates ended as records or decided claims.

| Measure | S-new | 3b |
|---|---|---|
| Candidates labelled in both runs | 835 | 3259 |
| Label agreement r1 vs r2 | 0.93 | 0.91 |
| Cohen's kappa r1 vs r2 | 0.88 | 0.86 |
| 'In' set (data, both, claim): Jaccard r1 vs r2 (sizes) | 0.96 (571, 573) | 0.92 (1166, 1168) |
| Pairwise agreement among the 3 votes (both runs) | 4368/4999 = 0.87 | 17136/19359 = 0.89 |
| Unanimous 3 of 3 / 2 of 3 / no majority (both runs) | 1358 / 294 / 18 | 5349 / 1089 / 80 |

Labels after majority, S-new (both runs): {'out of scope': 381, 'data': 889, 'claim': 77, 'both': 178, 'neither': 127, 'no majority': 18}

Labels after majority, 3b (both runs): {'out of scope': 3634, 'claim': 704, 'neither': 470, 'data': 1366, 'no majority': 80, 'both': 264}

### Ledger loss per stage (mean of r1 and r2)

A ledger item ends in exactly one place: kept (a record or a decided claim) or lost at the stage that gave it its reason. 1 labels = out of scope, neither or no majority; 2 words = no stage-2 answer; 4 records = data items that did not become a record (word not definable, no value stated, no compile, number or unit not writable, failed check); 5 claims = claim items that did not reach a decision; 6 checks = flagged by stage 6.

| Stage | S-new | 3b |
|---|---|---|
| Ledger items | 924 | 3391 |
| lost at 1 labels | 263.0 | 2092.0 |
| lost at 2 words | 0.0 | 0.0 |
| lost at 4 records | 441.0 | 652.5 |
| lost at 5 claims | 122.0 | 426.0 |
| lost at 6 checks | 34.0 | 115.5 |
| kept (record or decided claim) | 64.0 | 105.0 |

### Per-slot agreement, r1 vs r2

Definitions as in MAT-READ-3 (choice: Jaccard of the words in the slot over candidates both runs used; translation: identical slot text over record pairs with the same candidate and value).

| Column | Slot | Choice (words) | Translation (identical) | Record pairs |
|---|---|---|---|---|
| S-new | value | 0.94 | 1.00 | 33 |
| S-new | subject | 0.42 | 0.64 | 33 |
| S-new | property | 0.42 | 0.67 | 33 |
| S-new | conditions | 0.72 | 0.85 | 33 |
| S-new | method | 0.08 | 0.30 | 33 |
| 3b | value | 0.96 | 0.98 | 89 |
| 3b | subject | 0.34 | 0.24 | 89 |
| 3b | property | 0.68 | 0.42 | 89 |
| 3b | conditions | 0.14 | 0.08 | 89 |
| 3b | method | 0.10 | 0.12 | 89 |

Shared layer (3b): 305 proposals -> 244 concepts, 244 compiled, repairs 14, probe True, frozen by sha256 of 244 files (checked before every read), layer cost $5.165, build-pass stage 1-2 $0.970.
Words stage 2 asked for that the frozen layer did not hold, set to 'none': {'unresolved words (set to none)': 1796}.

3b ledgers that close: 40/40; papers with an error: [].

### Per run

| Column | Run | Papers | Ledger items | Records | Cost $ |
|---|---|---|---|---|---|
| S-new | r1 | 20 | 923 | 180 | 3.136 |
| S-new | r2 | 20 | 925 | 94 | 2.860 |
| 3b | r1 | 20 | 3386 | 299 | 2.859 |
| 3b | r2 | 20 | 3396 | 241 | 2.575 |

### Tokens and imputed cost by stage and model

| Column | Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |
|---|---|---|---|---|---|---|---|---|
| S-new | s1 | claude-haiku-5-5 | 618 | 2472 | 413769 | 1192999 | 1070675 | 0.367 |
| S-new | s2 | claude-haiku-5-5 | 57 | 228 | 741675 | 2279871 | 0 | 0.656 |
| S-new | s3d | claude-sonnet-5-5 | 198 | 792 | 147837 | 839122 | 15178 | 3.579 |
| S-new | s3g | claude-sonnet-5-5 | 2 | 8 | 13076 | 19939 | 0 | 0.181 |
| S-new | s4 | claude-haiku-5-5 | 128 | 3434 | 601522 | 595748 | 216202 | 0.378 |
| S-new | s5 | claude-haiku-5-5 | 47 | 188 | 33898 | 116853 | 14464 | 0.032 |
| S-new | s6 | claude-haiku-5-5 | 25 | 2486 | 26713 | 36407 | 0 | 0.018 |
| S-new | s6 | claude-sonnet-5-5 | 25 | 100 | 25223 | 213572 | 0 | 0.786 |
| 3b (reads + build pass + layer) | s1 | claude-haiku-5-5 | 1413 | 5652 | 1877671 | 2212431 | 2407485 | 1.240 |
| 3b (reads + build pass + layer) | s2 | claude-haiku-5-5 | 126 | 504 | 1538156 | 7762087 | 37722 | 1.740 |
| 3b (reads + build pass + layer) | s3d | claude-sonnet-5-5 | 258 | 1032 | 201028 | 1174575 | 71404 | 4.956 |
| 3b (reads + build pass + layer) | s3g | claude-sonnet-5-5 | 1 | 4 | 15022 | 23362 | 0 | 0.209 |
| 3b (reads + build pass + layer) | s4 | claude-haiku-5-5 | 188 | 752 | 1666106 | 1727954 | 535107 | 1.054 |
| 3b (reads + build pass + layer) | s5 | claude-haiku-5-5 | 889 | 3556 | 636776 | 2021644 | 1046617 | 0.582 |
| 3b (reads + build pass + layer) | s6 | claude-haiku-5-5 | 57 | 4950 | 63212 | 75208 | 0 | 0.042 |
| 3b (reads + build pass + layer) | s6 | claude-sonnet-5-5 | 57 | 228 | 66248 | 433445 | 0 | 1.747 |
(s3g = concept grouping, s3d = definitions; s6 holds the Haiku restatement and the Sonnet judge. Prices: platform.claude.com/docs/en/about-claude/pricing, read 2026-12-10: Opus 5.5 $4 in / $20 out / $5 cache write / $0.20 cache read per MTok; Sonnet 5.5 $2 / $10 / $2.50 / $0.10; Haiku 5.5 $0.10 / $0.50 / $0.125 / $0.01 up to 100,000 prompt tokens, higher above (not applied; no Haiku prompt passed it as far as the stage prompts go).)

### Tables the parser misses (3b candidates.json)

Captions in the raw text with no parsed table of the same label, and sentence units that look like table rows (6 or more numbers, at least half of the tokens numeric). A caption label can repeat (a 'Table 1' of a supplement, or a caption cited in the text), so these are upper bounds.

| Paper | Table captions in text | Parsed tables | Captions without a parsed table | Table-like sentences |
|---|---|---|---|---|
| 1311.5943 | 3 | 0 | I, II, II | 0 |
| 2005.04338 | 0 | 0 | - | 0 |
| 2007.11027 | 6 | 2 | I, I, I, S1 | 0 |
| 2008.06838 | 9 | 6 | 1, 1 | 10 |
| 2008.08781 | 1 | 1 | - | 0 |
| 2011.10139 | 3 | 0 | 1, S1, S1 | 3 |
| 2012.09314 | 5 | 2 | 1, 3, 4 | 1 |
| 2012.10778 | 2 | 0 | I, II | 0 |
| 2101.11902 | 2 | 2 | - | 0 |
| 2102.12215 | 1 | 1 | - | 0 |
| 2103.00608 | 3 | 2 | - | 0 |
| 2103.00984 | 4 | 0 | S1, S2, S3, S4 | 0 |
| 2103.07957 | 4 | 0 | III, I, II, III | 0 |
| 2103.09652 | 1 | 0 | 1 | 1 |
| 2103.13795 | 1 | 1 | - | 0 |
| 2103.17110 | 3 | 1 | 1, 1 | 1 |
| 2104.00291 | 1 | 0 | 1 | 0 |
| 2104.10991 | 7 | 3 | I, II, III | 1 |
| 2105.11319 | 4 | 1 | 2, 2, 2 | 0 |
| 2107.07028 | 8 | 3 | S1, III, III, IV | 2 |
| Total | 68 | 25 | 39 | 19 |

### Sonnet as the stage 4-5 reader against Haiku, 5 papers read twice: 2008.08781, 2012.09314, 2012.10778, 2103.17110, 2104.10991

Chosen at seed 0 among the papers with at least 5 data items in both Haiku reads. Same stage 1-2 results (each run's own) and the same frozen layer; stages 4-6 rerun with Sonnet as the stage 4-5 reader (the stage 6 judge is Sonnet in both).

| Measure | Haiku reader | Sonnet reader |
|---|---|---|
| Records (mean of r1, r2) | 86.5 | 100.0 |
| Coverage per number | 0.8% | 2.0% |
| Choice agreement r1 vs r2 | 0.11 (union 45) | 0.47 (union 86) |
| Translation agreement | 0.25 (of 4) | 0.97 (of 38) |
| value: choice / translation (pairs) | 0.71 / 0.60 (5) | 0.89 / 0.92 (53) |
| subject: choice / translation (pairs) | 0.64 / 0.00 (5) | 0.99 / 0.85 (53) |
| property: choice / translation (pairs) | 0.22 / 0.40 (5) | 0.83 / 0.79 (53) |
| conditions: choice / translation (pairs) | 0.40 / 0.00 (5) | 0.74 / 0.58 (53) |
| method: choice / translation (pairs) | 0.70 / 0.80 (5) | 0.79 / 0.70 (53) |
| Judge 'different' (records) | 91/173 | 39/200 |
| Ledger 4 records (mean) | 229.5 | 226.0 |
| Ledger 5 claims (mean) | 121.0 | 119.0 |
| Ledger 6 checks (mean) | 61.0 | 29.5 |
| Ledger kept (mean) | 28.5 | 65.5 |

Sonnet-reader reruns, stages 4-6 only:

| Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |
|---|---|---|---|---|---|---|---|
| s4 | claude-sonnet-5-5 | 36 | 144 | 268842 | 362290 | 790 | 3.595 |
| s5 | claude-sonnet-5-5 | 285 | 1140 | 113431 | 712892 | 13936 | 2.920 |
| s6 | claude-haiku-5-5 | 22 | 2157 | 24559 | 34838 | 0 | 0.017 |
| s6 | claude-sonnet-5-5 | 22 | 88 | 28926 | 185200 | 0 | 0.752 |

Sonnet-reader stages 4-6, 10 paper-reads: $7.28. Ledgers that close: 10/10.

### Opus on the judge's 'different' (claude-opus-5-5)

Pool: 200 records called 'different' in the two 3b reads; 40 drawn at random (seed 0). Opus decides wrong record or strict judge. Result: {'wrong record': 33, 'unclear': 2, 'strict judge': 5}. Cost $0.292.

| # | Paper | Run | Opus | Opus, one line | Judge's reason |
|---|---|---|---|---|---|
| 1 | 2104.10991 | r1 | wrong record | The table states the MAEs are in kcal/mol, but the record stores 1.20 as dimensionless. | The value 1.20 is right, but the table gives kcal/mol, not a dimensionless quantity. |
| 2 | 2107.07028 | r2 | wrong record | The gap is 453 meV (about 7.26e-20 J), but the record's unit is 10^-22 J, which does not equal a meV. | The unit is wrong: 453 meV ≠ 453×10^-22 J. |
| 3 | 2105.11319 | r1 | wrong record | 12.4 Å is only the upper end of the 1.8–12.4 Å range, yet the record presents it as the lattice constant of the compounds. | 12.4 Å is the upper end of the lattice parameter range, not a single lattice constant of the compounds; the restatement presents it as the value. |
| 4 | 2008.06838 | r1 | wrong record | For the Mo-W-S-Se family the Eg range is 1.44–1.81 eV; 1.55 eV belongs to the Se-Te column. | 1.55 eV is the Se-Te upper bound; the S-Se Eg range is 1.44~1.81. |
| 5 | 2104.10991 | r1 | wrong record | The table caption gives kcal/mol, but the record uses kJ/mol. | The table gives MAEs in kcal/mol, not kJ/mol. |
| 6 | 2012.10778 | r2 | wrong record | 3 W/mK is an upper bound ("lower than") for T ≥ 300 K, but the record states it as a value at 300 K. | 3 W/mK is an upper bound for all 10 compounds (κ⊥ < 3 for T ≥ 300 K), not a reported value for a specific compound. |
| 7 | 2107.07028 | r1 | wrong record | The table gives 9 meV, and the record's 10^-22 J unit misconverts it. | The table gives 9 meV, which is about 1.4×10^-21 J, not 9×10^-22 J. |
| 8 | 2104.10991 | r1 | wrong record | The table states kcal/mol, but the record calls 4.08 dimensionless. | Value 4.08 for SCAN on TMAE is correct, but 'dimensionless' contradicts the kcal/mol unit. |
| 9 | 2104.10991 | r1 | wrong record | The caption gives kcal/mol, but the record uses kJ/mol. | The value 2.51 is right, but the unit should be kcal/mol, not kJ/mol. |
| 10 | 2107.07028 | r1 | wrong record | The table gives 26 meV, and the record's 10^-22 J unit misconverts it. | The table gives 26 meV, which is about 4.2×10^-21 J, not 26×10^-22 J. |
| 11 | 2104.10991 | r1 | wrong record | The table caption gives MAEs in kcal/mol, but the record stores 0.72 as dimensionless. | The value 0.72 is right, but the table gives kcal/mol, not a dimensionless quantity. |
| 12 | 2102.12215 | r2 | wrong record | 0.6 eV is the SO splitting 2ΔSO for tungsten TMDs in general, not an exciton splitting aB specific to WSe2. | 0.6 eV is the SO splitting 2ΔSO for tungsten-based TMDs in general, not an 'exciton splitting parameter aB' of WSe2. |
| 13 | 2104.00291 | r1 | unclear | The 2D hydrogenic model is a Wannier-type model, so the method label is arguable; the paper does state 1.10 eV but rejects the assignment behind it, so whether to record it as WS2's binding energy is not settled. | The value 1.10 eV matches, but the method is the 2D hydrogenic model, not a 'Wannier approximation'. The paper also rejects this value as inconsistent with the reported ~0.6 eV. |
| 14 | 2012.09314 | r2 | wrong record | The text says 2.65 million samples; the record stores 2.65 and drops the 10^6 scale. | The sentence says 2.65 million samples; the restatement calls 2.65 dimensionless, which drops the million scale. |
| 15 | 2103.00608 | r1 | wrong record | 0.005 is the improvement in R² for Exp2 AL, not an R² value. | 0.005 is the R2 improvement for Exp2 AL, not an R2 value. |
| 16 | 2104.10991 | r1 | wrong record | The table unit is kcal/mol; the record encodes kJ/mol. | The table gives MAEs in kcal/mol, not kJ/mol. |
| 17 | 2107.07028 | r2 | wrong record | 88 meV is about 1.41×10^-20 J, not 88×10^-22 J; the unit scale is wrong. | The unit is wrong: 88 meV ≠ 88×10^-22 J. |
| 18 | 2101.11902 | r1 | strict judge | -0.19 eV/atom is the stated formation energy for Co-on-Fe substitution, and the formation energies come from the paper's DFT total-energy calculations, so the record is a fair reading. | The restatement drops that -0.19 eV/atom is a mean over structures, and it says 'DFT', which the text does not state. |
| 19 | 2103.00984 | r2 | wrong record | 0.43 eV is only the lower bound of a reported 0.43-0.54 eV range, yet it is recorded as a single measured level. | 0.43 eV is the lower end of a 0.43-0.54 eV range, not a single value, and these traps are assigned to the (-/0) level only by the authors' suggestion. |
| 20 | 2104.10991 | r1 | wrong record | The table unit is kcal/mol; the record encodes kJ/mol. | The table gives MAEs in kcal/mol, not kJ/mol. |
| 21 | 2012.10778 | r2 | strict judge | The record correctly gives NaSbTe2 a Grüneisen parameter of 1.6 as quoted in the text; nothing in the record claims the value comes from this paper's own calculations. | NaSbTe2 γ = 1.6 is a literature comparison value, not from this paper's calculations. |
| 22 | 2103.00984 | r2 | wrong record | The 4.02 eV/bond value is the bulk Cd-Te per-bond -ICOHP, but the record attaches it to a specific atom pair (48, 52) that the text never gives. | The 4.02 eV/bond is the bulk Cd-Te -ICOHP; the atom indices 48 and 52 are not supported, and the sign convention (-ICOHP) is dropped. |
| 23 | 2103.00608 | r1 | wrong record | The formation energies come from DFT via Eq. 4, not from an ML prediction as the method field states. | The formation energies are DFT-calculated per Eq. 4, not predicted by ML. |
| 24 | 2104.10991 | r1 | wrong record | The table reports kcal/mol, but the record's unit (10^3 J/mol) is kJ/mol. | The value 7.31 is right, but the unit should be kcal/mol, not kJ/mol. |
| 25 | 2101.11902 | r1 | strict judge | -0.10 eV/atom is the reported mean for Ni substitution, and the formation energies are first-principles calculations, so the record is a fair reading. | The restatement drops that -0.10 eV/atom is a mean, and it says 'DFT', which the text does not state. |
| 26 | 2012.10778 | r1 | unclear | The text gives 25-55 cm^-1 for Cs rattler modes, but whether that band counts as acoustic-and-optical is not settled; acoustic branches lie below 35 cm^-1. | The sentence puts the Cs rattler-derived localized phonons in 25–55 cm^-1; calling the bound 'acoustic-and-optical' is unsupported. |
| 27 | 2104.10991 | r1 | wrong record | The table reports kcal/mol, but the record's unit is kJ/mol. | The value 5.29 is right, but the unit should be kcal/mol, not kJ/mol. |
| 28 | 2107.07028 | r1 | wrong record | 9 meV is about 1.44e-21 J, not 9e-22 J, so the unit conversion is wrong. | The table gives 9 meV, which is about 1.4×10^-21 J, not 9×10^-22 J. |
| 29 | 2101.11902 | r2 | wrong record | The subject is an empty placeholder crystal rather than Nd2Fe14B (P42/mnm), so the record loses the identity of the material the 68 atoms belong to. | The restatement claims lattice vectors all zero and an empty atom list, which the paper does not support; the sentence describes Nd2Fe14B with 68 atoms and space group P42/mnm. |
| 30 | 2104.10991 | r2 | wrong record | 1.13 eV is the experimental gap for bulk HfSe2, not the rMGGAC value (0.90 eV), and the material is not a monolayer. | 1.13 eV is the experimental value, not rMGGAC (0.90 eV). |
| 31 | 2104.10991 | r1 | wrong record | The table caption gives MAEs in kcal/mol, but the record stores 0.61 as a dimensionless value. | The value 0.61 is right, but the table gives kcal/mol, not a dimensionless quantity. |
| 32 | 2107.07028 | r1 | strict judge | 90% is the stated figure; 'over' is only a qualifier the record cannot carry, and the accuracy value itself is faithfully captured. | The paper says accuracy of over 90%; the restatement gives exactly 90 and drops the lower-bound 'over'. |
| 33 | 2104.10991 | r1 | wrong record | The record's unit is 10^3 J/mol (kJ/mol), but the table reports kcal/mol. | The value 2.86 is right, but the unit should be kcal/mol, not kJ/mol. |
| 34 | 2103.00984 | r2 | wrong record | The paper tentatively assigns the 0.29 eV trap to the (2-/0) level, not to a -1 to 0 transition. | The 0.29 eV trap is proposed to be the (2-/0) level, not the -1/0 transition. |
| 35 | 2103.17110 | r2 | wrong record | The 45 K Curie temperature is specifically for monolayer CrI3, and the record drops the monolayer condition. | The 45 K Curie temperature applies to monolayer CrI3, but the restatement says the layered magnet CrI3 in general without the monolayer qualifier. |
| 36 | 2103.17110 | r1 | wrong record | 14.5 is the out-of-plane dielectric constant of bulk MoS2, but the record has no material (unit subject). | The value 14.5 is the out-of-plane dielectric constant of bulk MoS2, but the restatement leaves out the material (MoS2) and calls it a bulk-thickness sample. The phrase 'coherent SI unit' is filler. T |
| 37 | 2012.10778 | r2 | wrong record | -1.890 eV/Å² is not -1.890 kg/s² (1 eV/Å² ≈ 16 N/m), so the scale is wrong; the 300 K condition is also not stated for the IFC. | The unit is eV/Å², not kg/s²; the restatement changes the unit. |
| 38 | 2107.07028 | r2 | wrong record | 66 meV is about 1.06×10^-20 J, not 66×10^-22 J, so the unit scale is wrong. | The unit is wrong: 66 meV ≠ 66×10^-22 J. |
| 39 | 2107.07028 | r1 | wrong record | The ~3 eV is a difference in ionization potential used to explain SB1, not the value of the descriptor. | The ~3 eV is a difference in ionization potential used to explain small SB1 values, not the value of the descriptor itself. |
| 40 | 2012.10778 | r2 | strict judge | The text gives γ = 1.5 for BaCuScTe3, and the table's average γ at 300 K is 1.51, consistent with the record. | Grüneisen parameter is given as an averaged value from anharmonic calculations; the restatement is roughly right on the value, but 'at 300 K, from phonon calculations' is acceptable. Still, the table  |


## Reading the table

Written for: Thoma, deciding what the next round changes. No prediction was set for 3b in the brief.

**What moved against S-new (MAT-READ-3), both scored on the 3b reference of 3,259 candidates and 10,775 numbers.**
- Stage-1 labels are stable and are not where the loss is: majority labels agree between r1 and r2 on 0.91 of 3,259 candidates (kappa 0.86; S-new 0.93, kappa 0.88). Record-level choice agreement is 0.30 (S-new 0.22; union 153 against 99 candidates). The gap between the two is the downstream loss.
- Ledger loss per stage (mean per run, 3,391 items): 2,092 end at stage 1 (out of scope, neither, no majority), 0 at stage 2 (it no longer ends items), 652 at stage 4, 426 claims at stage 5, 116 at stage 6; 105 are kept (records and decided claims). S-new, per run: 263 / 0 / 441 / 122 / 34 and 64 kept of 924.
- Coverage per number is 1.7% (S-new 0.8%). The reference now holds every number, so most of it is section, equation, citation and setting numbers that no reader should write as a record.
- Translation agreement is 0.89 on 45 shared candidates (S-new 0.50 on 22). Counts are small. Per slot, 3b agrees on value (0.96 / 0.98) and property choice (0.68), and poorly on conditions (0.14 / 0.08) and method (0.10 / 0.12): the frozen layer holds few conditions and method words, so the readers leave those slots to `PUnit` or invent expressions that differ between runs.
- The judge calls 37.0% of 3b records "different" (S-new 36.9%).
- Cost: $0.136 per paper-read without the layer, $0.289 per paper with the shared layer ($5.17) and build pass ($0.97) counted once over both reads; S-new $0.056 and $0.150.

**Opus on the judge (40 of 200 "different" records, seed 0).** 33 wrong record, 5 strict judge, 2 unclear. So the judge is mostly right and the record writer is wrong. 19 of the 33 are units: kcal/mol written as kJ/mol (7) or as dimensionless (4), meV written as 10^-22 J, which is not a meV (6), a count "2.65 million" written as 2.65, a unit written as kg/s^2 for eV/Å^2. The others are an upper end of a range recorded as a value (3), a bound recorded as a value, a value attached to the wrong material or condition, and a missing subject. The five "strict judge" cases are restatement wording (a mean, the word "over", "DFT" not in the text). One line per record is in the table above.

**Sonnet as the stage 4-5 reader, 5 papers read twice (2008.08781, 2012.09314, 2012.10778, 2103.17110, 2104.10991).** Records 100 against 86.5, choice agreement 0.47 against 0.11, translation 0.97 on 38 shared candidates against 0.25 on 4, judge "different" 39/200 against 91/173, kept items 65.5 against 28.5. Every slot agrees better under Sonnet (subject 0.99 / 0.85, property 0.83 / 0.79, conditions 0.74 / 0.58, method 0.79 / 0.70). The Haiku figures for these 5 papers rest on very small counts (5 record pairs). Cost of Sonnet stages 4-6 for the 10 paper-reads: $7.28, about $0.73 a paper-read; Haiku stages 4-6 averaged about $0.09 a paper-read over all 40.

**Frozen layer.** The shared layer (305 proposals, 244 concepts, all compiled, 14 repairs, probe passed, 244 file hashes checked before every read) is built from the build pass's stage 2. In the reads stage 2 may not add words: 1,796 slot words (over both reads) were set to "none" because no index word fit, and 659 items per run end as "word not definable". Freezing removes the layer-to-layer variance of MAT-READ-3 (per-slot agreement is no longer capped by different new-word names), at the price of those unresolved slots.

## Decisions made in code (not named in the brief)

- Broad candidates: every sentence or figure caption with a number (a digit string, not part of a word) or a comparison (larger, smaller, higher, lower, greater, less, fewer, exceed, outperform, better, worse, than, versus, vs, similar to, same as, comparable, ordering, rank, or one of < > ≤ ≥); every numeric table cell outside a table's header row, first column included. A comparison sentence with no number has no values and counts for candidate coverage only.
- Stage 2 not a gate: its status is kept in a note and set to "ok"; it still chooses words, and a later stage decides. Stage 2 in the reads gets the library index with the layer and the rule "no new word; give 'none' when no index word fits".
- Build pass: stages 1 and 2 on all 20 papers with the broad rule and new words allowed, then one Sonnet grouping call and one Sonnet definition call per concept (as MAT-READ-3, helpers inside the concept's namespace), then the probe and a sha256 per file. The two reads (r1, r2) are full independent readings (their own stage 1 with 3 votes, stage 2, 4, 5, 6) on the frozen layer.
- The Sonnet comparison reuses each read's own stage 1-2 results and reruns stages 4-6 with Sonnet as the stage 4-5 reader. The 5 papers: seed 0 among the 19 papers with at least 5 data items in both Haiku reads.
- Opus: 40 of the 200 records the Sonnet judge called "different" in the two reads, seed 0, 10 records per call; Opus sees the sentence with its paragraph or table, the record's fields, the restatement and the judge's reason. Price from platform.claude.com/docs/en/about-claude/pricing, read 2026-12-10: $4 input, $20 output, $5 cache write, $0.20 cache read per MTok.
- S-new is re-scored on the 3b reference from its saved results (its candidates have the same ids). Planted errors were not run in 3b; the row keeps MAT-READ-3's numbers.
- A unit the model gives as a bare string ("eV", "dimensionless") is read as a unit object; one r1 read (2103.09652) failed on it and was rerun from its cached stage 1-2 results ($0.06).

## Cost

Round total $19.17 imputed, under the $20 ceiling: build pass and layer $6.13, read r1 $2.89, read r2 $2.58, Opus $0.29, Sonnet reader $7.28. The guard at $20 never fired. The session's own token use (rule 3) is not visible to the session and is not reported.

## Design questions for Thoma

1. The unit type carries powers of ten only, and the unit list has no kcal/mol. Both are visible in 19 of Opus's 33 wrong records (kcal/mol as kJ/mol or dimensionless; meV as 10^-22 J). Should the harness add a conversion factor and kcal/mol, or should stage 4 refuse units it cannot write exactly?
2. The reference now counts every number. Should coverage be taken against the numbers a stage-1 majority calls data or both instead, so that section and citation numbers do not dilute it?
3. A frozen layer set 1,796 slot words to "none". Is a layer built from one build pass enough, or should the build pass see more than the stage-2 proposals (for example the conditions and method words of the 12 defining sources)? The brief forbids hand-written words, so this stays a question.
4. Sonnet at stages 4-5 is better on every slot and cuts judge "different" from 53% to 20% on 5 papers, at about eight times the cost of Haiku per paper-read. Is a 20-paper run wanted?
5. The 39 captions without a parsed table and 19 table-like sentences are logged per paper above but not repaired. Should the parser be fixed before the next round?
6. The Sonnet judge is mostly right (Opus: 33 of 40 wrong records). Should the judge be kept as the gate and effort go to the record writer, or should records the judge calls "different" go back to stage 4 once with the judge's reason?
