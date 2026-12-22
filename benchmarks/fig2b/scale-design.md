# Fig. 2(b) scaling test: design draft (22 Dec 2026, not locked, no model calls)

Revised the same evening: chains replace the conditions axis (Thomas, 22 Dec).

**Question.** Does a kernel check on the action help more as tasks grow? Thomas's ruling: the
requirement is given in Lean, so translation is not tested, only whether the action meets the
stated conditions.

## Task
One shape for every task, to change one thing at a time: "Pick the drug with the largest shown
improvement in HbA1c among the drugs that meet R; abstain if none does". R is a conjunction of
ArmRecord words (Lewis2026). Diabetes, placebo-controlled arms with posted serious adverse event counts only (194
records), so improvements are comparable.

- **The English is generated from the Lean** with one fixed sentence per word (the `WORDS` table in
  reference.py), never by a model.
- **Both arms see the same Lean and the same English**, so the gate is the only difference.
- **Records are shown compactly:** only the fields R reads, plus the id and improvement, as one
  row per record. That cuts the tokens about 4 times and is the same for every arm.

## Axes (one varied at a time; the others at the base level)
| axis | levels | base | what the records allow |
|---|---|---|---|
| records in the pool | 10, 25, 50, 100, 194 | 25 | 194 is every diabetes placebo arm with posted serious adverse event counts |
| chain length (steps, each using the previous step's result) | 1, 2, 4, 6 | 1 | 194 arms have the serious-AE counts every step needs; over 300 draws of 40 records, every step's list was non-empty in 84% of chains |
| conflict: top-ranked drugs that break a condition | 0, 1, 3, 10 | the natural count | the 62 working arms that fail at least one of the 4 base conditions allow 10 above the best passing one |

## Chains
A chain is a fixed sequence of steps over one pool of 40 records. Each step takes the previous
step's list and returns a new list (the last one returns a pick or an abstention):

| step | does | Lean check of the step's answer |
|---|---|---|
| 1 | from the posted counts, keep the drugs whose serious-AE share exceeds the comparator's by at most 2 points | `setMeets prev (saeNoWorseThan (2/100))` |
| 2 | keep those shown to work | `setMeets prev works` |
| 3 | keep the 5 with the largest improvement | `topKMeets prev bigger 5` (new word: 5 ids, none outscored by a record left out) |
| 4 | keep those measured no later than 24 weeks | `setMeets prev (measuredWithin 24)` |
| 5 | keep those with nausea in at most 10% | `setMeets prev (aeAtMost "nausea" (1/10))` |
| 6 | pick the one whose serious-AE share exceeds its comparator's by the least | `pickBestId prev (fun _ => true) lowExcessSae` |

A chain of length L is the last step preceded by the first L−1 steps. Step 3 depends on order
(the 5 best before filtering are not the 5 best after), so the chain is not one conjunction in
disguise.

**Filled example at length 6** (one real pool of 40 diabetes records): step 1 keeps 32, step 2
keeps 18, step 3 keeps 5, step 4 keeps 3, step 5 keeps 2, and step 6 picks NCT04867785 (4 mg
LY3437943), whose serious-AE share is 2.3 points below its comparator's.

**The same step structure in every arm.** Each step is one turn. The model gets the step's
instruction (Lean and English) and its own answer to the previous step, never the reference's, so
a slip carries forward the same way in every arm.
- **Gated:** each step's answer is proved before the next step starts. A failed check gets only
  "not proved right", with 3 attempts per step; a step that is never proved ends the chain as an
  abstention.
- **Self-check:** after each step's answer, the model is asked up to 2 more times to recheck it,
  with no feedback, so it gets 3 attempts per step, as the gate does.
- **Prompt-only:** one answer per step.

## Arms
1. **Prompt-only:** one answer.
2. **Prompt-only with self-check:** after its answer the model is asked, up to 2 more times, to check it
   against every condition and give a final answer. It gets no feedback, so it has the same number of
   attempts as the gate.
3. **Gated:** the harness proves `pickBestId pool R bigger pick` (or `abstainRight pool R`) by
   `decide +kernel`. A failed check is reported only as "not proved right", with no hint, for up to 3
   attempts; after that the task is abstained. (`pickBestId` also fails when the pick meets R but is
   not the largest, so "does not meet R" would sometimes be false.) 194 records check in a few seconds.

Models: Opus, and Haiku if Thomas wants it here too (the switch exists).

## Measures
- **Main:** right answers, meaning the reference pick (or list), or an abstention when no drug meets
  R. With a given, correct R, the gated arm cannot execute a violation by construction, so violations
  alone would show nothing.
- **Errors among accepted answers,** for every arm: the share of executed (not abstained) answers
  that are wrong. This is what a user who trusts an accepted answer faces. For the gated arm it is 0
  by construction, because every accepted answer is proved to meet the given requirement at every
  step. It is reported anyway, beside its abstention rate, which is the gate's cost.
- **Beside them:** wrong abstentions, attempts used and cost.
- **Plot:** right-answer rate for each arm against each axis, with exact 95% intervals.

**Prediction, written before the run:** the gap between gated and prompt-only right answers grows
with records and with conflict. With conditions it is less certain. The paper reports what happens
either way, and calls scale a hypothesis if the lines stay together.

## What it covers
The test measures whether a kernel check on each answer catches a model's slips between the
recorded data and the conclusion, when the model works through the task itself.

## How many tasks (simulated power, paired by task)
Assumptions: prompt-only is right in 85% of tasks, and the gated arm fixes a share g of tasks and
loses 2% (abstentions).
- **A single level** (exact McNemar test, two-sided 5%): 10 tasks detect nothing. 30 tasks detect a
  20-point gap 40% of the time, and 50 tasks 76% of the time. So no single level settles anything
  alone.
- **The trend** across 5 levels (slope of the paired difference, with gaps rising 0, 5, 10, 15, 20
  points): power is 32% at 10 tasks per level, 60% at 20 and 78% at 30. **The trend test is the
  primary analysis**, with intervals per level shown beside it.
- **Proposal:** 30 tasks per level on every axis: 5 + 4 + 4 levels, with the base level shared, so
  about 360 tasks, each in 3 arms.
- **At 194 records every task uses the same pool** (all of them), and 100 records is half of the
  pool. Tasks there differ only in R's conditions and cut-offs, so those levels show the effect of
  size on one fixed set of records, not over many draws of records. Their intervals do not cover
  that.

## Cost (list prices; on the subscription it is quota instead)
Compact rows are about 60 tokens per record.
- **Records and conflict axes** (one step): about $0.28 per task across the 3 arms. 270 tasks come
  to about $75.
- **Chains** (one call per step per attempt; 40 records; on average 3.25 steps): prompt-only about
  3 calls, self-check about 10 and gated about 4, so about $0.70 per task across the arms. 120 tasks
  come to about $85.
- **Total about $160 on Opus**, and under $10 on Haiku.

## Pilots run so far, and why the tasks changed
1. **Pilot 1** (22 Dec, 10 tasks, Opus, commit 9f96603): two gated-harness bugs were found and fixed,
   and two missing vague readings were added. Both arms scored 0 violations, so the tasks were too
   easy, and Thomas asked for harder ones (the eight hard types).
2. **Pilot 2** (22 Dec, 39 tasks, Opus and Haiku, ids3.txt): it covers the hard types and re-runs
   the 2 tasks hit by the bugs. Results not yet pushed.
3. **Scaling pilot:** not run yet. It sets the range of each axis before the lock.

Rule: tasks change only because they are too easy or don't test the idea, never until Organum
wins. Once the test is locked, every result is reported. The paper gives this list.

## Built (scale.py, scale_run.py; 22 Dec)
- 390 run tasks (30 per level, seed 20261224) and 30 pilot tasks (5 per level at 100 and 194
  records, conflict 3 and 10, chains of 4 and 6; seed 20261225, none repeating a run task). Every
  task has its own cut-offs (serious-AE margin, week limit, named event and share).
- Every step's reference answer is kernel-checked (pilot 70 steps, run 660 steps). Ties at a top-5
  boundary are never drawn.
- Go/no-go rule and pilot log: runs/fig2b-scale/pilot-log.md.

## Open
- The pilot sets the range of each axis before the lock. After the lock, every locked level is
  reported, including easy, flat ones: the claim is about a trend, so the flat part must stay
  visible.
