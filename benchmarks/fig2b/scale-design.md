# Fig. 2(b) scaling test: design draft (22 Dec 2026, not locked, no model calls)

**Question.** Does a kernel check on the action help more as tasks grow? Thomas's ruling: the
requirement is given in Lean, so translation is not tested, only whether the action meets the
stated conditions.

## Task
One shape for every task, to change one thing at a time: "Pick the drug with the largest shown
improvement in HbA1c among the drugs that meet R; abstain if none does". R is a conjunction of
ArmRecord words (Lewis2026). Diabetes, placebo-controlled arms only (208 records, 116 shown to
work), so improvements are comparable.

- **The English is generated from the Lean** with one fixed sentence per word (the `WORDS` table in
  reference.py), never by a model.
- **Both arms see the same Lean and the same English**, so the gate is the only difference.
- **Records are shown compactly:** only the fields R reads, plus the id and improvement, as one
  row per record. That cuts the tokens about 4 times and is the same for every arm.

## Axes (one varied at a time; the others at the base level)
| axis | levels | base | what the records allow |
|---|---|---|---|
| records in the pool | 10, 25, 50, 100, 208 | 25 | 208 is every diabetes placebo arm |
| conditions in R | 1, 2, 4, 8 | 4 | 8 conditions still leave 36 of 116 working arms passing all of them, so answers exist |
| conflict: top-ranked drugs that break a condition | 0, 1, 3, 10 | the natural count | the 62 working arms that fail at least one of the 4 base conditions allow 10 above the best passing one |

The conditions come from works, admitted age, serious AEs vs comparator, measured by week n,
improvement at least m, and five named side effects at most x. The cut-offs are fixed per level,
and the pools are drawn with a seed of their own.

## Arms
1. **Prompt-only:** one answer.
2. **Prompt-only with self-check:** after its answer the model is asked, up to 2 more times, to check it
   against every condition and give a final answer. It gets no feedback, so it has the same number of
   attempts as the gate.
3. **Gated:** the harness proves `pickBestId pool R bigger pick` (or `abstainRight pool R`) by
   `decide +kernel`. A failed check is reported only as "not proved right", with no hint, for up to 3
   attempts; after that the task is abstained. (`pickBestId` also fails when the pick meets R but is
   not the largest, so "does not meet R" would sometimes be false.) 208 records with 8 conditions
   check in about 6 s.

Models: Opus, and Haiku if Thomas wants it here too (the switch exists).

## Measures
- **Main:** right answers, meaning the reference pick, or an abstention when no drug meets R. With a
  given, correct R, the gated arm cannot execute a violation by construction, so violations alone
  would show nothing.
- **Beside it:** violations among executed actions, wrong abstentions, attempts used and cost.
- **Plot:** right-answer rate for each arm against each axis, with exact 95% intervals.

**Prediction, written before the run:** the gap between gated and prompt-only right answers grows
with records and with conflict. With conditions it is less certain. The paper reports what happens
either way, and calls scale a hypothesis if the lines stay together.

## What it tests, and what it does not
Here the right pick is decidable, so a short program could compute it directly. The test measures
whether a kernel check catches a model's slips when the model answers directly. It does not test
whether a model is needed for these tasks, and it does not compare Organum with every alternative
(for example a model writing its own script).

## How many tasks (simulated power, paired by task)
Assumptions: prompt-only is right in 85% of tasks, and the gated arm fixes a share g of tasks and
loses 2% (abstentions).
- **A single level** (exact McNemar test, two-sided 5%): 10 tasks detect nothing. 30 tasks detect a
  20-point gap 40% of the time, and 50 tasks 76% of the time. So no single level settles anything
  alone.
- **The trend** across 5 levels (slope of the paired difference, with gaps rising 0, 5, 10, 15, 20
  points): power is 32% at 10 tasks per level, 60% at 20 and 78% at 30. **The trend test is the
  primary analysis**, with intervals per level shown beside it.
- **Proposal:** 30 tasks per level on the records and conflict axes (where the prediction is), 20 on
  conditions. That is about 340 tasks, each in 3 arms.
- **At 208 records every task uses the same pool** (all of them), and 100 records is half of the
  pool. Tasks there differ only in R's conditions and cut-offs, so those levels show the effect of
  size on one fixed set of records, not over many draws of records. Their intervals do not cover
  that.

## Cost (list prices; on the subscription it is quota instead)
- Compact rows are about 60 tokens per record, so the average pool (about 50 records) is about 3k
  tokens.
- **Opus:** about $0.05 per prompt-only task, $0.15 with self-check and $0.08 gated, so about $0.28
  per task across the 3 arms, and about **$95 for 340 tasks**. 120 tasks would be about $35.
- **Haiku:** under $5 at the prices in reader/llm.py.

## Open
- The pilot sets the range of each axis before the lock. After the lock, every locked level is
  reported, including easy, flat ones: the claim is about a trend, so the flat part must stay
  visible.
- People at large scale would ask the model for a script. The paper must say this tests a model
  answering directly, not every alternative.
