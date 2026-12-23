# Free analyses (Dec 23; no model calls; designed and run after the 2(b) lock, so exploratory)

1. **Gate harness test** (`fig2b/gate_test.py`, `gate-test.json`). A test of OUR harness
   (`scale_run.check`: answer → Lean statement → `decide +kernel` → verdict), not of the kernel, whose
   part is guaranteed. 42 real complexity-test tasks (one per level × kind, plus one task per kind
   whose reference abstains), 334 checks: right answers (reference, tied right picks, reordered or
   duplicated set members, right abstentions) 112/112 accepted; wrong answers (another record, one
   record left out, one too many, one swapped, unknown ids with quotes, backslashes and tabs, a pick
   when abstaining is right, an abstention when a pick is right) 222/222 rejected; 0 harness errors.
2. **Kernel time against pool size** (`kernel-time.json`, from the same checks). Median wall time per
   check: 0.5 s under 25 records, 1.2 s at 25–99, 3.8 s at 100–199, 6.8 s at 200–356 (max 44 s, with
   2 checks running at once). Time grows about linearly with the records checked (log–log slope 0.99).
3. **Fig 1 cost against library reuse** (`fig1_cost_reuse.py`, `fig1-cost-reuse.json`). COSTS ONLY:
   reader-side calls (lookup and reader tries); no judge call, verdict or library-join flag is used,
   because the author audit of the judge is still blind. 59 papers in run order.
   - Reuse grows along the run: library words reused per paper 0.72 in the first half, 1.90 in the
     second (Spearman with position 0.43, permutation p = 0.0005).
   - Cost per claim does not fall: $0.237 first half, $0.276 second half; Spearman with position
     −0.003 (p = 0.99), with words reused 0.005 (p = 0.97).
   - One reason: the lookup call reads the library listing, which grows. Lookup cost per paper went
     from $0.070 to $0.146 (input 25.5k to 54.8k tokens).
4. **Retries** (`fig2b/lean/Fig2bCurve.lean`, `retries_succeed`). With T independent attempts, each
   with n equally likely outcomes of which f fail, some attempt succeeds in n^T − f^T of the n^T runs,
   that is 1 − (1 − p)^T. Proved (axioms propext, Classical.choice, Quot.sound), with the worked case
   p = 0.6, T = 3: 936 of 1000.
