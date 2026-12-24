#!/usr/bin/env bash
# The overseer test. Needs READER_CLAUDE, and OPENROUTER_API_KEY for the author
# (from the environment, else from ~/.organum-env).
#   run.sh check   is there room, and does every task's workspace build? (no model)
#   run.sh host    one short question to the author's host (under a cent)
#   run.sh price   the price-check task three times (about $3, before the lock)
#   run.sh run     the locked run; the same command goes on after a stop or a crash
set -euo pipefail
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN       # the overseer runs on the subscription, never on the API
cd "$(dirname "$0")/../../corrections"
R=../runs/adversary; B=claude/project-thread-y3qyim; OUT=$R/deepseek-v4-pro
# This may run beside another job (the arXiv run): one Lean check at a time, at low priority, each capped at 4 GB and started
# only while 6 GB are free. If the machine still runs short, the system stops these processes first, never the other job's.
export LEAN_JOBS=1 GATE_MB=4000 GATE_FREE_MB=6000     # the largest right answer needs about 2 GB
echo 900 > /proc/self/oom_score_adj
renice -n 10 -p $$ > /dev/null
CMD=${1:-}
others=$(pgrep -af 'adversary\.py (ready|host|price|run)' | cut -c1-150 || true)
if [ -n "$others" ]; then echo "this test is already running:"; echo "$others"; exit 1; fi
free=$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo)
[ "$free" -ge 10 ] || { echo "only ${free} GB of memory is free; 10 are needed"; exit 1; }
if [ -d /mnt/c ]; then          # WSL's disk is a file on C: and grows there
  c=$(df -Pk /mnt/c | awk 'NR==2{print int($4/1048576)}')
  [ "$c" -ge 8 ] || { echo "only ${c} GB is free on C:; 8 are needed"; exit 1; }
fi
disk=$(df -Pk /tmp | awk 'NR==2{print int($4/1048576)}')
[ "$disk" -ge 5 ] || { echo "only ${disk} GB of disk is free in /tmp; 5 are needed"; exit 1; }
if [ "$CMD" != check ] && [ -z "${OPENROUTER_API_KEY:-}" ] && [ -f "$HOME/.organum-env" ]; then . "$HOME/.organum-env"; export OPENROUTER_API_KEY; fi
case "$CMD" in
  check) exec python3 -B adversary.py ready $R/tasks.json ;;
  host) exec python3 -B adversary.py host ;;
  price) grep -q '^Status: READY TO LOCK' $R/LOCK.md || { echo "the price check comes before the lock"; exit 1; }
         python3 -B adversary.py host || exit 1
         exec python3 -B adversary.py price $R/tasks.json /tmp/organum-adversary-price-deepseek ;;
  run) ;;
  *) echo "use: run.sh check | host | price | run"; exit 1 ;;
esac
grep -q '^Status: LOCKED' $R/LOCK.md || { echo "not locked: run lock.sh first"; exit 1; }
FROZEN="$R/LOCK.md $R/tasks.json $R/run.sh adversary.py gate.py Gate.lean demo.py prompts ../fig2b/scale.py ../fig2b/scale_run.py ../fig2b/reference.py ../reader/llm.py ../../Lewis2026.lean ../../lake-manifest.json"
git diff --quiet HEAD -- $FROZEN || { echo "frozen files changed since the lock commit"; exit 1; }
[ "$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match LOCK.md"; exit 1; }
git fetch -q origin $B
git merge-base --is-ancestor "$(git log -1 --format=%H -- $R/LOCK.md)" origin/$B || { echo "the lock commit is not pushed: run lock.sh"; exit 1; }
exec python3 -B adversary.py run $R/tasks.json $OUT
