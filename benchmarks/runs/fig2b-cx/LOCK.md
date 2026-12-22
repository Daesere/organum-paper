# Fig. 2(b) complexity test: pre-registration (READY TO LOCK, not locked)

Status: written 22 Dec 2026. Thomas confirms before any model call. Once confirmed, this file, `tasks.json`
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
  - A curve passes a test if the number right at every held-out level but at most one falls inside
    its 95% prediction interval. The interval comes from a bootstrap of the fit, then a binomial draw.
  - "The curve passes" means it passes both tests.
  - The primary curve is the one with the higher held-out log-likelihood.
  - The staging rule uses "either curve passes".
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

## Deviations
(none yet)
