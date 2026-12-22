#!/usr/bin/env bash
# Fig. 2(b) complexity test, stage 1 (Haiku). Run from benchmarks/fig2b with the usual
#   env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE=... bash ../runs/fig2b-cx/run_haiku.sh
# First a smoke run of 6 tasks (one per kind): the gate must accept every reference answer and every
# reply must be readable, or it stops before the full run. Smoke tasks are run tasks; if the smoke
# fails, its output folders are deleted, the fix is logged in LOCK.md, and this script is run again.
set -euo pipefail
R=../runs/fig2b-cx; M=claude-haiku-5-5; B=claude/project-thread-wf3868
# Refuse to run unless the pre-registration is locked, committed, pushed and unchanged since.
grep -q '^Status: LOCKED' $R/LOCK.md || { echo "not locked: run lock.sh first"; exit 1; }
FROZEN="$R/LOCK.md $R/tasks.json cx.py cx_fit.py scale.py scale_run.py run.py reference.py families.py prompts ../reader/llm.py"
git diff --quiet HEAD -- $FROZEN || { echo "frozen files changed since the lock commit"; exit 1; }
want=$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')
[ "$want" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match LOCK.md"; exit 1; }
LOCKC=$(git log -1 --format=%H -- $R/LOCK.md)
git fetch -q origin $B
git merge-base --is-ancestor $LOCKC origin/$B || { echo "the lock commit is not pushed: run lock.sh"; exit 1; }
echo "$LOCKC" > $R/lock-commit.txt
echo "lock commit $LOCKC"
SMOKE=cx-200-F-00,cx-200-A-00,cx-200-N-00,cx-200-U-01,cx-200-R-00,cx-200-M-00
for A in prompt selfcheck gated; do
  python3 scale_run.py $A $R/tasks.json $R/$A-$M --model $M --ids $SMOKE --smoke
done
echo "smoke passed; full stage"
for A in prompt selfcheck gated; do
  python3 scale_run.py $A $R/tasks.json $R/$A-$M --model $M --stage $M
done
python3 cx_fit.py $R/tasks.json $R/fit-$M.json $M prompt=$R/prompt-$M/actions.json \
  selfcheck=$R/selfcheck-$M/actions.json gated=$R/gated-$M/actions.json
