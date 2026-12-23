#!/usr/bin/env bash
# The image demonstration. Needs READER_CLAUDE; ANTHROPIC_API_KEY and ANTHROPIC_AUTH_TOKEN unset.
#   run.sh smoke   both models on 3 training images, never scored (about 2 cents, before the lock)
#   run.sh lock    marks LOCK.md as locked, commits and pushes it
#   run.sh run     draw, read, prove, check, push; the same command goes on after a stop
set -euo pipefail
cd "$(dirname "$0")/../.."
D=benchmarks/images; B=claude/project-thread-8gpl0b; PY="python3 -B $D/images.py"
export PATH="$HOME/.elan/bin:$PATH"
[ "$(git rev-parse --abbrev-ref HEAD)" = "$B" ] || { echo "switch to $B first"; exit 1; }
others=$(pgrep -af -- 'no-session-persistence|scale_run\.py|benchmarks/reader/|/read\.py|arxiv[^ ]*\.(py|sh)|adversary\.py|lake build' | grep -v "^$$ " | grep -v pgrep | cut -c1-150 || true)
[ -z "$others" ] || { echo "something else is running; wait for it to end:"; echo "$others"; exit 1; }
save() { git add "$@"; git diff --cached --quiet || git commit -q -m "$MSG"; git push -q origin "$B"; }
case "${1:-}" in
  smoke) grep -q '^Status: READY TO LOCK' $D/LOCK.md || { echo "smoke comes before the lock"; exit 1; }
         exec $PY smoke ;;
  lock)  git diff --quiet HEAD || { echo "uncommitted changes: stop and report them"; exit 1; }
         sed -i "s/^Status: READY TO LOCK.*/Status: LOCKED by Thomas Lewis, $(date -u +%Y-%m-%dT%H:%MZ)/" $D/LOCK.md
         grep -q '^Status: LOCKED' $D/LOCK.md || { echo "LOCK.md is not in the ready state"; exit 1; }
         MSG="Lock the image demonstration (pre-registration)" save $D/LOCK.md
         echo "locked at $(git log -1 --format=%h -- $D/LOCK.md)" ;;
  run)   grep -q '^Status: LOCKED' $D/LOCK.md || { echo "not locked: run lock first"; exit 1; }
         git diff --quiet "$(git log -1 --format=%H -- $D/LOCK.md)" -- $D/LOCK.md $D/images.py $D/run.sh $D/model.json Images/Words.lean \
           Lewis2026.lean benchmarks/reader/llm.py || { echo "frozen files changed since the lock"; exit 1; }
         [ -f $D/results/draw.json ] || $PY draw
         MSG="Image demonstration: the draw" save $D/results/draw.json
         $PY read haiku
         $PY read opus
         $PY lean
         $PY check
         lake build Images
         $PY report
         MSG="Image demonstration: answers, records and proved counts" save $D/results Images
         echo "done and pushed" ;;
  *) echo "use: run.sh smoke | lock | run"; exit 1 ;;
esac
