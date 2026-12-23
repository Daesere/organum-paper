#!/usr/bin/env bash
# BEFORE the lock (Thomas's machine): 3 calls to GPT-4o on 3 prompt-development trials (done 2026-12-23)
# (dev30, not in the pool). Checks the OpenRouter key, the pinned snapshot, the OpenAI provider and the
# cost per call. About $0.04 in all. Needs OPENROUTER_API_KEY. Push calls/*-smoke afterwards.
set -euo pipefail
cd "$(dirname "$0")/../../fig2a"
R=../runs/fig2a-cutoff
python3 cutoff.py stated $R gpt-4o smoke
python3 - <<'PY'
import json
from pathlib import Path
for d in sorted(Path("../runs/fig2a-cutoff/calls").glob("*-smoke")):
    for f in sorted(d.glob("*.json")):
        r = json.loads(f.read_text())
        print(d.name, f.stem, r["served_model"], r["provider"], r["usage"].get("prompt_tokens"), r["usage"].get("completion_tokens"), f"${r['usd']:.4f}")
PY
echo "Smoke done. Please commit and push runs/fig2a-cutoff/calls/*-smoke."
