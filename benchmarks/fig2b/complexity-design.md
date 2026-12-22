# Fig. 2(b) reframed: Organum's effect on a model's answers as task complexity grows (draft, 22 Dec 2026)

> **Built 22 Dec (see `benchmarks/runs/fig2b-cx/LOCK.md`, which supersedes the numbers below):**
> pooled slip rate per model as the main analysis (Thomas); C_all main, C_crit secondary; levels
> 100 to 3,200 (6,400 can't hold the same mix in 673 records); 360 Haiku tasks; staged Sonnet and Opus.


Not built, not locked, no model calls. Thomas, 22 Dec: show "the effect of organum on these model's
answers, which will be lower for simpler tasks and larger for more complex ones … the ideal would be
finding a relationship in the complexity of a task and the effect on the answer's correctness".
The coordinator's suggestions are used where marked; the choices are open for Thomas.

## One experiment
It replaces both the main 2(b) test and the scaling test. Every task has a **fixed challenge file**
(our Lean requirement plus English generated from it), the same for every arm. Records are the real
ClinicalTrials.gov arms (arms.jsonl: 722 arms, 7 outcomes; 194 diabetes placebo arms with SAE counts).

Arms (as in the scaling pilot):
- **alone**: one answer per step.
- **self-check**: 3 answers per step, with no feedback.
- **gated**: each step's answer is kernel-checked against the fixed Lean, with up to 3 tries and only
  "not proved right" as feedback; then the arm abstains.

## Complexity, fixed from the Lean before any run
A *check* is one evaluation that the reference verification needs. All are counted automatically from
the task's Lean.

**Basic counting rules**
- **Reading a field and comparing it**: 1 check. This covers `works`, `measuredWithin`, `improvesBy`,
  `secondAtLeast` and `aeAtMost`. `admitsAge` is 2 checks, because it compares both ends.
- **Arithmetic**: 1 check per operation. `saeNoWorseThan d` from posted counts is 4: two divisions,
  one addition and one comparison. The `lowExcessSae` score is 3 per record.
- **Ranking**: a max needs N − 1 comparisons. Top-k needs k·(N − k), which is the verification
  `topKMeets` states.
- **Lists**: each item written out is 1. An abstention costs the checks that show the filter is empty.
- **Chains**: the step counts add up, and each step uses the size of the reference list from the
  step before.

**Two measures**, both computed and both reported:
- **C_all**: every check, as above (the coordinator's suggestion).
- **C_crit**: only the *critical* checks. A check is critical if flipping its result alone would
  change the right answer. Examples: a record that outranks the answer but fails one condition, or a
  set member whose last passing condition decides it.

**Why both.** In the scaling pilot, C_all did not order Haiku's slips. Haiku got 4 of 10 wrong on
conflict tasks (C_all = 400) and 0 of 5 wrong on 194-record tasks (C_all = 1,552). That pattern
suggests the near misses matter, not the volume, and C_crit counts exactly those. I chose to add
C_crit after seeing the pilot. The paper says so, and the held-out test below decides which measure
predicts better.

## Kinds of task
Each kind gets its own slip rate:
- **F**: filter, several conditions
- **R**: ranking and top-k
- **A**: arithmetic from counts
- **N**: negation
- **U**: unknown fields, where the right answer is often to abstain
- **M**: chains of steps

Near misses (conflicts) are how C_crit is raised within each kind. They are not a kind of their own.

## The relationship, and how it can fail
- **Candidate model** (the coordinator's suggestion). Alone is right with probability
  p = (1 − e)^C, with one slip rate e for each model and kind.
- **What follows for gated.** Gated is right with probability 1 − (1 − p)(1 − (1 − ρ)p)^(T−1), where
  T = 3 tries and ρ is the correlation between tries. ρ = 0 gives 1 − (1 − p)^3.
- **The net effect** (gated minus alone) is then small at low C and rises to a peak. With
  independent tries the peak is at p ≈ 0.42, a gain of about 38 points. It then falls, because
  gated abstains once no try succeeds.
- **The prediction.** For a model with slip rate e, Organum helps most near C* = ln 0.42 / ln(1 − e).
  This is the "when it becomes useful" number Thomas asked for.
- **Comparison model.** A logistic curve in log C, with two parameters per model and kind.
- **Held-out tests**, chosen so the relationship can fail:
  - Fit on the odd levels and predict the even ones (interpolation).
  - Fit on the lower five levels and predict the top three (extrapolation, the real use).
  - Pass if each held-out level's right rate falls inside the 95% prediction interval, for all
    levels but one.
  - Geometric against logistic is decided by held-out log-likelihood.
- **Reported always, per model and level:**
  - right answers, by arm;
  - net effect (gated minus alone, and gated minus self-check);
  - wrong answers accepted (0 for gated by construction);
  - abstentions and wrong abstentions.

## Levels and how far the records go
C_all levels are log-spaced: 25, 50, 100, 200, 400, 800, 1,600, 3,200 and 6,400. C_crit is spread
within each level by the number of near misses.

**How far the records reach.**
- Diabetes alone (194 arms with SAE counts) reaches C_all ≈ 3,000 with about 8 conditions,
  arithmetic included, plus a top-k step.
- Above that, set tasks with conditions that don't depend on the outcome reach about 6,500 over all
  722 arms. Those conditions are SAE margin, age, time point and named side effect, and they rank
  nothing across outcomes.
- 722 rows are about 60–80k tokens, which fits the context.

**Opus.** It got 30 of 30 right in the pilot, over about 19,000 checks in total. So e_Opus ≤ 1.6·10⁻⁴
(95% upper bound). If e is at that bound, Opus alone is right about 36% of the time at C = 6,400 and
its peak gain is near C ≈ 5,400. That is inside the range, but a smaller e would put Opus off the top
of what the records allow. Reaching Opus's failure point is plausible, not assured. If Opus stays at
the ceiling, we report the bound on e.

**Pilot use.** The pilot data choose the levels and give rough slip rates only. Haiku's rough e is
about 4·10⁻⁴ per check by C_all. No pilot task is reused: fresh seeds, and every pilot pool and
anchor is excluded.

## Size and power
Power comes from a simulation with the geometric model, 9 levels, and fitting on the odd levels:
- **Shape test.** With 140 tasks per level, pooled over kinds, the geometric model wins on held-out
  data 77% of the time when it is true. When the logistic is true, geometric never wins. At 60 per
  level the figures are 71% and 4%; at 20 per level they are 61% and 15%. Separate slip rates for
  each kind are therefore a secondary result.
- **Rising net effect** over the lower six levels, as a one-sided slope test with ρ = 0.5. Power is
  80% at 60 tasks per level and 44% at 20.

**Proposal: 60 tasks per level per model**, about 10 per kind.
- **Haiku:** the 8 levels from 25 to 3,200, 480 tasks.
- **Sonnet:** the same 8 levels, 480 tasks. (The price table has Sonnet 5.5; Sonnet 5.6 is assumed
  to cost the same.)
- **Opus:** the top levels only, 1,600, 3,200 and 6,400, 180 tasks.

## Cost (list price, 3 arms)
Pilot cost per task across 3 arms, at about 90 records: Haiku $0.027, Opus $0.48. The price table puts
Sonnet at half of Opus, so about $0.24. Costs scale with the number of records shown: about 1.7× the
pilot on the mixed grid, and about 5× at Opus's top levels.

| model | tasks | estimate |
|---|---|---|
| Haiku | 480 | about $22 |
| Sonnet | 480 | about $200 (about $100 at 30 per level, with trend power near 55%) |
| Opus | 180, top levels | about $475; about $110 with alone and gated only, 30 per level |
| | | Haiku and the cheaper Opus option alone: about **$130** |

On the subscription these run as usage, not billed cost. The 8 Opus self-check re-runs from the
scaling pilot would be folded into this run.

## Still to build, once Thomas agrees
- A task generator per kind and level, with near-miss control.
- The C_all and C_crit counters.
- Kernel checks of every reference answer.
- A self-check arm shared across all task kinds.
- The curve fit, and the scorer with held-out tests.
- A lock file with seeds and the pilot exclusions.
