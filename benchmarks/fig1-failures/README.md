# Why claims failed in Fig. 1

- `rules.md`: the categories and the rules, committed before any verdict was read.
- `results.md`, `results.json`: the sort of every claim that did not pass. It was sealed for the author's blind audit and opened on 2026-12-26, after the
  author decided not to do that audit.

The second pass was made by the same model with its first answers still in context, so it is weaker than the fresh second look that `rules.md` asks for.
The agreement share it gives is an upper bound.

**In Lean.** The labels are records in `Results/Raw/Causes.lean`, written by `scripts/records.py` from `results.json`. The counts of
`results.md`, and the share of claims whose paper gives a test, are theorems in `Results/Causes.lean`.

**Was Lean ever the limit?** Asked later, by its own rules (`limit-rules.md`): the answer and every borderline claim are in `limits.md`.
