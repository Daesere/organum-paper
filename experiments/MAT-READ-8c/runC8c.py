"""MAT-READ-8c step 3c: arm C2, B2's prompt (retrieved library, rule, claim-listing step) to an open model through OpenRouter. Tries
deepseek/deepseek-chat first; if the request is refused for length, qwen/qwen-plus. OPENROUTER_API_KEY from the environment, never printed.
  python3 -u runC8c.py        stops at $3.00 of OpenRouter spend"""
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

import lib8c
import run6a
from organum_harness import llm

OUT = lib8c.OUT / "C2"
MODELS = ["deepseek/deepseek-chat", "qwen/qwen-plus"]
CAP = 3.00


def spent() -> float:
    return sum(json.loads(f.read_text()).get("usage", {}).get("cost", 0) for f in (OUT / "replies").glob("*.json"))


def call(name: str, system: str, user: str, model: str):
    f = OUT / "replies" / f"{name}.json"
    f.parent.mkdir(parents=True, exist_ok=True)
    if f.exists():
        return json.loads(f.read_text())
    if spent() >= CAP:
        sys.exit(f"STOPPED: OpenRouter spend {spent():.3f} at the cap")
    body = json.dumps({"model": model, "max_tokens": 30000, "usage": {"include": True},
                       "messages": [{"role": "system", "content": llm.SUB_SYSTEM + "\n\n" + system}, {"role": "user", "content": user}]}).encode()
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
        "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "User-Agent": "organum-reader/1"})
    try:
        j = json.loads(urllib.request.urlopen(req, timeout=3000).read())
    except urllib.error.HTTPError as e:
        return {"error": e.code, "body": e.read()[:500].decode(errors="replace")}
    if "choices" not in j:
        return {"error": "no choices", "body": json.dumps(j)[:500]}
    j["model_asked"] = model
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(name, model, "prompt", u.get("prompt_tokens"), "completion", u.get("completion_tokens"), "cost", u.get("cost"), "finish", j["choices"][0].get("finish_reason"), flush=True)
    return j


def ask(name: str, system: str, user: str):
    for m in MODELS:
        j = call(name, system, user, m)
        if "error" not in j:
            return j
        print(name, m, "refused:", j["error"], j["body"][:160].replace("\n", " "), flush=True)
    sys.exit(f"STOPPED {name}: no model took the prompt")


def main():
    for x in json.loads((lib8c.OUT / "prompts.json").read_text()):
        user = x["block"] + "\n" + x["tail_list"]
        j = ask(f"{x['key']}.1", x["system"], user)
        text = j["choices"][0]["message"]["content"] or ""
        lean = run6a.blocks(text, "lean")
        ok, out = run6a.compile_(lean)
        res = {"model": j["model_asked"], "first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-6000:], "repaired": None}
        if not ok and lean.strip() and spent() < CAP - 0.4:
            u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": text}, {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            j2 = call(f"{x['key']}.2", x["system"], u2, j["model_asked"])
            if "error" not in j2:
                t2 = j2["choices"][0]["message"]["content"] or ""
                lean2 = run6a.blocks(t2, "lean")
                ok2, out2 = run6a.compile_(lean2)
                res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-6000:])
                if ok2:
                    lean, text = lean2, t2
        (OUT / f"{x['key']}.lean").write_text(lean)
        (OUT / f"{x['key']}.json").write_text(run6a.blocks(text, "json") or "{}")
        (OUT / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(x["key"], "compile:", "ok" if ok else f"failed ({res['first_errors']}) repair {res['repaired']}", "| OpenRouter total", round(spent(), 4), flush=True)


if __name__ == "__main__":
    main()
