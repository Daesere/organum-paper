#!/usr/bin/env bash
# Writes lock.json (sha256 of every frozen file) and turns LOCK-draft.md into LOCK.md. Only on Thomas's go,
# after smoke_cutoff.sh has been run and pushed.
set -euo pipefail
cd "$(dirname "$0")/../../.."
R=benchmarks/runs/fig2a-cutoff
ls $R/calls/gpt-4o-smoke/*.json >/dev/null 2>&1 || { echo "run smoke_cutoff.sh first"; exit 1; }
python3 - <<'PY' || exit 1
import json, sys
from pathlib import Path
sys.path.insert(0, "benchmarks/fig2a")
from cutoff import parse
F = sorted(Path("benchmarks/runs/fig2a-cutoff/calls/gpt-4o-smoke").glob("*.json"))
bad = [f.stem for f in F if parse(json.loads(f.read_text())["text"])[0] is None]
print(f"smoke replies: {len(F)}, unreadable: {bad or 'none'}")
sys.exit(1 if bad or len(F) != 3 else 0)
PY
F="benchmarks/fig2a/cutoff.py benchmarks/fig2a/fresh.py benchmarks/fig2a/arms.py benchmarks/fig2a/retest.py
benchmarks/fig2a/opus_in_organum.py benchmarks/fig2a/stated.md benchmarks/fig2a/rows.jsonl benchmarks/runs/fig2a-dev/dev30.json
$R/registrations.json.gz $R/completion.json $R/lead-draw.json $R/registry.json $R/run_cutoff.sh benchmarks/reader/llm.py Lewis2026.lean"
python3 - $F <<'PY'
import hashlib, json, sys
from pathlib import Path
json.dump({"files": {f: hashlib.sha256(Path(f).read_bytes()).hexdigest() for f in sys.argv[1:]}},
          open("benchmarks/runs/fig2a-cutoff/lock.json", "w"), indent=1)
PY
{ echo "# LOCKED by Thomas $(date -u +%FT%RZ)"; echo; sed '1d' $R/LOCK-draft.md; } > $R/LOCK.md
echo "lock.json and LOCK.md written; commit and push them before run_cutoff.sh"
