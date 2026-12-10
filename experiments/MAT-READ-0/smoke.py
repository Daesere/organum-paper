"""MAT-READ-0 smoke test: the baseline formaliser (Lean against the library, compile-and-repair loop,
cap 3 repairs, one paper per call, items that do not fit noted in the same output) on the first two
papers of the reading order.

Usage: python3 -I smoke.py ORDER_JSON PAPERS_DIR   (needs `anthropic`, ANTHROPIC_API_KEY, lake)
Writes smoke.json: per paper the attempts (reply, compile result, tokens), the final Lean, the notes,
and the totals. The cost is computed from the token counts at claude-haiku-5-5's published prices."""
import json, os, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
from organum_harness import formalise, reader  # noqa: E402

if not os.environ.get("ANTHROPIC_API_KEY"):
    sys.exit("ANTHROPIC_API_KEY is not set; the smoke test makes no call.")
import anthropic  # noqa: E402

order = [e for e in json.loads(Path(sys.argv[1]).read_text()) if e["kind"] == "paper"][:2]
lib = reader.public_library(ROOT)
client = anthropic.Anthropic()
out = []
for e in order:
    text = (Path(sys.argv[2]) / f"{e['key'].replace('/', '_')}.txt").read_text()
    r = formalise.formalise(text, lib, ROOT, client)
    tot = {k: sum(a[k] for a in r["attempts"]) for k in
           ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}
    out.append({"paper": e["key"], "rank": e["rank"], "title": e["title"], "compiled": r["ok"], "repairs": r["repairs"],
                "tokens": tot, "cost_usd": formalise.cost(r["attempts"]),
                "not_fitting": r["attempts"][-1].get("not_fitting", []), "final_lean": r["final_lean"],
                "attempts": [{k: v for k, v in a.items() if k != "reply"} | {"reply_chars": len(a["reply"])}
                             for a in r["attempts"]]})
    print(e["key"], "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], tot, f"${out[-1]['cost_usd']:.4f}", flush=True)
Path("smoke.json").write_text(json.dumps(out, indent=1) + "\n")
