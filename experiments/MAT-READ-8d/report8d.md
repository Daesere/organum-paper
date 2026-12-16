# MAT-READ-8d: equivalence of two readers' claims stated as predicates (two MAT-READ-6 papers)

2026-12-15. Branch mat-read-8d from mat-read-8c (3d48336). Subscription route. **Imputed $4.35 of $8** (A restatement $0.70, second reader $3.02, equivalence $0.63: strict $0.29, relaxed $0.34). **OpenRouter $0 of $1** (DeepSeek refused before any token). Scripts: restate8d.py, runDS8d.py, runB8d.py, pair8d.py, equiv8d.py (EQ_ARM=EQ2 for the relaxed arm), rule8d.py, lib8d.py. Data: `~/organum-data/mat-read-8d/`.

## Table

| | P1 (2104.10991) | P2 (2103.17110) |
|---|---|---|
| Second reader used | Sonnet, same model family as the restating step (DeepSeek refused) | same |
| Claims, A (A2 restated) / X | 19 / 7 | 17 / 2 |
| Compile | A 2 calls (1 repair), X first try | A first try, X first try |
| Pairs (quote overlap) | 4 | 2 |
| Proved / failed / unpaired, strict arm | 0 / 4 / A 15, X 3 | 0 / 2 / A 15, X 0 |
| Proved / failed, relaxed arm | 0 / 4 (3 translations written, all `sorry`; 1 none) | 0 / 2 (1 translation written, `sorry`; 1 none) |
| Divergence types, relaxed arm | scope 4 | scope 2 |
| Planted check | not run: no proved pair | |
| $ per arm | A 0.49, X 2.66, EQ 0.17+0.20 | A 0.21, X 0.36, EQ 0.12+0.13 |

Total over the two papers: 36 A claims, 9 X claims, 6 pairs, 0 proved, 6 failed, 30 unpaired on A and 3 on X; divergence scope 6 of 6; **planted caught: 0 of 0 runnable (not 0 of 5)**. Prediction "most pairs prove, a few fail on threshold or scope, all 5 plants caught" is wrong: no pair proves.

## Decisions and what they show

1. **A side.** Sonnet restated 19 and 17 claim theorems as `def claimX (b : T) : Prop` plus `claimX_holds`; both files compile with the original proofs. Same records and words; I did not judge by hand that every restatement keeps the meaning.
2. **DeepSeek refused.** OpenRouter, provider order `["DeepSeek"]`, no fallbacks, A2's prompt plus the rule (about 1.35M and 1.28M characters, about 616k tokens, against DeepSeek's 163,840 context): HTTP 404 "No endpoints found", the context-length filter removing one endpoint and the tier filter another. Nothing was generated, $0. Per the brief, Sonnet is the second reader. It shares a model family with the restating step, so agreement between A and X would not count as independent; none occurred. (8c showed that a prompt cut to fit, 155k tokens, goes through other providers.)
3. **The readers state different things.** X (Sonnet, A2's prompt) finds 7 and 2 claims against A's 19 and 17, as B did in 8b (8 and 12 claims). X's P1 claims are single statistics (a MAE for lattice constants, for bulk moduli, for cohesive energy); A states each in full (MAE, MARE and the 20-set MAE for all three, in one claim).
4. **Pairing (code).** 6 pairs by the stated rule (a shared quote, or at least 50% shared tokens). Four are real overlaps (band-gap MAE, solids/cohesive energy, correlation MAE, interlayer g factor); two are not the same claim and the 50% rule admits them: P1 surface/adsorption (A) with lattice-constant MAE (X), P2 milestones (A, a conjunction of 7 claims) with coherence time (X). A's claims over lists of records (vdW gaps, layer gaps, pressures) have no per-record quote in the JSON, so they cannot pair; that is 5 of 15 unpaired A claims in P1 and 1 in P2.
5. **Equivalence.** Strict arm (a translation may not insert a value or a constant): Sonnet wrote no translation for any of the 4 P1 pairs and the 2 P2 pairs ("none": the two readers use different record types, differing in the state/condition tags). Relaxed arm (a translation may fill fields b's type lacks with fixed constants; every compared value must come from b): 4 translations written and compiled, 2 "none". In both arms every `eq_k` was left as `sorry` after the model decided the sides differ, so **no pair proved, and none was disproved**: a failure here is the model's reading, not a refuted `↔`. By my reading of the files the four real pairs do differ as it says: A's claim is the stronger one (A requires MARE as well as MAE; nine improvements against X's one; the margins beyond the uncertainty; MGGAC below SCAN as well), so `claimA → claimX` should hold and the converse not. The two false pairs differ in subject. The divergence it names is "scope" every time; no threshold or sign differences were found, because the claims differ in how much they cover before they differ in what they assert about the same numbers.
6. **Planted check not run.** It needs proved pairs. Running it on `eq_k : claimX ↔ claimX` or on a different construction would test Lean, not the readers, so I did not.
7. **What this says about the method.** A predicate over a block makes the claims' scope visible (the blocks differ in size) and makes a translation necessary where record types differ; here that is the obstacle: the two readers choose different record types for the same data. The check did not get to the stage where it could be shown to catch a threshold or a sign.

## Not done

- No `claimA → claimX` direction tried, which the data suggest would prove for the four real pairs; that would show the readers agree where X speaks. Not in the brief.
- Failures are not machine-refuted (no counter-example block); divergence types come from Sonnet's note, which I checked by reading A's definitions.
- Pairing of 15 A claims over lists of records is impossible with the JSON quotes as they are; no other quote source was tried.
- The session's own token use is not visible to me; the figures are of the calls it made.
