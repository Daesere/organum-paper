
## Reading the table

Written for: Thoma, deciding what the next round changes. No prediction was set for 3b in the brief.

**What moved against S-new (MAT-READ-3), both scored on the 3b reference of 3,259 candidates and 10,775 numbers.**
- Stage-1 labels are stable and are not where the loss is: majority labels agree between r1 and r2 on 0.91 of 3,259 candidates (kappa 0.86; S-new 0.93, kappa 0.88). Record-level choice agreement is 0.30 (S-new 0.22; union 153 against 99 candidates). The gap between the two is the downstream loss.
- Ledger loss per stage (mean per run, 3,391 items): 2,092 end at stage 1 (out of scope, neither, no majority), 0 at stage 2 (it no longer ends items), 652 at stage 4, 426 claims at stage 5, 116 at stage 6; 105 are kept (records and decided claims). S-new, per run: 263 / 0 / 441 / 122 / 34 and 64 kept of 924.
- Coverage per number is 1.7% (S-new 0.8%). The reference now holds every number, so most of it is section, equation, citation and setting numbers that no reader should write as a record.
- Translation agreement is 0.89 on 45 shared candidates (S-new 0.50 on 22). Counts are small. Per slot, 3b agrees on value (0.96 / 0.98) and property choice (0.68), and poorly on conditions (0.14 / 0.08) and method (0.10 / 0.12): the frozen layer holds few conditions and method words, so the readers leave those slots to `PUnit` or invent expressions that differ between runs.
- The judge calls 37.0% of 3b records "different" (S-new 36.9%).
- Cost: $0.136 per paper-read without the layer, $0.289 per paper with the shared layer ($5.17) and build pass ($0.97) counted once over both reads; S-new $0.056 and $0.150.

**Opus on the judge (40 of 200 "different" records, seed 0).** 33 wrong record, 5 strict judge, 2 unclear. So the judge is mostly right and the record writer is wrong. 19 of the 33 are units: kcal/mol written as kJ/mol (7) or as dimensionless (4), meV written as 10^-22 J, which is not a meV (6), a count "2.65 million" written as 2.65, a unit written as kg/s^2 for eV/Å^2. The others are an upper end of a range recorded as a value (3), a bound recorded as a value, a value attached to the wrong material or condition, and a missing subject. The five "strict judge" cases are restatement wording (a mean, the word "over", "DFT" not in the text). One line per record is in the table above.

**Sonnet as the stage 4-5 reader, 5 papers read twice (2008.08781, 2012.09314, 2012.10778, 2103.17110, 2104.10991).** Records 100 against 86.5, choice agreement 0.47 against 0.11, translation 0.97 on 38 shared candidates against 0.25 on 4, judge "different" 39/200 against 91/173, kept items 65.5 against 28.5. Every slot agrees better under Sonnet (subject 0.99 / 0.85, property 0.83 / 0.79, conditions 0.74 / 0.58, method 0.79 / 0.70). The Haiku figures for these 5 papers rest on very small counts (5 record pairs). Cost of Sonnet stages 4-6 for the 10 paper-reads: $7.28, about $0.73 a paper-read; Haiku stages 4-6 averaged about $0.09 a paper-read over all 40.

**Frozen layer.** The shared layer (305 proposals, 244 concepts, all compiled, 14 repairs, probe passed, 244 file hashes checked before every read) is built from the build pass's stage 2. In the reads stage 2 may not add words: 1,796 slot words (over both reads) were set to "none" because no index word fit, and 659 items per run end as "word not definable". Freezing removes the layer-to-layer variance of MAT-READ-3 (per-slot agreement is no longer capped by different new-word names), at the price of those unresolved slots.

## Decisions made in code (not named in the brief)

- Broad candidates: every sentence or figure caption with a number (a digit string, not part of a word) or a comparison (larger, smaller, higher, lower, greater, less, fewer, exceed, outperform, better, worse, than, versus, vs, similar to, same as, comparable, ordering, rank, or one of < > ≤ ≥); every numeric table cell outside a table's header row, first column included. A comparison sentence with no number has no values and counts for candidate coverage only.
- Stage 2 not a gate: its status is kept in a note and set to "ok"; it still chooses words, and a later stage decides. Stage 2 in the reads gets the library index with the layer and the rule "no new word; give 'none' when no index word fits".
- Build pass: stages 1 and 2 on all 20 papers with the broad rule and new words allowed, then one Sonnet grouping call and one Sonnet definition call per concept (as MAT-READ-3, helpers inside the concept's namespace), then the probe and a sha256 per file. The two reads (r1, r2) are full independent readings (their own stage 1 with 3 votes, stage 2, 4, 5, 6) on the frozen layer.
- The Sonnet comparison reuses each read's own stage 1-2 results and reruns stages 4-6 with Sonnet as the stage 4-5 reader. The 5 papers: seed 0 among the 19 papers with at least 5 data items in both Haiku reads.
- Opus: 40 of the 200 records the Sonnet judge called "different" in the two reads, seed 0, 10 records per call; Opus sees the sentence with its paragraph or table, the record's fields, the restatement and the judge's reason. Price from platform.claude.com/docs/en/about-claude/pricing, read 2026-12-10: $4 input, $20 output, $5 cache write, $0.20 cache read per MTok.
- S-new is re-scored on the 3b reference from its saved results (its candidates have the same ids). Planted errors were not run in 3b; the row keeps MAT-READ-3's numbers.
- A unit the model gives as a bare string ("eV", "dimensionless") is read as a unit object; one r1 read (2103.09652) failed on it and was rerun from its cached stage 1-2 results ($0.06).

## Cost

Round total $19.17 imputed, under the $20 ceiling: build pass and layer $6.13, read r1 $2.89, read r2 $2.58, Opus $0.29, Sonnet reader $7.28. The guard at $20 never fired. The session's own token use (rule 3) is not visible to the session and is not reported.

## Design questions for Thoma

1. The unit type carries powers of ten only, and the unit list has no kcal/mol. Both are visible in 19 of Opus's 33 wrong records (kcal/mol as kJ/mol or dimensionless; meV as 10^-22 J). Should the harness add a conversion factor and kcal/mol, or should stage 4 refuse units it cannot write exactly?
2. The reference now counts every number. Should coverage be taken against the numbers a stage-1 majority calls data or both instead, so that section and citation numbers do not dilute it?
3. A frozen layer set 1,796 slot words to "none". Is a layer built from one build pass enough, or should the build pass see more than the stage-2 proposals (for example the conditions and method words of the 12 defining sources)? The brief forbids hand-written words, so this stays a question.
4. Sonnet at stages 4-5 is better on every slot and cuts judge "different" from 53% to 20% on 5 papers, at about eight times the cost of Haiku per paper-read. Is a 20-paper run wanted?
5. The 39 captions without a parsed table and 19 table-like sentences are logged per paper above but not repaired. Should the parser be fixed before the next round?
6. The Sonnet judge is mostly right (Opus: 33 of 40 wrong records). Should the judge be kept as the gate and effort go to the record writer, or should records the judge calls "different" go back to stage 4 once with the judge's reason?
