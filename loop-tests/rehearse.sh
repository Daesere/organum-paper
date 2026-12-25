#!/usr/bin/env bash
# Tonight's rehearsal (REHEARSAL.md). The same command starts it and goes on after a stop.
# `rehearse.sh dry` runs all of it with made-up replies, in a copy, and calls no model.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
export LOOP_BUDGET=40 PATH="$HOME/.elan/bin:$PATH"
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN LOOP_FAKE LOOP_PROJECT LOOP_RESULTS
command -v lake >/dev/null || { echo "Stopped: lake (Lean) is not on the PATH"; exit 1; }
[ ! -e benchmarks/loop/drawn/test.json ] || { echo "Stopped: the test challenges are already drawn"; exit 1; }
if [ "${1:-}" = dry ]; then
  copy=$(mktemp -d)
  trap 'rm -rf "$copy"' EXIT
  cp -r . "$copy/repo"
  cd "$copy/repo"
  rm -rf benchmarks/loop/results benchmarks/loop/project/LoopTests/Answers
  export LOOP_FAKE=test_loop
else
  export READER_CLAUDE="${READER_CLAUDE:-/home/thoma/organum-data/claude-2.1.353/claude}"
  [ "$("$READER_CLAUDE" --version)" = "2.1.353 (Claude Code)" ] || { echo "Stopped: $READER_CLAUDE is not version 2.1.353"; exit 1; }
fi
cd benchmarks/loop
echo "1 of 3: our own proofs of the rehearsal challenges (no model)"
python3 reason.py prove
echo "2 of 3: Opus on the rehearsal challenges"
python3 reason.py rehearse
echo "3 of 3: Haiku on the practice questions, with and without Organum"
python3 haiku.py practice
echo "Finished. Results are in benchmarks/loop/results and benchmarks/loop/project/LoopTests/Answers."
