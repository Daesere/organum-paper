# MAT-READ-3o: are 3l's wrong subjects, methods and values caused by how numbers and tables reach the models? (code only, no model calls)

| | 2104.10991 | 2103.17110 |
|---|---|---|
| Judged "different" | 110 | 101 |
| From prose sentences | 10 | 57 |
| From a table of the paper | 100 | 44 |
| ... reached the models as a cell of a parsed table | 83 | 1 |
| ... reached the models as one long sentence | 17 | 43 |
| Parsed cells: subject matches the row header | 80 | 1 (by reading) |
| ... and method names the column header | 13 | 0 |
| ... the column's functional is in conditions, not method | 46 | 0 |
| ... experiment column, method is a citation number | 21 | 0 (no column header) |
| Parsed cells: subject does not match the row (row is MARE, record names no subject) | 3 | 0 |
| Transposed (subject names the column) | 0 | 0 |

## Answers

- **2104.10991 (subjects and methods): no.** The cells' rows and columns were read correctly: none is transposed, and every cell in a functional column carries that functional (in method or in conditions). The 92 subject and method verdicts are in what the record says about a correctly read cell: a solid-benchmark set word for molecular sets (most of Table VI), a wrong set size, or a citation number in the method slot. The parser's part is small: the monolayer block of Table IV lost its header and caption (7 "property" verdicts: experimental values called Kohn-Sham gaps), and Table III's flattened rows may account for 3 subject verdicts (SBG31 given to the row above it).
- **2103.17110 (values): mostly yes.** Of 61 value/digits verdicts, 37 are numbers that reached the model wrong: 25 citation numbers taken as values (24 from the two tables that arrived as sentences, 1 from a parsed row) and 12 damaged in text (8 glued to citation numbers or garbled, 4 lost a minus sign). The other 24 are one end of a range or a bound recorded as the value: the numbers are right and the reading is what fails. The 18 "property" verdicts on the flattened tables are also the parser's: the caption and column headers are garbled or absent there (radii read as screening lengths or binding energies).
- **"Not a value" (2103.17110):** all 20 sampled marks are right. In the flattened radius table the two reads differ on whether a citation number is a value.

## The prediction

Half right. 2104.10991's "different" records do mostly come from table cells (83 of 110); 2103.17110's do not (1 of 101), though 43 come from tables that arrived as sentences. Stage 4 does see poor labels: the text for a number does not name its column (the model counts cells); Table I's and Table IV's "header" lines are caption text (the real header is among the surrounding rows for Table I and absent for later rows of Table IV); Table VI's header is one cell short and its section rows are missing; the monolayer block and 2103's Table 1 have no header. The models still got row and column right on the parsed cells of 2104.10991.

## Limits

- The split of the 61 value/digits verdicts by cause, the flattened tables, the true column headers and the step 3 and 4 marks are my reading; the code compares names.
- Step 2's cells were chosen to cover each table, not drawn at random. 2103.17110 has one judged-different parsed cell, so its five include a second cell of that row, prose taken as a table, and two flattened-table sentences.

Listings: [tables3o.md](tables3o.md). Code: step1_3o.py, step2_3o.py, step34_3o.py.
