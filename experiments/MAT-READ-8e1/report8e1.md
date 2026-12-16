# MAT-READ-8e1: equivalence over same-shape blocks, vague words as parameters

2026-12-16. Branch mat-read-8e1 from mat-read-8e0 (4d9f4fb). 8e0's blocks, claims and 36 predicates; no new reads of the papers. **Imputed $6.47 of $12. OpenRouter $0.26 of $1.** Scripts: lib8e1.py, shape8e1.py, restate8e1.py, equiv8e1.py, plant8e1.py, judge8e1.py. Data: `~/organum-data/mat-read-8e1/`.

## Answer

**4 of 24 pairs prove, and none of the 4 depends on any value.** 20 are refuted, 0 timed out, and 0 are proved only once readings are set equal. In all 4 proofs both predicates are true on every block of the paper's shape, because they read only fields that `SameShape` holds fixed. So no pair that reads a value was shown equivalent.

**Planted differences are caught only where the claim reads values.** On the 4 proved pairs 4 of 5 alterations were refuted. 8e0's alterations under `SameShape`: 5 of 6 (6 of 6 in 8e0). Both misses are changes to a for-all over records whose values the claim never reads.

**The prediction did not hold.** Faithful pairs mostly did not prove, and no counterexample with each side's own readings turned on a vague word: 18 of 20 change a record that only one side reads.

## Step 1: `SameShape`

`SameShape b real` is `shape b = shape real`, where `shape` removes each record's value: the value field (number, verdict 0/1, categorical value or quoted wording), a range's upper end, `plusMinus` and the standard deviation. Ids, list lengths, subjects, properties, conditions, methods, sources and extent kind stay. It compiles for all 12 blocks.

| Paper | Blocks | Fields per block | Fields with no value field, so fixed entirely |
|---|---|---|---|
| 2104.10991 | C4, C5, C6 | 12, 25, 20 | none |
| 2104.11431 | C4, C5, C6 | 15, 15, 14 | `system` in each |
| 2102.02401 | C4, C6, C9 | 8, 8, 6 | C4, C6: quoted comparisons; C9: all 5 lists (only the training-size record has a value) |
| 2106.01829 | C5, C6, C7 | 15, 6, 10 | C5: model inputs, verbal findings, cost orderings; C7: cost orderings, verbal findings |

## Step 2: vague words as parameters

Each reader chose which words to turn into `θ_<word>`. 24 of 36 predicates were restated; the other 12 were left as they were. "-" means not restated.

| Claim | A: Opus | G: gpt-6.1-terra | S: Sonnet |
|---|---|---|---|
| 2104.10991 C4 | - | more 1/2 | - |
| 2104.10991 C5 | impressive 1/10 | impressive 1/10 | impressive 1/10 |
| 2104.10991 C6 | quite 1/10, several 3 | several 3 | quite 0, several 3 |
| 2104.11431 C4 | - | - | - |
| 2104.11431 C5 | low 1 | - | low 0 |
| 2104.11431 C6 | strong 1 | strong 1/5 * | strong 0 |
| 2102.02401 C4 | consistent 1, high 1/2, small 10000, large 10001 | high 1/10, small 99/100, large 130000 * | consistent 1, high 0, small 1000, large 100000 |
| 2102.02401 C6 | - | - | state_of_the_art 1/2 |
| 2102.02401 C9 | minimal 1 | - | minimal 0 |
| 2106.01829 C5 | efficiently 1/10, multiple 2 | efficiently 1/2, multiple 2 * | improved 0, multiple 2 |
| 2106.01829 C6 | - | - | - |
| 2106.01829 C7 | some 2 | some 1 | outperform 0, some 2 |

\* The definition compiles but its proof on the paper's block does not (compared as a definition, as in 8e0). 2104.11431 C5 G already had no proof in 8e0.

It was not checked that a restated predicate, at its chosen value, is the same as the 8e0 one.

## Step 3: equivalence

