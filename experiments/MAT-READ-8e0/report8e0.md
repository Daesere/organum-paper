# MAT-READ-8e0: one shared observation block, two readers' claims

2026-12-16. Branch mat-read-8e0 from mat-read-8d (e027ceb). Four papers, 12 claims. **Imputed $20.29** (first stage $7.86 of $8, which stopped before equivalence; follow-up $12.43 of $16). **OpenRouter $0.29 of $1.** Scripts: claims8e.py, select8e.py, block8e.py, readA8e.py, readB8e.py, equiv8e.py, judge8e.py, plant8e.py, lib8e.py, run8e.sh. Data: `~/organum-data/mat-read-8e0/`.

## Answer

**The check catches planted differences but does not prove matching claims.** `∀ b, claimA b ↔ claimB b` was refuted for 24 of 24 pairs, including the 12 where the judge found both sides faithful. All 6 planted alterations were refuted, and an unaltered copy was proved.

## Claims

| Paper | Drawn (abstract sentences) | Seed |
|---|---|---|
| 2104.10991, revised MGGAC functional | 4, 5, 6 | 8500 |
| 2104.11431, 2D kagome metal-organic framework | 4, 5, 6 | 8501 |
| 2102.02401, AtomSets transfer learning | 4, 6, 9 | 8501 |
| 2106.01829, ALIGNN graph network | 5, 6, 7 | 8501 |

2103.17110 (a perspective) had no finding sentence and was dropped. The three new papers are the next in the committed reading order, outside the frozen library, with at least 3 finding sentences; 2105.12167 and 2108.11060 had only 2 and were skipped. Their text is from the arXiv PDF.

## Results

| | A: Opus | B: openai/gpt-6.1-terra | B: Sonnet (same family as A) |
|---|---|---|---|
| Compile, first try | 8 of 12 | 0 of 12 (proofs) | 9 of 12 |
| Compile after one repair | 12 of 12 | 10 of 12 (the other 2: definition only) | 12 of 12 |
| Judged faithful to the sentence | 9 of 12 | 4 of 10 | 12 of 12 |
| Pairs with A: proved / refuted / failed / timed out | | 0 / 12 / 0 / 0 | 0 / 12 / 0 / 0 |
| Pairs judged faithful on both sides | | 3 | 9 |
| Divergence: scope / threshold / quantifier / sign | | 10 / 1 / 1 / 0 | 10 / 1 / 1 / 0 |

"Refuted" means Lean accepted a counterexample block. The divergence type and note are Sonnet's description of it. The judge is Sonnet, blind to the reader; it may still favour Sonnet's own style, so read 12 of 12 with that in mind.

**Planted check** (brief's fallback: fewer than 3 pairs proved). Comparing A with an altered B would show nothing, since no A-B pair was proved to begin with. So each altered B was compared with its own unaltered B.

| Alteration | Paper, claim, reader | Result |
|---|---|---|
| Inequality flipped | 2104.10991 C6, Sonnet | refuted |
| Threshold 10% to 20% | 2104.10991 C5, Sonnet | refuted |
| `<` to `≤` | 2104.10991 C4, GPT | refuted |
| "No condition lost" (a ∀) dropped | 2104.10991 C4, Sonnet | refuted |
| Scope narrowed (monolayers left out) | 2104.10991 C6, Sonnet | refuted |
| All inputs to some input | 2102.02401 C9, Sonnet | refuted |
| None (control) | 2104.10991 C5, Sonnet | proved |

## Cost per step

| Step | Imputed $ | OpenRouter $ |
|---|---|---|
| Claim tagging (Haiku) | 0.01 | |
| Shared blocks (Opus) | 12.92 | |
| Reader A (Opus) | 3.93 | |
| Reader B, Sonnet | 1.91 | |
| Reader B, GPT | | 0.29 |
| Equivalence | 0.83 | |
| Faithfulness judge | 0.30 | |
| Planted check | 0.39 | |

Blocks cost $5.80 and $5.28 on the two calls that wrote the whole library to the cache, and about $0.9 when it was warm.

**DeepSeek** did not run. Pinned to DeepSeek's own provider it was refused (404, no endpoint of that provider listed), and after the pin was lifted GPT was used. GPT's prompts were 27k to 40k tokens.

## Decisions and what they show

1. **A shared block removes 8d's obstacle.** Both sides take the same type, so no translation is needed and every pair was decided.
2. **`∀ b` is the wrong test of agreement.** 22 of the 24 counterexamples empty a list that one reader looks at and the other does not. The two predicates then differ on a block that is no longer the paper's. Both still hold on the real block. The test asks whether two readers rest the claim on exactly the same records, and they do not, even when both are faithful.
3. **Real differences are mixed in.** Where a sentence has a vague word ("impressive", "several", "efficient"), readers chose different thresholds or different evidence. The check does not separate these from the trivial ones.
4. **The planted result is weaker than it looks.** It shows that a change to one predicate is detected against an otherwise identical one. It was not tested between two independent readers, because no such pair was equivalent.
5. **The block carries some conclusions.** Opus recorded findings given in words as records with free-text labels, and predicates match those strings.

**Possible next test:** compare the two predicates on blocks that keep every record and change only values (swap, shift or flip a number). A difference there is a difference about the data, not about which records were consulted.

## Deviations

* 3 claims per paper, not 4, to fit the ceiling.
* One block call and one call per reader covered a paper's claims together; one equivalence call covered both B readers.
* Library words given to B were chosen by code (core files and the words the block names, with dependencies).
* Where a reader's proof failed (GPT, 2104.11431 C5 and C6), its definition was still compared; those two were not judged.
* The new papers' texts were not re-run through the MAT-READ-0 screen; the reading order they come from is the screened one.
* Blocks and predicates were not checked by hand.
* The session's own token use is not visible to me.
