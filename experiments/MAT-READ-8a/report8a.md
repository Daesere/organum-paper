# MAT-READ-8a: load-bearing scope (A, B), second reader (C), cheaper judge (D) on the two MAT-READ-6 papers

2026-12-15. Subscription route (`claude -p`), API $0. Baseline: MAT-READ-6a/6c on 2104.10991 and 2103.17110 (the 10 dev papers of 7a were not the baseline; no 6 outputs exist for them). Scripts: build8a.py, run8a.py, judge8a.py. Data: `~/organum-data/mat-read-8a/`. Stop rule: $12 imputed over all arms. **Imputed total $11.865** (A $11.567, D $0.298).

## Table

| | A: Opus, abstract + conclusion claims | B: Sonnet, same | C: second reader | D: Haiku judge vs Sonnet judge (on A) | Baseline 6a (Opus, 9 sections) |
|---|---|---|---|---|---|
| Ran | yes, both papers | **no** (ceiling) | **no** (no DeepSeek/Qwen/Kimina key set) | yes, 10 of A's 219 records | |
| Subscription turns | 2 (1 per paper, 0 repairs); 104.8k output tokens, 1.18M cache-write tokens | 0 | 0 | 20 (10 Sonnet, 10 Haiku); 28.7k output tokens | 11 calls |
| API dollars | $0 | $0 | $0 | $0 | $0 |
| Imputed | $11.567 (P1 $6.02, P2 $5.54; both cold-cache) | | | $0.298 | $16.93 (P1 $9.32, P2 $7.61) |
| Records | 141 + 78 = 219 | | | | 448 |
| Compile, first try | 2 of 2 | | | | 7 of 9 (2 repaired) |
| `sorry`/`axiom` | none | | | | none |
| Value digits in quote (numeric tokens) | P1 137/141, P2 73/78 | | | | 436/448 (6a check) |
| Judge-faithful fields (Sonnet judge) | 50 of 70 fields; 3 of 10 records fully right | | | Haiku: 55 of 70; 2 of 10 records | 6c: core fields 93% (not comparable: other sample) |
| D agreement with current judge | | | | 63 of 70 fields (90%); 5 of 10 records identical on all 7 | |
| Claims | P1 10 claim props (4 disproved); P2 8 | | | | |

D, where they differ (7 fields): Haiku said "right" where Sonnet said "wrong" in 6 and "wrong" where Sonnet said "right" in 1. Of the 6, Sonnet's reasons are specific and look correct on reading: a percentage recorded as eV (surfMaeMG_B), a temperature (4 K) not in the quote, a method not in the passage. Haiku misses them. On this sample Haiku is more lenient and not a substitute; n=10 records is small and the Sonnet verdicts are not independently checked. The alteration (planted-error) test was not run on either judge, so Haiku's catch rate is unmeasured (Sonnet's 6c result: 40/40).

## Claims found against the baseline's load-bearing claims

I read each paper's abstract and conclusion and listed the claims by hand (my reading; P2 matched by claim names and doc strings, not by reading each proof).

| Paper | Load-bearing claims | Baseline 6a has | A has | A misses |
|---|---|---|---|---|
| 2104.10991 | 6: exact conditions met; smooth density; corrects MGGAC correlation underestimation; band gaps improved; solids structural/energetic improved; thermochemistry/polymorphs | 5 (the exact-condition props from §2, not the abstract's wording; no "smooth") | 4 (correlation, band gap MAE/MARE and bulk TMDC, solids structural/energetic, thermochemistry) | exact conditions; smooth density (baseline also misses the second) |
| 2103.17110 | 8: interlayer discovery; valley phase control; reduced mass/radius/binding energy; bright/dark/trion species; spin-valley insights; heterostructure effects; puzzles solved; scope for research | 2 (parameter determination, species) from the 3 sections read; it never read the abstract or conclusion | 8 | none |

A also disproves 4 of its P1 claims (MARE reading of the band-gap claim, every-case TMDC, all-energetics, thermochemistry against MGGAC), which are the abstract's claims read more strongly than the numbers allow. Value strings fail the exact-substring test in 49 of 78 P2 records, mostly because the reader added a minus sign to g factors (the quote says "close to 4"); a sign inferred, not quoted.

## Cost per paper, and 73 papers

Measured: 8a's A cost $5.5-6.0 a paper because each call wrote the ~600k-token library cache fresh (P2 did not read P1's cache: the library sits in the system block with the paper, as in 6a). 7a puts the paper in its own cache block, so the library is read from cache.

| | Per paper | 73 papers | Basis |
|---|---|---|---|
| A, as run (cold) | $5.78 | $422 | measured |
| A, warm library (7a layout) | ~$1.65 (P1 ~$1.8, P2 ~$1.5) | ~$120 | estimate: output tokens at the 6a warm rate (~$23 per million) + paper cache write (~$0.3-0.45) + ~$0.1 library read |
| B, warm | ~$1.0 | ~$73 | estimate only: A x 0.6 by price ratio; B not run; 6b's Sonnet reads were less accurate |
| D, Haiku judge | $0.0028 a record (Sonnet $0.030) | per 219 records: $0.6 vs $6.6 | measured, 10 records |
| 6a baseline, warm, sections only | P1 $3.95, P2 $2.72 | ~$243 at mean $3.33 | 6a total less its cold call; covers sections, not whole papers |
| 7a layer 0 (library, one time) | | $116.03 | 146 calls, 3.43M output tokens, 125 sections of the 12 sources |
| 7a layer 1, left read | $3.6 mean over the 5 papers with saved left reads (range $2.04-8.10; counts may be incomplete) | ~$263 | $18.03 for those 5 |
| 7a layer 1, right read | ~$1.5 (5 papers, partial) | ~$110 | $7.55; layer 1 total so far $25.58 matches the log |
| 7a layer 1, left + right | ~$5.1 | ~$373 | sum |

Library carry-over assumed: none of layer 0 repeats, and every paper after the first reads the library from cache. The 7a figures are from an unfinished run (stopped by a usage limit), so they are floors if later sections are longer.

## Not done, and why

- **B**: after A, $0.43 of the $12 was left; B costs about $3-4 even warm and $4-5 cold. Not run.
- **C**: no key for DeepSeek, Qwen, Kimina or OpenRouter. No equivalence proofs attempted, so no success rate.
- **Weekly-usage share**: not logged by the CLI. I used dollars. A alone was $11.57.
- **Alteration test and judge faithfulness at scale**: not run (judge calls).
- The session's own token use is not visible to me; the figures above are of the calls it made.
