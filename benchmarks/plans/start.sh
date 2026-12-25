#!/usr/bin/env bash
# The treatment plan questions for Haiku (README.md). Every step can be stopped and started again with the same command.
#   start.sh practice   draws 40 practice questions, asks Haiku, and picks the level by the fixed rule
#   start.sh draw       draws the 30 test questions and writes PLANS.md. No model is called
#   start.sh certify    you have read PLANS.md and certify it. Locks every file
#   start.sh test       asks Haiku the 30 questions
#   start.sh score      Lean decides the two claims
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
export LOOP_BUDGET=30 LOOP_PROJECT="$PWD/project" LOOP_RESULTS="$PWD/results" PATH="$HOME/.local/bin:$HOME/.elan/bin:$PATH"
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN
export READER_CLAUDE="${READER_CLAUDE:-/home/thoma/organum-data/claude-2.1.353/claude}"
command -v lake >/dev/null || { echo "Stopped: lake (Lean) is not on the PATH"; exit 1; }
if [ -z "${LOOP_FAKE:-}" ]; then
  [ "$("$READER_CLAUDE" --version)" = "2.1.353 (Claude Code)" ] || { echo "Stopped: $READER_CLAUDE is not version 2.1.353"; exit 1; }
fi
case "${1:-}" in
practice)
  [ -f drawn/practice.json ] || python3 plans.py draw practice
  python3 plans.py practice ;;
draw) python3 plans.py draw test ;;
certify|test|score) python3 plans.py "$1" ;;
*) sed -n 2,7p start.sh; exit 1 ;;
esac
