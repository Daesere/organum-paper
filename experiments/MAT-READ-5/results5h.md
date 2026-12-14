# MAT-READ-5h: text about tables, repeated numbers and claims, on the saved 5f reads

Code only, no model calls; no changes to the pipeline. Listings and every sentence: `text5h.md` (from `text5h.py`).
2103.17110 has no LaTeX source and two tables, both badly parsed from the PDF, so it has two rows where three were asked.

## Step 1: what stage 2 and stage 4 received

For a table's numbers, both stages are shown the row, up to 6 rows either side, the header, the first 300 characters of the
caption, and the paper's methods section. **No sentence that refers to a table is part of that.** Where one arrived, it was
because it belonged to another block that shared the call.

### 2104.10991

| | Table II | Table III | Table V |
|---|---|---|---|
| table numbers | 48 | 71 | 51 |
| caption received / written (characters) | 300 / 1044 | 300 / 307 | 236 / 236 |
| sentences referring to the table | 28 | 7 | 11 |
| ... with no data number | 20 | 6 | 11 |
| ... arrived at stage 2 | 2 | 0 | 0 |
| ... arrived at stage 4 | 0 | 4 | 0 |

### 2103.17110

| | Table 1 | Table 2 |
|---|---|---|
| table numbers | 22 | 52 |
| caption received | no | stage 4 only, by sharing a call |
| sentences referring to the table | 7 | 1 |
| ... with no data number | 4 | 1 |
| ... arrived at stage 2 / stage 4 | 0 / 0 | 0 / 0 |

- Table II's cut 744 characters include where the SCAN values, the surface and adsorption values and the LC20, BM20,
  COH20 and SBG31 values come from.
- Footnotes under Tables III and V (what each test set is, how values were computed) are not received; the cells carry
  only the mark, such as "[note a]".
- On 2103.17110 the PDF parser made Table 1 one row with no caption, and left Table 2 as two "sentences" without header
  or caption; its caption went to a block holding one number.
- Of the 34 referring sentences with no data number on 2104.10991 (over the three tables, each sentence once), 10
  became claim items (4 ended proved, 1 open, 4 "no value stated", 1 "word not definable"), 5 were labelled out of
  scope or neither, and 19 were never a candidate. On 2103.17110: none of the 5 became a claim.

## Step 2: repeated and summary numbers

Pairing is my reading: same row and same value. Rounded matches are not counted.

### (i) Prose numbers that repeat a table cell (r1 / r2)

| | 2104.10991 | 2103.17110 |
|---|---|---|
| repeated values | 10 / 10 | 4 / 4 |
| prose number kept | 7 / 10 | 2 / 2 |
| table cell kept | 10 / 10 | 4 / 4 |
| both kept (counted twice) | 7 / 10 | 2 / 2 |
| ... with the same subject and property | 1 / 0 | 0 / 0 |

Nothing marks a pair as the same value: no item ends "duplicate of". The two records usually differ in subject (prose:
the functional; cell: the test set), and in r2 2104.10991 also in property and kind (`ErrorStatistic`, "summary" for
the cell). Losses: 2104.10991 r1's three bulk-modulus prose values ("word not definable"); 2103.17110's reduced mass
0.2, both mentions (failed the unit check).

### (ii) Prose statistics over table values

| paper | statistic | record or loss (r1 and r2) | recomputed |
|---|---|---|---|
| 2104.10991 | none | | |
| 2103.17110 | MoSe2 mass, "up to 70% deviation" | lost: judge said different | no match: 30% and 63% of the calculated 0.27; 23% and 39% of the measured 0.35, 0.44 |
| 2103.17110 | other materials, "10-15%" | lost: word not definable | not possible: the calculated values are not in the paper's tables |

2104.10991's Table II holds statistics over data the paper does not print, so nothing there can be recomputed.

## Step 3: claims

| | 2104 r1 | 2104 r2 | 2103 r1 | 2103 r2 |
|---|---|---|---|---|
| stage-1 claim candidates | 37 | 39 | 60 | 58 |
| reached stage 5 | 37 | 39 | 60 | 58 |
| a Lean statement compiled | 18 | 18 | 14 | 17 |
| ended proved | 5 | 8 | 3 | 5 |
| ended disproved | 0 | 0 | 1 | 2 |
| ended open | 1 | 0 | 1 | 0 |
| failed: judge said different | 12 | 10 | 9 | 10 |
| word not definable | 10 | 11 | 11 | 15 |
| no value stated | 9 | 7 | 31 | 25 |
| out of scope | 0 | 3 | 4 | 1 |

Why the judge failed them (my reading of its reasons):

| | 2104 r1 | 2104 r2 | 2103 r1 | 2103 r2 |
|---|---|---|---|---|
| lost decimal point only | 9 | 6 | 2 | 4 |
| lost decimal point and fused citation | 0 | 0 | 2 | 2 |
| garbled glyph | 0 | 0 | 3 | 1 |
| content | 3 | 4 | 2 | 3 |

- 25 of the 41 failures cite the decimal point. A record stores 0.30 as the integer 30 with its scale in the unit; the
  judge is shown the Lean statement alone, so it reads "30".
- Stage 5 is given the claim sentence without its paragraph, and a list of records holding value, unit, subject,
  property and source unit. **Method and conditions are not in the list.** On 2104.10991, 37 of 37 (r1) and 38 of 39
  (r2) claim sentences name SCAN, MGGAC or rMGGAC; 6 and 8 claims ended proved, disproved or open. I have not shown that
  the missing method causes the "word not definable" and "no value stated" endings.

## How the pipeline handles the three kinds of text

- **(a) Text describing a table without numbers:** it does not reach the table's records. At most it becomes a claim
  item, and more than half of these sentences on 2104.10991 were never a candidate.
- **(b) Summary and repeated numbers:** each is read as a new observation. Repeats are recorded twice and not linked;
  no statistic is recomputed.
- **(c) Claims:** all reach stage 5; 67 of 194 get a compiled statement and 41 of those are failed by the judge, 25 of
  them citing how scaled values are shown.

## Limits and cost

- Prompts were rebuilt by the pipeline's code with the call stubbed; stage 4's repair and widening calls were not.
- "Referring" uses the rules listed in `text5h.md`; a column name alone (SCAN and so on) is not counted.
- Ran in the session that did 5e and 5f, not a new one. No model calls. Session tokens for 5h up to this write-up,
  Sonnet 5.5: 5.28M cache read, 153k cache write, 40k output, about $1.3 imputed.
