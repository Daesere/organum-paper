#!/usr/bin/env bash
# Every test from start to end with made-up replies, in a copy: once so that they succeed, once so that they fail.
# No model is called and nothing here is drawn for the real tests.   ./trial.sh pass   ./trial.sh fail
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/../.."
copy=$(mktemp -d)
trap 'rm -rf "$copy"' EXIT
cp -r . "$copy/repo"
cd "$copy/repo/benchmarks/loop"
rm -rf results project/LoopTests/{Answers,Results} drawn/{test,earlier,run,kinds-test,kinds-test-seed,haiku-test}.json lock.json
export LOOP_FAKE=test_loop PYTHONPATH=. TRIAL="$1"
start=../../loop-tests/start.sh
mkdir results
echo '{"tries": 3}' > results/tries.json
if [ "$1" = fail ]; then
  export FAKE_FAIL=KCL                                      # no challenge on sounds is solved
  echo '{"chosen": null}' > results/haiku-practice.json     # no size of table qualified
else
  echo '{"chosen": 300}' > results/haiku-practice.json
  echo '{"compare": true, "entries": true}' > results/harder.json
fi
step() { echo "== $1 $(date +%T)"; }
step draw;    $start draw
step certify; $start certify
if [ "$1" = fail ]; then                                    # somebody changes a file after the lock: the run must not start
  cp prompts/run-solver.md /tmp/run-solver.md && echo >> prompts/run-solver.md
  if $start run; then echo "WRONG: a changed file was not noticed"; exit 1; fi
  mv /tmp/run-solver.md prompts/run-solver.md
fi
step run;     $start run
step person;  python3 trial_person.py records; python3 trial_person.py kinds
step finish;  echo yes | $start finish
step end
if [ -n "${TRIAL_KEEP:-}" ]; then rm -rf "$TRIAL_KEEP"; mkdir -p "$TRIAL_KEEP"; cp -r project/LoopTests/Results results ../../loop-tests/CERTIFY.md "$TRIAL_KEEP"; fi
