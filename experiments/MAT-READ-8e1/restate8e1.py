"""MAT-READ-8e1 step 2: each reader restates its 8e0 predicate with each numberless vague word as a parameter; one call per reader and paper, one repair.
Writes <paper>/R/<reader>.json: {claim: {code, params, ok}}; a claim with no vague word, or whose restatement fails, keeps its 8e0 code.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u restate8e1.py"""
import json, re
import lib8e1 as L

SYS = "You read one scientific claim at a time and state it in Lean 4 over a given data block."
TASK = """Above are a block file (compiles; `import Reading.All6a` gives the library), sentences of a paper's abstract, and your own earlier predicates for them.
For each claim whose sentence uses a word of degree or amount that comes with no number (for example "impressive", "several", "efficient"), restate your predicate with that word as an explicit parameter:
* signature `def {name} (θ_<word> : Rat) (b : Block) : Prop` (one `θ_<word>` per such word, all before `b`; `<word>` is the sentence's word, lower case, letters and `_` only);
* your chosen value as a named reading, `def reading_<word> : Rat := ...`;
* θ_<word> is the least amount that satisfies the word: a fraction for a degree word (e.g. least relative improvement), a count for an amount word. Say in a docstring what it measures. Every number your predicate takes from your reading of that word must come from θ_<word>;
* `theorem {name}_holds : {name} reading_<word> ... block := ...`.
Change nothing else in what the predicate says, and keep taking every value from `b`. If a word cannot be given a numeric parameter over this block, leave it and say why. No `sorry`, `axiom` or `native_decide`.
Reply, for each claim you restate, with a header line `### C<n>` followed by one ```lean block holding `namespace C<n> ... end C<n>` (no imports); nothing for claims you leave unchanged. End with one ```json block listing every claim:
{{"claims": [{{"claim": "C4", "params": [{{"word": "...", "value": "...", "meaning": "..."}}], "left": [{{"word": "...", "why": "..."}}]}}]}}"""


def parse(text):
    heads = list(re.finditer(r"(?m)^###\s*(C\d+)[^\n]*$", text))
    out = {}
    for h, nxt in zip(heads, heads[1:] + [None]):
        m = re.search(r"(?ms)^```lean[^\n]*\n(.*?)^```", text[h.end():nxt.start() if nxt else len(text)])
        if m: out[h.group(1)] = m.group(1)
    notes = re.findall(r"(?ms)^```json[^\n]*\n(.*?)^```", text)
    return out, {c["claim"]: c for c in (json.loads(notes[-1], strict=False)["claims"] if notes else [])}


def params(code, name):
    """[word] of the parameters, in order"""
    m = re.search(r"(?ms)^def " + name + r"\b(.*?)\(\s*b\s*:", code)
    return re.findall(r"θ_(\w+)", m.group(1)) if m else []


def check(block, r, code):
    name = L.CLAIMNAME[r]
    ok, out, _ = L.compile_(block + "\n" + code)
    ps = params(code, name)
    missing = [w for w in ps if not re.search(r"(?m)^def reading_" + w + r"\b", code)]
    holds = bool(re.search(r"(?m)^theorem " + name + r"_holds\b", code))
    return ok and not L.banned(code) and bool(ps) and not missing, out, ps, holds


def run(p, r):
    block = (L.d1(p) / "block.lean").read_text()
    res = L.old(p, r); name = L.CLAIMNAME[r]; cs = [(n, s) for n, s in L.claims(p) if n in res["codes"]]
    user = (f"```lean\n{(L.d0(p) / 'block.lean').read_text()}\n```\n\n## Sentences\n\n" + "\n".join(f"- {n}: \"{s}\"" for n, s in cs)
            + "\n\n## Your earlier predicates\n\n" + "\n".join(f"### {n}\n```lean\n{res['codes'][n] if res['res'][n]['ok'] else L.noproofs(res['codes'][n])}\n```" for n, _ in cs)
            + "\n\n## Task\n\n" + TASK.format(name=name))

    def ask(n, turns):
        if r == "G":
            return L.openrouter([{"role": "system", "content": SYS}] + turns, p, "R", str(n))
        L.d1(p)
        return L.lib8e.call("R" + r, str(n), L.MODEL[r], SYS, None, L.llm.sub_prompt(turns), reserve=0.6)["result"]

    turns = [{"role": "user", "content": user}]
    text = ask(1, turns)
    codes, notes = parse(text)
    got = {n: check(block, r, c) for n, c in codes.items()}
    first = {n: g[0] for n, g in got.items()}
    bad = {n: g for n, g in got.items() if not g[0]}
    if bad:
        msg = "These did not compile or lack a parameter or its reading:\n" + "\n".join(f"{n}:\n```\n{g[1][:4000]}\n```" for n, g in bad.items()) + "\nReply with the corrected blocks for those only, same format."
        new, _ = parse(ask(2, turns + [{"role": "assistant", "content": text}, {"role": "user", "content": msg}]))
        for n, c in new.items():
            if n in bad: codes[n] = c; got[n] = check(block, r, c)
    defonly = set()     # as in 8e0: a definition whose proof fails is still compared
    for n in codes:
        if not got[n][0]:
            g = check(block, r, L.noproofs(codes[n]))
            if g[0]: got[n] = (True, g[1], g[2], False); defonly.add(n)
    out = {}
    for n, _ in cs:
        if n in codes and got[n][0]:
            out[n] = {"code": codes[n], "params": got[n][2], "restated": True, "ok": True, "holds": got[n][3], "first": first.get(n), "definition_only": n in defonly, "note": notes.get(n)}
        else:
            out[n] = {"code": res["codes"][n], "params": [], "restated": False, "ok": res["res"][n]["ok"], "holds": res["res"][n]["ok"], "failed_restatement": n in codes, "note": notes.get(n)}
        print(p, r, n, "restated" if out[n]["restated"] else ("RESTATEMENT FAILED" if out[n].get("failed_restatement") else "unchanged"), out[n]["params"],
              [x.get("value") for x in (notes.get(n) or {}).get("params", [])], "left", [x.get("word") for x in (notes.get(n) or {}).get("left", [])])
    d = L.d1(p) / "R"; d.mkdir(exist_ok=True)
    (d / f"{r}.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    for p in L.PAPERS:
        for r in L.READERS:
            run(p, r)
    print("imputed", round(L.lib8e.spent(), 2), "openrouter", round(L.router_spent(), 3))
