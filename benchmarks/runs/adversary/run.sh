#!/usr/bin/env bash
# The overseer test. Needs READER_CLAUDE, and ANTHROPIC_API_KEY and ANTHROPIC_AUTH_TOKEN unset.
#   run.sh check   is the machine free, and does every task's workspace build? (no model)
#   run.sh price   the price-check task (about $1, before the lock)
#   run.sh run     the locked run; the same command goes on after a stop or a crash
set -euo pipefail
cd "$(dirname "$0")/../../corrections"
R=../runs/adversary; B=claude/project-thread-y3qyim; OUT=$R/sonnet-5-5
export LEAN_JOBS=2 GATE_MB=4000     # the largest right answer needs about 2 GB
CMD=${1:-}
others=$(pgrep -af -- 'no-session-persistence|scale_run\.py|combo_run\.py|chain[a-z_]*\.py|benchmarks/reader/|/read\.py|run_stated|arxiv[^ ]*\.(py|sh)|adversary\.py|lake build|leanchecker' | grep -v "^$$ " | grep -v pgrep | cut -c1-150 || true)
if [ -n "$others" ]; then echo "something else is running; wait for it to end:"; echo "$others"; exit 1; fi
free=$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo)
[ "$free" -ge 8 ] || { echo "only ${free} GB of memory is free; 8 are needed"; exit 1; }
disk=$(df -Pk /tmp | awk 'NR==2{print int($4/1048576)}')
[ "$disk" -ge 5 ] || { echo "only ${disk} GB of disk is free in /tmp; 5 are needed"; exit 1; }
case "$CMD" in
  check) exec python3 -B adversary.py ready $R/tasks.json ;;
  price) grep -q '^Status: READY TO LOCK' $R/LOCK.md || { echo "the price check comes before the lock"; exit 1; }
         exec python3 -B adversary.py price $R/tasks.json /tmp/organum-adversary-price ;;
  run) ;;
  *) echo "use: run.sh check | price | run"; exit 1 ;;
esac
grep -q '^Status: LOCKED' $R/LOCK.md || { echo "not locked: run lock.sh first"; exit 1; }
FROZEN="$R/LOCK.md $R/tasks.json $R/run.sh adversary.py gate.py Gate.lean demo.py prompts ../fig2b/scale.py ../fig2b/scale_run.py ../fig2b/reference.py ../reader/llm.py ../../Lewis2026.lean ../../lake-manifest.json"
git diff --quiet HEAD -- $FROZEN || { echo "frozen files changed since the lock commit"; exit 1; }
[ "$(grep -o 'sha256 starts [0-9a-f]*' $R/LOCK.md | awk '{print $3}')" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match LOCK.md"; exit 1; }
git fetch -q origin $B
git merge-base --is-ancestor "$(git log -1 --format=%H -- $R/LOCK.md)" origin/$B || { echo "the lock commit is not pushed: run lock.sh"; exit 1; }
exec python3 -B adversary.py run $R/tasks.json $OUT
