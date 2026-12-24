#!/usr/bin/env bash
# Fig. 2(b) Haiku repeat on corrected records (beside the locked run, never in its place).
#   env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE=... bash ../runs/fig2b-cx-v3/run_haiku.sh
# First a smoke run of 6 tasks (one per kind): the gate must accept every reference answer and every
# reply must be readable, or it stops before the full run. Smoke tasks are run tasks; if the smoke
# fails, its output folders are deleted, the fix is logged in LOCK.md, and this script is run again.
set -euo pipefail
R=../runs/fig2b-cx-v3; M=claude-haiku-5-5; B=claude/fig2b-cx-corrected
# Refuse to run unless the pre-registration is locked, committed, pushed and unchanged since.
grep -q '^Status: LOCKED' $R/LOCK.md || { echo "not locked: run lock.sh first"; exit 1; }
FROZEN="$R/LOCK.md $R/tasks.json $R/run_haiku.sh arms-v2.jsonl ae_groups.py cx_v2.py cx_v3_compare.py scale.py scale_run.py run.py reference.py families.py prompts ../reader/llm.py"
git diff --quiet HEAD -- $FROZEN || { echo "frozen files changed since the lock commit"; exit 1; }
want=$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')
[ "$want" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match LOCK.md"; exit 1; }
LOCKC=$(git log -1 --format=%H -- $R/LOCK.md)
git fetch -q origin $B
git merge-base --is-ancestor $LOCKC origin/$B || { echo "the lock commit is not pushed: run lock.sh"; exit 1; }
echo "$LOCKC" > $R/lock-commit.txt
echo "lock commit $LOCKC"
SMOKE=cx-200-F-00,cx-200-A-00,cx-200-N-00,cx-200-U-01,cx-200-R-00,cx-200-M-00
W=4          # tasks at the same time per arm (3 arms run together: 12 model calls at once)
LJ=2         # kernel checks at the same time (memory); only the gated arm runs them
for A in prompt selfcheck gated; do
  python3 scale_run.py $A $R/tasks.json $R/$A-$M --model $M --ids $SMOKE --smoke --workers 6 --lean-jobs $LJ --common cx_common_v2.md
done
echo "smoke passed; full stage, three arms at once"
pids=()
for A in prompt selfcheck gated; do
  python3 scale_run.py $A $R/tasks.json $R/$A-$M --model $M --stage $M --workers $W --lean-jobs $LJ --common cx_common_v2.md > $R/$A-$M.log 2>&1 &
  pids+=($!)
done
fail=0
for p in "${pids[@]}"; do wait $p || fail=1; done
if [ $fail = 1 ]; then
  tail -n 3 $R/*-$M.log
  echo "an arm stopped (see its .log). Finished tasks are kept: run this script again to resume."; exit 1
fi
python3 cx_v3_compare.py $R $R/compare.json
echo "Done. Please commit and push runs/fig2b-cx-v3 to claude/fig2b-cx-corrected."
