# MAT-READ-8e0: one shared observation block, two readers' claims (MAT-READ-6 papers)

2026-12-16. Branch mat-read-8e0 from mat-read-8d (e027ceb). **Imputed $7.86 of $8** (Haiku $0.00, block $5.80, reader A $1.31, reader B Sonnet $0.74). **OpenRouter $0 of $1.** Scripts: lib8e.py, claims8e.py, block8e.py, readA8e.py, readB8e.py. Data: `~/organum-data/mat-read-8e0/`.

**The question is not answered.** The subscription ceiling stopped the round before the equivalence check, the misreading judge and the planted check. No pair was attempted.

## Claims drawn (seed 8500; 4 per paper asked)

| Paper | Abstract sentences | Haiku tagged as findings | Drawn |
|---|---|---|---|
| P1 2104.10991 | 6 | 4, 5, 6 | 4, 5, 6 (all) |
| P2 2103.17110 | 6 | none | none |

P2 is a perspective review; Haiku's reasons for its six sentences are background (1, 4), role of the field (2), motivation (3), outline (5, 6). So there are 3 claims, not 8, all from one paper.

* C4: the revised correlation "is more accurate and robust, especially for the high and low-density limits".
* C5: rMGGAC "shows an impressive improvement for the structural and energetic properties of solids compared to its previous version".
* C6: the assessment "shows to be quite useful in solid-state physics in terms of addressing several current challenging solid-state problems".

## Results

| | Opus block | Reader A (Opus) | B (Sonnet, same family as A) | B (deepseek/deepseek-chat) |
|---|---|---|---|---|
| Compile, first try | 1 of 1 file | 1 of 3 | 1 of 3 | did not run |
| Compile after one repair | | 3 of 3 | 3 of 3 | |
| Claim uses `b`, names no paper data | | 3 of 3 | 3 of 3 | |
| Proved / failed / timed out | | | not attempted (3 pairs ready) | 0 pairs |
| Divergence types | | | not judged by the brief's step (see below) | |
| Planted alterations caught | | | not run | |
| Imputed $ | 5.80 | 1.31 | 0.74 | 0 |

**DeepSeek** was refused (HTTP 404, no tokens billed). With DeepSeek's provider first and no fallbacks, no endpoint was left: the endpoints now listed for this model are DeepInfra (two rows) and StreamLake, none of them DeepSeek's. Context size was not the cause this time. The input was 107,701 characters; Sonnet's call with the same text wrote 51k tokens to cache (CLI overhead included), against a 163,840 limit. DeepSeek's own token count does not exist. No other provider was tried.

## What the two sets of claims say (my reading; no Lean proof or refutation, not the Sonnet judge)

By reading the definitions, I expect `claimA ↔ claimB` to be false for all three over arbitrary blocks, although both sides are proved on the paper's block.

| Claim | First difference seen | Kind |
|---|---|---|
| C4 | A compares only records of the same test set and property; B compares every rMGGAC value in a list with every MGGAC value. A also requires more findings (same exchange part, spin-polarisation range). | quantifier, scope |
| C5 | "Impressive": A requires a fall of more than 10% (strict), B of at least 10%. Transition pressures: A requires most solids closer to experiment, B a lower total error. | threshold, quantifier |
| C6 | B also requires monolayer gaps closer; A leaves them out and requires a finding for the 1.5 to 6 eV range. Dichalcogenides: most solids closer (A), lower total error (B). | scope, quantifier |

## Decisions and what they show

1. **A shared block removes the record-type obstacle of 8d.** A's and B's predicates have the same argument type, so no translation is needed.
2. **It does not fix what the sentence leaves open.** "Impressive", "several", "useful" have no number, and each reader chose a reading. Both picked 10% for "impressive" independently and differed only in strictness. Both also left surfaces and adsorption out of C5 as unsupported, so both state less than the sentence.
3. **The block carries some conclusions.** Opus recorded findings given in words as records with value 1 or 0 and free-text quantity names, and both readers' predicates match those strings. Agreement on such conjuncts would be agreement with Opus's labels, not two readings of the paper.
4. **Cost.** One cold Opus call with the whole library is $5.80, 74% of the round. The block file is 53k characters.

## Deviations

* One block call covered all three claims; each reader also took the three claims in one call.
* The library words given to B were chosen by code: 5 core files and 23 words named in the block, with their dependencies.
* A, B and the block were not checked by hand for faithfulness.
* The session's own token use is not visible to me.

## To finish

The block and both readers' files are saved and compile, so only the equivalence, judge and planted calls remain: about $1 imputed, going by 8d's equivalence calls ($0.12 to $0.20 each). A second reader outside the Claude family needs a provider other than DeepSeek's own.
