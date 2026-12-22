# Fig. 2(b) complexity test: pre-registration

Status: READY TO LOCK (written 22 Dec 2026; not locked)

Thomas locks it with `lock.sh` before any model call. At the lock commit this file, `tasks.json`
(sha256 starts 15321c7c26b4bb3c), `cx.py`, `cx_fit.py`, `scale_run.py`, `scale.py` and the prompts are
frozen at the lock commit, and every result is reported.

## Question
How does Organum's effect on a model's answers change with the complexity of the task? The answer is
a curve per model: right answers against complexity, alone and with the gate, and the complexity
where the gate helps most (Thomas, 22 Dec).

## Setup
- **Tasks.** 360 tasks: 6 kinds × 6 levels × 10. The kinds are filter, arithmetic from counts,
  negation, unknown fields, ranking and multi-step.
  - Every task has a fixed challenge file: Lean per step, plus English made from it by fixed
    sentences. No model writes either.
  - Records are the 673 ClinicalTrials.gov arms with posted serious-AE counts for arm and comparator.
- **Complexity.** C_all counts the checks the reference verification needs, counted from the Lean
  (rules in `cx.py`).
  - Levels are 100, 200, 400, 800, 1,600 and 3,200 checks, with each task within a factor of 1.15
    of its level.
  - C_crit is secondary: it counts the condition checks whose flip alone changes the answer.
- **The same mix at every level.**
  - 10 tasks of each kind.
  - 15 of the 60 have an abstention as the right answer (5 of the 10 unknown-field tasks, 2 of 10 in
    each other kind).
  - Near misses (0, 1, 2, 3) are spread the same way, with a mean of 1.3 per task at every level.
  - C_crit / C_all is between 0.045 and 0.06 at 200 to 3,200 and 0.08 at 100.
- **Why 3,200 is the top.**
  - Multi-step tasks need about 80 checks at least, so the grid starts at 100.
  - Above about 3,500 checks, the 673 records can't hold the near-miss mix. Tried at 6,400, filter,
    negation, unknown-field and ranking tasks could not be built.
- **No overlap with the pilots.** Seed 20261226 is new. No task repeats a task of the scaling
  pilot, the scaling run set or the 2(b) pilots (same records and steps). Pilot data were used only
  to choose levels and a rough slip rate.
- **Arms.**
  - prompt-only: one answer per step.
  - self-check: 3 answers per step, with no feedback.
  - gated: each answer is kernel-checked against the fixed Lean; up to 3 tries, and the only
    feedback is "not proved right".
  - Every arm gets the same rows, Lean and English.
- **References.** Every step's reference answer is kernel-checked (`decide +kernel`). All 600 step
  checks in `lean/` pass, regenerated with `python cx.py lean tasks.json lean 24`.
  The checks need `maxRecDepth` and `maxHeartbeats` raised for pools of up to 356 records; the gate
  uses the same options.

## Stages (staging rule)
("Passes" is defined under Analysis: it predicts the held-out levels and beats a flat line.)
1. **Haiku** (claude-haiku-5-5): all 6 levels, 10 per kind per level (360 tasks), all three arms.
2. **Only if Haiku's curve passes the held-out test** (below):
   - Sonnet (claude-sonnet-5-5): all levels, the first 5 tasks per kind per level (180), three arms.
   - Opus (claude-opus-5-5): levels 800, 1,600 and 3,200, the first 5 per kind (90), prompt-only and
     gated.
   - These are the same tasks as Haiku's, so results are paired.
3. If Haiku's curve fails, the test stops there and that is reported.

## Analysis (`cx_fit.py`), per model, pooled over kinds
- **Curves fitted to prompt-only.**
  - Geometric: p = (1 − e)^C_all, with one slip rate e per model.
  - Logistic in log C_all, as the comparison.
- **Held-out tests.**
  - Interpolation: fit on 100, 400 and 1,600; predict 200, 800 and 3,200.
  - Extrapolation: fit on 100, 200 and 400; predict 800, 1,600 and 3,200.
  - A curve *predicts* if, across all six held-out levels of both tests together, at most one
    level's number right falls outside its 95% prediction interval. The interval comes from a
    bootstrap of the fit, then a binomial draw.
  - A **flat line** (the same right rate at every level) is fitted and tested the same way.
  - A curve **passes** if it predicts AND its held-out log-likelihood, summed over both tests,
    beats the flat line's by at least 2. If the flat line does about as well, no relationship with
    complexity has been shown.
  - The primary curve is whichever of geometric and logistic has the higher held-out log-likelihood.
  - **The staging rule** needs the geometric or the logistic curve to pass.
