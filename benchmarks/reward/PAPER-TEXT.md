# Text on both exploratory trainings, for the paper (NOT used)

Thomas decided on 2026-12-26 that the training runs don't go in the paper. Kept as a short summary.

**Main text.** "In two exploratory runs, a 1.7B open model was trained with Lean's check as its only reward, on challenges about
trial records whose answers were not worked out beforehand. Both runs raised the average reward of an attempt on new challenges
(from 0.025 to 0.313, and from 0.025 to 0.069), so the check worked as a training signal. In neither did the model earn more than the best fixed
answer that ignores the data (0.488 and 0.110), so we have no evidence that it learned to use the records. Every rewarded claim
was proved; what fell short was our challenges and this small training, not the check."

**Supplement.**
- Before the first run, a check fell short of our own threshold: 7 of 100 challenges settled, 10 needed. We trained anyway, and call
  both runs exploratory for that reason. Success was written down before each run.
- First run: 80 pairs from unseen trials, two trainings of 100 steps, both 0.313 (difference to before 0.287, 95% interval 0.193 to
  0.385). Both ended on one answer, "from weight 0 up", true for 25 of the 80. The best fixed answer earned 0.488 (difference -0.175,
  interval -0.363 to 0.025).
- Second run, changed after seeing the first so that no fixed answer earns more than 0.110: 200 pairs with a trade-off, the model names both ends of
  the interval in which the balance changes, and earns more the narrower it is. The trainings reached 0.078 and 0.061 (mean difference
  to before 0.045, interval 0.031 to 0.060; to the best fixed answer -0.041, interval -0.075 to -0.007). One stopped at a time limit
  after 179 of 200 steps. One ended on a single answer; the other varied its answers, but earned less than always giving a typical
  one of them would (0.087). No attempt proved the exact change.
- Limits: one small model, two trainings per run, one narrow kind of challenge, 100 to 200 steps. Larger trainings were not tried.
