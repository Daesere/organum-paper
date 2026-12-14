# MAT-READ-6c: a field judge that sees the word definitions, stopped at validation

2026-12-14. Subscription route, Sonnet. Script: judge6c.py (records and definitions: records6c.py). Items, replies and cell tables: `~/organum-data/mat-read-5/6c/`.

## Result

**The judge agrees with the bench key on 72 of 96 cells (75.0%), under the 85% bar. Steps 3 and 4 were not run**, so there are no per-arm accuracies, no R1-R2 agreement, and the three predictions are untested.

## Step 2: field judge against the bench key (6a, 24 drawn numbers; S157.v1 has no record)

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
| Step 2 run twice | My code gave the judge the wrong table for rows that stand in two tables (T2r15c3). Fixed to prefer the record's own section; prompt unchanged. First run 73/96, second 72/96. 3 of the 24 inputs changed (35 of 422 in the whole sample) |
| "Paragraph" for 2103.17110 | The PDF text has no paragraph marks, so a window of lines is used, starting at a table caption if one is near. 2 of 422 inputs hold less than 80% of the quote's tokens |
| Source shown as the reply's own source statement | The Lean `Source` id alone says nothing |
| Verdicts on the four slots only | The bench key has no value, unit or source, so those three judged fields are not validated |

## Cost

27 Sonnet calls, 158,435 input and 26,513 output tokens, $0.86 imputed (CLI). Nothing billed to the API. Listing the records and definitions made no model call.

This session (Sonnet 5.5), up to writing this report: about 31k output, 124k cache write, 1.57M cache read, about $0.8 at the harness's price table.

Steps 3 and 4 would be about 398 more field calls plus the word pairs: roughly $15 at this run's rate per call ($0.032).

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

## The same-meaning prompt (not run)

```
Two readers of the same paper each chose a word (a Lean type, with its doc) to fill the same slot of a record about the same number. Below are word A and word B with their definitions.

Judge whether the two words mean the same kind of thing, going by definitions and docs, not names:
- "same": they stand for the same content; either could replace the other without loss.
- "one more specific": everything one says is something the other can also mean, but one is narrower.
- "different": otherwise.

Reply with one JSON object and nothing else: {"verdict": "same" | "one more specific" | "different", "why": "one line"}
```
