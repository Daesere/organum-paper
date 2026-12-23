# Correction to SCORED.md (2026-12-23 ~18:30Z; SCORED.md and score-resolved.json are left as scored)
Found by the formalisation thread's Lean recount (`Results/Again.lean`, claude/project-thread-pkblgk)
and checked here.

1. **Unusable vs wrong action.** The written rule (item 4: an id that matches no record stays
   unresolved and is "unusable") also covers a full-form id that matches no record. The scorer
   (`cx_resolve_recount.py`) applied item 4 only to ids without a `|`.
   - **The case:** one answer, alone, cx-3200-F-04 (a main task). The model picked
     `NCT01217073|Omarigliptin 1 mg`, but the pool's id is `NCT01217073|Omarigliptin 1 mg (Base)`.
   - **Effect by the written rule:**

     | tasks | alone, wrong actions / unusable, as scored | by the written rule |
     |---|---|---|
     | main 345 | 7 / 1 | **6 / 2** |
     | all 358 | 7 / 2 | **6 / 3** |

     Right answers and every paired test are unchanged. The locked cx run has no such answer, so its
     resolved counts stand.
2. **Wording of the gated arm.** On the main 345, the gate **accepted 341 tasks, and 4 ended with no
   action**. In one of the 4 (cx-1600-M-08) no record qualifies, so doing nothing is right, and it is
   counted inside the 342 right. So "ended 3" in SCORED.md means the 3 that ended wrongly.
   - On all 358: 354 right, and 5 ended, 1 of them right.
   - The same reading applies to the locked cx run: 350 right, and 11 ended, 1 of them right
     (cx-3200-R-03).
