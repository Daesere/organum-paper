# Why claims failed in Fig. 1: result

Sorted on 2026-12-23 by the rules in `rules.md` and sealed. Opened on 2026-12-26, after the author had decided not to do the audit it was sealed for
(`../audit-fig1/changes.md`), so no author's answers changed it. Post hoc and exploratory, by one model (Claude Opus 5.6), with no human check. Every
claim is in `results.json`. **Anyone who may still audit the Fig. 1 claims blind should not read further.**

## What failed

| Main cause | Claims of 86 |
|---|---|
| A record is wrong, or data from the paper is in no record | 35 |
| The theorem leaves out part of the claim (10 of them because a word was marked "not stated") | 30 |
| The theorem says something else (7) or more (1) | 8 |
| The reader said the claim could not be stated, but the paper gives a criterion | 5 |
| A "not stated" mark is wrong | 4 |
| The paper has no file that compiles | 4 |

- In 18 of the 35 record cases the fault is only in records that the claim's theorem does not use, and in 3 it is in a comment.
- In 26 of the 86, both judges accepted the theorem, and the claim failed on its records alone.
- Counting every standing cause and not only the main one, records are at fault in 61 of the 86.
- The objection that decided the case holds in 75 and is open to argument in 11 (4 not compiled are counted as holding). None was sorted as the judges' mistake.

## What limits it

| Does the claim have a precise criterion, in the sentence or the paper? | Failed (86) | Passed (28) | All (114) |
|---|---|---|---|
| yes | 41 | 11 | 52 |
| in part | 31 | 3 | 34 |
| no | 14 | 14 | 28 |

- A better reader could have passed 72 of the 86 (the paper's text holds what the repair needs). For 14 this is unclear.
- For a claim with no criterion, passing means saying so, not proving it: 16 of the 28 that passed are "not stated", and 12 have a theorem.

## How sure

20 main causes are sure, 63 likely and 3 a guess. The second pass agreed on 83 of 86 main causes and 84 of 86 criterion answers, but the same model
made it with its first answers in context, so this is an upper bound. The difference between the two largest causes (35 and 30) is too small to rank them.
