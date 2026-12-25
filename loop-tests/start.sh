#!/usr/bin/env bash
# The loop tests, in five steps (README.md). Every step can be stopped and started again with the same command.
#   start.sh draw      draws every question and writes CERTIFY.md. No model is called.
#   start.sh certify   you have read CERTIFY.md and certify it. Locks every file.
#   start.sh run       the models' part, unattended
#   start.sh person    your part: the record check and the differences, on local web pages
#   start.sh finish    the last 16 challenges, then every result through Lean
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/../benchmarks/loop"
export LOOP_BUDGET="${LOOP_BUDGET:-180}" PATH="$HOME/.local/bin:$HOME/.elan/bin:$PATH"
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN
export READER_CLAUDE="${READER_CLAUDE:-/home/thoma/organum-data/claude-2.1.353/claude}"
for tool in lake organum; do command -v $tool >/dev/null || { echo "Stopped: $tool is not on the PATH"; exit 1; }; done
haiku() { python3 -c 'import json,sys; sys.exit(json.load(open("results/haiku-practice.json"))["chosen"] is None)'; }

case "${1:-}" in
draw)
  [ -f results/tries.json ] && [ -f results/haiku-practice.json ] || { echo "Stopped: the rehearsal's results are not here yet"; exit 1; }
  [ -f drawn/test.json ] || python3 reason.py draw test
  [ -f drawn/earlier.json ] || python3 reason.py draw earlier
  python3 reason.py prove
  [ -f drawn/run.json ] || python3 run.py draw
  [ -f drawn/kinds-test.json ] || python3 kinds.py draw test
  if haiku && [ ! -f drawn/haiku-test.json ]; then python3 haiku.py draw test; fi
  python3 lock.py page ;;
certify)
  python3 lock.py close
  python3 run.py certify ;;
run)
  python3 lock.py check
  [ -n "${OPENROUTER_API_KEY:-}${LOOP_FAKE:-}" ] || { echo "Stopped: set OPENROUTER_API_KEY (for the sounds, under \$2)"; exit 1; }
  [ -f results/entries.json ] || python3 reason.py entries
  python3 reason.py run
  [ -f project/LoopTests/RunEntries.lean ] || python3 run.py entries
  grep -q '"ended"' results/run/log.jsonl || python3 run.py go
  python3 kinds.py enter test
  if haiku; then python3 haiku.py run; fi
  if [ -f results/harder.json ]; then python3 harder.py run; fi
  python3 lock.py check
  echo "The models' part is done. Next: start.sh person" ;;
person)
  echo "1 of 2: the record check. Press Ctrl+C when the page says that every difference is judged."
  python3 records.py serve || true
  echo "2 of 2: the other kinds of data. Press Ctrl+C when all are done."
  python3 kinds.py judge || true
  echo "Next: start.sh finish" ;;
finish)
  python3 lock.py check
  python3 records.py score
  if [ ! -f results/kinds/certified ]; then
    python3 kinds.py show
    read -r -p "Does each question in Lean ask what its English says? Type yes: " said
    [ "$said" = yes ] || exit 1
    date -u +%FT%TZ > results/kinds/certified
  fi
  python3 kinds.py ask
  python3 results.py reason
  python3 run.py score
  python3 kinds.py score
  if haiku; then python3 haiku.py score; fi
  if [ -f results/harder.json ]; then python3 harder.py score; fi
  python3 results.py main ;;
*) sed -n '2,7p' "$0"; exit 1 ;;
esac
