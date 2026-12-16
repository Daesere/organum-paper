"""MAT-READ-8d step 2b: second reader = Sonnet (same family as the restating step), A2's prompt (8b: whole library, cache layout) plus the
predicate-form rule; compile, one repair. Subscription route.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u runB8d.py"""
import json, os, re, sys
from pathlib import Path
import lib8d, run6a
from organum_harness import llm
from rule8d import RULE

def main():
    OUT = lib8d.OUT / "X"; OUT.mkdir(parents=True, exist_ok=True)
    prompts = json.loads((Path.home() / "organum-data/mat-read-8b/prompts.json").read_text())
    firsts = {}
    for x in prompts:
        firsts[x["key"]] = lib8d.call("X", f"{x['key']}.1", llm.SONNET, x["system"], x["block"], x["tail"] + RULE, reserve=3.0 if x["key"] == "P1" else 0.8)
    for x in prompts:
        first = firsts[x["key"]]["result"]; lean = run6a.blocks(first, "lean")
        ok, out = run6a.compile_(lean); n = 1
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-6000:], "repaired": None}
        text = first
        if not ok and lean.strip():
            user = llm.sub_prompt([{"role": "user", "content": x["tail"] + RULE}, {"role": "assistant", "content": first}, {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            j2 = lib8d.call("X", f"{x['key']}.2", llm.SONNET, x["system"], x["block"], user, reserve=0.6)
            lean2 = run6a.blocks(j2["result"], "lean"); ok2, out2 = run6a.compile_(lean2)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-6000:])
            if ok2: lean, text, ok = lean2, j2["result"], True
        (OUT / f"{x['key']}.lean").write_text(lean); (OUT / f"{x['key']}.json").write_text(run6a.blocks(text, "json") or "{}")
        (OUT / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(x["key"], "compile ok" if ok else f"FAILED {res}", "| spent", round(lib8d.spent(), 2), flush=True)

if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ: sys.exit(__doc__)
    main()
