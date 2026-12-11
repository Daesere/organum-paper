## MAT-READ-3c: stopped at the $6 ceiling inside the second definition pass; no 3b-versus-3c table

Written for: Thoma, deciding whether to raise the ceiling. **The round did not finish.** The guard stopped it at $6.04 imputed (rule 8) while the second definition pass was running. Nothing the question asks for (ledger loss per stage, wrong records, choice agreement, items rescued by changes 2-4, unit errors after) was produced for 3c. What follows is what was measured before the stop, and the 3b baseline for the same five papers.

### Change 1, parser (code only, no model)

Over the 20 papers: 36 table captions had no parsed table; 8 now have one (65 rows, 154 numeric cells); the rest stay unparsed because the lines after the caption give fewer than 2 rows or 3 numbers (reasons per caption in 3c/parser.json). All 19 table-like sentences became one-row tables (1294 numeric cells; the sentence units are dropped, so their 3b labels are orphaned). Candidates: 3259 before, 4679 after (1439 new). On the five papers:

| Paper | Captions without a table | Tables recovered | Table-like sentences converted | Candidates before | after |
|---|---|---|---|---|---|
| 2008.08781 | 0 | 0 | 0 | 132 | 132 |
| 2012.09314 | 3 | 2 | 1 | 157 | 527 |
| 2012.10778 | 2 | 0 | 0 | 149 | 149 |
| 2103.17110 | 2 | 0 | 1 | 379 | 423 |
| 2104.10991 | 4 | 2 | 1 | 253 | 290 |

The recovered tables add 371 (2012.09314), 45 (2103.17110) and 38 (2104.10991) candidates per read that 3b never saw; they had to be labelled anew (3 Haiku votes) and are in the cost.

### Change 2, unit words (pass completed)

Stage 2's unit choice produced 54 proposals from the 10 paper-reads; one Sonnet grouping call made 22 concepts; one Sonnet call per concept gave dimension, factor and a pint expression; code compared them with pint's standard table: 22 of 22 accepted at the first answer, 0 rejections to log. Code (not the model) wrote each Lean word from the checked values and compiled it. Self-test of the check on the 3b error class: meV with factor 1e-22 is rejected ("factor 1E-22 differs from the standard table's value for 'meV' by a relative 3.76e-01"); kcal/mol with factor 1000 is rejected (relative 7.61e-01).

| Unit word | Symbols | Factor (coherent SI) |
|---|---|---|
| W3c.Dimensionless | 1, dimensionless | 1 |
| W3c.Percent | % | 0.01 |
| W3c.MilliElectronVoltPerAtom | meV/atom | 1.602176634E-22 |
| W3c.WattPerMeterKelvin | W m−1 K−1, W m-1 K-1, Wm−1K−1, W/(m K), W/mK | 1 |
| W3c.ReciprocalCentimeter | cm−1, cm-1 | 100 |
| W3c.EVPerAngstromSquared | eV/Å², eV/˚A2, eV Å^-2, eV/Å^2 | 16.02176634 |
| W3c.MilliElectronVolt | meV | 1.602176634E-22 |
| W3c.BohrMagneton | μB, μ_B | 9.2740100783E-24 |
| W3c.Degree2 | ∘, ° | 0.017453292519943295 |
| W3c.PerSquareCentimeter | cm^-2, cm^{-2}, cm⁻², per cm^2 | 10000 |
| W3c.Femtosecond | fs | 1E-15 |
| W3c.Nanosecond | ns | 1E-9 |
| W3c.Microsecond | μs | 0.000001 |
| W3c.Tesla | T | 1 |
| W3c.ElectronMass | m_0, m0, m_e, me | 9.1093837015E-31 |
| W3c.Nanometer | nm | 1E-9 |
| W3c.Kelvin | K | 1 |
| W3c.MilliHartreePerElectron | mHa | 4.3597447222071E-21 |
| W3c.MixedUnitsTable | mixed | 1 |
| W3c.MilliAngstrom | m˚A, mÅ, mÅ, mA˚, milli-angstrom | 1E-13 |
| W3c.GigaPascal | GPa | 1E+9 |
| W3c.KilocaloriePerMole | kcal/mol | 4184 |

What the check does not catch: it tests a word against pint, not whether the word means what the paper means. `MixedUnitsTable` (factor 1, dimensionless) and `Degree2` are concepts that pass because they are consistent with pint. `BohrMagneton` takes pint's older constant (9.2740100783e-24), which differs from the library's CODATA 2022 word by 1.4e-9 and passes the 1e-6 tolerance.

Unit errors **before** (3b Haiku records of the 5 papers, by the same pint check: the record's physical value against the number as written times the unit the text writes next to it, or in the table header or caption):

| Read | Records | Checked | Wrong | Unchecked (no unit found or not parseable) |
|---|---|---|---|---|
| r1 | 86 | 69 | 65 | 17 |
| r2 | 87 | 30 | 20 | 57 |

These are records written, before the ledger drops flagged ones. Examples of 'wrong': 37, 192, 151, 76 meV-scale values stored as 10^-22 J in 2012.10778 (a meV is 1.602e-22 J). Unit errors **after**: not measured, the round stopped before the records were written again.

### Changes 3 and 4, not completed

Stages 4-5 ran on the 10 paper-reads with unit words and named 399 items as missing words (3b, same papers: 188 and 263 items ended as 'word not definable' in r1 and r2; the two counts are not comparable because 3c adds the recovered tables' items and a different prompt). The second definition pass then started: the grouping call ran and Sonnet had written 285 concept modules when the guard fired. The definition calls of both passes cost $4.03 (22 units, 2 groupings, 191 pass-2 definitions up to the stop, repairs included); the Haiku stages and the smoke run before it cost about $2.0. The pass-2 results were held in memory and are lost: the run wrote its checkpoint only after the whole pass. The judge retry and the rerun of stages 4-6 on the affected items never ran.

### 3b Haiku on the same five papers (baseline, from 3b's saved reads)

| | r1 | r2 |
|---|---|---|
| Ledger items | 1,107 | 1,114 |
| Records kept | 15 | 26 |
| Word not definable | 188 | 263 |
| Failed check | 76 | 69 |
| No compile after 3 rounds | 70 | 3 |
| Records written / judged 'different' | 86 / 63 | 87 / 28 |

### Cost

$6.04 imputed of the $6 ceiling: units pass and pass-2 definitions and grouping $4.03, Haiku stages (new cells' stage 1-2, unit choice, stages 4-5 of 10 reads) and the one-paper smoke run about $2.0. The session's own token use is not visible to the session.

### Why it stopped, and what would finish it

Pass 2 defines one concept per reported missing word. 399 items across 10 paper-reads named at least 285 distinct words, at about $0.02 each in Sonnet: more than the $6 ceiling on its own once the other steps are counted. I did not project this before starting and I did not checkpoint it; both are my errors. Options, none run:
1. Raise the ceiling to about $12 and rerun the whole round (about $2 for the Haiku stages again, $5-6 for pass 2, about $1.5 for the rerun, retry and judge).
2. Keep $6 and define the missing words of r1 only (the r2 reads then reuse r1's words, which also ends the two reads' separate definitions); about $3.
3. Keep $6 and define only the missing words named by 2 or more items; fewer concepts, but the brief's 'every word' is then not met.

Prediction (wrong records and stage 4-5 losses fall, choice agreement rises): untested.

