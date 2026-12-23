# Fig. 2(b) complexity test: REPEAT ON CORRECTED RECORDS (pre-registration)

Status: READY TO LOCK (not locked; nothing has been run)

Thomas locks it with `lock.sh` before any model call. From the lock commit, these files are frozen:
this file, `tasks.json` (sha256 starts 7863054614d374df), `fig2b/arms-v2.jsonl`, `fig2b/ae_groups.py`,
`fig2b/cx_v2.py`, `fig2b/cx_v2_compare.py`, `fig2b/scale_run.py`, `fig2b/scale.py`, `fig2b/run.py`,
`fig2b/reference.py`, `fig2b/families.py`, `fig2b/prompts`, `reader/llm.py` and `run_haiku.sh`. Every
result is reported.

## What this is
- **A repeat of the locked Haiku run** (runs/fig2b-cx, locked 2026-12-22T23:45Z), on corrected
  records. It is reported **beside** the locked run, **never in place of it**. The locked run's
  counts and its failed size curve stay as they were reported.
- **Why.** After the locked run, the arm table was found to take some adverse-event figures from the
  wrong group. tables.py kept the last group whose title matched an arm, so a follow-up, extension or
  switched-over group could replace the randomised arm. The fix is `fig2b/ae_groups.py`, which writes
  `fig2b/arms-v2.jsonl` and changes 72 of 722 records. The fixed rule is in that file's docstring.
- **What is the same:**
  - the 360 tasks (ids, pools, steps);
  - the Lean and English for each step;
  - the prompts, the three arms, the model (claude-haiku-5-5), the harness (`scale_run.py`) and the
    scoring (`scale.judge`).
- **What changes:** only the records, and with them the reference answers, which are derived again
  and kernel-proved again.

## Unusable tasks (rule fixed before any model call)
A task is left out only if its reference answer can no longer be stated. That happens when a top-k
step now has a tie at its boundary. This leaves out 2 tasks, **cx-1600-R-08** and **cx-3200-R-09**, so
358 run. No other task is dropped, regenerated or selected, whatever its new size, near misses or
answer.

## How far the tasks moved (`shift.json`, no model)
- **Reference answers.** They change in 134 of 358 tasks. The final answer changes in 67.
- **Size (C_all).**
  - The ratio of new to locked size runs from 0.996 to 1.027, and 329 tasks are unchanged.
  - No task leaves its level band of a factor of 1.15.
- **Near misses.**
  - They change in 129 tasks.
  - The mean per level goes from 1.30 to 1.22, 1.33, 1.38, 1.68, 2.05 and 2.08, for sizes 100 to 3,200.
  - So the even near-miss mix no longer holds at the larger sizes.
- **Right answer is to abstain.** This holds in 79 tasks, against 89 in the locked run. Per level,
  from 100 to 3,200: 15, 14, 14, 12, 11 and 13.

## References
Every step's reference answer is kernel-checked (`decide +kernel`). There are 596 step checks in
`lean/`, made with `python cx.py lean tasks.json lean 24`, using the same Lean options as the locked
run. Standard axioms only.

## Planned comparisons (`cx_v2_compare.py`), all paired on the same 358 tasks
- For each arm: right answers, wrong answers accepted, abstentions and wrong abstentions, scored
  exactly as in the locked run.
- Gated against alone, then gated against self-check. Each is a difference in right answers with a
  95% interval for paired proportions and an exact two-sided McNemar test.
- **The size curve is not tested again.** The fit is not rerun, and no Sonnet or Opus stage runs.
- Beside the locked run, we report each arm's counts in both runs. Nothing is pooled across the two
  runs.

## Cost and time
The locked run cost $11.19 at list price and took about 2 hours on Thomas's machine, with the three
arms at once and 4 tasks at a time (self-check was the slowest). Expect about $11 and 2 hours. The
calls share the subscription's usage limit with the search pilot, and a stopped run resumes with the
same command.
