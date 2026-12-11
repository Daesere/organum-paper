## MAT-READ-3c: parser recovery, unit words, second definition pass, judge retry, on the 5 papers of 3b's Sonnet comparison, read twice

Written for: Thoma. Haiku 5.5 for stages 1-5, Sonnet for grouping, definitions and the judge. Same 5 papers (2008.08781, 2012.09314, 2012.10778, 2103.17110, 2104.10991), 3b's cached stage-1 labels reused, new labels only for the recovered tables' cells. Commit on mat-read-3, not pushed.

**Result in one paragraph.** Records kept rise from 20.5 to 80 per read and coverage of the numbers a stage-1 majority labels data or both rises from 2.7% to 6.8%, but most of that gain comes from the recovered tables (new candidates), not from changes 2-4. On the candidates both arms have, coverage is 3.7% to 5.3%. Wrong units fall (checked-wrong records written: 59 and 20 in 3b, 0 and 2 in 3c) and the judge's 'different' rate falls from 52.6% to 2.4%, but 3c checks only 17% of its records for unit at all (the rest have no unit written in the text I can find), and a new stage-6 unit check throws away 184 records (136 from recovered tables) because the unit is not written in the table text. Stage 4-5 losses did not fall: word-not-definable is 371 against 225 and failed check 262 against 72, both on a larger item set (1,562 items against 1,110). The second definition pass defined all 181 concepts but rescued only 18 of 367 items; the judge retry rescued 1 of 63. Choice agreement rose, 0.11 to 0.16, on a very small base. So the prediction holds for wrong records and choice agreement, and not for stage 4-5 losses.

### Table: 3b Haiku and 3c on the same 5 papers (means of r1 and r2 unless stated)

