
## Reading the table

**Prediction against result.** (1) S-new has higher choice agreement than MAT-READ-2's S: **not supported** (0.20 against 0.35 on the same reference; published 0.36); A0 stays far higher (0.49 here, 0.84 for MAT-READ-2's A0 runs). (2) Higher coverage: **not supported** (6.3% of the 1,319 values against 10.3% for MAT-READ-2's S on the same reference; A0 11.9%). (3) Ledger closed: **held** (40/40, 0 items without a status, no run with an error). (4) Lower judge "different" rate: **not supported** (36.9% against 31.3%; the judge is now Sonnet with context, the restatement input is also changed, see below). (5) Costs more per paper: **not supported**: $0.150 against $0.256, because the candidate list cuts the items from 2,910 to 924 per run. Per-paper cost is dominated by the layer's definitions (s3d $3.58 of $6.00).

**What the numbers carry.**
- Run-to-run spread is large: S-new r1 wrote 180 records, r2 94. The two runs define their words in separate layers (separate Sonnet grouping and definition calls), so a new word has a different name and shape in each; the per-slot "words" of S-new are therefore compared with namespaces removed but not renamed across layers. This limits S-new's subject, property and method agreement by construction (0.38, 0.41, 0.10 choice).
- Translation agreement for S-new rests on 20 shared candidates (31 record pairs); for A0 on 78 (126 pairs). Small counts.
- Planted claims: the pool of decided, unflagged S-new r1 claims is 7, so 7 were planted, not 30. Planted records: S-new's 50/50 is by construction (digits copied from the sentence, as in MAT-READ-2); A0's grounding check caught 19/50.
- Stage 1 is stable: 3-run labels agree pairwise 0.87; 1,358 of 1,670 candidate-runs unanimous; 18 with no majority (9 per run). Stage 1 labels 889 data and 178 both, but stage 2 then ends 441 items per run as out of scope and 206 as word not definable; "no majority" is a small share.
- Candidates carry 1,319 values in 835 candidates. Two papers (2103.07957, 2011.10139) have 1 and 8 candidates; the parser finds almost no unit-bearing sentences or tables in them. Claims are candidates only when the sentence holds a number with a unit, which is why S-new has almost no decided claims.
- The Sonnet reader (2008.06838 and 2102.12215, both runs, same stage 1-3 results and layers as the main run; stages 4-6 rerun) wrote more records (84 against 60) with higher choice (0.47 against 0.25) and translation (0.97 against 0.53) agreement and 31.1% against 24.9% coverage. Per slot it agrees better on property (0.87/0.90) and method (0.31/0.45) and worse on subject (0.04/0.00) and conditions (0.04/0.25), where Haiku's records mostly used the empty expression or library words. Two papers only.
- Per-slot scores for A0 show where its high agreement comes from: value 1.00, subject 0.98, conditions 0.97, method 0.90, but property 0.56 choice.

## Decisions made in code (not named in the brief)

- Candidate = a sentence (figure captions included) with a number followed by a unit from a fixed list, or a numeric table cell that has a unit in itself, in its column's header cell or in the table caption (the first column is taken as row labels unless the cell or its header has a unit). Ids: `S12`, `T2r3c2`. Values per candidate are listed by code; coverage is per value; a value is covered by a record with the same digit signature on its candidate, or by a decided, unflagged claim whose statement holds that signature.
- Ledger items are (candidate, kind): "both" gives two items. Label "neither" ends as "out of scope" (the label is kept in the item's notes); no majority ends as "no majority" (new reason, as the brief says).
- Stage 2 also returns a short `what` per item; stage 4 is told that an item lists its code-found values and to write one record per value that is a result about the subject.
- Layer: proposals of the 20 papers (by code, after the S code search and the unknown-name rule) go to one Sonnet grouping call (names and member ids only; slot and dependencies are decided by code from the members); one Sonnet definition call per concept sees all its use sites (up to 80) and the library words they use; compile with up to 3 repairs; one module per concept; a probe file imports all concept modules together before stages 4-5 start. A concept whose definition does not compile makes its items "word not definable".
- A status the model invents in stage 2 or 4 ("revised", "corrected") ends as "failed check" with a note (MAT-READ-2's S raised LedgerError on it).
- Stage 6: the Haiku restatement is kept, the verdict call is Sonnet with the paragraph (5 sentences each side) or the table (6 rows each side), caption and header.
- Sonnet reader: the two papers with the most Haiku records over r1 and r2 (2008.06838, 2102.12215); its stage 4, the stage 4 repair calls and stage 5 run on Sonnet; stage 6 is unchanged.

## Deviations, found during the round

- **First S-new r1/r2 attempt discarded** (about $4.2 with the stop check, not in the tables): two concept modules each declared a type `Carrier`, so every paper's records module failed to import all concept modules and r1 had 0 records everywhere. Fixed by requiring helpers inside the concept's own namespace (checked by code) and by the probe file above; both runs redone from stage 1.
- **Stage 6 restatement input changed** (about $0.7 for the redone r1 stages 4-6): MAT-READ-2's S showed the scaled unit expression (`U.eV (-2)` for two decimals) and the restating model read it as "eV^-2" or "10^-12 m"; that inflated its judge "different" rate and in the first S-new r1 attempt made 133 of 184 records "different". The restatement now gets the value as written and the unit in words. MAT-READ-2's own 31.3% was measured with the old input.
- Judge rates are therefore not comparable between MAT-READ-2's S and S-new in kind; they differ in the judge model, the context and the restatement input.
- The anthropic package was installed for the user (`pip install --user`) because the earlier rounds' environment was not present; runs use `python3 -u`, not `-I`.

## Cost

Tables: S-new $6.00 (both runs, layers included), A0 $0.96, planted-error checks $0.16, Sonnet reader $1.57. Not in the tables: stop check and discarded first attempt about $5.7, discarded r1 stage 4-6 about $0.7, small debugging runs about $0.1. Total about $15.2 imputed, under the $30 ceiling. The session's own token use (rule 3) is not visible to the session and is not reported.

## Design questions for Thoma

1. Should r1 and r2 share one layer? Separate layers make new words differ in name and shape between the runs, which caps agreement on subject, property and method for any layer-based arm.
2. Stage 2 still ends 441 items per run as out of scope after stage 1's label "data" or "both" for 1,067 candidates. Should stage 1's out-of-scope definition be tightened, or stage 2 removed as a gate for labelled data?
3. The judge: with the unit input fixed, 37% of S-new records are still "different". Is that the judge's strictness or the records? A sample read by hand is the only way to say.
4. Sonnet as the stage 4-5 reader raised agreement on 2 papers; is a full 20-paper run wanted, at the stage 4-5 cost of about $0.8 per paper-run on Sonnet against $0.02 on Haiku?
5. Candidates by number-with-unit leave claims about unit-less quantities and tables the parser misses out of the reference. Is that the wanted reference?
6. Leave-one-out library and a no-new-words A0 remain untested (as in MAT-READ-2).
