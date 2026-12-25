#!/usr/bin/env bash
# The four tests from start to end with made-up replies, in a copy: once so that they succeed, once so that they fail.
# No model is called and nothing here is drawn for the real tests.   ./trial.sh pass   ./trial.sh fail
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/../.."
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -r . "$copy/repo"
cd "$copy/repo/benchmarks/loop"
rm -rf results project/LoopTests/{Answers,Results} drawn/{test,earlier,run,kinds-test}.json
export LOOP_FAKE=test_loop PYTHONPATH=. TRIAL="$1"
[ "$1" = fail ] && export FAKE_FAIL=KCL                     # no challenge on sounds is solved
step() { echo "== $*"; "$@" | tail -"${KEEP:-1}"; }
step python3 reason.py draw test earlier
mkdir -p results && echo '{"tries": 3}' > results/tries.json
step python3 reason.py prove
step python3 reason.py entries
step python3 reason.py run
step python3 trial_person.py records
KEEP=9 step python3 results.py reason
step python3 run.py draw
step python3 run.py entries
step python3 run.py certify
[ "$1" = fail ] && echo >> prompts/run-solver.md            # somebody changes a file in the middle of the run
KEEP=2 step python3 run.py go
KEEP=2 step python3 run.py score
step python3 kinds.py draw test
step python3 kinds.py enter test
step python3 trial_person.py kinds
step python3 kinds.py ask
KEEP=9 step python3 kinds.py score
KEEP=9 step python3 results.py main
if [ -n "${TRIAL_KEEP:-}" ]; then rm -rf "$TRIAL_KEEP"; mkdir -p "$TRIAL_KEEP"; cp -r project/LoopTests/Results results "$TRIAL_KEEP"; fi
