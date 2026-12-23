# Deviations from LOCK.md

1. 2026-12-23: Part A scored on its own (`fig2a/past_score_a.py`, `score_part_a.json`) before Part B's
   answers exist, because `past.py score` needs both. It runs past.py's lock check and its Part A block
   unchanged; the result is deterministic, so the full `past.py score` later repeats the same numbers.
   All 23 Part A certificate files (5,079 theorems) checked with `lake env lean` before scoring, no errors.
