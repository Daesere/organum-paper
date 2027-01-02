# Result of the first exploratory training (Kaggle, 2026-12-26, commit e6f4506)

Copied from the `summary.json` that Thomas sent. Trained on pairs: the untrained model settled 18 of the 80 test pairs (3 needed).

| Test pairs, average reward of a try | Before | Training 1 | Training 2 |
| --- | --- | --- | --- |
| | 0.025 | 0.3125 | 0.3125 |

- **Against before:** +0.287, 95% interval 0.193 to 0.385, both trainings higher. By `FIRST-RUN.md` this counts as learning.
- **Against the best fixed answer** (`Never`, 0.4875): -0.175, interval -0.363 to 0.025. Not better.
- **What it learned:** one answer. All 200 accepted tries of each trained model are `From 0`, with nearly the same proof. `From 0` is
  true for 25 of the 80 pairs, and 25 x 8 = 200. The trained models also submit it where it is false.
- Tries accepted on pairs: 4.4% before, 31.2% after. On the two kinds that weren't trained: 0% before and after.
- Unreadable tries, all kinds: 1,247 of 1,920 before, 19 and 1 after.
- Accepted during training, per 10 steps: 16, 27, 27, 44, 40, 35, 34, 34, 41, 36% and 16, 29, 26, 48, 32, 46, 39, 39, 29, 35%.
- All 100 steps done, 1.26 and 1.43 hours, 7.8 GiB, model version 3d66bc560a29bdee21322eba9b02971a7b891ef5.

"Accepted tries with the strongest true claim: 100%" in the summary isn't a sign of skill: `From 0` is always the strongest claim
where it is true. The eight fixed answers together settle all 80 pairs, so the challenges never required reading the table.