"Equal" sets each shared word of B to A's value; "-" means there was nothing to change. The counterexample column is for each side's own readings. Every entry was checked by Lean against a statement written by code. The descriptions are Sonnet's; a code check confirmed which side's predicate reads each changed field.

| Claim | B | Own | Equal | Counterexample: what was changed | Cause |
|---|---|---|---|---|---|
| 2104.10991 C4 | G | refuted | - | rMGGAC correlation MARE (306) to 5000 | only A reads it |
| 2104.10991 C5 | G | refuted | - | rMGGAC LC20 lattice MAE (109) to 100 | only A reads it |
| 2104.10991 C6 | G | refuted | - | rMGGAC Si transition pressure (213) to 500 | only G reads it |
| 2104.10991 C4 | S | refuted | - | "same exchange as MGGAC" verdict (371) to 0 | only A reads it |
| 2104.10991 C5 | S | refuted | - | rMGGAC SiC transition pressure (219) to 100000 | comparison: A counts solids, S sums deviations |
| 2104.10991 C6 | S | refuted | refuted | rMGGAC surface MARE (145) to 100000 | quantifier: A needs 3 of 4 problems, S all 3 of its 3 |
| 2104.11431 C4 | G | refuted | - | all `counts` to 0 | only A reads them |
| 2104.11431 C5 | G | refuted | - | all compared-system verdicts to "zero-bias peak observed" | only A reads them |
| 2104.11431 C6 | G | refuted | refuted | quoted outlook wording blanked | only G reads it |
| 2104.11431 C4 | S | refuted | - | all `counts` to 0 | only A reads them |
| 2104.11431 C5 | S | refuted | refuted | exchange energies to 0 | only A reads them |
| 2104.11431 C6 | S | refuted | refuted | moment trends set to decreasing | only A reads them |
| 2102.02401 C4 | G | refuted | refuted | steels size record (1) from 312 to 313 | only G reads it |
| 2102.02401 C6 | G | refuted | - | steels size record (1) from 312 to 313 | only G reads it |
| 2102.02401 C9 | G | **proved** | - | | no value read |
| 2102.02401 C4 | S | refuted | refuted | size records 1 and 2 to 5000 | only S reads them |
| 2102.02401 C6 | S | refuted | - | size record 10 from 132752 to 100 | only S reads it |
| 2102.02401 C9 | S | **proved** | proved | | no value read |
| 2106.01829 C5 | G | refuted | refuted | ALIGNN-2/GCN-2 MAE reduction (60102) to 0 | only A reads it |
| 2106.01829 C6 | G | **proved** | - | | no value read |
| 2106.01829 C7 | G | refuted | refuted | ALIGNN epochs record (70001) to 2000 | only A reads it |
| 2106.01829 C5 | S | refuted | - | relative config costs to 100 | only A reads them |
| 2106.01829 C6 | S | **proved** | - | | no value read |
| 2106.01829 C7 | S | refuted | - | all epoch records to 0 | only A reads them |

| Reader B | Proved | Proved given equal readings | Refuted | Timed out |
|---|---|---|---|---|
| G | 2 | 0 | 10 | 0 |
| S | 2 | 0 | 10 | 0 |

The prover picks whichever counterexample is easiest, so a pair with a one-sided record may also differ in other ways.

**Setting readings equal did not work.** 9 pairs had a shared word with different values: 8 refuted, 1 proved (value-free). In 5 of the 8 the paper's own block, unchanged, is the counterexample (2104.11431 C5 S and C6 S, 2102.02401 C4 G and C4 S, 2106.01829 C7 G): B's predicate is false once it takes A's number, because the two parameters measure different things. For `high`, A's 1/2 is a share of data sets and S's is a relative improvement. The instruction "θ is the least amount that satisfies the word" did not pin the meaning down.

## Step 4: planted differences

On the 4 proved pairs, B was altered and compared with A:

| Pair | Alteration | Result |
|---|---|---|
| 2102.02401 C9 G | record dropped from scope (V1) | refuted (caught) |
| 2102.02401 C9 S | inequality flipped | refuted (caught) |
| 2106.01829 C6 G | threshold 52 to 53 | refuted (caught) |
| 2106.01829 C6 S | one record dropped from the count of 52 | refuted (caught) |
| 2106.01829 C6 S | one record dropped from a for-all | **proved (missed)** |

