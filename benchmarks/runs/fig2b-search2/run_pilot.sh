#!/usr/bin/env bash
# Fig. 2(b) search pilot (Haiku, 60 tasks, three arms). Not a locked test: its only use is the go/no-go in
# runs/fig2b-search/DESIGN-draft.md. Run on Thomas's machine from benchmarks/fig2b:
#   env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE=... bash ../runs/fig2b-search2/run_pilot.sh
set -euo pipefail
R=../runs/fig2b-search2; M=claude-haiku-5-5
want=$(grep -o 'tasks.json sha256 starts [0-9a-f]*' $R/PILOT.md | awk '{print $4}')
[ "$want" = "$(sha256sum $R/tasks.json | cut -c1-16)" ] || { echo "tasks.json does not match PILOT.md"; exit 1; }
git diff --quiet HEAD -- $R combo.py combo_run.py scale_run.py arms-v2.jsonl ../reader/llm.py || { echo "pilot files changed since the last commit"; exit 1; }
SMOKE=c-3-low-00,c-4-high-01        # one task with an answer, one with none; smoke tasks are pilot tasks
for A in alone selfcheck gated; do
  python3 combo_run.py $A $R/tasks.json $R/$A-$M --model $M --ids $SMOKE --smoke --workers 2
done
echo "smoke passed; all 60 tasks, three arms at once"
pids=()
for A in alone selfcheck gated; do
  python3 combo_run.py $A $R/tasks.json $R/$A-$M --model $M --workers ${W:-4} --lean-jobs 2 > $R/$A-$M.log 2>&1 &
  pids+=($!)
done
fail=0
for p in "${pids[@]}"; do wait $p || fail=1; done
if [ $fail = 1 ]; then
  tail -n 3 $R/*-$M.log
  echo "an arm stopped (see its .log). Finished tasks are kept: run this script again to resume."; exit 1
fi
python3 combo_run.py score $R/tasks.json $R --model $M
echo "Done. Please commit and push runs/fig2b-search2."
