# Fig. 2(b) complexity test: REPEAT ON CORRECTED RECORDS, second lock (pre-registration)

Status: READY TO LOCK (not locked; nothing in this folder has been run)

Thomas locks it with `lock.sh` before any model call. From the lock commit, these files are frozen:
this file, `tasks.json` (sha256 starts 7863054614d374df; byte-identical to ../fig2b-cx-v2/tasks.json),
`fig2b/arms-v2.jsonl`, `fig2b/ae_groups.py`, `fig2b/cx_v2.py`, `fig2b/cx_v3_compare.py`,
`fig2b/scale_run.py`, `fig2b/scale.py`, `fig2b/run.py`, `fig2b/reference.py`, `fig2b/families.py`,
`fig2b/prompts`, `reader/llm.py` and `run_haiku.sh`. Every result is reported.

## What this is
- **A repeat of the locked Haiku run** (runs/fig2b-cx, locked 2026-12-22T23:45Z) on corrected
  records. It is reported beside the locked run, **never in its place**. Everything in
  ../fig2b-cx-v2/LOCK.md holds here unless a change is listed below.
- That folder's lock is 55050c4. The run stopped there on a harness crash, and its partial replies
  are kept unscored (../fig2b-cx-v2/STOPPED.md). This run starts from zero in a new folder.

## Changes made after the first lock (2026-12-23)
These were made with no answer of the stopped run scored or read for correctness.

1. **Unknown serious-AE counts are written as "unknown".** Under the corrected records, the two
   NCT00106535 tocilizumab records have unknown serious-AE counts, because the trial posted only a
   pooled group for each arm. They are in the pools of 113 of the 358 tasks. Two things change:
   - `scale_run.py` writes "unknown" instead of crashing (function `cnt`). Every other row's text is
     unchanged.
   - The shared prompt is `prompts/cx_common_v2.md` (option `--common`). It is cx_common.md plus one
     line that says exactly what the Lean does: saeAtMost, compSaeAtMost and saeNoWorseThan fail on an
     unknown share, and lowSae and lowExcessSae count it as 0.
   - All three arms get this prompt for every task.
   - No task, step, reference answer or scoring rule changes.
2. **Main comparison on 345 tasks.**
   - In 13 ranking tasks, one of those records is ranked by lowSae or lowExcessSae: cx-100-R-03,
     cx-200-R-02, cx-800-R-02, cx-800-R-05, cx-1600-R-00, cx-1600-R-06, cx-3200-R-00, cx-3200-R-01,
     cx-3200-R-02, cx-3200-R-05, cx-3200-R-06, cx-3200-R-07 and cx-3200-R-08.
   - Counting an unknown share as 0 can put a record with missing data at the top of a safety
     ranking, so these tasks have no meaningful right answer.
   - The main comparison uses the other 345. All 358 are run and reported beside it.
   - This rule was set after the first lock, with no answer scored or read.

## Checked for the same problem (no model)
Every field the prompt shows or the Lean uses was checked on all 358 tasks (673 records):
- favours_drug: unknown is shown as "unknown", and works fails.
- weeks: blank, and measuredWithin fails.
- Age limits: blank means no limit, as the prompt says.
- ae_threshold: never unknown.
- listed_aes: "no event table" makes aeAtMost fail.
- comparator serious-AE counts: never unknown.

Only the two records above are shown wrongly (as a crash) or counted as a value (0). In the first
locked run (runs/fig2b-cx), no serious-AE count was unknown, so no unknown was counted as 0 there.

## Planned comparisons (`cx_v3_compare.py`)
These are the same as in ../fig2b-cx-v2/LOCK.md, paired, on the **main 345** and then on all 358:
- for each arm: right answers, wrong answers accepted, abstentions and wrong abstentions;
- gated against alone, and gated against self-check, each with a 95% interval and an exact McNemar
  test.

The size curve is not tested again.

## Offline stand-in run (before this lock, no model)
All 358 tasks were run through all three arms of `scale_run.py`, with this prompt, the rows, the
parser and the Lean gate, using stand-in replies (`fig2b/cx_standin.py`). Each task got one of three
kinds of reply: right, wrong then right, or abstain. There were 1,074 runs, with no crash and no
outcome other than the replies imply. The result is in `standin.json`.

## Cost and time
About $11 and about 2 hours, as in the locked run.
