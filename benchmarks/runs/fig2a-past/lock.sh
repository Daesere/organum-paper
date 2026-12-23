#!/usr/bin/env bash
# Writes lock.json (sha256 of every frozen file) and turns LOCK-draft.md into LOCK.md. Only on Thomas's go.
set -euo pipefail
cd "$(dirname "$0")/../../.."
F="benchmarks/fig2a/past.py benchmarks/fig2a/fresh.py benchmarks/fig2a/arms.py benchmarks/fig2a/retest.py
benchmarks/fig2a/opus_in_organum.py benchmarks/fig2a/calibration.py benchmarks/fig2a/score.py benchmarks/fig2a/stated.md
benchmarks/fig2a/rows.jsonl benchmarks/runs/fig2a-dev/dev30.json benchmarks/runs/fig2a-past/registrations.json.gz
benchmarks/runs/fig2a-past/shrunk.json benchmarks/runs/fig2a-past/completion.json benchmarks/runs/fig2a-past/run_stated.sh
benchmarks/reader/llm.py Lewis2026.lean"
python3 - $F <<'PY'
import hashlib, json, sys
from pathlib import Path
json.dump({"files": {f: hashlib.sha256(Path(f).read_bytes()).hexdigest() for f in sys.argv[1:]}},
          open("benchmarks/runs/fig2a-past/lock.json", "w"), indent=1)
PY
R=benchmarks/runs/fig2a-past
{ echo "# LOCKED by Thomas $(date -u +%FT%RZ)"; echo; sed '1d' $R/LOCK-draft.md; } > $R/LOCK.md
echo "lock.json and LOCK.md written; commit and push them before run_stated.sh"
