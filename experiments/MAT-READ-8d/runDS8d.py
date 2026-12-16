"""MAT-READ-8d step 2a: deepseek/deepseek-chat through OpenRouter, provider pinned to DeepSeek (no fallbacks), A2's prompt (8b: spec, core, whole
library, paper, scope) plus the predicate-form rule. One request per paper; a refusal is logged and ends the attempt. Key from the environment, never printed.
  python3 -u runDS8d.py"""
import json, os, re, sys, urllib.error, urllib.request
from pathlib import Path
import lib8d, run6a
from organum_harness import llm
from rule8d import RULE

OUT = lib8d.OUT / "DS"; OUT.mkdir(parents=True, exist_ok=True)
CAP = 1.00

def main():
    log = {}
    prompts = json.loads((Path.home() / "organum-data/mat-read-8b/prompts.json").read_text())
    for x in prompts:
        user = x["block"] + "\n" + x["tail"] + RULE
        system = llm.SUB_SYSTEM + "\n\n" + x["system"]
        body = json.dumps({"model": "deepseek/deepseek-chat", "max_tokens": 8000, "usage": {"include": True},
                           "provider": {"order": ["DeepSeek"], "allow_fallbacks": False},
                           "messages": [{"role": "system", "content": system}, {"role": "user", "content": user}]}).encode()
        req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
            "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "User-Agent": "organum-reader/1"})
        try:
            j = json.loads(urllib.request.urlopen(req, timeout=3000).read())
        except urllib.error.HTTPError as e:
            log[x["key"]] = {"http": e.code, "body": e.read()[:800].decode(errors="replace")}
        else:
            log[x["key"]] = {"ok": "choices" in j, "usage": j.get("usage"), "provider": j.get("provider"), "finish": (j.get("choices") or [{}])[0].get("finish_reason"), "head": json.dumps(j)[:400]}
            if "choices" in j: (OUT / f"{x['key']}.reply.json").write_text(json.dumps(j, ensure_ascii=False, indent=1))
        print(x["key"], "prompt chars", len(system) + len(user), json.dumps(log[x["key"]])[:600], flush=True)
    (OUT / "attempt.json").write_text(json.dumps(log, indent=1))
main()
