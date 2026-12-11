## MAT-READ-3: S-new (fixed candidates, 3-run majority, per-layer definitions, Sonnet judge with context) vs A0 and MAT-READ-2's S

Reference: the 835 candidates of step a (sentences and table cells holding a number with a unit) with their 1319 values, 20 papers. Coverage is per value. MAT-READ-2's S and A0 are measured against the same reference from their saved results (rows marked 'on the new reference'), and its own published numbers are given beside them (different reference: sentences and rows from S and A1 stage 1). Counts are means of r1 and r2 unless noted.

| Measure | S-new | A0 | S (MAT-READ-2), on the new reference | A0 (MAT-READ-2), on the new reference |
|---|---|---|---|---|
| Papers done (r1/r2) | 20/20 | 20/20 | 20/20 | 20/20 |
| Candidates in the reference (values) | 835 (1319) | 835 (1319) | 835 (1319) | 835 (1319) |
| Ledger items (A0: records + Not-fitting lines) | 924 | 576 | 2910 | 640 |
| Records | 137 | 394 | 832 | 443 |
| Claim proveds | 0.0 | n/a | 37.5 | n/a |
| Claim disproveds | 0.5 | n/a | 12.5 | n/a |
| Claim opens | 0.0 | n/a | 22.5 | n/a |
| Reason: duplicate of item | 80.0 | - | 66.0 | - |
| Reason: failed check | 60.5 | - | 338.0 | - |
| Reason: figure only | 12.0 | - | 23.0 | - |
| Reason: no compile after 3 rounds | 33.5 | - | 35.5 | - |
| Reason: no majority | 9.0 | - | 0.0 | - |
| Reason: no value stated | 17.5 | - | 440.0 | - |
| Reason: out of scope | 441.5 | - | 950.0 | - |
| Reason: word not definable | 206.0 | - | 649.0 | - |
| Items with no status | 0.0 | n/a | 0.0 | n/a |
| Coverage per value, record or decided claim | 6.3% | 11.9% | 10.3% | 11.8% |
| Coverage per value, by a record | 6.3% | 11.9% | 8.8% | 11.8% |
| Choice agreement r1 vs r2 (Jaccard over candidate ids used) | 0.20 (union 102) | 0.49 (union 159) | 0.35 (union 165) | 0.84 (union 126) |
| Translation agreement on candidates both runs used | 0.55 (of 20) | 0.95 (of 78) | 0.30 (of 37) | 0.81 (of 106) |
| Judge 'different' rate (records) | 101/274 = 36.9% | n/a | 521/1664 = 31.3% | n/a |
| Planted value errors caught (50 records, x1.1) | 50 (stage 6) | 19 (A0 grounding check, on the S-new r1 plants) | 50 (stage 6, MAT-READ-2's plants) | 16 (A0 grounding check, MAT-READ-2's plants) |
| Planted claim errors caught (7 claims; pool 7) | 6 (stage 6) | 0 (A0 grounding check, on the S-new r1 plants) | 15 of 29 (stage 6, MAT-READ-2's plants) | 3 of 29 (A0 grounding check, MAT-READ-2's plants) |
| $ per paper (imputed, mean of r1 and r2; S-new includes the layer) | 0.150 | 0.024 | 0.256 | 0.019 |
| $ total, both runs | 6.00 | 0.96 | 10.24 | 0.77 |

MAT-READ-2's own published numbers (other reference): S choice 0.36, coverage 9.5% (all items), translation 0.34, judge 'different' 521/1,664, 50/50 and 15/29 planted caught, $0.256 per paper; A0 choice 0.80, coverage 3.3%, translation 0.79, 16/50 and 3/29 caught, $0.019 per paper.


### Per-slot agreement, r1 vs r2

Choice per slot: Jaccard (pooled over the candidates both runs used) of the words chosen for the slot: for `value`, the digit signatures of the values written; for the other slots, the identifiers of the slot's type and expression with the run's own namespace removed. Translation per slot: the share of record pairs (same candidate, same value signature, in both runs) whose slot content is identical text (`value`: integer and unit expression; other slots: type and expression for S arms, expression for A0; run namespaces removed).

| Arm | Slot | Choice (words) | Translation (identical) | Record pairs |
|---|---|---|---|---|
| S-new | value | 1.00 | 1.00 | 31 |
| S-new | subject | 0.38 | 0.61 | 31 |
| S-new | property | 0.41 | 0.65 | 31 |
| S-new | conditions | 0.68 | 0.84 | 31 |
| S-new | method | 0.10 | 0.32 | 31 |
| A0 | value | 1.00 | 0.87 | 126 |
| A0 | subject | 0.98 | 0.72 | 126 |
| A0 | property | 0.56 | 0.97 | 126 |
| A0 | conditions | 0.97 | 0.79 | 126 |
| A0 | method | 0.90 | 0.80 | 126 |
| S (MAT-READ-2), on the new reference | value | 0.81 | 0.84 | 50 |
| S (MAT-READ-2), on the new reference | subject | 0.15 | 0.22 | 50 |
| S (MAT-READ-2), on the new reference | property | 0.29 | 0.54 | 50 |
| S (MAT-READ-2), on the new reference | conditions | 0.37 | 0.46 | 50 |
| S (MAT-READ-2), on the new reference | method | 0.22 | 0.28 | 50 |
| A0 (MAT-READ-2), on the new reference | value | 0.98 | 0.90 | 165 |
| A0 (MAT-READ-2), on the new reference | subject | 0.98 | 0.78 | 165 |
| A0 (MAT-READ-2), on the new reference | property | 0.52 | 0.96 | 165 |
| A0 (MAT-READ-2), on the new reference | conditions | 1.00 | 0.88 | 165 |
| A0 (MAT-READ-2), on the new reference | method | 0.90 | 0.83 | 165 |

