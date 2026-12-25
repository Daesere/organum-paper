# Training reward test: lock (DRAFT, not locked)

Open until the checks have run: **level**, **steps** (100 or fewer), **model** (1.5B, or 3B by the fallback rule), the
exact versions of the two models, `longest_part_hours`, and **the sentence Thomas wants in the paper**.

**Checks (throwaway questions).** The level whose share of right answers is closest to 40% is used, if it is between 20
and 60%; a tie goes to the easier one. If the easy level is under 20%, the 3B model is tried once by the same rule.
Otherwise the test stops. If the six trainings need more than 25 hours, all are shortened equally; under 50 steps the
test stops. No other setting is changed after the checks. If a check fails for a technical reason (out of memory, a
version clash, unreadable replies), the fix is written here before it is run again.

**Questions.** `questions.py draw train LEVEL 800 reward-real-1` and `draw test LEVEL 500 reward-real-1`, drawn only
after the lock. No trial is in both. Lean proves all verdicts before anything is trained.

**Trainings.** `settings.json`: GRPO, 8 questions a step, 8 answers each, reward 1 or 0, no other reward (none for form).
Seeds 1, 2, 3; the two rewards see the same questions in the same order for a seed. The last step's model is used, never a
better one from the middle. A training that stops for a technical reason starts again from the beginning with its seed.

**Answers.** The last `ANSWER:` line with a record code or NONE. No readable answer = wrong, and counted.
Lean's reward = Lean's verdict. The judge's reward = whether "Yes" is likelier than "No" after `judge-prompt.md`.

**Scored once** (`score.py`), on one greedy answer to each of the 500 test questions:
1. right answers: Lean's model against the untrained one (main), Lean's against the judge's, the judge's against the untrained.
   "Ahead" = higher in all three trainings, and the 95% interval of the mean difference is above zero.
2. wrong answers that were rewarded, and right answers that weren't, during training, per reward.
3. the judge's reward and the true share of right answers over the training, to see whether they come apart.

**Second judge** (optional, under $1): Claude Haiku 5.5 judges 2,000 of the saved training answers, about a sixth from each of
the six trainings, drawn with seed `reward-second-judge`. The share of wrong answers it accepts is reported beside the 8B
judge's. No training. Its script isn't written yet.

**Reported whatever comes out**, with the reading of each result fixed in the design's table.
**Not claimed:** that Lean beats an answer key (it is one here), that the model learned to write proofs, or that this holds
for other models, questions or judges.
