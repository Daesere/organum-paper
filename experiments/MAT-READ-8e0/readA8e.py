"""MAT-READ-8e0 step 3: reader A (Opus, A2 setup, cached library and paper) states and proves claimA over the shared block.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u readA8e.py"""
import json
import lib8e, run6a
from organum_harness import llm

def main():
    x = lib8e.prompt(); block = (lib8e.pdir() / "block.lean").read_text(); cs = lib8e.claims()
    user = ("## Task (this replaces the formalise-everything task and its reply format)\n\nThe file below compiles. It holds, per sentence of the abstract, a block type and the paper's data.\n\n```lean\n"
            + block + "\n```\n\n" + lib8e.FORM.replace("{S}", "A") + "\n\n" + lib8e.sentences_text(cs))
    j = lib8e.call("A", "1", llm.OPUS, x["system"], x["block"], user, reserve=0.8)
    codes = lib8e.parts(j["result"]); res = {ns: lib8e.state("A", block, codes.get(ns, ""), ns, "A") if ns in codes else {"ok": False, "missing": True} for ns, _ in cs}
    first = {k: v["ok"] for k, v in res.items()}
    bad = {k: v for k, v in res.items() if not v["ok"]}
    if bad:
        u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": j["result"]}, {"role": "user", "content":
            "These did not compile:\n" + "\n".join(f"{k}:\n```\n{v.get('out','')[:5000]}\n```" for k, v in bad.items()) + "\nReply with the corrected blocks for those only, same format."}])
        j2 = lib8e.call("A", "2", llm.OPUS, x["system"], x["block"], u2, reserve=0.5)
        for ns, c in lib8e.parts(j2["result"]).items():
            if ns in bad: codes[ns] = c; res[ns] = lib8e.state("A", block, c, ns, "A")
    (lib8e.pdir() / "A.json").write_text(json.dumps({"codes": codes, "first": first, "res": res}, indent=1, ensure_ascii=False))
    for k, v in res.items(): print("A", k, "first", first[k], "final", v["ok"], v.get("b"))
    print("spent", round(lib8e.spent(), 2))

main()
