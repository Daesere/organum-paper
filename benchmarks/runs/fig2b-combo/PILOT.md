# Fig. 2(b) search pilot (not locked; offline-built 2026-12-23)
Design and go/no-go: ../fig2b-search/DESIGN-draft.md (option B, records only). tasks.json sha256 starts ce70634390c9e669
(60 tasks, seed 20261228). Built by `python3 combo.py tasks ../runs/fig2b-cx/tasks.json ../runs/fig2b-combo/tasks.json`.

Offline checks (offline-test.json, no model): 60/60 reference answers kernel-proved; 217/217 wrong
answers rejected (second best 43, decoy 54, "none" when one qualifies 44, a pick when none qualifies 16,
an unlisted id 60); the Python scorer agrees with the kernel on all 277; fake-model runner test passes
(retries only in self-check and gated, unreadable replies never count, usage limit stops the run).
Standard axioms only.

Run on Thomas's machine: run_pilot.sh (smoke on 2 tasks per arm, then 60 x 3 arms, then the score).
About $3 at list price.
