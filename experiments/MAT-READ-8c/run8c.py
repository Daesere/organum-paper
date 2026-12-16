"""MAT-READ-8c step 3: arm A3 (Opus) or B2 (Sonnet + claim-listing step) on the retrieved library. P1 then P2, compile, one repair.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run8c.py A3|B2"""
import json
import os
import re
import sys

import lib8c
import run6a
from organum_harness import llm

MODEL = {"A3": llm.OPUS, "B2": llm.SONNET}


def main(arm: str):
    prompts = json.loads((lib8c.OUT / "prompts.json").read_text())
    firsts = {}
    for x in prompts:
        tail = x["tail_list"] if arm == "B2" else x["tail"]
        firsts[x["key"]] = lib8c.call(arm, f"{x['key']}.1", MODEL[arm], x["system"], x["block"], tail, reserve=5.0 if arm == "A3" else 2.0)
    for x in prompts:
        tail = x["tail_list"] if arm == "B2" else x["tail"]
        first = firsts[x["key"]]["result"]
        lean = run6a.blocks(first, "lean")
        ok, out = run6a.compile_(lean)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-6000:], "repaired": None}
        if not ok and lib8c.spent() < lib8c.CEILING - 6:
            user = llm.sub_prompt([{"role": "user", "content": tail}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            second = lib8c.call(arm, f"{x['key']}.2", MODEL[arm], x["system"], x["block"], user, reserve=1.0)["result"]
            lean2 = run6a.blocks(second, "lean")
            ok2, out2 = run6a.compile_(lean2)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-6000:])
            lean = lean2 if ok2 else lean
        texts = [json.loads(f.read_text())["result"] for f in sorted((lib8c.OUT / arm / "replies").glob(f"{x['key']}.[12].json"))]
        js = [b for b in (run6a.blocks(t, "json") for t in texts) if b]
        (lib8c.OUT / arm / f"{x['key']}.lean").write_text(lean)
        (lib8c.OUT / arm / f"{x['key']}.json").write_text(js[-1] if js else "{}")
        (lib8c.OUT / arm / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(arm, x["key"], "compile:", "ok" if ok else f"failed ({res['first_errors']}) repair {res['repaired']}", flush=True)


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ or sys.argv[1:] not in (["A3"], ["B2"]):
        sys.exit(__doc__)
    main(sys.argv[1])
