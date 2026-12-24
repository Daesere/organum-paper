# Deviations from the lock (Haiku repeat, second lock 4c2b5e1)

## 1. WSL crash during the full stage (2026-12-23, before 06:25Z)
- **What happened.** On Thomas's machine, WSL crashed while the three arms were running together. The
  arXiv practice read was running beside them. The likely cause is memory, but nobody has checked.
  The smoke stage had passed.
- **Saved at the crash.** Results were saved for 358 tasks in prompt, 350 in gated and 289 in
  selfcheck, out of 358 each. Nothing was scored, and no answer was read.
- **Resuming.** The locked runner resumes by design: `run_haiku.sh` says "run this script again to
  resume", and so does `scale_run.py`'s docstring. A task counts as done when `results/ID.json`
  exists, and the runner writes `replies/ID.json` before it. Each file is written to a temporary file
  and then renamed. So the resume uses the same locked command, with these additions:
  1. Before resuming, `resume_check.py` (new, not frozen) moves aside, without deleting:
     - any file a hard crash left empty or cut off;
     - any `.tmp` file;
     - any replies file without a whole result.

     It logs each of those tasks in `ARM/crash-log.json`, and they rerun from their first step. It
     checks only whether files parse; it prints no reply or result. This step matters because the
     runner would treat an empty result file as done, and its final summary would then fail.
  2. **Tasks in flight at the crash** (up to 4 per arm) had nothing saved, so they rerun from their
     first step. Their unsaved first tries were never written by the runner and are not read. These
     tasks are therefore a fresh first try, logged here. There are at most 4 per arm (the locked
     workers setting), and the saved files cannot tell which tasks they were.
  3. **Cost.** The calls lost in the crash are not in the result files' `usd`. The total will be
     slightly low, and that is disclosed.
  4. **Logs.** The full-stage logs (`*-claude-haiku-5-5.log`) of the crashed run are backed up before
     the resume, because `run_haiku.sh` overwrites them.
- **Tested offline.** The test used a deterministic fake model and the real Lean gate, on 60 tasks in
  the selfcheck and gated arms.
  - Both runs were killed with `kill -9`, and the gated arm's files were then damaged: one empty
    result, one cut-off replies file, one result deleted, and one `.tmp`.
  - `resume_check.py` moved the 6 bad files and logged 3 tasks.
  - The resumed runs gave replies, results and `actions.json` identical to an uninterrupted run, in
    both arms.
  - The kill also left two `tmp*.lean` files at the repo root. These are the gate's temporary checks,
    deleted only when a check finishes normally, which explains the stray `tmpjy1ecpmm.lean`.
- **Memory on the resume** (the setup is not changed):
  - nothing else runs: no reader, practice run, Lean or lake;
  - only the gated arm runs Lean, at most 2 checks at once, as locked;
  - the prompt arm has nothing left, so the full stage only calls the model for gated (8 tasks left)
    and selfcheck (69 left).

## 2. Second WSL crash, and the cause (2026-12-23, about 01:30 local)
- **What happened.** The resume, using the locked `run_haiku.sh` after `resume_check.py` found nothing
  to move, crashed WSL again just after "smoke passed; full stage, three arms at once". It added no
  results. Nothing else was running.
- **Cause.** Both crashes were fatal CPU machine checks on Thomas's computer, not out-of-memory
  events. The panic files show "Machine Check Exception: 4 Bank 0: b200000080060001 … Processor
  context corrupt … Kernel panic - not syncing: Fatal machine check", on virtual CPUs 12 and 1. That
  is a hardware or firmware fault, not a fault in the workload.
- **Saved state.** The partial replies were committed unscored as 30411bc. The integrity check
  (2026-12-23 07:10Z, structure only, nothing read or scored) found:
  - all 997 result and 997 reply files parse with their fields;
  - no `.tmp` files and no reply without a result, so `resume_check.py` moves nothing;
  - the frozen files are unchanged since the lock commit 4c2b5e1.
- **Left to run.**
  - Selfcheck: 69 tasks (1600-M ×10; 3200 A, F, M, N, U ×10 each; 3200-R ×9). Selfcheck calls no Lean.
  - Gated: 8 tasks, all 3200-M. Prompt: none.
- **Memory measured here** for gate checks built exactly as `scale_run.check` builds them (step 0,
  reference answer). Each figure is the peak memory of one check:

  | tasks | peak memory | time |
  |---|---|---|
  | 3200-M | 5.9–9.3 GiB | 31–52 s |
  | 1600-M | 1.7–2.5 GiB | |
  | 800-M | under 1 GiB | |
  | other kinds at 3200, step 0 | under 0.8 GiB | |
  | later steps | under 0.6 GiB | |

  The locked `--lean-jobs 2` can therefore reach about 19 GiB at once for the gated arm's last 8 tasks.
- **Effect on results.** None expected. Results don't depend on the machine: the kernel check is
  deterministic, and model calls go through the same pinned CLI.

## 3. How the run was finished (2026-12-23, Thomas's computer)
- **The intermediate run.** After the partial replies were committed (30411bc, 01:58 EST), the locked
  `run_haiku.sh` was started again on the same computer. By the time of the next check, selfcheck had
  351 and gated had 358 results.
  - That run's own `run.json` was overwritten by the next run, so how it ended isn't recorded.
  - Its result files are whole: `crash-log.json` at 03:42 EST moved nothing in any arm.
- **The final resume.** It started at 03:42 EST with `resume_check.py` (nothing to move), then ran the
  unchanged locked `run_haiku.sh`. Selfcheck's last 7 tasks finished at 04:02:43, with exit code 0 and
  no stop. It was committed and pushed automatically (5526fab).
- **Final counts.** 358 results in each arm. The frozen files are unchanged since the lock commit
  4c2b5e1.
- **Run settings.** The client was `claude CLI 2.1.353 (Claude Code)`, with workers 4 and lean-jobs 2,
  as locked.
- **Cost.** The list price in the result files totals $10.96: prompt $1.87, selfcheck $6.27, gated
  $2.82. Calls lost in the crashes are not counted (deviation 1).
- **Tasks rerun from their first step.** These were only the tasks in flight at each crash: at most 4
  per arm per crash. They are not identifiable from the saved files.
