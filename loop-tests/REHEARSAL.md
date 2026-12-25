# Tonight's rehearsal

A trial of two tests on questions that will never be counted. It sets the number of tries for the reasoning test and the table size for the Haiku comparison. It locks nothing and draws no test question.

## Setup

1. Work in a new folder of its own, at the commit named in `loop-tests/READY` on the branch `claude/project-thread-yye3qu` (the branch itself keeps moving):
   ```
   git fetch origin claude/project-thread-yye3qu
   git worktree add --detach ../loop-rehearsal "$(git show FETCH_HEAD:loop-tests/READY)"
   ```
2. `lake` must work (it fetches Lean 4.37.0-rc2 by itself), and Python must be 3.10 or newer. No Python package is needed.
3. The pinned `claude` 2.1.353 is expected at `/home/thoma/organum-data/claude-2.1.353/claude`. If it is elsewhere, set `READER_CLAUDE` to its path.
4. No API key is used. The command removes `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN` for itself, so the subscription is used.

## Run

From the new folder:

```
loop-tests/rehearse.sh dry    # everything with made-up replies, in a temporary copy, no model called
loop-tests/rehearse.sh        # the rehearsal
```

Run the second only if the first ends with `Finished.` Run one copy at a time.

## What it does

| Step | What | Model |
|---|---|---|
| 1 | Checks our own proofs of the 12 rehearsal challenges | none |
| 2 | 6 rehearsal challenges, up to 3 tries each. If 5 or more are solved, 6 others with 1 try each | Opus 5.5 |
| 3 | 30 practice questions (10 on 100 rows, 10 on 300, 10 on 719), each with and without Organum | Haiku 5.5 |

It prints progress and cost at list price, then the rehearsal's totals. Lean checks run one at a time and are held to 4 GB, so the laptop stays usable. Up to four model calls run at once.

## Spending limit

$40 at list price for everything in the results folder together, over any number of restarts. Before each call the runner sets aside the most that call can cost, and stops if that could pass $40. A call that never answers is counted at its most.

## If it stops

Run the same command again. Every reply is saved before it is checked, so nothing is paid for twice.

- `usage limit reached`: wait for the time it names, then run it again.
- `no answer from the model three times`, or Lean `was killed`: run it again once. If it stops the same way, leave it.
- `could pass the budget`, `served by`, `is not version`, `not proved`, `lake build failed` or anything else: leave it. Don't change code, prompts or questions.

## Results

`benchmarks/loop/results/` holds every reply, verdict and cost. `benchmarks/loop/project/LoopTests/Answers/` holds the accepted proofs. Whether it finished or stopped, commit both and push them to a new branch:

```
git switch -c loop-rehearsal-results
git add benchmarks/loop/results benchmarks/loop/project/LoopTests/Answers
git commit -m "Results of the loop rehearsal"
git push -u origin loop-rehearsal-results
```
