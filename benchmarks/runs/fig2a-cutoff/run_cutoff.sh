#!/usr/bin/env bash
# AFTER the lock (Thomas's machine): GPT-4o lead check (100 calls), then, only if it says go, the main
# test (1,229 calls). If GPT-4o's lead check says stop, the test ends there (no fallback model; lock,
# "No fallback"). Resumable: rerun the same command after a stop. Spend cap $25 (all GPT-4o calls).
# Needs OPENROUTER_API_KEY.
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
python3 cutoff.py stated $R gpt-4o lead --workers ${W:-8} --cap 25
python3 cutoff.py lead $R gpt-4o
if go gpt-4o; then
  python3 cutoff.py stated $R gpt-4o main --workers ${W:-8} --cap 25
  echo "Done. Please commit and push runs/fig2a-cutoff (calls/, stated-*.json, lead-*.json)."
else
  echo "GPT-4o's lead check said stop. The test ends here (no fallback). Please commit and push runs/fig2a-cutoff."
fi
