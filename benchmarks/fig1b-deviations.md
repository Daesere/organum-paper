# Fig. 1b: deviations from the plan

## 1. First lock withdrawn before any draw (Dec 23, 2026)

- **What happened.** The first lock, `frozen-1b.json` in commit 0876a6a on branch `fig1b-real`, was written on a Python
  without pypdf, so its setup records `"pypdf": "not installed"`, while `reader/requirements.txt` pins
  `pypdf==6.17.0`. The draw (`draw_arxiv.py`, step 4 of the lock prompt) then stopped with `ModuleNotFoundError:
  No module named 'pypdf'` at the first candidate whose v1 e-print is a PDF rather than LaTeX source (the draw reads
  such an e-print to rule it out).
- **What had happened by then.** No draw file was written, no claims were frozen and no paper was read. The only
  network traffic was arXiv's listing pages and the e-prints of the candidates checked before the failure. No model
  saw any test paper and no verdict exists, so nothing from the test frame could have shaped the new lock.
- **What was done.** pypdf 6.17.0 was installed for the Python that runs the reader. The lock was removed in a new
  commit, keeping 0876a6a in the history, and written again with the same settings: draw seed 7714093, n 100,
  drawn 180, categories cond-mat.mtrl-sci, astro-ph.EP and hep-ex, window 2026-11-01 to 2026-12-18, claim rule
  numbers-or-comparisons. The new lock differs from the first only in `setup.pypdf` and the time it was made.
- **Why the seed was kept.** The seed was fixed before anything was drawn, and no draw output exists from it. A new
  seed would be a choice made after a failure; keeping it is the choice that depends on nothing seen.
- **Effect on the result.** None expected. Fig. 1b's draw keeps LaTeX e-prints only, so pypdf decides which candidates
  are ruled out as PDF-only, never the text a reader sees.
- **Fixed for later locks.** `lock.py` now refuses while any package pinned in `requirements.txt` that a sub-route
  run imports is missing or at another version (`test_lock.py`).
- **New lock:** commit 7ca7b01 on `fig1b-real` (`setup.pypdf` 6.17.0), after the withdrawal commit b5897c3; draw and frozen claims in 6570242.

## 2. The second judge's spend cap raised from $80 to $90 (Dec 24, 2026)

- **What happened.** The read stopped by itself (exit 2) on its OpenRouter spend cap, `--headline-max-usd 80`, with
  96 of 100 papers finished and $80.38 spent: the cap is checked before each paper's headline judge, so the last
  paper's calls before the check took it just past $80.
- **What was done.** Thomas set `FIG1B_CAP=90` in `~/.organum-env` and started the supervisor again. The run resumed
  from its saved files and finished the last 4 papers (exit 0, 16:05 Toronto).
- **Effect on the result.** None. The cap is not part of the locked setup (`frozen-1b.json` does not hold it, and
  `read.py --real` checked the rest of the setup on the restart); no saved reply or verdict was asked again or changed.
  The planned OpenRouter spend was $54 to $70; the run cost more than planned.

## 3. The blind human audit dropped; precision of accepted claims not measured (Dec 26, 2026)

- **What happened.** Before opening any result, Thomas decided not to do the audit (`audit-fig1b/protocol.md`).
  He judged that his answers, as a non-expert in most of these fields and in Lean, would add more error than signal;
  the people fit to check such claims are the papers' authors together with Lean experts. Logged in PR 30.
- **Effect.** The registered headline, precision of accepted claims with its Clopper-Pearson interval, has no value and
  is not replaced by anything else. Coverage (accepted over scored claims), the outcome lines and the secondary
  both-judges pass rate are reported as registered. The audit set and page are kept for a later auditor who has not
  seen the run.
- **Order.** The decision came before the results were opened; the run was scored only afterwards
  (`benchmarks/fig1b-result.md`).
