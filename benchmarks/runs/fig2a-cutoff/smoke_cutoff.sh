#!/usr/bin/env bash
# BEFORE the lock (Thomas's machine): 3 calls each to GPT-4o and GPT-4.1 on 3 prompt-development trials
# (dev30, not in the pool). Checks the OpenRouter key, the pinned snapshot, the OpenAI provider and the
# cost per call. About $0.06 in all. Needs OPENROUTER_API_KEY. Push calls/*-smoke afterwards.
set -euo pipefail
cd "$(dirname "$0")/../../fig2a"
R=../runs/fig2a-cutoff
for M in gpt-4o gpt-4.1; do python3 cutoff.py stated $R $M smoke; done
python3 - <<'PY'
import json
from pathlib import Path
for d in sorted(Path("../runs/fig2a-cutoff/calls").glob("*-smoke")):
    for f in sorted(d.glob("*.json")):
        r = json.loads(f.read_text())
        print(d.name, f.stem, r["served_model"], r["provider"], r["usage"].get("prompt_tokens"), r["usage"].get("completion_tokens"), f"${r['usd']:.4f}")
PY
echo "Smoke done. Please commit and push runs/fig2a-cutoff/calls/*-smoke."
