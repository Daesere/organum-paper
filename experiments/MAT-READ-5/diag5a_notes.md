# MAT-READ-5a: why stage 2 picks different words, and a fixed test of it

**Most split slots are not a case of missing context.** Of 115 split slots in 40 numbers, 54 are a word against none, 35 are between words that are both valid, 26 have a wrong word that the text shown could rule out, and 0 need text the model did not see. The bench is built (60 numbers) and scores 4d. No model calls, and no fix, model or prompt change.

## Step 1: facts

| | |
|---|---|
| Model, block decision (3 samples) | claude-haiku-5-5 |
| Model, per-number answers (1 call, after the vote) | claude-haiku-5-5 |
| Stage-2 calls in 4d | 98 |
| Input tokens per call, mean / max | 133,500 / 144,800 (cache included) |
| Output tokens per call, mean / max | 8,500 / 35,100 |
| Prompt characters, mean / max | about 302,000 / 319,000 |
| Index lines seen by every call | 1,547, the whole listed index (about 275,000 characters) |

- **Only the block decision is sampled three times** (method, conditions, and the words for row and column labels). A number's subject and property are asked once per read, so their samples below are 4d's two reads.
- **The index is about 90% of the prompt.**

## Step 2: diagnosis

387 numbers that a read called an observation were answered; 379 of them split on at least one slot. 40 were drawn with seed 0, 10 from each of (paper, table or prose). All prompts were rebuilt from 4d's saved replies and match what was sent (96 of 96).

<!--counts-->

The classes are my reading, by one reader. A slot with several competitors takes a wrong word first (b or c), then word against none (d), then both valid (a). All 40 cases are in diag5a_cases.md.

### Why the words differ

- **Whether to fill the slot at all (d).** Mostly conditions and method. The text often states something (encapsulation in a row label, a citation, a named test set) and the samples differ on whether it belongs in this slot, or in any.
- **More than one acceptable answer (a).** Mostly subject and property: a specific word against a general one, two library words for one quantity, or two newly proposed names for one thing.
- **A wrong word the text rules out (b).** Mostly method. In prose comparing several functionals, one block decision gives the whole paragraph one of them. In tables, the experimental column gets a DFT word, or a computed column gets "experimental measurement".
- **Missing context (c): none in this draw.** For a few cited values the text does not say how the source obtained them, but the copy word was right there regardless.
- **Library words passed over.** In the hBN table, both reads proposed a new sample word although `W3c.HBNEncapsulatedHost` was listed.

### Examples

<!--examples-->
## Step 3: the bench

bench5a.json holds 60 numbers (seed 1): 20 from the band-gap table, 20 from other tables, 20 from prose, with acceptable words per slot, and the stage-2 inputs (stage-1 labels, blocks, unit words, methods sections, index). `bench5a.prompts()` builds the prompts for these 60 alone: 2 batches.

- **Rules for the acceptable sets** are at the top of bench5a.py. They are my reading and have had no second reader.
- **"new" is a third answer** beside a word and "none", for slots no library word fits.
- **One number was left out by hand:** 2103.17110 S264.v2 is an uncertainty, not an observation.
- **A rerun will not repeat 4d's prompts exactly.** It lists only the 60 numbers and carries no new words over from earlier batches. Block context and index are the same.
- 8 of the 60 are also among the 40 diagnosed.

## Step 4: 4d on the bench

"final" is what stage 2 gave each number in r1 and r2. "block" is the six block samples, for the two slots they decide.

**final** (2 samples)

| Slot | in the acceptable set | agreement | none-rate | answers |
|---|---|---|---|---|
| subject | 54% | 27% | 11% | 120 |
| property | 87% | 65% | 1% | 120 |
| conditions | 75% | 52% | 43% | 120 |
| method | 84% | 82% | 10% | 120 |

| In the acceptable set, by stratum | subject | property | conditions | method |
|---|---|---|---|---|
| band-gap table | 45% | 100% | 68% | 100% |
| other tables | 45% | 75% | 95% | 100% |
| prose | 72% | 85% | 62% | 52% |

**block** (6 samples)

| Slot | in the acceptable set | agreement | none-rate | answers |
|---|---|---|---|---|
| method | 76% | 56% | 10% | 360 |
| conditions | 80% | 51% | 61% | 360 |

| In the acceptable set, by stratum | method | conditions |
|---|---|---|
| band-gap table | 78% | 67% |
| other tables | 94% | 93% |
| prose | 55% | 79% |


- **Subject is the weakest slot:** 54% acceptable and 27% agreement. Much of the miss is newly proposed words for test sets and monolayer compounds where a library word fits.
- **These are stage 2's raw answers.** A "new:" answer counts as a miss even where the definition pass later folded it into a library word, so record-level figures would differ.
- **Acceptable is not agreement:** where several words are accepted, two samples can both score and still disagree.

## Notes

- The brief asked for a new session; this round ran in the same session as 4d.
- Session's own tokens for this round: about $1.4 imputed (Sonnet; roughly 4.0M cache read, 0.13M cache write, 0.06M output). It carries 4d's context, which a new session would not have.
