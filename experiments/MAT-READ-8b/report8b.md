# MAT-READ-8b: cache layout, Sonnet, a general reading rule, an open-model second reader (two MAT-READ-6 papers)

2026-12-15. Branch mat-read-8b from mat-read-8a (d04891a). Subscription route, API $0. **Imputed $13.844 of $20** (A2 $8.214, B $2.977, Sonnet judge $2.653). **OpenRouter $0.862 of $3.** Scripts: build8b.py, run8b.py, runC8b.py, judge8b.py, check8b.py. Data: `~/organum-data/mat-read-8b/`.

Rule added to the tail of every arm's reader prompt: "State each claim only as strongly as the paper's numbers support; copy values with their sign and qualifiers exactly as written ('close to 4' stays approximate)." Nothing else changed from 8a. A (8a) was not re-run; its fields below are from 8a's saved files, checked with the same code.

## Table

| | A (8a) | A2 (Opus + rule + cache) | B (Sonnet + rule + cache) | C (qwen/qwen-plus + rule) |
|---|---|---|---|---|
| Imputed subscription $ | 11.57 | 8.21 | 2.98 | 0 |
| OpenRouter $ | 0 | 0 | 0 | 0.862 (incl. repair calls) |
| $ per paper, measured | 5.78 (cold both) | 4.11 (P1 6.53 cold, P2 1.69 warm) | 1.49 (P1 2.61, P2 0.37) | 0.43 |
| 73 papers, with library cache | ~$129 | ~$155 | ~$35 | ~$31 (nothing usable) |
| Output tokens | 104.8k | 132.3k | 16.4k | 24.3k |
| Records / claim theorems | 219 / 26 | 272 / 41 | 18 / 8 | 30 attempted / 18, none compiled |
| Load-bearing claims found (8a's hand list: P1 6, P2 8) | 12 of 14 (P1 4, P2 8) | 13 of 14 (P1 6, P2 7) | about 3 of 14 (P1 2, P2 1) | none usable |
| Compile, first try | 2 of 2 | 2 of 2 | 2 of 2 | 0 of 2 (repair also failed: P1 47 errors, P2 87) |
| Judge sample (Sonnet judge) | 50 of 219 | 50 of 272 | 18 of 18 | not judgeable |
| Judge-faithful fields | 303 of 350 (87%) | 331 of 350 (95%) | 122 of 126 (97%) | |
| Fully-right records | 27 of 50 (54%) | 37 of 50 (74%) | 14 of 18 (78%) | |
| Disproved claims (type starts with a negation, or `not_`) | 4 | 2 (but 4 "limit" theorems state the same facts as true) | 0 | |
| Sign errors (value has a minus the quote lacks) | 14 | 1 | 0 | |
| Qualifier lost (code check) | 0 | 0 | 2 | |
| Value digits not in quote | 9 | 6 | 6 | |
| Lean equivalence A2 against C | | | | 0 of n: no C statement compiles, so none could be stated |

## Decisions and what they show

1. **Cache layout.** P2 read 507,682 tokens of P1's library cache and wrote only its own paper (59,553). Cost $1.69 against $5.54 in 8a. Same in B (read 507,682, $0.37). Dry check beforehand: both system texts hash identical (sha256 744763c3...). Cache is per model, so Opus and Sonnet each write the library once ($4.8 and $2.2).
2. **Rule.** Sign errors fall from 14 to 1 (the one left: `gBright`). Disproved claims fall from 4 to 2, but A2 does not read the paper more weakly: it writes each limit as a proved theorem ("surface and adsorption not improved", "MARE the other way", "WS2 and WSe2 are exceptions", "TMAE higher than MGGAC"), so the strong claims are never stated to be disproved. A2 also finds P1's exact-condition and smooth-density claims that A missed. One run each, so some of this is variance.
3. **Sonnet.** Prediction wrong. B costs 36% of A2 cold and 22% warm, near the predicted quarter, but is not near A2 in what it finds: 18 records and 8 claims against 272 and 41, about 3 of 14 load-bearing claims against 13. Its records are accurate (97% of fields, 14 of 18 fully right, a small sample) and it stops at 8.7k and 7.7k output tokens. B reads the scope as a few numbers, not as every claim.
4. **Open reader.** deepseek/deepseek-chat has 163,840 tokens of context; the prompt is about 620,000 for Claude's tokenizer. Qwen-plus took it (about 400-430k of its tokens). Qwen wrote 5.5-6.7k tokens a call, none of it compiled, and the repair did not fix it: unknown identifiers (`UnitOf.Dimensionless`, `ObsMethod.pUnit`), parse errors, and `Organum.U.one` where a `Type` is expected. It does not use the library's words. So no equivalence proof could start; the rate is 0, and the reason is the reader, not the prover.
   A note for any later try: two true closed statements are provably equivalent as Props, so a Lean `↔` between claims about different records says little unless both sides are stated over the same record types.
5. **Judge.** Sonnet judge costs $0.023 a record, $1.14 per 50. All records of A2 would cost about $6.3, and judging 73 papers' records (about 136 a paper) about $230, more than reading them.

## Not done

- Judge covers a seeded sample of A and A2 (25 a paper), all of B; the samples differ between arms. Judge-faithful rates for A against A2 are over different records.
- Load-bearing counts for A2, B are my reading of claim names and docs against 8a's hand list; P2 "scope for research" is the one A2 misses (`fieldEvolves` says the field is young). B's counts are loose.
- Projections: warm cost = base ($0.3 to $0.5 Opus, $0.26 to $0.35 Sonnet for cache read and paper write) plus output tokens at the measured rate, plus one library write; only P1's and P2's real calls are measured. 73-paper figures exclude judging and layer 0.
- Prompts were not tuned between arms. No planted-error test was run.
- The session's own token use is not visible to me; the figures are of the calls it made.
