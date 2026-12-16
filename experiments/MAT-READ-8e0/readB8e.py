"""MAT-READ-8e0 step 4: reader B, identical input for both: the sentences, the block file (types and data) and the library words it uses.
DeepSeek (OpenRouter, DeepSeek's own provider, no fallbacks) or Sonnet (subscription). One call for the 3 claims; one repair.
  python3 -u readB8e.py ds        (OPENROUTER_API_KEY)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u readB8e.py son"""
import json, os, re, sys, urllib.error, urllib.request
import lib8e
from organum_harness import llm

SYS = "You read one scientific claim at a time and state it in Lean 4 over a given data block."


def words(system, block):
    """core files whose declarations the block names, plus the library words it names, closed under dependency"""
    code = re.sub(r"(?s)/-.*?-/", "", block)
    i, j = system.index("## The library's core"), system.index("## The library index")
    core = re.split(r"(?m)^(?=-- file )", system[i:j])[1:]
    used_core = [c for c in core if "Unit.lean" in c[:60] or "Observation.lean" in c[:60] or
                 any(re.search(r"(?<![\w.])(?:Organum\.)?" + re.escape(n.split(".")[-1]) + r"(?![\w'])", code)
                     for n in re.findall(r"(?m)^(?:structure|inductive|def|class|abbrev)\s+([\w.]+)", c))]
    k = system.index("## The definition of every")
    ents = {e[3:].split(":")[0]: e.rstrip() for e in re.split(r"(?m)^(?=-- \S+: write it in full)", system[k:]) if e.startswith("-- ")}
    named = lambda t: {n for n in ents if re.search(r"(?<![\w.])" + re.escape(n) + r"(?![\w'])", t)}
    keep, new = set(), named(code)
    while new:
        keep |= new
        new = set().union(*[named(re.sub(r"(?s)/-.*?-/", "", ents[n])) for n in new]) - keep
    return "## Library core used\n\n" + "".join(used_core) + "\n## Library words used\n\n" + "\n\n".join(ents[n] for n in ents if n in keep), len(used_core), len(keep)


def user_text():
    x = lib8e.prompt(); block = (lib8e.OUT / "block.lean").read_text(); cs = lib8e.claims()
    w, nc, nw = words(x["system"], block)
    print("words: core files", nc, "library words", nw, "chars", len(w), "| block chars", len(block))
    return (w + "\n\n## The block file (compiles; `import Reading.All6a` gives the library)\n\n```lean\n" + block + "\n```\n\n## Task\n\n"
            + lib8e.FORM.replace("{S}", "B") + "\n\n" + lib8e.sentences_text(cs))


def ds(messages, name, log):
    f = lib8e.OUT / "DS" / f"{name}.json"
    if f.exists(): return json.loads(f.read_text())
    spent = sum((json.loads(p.read_text()).get("usage") or {}).get("cost") or 0 for p in (lib8e.OUT / "DS").glob("*.json"))
    if spent >= 0.9: sys.exit("OpenRouter ceiling")
    body = json.dumps({"model": "deepseek/deepseek-chat", "max_tokens": 16000, "usage": {"include": True},
                       "provider": {"order": ["DeepSeek"], "allow_fallbacks": False}, "messages": messages}).encode()
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=body, headers={
        "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "User-Agent": "organum-reader/1"})
    try:
        j = json.loads(urllib.request.urlopen(req, timeout=1800).read())
    except urllib.error.HTTPError as e:
        sys.exit(f"DeepSeek refused: HTTP {e.code} {e.read()[:800]!r}")
    if "choices" not in j: sys.exit("DeepSeek no choices: " + json.dumps(j)[:800])
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    print("DS", name, j.get("provider"), j.get("usage"), j["choices"][0].get("finish_reason"))
    return j


def main(who):
    block = (lib8e.OUT / "block.lean").read_text(); cs = lib8e.claims(); user = user_text()
    D = lib8e.OUT / ("DS" if who == "ds" else "SB"); D.mkdir(parents=True, exist_ok=True)
    def ask(n, turns):
        if who == "ds":
            return ds([{"role": "system", "content": SYS}] + turns, str(n), D)["choices"][0]["message"]["content"]
        return lib8e.call("SB", str(n), llm.SONNET, SYS, None, llm.sub_prompt(turns), reserve=0.2 if n == 1 else 0.15)["result"]
    turns = [{"role": "user", "content": user}]
    first_text = ask(1, turns)
    def run(codes, only):
        return {ns: lib8e.state(who, block, codes[ns], ns, "B") if ns in codes else {"ok": False, "missing": True, "out": "no block for this claim"} for ns, _ in cs if ns in only}
    codes = lib8e.parts(first_text); res = run(codes, [n for n, _ in cs])
    first = {k: v["ok"] for k, v in res.items()}
    bad = {k: v for k, v in res.items() if not v["ok"]}
    if bad and (who == "ds" or lib8e.spent() + 0.15 < lib8e.CEILING):
        msg = "These did not compile:\n" + "\n".join(f"{k}:\n```\n{v.get('out','')[:4000]}\n```" for k, v in bad.items()) + "\nReply with the corrected blocks for those only, same format (header `### C<n>` then one ```lean block)."
        new = lib8e.parts(ask(2, turns + [{"role": "assistant", "content": first_text}, {"role": "user", "content": msg}]))
        codes.update({k: v for k, v in new.items() if k in bad}); res.update(run(codes, bad))
    (D / "result.json").write_text(json.dumps({"codes": codes, "first": first, "res": res, "prompt_chars": len(user)}, indent=1, ensure_ascii=False))
    for k, v in res.items(): print(who, k, "first", first[k], "final", v["ok"], v.get("b"), v["errors"] if not v["ok"] and "errors" in v else "")
    print("spent sub", round(lib8e.spent(), 2))

main(sys.argv[1])
