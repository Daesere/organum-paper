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

### Result (Kaggle, 2026-12-27, commit 7c243cf, 0.72 hours): STOP, by the rule

480 tries per setup; `practice-1/summary-1.json` is the file that Thomas sent.

| Setup | Average reward | Exact change, % of tries (5 needed) | Accepted, % | Settled in 8 tries, % | Different claims accepted |
| --- | --- | --- | --- | --- | --- |
| best fixed answer | 0.156 | | | | |
| Kimina, numbers first | 0.020 | 0 | 3.8 | 15.0 | 4 |
| Kimina, works first | 0.004 | 0.4 | 0.4 | 1.7 | 1 |
| Kimina, works first, shown how | 0.008 | 0.8 | 0.8 | 3.3 | 1 |
| Qwen, works first | 0.010 | 1.0 | 1.0 | 8.3 | 5 |
| Qwen, works first, shown how | 0.039 | 3.8 | 4.0 | 28.3 | 15 |

**Qwen, shown how, uses the table in some tries.** 18 of its 19 accepted tries prove the exact change, with 15 different claims, among
them 529 to 530. No fixed answer gives that. It still misses both parts of the rule.
**Kimina only repeats the example.** All its accepted claims are 59 to 60, true for 2 of the 60 challenges.

### Two faults of the check itself, found afterwards

Both make right answers count as nothing. How often they did can't be said from the summary, which shows only the first 1,200
characters of a few replies.
1. **The length limit.** A reply stops at 600 tokens, a limit set for proofs without working. All 12 of Qwen's shown replies reach
   the summary's cut, several while still working, and Qwen's replies average about 1,370 characters. A reply that is cut before or inside
   the proof earns 0. This is the likely reason why Qwen's reply to train-change-0000 was refused: it works out 39 and 40, which
   is right, and is still explaining at character 1,200.
2. **Which theorem is taken.** The code takes what follows the last `theorem claim :`. If a right proof is followed by an unfinished
   second one, or by those words in a sentence, it is refused (confirmed with a made-up reply). At least one of Kimina's shown replies
   has several theorems.

**The rule stays as it was, and so does the STOP.** A next check would be a new, logged setup: Qwen only, a limit of about 1,500 tokens,
and the last complete Lean block with the theorem instead of the last mention. Its rule would be written before it is run. That
became part of the third run.

## Setup 6: levels, a matchmaker and steep partial rewards (third run)

Described in `THIRD-RUN.md`. It includes a second check of the ways of asking, on 48 other practice challenges, and trains only if that passes.

**Result (2026-12-27): SUCCESS, by its rule.** Exact change in 9.75% of tries before, 97.75% and 98.9% after. What that does and doesn't mean is in
`RESULT-3.md`.

## Setup 7: several kinds of question (fourth run)

Described in `FOURTH-RUN.md`. Four kinds are practised, three are only in the test.

**Result (2026-12-28): practised kinds only, a no by its rule.** 24% to 74% and 79% on practised kinds, 14% to 14% and 17% on new ones (`RESULT-4.md`).

## Setup 8: twenty kinds from real results, a larger model (fifth run, the last)

Described in `FIFTH-RUN.md`. Qwen3-4B, 20 kinds practised, 11 only in the test, replies of up to 2,000 tokens, on Modal.

**Result (2027-01-01): SUCCESS, also on kinds it never practised.** Average reward on those 0.325 to 0.626 and 0.610 (best shortcuts 0.455), on practised kinds 0.525 to 0.814 and 0.820
(`RESULT-5.md`, with what it doesn't show). Three of the eleven new kinds don't beat their shortcut in both trainings.
