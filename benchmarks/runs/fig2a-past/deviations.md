# Deviations from LOCK.md

1. 2026-12-23: Part A scored on its own (`fig2a/past_score_a.py`, `score_part_a.json`) before Part B's
   answers exist, because `past.py score` needs both. It runs past.py's lock check and its Part A block
   unchanged; the result is deterministic, so the full `past.py score` later repeats the same numbers.
   All 23 Part A certificate files (5,079 theorems) checked with `lake env lean` before scoring, no errors.
2. 2026-12-23: Part B's stated answers cost $37.55 (+ $0.18 smoke) against the $27 estimate. The
   estimate left out cache writes: every claude CLI call writes about 3,850 tokens of its own system
   prompt to the cache ($6.25 per M), and no call read it back (cache reads 0), which adds $11.08. Input
   ($2.86) and output ($23.61, 2,053 tokens a call on average) were as expected. No answer was missing
   (460 of 460 parse; recognition flag present on all 460).
