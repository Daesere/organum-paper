#!/usr/bin/env bash
# Fig. 2(a) past-trials test, Part B: Opus 4.6's stated answers (Thomas's machine, claude CLI signed in).
# Refuses unless LOCK.md is LOCKED and the frozen files match lock.json. Then 3 smoke calls, then all 460.
set -euo pipefail
cd "$(dirname "$0")/../../fig2a"
R=../runs/fig2a-past
grep -q "LOCKED by Thomas" $R/LOCK.md || { echo "LOCK.md is not LOCKED"; exit 1; }
python3 - <<'PY'
import json, hashlib, sys
from pathlib import Path
L = json.loads(Path("../runs/fig2a-past/lock.json").read_text())
bad = [f for f, h in L["files"].items() if hashlib.sha256((Path("../..") / f).read_bytes()).hexdigest() != h]
sys.exit(f"frozen files changed: {bad}") if bad else print("frozen files match lock.json")
PY
P="env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE=${READER_CLAUDE:-/home/thoma/organum-data/claude-2.1.353/claude}"
$P python3 past.py stated $R --smoke 3          # stops if the CLI serves any model but claude-opus-4-6
$P python3 past.py stated $R --workers ${W:-4}    # parallel, resumable (rerun to resume); about $27 at list price
echo "Done. Please commit and push runs/fig2a-past/stated (calls and stated.json)."
