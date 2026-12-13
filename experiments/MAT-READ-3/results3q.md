# MAT-READ-3q: units carried from table headers, 2104.10991 (subscription)

Written for: Thomas. r1 and r2 from stage 2 on 3p's stage-1 labels, one shared definition pass, output in `~/organum-data/mat-read-3/3q`. All rows: [results3q_tables.md](results3q_tables.md); step 3: [step3_3q.md](step3_3q.md); "different" records: [judge3q_list.md](judge3q_list.md); wrong and unchecked units: [units3q_list.md](units3q_list.md).

## Answer

**No. With units carried from the headers, LaTeX input does not beat 3l on 2104.10991.** 3q keeps 109 / 96 numbers against 3l's 193 / 148.

- **The band-gap table states no unit, so the new rule dropped all of it:** 71 numbers per read ended "no unit stated". 3l kept 57 / 49 of them, with eV. Outside that table 3q still keeps less: 109 / 96 against 136 / 99.
- **The main source of "different" is now the captions' reference [80].** "The values are taken from reference [80]" is read as the reference the error is measured against. It is mentioned in 17 of 38 "different" reasons in r1 and 34 of 51 in r2.
- **The unit check still stops correct records** (12 / 7): the library's eV/atom is counted per mole, and the MARE row of Table I states no unit, so it gets the caption's mHa.

| r1 / r2 | 3l | 3p | 3p rescored | 3q |
|---|---|---|---|---|
| Kept | 193 / 148 | 126 / 115 | 153 / 151 | 109 / 96 |
| Kept outside the band-gap table | 136 / 99 | 85 / 74 | 112 / 110 | 109 / 96 |
| Failed check | 43 / 87 | 99 / 118 | 72 / 82 | 50 / 58 |
| Correct unit, stopped by the unit check alone | 6 / 5 | 41 / 47 | 14 / 14 | 12 / 7 |
| No unit stated | 0 / 0 | 0 / 0 | 0 / 0 | 77 / 79 |
| Records written | 232 / 227 | 222 / 230 | 222 / 230 | 159 / 154 |
| Judged different | 31 / 79 | 58 / 68 | 58 / 68 | 38 / 51 |
| ... share of records written | 13% / 35% | 26% / 30% | 26% / 30% | 24% / 33% |
| ... unit | 0 / 0 | 30 / 30 | 30 / 30 | 0 / 0 |
| ... subject | 13 / 42 | 22 / 1 | 22 / 1 | 9 / 11 |
| ... property | 3 / 13 | 6 / 22 | 6 / 22 | 7 / 3 |
| ... method | 14 / 23 | 0 / 15 | 0 / 15 | 22 / 37 |
| ... value/digits | 1 / 1 | 0 / 0 | 0 / 0 | 0 / 0 |
| Wrong-unit records among kept | 5 / 3 | 0 / 3 | 0 / 6 | 0 / 6 |
| Dimensionless records written | 7 / 7 | 33 / 32 | 33 / 32 | 0 / 0 |
| Choice (Jaccard over kept) | 0.65 | 0.77 | 0.76 | 0.74 |
| Translation | 40% (50 of 125) | 58% (59 of 102) | 64% (83 of 129) | 53% (46 of 87) |
| Imputed $, reads | 2.55 | 2.48 | 0 | 1.76 |
| Imputed $, shared calls | 19.98 (2 papers) | 2.39 (2 papers) | 0 | 0.76 |

"Wrong-unit" compares each kept record's unit with the unit I read for its table and row. The classes of "different" are my reading.

| Prediction | Result |
|---|---|
| 3p rescored is near 3l on kept | r2 yes (151 against 148), r1 no (153 against 193) |
| 3q beats 3l on kept | No: 109 / 96 against 193 / 148 |
| 3q beats 3l on different | Not clearly: fewer in total (89 against 110) from far fewer records; the share is higher in r1, about equal in r2 |
| 3q keeps 3p's higher agreement | Mostly: choice 0.74 (3p 0.77, 3l 0.65), translation 53% (3p 58%, 3l 40%) |

## Step 3: what stage 2 saw for the band gaps

**No "eV" or other unit appears in the item text of any of the 16 rows.** The LaTeX table (MGGACcor.tex, lines 703-762) has none either, in its caption, header, rows or notes. The same prompt's methods section says eV twice and its unit-word list names eV; the running text near the table writes "E_g<6 eV" (line 683), which stage 2 did not see.

## The six wrong units

All are r2's Table II surface and adsorption rows. The paper swaps their row labels (the caption says J/m² for surface energies and eV for adsorption; the rows say the reverse). The row label comes first under step 1, so the reader follows the paper's slip, and the judge passed it.

## A correction to the 3p report

3p's report said 41 and 9 kept band-gap records had the wrong unit. **That was wrong.** Stage 2 had chosen "1" for them, but the record writer replaced it with eV. The records kept are correct; the 30 per read where "1" stood were all judged different.

## Choices where the spec was silent

- The "unit:" part is on the stage-2 and stage-4 item lines; stage 1 was not rerun.
- A bare "Dimensionless" from stage 2 is read as the pure-number word.
- A parenthesis such as "(Ec/N in mHa)" is read as mHa; a bare number such as "(111)" is not a unit.
- The new P2D sentence also applies to PDF input, which was not run. The PDF path's unit check is unchanged.
- The rule also dropped true pure numbers that the text does not call a ratio or count (0.030, 1.174, 1): 3 and 2 per read.
