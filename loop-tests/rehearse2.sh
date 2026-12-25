#!/usr/bin/env bash
# The second rehearsal (REHEARSAL2.md): Haiku on the 12 harder rehearsal challenges. The same command goes on after a stop.
# `rehearse2.sh dry` runs it with made-up replies, in a copy, and calls no model.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
export LOOP_BUDGET=15 PATH="$HOME/.elan/bin:$PATH"
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN LOOP_FAKE LOOP_PROJECT LOOP_RESULTS
command -v lake >/dev/null || { echo "Stopped: lake (Lean) is not on the PATH"; exit 1; }
[ ! -e benchmarks/loop/drawn/test.json ] || { echo "Stopped: the test challenges are already drawn"; exit 1; }
if [ "${1:-}" = dry ]; then
  copy=$(mktemp -d)
  trap 'rm -rf "$copy"' EXIT
  cp -r . "$copy/repo"
  cd "$copy/repo"
  rm -rf benchmarks/loop/results
  export LOOP_FAKE=test_loop
else
  export READER_CLAUDE="${READER_CLAUDE:-/home/thoma/organum-data/claude-2.1.353/claude}"
  [ "$("$READER_CLAUDE" --version)" = "2.1.353 (Claude Code)" ] || { echo "Stopped: $READER_CLAUDE is not version 2.1.353"; exit 1; }
fi
cd benchmarks/loop
python3 harder.py rehearse
echo "Finished. Results are in benchmarks/loop/results and benchmarks/loop/project/LoopTests/Answers."
