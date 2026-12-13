# MAT-READ-4b2: the saved 4b reads judged, with words shown by name

The judge ran on the four saved 4b reads: 66 calls, $2.34 imputed. No other stage was rerun.

**Read the comparisons with this in mind.** 4a and 3l were judged with the old display, where a word without fields printed as `⟨⟩`. So a change in "method" verdicts is partly the display, not the reader. 3l is also older than the 3q to 4a changes. Classes are my reading (classes3l.json, classes4a.json, classes4b.json).

## 2104.10991 (r1 / r2)

| | 4a | 4b |
|---|---|---|
| Records written | 222 / 150 | 228 / 220 |
| Kept | 164 / 115 | 167 / 142 |
| ... in the band-gap table | 71 / 0 | 71 / 15 |
| Judged different | 58 / 35 | 58 / 75 |
| ... property | 22 / 28 | 45 / 12 |
| ... conditions | 0 / 0 | 0 / 46 |
| ... method | 32 / 4 | 3 / 4 |
| ... obs kind | 0 / 0 | 10 / 13 |
| ... subject | 4 / 3 | 0 / 0 |
| ... value, unit, other | 0 / 0 | 0 / 0 |
| Ranges and bounds judged right | none written | none written |
| Choice | 0.35 | 0.44 |
| Translation | 51 of 73 (70%) | 68 of 95 (72%) |
| Imputed $, two reads, stages 2-6 | 2.67 | 3.04 |
| Imputed $, shared calls | 0.64 | 3.78 (both papers) |

## 2103.17110 (r1 / r2)

| | 3l | 4b |
|---|---|---|
| Records written | 119 / 121 | 104 / 116 |
| Kept | 60 / 80 | 46 / 71 |
| Judged different | 59 / 42 | 56 / 45 |
| ... value/digits | 37 / 26 | 16 / 15 |
| ... unit | 0 / 0 | 18 / 0 |
| ... subject | 3 / 3 | 0 / 1 |
| ... property | 12 / 11 | 3 / 0 |
| ... conditions | 6 / 2 | 1 / 2 |
| ... method | 1 / 0 | 7 / 4 |
| ... obs kind | 0 / 0 | 0 / 0 |
| ... other (source citation) | 0 / 0 | 11 / 23 |
| Ranges and bounds judged right | none written | 3 of 3 / 7 of 8 |
| Choice | 0.56 | 0.31 |
| Translation | 31 of 46 (67%) | 22 of 27 (81%) |
| Imputed $, two reads, stages 2-6 | 4.01 | 3.30 |
| Imputed $, shared calls | 19.98 (older prompts) | 3.78 (both papers) |

## Step 4: how often the three block samples disagreed

| Field | 2104 r1 | 2104 r2 | 2103 r1 | 2103 r2 | all |
|---|---|---|---|---|---|
| method | 12/13 | 10/12 | 33/35 | 28/36 | 86% |
| conditions | 10/13 | 11/12 | 22/35 | 23/36 | 69% |
| source | 4/13 | 6/12 | 27/35 | 22/36 | 61% |
| unit | 4/13 | 7/12 | 15/35 | 14/36 | 42% |
| number of sub-blocks | 2/13 | 5/12 | 16/35 | 7/36 | 31% |
| obtained | 0/13 | 5/12 | 8/35 | 9/36 | 23% |
| row/column meaning | 3/13 | 4/12 | 2/35 | 0/36 | 9% |
| any of these | 12/13 | 12/12 | 35/35 | 32/36 | 95% |

A field "disagrees" when the three samples do not hold the same set of values over their sub-blocks. Values are compared as strings.

## Findings

**Block-level flips remain.** One block decision still goes wrong for many numbers at once, and differently in each read:

- **2104.10991 r2, band-gap table:** the block's conditions said "no correction", against the caption's spin-orbit corrections. 46 verdicts; the table keeps 15 of 71.
- **2104.10991 r1, benchmark table:** one "reaction energy" property for sets that measure other things (most of the 45).
- **2103.17110, source:** the block's citation was put on numbers that cite something else (11 / 23).
- **2103.17110 r1, one table:** the block unit was a new word, `W3c.MixedUnitsTable`, applied to 19 numbers in different units (16 of the 18 unit verdicts).

**The display change did its job** for the words it hid: the MGGAC column's method verdicts are gone.

**It made one new artefact.** A slot with no word now prints as `PUnit`, and the restatement read `method PUnit` as a method (3 verdicts, 2103.17110 r1). It should print as "none"; I have not changed it, since that means judging again.

**Three lower numbers on 2103.17110** (records written, kept, choice 0.31) are not explained by this round.

## Predictions

| Prediction | Result |
|---|---|
| Method verdicts on 2104.10991 fall to a few | Holds (32 / 4 to 3 / 4), mainly through the display |
| Translation stays near 60% | Does not hold: 72% on 2104.10991, 81% on 2103.17110 |

On 4b's earlier prediction: both reads do not keep the band-gap table (71 / 15).

`report3d.py` output is in results4b2_report3d.md. It compares against 3c, not against 4a or 3l.

Session's own tokens this round: about $1.0 (Sonnet), beside the $2.34 of calls.
