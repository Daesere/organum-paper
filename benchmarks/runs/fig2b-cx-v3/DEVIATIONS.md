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
