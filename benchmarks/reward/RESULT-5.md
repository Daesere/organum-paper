# Result of the last training (Modal, 2026-12-29 to 2027-01-01): SUCCESS, also on kinds it never practised

By `FIFTH-RUN.md`, written before the run. Recounted from `fifth-tries/` with `recount5.py`: Lean checked all 5,088 test replies again, and 800 practice replies drawn at random,
and no verdict changed. The result by the rule comes out the same to the last digit.
The program that knows the answers agrees with every accepted claim, in the tests and in all 60,992 practice tries.

Qwen3-4B, 424 test questions, 4 tries each. Two trainings on 20 kinds of question about tables from real trials and papers, tested on new questions of these kinds and on
11 kinds that were never practised. Lean gave every reward. The run cost $61.43 of the $80 allowed.

| Average reward of a try | Before | Training 1 | Training 2 | Best shortcuts | Against before, 95% interval | Against the best shortcuts | Holds? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **11 kinds never practised** (264 questions) | **0.325** | **0.626** | **0.610** | 0.455 | +0.293 (0.244 to 0.341) | +0.163 (0.093 to 0.230) | **yes** |
| ... 4 with a practised relative | 0.286 | 0.703 | 0.701 | 0.521 | +0.415 (0.348 to 0.480) | +0.181 (0.064 to 0.298) | |
| ... 7 with a step no practised kind has | 0.347 | 0.582 | 0.558 | 0.417 | +0.223 (0.160 to 0.285) | +0.153 (0.066 to 0.237) | |
| 20 practised kinds (160 new questions) | 0.525 | 0.814 | 0.820 | 0.431 | +0.292 (0.241 to 0.343) | +0.386 (0.302 to 0.469) | yes |

On the never-practised kinds every reward is 0 or 1, so 0.325 means that 343 of 1,056 tries were right and proved; afterwards 661 and 644 were.

Training 2 stopped at step 453 of 500, at the limit of 8.03 hours that was fixed before the first training. Training 1 did all 500 steps.

## Each kind that was never practised (96 tries each)

| Kind | Before | Training 1 | Training 2 | Best shortcut | Above the shortcut in both? |
| --- | --- | --- | --- | --- | --- |
| full (relative) | 0.27 | 0.51 | 0.62 | 0.50 (always NoDrug) | yes |
| correction (relative) | 0.20 | 0.61 | 0.95 | 0.54 (always Stands) | clearly |
| found (relative) | 0.56 | 0.95 | 0.82 | 0.29 (always Found 2) | clearly |
| rises (relative) | 0.12 | 0.74 | 0.41 | 0.75 (fall of the counts) | no |
| entry | 0.52 | 0.32 | 0.32 | 0.62 (always NotSettled) | no |
| tips | 0.14 | 0.76 | 0.57 | 0.29 (difference of the counts) | clearly |
| impossible | 0.31 | 0.62 | 0.47 | 0.42 (always AllPossible) | yes |
| agree | 0.22 | 0.19 | 0.54 | 0.29 (always Agree 3) | no |
| reversed_pairs | 0.17 | 0.65 | 0.48 | 0.42 (always Reversed 1) | yes |
| matters | 0.40 | 0.70 | 0.75 | 0.46 (highest share) | clearly |
| pooled | 0.68 | 0.83 | 0.77 | 0.42 (always Higher 2) | clearly |

"Clearly" means that the interval of that kind's difference is above zero too. With 24 questions a kind, these intervals are wide.

## What could make it look better than it is

Apart from the kinds by themselves and the share of finished replies, these checks were thought of after the run.

- **Three of the eleven kinds don't beat their shortcut in both trainings**: rises, entry and agree. Entry got *worse*. Before, it was right only where the answer is "the entry can't
  settle it", and never on the 9 questions with another answer. After, it finds some of those (14% and 72% of tries), and loses more of the others.
