# PAUSED 2026-12-23 (Thomas: chaining must be needed, not spelled out; see runs/fig2b-search). Fig. 2(b) graph pilot draft

Asked by Thomas on 2026-12-23, after the locked Haiku complexity run. He thinks the real complexity lies
in the chain of dependent steps, perhaps with branching, measured by a graph number. The locked result
(the curve against total checks failed; the gate's gain held) is kept as reported.

## What the Haiku data already says (exploratory)
- Total checks and near misses did not explain Haiku's slips. The number of steps did, but the wrong
  way round: tasks of 2 or 4 steps were right 85 of 96 times, and one-step tasks 84 of 174.
- The likely reason is the harness. It hands the model one step at a time and takes one answer per
  step, so the model never has to plan the chain or hold results. That removes exactly the difficulty
  Thomas means.
- So the pilot gives the same task **whole** (final answer only) and **split** (one step at a time),
  to measure how much the step-at-a-time harness hides.

## Tasks
- Each task is a small dependency graph over one pool of about 80 records. Nodes are operations:
  - a filter, the records that meet the given conditions;
  - a top k, the k records with the best score;
  - a merge of two results, the records in both, or in one but not the other;
  - the final pick, the best record by a score, or abstain if there is none.
- An edge means a node uses another node's result.
- Only operations that cannot be flattened are used. Taking the top k and then filtering is not the
  same as filtering and then taking the top k. A merge combines top-k lists or differences, never
  two plain filters, because that would just be one filter with more conditions.
- **Held fixed** across shapes: pool size (about 80), total checks (C_all 800, ±10%), one near miss
  at the final pick, the same condition words as the locked test, no score ties anywhere (by
  construction), and 1 in 4 tasks unanswerable.
- **Real dependence**, checked offline before any model call: for every node, swapping one record into
  or out of its result must change the final reference answer in at least 70% of such swaps.
- **Shapes** (12 tasks each, 60 in all):

| shape | steps | depth (longest chain) | peak results held | merges |
|---|---|---|---|---|
| chain-2 | 2 | 2 | 1 | 0 |
| chain-4 | 4 | 4 | 1 | 0 |
| chain-6 | 6 | 6 | 1 | 0 |
| tree-6 | 6 | 3 | 2 | 2 |
| fan-6 | 6 | 2 | 4 | 3 |

  The three 6-step shapes have the same number of steps and different shapes. If slips were
  independent and any slip spoiled the answer, only the number of steps would matter. A difference
  between these three is the interesting finding.

## The requirement is written by us, in advance
Every task comes with its full Lean requirement and the fixed English back-translation, the same for
every arm, as Thomas ruled. The model never writes Lean. The Lean defines each node as a function of its
inputs (Organum words: filters, `topK`, set merges), and the final check is `pickBestId` on the final
node's input, or `abstainRight`. The reference answer of every task is proved by `decide +kernel`
before the lock.

## Measures, named in advance
1. Number of steps (nodes).
2. Depth: the longest chain of dependent nodes.
3. Peak results held: the fewest results that must be kept at once to evaluate the graph in the
   best order. This is the pebbling number of the graph; for these trees it is the Sethi–Ullman
   (register) number.
4. Merges: the number of nodes with two inputs.

Measures 3 and 4 move together in these shapes, so the pilot can't tell them apart. The locked test
would.

## Arms (Haiku; every task is given in every arm, so all comparisons are paired)
1. **Whole, alone**: the whole graph at once, final answer only. The model has to work out the order
   and hold the intermediate results itself.
2. **Split, alone**: the current harness. The same graph, one node at a time in a fixed order, with
   one answer per node. The total conditions, checks and near misses are identical to Whole,
   because it is the same task.
3. **Whole, gated**: like Whole, but the final answer is proved against the whole requirement, with
   up to 3 tries and then abstain.

**Main question, first: whole against split.** Does giving the task whole make Haiku slip more?
The test is paired by task (McNemar). With 60 tasks it can find a gap of about 20 points: for
example 40% wrong whole against 15% split gives about 18 against 3 discordant tasks, p < 0.01.
**Shapes come second.** With 12 tasks per shape, 60 tasks can't compare shapes. They are reported
descriptively, and judged only in a locked test.

**Where the gate is expected to help (said in advance).** On Whole, because the gate catches slips
in planning and in holding results, which the model alone cannot see. Little or nothing is expected
on Split: in the locked run the four-step kind gained nothing from the gate (42 of 48 gated, 44
alone). The gate is not run on Split here.

## Go / no-go (fixed before the pilot runs; judged only on how often the model alone fails)
**GO** to a locked graph test if all three hold:
- (a) Whole-alone Haiku is wrong on 10 to 48 of the 60 tasks.
- (b) Every reference is kernel-proved, and every task meets the 70% dependence check.
- (c) Whole-alone is wrong on at least 8 more tasks than Split-alone, paired, so giving the task
  whole adds difficulty that the split form hides.

If (c) fails while (a) holds, the step-at-a-time form is not what made multi-step tasks easy, and the
graph idea gets no locked test. Otherwise **NO-GO**: report it in one sentence. Shape effects are not
judged on the pilot. The pilot's tasks are not reused in a locked test.

The drafted near-miss follow-up (`runs/fig2b-near`) is dropped.

## Cost
At the locked run's Haiku rates (about $0.005 to $0.008 a task per arm), 60 tasks × 3 arms (the gated arm
with up to 3 tries) comes to **about $2** at list price. That is under an hour on Thomas's machine,
with the parallel runner.

## To build (after Thomas approves this design)
- A graph-task generator (fixed seed), with the dependence check.
- Lean words for the merges and for a whole-graph requirement, plus the reference proofs.
- A whole-task prompt mode in the runner, which is a new file. The locked `scale_run.py` stays
  unchanged.
