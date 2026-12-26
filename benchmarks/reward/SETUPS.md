# Which setup can use the table? Log of every setup tried

Reopened on 2026-12-26: Thomas is willing to continue for a bit, to see if anything works.

**What was wrong with the old setup.** Our code started every reply with `theorem claim :`, so the model had to name its two numbers
before it could work anything out. That was our choice, to save time. The change point needs a subtraction and a division, so the
training could mostly teach better guessing. All replies in the saved tries of the second run start that way.

**Rules.**
- Setups are tried and changed freely on practice challenges, drawn from the training half of the trials. Every one is logged here,
  also those that fail.
- A success only counts on test challenges that no setup was chosen on, with the rule written before the run.

## Check 1, without training (written before it is run)

60 practice challenges (`practice-1/`), 8 tries each. The best fixed answer, picked on these same 60, earns 0.156.

| Setup | Model | What it is asked |
| --- | --- | --- |
| numbers first | Kimina-Prover-Distill-1.7B | as in the second run, for comparison |
| works first | Kimina-Prover-Distill-1.7B | a few lines of working, then the theorem |
| works first, shown how | Kimina-Prover-Distill-1.7B | the same, and the example shows the arithmetic |
| works first | Qwen3-1.7B, a general model | as above |
| works first, shown how | Qwen3-1.7B | as above |

**Rule for going on.** A setup qualifies if it works first, and either its average reward of a try is above the best fixed answer's,
or at least 5% of its tries prove the exact change. The one with the highest average reward is trained. If that is already above
0.8, there is little left to learn, and the challenges are made harder instead. If none qualifies, nothing is trained with these.

**What "shown how" costs.** If the example gives the arithmetic, a success means that the training made the model carry out a method
it was shown more reliably. It would not mean that the model found the method. If "works first" qualifies without it, that is the
stronger result, and both are reported.

| Result | Average reward | Exact change, % of tries | Accepted, % |
| --- | --- | --- | --- |
| not run yet | | | |
