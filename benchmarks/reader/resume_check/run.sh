#!/bin/bash
# The crash test: read 3 stand-in papers with real Lean and stand-in models, kill the reader at event k (every file
# write, before and after; every lake/lean step, before and after; every model call), resume, and compare with a run
# that was never killed. Needs lake on PATH and a local clone of Organum with tag v0.2.0.
#   ORGANUM_REPO=~/Organum bash run.sh [jobs] [step]     (step 5: every fifth kill point)
set -u
H=$(cd "$(dirname "$0")" && pwd); W=$(mktemp -d); JOBS=${1:-1}; STEP=${2:-1}
export READER=$(dirname "$H") ORGANUM_REPO=${ORGANUM_REPO:-$HOME/Organum} OPENROUTER_API_KEY=stand-in W H
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN
python3 - "$W" <<'P'
import json, sys
T = {k: f"We measured a melting point of 450 K. It is higher than 400 K.{'' if k == 'A' else ' Batch ' + k + '.'}" for k in "ABC"}
ps = []
for k, t in T.items():
    open(f"{sys.argv[1]}/{k}.txt", "w").write(t)
    ps.append({"id": f"T{k}", "text_path": f"{sys.argv[1]}/{k}.txt", "source": {"tier": "seed"},
               "claims_all": ["The melting point was 450 K.", "It is higher than 400 K."],
               "claims": ["The melting point was 450 K.", "It is higher than 400 K."]})
json.dump({"papers": ps}, open(f"{sys.argv[1]}/papers.json", "w"))
P
go() { EVLOG=$1/events-$2.jsonl KILL_AT=$2 python3 "$H/drive.py" --run t --papers "$W/papers.json" --route sub --grow --full \
       --join both --headline-max-usd 5 --data "$1" > "$1/out-$2.txt" 2>&1; echo $?; }
export -f go
mkdir "$W/ref"; [ "$(go "$W/ref" 0)" = 0 ] || { cat "$W/ref/out-0.txt"; exit 1; }
N=$(wc -l < "$W/ref/events-0.jsonl"); echo "reference run: $N kill points"
one() { d=$W/k$1; mkdir -p "$d"; a=$(go "$d" "$1"); b=$(go "$d" 0)
        echo "{\"k\":$1,\"kill_exit\":$a,\"resume_exit\":$b,\"cmp\":$(python3 "$H/cmp.py" "$W/ref" "$d" "$1")}"; rm -rf "$d/t/library/.lake"; }
export -f one
seq 1 "$STEP" "$N" | xargs -P "$JOBS" -I{} bash -c 'one {}' > "$W/results.jsonl"
python3 - "$W/results.jsonl" <<'P'
import json, sys
rs = [json.loads(l) for l in open(sys.argv[1])]
bad = [r for r in rs if r["kill_exit"] != 137 or r["resume_exit"] != 0 or r["cmp"]["bad"] or r["cmp"]["rewritten"]]
print(f"{len(rs)} kill points; {len(bad)} failed; {sum(bool(r['cmp']['interrupted']) for r in rs)} cut a model call short (asked again, logged)")
for r in bad: print(json.dumps(r))
sys.exit(1 if bad else 0)
P
