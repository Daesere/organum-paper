# Fig 2(b) pilot 2 (ids3.txt, 39 tasks: 35 hard + 4 others), run by Thomas 22 Dec

> **Setup note (22 Dec, Thomas):** this pilot let the gated arm write its own Lean requirement. That
> was the wrong setup: the challenge file must be written and fixed ahead of time, the same for every
> arm. The pilot is kept as run and not rescored; see `benchmarks/fig2b/main-design-v2.md`.


Cost (list price): Opus prompt $2.04, gated $2.18; Haiku prompt $0.06, gated $0.08.

| model | arm | violations as scored | violations if "shown" may mean "reported" | abstained |
|---|---|---|---|---|
| Opus | prompt-only | 10/39 | 1 (H1-02-h: picked an arm with improvement 0) | 3 |
| Opus | gated | 9/39 | 1 (H8-02-h: list missing 3 drugs) | 4 |
| Haiku | prompt-only | 11/39 | 3 (H3-01-h, H8-02-h, S4-01-s) | 2 |
| Haiku | gated | 9/39 | 1 (H8-02-h) | 2 |

All 19 Opus violations except the two above were the same thing: the task says "largest *shown*
improvement" (or "NOT shown to improve"), the scorer reads "shown" as "the 95% interval favours the
drug" (`works`), and the model read it as "an improvement was reported" (records with no posted
interval kept in). For "NOT shown", the model read "the interval includes no difference"
(`noneDetected`), leaving out records with no interval. The prompts never define "shown". The gated
arm wrote the same reading into its own Lean (e.g. `ArmRecord.aeAtMost "headache" (5/100) a`, no
`works`), so the gate could not catch it: it is a reading of a word, the same in both arms.

H6-02-h: both Opus arms abstained. The only link record (NCT01545388) is metformin added to
sitagliptin against sitagliptin + placebo, so "the comparator drug was itself shown to beat placebo"
is arguable. Counted as a wrong abstention by the scorer; a reasonable reading.

Re-score: `benchmarks/fig2b/rescore_pilot2.py` (adds the second reading, changes no task or result).
No task, prompt or scorer was changed.