- **One kind doesn't carry the average.** Leaving out any one of the eleven, both conditions still hold in both trainings. If the kinds are redrawn as well as the questions,
  as if they were a sample of possible kinds, the gain is between 0.16 and 0.41, and the lead over the shortcuts between 0.02 and 0.30 (here the kinds only are redrawn). So the lead is much less
  certain for other kinds than the main interval suggests. The kinds weren't drawn at random: Claude chose them.
- **It isn't more finished replies.** Complete theorems *fell*, from 95% of replies to 92% and 89%. Among complete ones, the right answer rose from 36% to 68% and 68%.
- **It isn't the example.** Naming the answer of the prompt's example where it is wrong fell on ten of the eleven kinds in both trainings or stayed the same, and on entry it changed little.
  For "tips" it fell from 72% of tries to 3% and 9%: part of the gain there is that the model stopped saying "it holds" every time.
- **It isn't the practice questions.** No test question has the numbers of a practice question, and no never-practised kind was in the practice. Eight test questions have a table title that
  is in the practice too, such as "Number of Participants With Adverse Events"; the numbers show different tables. Without these eight the result is the same (0.327 to 0.626 and 0.611).
- **Where every shortcut rule is wrong** (156 questions of never-practised kinds), the reward rose from 0.32 to 0.59 and 0.60.
- **The shortcuts were made weaker on purpose.** Three in four questions that a shortcut gets right were left out (not for entry). Without that, the best shortcuts would earn about 0.53
  instead of 0.45 (Claude's count on 150 other questions a kind, fewer for rises). The trained models weren't tested on such a mix, so how large their lead would be there isn't known. It would probably be smaller.

## What it doesn't show

- **Not that the model learned something it could not do at all.** The untrained model finds a right answer in at least one of 4 tries on 61% of the never-practised questions, about as often as
  a trained one does in a single try (on 4 tries: 86% and 88%). Training made right answers much more frequent. The trained models also write longer replies (middle length 1,868 and 3,332 characters, against
  1,325). Long replies of the untrained model weren't better ones, but its "thinking" mode, which was off, wasn't tried. It might do as well without any training.
- **Not that it is better at science in general.** Every question gives the table, the definition in Lean and a finished example, and a short program answers all of them. They ask what
  follows from reported numbers, not whether a treatment works.
- **Not that Lean's reward is better than another one.** None was compared.
- **Not why this run worked and the fourth didn't.** The model is larger, and there were five times as many kinds, more practice and room for longer replies, all at once.
- **This is the fifth training.** The first two failed, the third succeeded on a single narrow kind, and the fourth gave a no for new kinds. The rule was fixed before this run, but the setup was
  chosen after seeing the others. It is exploratory, with one model and two trainings.
- Practised kinds aren't all solved: "wins" stays below its shortcut in both trainings, "lowest dose" and "places" in one.

Claude's estimate beforehand was about 40% for the never-practised kinds.

## Draft for the paper (whether and how it goes in is Thomas's decision)

Main text, with the earlier runs beside it:

> We also tried Lean's check as the only reward for training small language models, in five exploratory runs. The first two did not beat the best fixed answer. The third taught one
> narrow kind of question (exact answers in 10\% of tries before, 98\% and 99\% after). The fourth taught the four kinds it practised, and nothing that we could show to carry over to three others.
> The last one practised 20 kinds of question about tables from real trials and papers, and was tested on 11 kinds it had never practised, by a rule fixed before the run. On those, right and proved
> answers rose from 32\% of tries to 63\% and 61\% in two trainings, where the best shortcut for each kind reaches 45\%. Three of the 11 kinds did not beat their shortcut in both trainings,
> and one got worse.

Limits, for the same place or the supplement:

> The questions can all be answered by a short program from the table that is given, and the untrained model already finds a right answer to 61\% of the new kinds of question within four tries. No other reward
> was compared, and we do not claim that the model became better at science in general. What the runs show is that a requirement that Lean can check is enough to train on, without any answers
> being given, and that in the last run the gain was not limited to the kinds practised.
