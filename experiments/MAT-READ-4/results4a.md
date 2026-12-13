# MAT-READ-4a: block decisions, and values that can be ranges or bounds (subscription)

Written for: Thomas. 2104.10991, r1 and r2 from stage 2 on 3p's stage-1 labels, one shared definition pass, output in `~/organum-data/mat-read-3/4a`. Full table: [results4a_tables.md](results4a_tables.md); "different" records: [judge4a_list.md](judge4a_list.md); [results4a_report3d.md](results4a_report3d.md).

## Answer

**Not shown.** "Failed check" and "different" fell, but kept did not rise reliably, translation stayed under 75% and the two reads agree much less.

| r1 / r2 | 3p rescored | 4a |
|---|---|---|
| Kept | 153 / 151 | 164 / 115 |
| ... in the band-gap table | 41 / 41 | 71 / 0 |
| ... outside it | 112 / 110 | 93 / 115 |
| Failed check | 72 / 82 | 58 / 35 |
| Judged different | 58 / 68 | 58 / 35 |
| ... unit | 30 / 30 | 0 / 0 |
| ... subject | 22 / 1 | 4 / 3 |
| ... property | 6 / 22 | 22 / 28 |
| ... method | 0 / 15 | 32 / 4 |
| ... other classes | 0 / 0 | 0 / 0 |
| Wrong-unit records among kept | 0 / 6 | 4 / 6 |
| Ranges / bounds written | 0 / 0 | 0 / 0 |
| Choice (Jaccard over kept numbers) | 0.76 | 0.35 |
| Translation | 83 of 129 (64%) | 51 of 73 (70%) |
| Imputed $, the two reads, corrected price | 3.93 | 2.67 |
| Imputed $, shared calls | 2.39 (served 2 papers) | 0.64 |

The classes are my reading. 4a also has the eV/atom fix, which the 3p rescoring did not. All wrong units are the paper's two swapped rows.

- **The band-gap table decides kept.** r1 took eV from the paper's text and kept all 71. r2 called the same table "unstated" and dropped all 71. Leaving that table out, the reads agree at about 0.53 (3p: not computed).
- **A block's shared method hid a column's own method (r1, 32 records).** The block said "meta-GGA functional" and the MGGAC column gave nothing different, so the record lost "MGGAC".
  - *Correction (4b): this cause is wrong. The records carried `W3c.MGGACFunctional`; its value prints as `method ⟨⟩`, so the restatement never saw the name. See results4b.md, finding 1.*
- **One property word covered unlike test sets (r2, 25 records).** Barrier heights and non-covalent interactions were written as reaction-energy errors.
- **The reference-80 error is gone.** No verdict is about "[80]" read as a value or as the error's reference. r2 marked the SCAN and MGGAC columns of the last table as copied from reference 80.
- **Ranges and bounds had nothing to act on.** A code search before the run found none among this paper's numbers; inequalities appear only in the method text. The code and a Lean check cover all four forms, but no paper has tested them.

| Prediction | Result |
|---|---|
| Method and subject verdicts fall sharply | Subject yes (23 to 7 over both reads); method no (15 to 36) |
| Translation above 75% | No: 70% |
| Kept above 3p rescored | r1 yes, r2 no |

## Prices (step 2)

`llm.py` now charges Haiku 5.5 $0.50 / $2.50 per MTok on a call over 100k tokens. I scaled cache writes and reads by the same factor of five. Earlier rounds, from their token logs ([reprice.md](reprice.md)):

| round | what it ran | old $ | corrected $ |
|---|---|---|---|
| 3l | 2 papers x 2 reads | 24.48 | 28.16 |
| 3m | stage 2 only, 24 samples | 4.87 | 24.36 |
| 3p | 2 papers x 2 reads, with stage 1 | 6.94 | 10.35 |
| 3q | 1 paper x 2 reads | 2.51 | 3.99 |
| 3r | 1 paper x 2 reads | 2.12 | 2.12 |

Except for 3r, the logs hold sums per stage, so the rate is chosen from the average call size.

In 4a, stage 2 is $1.35 and the judge $1.10 of $3.31. The whole index is back, so stage-2 calls are billed at the higher rate again.

## Ning split (step 1)

200 papers listed in [ning_list.tsv](ning_list.tsv), none in our corpus ([ning_split.md](ning_split.md)). **The dev draw of 5 with gaps and 5 without is not made.** Which papers have gaps is only in the hand-labelled files, and no gold file has been opened.

## Choices made where the brief was silent

- `Obs` has a new field `extent` (exact, range, below, above) with the default exact, so existing records still build. For a range, `value` is the lower end.
- The upper end of a range ends as "end of range of record" and counts as kept.
- A call takes whole blocks, up to 60 numbers; the 71-number table went alone. The reply limit was raised to 64,000 tokens.
- A record's source stays the paper read. A cited source shows as kind "copy" and in the restatement.
- Code sets the record's kind from the block's "obtained". The judge's prompts are unchanged.
- "Unit from the text" relies on what stage 2 already sees: the block and the methods section.
- eV/atom is fixed in the unit check, not in the library's unit.

## Cost of this round

| | imputed $ |
|---|---|
| Model calls of step 6 | 3.31 |
| This session since the brief, up to the report (Sonnet: 56 input, 91k cache write, 7.38M cache read, 49k output) | about 1.45 |

The session figure is higher than a fresh session's would be, because this round ran in 3r's session. Tests: all pass (82).
