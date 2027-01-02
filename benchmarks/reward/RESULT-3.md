# Result of the third exploratory training (Kaggle, 2026-12-27): SUCCESS, by the rule in `THIRD-RUN.md`

From `third-tries/summary.json`, the file that Thomas sent. 200 test challenges, 4 tries each.
**Recounted on 2026-12-27 from every saved try (`recount.py`, `third-tries/`): everything below matches.**

| | Before | Training 1 | Training 2 |
| --- | --- | --- | --- |
| Tries that prove the exact change | 78 of 800 (9.75%) | 782 of 800 (97.75%) | 791 of 800 (98.9%) |
| Average reward of a try | 0.099 | 0.978 | 0.990 |
| Tries accepted by Lean | 10.9% | 97.9% | 99.1% |
| Different claims among the accepted | 60 | 116 | 117 |
| Replies without a complete theorem | 31.4% | 0.5% | 0.1% |
| Steps done, until the time limit | | 73 (6.8 h) | 89 (6.8 h) |

- **Against before:** +0.885, 95% interval 0.862 to 0.906, both trainings higher. Holds.
- **Against the best fixed answer** (`Between 41 50`, 0.057): +0.927, interval 0.903 to 0.948, both higher. Holds.
- **Way of asking:** "work", the one with the least help. The prompt asks for the numbers to be worked out first. Its example shows a
  finished claim and proof, and not the arithmetic.

This run was exploratory. Its rule for success was written before it was run. It follows two trainings whose models did not learn to
use the table (`RESULT-1.md`, `RESULT-2.md`) and two checks without training that said STOP (the first check, and check 1 in `SETUPS.md`).

## What a sceptic would ask

**Was the entry rule applied as written?** Yes. The first way of asking whose average reward lies between 0.10 and 0.80 is used.
"Work" had 0.109 on 48 practice challenges, 192 tries. That is a narrow pass: on the test, the same untrained model earned 0.099. Had it missed,
the rule would have chosen "worked" (0.219), so a training would have followed either way, but with the arithmetic shown.

**Are the test challenges new?** The trials are: 52 in the test, 100 in the training, none in both. The arithmetic mostly isn't. Only the
two differences matter for the answer, and 167 of the 200 test challenges have the same two differences as some challenge in the
training's pool of 3,000. The answer itself occurs in the pool for 193.

**So could the model have learned a table of answers?** No. The trainings were given 451 and 541 different challenges of the 3,000
(`tries.jsonl`), and none of the test. On test challenges that couldn't be looked up, it was as good as on the others:

| Test challenges where | Training 1, exact | Training 2, exact |
| --- | --- | --- |
| the two differences were not in this training | 332 of 344 (96.5%), 86 challenges | 366 of 368 (99.5%), 92 challenges |
| the two differences are nowhere in the 3,000 | 129 of 132 (97.7%), 33 challenges | 131 of 132 (99.2%), the same 33 |
| the answer was not in this training | 123 of 128 (96.1%), 32 challenges | 166 of 168 (98.8%), 42 challenges |
| the division has a remainder | 335 of 348 (96.3%), 87 challenges | 346 of 348 (99.4%), the same 87 |

These counts replace the lower bounds that stood here before (`unseen.py`), which were 94% and 97% for the first row, and 86% and 93% for the second.

All are within the range of numbers seen in training. Nothing was tested outside it. This check was thought of after the result.

**Can the reward be earned without solving the challenge?** We found no way. We write the statement, the model's text is only the proof below
it, and Lean refuses false claims. The full reward needs hi = lo + 1, which is true at one place only. The best fixed answer earns 0.057.
22 ways to cheat were refused before the run (`test_check.py`). The models' numbers earn 0.98 and 0.99 on their own table and 0.012 on another one.

**Was the untrained model just badly asked?** Partly, and this is the strongest objection.
- It already knew the method. Its accepted replies set up the inequality and divide, as the trained ones do.
- It mostly copied. Of its 549 replies with a complete theorem, 251 name the example's own numbers, 59 and 60, and 90 name the right ones
  (78 of them with a proof that Lean accepts). After training, 784 of 796 and 791 of 799 name the right ones. So finishing the reply explains only a small part.
- 31% of its replies had no complete theorem within 1,000 tokens. Even if all of these had been right, it would have been exact in
  41% of the tries at most.
- With the first words of the arithmetic written for it, the same untrained model was exact in 43% of tries (48 practice challenges, not the
  test). So the training did more than better asking did, in the ways we tried.

**Does it need Lean?** The run doesn't show that. The answer is one division, and a short program finds it. A training with
that program's answers as the reward was not run, and might do as well. What is true is that the reward was computed without
the right answer: Lean checked the claim, and the claim's own numbers set the reward. The right answer was only used for the scoring. The practice
pairs were drawn so that an exact change exists.

## What it supports

- A small open model (Qwen3-1.7B), with Lean's check as its only reward, came to prove the right number reliably on challenges from unseen
  trials, on free hardware, in two trainings out of two.
- It learned to carry out a method it already had, reliably and to the end. It did not have to be shown the arithmetic.

## What it doesn't support

- That the model learned a new method, or to reason about data in general. This is one kind of challenge, with one step of arithmetic.
- That Lean's reward is better than another reward, or that it is needed.
- That levels, matchmaker, steep reward, model or longer limit made the difference. They were changed together.
- Anything about harder challenges, other kinds, other models, or what the model got worse at.

## The recount

Lean 4.37.0-rc2 checked all 2,400 test replies again on another machine, from the replies' own text and this folder's copy of the challenges, also the refused
ones. No verdict differs from the saved one. The same holds for the 576 tries of the entry check, and for 600 tries drawn at random from the 10,368 of
the trainings. The right answers were worked out a second time, by trying each weight. The best fixed answer, the differences and
their intervals come out the same. The counting is a Python program's, not a theorem in Lean.

## Other steps

**Not planned, only described:** the saved adapters could be tried on challenges with larger numbers than in training, and on a different
   kind of claim. A training with the program's answer as the reward would show whether Lean's check costs anything as a signal. Each needs a new run.

## Draft for the paper (not used; whether it goes in is Thomas's decision)

> In an exploratory test, we trained a small open model (Qwen3-1.7B) with Lean's check as its only reward. Asked for the exact weight
> at which one trial arm stops doing more harm than another, it proved the right one in 10% of tries before training, and in 98% and 99% after
> two separate trainings, on 200 comparisons from trials not used in training. The rule for success was written before this run, but
> the run followed two trainings that failed and two checks that stopped, and it covers one model and one narrow kind of
> challenge, whose answer a short program can also compute.
