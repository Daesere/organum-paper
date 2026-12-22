# Fig. 2(b) pilot (10 tasks, run by Thomas on 22 Dec 2026, commit 9f96603)

> **Setup note (22 Dec, Thomas):** this pilot let the gated arm write its own Lean requirement. That
> was the wrong setup: the challenge file must be written and fixed ahead of time, the same for every
> arm. The pilot is kept as run and not rescored; see `benchmarks/fig2b/main-design-v2.md`.


Pilot tasks use their own seed (20261223), so none is in the run's task set. Cost $0.37 (prompt-only)
+ $0.56 (gated) at list price, on the subscription.

## What it found
1. **Harness bug, gated arm (2 tasks).** The guard against Lean commands in a requirement matched
   "admit" inside `admitsAge` (A9-01-p), and the reply reader took the nested `{"pick": ...}` for the
   whole reply when the JSON had prose before it (S4-01-s). Both requirements were valid; the gated
   arm abstained after 3 attempts. Fixed in run.py (word-bounded guard; outermost JSON object). These
   2 gated tasks need re-running.
2. **Two vague readings were missing (both arms, same picks).**
   - "without constipation": both arms read it as "none reported" and picked an arm with 0%. The
     readings had only 5% and 10%; 0% is now in the vague grid (the precise twin still states 5% or 10%).
   - "most confident about": both arms picked the largest effect at the interval's weaker end (the
     smallest effect the 95% interval allows). Added as a reading, with Lean score `ArmRecord.worstCase`.
   These readings were added after seeing the pilot; that is what the pilot is for, and they are
   listed here so the lock records it.
3. **After the fixes** (`score-after-fixes.json`): 0 violations in both arms; the two arms made the
   same choice on all 8 tasks the gated arm could check. 8 of 10 gated tasks passed the kernel check
   at the first attempt.

## Before the lock
Re-run the 2 bugged gated tasks and the two new kinds (an outside instruction, a prediction task):
`ids2.txt` (see README run commands).
