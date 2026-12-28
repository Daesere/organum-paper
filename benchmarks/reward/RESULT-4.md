# Result of the fourth exploratory training (Kaggle, 2026-12-28): PRACTISED KINDS ONLY

By `FOURTH-RUN.md`, written before the run, **that is a no for what this run was about**: the training did not carry over to kinds of question the model never
practised. From `fourth-tries/`, recounted with `recount4.py`: Lean checked all 3,360 test replies again, and no verdict changed.

280 test questions, 4 tries each. The way of asking was "work", which doesn't show the arithmetic (0.255 on the entry check, 0.10 to 0.80 needed). The trainings did 96 and
90 steps in 8.0 hours each, on 575 and 538 different questions, none of the test.

| Kind, 160 tries each | Exact and proved: before | Training 1 | Training 2 | Best fixed answer |
| --- | --- | --- | --- | --- |
| choose | 36 (23%) | 87 (54%) | 94 (59%) | 20% |
| change | 16 (10%) | 145 (91%) | 153 (96%) | 13% |
| combine | 33 (21%) | 110 (69%) | 122 (76%) | 13% |
| unreported | 68 (43%) | 133 (83%) | 136 (85%) | 18% |
| **All practised** | **153 of 640 (24%)** | **475 (74%)** | **505 (79%)** | |
| full (never practised) | 18 (11%) | 18 (11%) | 14 (9%) | 28% |
| correction (never practised) | 33 (21%) | 42 (26%) | 44 (28%) | 35% |
| entry (never practised) | 15 (9%) | 9 (6%) | 22 (14%) | 50% |
| **All new** | **66 of 480 (14%)** | **69 (14%)** | **80 (17%)** | |

| Average reward | Before | After | Against before, 95% interval | Against the best fixed answers | Holds? |
| --- | --- | --- | --- | --- | --- |
| practised kinds | 0.240 | 0.743 and 0.789 | +0.527 (0.474 to 0.576) | +0.610 (0.538 to 0.680) | yes |
| new kinds | 0.138 | 0.144 and 0.167 | +0.018 (-0.027 to 0.061) | -0.220 (-0.314 to -0.128) | **no** |

## Are the practised kinds solved, or guessed?

Solved, for the larger part.
- "Choose": always taking the smallest share, whatever the conditions, would be right on 22 of the 40 questions, about as often as the trained models are. But on the 18
  where that shortcut is wrong, they name the right answer in 46 and 45 of 72 tries, and the shortcut's answer in 3 and 4.
- "Combine": on the 26 questions where averaging the shares gives a wrong answer, they are right in 66 and 71 of 104 tries.

"Choose" is still wrong in four of ten tries. In the replies we read, the model misread a row or compared a number wrongly.

## Why not the new kinds?

- **Many replies ran out of room.** The limit was 1,000 tokens. Replies with a complete theorem *fell*, on "full" from 106 of 160 to 102 and 67, and on
  "entry" from 135 to 83 and 63. The trained models write out longer calculations there.
- **That isn't the whole reason.** Among complete replies, the right answer is no more frequent on "full" (18% before, 18% and 21% after), and up in only one training on
  "entry" (40%, then 51% and 38%). Only "correction", the kind closest to a practised one, rises in both (23%, then 29% and 37%). It stays below its best fixed answer all the same.
- A run with a longer limit was not made, so how much the limit cost isn't known.

This check among complete replies was written down before the run. The shortcut counts were thought of after it.

## What it supports, and what it doesn't

- With Lean's check as its only reward, and no answers given, a small model (Qwen3-1.7B) learned four different kinds of question about trial records at once, on free hardware, in
  two trainings out of two, and the gain holds on trials it never saw.
- It does **not** show a skill that carries over to other kinds of question, and so not that the model became better at science.
- As in the third run: a short program answers all these questions, no other reward was compared, and nothing here is about future patients.

## Draft for the paper (whether and how it goes in is Thomas's decision)

It should go wherever the third run is described, since leaving it out would make that result look more general than it is.

> A second exploratory run used the same reward on four kinds of question about trial records. On new questions of these kinds, exact and proved answers
> rose from 24\% of tries to 74\% and 79\%. On three kinds that the model had not practised, they did not rise reliably (14\% before, 14\% and 17\% after), and
> stayed below the best fixed answers. By the rule fixed before the run, the training taught the kinds it practised, and nothing that we could show to carry over.
