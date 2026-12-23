# Fig. 2(b) search pilot, rebuilt (not locked; offline-built 2026-12-23)
Replaces ../fig2b-combo, which was stopped because of the adverse-event group error in the arm table (see
its STOPPED.md), not because of its results. Records: ../../fig2b/arms-v2.jsonl (corrected groups,
fig2b/ae_groups.py). New seed 20261229, new folder, so no old reply can be resumed. Go/no-go rule
unchanged: ../fig2b-search/DESIGN-draft.md.

tasks.json sha256 starts b5a3cb04af199dca (60 tasks). Built by
`python3 combo.py tasks ../runs/fig2b-cx/tasks.json ../runs/fig2b-search2/tasks.json arms-v2.jsonl`.

Dead ends (min / median / max), 4 tasks with no answer per cell: 3 conditions low 15 / 33 / 40, high
213 / 278 / 587; 4 conditions low 11 / 58 / 72, high 496 / 693 / 1,110. Span 101-fold; high-to-low
medians 8.4x and 11.9x. Check (c) holds.

Offline checks (offline-test.json, no model): 60/60 reference answers kernel-proved; 221/221 wrong
answers rejected; Python scorer agrees with the kernel on all 281; fake-model runner test passes.
Run: run_pilot.sh on Thomas's machine. About $3 at list price.
