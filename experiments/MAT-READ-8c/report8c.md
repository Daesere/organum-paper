# MAT-READ-8c: a retrieved library per paper (two MAT-READ-6 papers)

2026-12-15. Branch mat-read-8c from mat-read-8b (f666bf4). Subscription route, API $0. **Imputed $12.79 of $15** (retrieval step $0.57, A3 $6.12, B2 $2.15, equivalence $0.25, judge $3.70). **OpenRouter $0.16 of $3** (C2). Scripts: retrieve8c.py, sonnet_add8c.py, build8c.py, run8c.py, runC8c.py, equiv8c.py, judge8c.py (check8b.py for sign errors). Data: `~/organum-data/mat-read-8c/`.

## Retrieval

| | P1 (2104.10991) | P2 (2103.17110) |
|---|---|---|
| Library words | 1465 (index 270k characters, definitions 804k; about 489k tokens) | same |
| Code step (name or title phrase in the paper, plus dependency closure) | 128 words; recall of A2's words **21%** (7 of 34) | 171 words; **35%** (9 of 26) |
| After the Sonnet step (index only, abstract and conclusion) | 245 words, +115 added; recall **91%** (31 of 34) | 322 words, +138 added; **92%** (24 of 26) |
| Definitions and index in the prompt, estimated | 96k tokens | 126k tokens |
| Whole system prompt (core, units, words), estimated | 133k tokens | 163k tokens |
| Measured cache write, system and paper | 237k tokens | 215k tokens |
| 8b, whole library | 616k tokens | 567k tokens |

The code step alone fails the 90% bar; the brief's Sonnet step is what gets it over. Missed: P1 `W3b.BandGapDataset` (and its `MemberKind`), `W3c.EVPerAngstromSquared`; P2 `Arora2021.paperSource`, `obs`. "Words A2 used" is an identifier match against the index, so a word A2 wrote itself under a library name counts as used.

## Table

| | A2 (8b) | A3 (Opus, retrieved) | B2 (Sonnet, claim-listing step) | C2 (qwen/qwen-plus) |
|---|---|---|---|---|
| Prompt tokens, P1 / P2 | 616k / 567k (P2 read 508k from P1's cache) | 237k / 215k | 237k / 215k | 160k / 147k (Qwen's count) |
| Imputed $ | 8.21 | 6.12 (+0.57 retrieval, both arms) | 2.15 | 0 |
| OpenRouter $ | 0 | 0 | 0 | 0.163 |
| $ per paper, measured | 4.11 (6.53 cold, 1.69 warm) | 3.06 (3.31, 2.81, both cold) | 1.08 (1.18, 0.97) | 0.08 |
| 73 papers, reading with retrieval/cache | ~$155 | ~$231 | ~$86 | ~$6 |
| 73 papers, with judging the claims' records | ~$243 | ~$333 | ~$116 | |
| Records / claim theorems | 272 / 41 | 241 / 32 | 36 / 12 | 10 / 0 |
| Load-bearing found (8a hand list, P1 6 + P2 8) | 13 of 14 | 11 of 14 (P1 5, P2 6) | about 6 of 14 (P1 4, P2 2) | none |
| Compile, first try | 2 of 2 | 2 of 2 | 2 of 2 | 1 of 2; the one that compiles has no record or claim; P1 failed, repair hit the 30k-token output limit |
| Judged records | 50 (sample, 8b) | 105 (95 claim records + 10) | 36 (34 + 2) | |
| Faithful fields | 331 of 350 (95%) | 699 of 735 (95%); claim records 95% | 226 of 252 (90%); claim records 90% | |
| Fully-right records | 37 of 50 (74%) | 77 of 105 (73%); claim records 71 of 95 (75%) | 16 of 36 (44%) | |
| Sign errors (code) | 1 | 0 | 0 | 0 |
| Disproved claims | 2 | 2 | 0 | |
| Equivalence with A3 | | | 2 pairs of 12 B2 claims, 2 proved, 0 failed | none: C2 states no claim |

## What it shows

1. **A3 against A2.** Faithfulness holds: 95% of fields in both, 73-75% of records fully right in both (different samples). Sign errors stay at 0. Load-bearing claims fall from 13 to 11 of 14: A3 again misses the smooth-density claim, and the spin-valley and research-scope claims of P2. Cost is lower only against A2's cold call ($3.06 against $6.53). Against A2's warm call ($1.69 for P2) it is not: the retrieved library differs by paper, so each paper writes about 130-160k tokens of system prompt to the cache, while the whole library is written once for all papers. At 73 papers the retrieved route is dearer ($231 against $155). The prediction of a much lower cost fails.
2. **B2.** The claim-listing step helps (B's 18 records and 3 of 14 in 8b; now 36 and about 6 of 14, loosely counted) but B2 still finds fewer than half, and its records are less faithful (44% fully right, 16 of 36). It costs a third of A3.
3. **C2.** DeepSeek's own token count of the prompt is 155,699 and 143,457, inside its 163,840 context, but the provider (DeepInfra) refused both requests (max_num_tokens 32,768), and I did not try another provider. Qwen took them. P2: Qwen decided the abstract and conclusion hold no numbers and wrote neither records nor claims. The file compiles because it is empty. P1: 31 errors, and the repair ran out at 30,000 output tokens. Prediction "C2 compiles some" holds only by that empty file.
4. **Equivalence.** Qwen gave nothing to compare, so the second reader is B2. Sonnet paired one claim per paper (band-gap MAE ordering; interlayer g positive), left 35 of A3's claims and 10 of B2's unpaired, and proved both pairs (`constructor; decide +kernel`). That proof decides each side separately. Two true closed statements are provably equivalent, so a proved pair says both are true, not that they say the same. In P2 they do not say the same: A3's claim also holds the signs of the intralayer and interlayer g factors. No pair failed, so there is no divergence point to report beyond the unpaired claims.
5. **Judge.** $0.0267 a record in this round. Judging the claim records for 73 papers is about $88 for A3 and $30 for B2.

## Not done, and why

- Judge samples differ by arm (A2's from 8b: 50 records; A3's and B2's: the records the claims I picked rest on, plus 10 or 2 at random); for A3's P2 the claims cover all 71 records, so the random sample there is empty. Load-bearing claim choices are mine.
- Retrieval recall is measured on A2's words, not on what A3 would have wanted; A3's use of retrieved words was not compared with A2's beyond faithfulness.
- 73-paper projections use measured per-paper costs, with retrieval at $0.1 a paper once the index cache is warm; no layer 0.
- Prompts were not tuned between arms. No planted-error test.
- The session's own token use is not visible to me.
