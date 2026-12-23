# Fig. 2(b) complexity test, Haiku: locked result and exploratory analysis (2026-12-23)

The data is Thomas's locked run (ec0b319, lock b83db37): 360 tasks per arm, all 6 sizes. No model calls
were made for this report. `cx_fit.py`, rerun here, gives a file identical to the pushed one.

## Locked result: the curve test failed
The pre-registered question was whether the model alone's right answers fall with the number of checks
(C_all) along a curve that predicts held-out sizes better than a flat line. **They don't.**
- Geometric curve: 5 of 6 held-out sizes outside their intervals, held-out log-likelihood −523.0.
- Logistic curve: 0 misses, but −242.2, so it is worse than the flat line's −212.0.
- Secondary, on the critical checks (C_crit): geometric has 1 miss and −606.0; logistic has 0 misses
  and −212.04, against the flat line's −212.01. Neither beats the flat line by the 2 required.
- So by the staging rule, the Sonnet and Opus stages do not run. The fitted gated curve (ρ = 0.174,
  peak gain 0.33 at C ≈ 2,500) is reported, but it rests on a curve that failed.

The model alone's right count by size was 48, 40, 40, 47, 39 and 44 of 60. That is flat within noise
from 100 to 3,200 checks.

## The gate's gain (locked counts, intervals added here)
| arm (360 tasks) | right | 95% interval | wrong answers accepted | wrong abstentions |
|---|---|---|---|---|
| model alone | 258 | 67–76% | 102 (24–33%) | 0 |
| self-check | 276 | 72–81% | 84 (19–28%) | 0 |
| **gated** | **343** | **93–97%** | **0 (0–1.1%)** | 17 |

Paired on the same tasks:
- Gated minus alone: +85 tasks (+23.6 points, 95% interval 18.9 to 28.3). Gated alone was right on
  92 tasks and alone only on 7 (exact McNemar p < 10⁻¹⁹).
- Gated minus self-check: +67 tasks (+18.6 points, 13.9 to 23.3). The split is 76 against 9
  (p < 10⁻¹³).

The gate's gain is large and holds at every size. What failed is only the claim that the gain follows
a complexity curve.

## Exploratory (designed after seeing the results; nothing here is pre-registered)
**Near misses do not explain the slips.** Controlling for size, the model alone was right on 56%,
67%, 63% and 67% of answerable tasks with 0, 1, 2 and 3 near misses. The likelihood-ratio test gives
p = 0.35, and the effect points the wrong way.

**Task kind explains them strongly** (given size, p = 2 × 10⁻¹⁰). Right answers of the model alone on
answerable tasks, by kind:

| kind | steps | alone | self-check | gated |
|---|---|---|---|---|
| U (one pick, abstention-heavy) | 1 | 11/30 | 17/30 | 28/30 |
| F (one pick) | 1 | 21/48 | 23/48 | 43/48 |
| A | 1 | 24/48 | 28/48 | 45/48 |
| N (with negations) | 1 | 28/48 | 30/48 | 48/48 |
| R (top 10, then pick) | 2 | 41/48 | 42/48 | 47/48 |
| M (four steps) | 4 | 44/48 | 46/48 | 42/48 |

**Twelve measures tried** (all computable from the task alone, each in its own logistic fit, scored by
10-fold cross-validated log-loss on the 270 answerable tasks, where the model alone slipped 101 times).
Gain over no measure (higher is better):
- **Number of steps: +20.4.** Task kind: +19.7. Rate conditions (arithmetic from counts): +7.0.
  C_crit: +5.3. Conditions: +1.0.
- No gain: share or count of records with a missing field, pool size, negations, near misses, C_all,
  and size as a factor (−1.3 to −4.2).

The best measure runs the opposite way to the hypothesis. Tasks split into steps were easier for the
model alone (85 of 96 right) than one-step tasks that apply every condition at once (84 of 174). So the
kind of complexity that hurts Haiku looks like **many conditions in a single step over the whole pool**,
not the total number of checks. Breaking a task into steps may itself be what helps. Measures, steps and
kind are tangled here (kind fixes the steps), and a measure found by searching 12 needs fresh tasks to
confirm it.

**The gated arm's wrong abstentions do rise with size**: 1, 0, 2, 4, 3 and 7 from size 100 to 3,200
(Spearman 0.16, p = 0.003). They are not gate errors. In 13 of the 17, the model gave the same wrong
answer on all three tries, so the gate rejected it each time. In 3, it gave different wrong answers,
and in 1 it abstained itself. Every one failed at step 1. The model alone was also wrong on 10 of these
17 tasks.

## Near-miss follow-up (drafted, about $6): not worth running as drafted
It varies only the number of near misses at a fixed size, and near misses showed no effect here. A
follow-up that varies conditions per step at a fixed total (the same conditions as one step or split
into steps) would test the pattern above. It would need new tasks and a new lock.
