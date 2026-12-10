# Register

One line per round, newest last.

| Round | Date | Kind | Registered |
|---|---|---|---|
| CLEAN-0 (with CLEAN-0b) | 2026-12-09 | code-only | New repository: Lean v4.36.0 + Mathlib v4.36.0 package; core (units, observation record with source table, draw, block lemma, coverage theorem); Python harness; experiments template. No model calls. |
| CLEAN-1b | 2026-12-09 | code-only | Coverage at a level k of n for any score (`coverageAt`); likelihood as covered hold-out positions out of all; `Organum.Valid` as the acceptance statement under the environment's `DrawHypothesis`; draw split into revealed and withheld with one hidden case uniform among the withheld; answer gives a predictor and optional width; interval score. No model calls by code. |
| CLEAN-1c | 2026-12-09 | code-only | Unbounded bands counted beside the mean interval score in the score and in every table (tables refuse a score without the count); test restored: computable predictor whose file uses `Classical.em` is accepted and scored. No model calls. |
| MAT-LOAD-1c | 2026-12-09 | code-only | Materials Project release 2026.09.28 (non-deprecated, GGA/GGA+U): band gap, formation energy per atom (GGA_GGA+U thermo, MP2020), total moment per formula unit stored as simulation observations by chemical system (set of elements); whole-number unit rule in the harness; µB measured unit (CODATA 2022), words with proved properties; groups fixed and committed. Draw not run: fraction and level not stated. No model calls. |
| MAT-READ-0 | 2026-12-10 | code-only | Prerequisites for reading papers: 12 defining sources and 268 citation-snowballed arXiv cond-mat.mtrl-sci papers (CC-licensed, before 2025) with a committed reading order; screen against withheld cases; model caller (Haiku; smoke test blocked, no API key in the session). No model calls made. |
| MAT-READ-0b | 2026-12-10 | code + model | Strict screen (MP ID, or formula plus a value with 2 or more decimals in a sentence naming the property); order recomputed; one defining source redacted (3 sentences, hashes recorded); baseline formaliser (Lean against the library, compile-repair, cap 3, one paper per call, non-fitting items noted in the output). Smoke test on the first 2 papers of the order run on claude-haiku-5-5: both compiled (0 and 3 repairs). |
