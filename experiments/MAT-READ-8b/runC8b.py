"""MAT-READ-8b step 4a: arm C, the same prompt as A2 (system, paper block, tail with the one rule) to an open model through OpenRouter.
deepseek/deepseek-chat has 163,840 tokens of context and the prompt is about 620,000: it cannot take it. Fallback qwen/qwen-plus (1M).
  python3 -u runC8b.py        needs OPENROUTER_API_KEY in the environment (never printed or saved); stops at $2.50 of OpenRouter spend"""
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1] / "harness"), str(HERE.parents[1] / "experiments" / "MAT-READ-5")]
from organum_harness import llm  # noqa: E402
import run6a  # noqa: E402

OUT = Path.home() / "organum-data" / "mat-read-8b" / "C"
MODEL = "qwen/qwen-plus"
CAP = 2.50


def spent() -> float:
    return sum(json.loads(f.read_text()).get("usage", {}).get("cost", 0) for f in (OUT / "replies").glob("*.json"))


def call(name: str, system: str, user: str) -> dict:
    f = OUT / "replies" / f"{name}.json"
    f.parent.mkdir(parents=True, exist_ok=True)
    if f.exists():
        return json.loads(f.read_text())
    if spent() >= CAP:
        sys.exit(f"STOPPED: OpenRouter spend {spent():.3f} at the cap")
    body = json.dumps({"model": MODEL, "max_tokens": 32000, "usage": {"include": True},
                       "messages": [{"role": "system", "content": llm.SUB_SYSTEM + "\n\n" + system}, {"role": "user", "content": user}]}).encode()
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
        "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "User-Agent": "organum-reader/1"})
    try:
        j = json.loads(urllib.request.urlopen(req, timeout=3000).read())
    except urllib.error.HTTPError as e:
        sys.exit(f"STOPPED {name}: HTTP {e.code} {e.read()[:600]!r}")
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(name, "prompt", u.get("prompt_tokens"), "completion", u.get("completion_tokens"), "cost", u.get("cost"), "finish", j["choices"][0].get("finish_reason"), flush=True)
    return j


def main():
    for x in json.loads((OUT.parent / "prompts.json").read_text()):
        j = call(f"{x['key']}.1", x["system"], x["block"] + "\n" + x["tail"])
        text = j["choices"][0]["message"]["content"] or ""
        lean = run6a.blocks(text, "lean")
        ok, out = run6a.compile_(lean)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-6000:], "repaired": None}
        if not ok and lean.strip():
            user = llm.sub_prompt([{"role": "user", "content": x["block"] + "\n" + x["tail"]}, {"role": "assistant", "content": text},
                                   {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            t2 = call(f"{x['key']}.2", x["system"], user)["choices"][0]["message"]["content"] or ""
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