Each "caught" here only shows the altered predicate is false on the paper's shape. It does not show the check can see a difference about values.

Added, not in the brief: 8e0's alterations, each against its own unaltered predicate, under `SameShape`.

| Alteration | Result |
|---|---|
| inequality flipped | refuted |
| threshold 10% to 20% | refuted |
| `<` to `≤` | refuted |
| "no condition lost" dropped | refuted |
| monolayers left out | refuted |
| all inputs to some input (2102.02401 C9) | **proved (missed)**; refuted in 8e0 |
| none (control) | proved |

## Step 5: faithfulness judge

GPT judged the Claude readers, Sonnet judged GPT, blind, on the predicates compared in step 3.

| Reader | Judge | Faithful now | 8e0 (Sonnet judge for all, predicates before restatement) |
|---|---|---|---|
| A: Opus | gpt-6.1-terra | 0 of 12 | 9 of 12 |
| S: Sonnet | gpt-6.1-terra | 0 of 12 | 12 of 12 |
| G: gpt-6.1-terra | Sonnet | 5 of 12 | 4 of 10 |

* The two judges are far apart in strictness. GPT rejected all 24 Claude predicates, mostly for requiring more than the sentence says. This round cannot separate that from the readers getting worse.
* So no pair is faithful on both sides under this round's judges.
* Of the 12 pairs faithful on both sides under 8e0's judge, 2 prove (2102.02401 C9 S, 2106.01829 C6 S, both value-free) and 10 are refuted.

## Edge cases for Thoma (not decided here)

**`SameShape`**

1. Categorical values and quoted wording count as values, so a counterexample may blank a quotation or change a verdict string.
2. Records without a value field (settings, inputs, quoted comparisons, cost orderings) are fixed entirely. Claims that read only these are constant: they prove trivially and alterations to them can go unseen. Should their content count as a value, or should such claims be left out of the test?
3. A number held in a condition or subject (data size, temperature) is fixed while a record holding the same number is free. The 4 counterexamples of 2102.02401 C4 and C6 change a size record so that it no longer matches the data size in the score conditions.
4. A range's upper end, `plusMinus` and standard deviation were treated as values.

**Vague words**

5. Readers disagreed on which words count: "more" (only G parameterised it), "quite" (A, S), "consistent" (A, S), "state-of-the-art" (only S), "minimal" (A, S), "efficiently" (A, G), "improved" and "outperform" (only S; arguably not vague).
6. Left by everyone who saw them: "especially", "robust", "successful", "challenging", "current", "viable", "strongly", "better", "comparable", "free from".
7. S chose 0 for quite, low, strong, minimal, improved and outperform in places, which reads the word as "any amount" or "none".
8. A parameter needs a fixed meaning per word (share, ratio, count, cut-off) before readings can be set equal.

## Cost

| Step | Imputed $ | OpenRouter $ |
|---|---|---|
| 1 `SameShape` (code) | 0 | |
| 2 restatement, Opus | 2.22 | |
| 2 restatement, Sonnet | 0.81 | |
| 2 restatement, GPT | | 0.20 |
| 3 equivalence, Sonnet | 2.44 | |
| 4 planted check, Sonnet | 0.86 | |
| 5 judge | 0.14 | 0.06 |
| **Total** | **6.47** | **0.26** |

This session (the driver, Sonnet 5.5), up to the writing of this report: about 41k output tokens, 147k cache-write, 3.2M cache-read, 56 uncached input, over 28 turns.

## Possible next test

8e0 suggested keeping every record and changing only values. This round did that, and pairs still separate, because one side reads a value the other never reads. A test that would ask about the data both rely on: fix at the paper's value every record that only one side reads, and vary only the shared ones. It would need the one-sided records reported alongside, since they are a real difference in what each reader took the claim to rest on.
