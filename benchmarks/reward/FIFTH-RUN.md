# The last training: many kinds of question from real results (written 2026-12-28, before it is run)

Thomas asked for one final training that shows as much as it can, with questions found in real papers and trials instead of invented ones
(December 28), and chose to run it on Modal for at most $80 in total. It follows `RESULT-1.md` to `RESULT-4.md`. The fourth training practised four
kinds and got better only on those.

## The questions

The kinds come from reading 60 trials and parts of 22 papers (`fifth-look/`). Each is written once in Lean (`kinds.py`) and filled with real tables
(`sources.py`): results of 4,949 trials that were posted on ClinicalTrials.gov in 140 random three-day windows, and tables from 424 arXiv papers of ten
categories. Seven kinds are those of the fourth run (`questions.py`).

| Practised (20) | In the test only (11) |
| --- | --- |
| choose, change, combine, unreported (fourth run) | **With a practised relative:** |
| treat: patients needed to treat | full, correction (fourth run) |
| target: the group that misses a target by the fewest patients | found: findings that count by the rule of Benjamini and Hochberg |
| excess: the side effect furthest above the comparison group | rises: does the share rise with every dose |
| lowest_dose: the lowest dose that is close enough to the best | **With a step that no practised kind has:** |
| dose_limit: the highest dose reached without passing a limit | entry: using an earlier entry whose records aren't shown (fourth run) |
| proportion: where a value grows the most, compared with the dose | tips: does a difference survive the missing patients |
| since: from which time on a group stays ahead | impossible: percentages that no whole number of patients gives |
| peak: when two groups are the furthest apart | agree: how many intervals share one value |
| changed: which group changed the most | reversed_pairs: how often two results order a pair of groups differently |
| wins: which group is the highest most often | matters: the group that moves the overall share the most when left out |
| tightest: the tightest limits for "the same" | pooled: all patients in one pot, against each trial by itself |
| clearest: how many comparisons show a difference, and the most precise one | |
| survive: findings that survive Holm's correction | |
| rivals: where a method is the least ahead of its best rival | |
| places: the method that is beaten the fewest times | |
| unbeaten: methods not beaten on two measures at once | |

The split was fixed before any model saw a question. "Relative" and "new step" are Claude's judgment.

- **Practice and test share no trial and no paper.** The four older kinds practise on recorded numbers that were moved a little, as in the fourth run; all other
  practice and test questions have recorded numbers. In "correction" and "entry" the corrected number and the bound are made up.
- **The reward comes from Lean alone.** Every new claim says itself that nothing better exists, so an accepted claim is a right answer and earns 1.
  Three of the older kinds ask for a range, and a wider one earns less.
- **A short program knows the answers** (`answer` in `kinds.py`). It is used for the checks and the score, and to leave out three in four of the questions that a simple
  shortcut happens to get right. It is never used for the reward.
- Every prompt has one finished example of its kind, without the arithmetic, before and after the training and for all kinds.
- The questions are about what follows from the reported numbers. None says that a treatment works, or that a paper is wrong.

## What the program does

1. Four training steps on the longest questions show which settings fit the card and how long a step takes. **The number of steps is the largest of 600, 550, ... 150 with
   which two trainings and all tests fit into $58**, which is two months of Modal's free credit, less a little. The rest up to $80 is a reserve. If not even 150 fit, it stops. Each training also has a limit in hours, the same for both.
2. The untrained Qwen3-4B gets 4 tries at each of 120 practice questions. If it earns less than 0.05 or more than 0.80 on average, the run stops.
3. The untrained model gets 4 tries at each of the 424 test questions: 8 for each practised kind, 24 for each of the others.
4. Two trainings, seeds 1 and 2, on the 20 practised kinds in turn, with levels and a matchmaker as before: 8 questions a step with 8 tries each, up to 2,000 tokens a reply.
5. Each trained model gets 4 tries at each test question.

**Pauses.** It pauses when the money for now is used up, and goes on later. It prints how far it is and what it cost, but no score, and works out none before the end. The
tries on the test are the same with and without a pause. In a training, a pause changes only which random numbers come next. Settings, questions and this rule don't change
after the start.

## What counts

The main result is about the **264 questions of kinds it never practised**. It holds if the average reward after training is higher

1. than the untrained model's, and
2. than what the best shortcut of each kind earns, where a fixed answer also counts as a shortcut, and the best one is picked with the answers known,

each in both trainings, and with the 95% interval of the mean difference above zero. The same is worked out for the 160 new questions of practised kinds.

| Result | Meaning |
| --- | --- |
| Both hold | It learned something that carries over to kinds of question it never practised |
| Practised kinds only | For what this run is about, a **no** |
| Neither | No success |

Also reported, without a rule: each kind by itself; the never-practised kinds with a practised relative and those with a new step, separately; and the share of right answers
among replies with a complete theorem. If only the relatives improve, or only the share of finished replies, the result is described that way.

**What no result here would show:** that the model is better at science in general, that Lean's reward beats another one, or that a reported number is true.
There is no comparison with another reward. This is the fifth training, after three that failed or gave a no and one that succeeded on a single narrow kind; that is said wherever its result is told.

**Claude's estimate before the run:** about 80% that the practised kinds hold, and about 40% for the never-practised ones.

## Checks made beforehand

- On the test, the best shortcuts earn 0.45 on average for the never-practised kinds and 0.43 for the practised ones (`fifth-questions/shortcuts.json`). That is what the trained model has to beat.
- On 628 questions, Lean accepts a proof of the program's answer. On 857 wrong claims (shortcuts, and right answers with one number changed by one), it refuses all (`test_kinds.py`).
- The whole program ran from start to end with a tiny model on a processor, in one go and with pauses, one of them in the middle of a training. Half of its replies were
  replaced by right answers, so that the score had something to count.
- **Not tested:** the real model, the A100 card, the faster way of writing replies (vLLM), and Modal itself. If vLLM fails in step 1, the program takes the slower way that was tested.
