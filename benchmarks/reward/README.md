# Training on open challenges (exploratory, never locked)

Can a model be trained on challenges whose answer nobody has worked out? A small open model writes a claim about trial
records and its proof, Lean checks it, and a stronger proved claim earns more. The model is compared with itself before
training. This is AlphaProof's loop at a small scale, without its tree search.
Design with one complete example: https://claude.ai/artifact/R3NZN4PSYg9R6q3bbgLqbi

**State (2026-12-25).** The check said STOP: 7 of 100 challenges settled, 10 needed. Thomas decided to try a training anyway, as
an exploratory run. It learned, but only one fixed answer (`RESULT-1.md`). A
second one, where no fixed answer earns much, also earned more than before training, but less than the best fixed answer (`RESULT-2.md`). These two stay
out of the paper. Reopened on 2026-12-26 to look for a setup that can use the table (`SETUPS.md`). The
third run succeeded by its rule: the exact answer in 10% of tries before, 98% and 99% after (`RESULT-3.md`; recounted from every try).

| File | What it does |
| --- | --- |
| `challenges.py` | draws open challenges from `../fig2b/arms-v2.jsonl`, without working out what is true |
| `lean_check.py` | checks a submission with Lean, and turns the proved claim into a reward |
| `prompt.md`, `examples.md` | what the model is shown; the examples only if the plain prompt settles too little |
| `train.py` | one training, or one round of tries |
| `check.py` | the short check before the lock: does the untrained model settle anything, and how long does a step take |
| `first.py`, `FIRST-RUN.md` | a first, exploratory training on `first-challenges/`, and what was written down before it |
| `second.py`, `SECOND-RUN.md`, `prompt-change.md` | a second one on `second-challenges/`, where no fixed answer earns much |
| `RESULT-1.md`, `RESULT-2.md`, `PAPER-TEXT.md` | the results, and a summary that the paper doesn't use |
| `posthoc.py`, `second-tries/` | after the fact: do a model's numbers fit their own table better than another one? |
| `setups.py`, `SETUPS.md`, `prompt-work.md` | which setup can use the table at all, without training, on `practice-1/`; the log of every setup |
| `third.py`, `levels.py`, `THIRD-RUN.md` | the third run, on `third-challenges/`: levels, a matchmaker and steep partial rewards |
| `RESULT-3.md`, `third-tries/`, `recount.py`, `unseen.py` | its result, the recount from every try, and after the fact: could the answers have been looked up? |
| `fourth.py`, `questions.py`, `asking.py`, `answers.py`, `prompt-question.md`, `FOURTH-RUN.md`, `test_questions.py` | the fourth run, on `fourth-questions/`: four kinds of question practised, three only in the test |
| `RESULT-4.md`, `fourth-tries/`, `recount4.py` | its result: better on the kinds it practised, not on the others |
| `fifth.py`, `FIFTH-RUN.md`, `modal_run.py` | the last run, on Modal: 20 kinds practised, 11 only in the test; its rule was written before it was run |
| `kinds.py`, `sources.py`, `fifth-tables.json.xz`, `fifth-questions/`, `test_kinds.py` | its kinds of question, the real tables behind them, and their tests |
| `RESULT-5.md`, `fifth-tries/`, `recount5.py` | its result: better on practised kinds and on most of the kinds it never practised, with the limits (the practice tries, 170 MB, are not in the repository) |
| `fifth-look/` | the look at real trials and papers from which the kinds come |
| `real.py` | the real run; refuses to start if a file differs from `lock.json` |
| `score.py`, `fixed.py`, `solve.py` | the scoring, the fixed submissions, and the strongest true claims (only after the test) |
| `make_notebook.py` | packs code and challenges into one Kaggle notebook |
| `test_check.py`, `test_train.py`, `tiny_models.py` | tests on a CPU, with Lean 4.37.0-rc2 and a tiny random model |

```
python test_check.py
python tiny_models.py throwaway/check.json TINY && python test_train.py TINY
python make_notebook.py check throwaway check.ipynb
```

On 60 throwaway challenges, the best single fixed submission earns 0.41 on average, where 0.93 is possible. The best of all
eight together earns 0.92, so the test scores single tries, not the best of 8.
