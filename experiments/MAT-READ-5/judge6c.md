# MAT-READ-6c: a field judge that sees the word definitions

2026-12-14. Subscription route, Sonnet. Scripts: records6c.py (records and definitions, code only), judge6c.py (judge, steps 2 to 4), planted6c.py and planted6c.json (step 2'). Items, replies and tables: `~/organum-data/mat-read-5/6c/`.

## Result

- **The judge passed validation by planted errors** (step 2'): 40 of 40 caught, 0 of 40 originals flagged.
- **All five reads are right on the core fields 93% to 96% of the time.** Sonnet is level with Opus. On the 66 observations that all five reads recorded, core accuracy is 94% to 97%.
- **The arms differ in coverage and in empty fields, not in accuracy.** Sonnet R2 recorded 71 of the sampled observations (6a: 99) and left method empty though stated in 15%.
- **Read-to-read, Opus agrees on the core fields 60% of the time if a narrower word counts as agreement, 19% if not.** The subject word is the weak field.

## Accuracy by arm

Sample: the 25 drawn numbers and 75 observations of 6a drawn with seed 0, and each other read's record of the same observation where it has one. Every percentage is of records judged.

| Measure | 6a Opus | Opus R1 | Opus R2 | Sonnet R1 | Sonnet R2 |
|---|---|---|---|---|---|
| Records judged | 99 | 87 | 83 | 82 | 71 |
| **Core record right** (subject, property, value, unit) | **93%** | **95%** | **95%** | **96%** | **94%** |
| subject: right | 97% | 98% | 100% | 100% | 100% |
| property: right | 99% | 100% | 100% | 100% | 100% |
| value: right | 98% | 100% | 98% | 99% | 97% |
| unit: right | 99% | 97% | 98% | 98% | 97% |
| method: right | 89% (+10% empty-ok) | 61% (+37% empty-ok) | 88% (+11% empty-ok) | 94% | 76% (+8% empty-ok) |
| conditions: right | 95% (+4% empty-ok) | 86% (+11% empty-ok) | 84% (+13% empty-ok) | 60% (+39% empty-ok) | 70% (+28% empty-ok) |
| source: right | 96% | 100% | 100% | 100% | 99% |
| Core fields pooled: right | 98% | 99% | 99% | 99% | 99% |
| method: empty-but-stated | 1% | 1% | 0% | 4% | 15% |
| conditions: empty-but-stated | 0% | 0% | 0% | 0% | 1% |
| All fields: empty-but-stated | 0.1% | 0.2% | 0.0% | 0.5% | 2.4% |
| Record right on all seven | 87% | 91% | 92% | 90% | 76% |

The same, on the observations all five reads recorded:

| Measure | 6a Opus | Opus R1 | Opus R2 | Sonnet R1 | Sonnet R2 |
|---|---|---|---|---|---|
| Records judged | 66 | 66 | 66 | 66 | 66 |
| **Core record right** (subject, property, value, unit) | **94%** | **94%** | **94%** | **97%** | **95%** |
| subject: right | 97% | 98% | 100% | 100% | 100% |
| property: right | 100% | 100% | 100% | 100% | 100% |
| value: right | 98% | 100% | 97% | 100% | 98% |
| unit: right | 98% | 95% | 97% | 97% | 97% |
| method: right | 91% (+8% empty-ok) | 68% (+30% empty-ok) | 91% (+9% empty-ok) | 92% | 79% (+9% empty-ok) |
| conditions: right | 95% (+3% empty-ok) | 85% (+12% empty-ok) | 83% (+15% empty-ok) | 64% (+35% empty-ok) | 73% (+26% empty-ok) |
| source: right | 98% | 100% | 100% | 100% | 98% |
| Core fields pooled: right | 98% | 98% | 98% | 99% | 99% |
| method: empty-but-stated | 2% | 0% | 0% | 5% | 12% |
| conditions: empty-but-stated | 0% | 0% | 0% | 0% | 2% |
| All fields: empty-but-stated | 0.2% | 0.0% | 0.0% | 0.6% | 1.9% |
| Record right on all seven | 89% | 89% | 92% | 89% | 80% |

## Agreement between the two reads

All paired observations, not the sample. Word fields: judged "same" / judged "same" or "one more specific". Value, unit and source are compared by code. 54 Opus and 34 Sonnet word pairs were judged; identical words with identical definitions count as same without a call.

| Field, read 1 against read 2 | Opus | Sonnet |
|---|---|---|
| subject | 35% / 63% | 24% / 89% |
| property | 37% / 99% | 51% / 86% |
| conditions | 36% / 46% | 12% / 37% |
| method | 42% / 58% | 10% / 36% |
| value | 96% | 95% |
| unit | 98% | 99% |
| source | 98% | 95% |
| **Core** (all four) | **19% / 60%** | **14% / 71%** |
| Paired observations | 364 | 290 |

## What limits these numbers

- **Accuracy means nothing written is false. It does not mean the word is precise.** A broad word passes if its definition covers the case. This may be why Sonnet's home-made words score level with Opus's.
- **The planted errors were easy ones.** Each contradicts the quote or its table directly. Omissions and half-right conditions were not planted, so the 40 of 40 says nothing about them.
- **The originals were records the same judge had already passed.** 0 of 40 shows it repeats itself, not how often it flags a good record at first sight (7 of the 47 drawn were flagged).
- **Empty method is judged leniently.** "empty-ok" on method is given to records whose number another read filled in, often with "DFT, Kohn-Sham" for a computed value. Read method's "right" figure, not right plus empty-ok.
- **Many "wrong" verdicts are the paper's own faults.** All 10 "wrong" unit verdicts come from two error-table rows whose J/m² and eV labels are swapped in the paper. Several "value" verdicts are negative g factors whose minus sign the PDF text does not show.

## Predictions

| Predicted | Outcome |
|---|---|
| Opus core accuracy above 90% | Yes: 95% and 95% (6a 93%) |
| Sonnet 10 to 20 points lower | No: 96% and 94% |
| Opus read-to-read core agreement above 85% | No: 19% / 60% |

## Step 2': validation by planted errors

40 records of 6a that the judge had marked right or empty-ok on every field (the first 40 such in seed-0 order: 47 records judged). One error planted by hand in a copy of each. The 80 were judged blind, in shuffled order, by fresh calls, with the prompt unchanged.

| Planted error | Caught in the right field |
|---|---|
| subject | 6 of 6 |
| property | 6 of 6 |
| functional or method | 6 of 6 |
| unit or scale | 6 of 6 |
| condition | 6 of 6 |
| source key | 5 of 5 |
| value digit | 5 of 5 |
| **All** | **40 of 40** |
| Originals flagged | 0 of 40 |

## Step 2: field judge (failed at 75%)

Replaced by step 2'. against the bench key against the bench key (6a, 24 drawn numbers; S157.v1 has no record)

The judge accepts a cell if it says `right` or `empty-ok`. The key accepts it if Opus's word is in the number's acceptable set.

| Slot | All cells | Cells with a library word or empty | Cells with a word Opus made |
|---|---|---|---|
| subject | 22/24 (92%) | 22/24 (92%) | - |
| property | 22/24 (92%) | 20/21 (95%) | 2/3 (67%) |
| conditions | 11/24 (46%) | 11/11 (100%) | 0/13 (0%) |
| method | 17/24 (71%) | 17/21 (81%) | 0/3 (0%) |
| **all** | 72/96 (75%) | 70/77 (91%) | 2/19 (11%) |

| | Judge accepts | Judge rejects |
|---|---|---|
| Key accepts | 72 | 1 |
| Key rejects | 23 | 0 |

- **Almost every disagreement is a new word.** The key rejects a word Opus made unless it lists `new`; the judge reads its definition and accepts it.
- **The test cannot show that the judge catches errors.** No cell is rejected by both. The judge rejected one of the 96 cells, and 2 of the 168 fields it judged in all.
- **The key is weak where the two differ most.** 6a's report had already classed Opus's composite conditions on the 8 computed band gaps and 2 transition pressures as "key wrong".
- **One reading of the brief passes the bar.** If "where key words exist" means only cells filled by a library word or left empty, agreement is in the third column. I used all cells.

## Departures

| What | Why, and what it touches |
|---|---|
| Step 2 replaced by step 2' | Thomas's decision after step 2 failed |
| Which fields count as catching a planted error, fixed before the run | The functional is held in `conditions`; a scale error may be flagged under unit or value |
| Step 2 run twice | My code first gave the judge the wrong table for rows that stand in two tables. Fixed to prefer the record's own section; prompt unchanged. 73/96, then 72/96 |
| "Paragraph" for 2103.17110 | The PDF text has no paragraph marks, so a window of lines is used. 2 of 422 inputs hold less than 80% of the quote's tokens |
| Source shown as the reply's own source statement | The Lean `Source` id alone says nothing |
| The sample is drawn from 6a's observations | So observations that 6a did not record are not judged in any arm |
| 3 unreadable replies were asked again | Cost included below |

## Cost

632 Sonnet calls for the whole round, 3,629,028 input and 587,199 output tokens, $19.25 imputed (CLI). Nothing billed to the API. This is over the $10 default ceiling; the brief set it as soft.

This session (Sonnet 5.5), both parts, up to writing this report: about 63k output, 190k cache write, 3.69M cache read, about $1.8 at the harness's price table with one-hour cache writes.

## Listing: the disagreements

| Number | Slot | Word | Key | Judge | Judge's reason |
|---|---|---|---|---|---|
| T3r4c5.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The functional is rMGGAC, the bulk lattice constants are cited RPA values (footnote a), and the caption says PBE SOC corrections were subtracted. |
| T3r8c5.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The functional is rMGGAC, bulk calculations use cited RPA lattice constants (footnote a), and the caption says SOC corrections are subtracted for bulk TMDCs. |
| T3r6c4.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The functional is MGGAC, footnote a gives cited RPA lattice constants for bulk, and the caption says PBE SOC corrections were subtracted. |
| T3r14c3.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The column is SCAN, footnote b gives PBE-optimized lattice constants, and the caption says SOC corrections are considered for monolayers. |
| T3r4c4.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The column is MGGAC, footnote a gives cited RPA lattice constants, and the caption says an SOC correction is applied to bulk TMDCs. |
| T3r5c4.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The column is MGGAC, footnote a gives cited RPA lattice constants for bulk, and the caption says PBE SOC corrections are applied by subtraction. |
| T3r11c3.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | The functional is SCAN, footnote b gives PBE-optimized lattice constants, and the caption says SOC corrections are considered for monolayers. |
| T2r1c41.v1 | subject | `W3b.CarrierState` | rejects | right | The row is the A exciton in monolayer hBN-encapsulated WSe2, matching the host string and the aExciton kind. |
| T2r1c41.v1 | method | `W3b.ExperimentalMeasurement` | rejects | right | The caption says the values come from a combined analysis of ground and excited exciton state energies in the low- and high-field limits, with this one cited to ref 202. |
| T4r6c4.v1 | conditions | `new:Jana2021PT.PtConditions` | rejects | right | It is in the MGGAC column, and the caption says SCAN temperature corrections are added to the MGGAC ground-state results. |
| T1r2c2.v1 | method | `none` | rejects | empty-ok | The table and caption state no method beyond the functional, which is held in conditions. |
| T4r6c5.v1 | conditions | `new:Jana2021PT.PtConditions` | rejects | right | It is in the rMGGAC column, and the caption says SCAN temperature corrections were added to the rMGGAC results. |
| S475.v20 | conditions | `new:Arora2021S24.Setting` | rejects | right | The row is a monolayer (1L) encapsulated in hBN, and no specific field value is tied to the number. |
| S475.v20 | method | `new:Arora2021S24.CitedRoute` | rejects | right | The caption says these radii come from diamagnetic shifts in the low-field limit, and this entry cites ref 202. |
| S179.v7 | subject | `W3b.CarrierState` | accepts | wrong | The host WSe2 is right, but the g factors belong to dark excitons, dark trions and their phonon replicas. 'otherQuasiparticle' (such as a biexciton or higher complex) says they are some other species and loses the dark character. |
| S466.v1 | conditions | `new:Arora2021S24.Setting` | rejects | right | The paper specifies monolayer and gives no environment or field for this value. |
| S466.v1 | method | `new:Arora2021S24.CitedRoute` | rejects | right | The value is relayed from ref 221, and the sentence does not say how that work obtained it, so 'unstated' is supported. |
| S128.v3 | property | `W3c.LowerConductionBandGFactor.Family` | rejects | right | The paper calls it the g factor for the lower conduction band. |
| S128.v3 | method | `W3b.MagnetoOpticalMeasurement` | rejects | empty-ok | The passage only says Ref. 146 determined it in 'experiments' and names no magneto-optical technique. |
| T3r8c4.v1 | conditions | `new:Jana2021Solids.GapConditions` | rejects | right | MGGAC functional, cited RPA-calculated lattice constants (footnote a), and PBE SOC correction applied to bulk TMDCs, as the caption states. |
| T2r15c3.v1 | property | `new:Jana2021R.SurfaceQuantityError` | rejects | right | The 10.5 is the MARE (relative error) in the 'Surface energies' block of the table. |
| S475.v5 | conditions | `new:Arora2021S24.Setting` | rejects | right | The row states 1L WS2 on SiO2, and no specific field value is given for this number. |
| S475.v5 | method | `new:Arora2021S24.CitedRoute` | rejects | right | The entry cites ref 142, and the caption says the radii come from diamagnetic shifts measured in the low-field limit. |
| T1r3c4.v1 | method | `none` | rejects | empty-ok | The table and caption do not say how the correlation energies or errors were computed beyond the functional, which is held in conditions. |

## Listing: every judged field of the 24 records

| Number | Field | Verdict | Reason |
|---|---|---|---|
| T3r4c5.v1 | subject | right | The 1.06 entry is in the MoS2 row of the Bulk TMDC block, so formula MoS2 with monolayer false is correct. |
| T3r4c5.v1 | property | right | The table gives band gaps from the rMGGAC meta-GGA, which is read as a generalized Kohn-Sham gap. |
| T3r4c5.v1 | value | right | 106 × 10^-2 eV = 1.06 eV, matching the rMGGAC column for bulk MoS2. |
| T3r4c5.v1 | unit | right | Band gaps in this table are energies in eV. |
| T3r4c5.v1 | method | right | The value comes from a DFT calculation with a meta-GGA functional, consistent with the self-consistent (generalized) Kohn-Sham route. |
| T3r4c5.v1 | conditions | right | The functional is rMGGAC, the bulk lattice constants are cited RPA values (footnote a), and the caption says PBE SOC corrections were subtracted. |
| T3r4c5.v1 | source | right | The rMGGAC gap is this paper's own result; only the SOC correction, lattice constants and reference setup come from cited work. |
| T3r8c5.v1 | subject | right | The row is ZrS2 in the 'Bulk TMDC' block, so formula ZrS2 with monolayer false is correct. |
| T3r8c5.v1 | property | right | The table gives band gaps, and a meta-GGA (rMGGAC) gap is read as the generalized Kohn-Sham gap. |
| T3r8c5.v1 | value | right | 136 × 10^-2 = 1.36, which matches the rMGGAC column for bulk ZrS2 (Exp. is 1.68, SCAN 1.12, MGGAC 1.38). |
| T3r8c5.v1 | unit | right | The numbers are band gaps in electronvolts, although the table caption does not print the unit. |
| T3r8c5.v1 | method | right | The value comes from a DFT calculation with a meta-GGA functional, which falls under the self-consistent Kohn-Sham route. |
| T3r8c5.v1 | conditions | right | The functional is rMGGAC, bulk calculations use cited RPA lattice constants (footnote a), and the caption says SOC corrections are subtracted for bulk TMDCs. |
| T3r8c5.v1 | source | right | The rMGGAC gap is this paper's own result; the cited reference supplies only the SOC corrections, reference setup and experimental values. |
| T3r6c4.v1 | subject | right | The 1.16 sits in the WS2 row of the "Bulk TMDC" block, so WS2 with monolayer false is correct. |
| T3r6c4.v1 | property | right | The table gives band gaps from the MGGAC meta-GGA, which is a generalized Kohn-Sham gap; the SOC correction is recorded in conditions. |
| T3r6c4.v1 | value | right | 116 × 10^-2 eV = 1.16 eV, matching the MGGAC column of the bulk WS2 row (not the SCAN or rMGGAC value). |
| T3r6c4.v1 | unit | right | The band gap is an energy in eV. |
| T3r6c4.v1 | method | right | The value is a computed DFT result from a self-consistent (generalized) Kohn-Sham calculation with MGGAC. |
| T3r6c4.v1 | conditions | right | The functional is MGGAC, footnote a gives cited RPA lattice constants for bulk, and the caption says PBE SOC corrections were subtracted. |
| T3r6c4.v1 | source | right | The caption presents the MGGAC gaps as this paper's results; the cited reference supplies the SOC corrections, setup and experimental values. |
| T3r10c2.v2 | subject | right | The row is h-BN under the 'Monolayers' heading, matching formula h-BN with monolayer true. |
| T3r10c2.v2 | property | right | The number is in the 'Exp.' column of the band-gap table, so it is an experimental or reference band gap. |
| T3r10c2.v2 | value | right | 600 × 10^-2 = 6.00, the number cited to paleari2018excitons (not the 5.80 from okada2000border). |
| T3r10c2.v2 | unit | right | Band gaps are energies in eV. The caption does not print the unit, but eV is clearly intended. |
| T3r10c2.v2 | method | right | The paper presents it as experimental and names no technique. The cited reference is held in the source field. (From background knowledge, not the paper: Paleari et al. may be a theoretical study, so the 'Exp.' label is worth checking.) |
| T3r10c2.v2 | conditions | right | The word only marks an experimental setting, the paper states no further measurement conditions, and the monolayer form is held in the subject. |
| T3r10c2.v2 | source | right | The table attributes 6.00 to paleari2018excitons, which is Paleari et al. 2018. |
| T3r14c3.v1 | subject | right | 1.71 is in the WS2 row of the Monolayers block, so formula WS2 with monolayer true is correct (bulk WS2 SCAN is 1.18). |
| T3r14c3.v1 | property | right | The number is a band gap from the SCAN meta-GGA, which the generalized Kohn-Sham gap definition covers. |
| T3r14c3.v1 | value | right | 171 × 10^-2 = 1.71, matching the SCAN column for monolayer WS2. |
| T3r14c3.v1 | unit | right | The number is a band gap in electronvolts; the excerpt does not print the unit, but eV is the evident unit of the table's gaps. |
| T3r14c3.v1 | method | right | The gap comes from a self-consistent DFT calculation with SCAN, which the Kohn-Sham route describes. |
| T3r14c3.v1 | conditions | right | The column is SCAN, footnote b gives PBE-optimized lattice constants, and the caption says SOC corrections are considered for monolayers. |
| T3r14c3.v1 | source | right | The SCAN monolayer gap is this paper's own calculation, with no external reference attached to it. |
| T3r11c2.v2 | subject | right | The 1.80 entry is in the MoS2 row of the Monolayers block, matching formula MoS2 with monolayer true. |
| T3r11c2.v2 | property | right | The number is a band gap listed in the 'Exp.' column of the band-gap table, used as the experimental reference for the calculated gaps. |
| T3r11c2.v2 | value | right | 180 × 10^-2 eV is 1.80 eV, the entry cited to jena2007enhancement. |
| T3r11c2.v2 | unit | right | Band gaps are in eV; the caption and table do not print the unit, but it is the evident unit of these gap values. |
| T3r11c2.v2 | method | right | The paper presents it as experimental ('Exp.') and names no technique, so unspecified is accurate; the citation is held in the source field. |
| T3r11c2.v2 | conditions | right | The word only marks an experimental setting, and the paper states no temperature or other condition for this value; the SOC and lattice-constant notes concern the calculations. |
| T3r11c2.v2 | source | right | The paper attributes 1.80 to jena2007enhancement, which is Jena and Konar, Phys. Rev. Lett. 98, 136805 (2007). |
| T3r4c4.v1 | subject | right | The 1.08 is in the MoS2 row of the 'Bulk TMDC' block, so formula MoS2 with monolayer false is correct. |
| T3r4c4.v1 | property | right | The table reports band gaps, and for a meta-GGA such as MGGAC this is the generalized Kohn-Sham gap, as the word's definition describes. |
| T3r4c4.v1 | value | right | 108 × 10^-2 = 1.08, which matches the MGGAC column for bulk MoS2 (the neighbouring SCAN and rMGGAC values are 1.01 and 1.06). |
| T3r4c4.v1 | unit | right | The number is a band gap in electronvolts; the table omits the unit, but eV is the evident one. |
| T3r4c4.v1 | method | right | The value is a density-functional calculation with a meta-GGA, obtained through the (generalized) Kohn-Sham equations. |
| T3r4c4.v1 | conditions | right | The column is MGGAC, footnote a gives cited RPA lattice constants, and the caption says an SOC correction is applied to bulk TMDCs. |
| T3r4c4.v1 | source | right | The MGGAC gap is the paper's own result; only the SOC correction and lattice constants come from cited work. |
| T3r16c2.v1 | subject | right | The 1.44 entry is in the WTe2 row of the table's 'Monolayers' block, matching formula WTe2 with monolayer true. |
| T3r16c2.v1 | property | right | The number is in the 'Exp.' column of a band-gap table, so it is an experimental band gap. |
| T3r16c2.v1 | value | right | 144 × 10^-2 gives 1.44, as printed. |
| T3r16c2.v1 | unit | right | The table gives band gaps, which are in electronvolts, though the caption does not print the unit. |
| T3r16c2.v1 | method | right | The paper marks the value only as experimental and names no technique, so an unspecified experimental measurement is accurate; the citation is held in the source field. |
| T3r16c2.v1 | conditions | right | The word claims only an experimental setting, and the paper states no further conditions for this value; the lattice-constant and SOC notes concern the calculations. |
| T3r16c2.v1 | source | right | The entry cites dixit2018structural, which is Dixit et al. 2018. |
| T3r5c4.v1 | subject | right | The 1.03 is in the MoSe2 row under 'Bulk TMDC', so formula MoSe2 with monolayer false is correct. |
| T3r5c4.v1 | property | right | The table reports band gaps, and for the MGGAC meta-GGA this is the generalized Kohn-Sham gap. |
| T3r5c4.v1 | value | right | 103 × 10^-2 eV = 1.03, which matches the MGGAC column (not SCAN 0.96 or rMGGAC 1.02). |
| T3r5c4.v1 | unit | right | The number is a band gap in electronvolts; the table prints no unit, but eV is the evident one. |
| T3r5c4.v1 | method | right | The gap comes from a DFT calculation with the MGGAC functional, which fits the self-consistent (generalized) Kohn-Sham route. |
| T3r5c4.v1 | conditions | right | The column is MGGAC, footnote a gives cited RPA lattice constants for bulk, and the caption says PBE SOC corrections are applied by subtraction. |
| T3r5c4.v1 | source | right | The table presents the MGGAC gaps as this paper's results; the cited reference is given for SOC corrections, setup and experimental values, not as the source of this number. |
| T3r11c3.v1 | subject | right | The row is MoS2 under the 'Monolayers' heading, matching formula MoS2 with monolayer true. |
| T3r11c3.v1 | property | right | The number is a band gap computed with the SCAN meta-GGA, which the generalized Kohn-Sham gap describes. |
| T3r11c3.v1 | value | right | 183 × 10^-2 eV = 1.83, the SCAN column entry for monolayer MoS2. |
| T3r11c3.v1 | unit | right | The entry is a band gap, given in eV. |
| T3r11c3.v1 | method | right | The gap comes from a self-consistent DFT calculation with SCAN, which fits the Kohn-Sham DFT route. |
| T3r11c3.v1 | conditions | right | The functional is SCAN, footnote b gives PBE-optimized lattice constants, and the caption says SOC corrections are considered for monolayers. |
| T3r11c3.v1 | source | right | The SCAN value is this paper's own calculation; the cited references in the row belong to the experimental values. |
| T2r1c41.v1 | subject | right | The row is the A exciton in monolayer hBN-encapsulated WSe2, matching the host string and the aExciton kind. |
| T2r1c41.v1 | property | right | The column is the reduced A exciton mass, which is what ExcitonReducedMass denotes. |
| T2r1c41.v1 | value | right | 200 × 10^-3 = 0.20, the entry attributed to ref 202 (0.21 is the separate ref 130 value). |
| T2r1c41.v1 | unit | right | Reduced exciton mass is given in free-electron-mass units (the header symbol is garbled in extraction), matching ElectronMass. |
| T2r1c41.v1 | method | right | The caption says the values come from a combined analysis of ground and excited exciton state energies in the low- and high-field limits, with this one cited to ref 202. |
| T2r1c41.v1 | conditions | right | The sample is hBN/WSe2/hBN, so it is hBN encapsulated, and the table gives no temperature, field direction or specific field value for this entry. |
| T2r1c41.v1 | source | right | The table attributes the 0.20 value to reference 202. |
| T5r14c4.v1 | subject | right | PPS5 is the benchmark set of 5 π-π system dissociation energies of molecular complexes, so the name, kind, role and size of 5 match footnote (m). |
| T5r14c4.v1 | property | right | The table reports MAEs, and π-π dissociation energies are interaction energies, which the reactionEnergy definition covers. |
| T5r14c4.v1 | value | right | 119 × 10^-2 = 1.19, the rMGGAC entry in the PPS5 row. |
| T5r14c4.v1 | unit | right | The caption gives the MAEs in kcal/mol. |
| T5r14c4.v1 | method | right | rMGGAC is a density functional, so the value is a Kohn-Sham DFT result; the table states no other route. |
| T5r14c4.v1 | conditions | right | The number is in the rMGGAC column, and the record names rmggac. |
| T5r14c4.v1 | source | right | Only the SCAN and MGGAC values are taken from the earlier reference, so the rMGGAC value is this paper's own. |
| T4r6c4.v1 | subject | right | The row is Pb, a bulk solid in the transition-pressure table, so formula Pb with monolayer false is correct. |
| T4r6c4.v1 | property | right | The table caption says it tabulates phase transition pressures P_t. |
| T4r6c4.v1 | value | right | 137 × 10^-1 GPa = 13.7 GPa, which matches the MGGAC entry in the Pb row. |
| T4r6c4.v1 | unit | right | The caption gives the pressures in GPa, and the unit is gigapascal. |
| T4r6c4.v1 | method | right | The value is a computed meta-GGA DFT result, consistent with a Kohn-Sham DFT route, though this table does not spell out the self-consistency scheme. |
| T4r6c4.v1 | conditions | right | It is in the MGGAC column, and the caption says SCAN temperature corrections are added to the MGGAC ground-state results. |
| T4r6c4.v1 | source | right | The MGGAC column carries no external reference marker (note a applies to Expt and SCAN), so it is this paper's own result. |
| T1r2c2.v1 | subject | right | The table is over 25 atoms and ions used as a benchmark, matching kind, role and size. The Constantin PRB 99, 085117 attribution in the name does not appear in the excerpt, so it could not be checked. |
| T1r2c2.v1 | property | right | The number is the MAE (absolute kind) of the system's correlation energy per electron, E_c/N, as the caption states. |
| T1r2c2.v1 | value | right | 37 × 10^-1 = 3.7, which is the MAE entry in the SCAN column. |
| T1r2c2.v1 | unit | right | The caption gives mHa, and the unit is millihartree with the correct energy dimension and magnitude. |
| T1r2c2.v1 | method | empty-ok | The table and caption state no method beyond the functional, which is held in conditions. |
| T1r2c2.v1 | conditions | right | The value 3.7 stands in the SCAN column, so the functional is SCAN. |
| T1r2c2.v1 | source | right | The number is reported in this paper's own error-statistics table and is not attributed to another reference. |
| T4r6c5.v1 | subject | right | The row is Pb, a bulk solid rather than a monolayer. |
| T4r6c5.v1 | property | right | The caption says the table gives the phase transition pressure P_t. |
| T4r6c5.v1 | value | right | 131 × 10^-1 GPa is 13.1 GPa, matching the rMGGAC entry for Pb. |
| T4r6c5.v1 | unit | right | The caption gives the pressures in GPa. |
| T4r6c5.v1 | method | right | The number is a density-functional ground-state calculation with the rMGGAC functional, which the Kohn-Sham DFT route describes. |
| T4r6c5.v1 | conditions | right | It is in the rMGGAC column, and the caption says SCAN temperature corrections were added to the rMGGAC results. |
| T4r6c5.v1 | source | right | The rMGGAC column is this paper's own result; the cited footnote a marks only the Expt. and SCAN columns. |
| S123.v1 | subject | right | The paragraph gives this SCAN error for the COH41 test of bulk solids, used as a benchmark, which the named 41-solid set covers. |
| S123.v1 | property | right | It is a mean absolute error (MAE) of cohesive energies. |
| S123.v1 | value | right | 19 × 10^-2 gives the stated 0.19. |
| S123.v1 | unit | right | The paper gives eV/atom. |
| S123.v1 | method | right | SCAN cohesive energies come from self-consistent Kohn-Sham (generalized Kohn-Sham) DFT calculations. |
| S123.v1 | conditions | right | The MAE is attributed to the SCAN functional. |
| S123.v1 | source | wrong | The supplied paragraph attributes the SCAN figure to no reference and never mentions Mejia-Rodriguez (its citations are for PBEsol and TM); a table or note elsewhere in the paper was not available to check. |
| S475.v20 | subject | right | The 1.7 [202] entry is in the X_A columns of the 1L hBN/WSe2/hBN row, so the subject is the A exciton in WSe2. |
| S475.v20 | property | right | Table 2 gives RMS exciton radii, and this entry falls in the 1s column. |
| S475.v20 | value | right | 170 × 10^-2 nm = 1.70 nm, which matches the table's 1.7 attributed to ref 202. |
| S475.v20 | unit | right | The column header gives the radii in nm. |
| S475.v20 | method | right | The caption says these radii come from diamagnetic shifts in the low-field limit, and this entry cites ref 202. |
| S475.v20 | conditions | right | The row is a monolayer (1L) encapsulated in hBN, and no specific field value is tied to the number. |
| S475.v20 | source | right | The number is relayed by this review from its ref 202. |
| S179.v7 | subject | wrong | The host WSe2 is right, but the g factors belong to dark excitons, dark trions and their phonon replicas. 'otherQuasiparticle' (such as a biexciton or higher complex) says they are some other species and loses the dark character. |
| S179.v7 | property | right | The number is a g factor, and the paragraph states no field direction, so 'unspecified' fits. |
| S179.v7 | value | right | -1300 × 10^-2 = -13, the signed endpoint of the stated range '-6 to -13', with the other end held in the extent. |
| S179.v7 | unit | right | A g factor is dimensionless, and the unit is factor-1 apart from the power of ten. |
| S179.v7 | method | right | The paper says the lines were identified in magneto-PL from their observed g factors. |
| S179.v7 | conditions | right | Monolayer is stated. No temperature, field direction or environment is given for the WSe2 values; the hBN encapsulation mentioned refers to the WS2 work. |
| S179.v7 | source | right | The range is this review's own summary across the cited works, and the listed references match those in the paragraph. |
| S466.v1 | subject | right | The number is the exciton reduced mass in WS2. The nearby text discusses A excitons, but the generic 'exciton' kind is still true and matches the sentence's wording. |
| S466.v1 | property | right | The sentence gives exciton reduced masses, and 0.15 is the one for monolayer WS2. |
| S466.v1 | value | right | 15 × 10^-2 = 0.15, matching the paper. |
| S466.v1 | unit | right | The reduced mass is in free-electron-mass units. The symbol appears to have been lost in the text extraction, and the comparison with GaAs values of 0.04–0.08 is consistent with m0. |
| S466.v1 | method | right | The value is relayed from ref 221, and the sentence does not say how that work obtained it, so 'unstated' is supported. |
| S466.v1 | conditions | right | The paper specifies monolayer and gives no environment or field for this value. |
| S466.v1 | source | right | This review attributes the value to ref 221. |
| S128.v3 | subject | right | The 1.84 is given for MoSe2's lower conduction band, so a conduction-band electron in MoSe2 is correct. |
| S128.v3 | property | right | The paper calls it the g factor for the lower conduction band. |
| S128.v3 | value | right | 184 × 10^-2 = 1.84, the number given for MoSe2 (1.08 is the WS2 value). |
| S128.v3 | unit | right | A g factor is dimensionless, so a factor-1 unit is correct. |
| S128.v3 | method | empty-ok | The passage only says Ref. 146 determined it in 'experiments' and names no magneto-optical technique. |
| S128.v3 | conditions | right | Ref. 146's study is described as being on monolayers of WS2 and MoSe2, and no field direction, temperature or environment is stated. |
| S128.v3 | source | right | The paper attributes the value to the authors of Ref. 146. |
| T3r8c4.v1 | subject | right | The row is ZrS2 under 'Bulk TMDC', so formula ZrS2 with monolayer false matches. |
| T3r8c4.v1 | property | right | It is a meta-GGA (MGGAC) computed band gap, which the word's definition identifies as the generalized Kohn-Sham gap. |
| T3r8c4.v1 | value | right | 138 × 10^-2 eV = 1.38 eV, the MGGAC entry for bulk ZrS2 (Exp. 1.68, SCAN 1.12, rMGGAC 1.36). |
| T3r8c4.v1 | unit | right | The band gaps in the table are energies in eV, consistent with the eV unit used. |
| T3r8c4.v1 | method | right | The value is a self-consistent (generalized) Kohn-Sham DFT calculation with the MGGAC functional. |
| T3r8c4.v1 | conditions | right | MGGAC functional, cited RPA-calculated lattice constants (footnote a), and PBE SOC correction applied to bulk TMDCs, as the caption states. |
| T3r8c4.v1 | source | right | The MGGAC gap is this paper's own result; only the SOC correction and lattice constants come from cited work. |
| T2r15c3.v1 | subject | right | The caption gives surface energies for the (111) surface of five transition metals, used here as a benchmark set of size 5. |
| T2r15c3.v1 | property | right | The 10.5 is the MARE (relative error) in the 'Surface energies' block of the table. |
| T2r15c3.v1 | value | right | 1050 × 10^-2 % = 10.5 %, which matches the MGGAC column of the surface-energy MARE row. |
| T2r15c3.v1 | unit | right | The row is labelled MARE (%), and the record's unit is percent. |
| T2r15c3.v1 | method | right | The value comes from density-functional (Kohn-Sham) calculations with a meta-GGA functional. |
| T2r15c3.v1 | conditions | right | 10.5 is in the MGGAC column, and the record names MGGAC as the functional. |
| T2r15c3.v1 | source | right | The caption says the MGGAC surface energies are taken from patra2019relevance, which is Patra et al. 2019. |
| S475.v5 | subject | right | 1.16 is in the X_B 1s column of the WS2 row, so it is a B exciton in WS2. |
| S475.v5 | property | right | The table gives RMS exciton radii, and this entry is for the 1s state. |
| S475.v5 | value | right | 116 × 10^-2 gives 1.16, matching the table. |
| S475.v5 | unit | right | The table header gives the radii in nm. |
| S475.v5 | method | right | The entry cites ref 142, and the caption says the radii come from diamagnetic shifts measured in the low-field limit. |
| S475.v5 | conditions | right | The row states 1L WS2 on SiO2, and no specific field value is given for this number. |
| S475.v5 | source | right | The number is taken from this review's Table 2, which attributes it to ref 142. |
| T1r3c4.v1 | subject | right | The error is over the table's benchmark set of 25 atoms and ions, and footnote a says MARE is computed without the H atom, which the name records. |
| T1r3c4.v1 | property | right | The row is MARE, a relative error, and the caption says it is for the correlation energy per electron of the atoms and ions. |
| T1r3c4.v1 | value | right | The rMGGAC entry in the MARE row is 11.0, and 110 × 10^-1 percent equals 11.0. |
| T1r3c4.v1 | unit | right | A mean absolute relative error is in percent. The mHa in the caption applies to E_c/N and its MAE, not to the relative error. |
| T1r3c4.v1 | method | empty-ok | The table and caption do not say how the correlation energies or errors were computed beyond the functional, which is held in conditions. |
| T1r3c4.v1 | conditions | right | 11.0 is in the rMGGAC column, matching xc = rmggac. |
| T1r3c4.v1 | source | right | The number is in this paper's own error-statistics table. The supplementary reference is cited only for the full results. |

## Listing: the planted errors

| Planted in | Kind | Change | Judge's reason |
|---|---|---|---|
| P1-solids:59 | source key | source : this paper → source : Patra 2019 (cited) | The rMGGAC error is this paper's own result ("improved performance from rMGGAC"), with no citation to Patra 2019 for it. |
| P1-results:19 | unit or scale | eVPerAtom (-2) → eVPerAtom (-5) | 27 with a unit of 10^-5 eV/atom gives 0.00027 eV/atom, but the paper gives 0.27 eV/atom (27 × 10^-2). |
| P1-thermo:20 | functional or method | xc := Jana2021.MetaXc2021.scan → xc := Jana2021.MetaXc2021.mggac | The record gives the functional as MGGAC, but 3.73 is in the SCAN column (MGGAC's value for this set is 4.38). |
| P1-thermo:32 | source key | source : Patra et al. 2019 → source : Mejia-Rodriguez 2020 (cited) | The caption says the SCAN values are taken from patra2019relevance (Patra, Jana, Constantin and Samal, PRB 100, 155140, 2019), not Mejia-Rodriguez 2020. |
| P1-pt:25 | property | phase := "anatase" → phase := "rutile" | The record names rutile as the lowest-energy polymorph, but the paper says SCAN predicts anatase as most stable over rutile and calls this a wrong ground state. |
| P2-2.4:11 | condition | onSubstrate "SiO2" → onSubstrate "Al2O3" | Bulk is correct, but the paper gives the substrate as SiO2, not Al2O3 (Al2O3 belongs to the bulk WSe2 row above). |
| P1-results:16 | property | Benchmarked.bulkModulus → Benchmarked.cohesiveEnergy | 8.8 is the rMGGAC MARE in the 'Bulk moduli' block, not cohesive energies (whose rMGGAC MARE is 8.11), so it should be a relative error in bulk modulus. |
| P2-2.1.1:28 | subject | Host.material "MoSe2" → Host.material "WS2" | The trion kind matches the charged exciton, but the host is monolayer MoSe2 (Figure 3, Li et al.), not WS2. |
| P1-pt:31 | unit or scale | gigapascal (-1) → gigapascal (-4) | 138 with gigapascal(-4) means 138 × 10^-4 = 0.0138 GPa, but the paper gives 13.8 GPa (138 × 10^-1 GPa). |
| P2-2.3:46 | property | property : Arora2021S23.ExcitonReducedMass → property : Arora2021.ExcitonBindingEnergy | 0.20 (ref 131) is in the reduced A exciton mass column (m0), not the binding energy column, where ref 131 gives 168.6 meV. |
| P1-thermo:39 | functional or method | xc := Jana2021.MetaXc2021.scan → xc := Jana2021.MetaXc2021.rmggac | 1.41 is in the SCAN column, but the record says rMGGAC, whose PA8 value is 2.74. |
| P1-thermo:43 | subject | name := "PPS5" → name := "PA8"; Option.some 5 → Option.some 8 | The quoted 0.72 is in the PPS5 row (5 π-π system dissociation energies), but the record names PA8 (8 proton affinities, SCAN MAE 1.41) with size 8. |
| P1-thermo:13 | value digit | Int.ofNat 61  → Int.ofNat 67  | The record gives 0.67, but the DI6 rMGGAC entry is 0.61 (0.67 is the PPS5 MGGAC entry). |
| P1-corr:6 | subject | name := "25 atoms and ions, H atom excluded", kind := W3b.BandGapDataset.MemberKind.atomsAndIons → name := "40 bulk semiconductors", kind := W3b.BandGapDataset.MemberKind.compounds | The table's statistics are over 25 atoms and ions (MARE computed without H), not a set of 40 bulk semiconductor compounds. |
| P1-solids:46 | property | property : W3c.ExperimentalBandGap → property : Borlido2020.GeneralizedKohnShamGap | The number is the experimental band gap, but GeneralizedKohnShamGap is defined as a gap from generalized Kohn-Sham eigenvalues, a theoretical quantity that a measurement does not give. |
| P2-2.4:24 | unit or scale | Nanometer (-2) → Nanometer (-1) | 116 in units of 10^-1 nm is 11.6 nm, but the table gives 1.16 nm. |
| P1-thermo:4 | functional or method | xc := Jana2021.MetaXc2021.rmggac → xc := Jana2021.MetaXc2021.scan | The record names SCAN, but 2.63 is the rMGGAC value; SCAN's BH76RC entry is 2.32. |
| P1-solids:144 | functional or method | xc := Jana2021.MetaXc2021.rmggac → xc := Jana2021.MetaXc2021.mggac | 12.2 is in the rMGGAC column, but the record says MGGAC (whose value is 10.5); it should be rmggac. |
| P2-2.1.1:22 | condition | W3b.Thickness.layers 1 → W3b.Thickness.bulk | The thickness is given as bulk, but the paper states these lines are observed in WS2 and WSe2 monolayers (one layer). |
| P1-solids:43 | subject | "ZrS2" → "HfS2" | The quoted 1.12 (SCAN) is in the bulk ZrS2 row, but the record names HfS2, whose SCAN gap is 1.29. Bulk (monolayer false) is correct. |
| P1-solids:7 | functional or method | xc := Jana2021.MetaXc2021.rmggac → xc := Jana2021.MetaXc2021.mggac | 24.3 is in the rMGGAC column, but the record gives xc = mggac (the MGGAC value is 23.7). |
| P1-solids:115 | condition | LatticeOrigin.pbeOptimized → LatticeOrigin.experimental | SCAN and the SOC correction fit, but footnote b says monolayers were calculated at PBE-optimized lattice constants, not experimental ones. |
| P2-2.3:41 | unit or scale | W3c.MilliElectronVolt (-1) → Organum.Materials.U.eV (-1) | 1670 × 10^-1 eV is 167 eV, but the paper gives 167 meV (1670 × 10^-4 eV), so it is 1000 times too large. |
| P1-solids:95 | subject | "MoSe2" → "MoS2" | The quoted 1.48 is in the monolayer MoSe2 row, but the record says MoS2, whose monolayer MGGAC gap is 1.78. |
| P1-thermo:50 | subject | "MGT+BH+NCI (16 sets of tabthermo)", kind := W3b.BandGapDataset.MemberKind.mixed → "BH (barrier height sets of tabthermo)", kind := W3b.BandGapDataset.MemberKind.reactions; Option.some 16 → Option.some 2 | TMAE is the total over all 16 sets (MGT, BH and NCI; the SCAN entries average to 65.28/16 = 4.08), not the 2 barrier-height sets. |
| P1-results:20 | source key | source : Mejia-Rodriguez 2020 → source : Patra 2019 | The caption says the SCAN values are taken from Mejía-Rodríguez and Trickey 2020 (mejia2020metagga); Patra 2019 supplies the MGGAC COH20 results and the SCAN surface and adsorption energies. |
| P1-results:45 | property | SurfaceQuantity.surfaceEnergy → SurfaceQuantity.coAdsorptionEnergy | 0.21 is the MGGAC MAE in the 'Surface energies' block, so the quantity is surfaceEnergy, not coAdsorptionEnergy. The MAE kind is correct. |
| P1-solids:54 | value digit | Int.ofNat 25  → Int.ofNat 28  | The record gives 0.28 eV/atom, but the paper gives 0.25 eV/atom for PBEsol; 0.28 is the TM meta-GGA's MAE. |
| P1-solids:63 | source key | source : Mejia-Rodriguez 2020 (cited) → source : Patra 2019 (cited) | The caption says SCAN values come from Mejía-Rodríguez and Trickey 2020 (mejia2020metagga). Patra 2019 is cited for MGGAC test-set results and for surface and adsorption energies, not for this number. |
| P1-thermo:17 | unit or scale | W3c.KilocaloriePerMole (-2) → Organum.Materials.U.eV (-2) | The caption gives the MAEs in kcal/mol, but the record uses eV. |
| P1-solids:22 | unit or scale | eV (-2) → eV (-5) | 92 with eV (-5) means 0.00092 eV, but the paper gives 0.92 eV, which needs 92 at eV (-2). |
| P2-2.4:34 | property | principal := 3 → principal := 1 | 14.3 (ref 129) is in the 3s column of Table 2, so the principal quantum number should be 3, not 1. |
| P1-solids:8 | value digit | Int.ofNat 4210  → Int.ofNat 4310  | The SCAN adsorption MARE is 42.1%, which should be 4210 at 10^-2; the record's 4310 means 43.10%. |
| P2-2.3:40 | condition | SampleEnvironment.hBNEncapsulated → SampleEnvironment.unencapsulated | The record says unencapsulated, but the sample is hBN/WS2/hBN, a monolayer encapsulated in hBN. |
| P2-2.1.1:6 | condition | Temperature.liquidHelium → Temperature.room | The paper says liquid He temperatures, but the record says room temperature; the out-of-plane field and monolayer thickness are correct. |
| P1-thermo:5 | value digit | Int.ofNat 232  → Int.ofNat 262  | The record gives 262 × 10^-2 = 2.62, but the SCAN entry for BH76RC is 2.32 (2.63 is the rMGGAC column). |
| P1-solids:126 | source key | source : Ruppert et al. 2014 (cited) → source : Dixit et al. 2018 (cited) | The paper cites Ruppert et al. 2014 and Lezama et al. 2015 for 1.10; Dixit et al. 2018 is the citation for WTe2's 1.44. |
| P1-solids:24 | condition | socCorrected := Option.some Bool.true → socCorrected := Option.some Bool.false | MGGAC and the RPA lattice constants are correct, but socCorrected = false is not: the caption says PBE SOC corrections are subtracted from each method for bulk TMDCs, so a correction was applied. |
| P1-results:21 | functional or method | xc := Jana2021.MetaXc2021.mggac → xc := Jana2021.MetaXc2021.rmggac | The columns are SCAN, MGGAC, rMGGAC, so 0.36 belongs to MGGAC; the rMGGAC value is 0.30. |
| P1-solids:143 | value digit | Int.ofNat 1050  → Int.ofNat 1080  | 1080 × 10^-2 % is 10.80%, but the MGGAC surface-energy MARE in the table is 10.5%. |

## Listing: every "wrong" and "empty-but-stated" verdict in the sample

| Read | Item | Field | Verdict | Reason |
|---|---|---|---|---|
| Sonnet R2 | drawn:T3r11c2.v2 `Jana2021.Assess.mos2ExpJena` | method | empty-but-stated | The number is in the 'Exp.' column, so the paper states it is experimental, but the method is none. |
| Sonnet R2 | drawn:T3r16c2.v1 `Jana2021.Assess.wte2ExpDixit` | method | empty-but-stated | The number is in the 'Exp.' column, so the paper says it was obtained experimentally, yet the method is none (the Obtained type has no experimental case). |
| Sonnet R2 | drawn:T2r1c41.v1 `Arora2021.S23.muWSe2_202.obs` | method | empty-but-stated | The caption says the values were determined from a combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits, but the record says notStated. |
| 6a Opus | drawn:S123.v1 `Jana2021Solids.cohMae_scan` | source | wrong | The supplied paragraph attributes the SCAN figure to no reference and never mentions Mejia-Rodriguez (its citations are for PBEsol and TM); a table or note elsewhere in the paper was not available to check. |
| Sonnet R2 | drawn:S123.v1 `Jana2021.Assess.coh41.scan` | source | wrong | The quoted paragraph does not attribute the SCAN value to mejia2020metagga and cites only other works, for PBEsol and TM. An attribution elsewhere in the paper cannot be checked from this excerpt. |
| 6a Opus | drawn:S179.v7 `Arora2021Sec211.wse2Lines` | subject | wrong | The host WSe2 is right, but the g factors belong to dark excitons, dark trions and their phonon replicas. 'otherQuasiparticle' (such as a biexciton or higher complex) says they are some other species and loses the dark character. |
| Sonnet R1 | drawn:S128.v3 `Arora2021.gLowerCbMoSe2` | method | empty-but-stated | The paragraph cites Ref. 146 among the "recent experiments 146,189" on conduction and valence band g factors, so the value is experimental. |
| Sonnet R2 | drawn:S128.v3 `Arora2021.condBandMoSe2.obs` | method | empty-but-stated | The record says notStated, but the paragraph counts Ref. 146 among the 'recent experiments' on conduction and valence band g factors, so the value is experimental. |
| 6a Opus | rand:P1-pt:4 `Jana2021PT.expt_Pb` | method | empty-but-stated | The number is in the 'Expt.' column, so the paper states it was obtained experimentally, but the method is empty. |
| Sonnet R2 | rand:P1-pt:4 `Jana2021.Transition.pbExpt` | method | empty-but-stated | The number is in the "Expt." column, so the paper states it is experimental, but the method is left empty. |
| 6a Opus | rand:P1-solids:80 `Jana2021Solids.insb_rmggac` | conditions | wrong | rMGGAC is right, but the quoted paragraph does not support experimental lattice constants; InSb appears to belong to the Borlido benchmark, which I recall uses PBE-optimised structures (not verifiable from the excerpt). |
| Opus R1 | rand:P1-solids:80 `Jana2021.Assess.insb_rMGGAC` | conditions | wrong | rMGGAC and the unstated spin-orbit treatment fit, but nothing in the quote or paragraph supports experimental lattice constants. This rests on the excerpt only; other sections of the paper were not checked. |
| Opus R2 | rand:P2-2.1.1:24 `Arora2021MO.obs17` | value | wrong | The record gives -170 × 10^-2 = -1.70, but the quote and paragraph write 1.7 (against a value of 4) with no minus sign. |
| Sonnet R1 | rand:P2-2.1.1:24 `Arora2021.gMoS2Low.options[0]` | method | empty-but-stated | The paragraph presents this as a value found on actual samples, with sample quality and linewidth discussed, so it is experimental (technique unspecified), yet the record says notStated. |
| Opus R1 | rand:P2-2.4:16 `Arora2021.S24.ratio4s` | method | empty-but-stated | The paper gives the factor as a theoretical expectation ("are expected to be") for 2D Coulomb-bound excitons, citing a theory reference, but the method is left empty. |
| 6a Opus | rand:P1-thermo:48 `Jana2021Thermo.tmae_mggac` | subject | wrong | The 16 sets match the table, but size 16 counts test sets, while size means the number of members and the members (kind mixed: compounds, atoms, ions) are far more numerous. |
| Sonnet R2 | rand:P1-thermo:48 `Jana2021.Thermo.tmae.mggac` | conditions | empty-but-stated | The table states that the total is over the main-group thermochemistry, barrier height and non-covalent interaction test sets (the 16 MGGAC entries average to 3.66), and no other field records this. |
| Sonnet R2 | rand:P2-2.3:38 `Arora2021.S23.ebWS2_202.obs` | method | empty-but-stated | The record says notStated, but the caption says the value comes from a combined analysis of measured ground- and excited-exciton-state energies in the low- and high-field limits. |
| 6a Opus | rand:P2-2.1.1:34 `Arora2021Sec211.valWS2N` | subject | wrong | WS2 is one of the two stated materials, but the paper gives this g factor for the valley term of the conduction and valence band states (electrons and holes), not for the exciton. |
| Sonnet R2 | rand:P2-2.3:27 `Arora2021.S23.ebMoS2_202.obs` | method | empty-but-stated | The record says notStated, but the caption says the values come from a combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits. |
| 6a Opus | rand:P2-2.1.1:12 `Arora2021Sec211.darkAt0` | value | wrong | The paper gives no number for this statement, so the stored 1 is unsupported; the non-detection is carried entirely by the property's outcome. |
| Opus R1 | rand:P1-results:45 `Jana2021.Results.surfMaeMggacEV` | unit | wrong | The caption gives surface energies in J/m^2; the row label 'eV' is evidently swapped with the adsorption row's 'J/m^2', and a surface energy is an energy per area, not eV. |
| Opus R2 | rand:P1-results:45 `Jana2021.Sec3.o26` | unit | wrong | The caption gives surface energies in J/m^2 and adsorption energies in eV, so the row label 'MAE (eV)' is evidently swapped with the adsorption row's 'J/m^2', and this surface-energy error is in J/m^2. |
| Sonnet R1 | rand:P1-results:45 `Jana2021.Results.surfMaeM.rowLabel` | unit | wrong | The caption gives surface energies in J/m^2 (adsorption energies in eV); the row labels 'eV' and 'J/m^2' are evidently swapped, so 0.21 is in J/m^2. |
| Sonnet R2 | rand:P1-results:45 `Jana2021.Tabab1.surfMAE.mggac.rowLabel` | unit | wrong | The caption gives surface energies in J/m^2; the row's 'eV' label is evidently swapped with the adsorption row's 'J/m^2', and an energy unit cannot express a surface energy. |
| Opus R1 | rand:P1-pt:31 `Jana2021.TP.ptSiScan` | conditions | wrong | SCAN is correct, but thermal = notStated is not: the caption says uncorrected values for all functionals are reported elsewhere and SCAN temperature corrections are used, so this tabulated SCAN value is temperature-corrected. |
| Opus R2 | rand:P1-pt:31 `Jana2021.Sec3d.rows[0].snd.fst` | conditions | wrong | SCAN and meta-GGA are right, but 'notStated' misses that the table values are temperature-corrected: the caption sends the uncorrected values for all functionals, SCAN included, to the supplement. |
| Sonnet R1 | rand:P1-pt:31 `Jana2021.Phase.rows[0].snd.fst` | conditions | wrong | SCAN and the symmetric phases are correct, but the temperature correction is missing: the caption says uncorrected values for all functionals are reported elsewhere, which implies this tabulated SCAN value is temperature-corrected (an inference, as the explicit 'added' sentence names only MGGAC and rMGGAC). |
| Opus R1 | rand:P1-solids:109 `Jana2021.Assess.mScan_BP` | subject | wrong | The paper writes "BP", but the record gives formula "P" (the word asks for the paper's formula). The quoted table never says BP is elemental phosphorus rather than boron phosphide, and even if it means black phosphorus, "P" drops the allotrope, which changes the gap. |
| Sonnet R1 | rand:P2-2.1.1:38 `Arora2021.gBottomCbWSe2.obs` | method | empty-but-stated | The record says not stated, but the paragraph refers to 'the band g factors measured in 146 and 189', so the value is experimental. |
| Sonnet R2 | rand:P2-2.1.1:38 `Arora2021.bottomC.obs` | method | empty-but-stated | The record says notStated, but the paragraph says the band g factors were measured in refs 146 and 189. |
| Sonnet R2 | rand:P2-2.1.1:7 `Arora2021.surveyB.minusDropped.obs` | value | wrong | The record gives -4.00, but the paper says 'close to 4' and states no negative sign. |
| 6a Opus | rand:P2-2.1.1:5 `Arora2021Sec211.bAtomP` | source | wrong | The review presents this as a previously proposed explanation cited to refs 100 and 146, not as its own result. |
| Sonnet R1 | rand:P2-2.1.1:5 `Arora2021.gAtomic.options[0].obs` | value | wrong | The record gives -400 × 10^-2 = -4, but the quoted text states a g factor of 4 with no minus sign. |
| 6a Opus | rand:P1-results:1 `Jana2021R.adsMaeMggacB` | unit | wrong | The row label says J/m^2, but the caption states that CO adsorption energies are in eV and surface energies in J/m^2, so the two row labels are evidently swapped and the unit should be eV. |
| Opus R1 | rand:P1-results:1 `Jana2021.Results.adsMaeMggacJ` | unit | wrong | The caption gives adsorption energies in eV and surface energies in J/m^2. The 'J/m^2' row label is evidently swapped with the surface-energy row's 'eV', since an adsorption energy is not an energy per area. |
| Sonnet R2 | rand:P2-2.3:45 `Arora2021.S23.muWSe2_130.obs` | method | empty-but-stated | The caption says the values come from a combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits, but the record says notStated. |
| Sonnet R2 | rand:P2-2.3:40 `Arora2021.S23.muWS2_202.obs` | method | empty-but-stated | The caption says the values come from a combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits. |
| 6a Opus | rand:P2-2.1.1:46 `Arora2021Sec211.wse2DarkN` | value | wrong | The record gives -9.4 (-940 × 10^-2), but the paper states 9.4 with no minus sign. The remark about negative g factors concerns the A exciton, not this dark exciton value. |
| Opus R1 | rand:P2-2.1.1:46 `Arora2021.rDark` | method | wrong | The excerpt does not state Faraday geometry, and as I recall Ref. 170 collects the emission in-plane with the field normal to the layer, which is not Faraday geometry. |
| Opus R2 | rand:P2-2.1.1:46 `Arora2021MO.obs23` | value | wrong | The record gives -940 × 10^-2 = -9.40, but the quoted text states a g factor of 9.4 with no minus sign. |
| Sonnet R2 | rand:P2-2.1.1:46 `Arora2021.fig5DarkG.minusDropped.obs` | value | wrong | negSucc 939 is -940, giving -9.40, but the paper states 9.4 with no negative sign; the remark about staying negative concerns the A exciton. |
| Sonnet R1 | rand:P1-corr:0 `Jana2021.fxAlpha0` | method | wrong | The number is printed explicitly in the running text (F_x^{MGGAC}=1.174), so it is stated, not read from a figure. |
| Sonnet R2 | rand:P2-2.3:37 `Arora2021.S23.ebWS2_130.obs` | method | empty-but-stated | The caption says the values were determined from a combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits, but the record says notStated. |
| 6a Opus | rand:P2-2.1.1:16 `Arora2021Sec211.eInP` | source | wrong | The sentence cites refs 182,185 for this g factor, so the number comes from those works, not from this review, although the record lists the refs in parentheses. |
| Opus R2 | rand:P2-2.1.1:16 `Arora2021MO.obs25` | method | wrong | The passage says only that the bright–dark splitting is used and does not state magneto-PL, let alone helicity-resolved; the magneto-PL mentioned in the next paragraph concerns other work. |
| 6a Opus | rand:P1-solids:70 `Jana2021Solids.cs_rmggac` | property | wrong | It says only 'signed prediction error' and never that the error is in the lattice constant. No other field says so either, so the number's meaning is lost. |
| 6a Opus | rand:P1-solids:13 `Jana2021Solids.bm20Mae_scan` | source | wrong | Nothing in the quote, paragraph or listed references attributes this SCAN value to Mejia-Rodriguez 2020; the table's footnotes are not shown, so this rests only on the supplied text. |
| Opus R2 | rand:P1-thermo:25 `Jana2021.Sec3E.mgt[6].snd.snd` | conditions | wrong | HC7, size 7, the MGT group and per-member averaging fit, but the set's kind is given as molecules. The footnote says '7 hydrocarbon chemistry' data, not 7 molecules, and HC7 is a set of hydrocarbon reaction energies (the latter from background knowledge of the benchmark). |
| Opus R1 | rand:P1-results:49 `Jana2021.Results.surfMaeScanEV` | unit | wrong | The caption gives surface energies in J/m^2. The row's 'eV' label is evidently swapped with the adsorption row's 'J/m^2', so an energy unit is wrong for a surface-energy error. |
| Opus R2 | rand:P1-results:49 `Jana2021.Sec3.o25` | unit | wrong | The caption gives surface energies in J/m². The row label 'eV' is evidently swapped with the adsorption-energy row's 'J/m^2', so this number is in J/m², not eV. |
| Sonnet R1 | rand:P1-results:49 `Jana2021.Results.surfMaeS.specificSentence.rowLabel` | unit | wrong | The caption gives surface energies in J/m^2 and adsorption energies in eV, so the row labels '(eV)' and '(J/m^2)' are evidently swapped and 0.48 is in J/m^2, not eV. |
| Sonnet R2 | rand:P1-results:49 `Jana2021.Tabab1.surfMAE.scan.rowLabel` | unit | wrong | The caption gives surface energies in J/m^2; the row label 'eV' is evidently swapped with the adsorption row's 'J/m^2', and eV is not a unit of surface energy. |

## Listing: the judged word pairs

| Arm | Slot | Read 1 word | Read 2 word | Verdict | Reason |
|---|---|---|---|---|---|
| Opus | subject | `Jana2021.NamedFunctional` | `Jana2021.Xc` | one more specific | Both identify the functional a value belongs to or was produced by, but B (Xc) is a closed list of whole functionals, while A (NamedFunctional) is free text that can name any of them and also exchange-only or correlation-only parts. |
| Opus | property | `Jana2021.EnhancementFactor` | `Jana2021.XcEnhancementFactor` | one more specific | Both mean a functional's enhancement factor (F_x or F_xc); B additionally fixes the evaluation point (α, ζ, r_s, s) and encodes exchange-only as r_s = 0, while A records only which part is meant. |
| Opus | property | `Jana2021.FunctionalParameter` | `Jana2021.FunctionalParameter` | same | Both are the reported value of a named parameter in a density functional's formula (e.g. b1c, β), keyed by the paper's symbol or name; the unit and subject notes don't change the content. |
| Opus | property | `Jana2021.ErrorStatistic` | `Jana2021.MeanAbsoluteRelativeError` | one more specific | B is the single case of A with summary = meanAbsolute and relative = true; A also covers other summaries and absolute errors, and records the quantity's name, which B leaves unstated. |
| Opus | conditions | `Jana2021.BenchmarkConditions` | `Jana2021.XcConditions` | different | Both name the functional, but A also records members excluded from a benchmark statistic, while B instead requires the functional's rung and cannot record exclusions, so neither's content covers the other's. |
| Opus | property | `Jana2021.ErrorStatistic` | `W3b.PredictionError` | one more specific | Both are summarised errors of computed or predicted values against references with the same summary options; A also names the quantity and marks relative versus absolute, which B leaves unstated (though B's doc does not clearly cover relative errors). |
| Opus | subject | `W3b.BandGapDataset` | `Jana2021.Xc` | different | A describes a dataset of compounds, molecules or reactions (the subject an observation covers), while B names an exchange-correlation functional (the computational method), so neither can stand in for the other. |
| Opus | conditions | `Jana2021.BenchmarkConditions` | `Jana2021.BenchmarkConditions` | different | A records the functional that produced the values and the members excluded from the statistic, while B records the test set and the quantity scored on it, so they capture different benchmark conditions. |
| Opus | subject | `Jana2021.Solid` | `Jana2021.SolidForm` | same | Both are records of a formula string as the paper writes it plus a bulk/monolayer form using the same Form type; only the names and doc wording differ. |
| Opus | property | `W3c.BandGap` | `Borlido2020.GeneralizedKohnShamGap` | one more specific | A is any band gap, with functional or method left as conditions, while B is only the gap from generalized Kohn-Sham eigenvalues (hybrid and meta-GGA), which is one kind of A. |
| Opus | conditions | `Jana2021.GapConditions` | `Jana2021.GapConditions` | same | Both record a band gap's conditions as functional, lattice-constant source and spin-orbit correction; B's optional functional (for experimental values), added rung and closed functional list are encoding differences rather than a different kind of content, though they are not strictly interchangeable in edge cases. |
| Opus | property | `Jana2021.ErrorStatistic` | `Jana2021.RelativeError` | one more specific | B (signed relative error of one value, for a fixed list of quantities) is the case of A with summary = signed and relative = true; A also covers absolute errors, set summaries and any named quantity. |
| Opus | subject | `Jana2021.Solid` | `Jana2021.Xc` | different | A names a material (chemical formula plus monolayer or bulk form), while B names an exchange-correlation functional used in a calculation. |
| Opus | property | `Jana2021.ErrorRank` | `W3b.CandidateRank` | one more specific | Both are a 1-based place in a sorted list; A narrows it to functionals ranked by a stated error statistic (smallest first), while B covers any candidates sorted by any quantity, specified elsewhere in the observation. |
| Opus | conditions | `Jana2021.BenchmarkConditions` | `Jana2021.SolidRankingConditions` | different | A records which functional produced a benchmark statistic and which set members were excluded, whereas B records the solid and quantity whose error orders a ranking of functionals, so neither's content is contained in the other's. |
| Opus | property | `Jana2021.PhaseTransitionPressure` | `Jana2021.PhaseTransitionPressure` | same | Both define the pressure P_t at which a solid passes from one phase to another; the extra remarks (the source's symmetric phase, computed or measured, where phases are recorded) are context and do not narrow the meaning. |
| Opus | conditions | `Jana2021.TransitionConditions` | `Jana2021.PressureConditions` | same | Both record a transition pressure's functional (none for experiment) and the same SCAN-or-not-stated temperature correction; B's typed functional and rung encode what A names by string, with the rung following from the functional. |
| Opus | method | `Hasnip2014.Method` | `Jana2021.ValueMethod` | one more specific | B contains every method in A (as `computed m`) and adds `experiment`, so A is the narrower, computation-only version of B. |
| Opus | property | `Jana2021.MostStablePhase` | `Jana2021.PredictedGroundStatePhase` | same | Both record a polymorph named by the source as the computed lowest-energy phase of a compound; B's explicit 0 (not the ground state) is only a value of the same yes/no property, since A's doc defines the meaning of 1 without excluding other values. |
| Opus | conditions | `Jana2021.NamedFunctional` | `Jana2021.XcConditions` | one more specific | Both identify the XC functional behind a value, but B is limited to whole functionals from a closed list (plus their rung, largely implied by the name), while A's free-form name covers any of these and also exchange or correlation parts. |
| Opus | property | `Jana2021.EnergyOrderingAgreement` | `Jana2021.CorrectEnergyOrdering` | same | Both are a binary 1/0 flag for whether a calculation's energy ordering of a compound's polymorphs matches the experimental ordering. |
| Opus | conditions | `Jana2021.BenchmarkConditions` | `Jana2021.ThermoConditions` | different | A records which functional produced the values and which members were excluded, while B records the test sets, group, molecular quantity and aggregation; neither covers the other's content. |
| Opus | subject | `Jana2021.Solid` | `Arora2021MO.Specimen` | one more specific | A names a single solid by formula and bulk/monolayer form, which is exactly B's `solid` case, while B also covers jointly reported groups, monolayer TMDCs as a class, and quantum wells, so A is narrower. |
| Opus | property | `Arora2021.GFactor` | `Arora2021MO.GFactor` | same | Both are the dimensionless effective g factor (ΔE = g μB B) of an exciton, band, carrier or valley term; they differ only in how the target and field direction are enumerated (A has a separate optional component and neutral-exciton/unassigned-line cases, B folds in-plane into the electron target and adds d orbitals), not in the kind of quantity. |
| Opus | conditions | `Arora2021.MagnetoConditions` | `Arora2021MO.MagnetoConditions` | one more specific | Both record field geometry, dielectric environment and temperature regime, but B is narrower: its closed environment and temperature choices and lack of a tilted geometry can all be expressed in A, while A also allows any stated environment or temperature and tilted fields. |
| Opus | method | `W3b.ExperimentalMeasurement` | `Arora2021MO.MagnetoMethod` | different | A records an experimental measurement (general technique plus cited reference), while B records how a g factor or splitting was obtained, limited to magneto-optical techniques but also including a theoretical atomic-picture model that A excludes, so neither contains the other. |
| Opus | property | `Arora2021.GFactorUncertainty` | `Arora2021MO.GFactorUncertainty` | same | Both are the ± figure quoted with a g factor, indexed by what it belongs to; they differ only in how the target is encoded (entity plus optional component versus one flat list with slightly different entries), not in the kind of quantity. |
| Opus | subject | `W3b.MonolayerClass` | `Arora2021MO.Specimen` | different | They only overlap: B also covers single solids, named groups and quantum wells, while its only monolayer class is TMDCs, so it cannot express A's unrestricted monolayer family without adding a restriction. |
| Opus | property | `Arora2021.OrbitalMagneticMoment` | `Arora2021MO.OrbitalMagneticMoment` | same | Both are the magnitude of a magnetic moment carried by a specified set of orbitals; they differ mainly in how the orbitals are identified (free string vs. a fixed target list) and in B's note that a model assigns the value. |
| Opus | method | `Arora2021.AdditiveMomentModel` | `Arora2021MO.MagnetoMethod` | one more specific | A denotes only the atomic-picture additive-moment model, while B is a broader method enumeration that includes it (`atomicPicture`) alongside experimental techniques and `notStated`. |
| Opus | property | `Arora2021.ExcitonExchangeSplitting` | `Arora2021MO.DarkGrayExchangeSplitting` | one more specific | A covers the exchange splitting of any exciton doublet (dark/gray only as an example), while B is restricted to the dark–gray doublet splitting δ. |
| Opus | subject | `Xin2021.Compound` | `Arora2021MO.Specimen` | one more specific | Both identify the material a value is about. Compound covers only a single formula-named material, while Specimen also covers groups, monolayer TMDCs as a class and quantum wells, though its single-solid case additionally requires a bulk or monolayer form. |
| Opus | property | `Arora2021.CoherenceDecayTime` | `Arora2021MO.ValleyCoherenceDecayTime` | same | Both are the T2* coherence decay time of the K+/K− valley superposition as seen in emission; B's mention of linear polarization only says how that same coherent emission is read. |
| Opus | conditions | `Arora2021.FieldConditions` | `Arora2021MO.FieldConditions` | same | Both record the conditions of a magneto-optical value (field geometry, dielectric surroundings, temperature and applied field); they differ in encoding (B has a min/max window in whole tesla, a free-standing flag and fixed enums; A has tenths of tesla with an up-to flag, tilted geometry and free text), so swapping them could lose some fine detail. |
| Opus | method | `Arora2021.MagnetoMethod` | `Arora2021MO.SpectroMethod` | same | Both record the measurement technique and the value-extraction analysis behind a magneto-optical number; they differ mainly in encoding (free-string vs. enum technique, A's list of fitted states, slightly different fallbacks for theory, direct reading and unstated), not in the kind of content. |
| Opus | property | `Arora2021.ExcitonReducedMass` | `Arora2021MO.ExcitonReducedMass` | one more specific | Both are the electron–hole reduced mass in units of m₀ tagged by exciton series, but B requires the series while A also allows it to be unstated, so B is narrower. |
| Opus | property | `Arora2021.ExcitonStateBindingEnergy` | `Arora2021MO.RydbergStateBindingEnergy` | one more specific | Both are exciton binding energies by series and n, but A makes both optional (covering excitons in general with no named state or series), while B requires a specific series and ns state. |
| Opus | property | `Arora2021.HighestObservedRydbergState` | `Arora2021MO.HighestRydbergState` | same | Both denote the largest principal quantum number n of an exciton ns Rydberg state resolved in a spectrum, as a dimensionless bare number; only the justification notes differ. |
| Opus | property | `Arora2021.HighFieldCrossoverField` | `Arora2021MO.LinearShift` | different | A is a magnetic flux density (the field where the ns state's shift turns from quadratic to linear), while B is a 0/1 flag for whether the shift is linear over a given field window, so neither value can replace the other. |
| Opus | property | `Arora2021.LandauQuantizationEnergy` | `Arora2021MO.LandauQuantizationEnergy` | one more specific | Both are the Landau-level spacing ħω_c at a given field, but B restricts it to a carrier pair, while A's ħeB/m* leaves open which carrier or effective mass is meant. |
| Opus | property | `Arora2021.ExcitonStateBindingEnergy` | `Hong2021.ExcitonBindingEnergy` | one more specific | B covers only the A-exciton binding energy of a monolayer, while A covers that case and also other series, excited states, bulk crystals and excitons in general. |
| Opus | property | `Arora2021.KeldyshParameter` | `Arora2021MO.MeanDielectricConstant` | one more specific | A covers either Rytova–Keldysh parameter (the average dielectric constant κ or the screening length r0), while B names only the mean surrounding κ, so B is narrower. |
| Opus | property | `Arora2021.KeldyshParameter` | `Arora2021MO.ScreeningLength` | one more specific | A covers any Rytova–Keldysh parameter (dielectric constant κ or screening length r0), while B is only the screening length r0 = 2πχ, matching A's screeningLength case. |
| Opus | property | `Arora2021.ExcitonRmsRadius` | `Arora2021MO.ExcitonRmsRadius` | same | Both denote the root-mean-square electron-hole radius √⟨r²⟩ of an exciton's ns state; they differ only in how the exciton and n are labelled (B can name quantum-well kinds explicitly, A allows these to be left unstated), not in the kind of quantity. |
| Opus | conditions | `Arora2021.MagnetoConditions` | `Arora2021MO.DiamagConditions` | different | Both record the substrate or encapsulation, but A also records field geometry and temperature while B records the field strength in tesla, so each can say things the other cannot. |
| Opus | method | `Arora2021.DiamagneticFit` | `Arora2021MO.DiamagMethod` | one more specific | A covers only low-field diamagnetic-shift analysis (with an optional technique name), while B is a broader method choice that includes that case as one option alongside ab initio, model, comparison and not stated. |
| Opus | property | `Arora2021.DielectricConstant` | `Arora2021MO.DielectricConstantKappa` | one more specific | Both are the material's own dielectric constant κ (not the surroundings' mean), but B fixes it to the out-of-plane value for layered materials, as used in Eq. 6, while A allows in-plane, out-of-plane or unstated. |
| Opus | method | `Arora2021.MagnetoMethod` | `Arora2021MO.DiamagMethod` | different | Both record how a value was obtained, but neither contains the other: A adds the technique and Landau-fan, high-field and polarization analyses but cannot express B's low-field diamagnetic-shift analysis or review comparison, so swapping them loses information. |
| Opus | property | `Arora2021.DiamagneticShift` | `Arora2021MO.DiamagneticShift` | same | Both denote the magnetic-field-induced (diamagnetic) energy shift of an exciton's ns state, with the field held as a condition; they differ only in how the exciton and n are labelled (B can name quantum-well excitons, A can leave n unstated), not in the kind of quantity. |
| Opus | conditions | `Arora2021.FieldConditions` | `Arora2021MO.DiamagConditions` | one more specific | Both record the measurement conditions (surroundings and applied field); everything B can say fits in A, which also records geometry, temperature, sweep maxima and fields in tenths of a tesla, while B is limited to surroundings and a single whole-tesla field. |
| Opus | property | `Arora2021.RelativeDeviationFromTheory` | `Arora2021MO.ReducedMassDiscrepancy` | one more specific | Both are percent relative deviations of experimental from ab initio values; B narrows A's arbitrary named quantity to exciton reduced mass (and also records whether the figure is a maximum or typical value, which A leaves open). |
| Opus | subject | `Arora2021.QuantumWell` | `Arora2021MO.Specimen` | one more specific | A is only a quantum well named by its well material, which matches B's `quantumWell` case exactly, while B can also mean a solid, a jointly reported group, or monolayer TMDCs as a class. |
| Opus | property | `Arora2021.ExcitonReducedMass` | `Arora2021MO.PairReducedMass` | one more specific | Both are the exciton electron-hole reduced mass in units of m0, but A can only key it by an optional A/B/higher series, while B also covers quantum-well and unstated-kind excitons, so A is the narrower one. |
| Opus | property | `Arora2021.ExcitonRatio` | `Arora2021MO.DiamagneticShiftRatio` | one more specific | A is a ratio of any named exciton quantity between any two states or cases, while B is only the diamagnetic shift of the ns state over that of the 1s state. |
| Sonnet | subject | `Jana2021.Subj` | `Jana2021.Model` | one more specific | Both name what a value is about, but B covers only a piece of a named functional, while A covers that plus correlation terms, density systems and solids (B's local-correlation piece has only a loose counterpart in A's terms). |
| Sonnet | property | `Jana2021.Quant` | `Jana2021.Measured` | one more specific | Both name which quantity a number reports, and each of B's cases (MAE/MARE of correlation energy per electron, exchange enhancement, the matching parameters) has a counterpart in A, while A also covers constraints, densities, comparisons and other attributes, so B is narrower. |
| Sonnet | conditions | `Jana2021.Cond` | `Jana2021.Cond` | same | Both record the conditions under which a value holds (fixed α, ζ, r_s and the kind or region of density); they differ in encoding and coverage (only A has `excluded` and only B allows rational values, so swapping is not lossless in those edge cases). |
| Sonnet | method | `Jana2021.Meth` | `Jana2021.Obtained` | different | Both record provenance, but neither covers the other: A has takenFromCited, which B lacks, while B adds construction, parameterChoice, analyticLimit and attributes as well as values, so swapping either way loses distinctions. |
| Sonnet | conditions | `Jana2021.Cond` | `Jana2021.BenchmarkSet` | different | A records the conditions of a value (fixed alpha, zeta, rs, and which system or density kind is covered or excluded), while B describes a benchmark set by its size and named excluded members, which A cannot express, and B cannot express A's fixed parameters or regimes. |
| Sonnet | property | `Jana2021.Results.BenchmarkError` | `Jana2021.ErrorStat` | one more specific | Both name a property plus MAE or MARE, but A also fixes the benchmark set (and narrows adsorption to CO adsorption), while B leaves the set unspecified. |
| Sonnet | conditions | `Jana2021.Cond` | `Jana2021.ErrorConditions` | different | A records fixed parameters (alpha, zeta, rs) and included or excluded density regimes, while B records a named test set with size, surface face and adsorbate, which A cannot express beyond a generic solid test set. |
| Sonnet | subject | `Jana2021.Results.TestSet` | `Jana2021.Model` | different | A names which benchmark dataset an assessment uses (solids41, LC20, etc.), while B names which part of which density functional a value is about, so neither covers the other. |
| Sonnet | property | `Jana2021.Quant` | `Jana2021.ErrorStat` | different | A is a broad list of parameters, constraints and functional attributes whose only error option is correlation energy per electron, while B is an error statistic over material properties (lattice constant, band gap, etc.) that A cannot express, so neither contains the other. |
| Sonnet | subject | `Jana2021.Subj` | `Jana2021.Assess.SolidForm` | one more specific | A's subject can be a functional, term, system or solid, while B covers only solids, further pinned to bulk or monolayer (a detail A's `solid` case cannot record). |
| Sonnet | conditions | `Jana2021.Solids.SysState` | `Jana2021.Assess.GapConditions` | one more specific | Both record the functional, spin-orbit treatment and lattice-constant origin behind a value; B is essentially the narrower band-gap subset (fewer functionals, no bulk/monolayer, vdW or approximate flag), with its lattice source citations (`latticeFrom`) the only minor thing A cannot express. |
| Sonnet | method | `Jana2021.Meth` | `Option Jana2021.Obtained` | different | Both record how a value was obtained, but neither covers the other: A has takenFromCited, which B lacks, while B has construction, parameterChoice and analyticLimit (plus `none`), so swapping them loses information either way. |
| Sonnet | subject | `Jana2021.Subj` | `Borlido2020.Xc` | one more specific | B names only an exchange-correlation functional, which A can express via `functional (named x) p`, while A also covers a functional's parts, other functionals, correlation terms, systems and solids. |
| Sonnet | conditions | `Jana2021.Solids.SysState` | `Jana2021.ErrorConditions` | different | A records how a value was computed (approximation flag, functional, bulk/monolayer, lattice source, spin-orbit, vdW), while B records the test set an error statistic is taken over (set name, size, face, adsorbate). |
| Sonnet | subject | `Jana2021.Subj` | `Xin2021.Compound` | different | Word A is a tagged subject that can be a functional with its part, a correlation term, a system or a solid; word B is only a material named by formula, which covers just A's `solid` case. So B's content is narrower, but A's values are wrappers that say more than a compound, and B cannot replace A without loss. |
| Sonnet | property | `Jana2021.Phase.TransitionPressure` | `Jana2021.Transition.PhaseTransitionPressure` | same | Both denote the pressure at which a solid goes from one phase to another; A's optional `phases` field only annotates which phases and does not narrow the kind of quantity, though swapping in B would drop that annotation. |
| Sonnet | conditions | `Jana2021.Phase.PtState` | `Jana2021.Transition.TransitionConditions` | same | Both record a transition pressure's functional, whether a SCAN temperature correction was added, and the symmetry of the phases; they differ only in encoding and value range (A has more functionals, including a PBE-form class, while B allows free-text phases). |
| Sonnet | property | `Jana2021.Thermo.SetError` | `W3b.PredictionError` | different | Both cover a mean absolute error, but A also allows mean absolute relative error (which B cannot express) and records a molecular set or TMAE row, while B also allows signed, single absolute, median and RMS errors, so neither contains the other. |
| Sonnet | conditions | `Jana2021.Thermo.MolCond` | `Jana2021.MoleculeSetConditions` | different | Word A records numerical settings of a molecular calculation (basis set, software, integration grid), while Word B records which benchmark test set an error is averaged over. |
| Sonnet | property | `Jana2021.Thermo.SetError` | `Jana2021.TotalMae` | one more specific | B names only the paper's undefined TMAE, while A is a general molecular-set error (MAE or MARE, over a named set or the TMAE row) that can express B's content as scope `tmae` with metric `mae`. |
| Sonnet | subject | `Arora2021.Sample` | `Arora2021.Sample` | same | Both describe a sample by material, layer thickness and surroundings; they differ in encoding and granularity (B splits multilayer from bulk and takes free-text surroundings or sample group, A types material groups and two surroundings), not in the kind of thing meant. |
| Sonnet | property | `Arora2021.Observed` | `Arora2021.Measured` | one more specific | Both name the reported quantity (g factor or gray/dark exchange splitting), but A also covers smallest /g/, applied fields and oxide thickness, so B is narrower in kind, although their g-factor target lists are split at different granularity. |
| Sonnet | conditions | `Arora2021.OptState` | `Arora2021.Cond` | different | Both record field geometry and worded temperature, but A adds an 'approximate' flag B cannot express, while B adds a field range and Faraday/Voigt orientations A cannot, so neither contains the other. |
| Sonnet | method | `Arora2021.Meth` | `Arora2021.Method` | same | Both offer the same six cases (measured with the same technique list, atomic picture, k·p, ab initio, unspecified theory/prediction, not stated), differing only in constructor names and doc wording. |
| Sonnet | property | `Arora2021.Observed` | `W3b.FilmThickness` | different | A is a union of g factors, applied fields, oxide thickness and exciton splitting, while B is only area-averaged film thickness; they overlap on oxide-film thickness, but neither contains the other. |
| Sonnet | property | `Arora2021.Landau.Quant` | `Arora2021.LandauQuantity` | same | Both are the same vocabulary of magneto-exciton quantities from the paper, matching nearly one to one; B only adds finer detail (state indices on onset fields, a separate A-exciton reduced mass) without changing which quantities are covered. |
| Sonnet | conditions | `Arora2021.Landau.FieldState` | `Arora2021.Cond` | different | A records Rydberg states, field regime, a single field strength and sample treatment, while B records field orientation, temperature and field range; they overlap only on field strength, and neither contains the other. |
| Sonnet | method | `Arora2021.Landau.Meth` | `Arora2021.Method` | one more specific | A's base matches B's cases one for one (experiment/measured, predictionNotSpecified/theoryUnspecified), and A adds an analysis field (defaulting to notStated) that records finer detail about how the same value was obtained, which B cannot express. |
| Sonnet | property | `Arora2021.Observed` | `Arora2021.LandauQuantity` | different | A lists g factors, applied fields, oxide thickness and dark-gray exchange splitting, while B lists reduced masses, binding energies, Rydberg/onset fields, decay time, screening quantities and hole diameter, so neither contains the other. |
| Sonnet | subject | `Arora2021.Diamag.About` | `Arora2021.Sample` | one more specific | A describes either a sample (material, layering, surroundings) or a material-free model exciton, while B describes only a sample, so B is narrower in kind despite differences in how finely each encodes the sample fields. |
| Sonnet | property | `Arora2021.Diamag.Quant` | `Arora2021.DiaQuantity` | different | Both list diamagnetic-shift quantities and overlap, but neither contains the other: A adds reduced exciton mass and several model ratios, while B adds exciton series and state indices and an out-of-plane dielectric constant. |
| Sonnet | conditions | `Arora2021.Diamag.State` | `Arora2021.Cond` | different | A records the sample and exciton state (Rydberg states, series, substrate, doping, dimensionality, field regime or strength), while B records measurement conditions (field orientation, temperature, field range); they overlap only loosely on field information, and neither contains the other. |
| Sonnet | method | `Arora2021.Diamag.Meth` | `Arora2021.Method` | one more specific | The base methods correspond one-to-one (experiment/measured, predictionNotSpecified/theoryUnspecified), but A also records whether the value was extracted from a diamagnetic shift, a finer detail that B cannot express. |
| Sonnet | property | `Arora2021.Diamag.Quant` | `Arora2021.LandauQuantity` | different | Both are quantity lists that overlap on reduced mass and dielectric constant, but A also covers radii, diamagnetic shifts and ratios, while B covers binding energies, onset fields and screening lengths, so neither contains the other. |

## The field judge prompt

```
You check one record of a materials database against the paper it was taken from.

A record stores one number. Its subject, property, conditions and method are typed values; the types are Lean declarations ("words"), whose definitions and docs are given. Its value is an integer counting the given unit (a unit such as `eV (-2)` is 10^-2 eV, so value 153 means 1.53 eV). Its source says where the paper takes the number from.

Judge seven fields, each against the quote and the paragraph or table it stands in:
- subject: what the number is about.
- property: the quantity the number is.
- value: the integer together with the unit's power of ten gives the paper's number, sign included.
- unit: the physical unit (apart from the power of ten) is the one the paper gives for this number; a plain number has a factor-1 unit.
- method: how the number was obtained.
- conditions: the circumstances under which the number holds.
- source: the paper itself, or the reference the number is taken from.

Judge what the record says, read through the words' definitions, not how you would have named it. Any word, old or new, simple or composite, is right if its definition and the values filled in say what the paper states. Information held in another field of the same record counts: do not fault a field for lacking what another field holds.

Verdicts:
- "right": filled, and what it says is true of this number as the paper states it.
- "wrong": filled, but something it says is false or not supported by the paper, or it leaves out a stated part without which the number's meaning changes.
- "empty-but-stated": the field is empty although the paper states something that belongs in it.
- "empty-ok": the field is empty and the paper states nothing that belongs in it.
A field is empty when its type is PUnit, or when every entry in it is none, an empty string or "unstated". A word type with no entries, shown as `{ }`, is filled: the word itself is the content.

Reply with one JSON object and nothing else:
{"subject": {"verdict": "...", "why": "one line"}, "property": {...}, "value": {...}, "unit": {...}, "method": {...}, "conditions": {...}, "source": {...}}
```

## The same-meaning prompt

```
Two readers of the same paper each chose a word (a Lean type, with its doc) to fill the same slot of a record about the same number. Below are word A and word B with their definitions.

Judge whether the two words mean the same kind of thing, going by definitions and docs, not names:
- "same": they stand for the same content; either could replace the other without loss.
- "one more specific": everything one says is something the other can also mean, but one is narrower.
- "different": otherwise.

Reply with one JSON object and nothing else: {"verdict": "same" | "one more specific" | "different", "why": "one line"}
```
