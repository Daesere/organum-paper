# A fourth exploratory training: several kinds of question (written 2026-12-27, before it is run)

Thomas asked for a training on harder tasks that show more of what Organum can do, on realistic questions, like AlphaProof but for
empirical science and a small model. It follows two trainings that failed, two checks that stopped, and one training that
succeeded on one narrow kind of question (`RESULT-1.md` to `RESULT-3.md`, `SETUPS.md`).

## The questions

All are about recorded treatment groups of trials: patients, patients with a serious problem, and the improvement over the trial's own
comparison group. Five diseases; depression and migraine are left out (different scales; too few records).

| Kind | Question | Practised? |
| --- | --- | --- |
| choose | Among treatments that meet two conditions, which has the smallest share of serious problems, or does none meet them? | yes |
| change | From which weight on does one treatment do no more harm than another? (the third run's question) | yes |
| combine | What is the share of serious problems over all groups that got the same drug? | yes |
| unreported | How many serious problems could be missing from one record before the comparison flips? | yes |
| full | Pool each drug's groups, then pick the safest drug whose every group meets a condition, or show there is none | **never** |
| correction | A record was corrected. Does an earlier conclusion still stand, or what is it now? | **never** |
| entry | An earlier entry is proved, but its records aren't shown. With it, is one treatment the safest of all, old and new? | **never** |

The three new kinds are not equally new. "Correction" is close to "choose", "full" joins "combine" and "choose", and "entry" needs a step that no
practised kind has. In the test, the corrected numbers and the bounds of the earlier entries are made up; all other numbers are recorded.

**What Lean decides, and what it doesn't.** The program that draws a question doesn't work out its answer, except for "correction", where the earlier
conclusion is part of the question. In the kinds that ask for a choice, "nothing else in the table is better" is part of the claim, so
an accepted claim is the best one, and earns 1. In the kinds that ask for a number, the claim is a range: it earns 1 if
hi = lo + 1, and steeply less if it is wider. Lean doesn't decide whether a question matters, whether trials with different comparison groups can be
compared, or what will happen to future patients.

**A short program answers all seven kinds** (`answers.py`). It is used for the score and for the checks below, never for the reward. The point is that the model
learns without being given an answer, and not that the questions are open.

## Checks made beforehand

- On 280 questions, a proof in the form of the prompt's example is accepted for every right answer.
- On 392 claims, true and false, Lean and `answers.py` agree each time.
- What a fixed answer or a simple rule earns on the test is in `fourth-questions/shortcuts.json`.
- No trial is in both the practice and the test.

## What the notebook does by itself (11 hours at most)

1. It tests the memory with one training step on the longest questions, and takes smaller parts if they don't fit.
2. The untrained Qwen3-1.7B gets 4 tries at each of 64 practice questions, asked in two ways: "work", as in the third run, and "worked", where the example also
   shows the arithmetic, for the practised kinds only.
3. **Entry rule.** The first way whose average reward lies between 0.10 and 0.80 is used. If there is none, it stops.
4. Two trainings, seeds 1 and 2, on the four practised kinds in turn, each with three levels and a matchmaker as in the third run, until the time runs out.
5. 280 test questions, 40 per kind, 4 tries each, before and after.

Every kind has one finished example in its prompt, before and after training, also the new kinds. "Never practised" means that no training step
used that kind.

## What counts

For the 160 new questions of practised kinds and, separately, for the 120 of new kinds: the average reward after training is higher than
the untrained model's, and than the best fixed answer of each kind (picked on the same questions), each in both trainings, with the 95% interval of the mean
difference above zero.

| Result | Meaning |
| --- | --- |
| Both hold | It learned something that carries over to kinds of question it never practised |
| Practised kinds only | It learned the four drills. **For what this run is about, that is a no** |
| Neither | No success |

**One more thing to read before saying "carries over".** The untrained model often doesn't finish its reply. If the new kinds improve only because
replies get finished, that is not reasoning that carries over. So the summary also gives the share of exact answers *among replies with a complete
theorem*. If that doesn't rise on the new kinds in both trainings, the result is reported as "learned to finish its replies". Simple rules that read only
part of a question earn up to 0.65 on "full" and 0.5 on "entry" (`shortcuts.json`), so scores up to there may come from a shortcut, and will be described so. Each kind is reported by itself too, without
a rule, since 40 questions are few.

**What no result here would show:** that the model is better at science in general, that Lean's reward beats another one, or that an accepted answer is right about
future patients.

**My estimate before the run:** about 65% that the practised kinds hold, and about 40% for the new ones. In
[Reasoning Gym](https://arxiv.org/html/2505.24760v2), 3B models trained on one family of puzzles changed on other families by between -2 and +29 points. Our training is
shorter, about 20 steps per kind.
