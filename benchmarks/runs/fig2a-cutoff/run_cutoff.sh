#!/usr/bin/env bash
# AFTER the lock (Thomas's machine): GPT-4o lead check (100 calls), then, only if it says go, the main
# test (1,229 calls). If GPT-4o's lead check says stop, GPT-4.1 runs its own lead check under the lock's
# fallback rule, and its main test only if that says go. Resumable: rerun the same command after a stop.
# Spend cap $25 per model (all its calls). Needs OPENROUTER_API_KEY.
set -euo pipefail
cd "$(dirname "$0")/../../fig2a"
R=../runs/fig2a-cutoff
grep -q "LOCKED by Thomas" $R/LOCK.md || { echo "LOCK.md is not LOCKED"; exit 1; }
python3 - <<'PY'
import json, hashlib, sys
from pathlib import Path
L = json.loads(Path("../runs/fig2a-cutoff/lock.json").read_text())
bad = [f for f, h in L["files"].items() if hashlib.sha256((Path("../..") / f).read_bytes()).hexdigest() != h]
sys.exit(f"frozen files changed: {bad}") if bad else print("frozen files match lock.json")
PY
go() { python3 -c "import json,sys; sys.exit(0 if json.load(open('$R/lead-$1.json'))['go'] else 1)"; }
run() {   # $1 = model
  python3 cutoff.py stated $R $1 lead --workers ${W:-8} --cap 25
  python3 cutoff.py lead $R $1
  if go $1; then
    python3 cutoff.py stated $R $1 main --workers ${W:-8} --cap 25
    echo "Done with $1. Please commit and push runs/fig2a-cutoff (calls/, stated-*.json, lead-*.json)."; return 0
  fi
  return 1
}
if [ -f $R/GPT4O-UNAVAILABLE.md ] || { [ -f $R/lead-gpt-4o.json ] && ! go gpt-4o; }; then
  run gpt-4.1 || echo "GPT-4.1's lead check also said stop. The test ends here. Please push runs/fig2a-cutoff."
else
  run gpt-4o || { echo "GPT-4o's lead check said stop; the lock's fallback is GPT-4.1."; run gpt-4.1 || echo "GPT-4.1's lead check also said stop. The test ends here. Please push runs/fig2a-cutoff."; }
fi
