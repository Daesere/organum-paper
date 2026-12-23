# Search pilot scored (2026-12-23 ~09:30Z)
Scored strict (as built, `score-claude-haiku-5-5.json` from run_pilot.sh) and resolved (`score-resolved-claude-haiku-5-5.json`, by `../fig2b-ids/search2_resolve.py` under `../fig2b-ids/scoring-rule-search2-cxv3.md`, fixed before the replies were read; sha256 of the rule 747a2e98…, of the scorer af38dc40…).

| arm | strict right / wrong (or ended) | resolved right |
|---|---|---|
| alone | 31 / 29 | 60 / 60 |
| self-check | 29 / 31 | 60 / 60 |
| gated | 30 / 30 ended | 60 / 60 (replayed on its own attempts) |

- **Why strict and resolved differ.** Every strict failure is an id written as the table's `lean`
  column name (such as `r3`) instead of the `id`. Every resolved answer equals the reference. Across
  all attempts, the ids given were:
  - alone: 99 lean names and 55 full ids;
  - gated: 312 lean names and 50 full ids.
- **The gate didn't help.** It rejected lean names with only "Not proved right", and the model kept
  using them.
- **Go/no-go (a), on resolved answers as fixed in advance:** alone was wrong, unusable or gave no
  answer on **0 of 60**, against a GO band of 10–48. So **NO-GO**: Haiku solves these search tasks.
  On the strict count, 29 of 60 would have looked like a GO; that was id format, not difficulty.
- **Effect on the corrected gate test (`fig2b-gate2`, draft):** by its rule, it does not run with
  these tasks.
