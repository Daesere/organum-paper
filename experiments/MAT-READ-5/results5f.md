# MAT-READ-5f: the 519 word proposals, a new unit vote, no definitions cut

Stages 4-6 rerun on 5e's saved stage 2 and words, both papers, r1 and r2. Full tables: `results5f_tables.md`;
report3d output: `results5f_report3d.md`; step 1: `newwords5f.md`.

## Step 1: why 519 proposals against 97

- 427 of the 519 are made by code, not proposed by the model: `propose()` turns each empty slot into a new-word
  request for that number (426 conditions, 1 method). 4d had 21 such requests, so they are 406 of the 422 extra.
- 298 of the 519 fill a slot that 4d left "none": conditions 292, method 3, subject 2, property 1.
- 28 of the 92 requests Sonnet named are a library word or a member of one; `propose()` does not resolve those.
- 40 random proposals (seed 0): 31 duplicates of a library word, 2 more specific, 7 genuinely new.
- The 5e bench scored an empty slot as acceptable; the pipeline turns it into a definition request.

## Steps 2-3

- Unit vote: four unit answers changed over the two papers and two reads. One of them (2104.10991 r1, table 3,
  "unstated" to eV) covers 71 numbers.
- Definitions: the 30,000-character cap is gone; a batch over that length is split, each part with its own numbers'
  words. Stage-4 calls went from 7/9/5/5 to 11/12/21/21 (2104 r1, r2, 2103 r1, r2). The widening pass still caps
  definitions at 24,000.

## 2104.10991 (r1 / r2)

| measure | 4d | 5e | 5f |
|---|---|---|---|
| kept per read | 191 / 184 | 96 / 190 | 149 / 185 |
| compile failures | 2 / 0 | 28 / 0 | 1 / 0 |
| judged different | 38 / 44 | 35 / 39 | 32 / 44 |
| ... value | 0 / 0 | 0 / 0 | 0 / 0 |
| ... subject | 6 / 13 | 0 / 4 | 3 / 4 |
| ... property | 28 / 3 | 18 / 0 | 18 / 2 |
| ... conditions | 2 / 27 | 7 / 18 | 11 / 9 |
| ... method | 0 / 0 | 16 / 17 | 7 / 24 |
| ... obs kind | 5 / 1 | 0 / 1 | 0 / 7 |
| ... source | 2 / 1 | 0 / 1 | 0 / 7 |
| core-field accuracy | 87% / 93% | 87% / 98% | 89% / 97% |
| choice (Jaccard) | 0.69 | 0.48 | 0.59 |
| core agreement | 24% (36 of 153) | 27% (24 of 90) | 21% (25 of 121) |
| strict agreement | 22% (33) | 27% (24) | 11% (13) |
| $ per read, stages 2-6 | 1.57 / 1.51 | 2.73 / 2.94 | 2.89 / 3.03 |

## 2103.17110 (r1 / r2)

| measure | 4d | 5e | 5f |
|---|---|---|---|
| kept per read | 74 / 50 | 68 / 27 | 121 / 124 |
| compile failures | 13 / 29 | 55 / 110 | 0 / 1 |
| judged different | 23 / 49 | 17 / 3 | 25 / 24 |
| ... value | 7 / 9 | 6 / 1 | 12 / 15 |
| ... subject | 4 / 6 | 1 / 1 | 5 / 2 |
| ... property | 4 / 23 | 5 / 0 | 7 / 3 |
| ... conditions | 0 / 3 | 2 / 1 | 2 / 2 |
| ... method | 9 / 1 | 8 / 0 | 1 / 3 |
| ... obs kind | 3 / 0 | 0 / 0 | 2 / 1 |
| ... source | 4 / 22 | 0 / 0 | 0 / 0 |
| core-field accuracy | 85% / 62% | 86% / 93% | 84% / 86% |
| choice (Jaccard) | 0.44 | 0.38 | 0.82 |
| core agreement | 14% (5 of 36) | 88% (23 of 26) | 54% (51 of 95) |
| strict agreement | 6% (2) | 88% (23) | 42% (40) |
| $ per read, stages 2-6 | 1.57 / 1.55 | 3.13 / 2.86 | 3.36 / 3.36 |

No record was judged different on unit, in any arm. 5f's $ per read includes 5e's stage 2.

## Against the predictions

- **Most extra proposals fill slots 4d left empty, many are duplicates or more specific.** Held. 406 of the 422
  extra are empty-slot requests; 298 of all 519 fill a slot 4d left "none"; 33 of the 40 sampled are duplicates or
  more specific.
- **5f recovers most of 5e's compile failures.** Held: 193 to 2.
- **5f recovers the band-gap table.** Partly. Table 3 kept (of 71): r1 0 to 23 (4d 71), r2 62 to 62 (4d 39). The other
  48 in r1 are the computed values: their vote gave one method word, `VaspSolidStateCalculation`, for three
  functionals, and 5e never defined it, so they end "word not definable".
- Of the 212 numbers 4d kept and 5e lost (summed over reads), 116 are back.

## Reading the numbers

- 2103.17110's higher value faults are fused citations and garbled signs ("6.5182", "2287 nm"), in records that now
  compile. More records are also written (86/30 to 140/140).
- 2103.17110 agreement is below 5e's in rate but on 95 numbers, not 26; in count, core went from 23 to 51.
- 2104.10991 strict agreement fell in count too (24 to 13). Method differs in 12 pairs (5e 2) and conditions in 38
  (36); I did not trace the cause further.
- "Judged unclear", counted as right in core accuracy, rose on 2104.10991 from 3/1 to 23/15.

## Choices I made

- The split length is 30,000 characters, the old cap.
- 29 requests that are new in 5f take the other read's saved concept of the same name. 43 had no saved word and
  were left undefined; borrowing the other read's library words for them would have raised agreement artificially.
- Fault classes are my reading of the judge's reasons (`fields5f.json`), by the rules used for 4d and 5e.
- The brief asked for a new session; this ran in the one that did 5e.

## Cost

5f's model calls: about $3.7 imputed (stages 4-6 and widening; widening $0.47 of it). Session tokens for 5f up to
this write-up, Sonnet 5.5: 5.59M cache read, 149k cache write, 41k output, about $1.3.

## For you to decide

1. Whether an empty conditions slot should become a new-word request at all. It is 427 of 5e's 519 proposals.
2. Whether `propose()` should resolve a named member of a library word to that word.
3. Whether one voted method word may cover rows with different functionals (the 48 lost numbers).
4. Whether the split stays the default. Stages 4-6 cost $0.73-0.95 a paper per read, against
   5e's $0.26-0.87 (5e wrote fewer records).
