# MAT-READ-3p: LaTeX source instead of PDF text (subscription)

Written for: Thomas. Both papers, r1 and r2, from stage 1, one shared definition pass, output in `~/organum-data/mat-read-3/3p`. Full tables: [results3p_tables.md](results3p_tables.md), [results3p_report3d.md](results3p_report3d.md); step 4 listings: [step4_3p.md](step4_3p.md); 3p's "different" records: [judge3p_list.md](judge3p_list.md).

## Answer

**No on 2104.10991 as run; not tested on 2103.17110.**

- **2103.17110 has no LaTeX source.** arXiv serves only a PDF for v1 and v2, so it kept the PDF path. Its input is identical to 3l's; its columns are a rerun, not a test.
- **2104.10991: kept fell (193 / 148 to 126 / 115) and "different" rose (31 / 79 to 58 / 68).** Two things account for much of it, neither of them the reading of the source:
  - **The unit check raises false alarms on LaTeX tables.** It takes the first parenthesised unit in the caption ("J/m²" for Table III, "mHa" for Table I) even where the row states its own. 39 and 45 table records that the judge did not reject failed only for this. Without those flags, kept would be 165 / 160. On the PDF path these tables arrived as sentences, so the check never fired.
  - **Stage 2 gave band gaps the unit "1".** It did so for both the bulk and monolayer blocks of the band-gap table in r1 and the monolayer block in r2; 3l chose eV throughout. The LaTeX caption does not say eV (nor does the PDF's). This gives 60 of the 126 "different" verdicts. *Correction (3q): this said 41 and 9 kept records have the wrong unit. They do not: the record writer replaced stage 2's "1" with eV for those, and every record written with "1" was judged different.*

I changed neither: the unit check is part of 3l's setup, and one run cannot say why stage 2 picked "1".

| Prediction | Result |
|---|---|
| 2103.17110: value and property verdicts fall sharply, kept rises | Not testable: no source |
| 2104.10991: little change | Failed as run: kept down 29%; choice and translation up |

## Step 1: source

- 2104.10991: `arXiv-2104.10991v1.tar.gz`: `MGGACcor.tex` (main), `MGGACcor.bbl`, 9 `.eps` figures. Parsed: 5 tables, 8 figures, 198 references; one one-column list kept as text.
- 2103.17110: a PDF only.

## Step 4: candidate numbers, 3l against 3p (code only; stop check passed)

| | 2104.10991 | 2103.17110 |
|---|---|---|
| Input | LaTeX | PDF |
| Candidates, old / new | 290 / 297 | 423 / 423 |
| ... table cells | 159 / 201 | 47 / 47 |
| Numbers, old / new | 1519 / 453 | 1069 / 1069 |
| Only in the old list | 1068 (824 of them the reference list) | 0 |
| Only in the new list | 2 | 0 |
| Numbers 3l kept, absent from the new list | 0 of 206 | 0 of 90 |
| Citation numbers in the old list (3l's readers said so) | 8 | 91 |
| Citation numbers left in the new list | 0 | 17 (literal "Ref. 146" in the text) |

Numbers are matched by their digits, with multiplicity.

## 3l against 3p, per paper (r1 / r2)

| | 2104.10991 3l | 2104.10991 3p | 2103.17110 3l | 2103.17110 3p |
|---|---|---|---|---|
| Kept | 193 / 148 | 126 / 115 | 60 / 80 | 68 / 87 |
| Judged "different" | 31 / 79 | 58 / 68 | 59 / 42 | 51 / 40 |
| ... value/digits | 1 / 1 | 0 / 0 | 35 / 26 | 21 / 30 |
| ... unit | 0 / 0 | 30 / 30 | 0 / 0 | 6 / 5 |
| ... subject | 13 / 42 | 22 / 1 | 0 / 3 | 3 / 1 |
| ... property | 3 / 13 | 6 / 22 | 20 / 10 | 18 / 1 |
| ... conditions | 0 / 0 | 0 / 0 | 3 / 3 | 1 / 1 |
| ... method | 14 / 23 | 0 / 15 | 1 / 0 | 2 / 1 |
| ... obs kind | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| ... other | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 1 |
| Word not definable | 1 / 6 | 15 / 0 | 1 / 10 | 3 / 6 |
| Choice (Jaccard) | 0.65 | 0.77 | 0.56 | 0.49 |
| Translation | 50 of 125 (40%) | 59 of 102 (58%) | 31 of 46 (67%) | 31 of 46 (67%) |
| Imputed $, stage 1 and reads | 2.55 | 2.55 | 1.94 | 2.00 |

Whole run, imputed: 24.48 in 3l, 6.94 in 3p. The difference is the shared calls (19.98 to 2.39). 3l reused 3c's stage-1 labels, so it has no stage-1 cost.

## What changed on 2104.10991

- **The flattened tables are gone.** Tables I and III arrived as sentences in 3l (17 "different" records) and are now rows with labels.
- **Molecular sets still get an ill-fitting word.** In r1 it was `BandGapDataset` (22 subject verdicts), where 3l used `SolidBenchmarkSet`.
- **Citation markers are still read as reference values.** "The 'reference value of 80' is a misread citation" accounts for 14 of r2's method verdicts.

## Differences from 3l besides the input

- The definer saw the 40 nearest index lines (the default since 3m), not the whole index.
- Stage 1 was run afresh with the same prompt.
- 2103.17110's columns show how much these and resampling move the numbers with the input fixed: "different" 101 to 91, kept 140 to 155.

## Choices I made where the brief was silent

- Table footnotes stay as sentences after their table, as on the PDF path. A row that only titles a group prefixes the labels under it.
- The judge is shown what it was shown before (the row, header and caption); only stages 1, 2 and 4 name the cell.
- The classes are my reading. 3l's and 3p's were read in different rounds, so moves between value, unit and property on 2103.17110 may partly be my convention.

Code: `harness/organum_harness/latexparse.py` (tests in `harness/tests/test_latexparse.py`), run3p.py, step4_3p.py, report3p.py.