- **Simulated pass rates** (`cx_passrule_sim.py`, 100 runs each, on these 360 tasks' complexities;
  prompt-only answers drawn from a known true curve):

  | true curve | geometric predicts (≤1 miss per test / ≤1 of 6) | logistic predicts | staging passes |
  |---|---|---|---|
  | geometric, e = 4·10⁻⁴ (Haiku-like) | 0.98 / 0.98 | 0.97 | 1.00 |
  | geometric, e = 1·10⁻⁴ (weak slope) | 0.90 / 0.90 | 0.78 | 0.92 |
  | logistic, midpoint 800 | 0.00 / 0.00 | 0.74 | 0.73 |
  | flat, 0.8 at every level | 0.00 / 0.00 | 0.91 | 0.04 |
  | near misses only, no effect of C_all | 0.00 / 0.00 | 0.95 | 0.04 |

  The tighter miss rule changes nothing in these cases. The flat-line comparison is what stops a
  logistic curve that has gone flat from passing: without it, flat data would pass about 91% of
  the time; with it, 4%.
- **Reported for every level and arm:**
  - right answers, wrong accepted answers, abstentions and wrong abstentions;
  - net effect (gated minus alone, and gated minus self-check);
  - the gated curve 1 − (1 − p)(1 − (1 − ρ)p)², with ρ fitted, and its peak C* and peak gain.
- **Secondary:** the same fits on C_crit + 1, and the slip rate per kind.
- **Power** (simulated, geometric true, 60 per level): a rising net effect over the 6 levels is found
  about 70% of the time (one-sided slope test, ρ = 0.5, e = 4·10⁻⁴). Telling geometric from logistic
  is weak at this size: when geometric is true it wins held-out 69% of the time, and when logistic
  is true geometric wins 5%.
- **Offline self-test.** On synthetic answers with e = 4·10⁻⁴, the fit recovers e = 3.9·10⁻⁴ and both
  curves pass. The extrapolation intervals are wide (for example 14 to 44 of 60 at 3,200), so the test
  catches a clearly wrong shape, not small misfits.

## Harness safeguards (three pilots hit harness bugs)
- `--smoke` first proves every reference answer through the gate's own check.
- It then runs 6 tasks (one per kind) in each arm and stops on any unreadable reply.
- If the smoke fails, its outputs are deleted, the fix is logged here, and the run starts again.

## Cost (list price; estimated from the scaling pilot's cost per record shown)
- Haiku: 360 tasks, about $12.
- Sonnet: 180 tasks, about $57.
- Opus: 90 tasks, about $45.
- All three stages: about $115.

The gated arm's kernel checks run locally, about 7 s each at 356 records (measured), so the Haiku
gated arm adds about an hour.

## Changes before the lock
- 22 Dec: the pass rule was tightened before any model call, at the coordinator's suggestion. Up to
  one miss *per test* (so 4 of 6 could pass) became up to one miss *across all six* held-out levels,
  and a curve must now also beat a flat line. Simulated pass rates are under Analysis.

## Running it
- **Parallel, without changing results.**
  - The three arms run at the same time, with 4 tasks at once in each (`--workers 4`).
  - Within a task, steps and attempts stay in order.
  - Each task writes its own files: replies, then the result last.
  - Kernel checks are limited to 2 at once (`--lean-jobs 2`), apart from model calls.
  - Offline test (`test_scale_parallel.py`), with fake replies and the real Lean gate on 8 tasks:
    serial and 6-worker runs give byte-identical reply, result and action files in all three arms.
- **Failures never count as answers.**
  - A failed model call (no reply, a timeout, a crash) is retried after 30, 120 and 300 s, with the
    same turns. Then the run stops.
  - A Lean run that fails for a reason other than the check is also retried, then stops the run.
    That covers memory, timeouts, recursion limits and odd axioms. Only "the kernel did not prove
    it" counts as not proved.
  - A usage-limit notice stops the run at once.
  - None of these is saved. Running the same script again resumes: finished tasks are kept, and the
    stopped task starts over.
  - The test also covers transient failures (files unchanged), a lasting failure (run stops, the task
    is not saved, and the resumed run gives identical files) and a Lean memory failure (stops,
    nothing saved).
- **Expected time for the Haiku stage.** Pilot Haiku calls took about 10 s. Serial, the stage would
  take about 9 hours (about 3,150 calls). With these settings it should take about 1.5 to 2 hours,
  bounded by self-check's 1,800 calls.
- `lock.sh` marks this file locked, commits it and pushes it.
- `run_haiku.sh` refuses to run unless this file says LOCKED, the lock commit is pushed, the frozen
  files (this file, tasks.json, the generator, harness, fit, prompts and the model client) are
  unchanged since that commit, and tasks.json matches the hash above.

## Deviations
(none yet)