| Measure | 3b Haiku | 3c |
|---|---|---|
| Papers done (r1/r2) | 5/5 | 5/5 |
| Candidates (numbers) labelled data or both by the stage-1 majority, mean of r1 r2 | 295 (1276) | 708 (1354) |
| Ledger items | 1110 | 1562 |
| Records (kept after stage 6) | 20.5 | 80.0 |
| Records written (before stage 6) | 86.5 | 187.5 |
| Claim proveds | 6.0 | 1.0 |
| Claim disproveds | 1.0 | 0.0 |
| Claim opens | 1.0 | 0.5 |
| Reason: duplicate of item | 2.0 | 3.0 |
| Reason: failed check | 72.5 | 262.5 |
| Reason: figure only | 1.5 | 1.5 |
| Reason: no compile after 3 rounds | 36.5 | 81.0 |
| Reason: no majority | 15.0 | 15.0 |
| Reason: no value stated | 49.0 | 39.0 |
| Reason: out of scope | 680.0 | 707.0 |
| Reason: word not definable | 225.5 | 371.0 |
| Items with no status | 0.0 | 0.0 |
| Coverage per number (denominator: numbers a stage-1 majority labels data or both, each arm's own candidates), record or decided claim | 2.7%  (34 of 1276) | 6.8%  (92 of 1354) |
| Coverage per number by a record | 2.3% | 6.8% |
| Same, on the candidates both arms have (3b's set; recovered tables left out) | 3.7%  (34 of 938) | 5.3%  (50 of 938) |
| Choice agreement r1 vs r2 (Jaccard over candidate ids used) | 0.11 (union 45) | 0.16 (union 139) |
| Translation agreement on candidates both runs used | 0.25 (of 4) | 1.00 (of 22) |
| Judge 'different' rate (records written) | 91/173 = 52.6% | 9/375 = 2.4% |
| $ (imputed) of the reads only, both runs | 1.87 | 5.18 |


3b Haiku's records written are 86.5 of which 20.5 were kept; 3c's are 187.5 of which 80 were kept. 'Kept' is a record after stage 6. The 3b column is scored on 3b's own candidates (the recovered tables are new in 3c; their sentence units are gone), so the two denominators differ; the line 'on the candidates both arms have' removes that.

### Ledger loss per stage (mean of r1 and r2)

| Stage | 3b Haiku | 3c |
|---|---|---|
| kept (record or decided claim) | 28.5 | 81.5 |
| lost at 1 labels | 670.5 | 708.5 |
| lost at 2 words | 0.0 | 0.0 |
| lost at 4 records | 229.5 | 534.5 |
| lost at 5 claims | 121.0 | 138.0 |
| lost at 6 checks | 61.0 | 99.0 |


| Stage 4-5 reason (mean of r1 r2) | 3b Haiku | 3c |
|---|---|---|
| word not definable | 225.5 | 371.0 |
| failed check | 72.5 | 262.5 |
| no compile after 3 rounds | 36.5 | 81.0 |
| no value stated | 49.0 | 39.0 |
| duplicate of item | 2.0 | 3.0 |


Both ledgers close (every item has one status). The increase at stage 4 is partly the extra items: 3c has 452 more items than 3b, 371 of them from recovered tables in 2012.09314 (in 3c 116 of the 184 unit-flagged records come from that one paper's tables).

### Items rescued by each change (r1 and r2 added together; counted separately)

| Item count (r1 + r2 together) | Items |
|---|---|
| change 1 recovered table: kept items from new candidates | 83 |
| change 2 new unit word: kept records using one | 115 |
| change 2 new unit word: kept, and lost in 3b | 31 |
| change 3 pass-2 word: ended kept | 18 |
| change 3 pass-2 word: items sent back to stages 4-5 | 367 |
| change 3 pass-2 word: kept, and lost in 3b | 12 |
| change 4 judge retry: ended kept | 1 |
| change 4 judge retry: items retried | 63 |
| change 4 judge retry: kept with the judge no longer 'different' | 1 |
| other: kept in 3c, lost in 3b, no change above applied | 15 |
| kept in 3b, not a record in 3c | 20 |
| record in both | 21 |


How the counts are made. Change 3: items whose missing words were defined in pass 2 and sent back to stages 4-5 (367); 27 then wrote a record, 18 survived stage 6 as records, 290 are 'word not definable' again, 29 failed check. Change 4: 63 records judged 'different' went back to stage 4 with the judge's reason; 40 wrote a record again, 1 ended as a kept record, 42 ended 'failed check' and 20 'word not definable'. Change 2: kept records that use one of the 26 unit words (22 saved, 4 new) and are not in the lists above; 'lost in 3b' means the same item id was not a record in 3b. Change 1: kept items from the recovered tables' new candidates (83). 'Other' = kept in 3c, lost in 3b, none of the above applied (15). In the other direction, 20 items were records in 3b and are not in 3c, 21 are records in both. Unit rescues are counted by use, not caused: an item can use a new unit word and also have been rescued by luck of a different read.

Two of these differ from what the brief predicted. (a) Pass 2 does not work as hoped: 181 concepts were defined and compiled (all 181 ok, 37 repairs), yet 290 of the 367 items are again 'word not definable'. I did not look at what the second report says is missing; I suspect the items need several words and one more is missing each time, or the new word's slot does not fit. (b) The retry mostly produced 'failed check': the new record failed the stage-6 unit check or the judge again.

### Unit errors before and after

| Records | 3b Haiku r1 | 3b Haiku r2 | 3c r1 | 3c r2 |
|---|---|---|---|---|
| Written: checked wrong | 59 | 20 | 0 | 2 |
| Written: checked ok | 10 | 10 | 17 | 38 |
| Written: unchecked | 17 | 57 | 156 | 162 |
| Kept after stage 6: wrong | 0 | 6 | 0 | 2 |
| Kept after stage 6: ok | 9 | 8 | 17 | 36 |
| Kept after stage 6: unchecked | 14 | 21 | 80 | 47 |


'Checked wrong' = the record's physical value (digits times the unit word) differs from the number as written times the unit the text writes next to it (or in the table header or caption), by pint, to 1e-4. 'Unchecked' = I find no unit in the text, or pint cannot parse it. **3c leaves 156 and 162 of its records unchecked (about 85%), 3b 17 and 57**, so the fall from 59 and 20 to 0 and 2 is real for the checked records only. I fixed two faults of the check after the first run and re-scored both columns with the same code: a unit read as the first word only (`eV` for `eV/Å²`) and per-atom units given a mole dimension. The hand-check of 10 of the 65 flags in 3b found 7 real errors and 3 false alarms of the check (Pt read as a unit, and 300 K read for 3 W/m·K); the first of these was fixed, the second is not. The 2 kept-wrong records left in 3c are eV/atom values of 2012.09314 (S155.1) that I did not look at.

Rule on dimensionless factor-1 words (your item 2): applied per item. 22 items were rejected at unit choice because their source span writes a unit; the stage-6 version of the rule never fired (0), since stage 4 does not choose a dimensionless word for an item whose unit was rejected. The concept `Dimensionless` is kept (651 of its sites in the first attempt had no unit).

### The stage-6 unit check, a loss of 3c's own making

193 records written were not kept: 184 were flagged only by the new unit check (written unit not found in the item's span or its table header and caption) and 9 only by the judge; none by digits. By word: eV/atom 86, a pure number 46, eV 45, m_0 7. 136 of the 184 come from recovered tables, whose captions or header rows the recovery does not give to the check (`noheader` tables), and 48 from old items. I read 8 of them: all 8 had the right unit, written elsewhere in the paper (Table 4 of 2012.09314 has no unit in its text). So most of this loss is a false alarm of the check, not a unit error. This is the main reason 'failed check' rose from 72.5 to 262.5.

### Cost

Imputed. The rerun: reads (stages 1-2 of the new cells, unit choice, stages 4-6, retry) $5.18; definition passes (4 new unit words, grouping, 181 concepts) $4.55; plus the one-paper smoke test $1.44: **$11.17 of the $12 ceiling**. The projection before pass 2 said $3.62 for 181 concepts at $0.02 each and $8.75 in total; the pass cost $4.55 including grouping and the units, and the reads cost more than the $1.6 reserve. The stopped first attempt (the $6 ceiling) cost $6.17 more (spend.json), so the whole of 3c is **$17.34**. 3b Haiku's reads of these 5 papers cost $1.87 (not counting the shared layer). The session's own token use is not visible to the session.

Pass 2 was checkpointed per concept (pass2_state.json: 181 of 181 saved) and projected before any definition call, as asked.

### What changed 1 and 2 did (parts carried from the first report)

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


### Design questions for Thoma
1. **Should the stage-6 unit check flag a unit that the item's text does not write?** It produced 184 of the 193 losses, nearly all false alarms. Options: flag only when the span writes a different unit (a mismatch), and let 'not written' pass with a note; or give recovered tables their captions. I would take the first.
2. **Why do 290 of 367 pass-2 items stay 'word not definable'?** I did not read the second reports. A look at 20 of them before another round would show whether pass 2 needs a different design (all words of an item defined together, or the missing-word question put with the compiled definitions in view).
3. **The judge retry rescued 1 of 63.** The reason the judge gives is mostly about a wrong unit or slot; stage 4 does not fix it. Drop it, or retry only where the reason names a field.
4. **Unit coverage of the check:** 85% of 3c records cannot be checked. A check against the table header needs the header words the parser keeps; a recovered table without a header cannot be checked. Do you want the unit check done by the Sonnet judge for those?
5. **Counting.** Coverage is 6.8% with the brief's denominator (1,354 numbers), against 2.7% in 3b; on the same candidates 5.3% against 3.7%. Both are small. The main limit is still the 'word not definable' loss of 371 items per read.