### S-new stage 1 (3 Haiku runs per candidate, both runs pooled)

Label after majority: {'out of scope': 381, 'data': 889, 'claim': 77, 'both': 178, 'neither': 127, 'no majority': 18}. Candidates labelled unanimously (3 of 3): 1358; by 2 of 3: 294; no majority: 18. Pairwise agreement among the 3 runs: 4368/4999 = 0.87. Votes missing (unparsed or invalid): 6.

Layer r1: 124 proposals -> 100 concepts, 100 compiled, repairs 1, grouping fixes by code 0, layer cost $1.932.
Layer r2: 116 proposals -> 95 concepts, 95 compiled, repairs 2, grouping fixes by code 0, layer cost $1.827.

S-new ledgers that close: 40/40; papers with an error: [].

### Per run

| Arm | Run | Papers | Ledger items | Records | Cost $ |
|---|---|---|---|---|---|
| S-new | r1 | 20 | 923 | 180 | 3.136 |
| S-new | r2 | 20 | 925 | 94 | 2.860 |
| A0 | r1 | 20 | 496 | 302 | 0.513 |
| A0 | r2 | 20 | 657 | 487 | 0.446 |

### Tokens and imputed cost by stage and model

| Arm | Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |
|---|---|---|---|---|---|---|---|---|
| S-new | s1 | claude-haiku-5-5 | 618 | 2472 | 413769 | 1192999 | 1070675 | 0.367 |
| S-new | s2 | claude-haiku-5-5 | 57 | 228 | 741675 | 2279871 | 0 | 0.656 |
| S-new | s3d | claude-sonnet-5-5 | 198 | 792 | 147837 | 839122 | 15178 | 3.579 |
| S-new | s3g | claude-sonnet-5-5 | 2 | 8 | 13076 | 19939 | 0 | 0.181 |
| S-new | s4 | claude-haiku-5-5 | 128 | 3434 | 601522 | 595748 | 216202 | 0.378 |
| S-new | s5 | claude-haiku-5-5 | 47 | 188 | 33898 | 116853 | 14464 | 0.032 |
| S-new | s6 | claude-haiku-5-5 | 25 | 2486 | 26713 | 36407 | 0 | 0.018 |
| S-new | s6 | claude-sonnet-5-5 | 25 | 100 | 25223 | 213572 | 0 | 0.786 |
| A0 | a0 | claude-haiku-5-5 | 62 | 398 | 692204 | 4118741 | 9804244 | 0.959 |
(Stage s3g = concept grouping, s3d = definitions, both in the layer; s6 holds the Haiku restatement and the Sonnet judge.)

Planted-error checks: $0.155 (Haiku restatements and Sonnet judge).

### Sonnet as the stage 4-5 reader, papers 2008.06838, 2102.12215 (same stage 1-3 results and layer as the main run; stages 4-6 rerun)

| Measure | Haiku reader (main run) | Sonnet reader |
|---|---|---|
| Records (mean of r1, r2) | 60.0 | 84.0 |
| Coverage per value | 24.9% | 31.1% |
| Choice agreement r1 vs r2 | 0.25 (union 59) | 0.47 (union 62) |
| Translation agreement | 0.53 (of 15) | 0.97 (of 29) |
| value: choice / translation (pairs) | 1.00 / 1.00 (22) | 1.00 / 1.00 (40) |
| subject: choice / translation (pairs) | 0.52 / 0.82 (22) | 0.04 / 0.00 (40) |
| property: choice / translation (pairs) | 0.31 / 0.55 (22) | 0.87 / 0.90 (40) |
| conditions: choice / translation (pairs) | 1.00 / 1.00 (22) | 0.04 / 0.25 (40) |
| method: choice / translation (pairs) | 0.07 / 0.23 (22) | 0.31 / 0.45 (40) |
| Judge 'different' (records) | 28/120 | 52/168 |

Sonnet-reader run, stages 4-6 only (stage 1-2 tokens of the main run are in the files and left out here):

| Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |
|---|---|---|---|---|---|---|---|
| s4 | claude-sonnet-5-5 | 12 | 48 | 70916 | 72141 | 0 | 0.890 |
| s5 | claude-sonnet-5-5 | 13 | 52 | 10072 | 77341 | 0 | 0.294 |
| s6 | claude-haiku-5-5 | 11 | 487 | 15935 | 21948 | 0 | 0.011 |
| s6 | claude-sonnet-5-5 | 11 | 44 | 14863 | 93269 | 0 | 0.382 |

Ledgers that close (Sonnet reader): 4/4.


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
