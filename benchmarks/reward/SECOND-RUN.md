# A second exploratory training (written 2026-12-26, before it is run)

**Why.** The first training met its rule for learning, but learned one fixed answer, "From 0", which is true for 25 of the
80 test pairs. The challenges allowed it: a fixed answer could earn up to 0.49. Two causes:
- in most pairs one arm was better on both counts, so the claim was simply true from 0, or never;
- only one end of the claim was open, so a safe answer always earned something.

It also explains the plateau. Once all 8 tries at a challenge are the same, they earn the same, and GRPO learns nothing more.

**What is changed.**
- Only pairs with a trade-off, which can be seen in the table: R01 has more other side effects, R02 more serious problems.
- The claim has two open ends: `Between lo hi` says that R01 does more harm at weight lo, and no more harm at every weight
  from hi up. So the change lies between them.
- The reward is (lo + 1) / hi: 1 for the exact change, a half if hi is twice as large. Nobody needs to know where the change is.
- The weight is counted in tenths, so that the change is spread over many values.
- The prompt has one finished example, since the claim is new to the model.
- 200 steps instead of 100. The early stop, at step 100, looks at the average reward, because a more daring claim can be
  worth more and be refused more often.

**Checked beforehand.** On the 200 test challenges, the best of ALL fixed answers, over every lo and hi, earns 0.11 on average
(`Between 21 40`); on the 800 training challenges 0.11 too. The exact answer always earns 1. The best fixed answer is found by
arithmetic (`solve.py`), after confirming with Lean on 12 challenges that the arithmetic gives the exact change.

**Gate.** The untrained model must settle at least 10% of the test challenges in 8 tries. Otherwise the notebook stops before
training. I advise making this the last version, whatever it gives (Thomas decides).

**What counts as success.** The average reward of a try on the 200 test challenges is higher after training than
1. the untrained model's, and
2. the best fixed answer's, picked on the same test challenges,

each in both trainings, with the 95% interval of the mean difference above zero. Since no fixed answer reaches it, a model
that passes 2 must take its numbers from the table.
**If only 1 holds,** the model learned to write acceptable proofs, not to read the table. **Otherwise** it isn't shown.
Also reported: the exact changes proved, and how many different claims were accepted.

**It stays exploratory.** The design was changed after seeing the first result, and the paper reports both runs.

**Note, 2026-12-26 03:03 UTC, before any result.** Thomas started the same notebook twice: with Save & Run All (Kaggle Version 4,
running at 03:01 UTC), and in an interactive session, probably at about the same time. The interactive copy was stopped at step 22
of 200, after about 1.5 hours. It is a duplicate, and only its step counter was reported, no rewards. **Version 4 is the run that
counts.** At that pace, much slower than the first run (100 steps in 1.3 to 1.4 hours), a training may end at the script's time
limit before step 200. It is scored as it is.
