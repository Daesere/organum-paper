"""MAT-READ-8e0 step 5: Sonnet tries `∀ b, claimA b ↔ claimB b` for every pair of a paper (both B readers in one call), or refutes it with a
counterexample block; one repair. Lean decides: proved / refuted / failed / timed out.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub PAPER=<id> python3 -u equiv8e.py            (PAPER=check: only compile the combined files, no call)"""
import json, os, re, subprocess, sys
import lib8e, run6a
from organum_harness import llm

SYS = "You compare Lean 4 formalisations of one scientific claim made by independent readers over the same data type."
TASK = """The file above compiles (`import Reading.All6a` gives the library). For each pair below, A's predicate and B's predicate state the claim of one sentence over the same block type. For pair k, try to prove
`theorem eq_<k> : ∀ b : <Block>, <claimA> b ↔ <claimB> b`
with the exact names listed. If the two are not equivalent, prove instead
`theorem neq_<k> : ¬ ∀ b : <Block>, <claimA> b ↔ <claimB> b`
by giving a block (for example `{ C4.block with someField := ... }`) on which one predicate holds and the other fails; you may use the readers' `..._holds` theorems there. Try for real; write one of the two per pair, and no `sorry`, `axiom` or `native_decide` (leave a pair out of the Lean if you can do neither). Your code is appended to the file: no imports, fully qualified names, nothing wrapped in the readers' namespaces.
Reply with one ```lean block, then one ```json block: {"pairs": [{"k": "...", "result": "equivalent"|"different"|"unsettled", "divergence": null | {"type": "threshold|sign|quantifier|scope", "note": "<the first point where they diverge, one sentence>"}}]} with every pair listed."""


def readers():
    d = lib8e.pdir()
    A = json.loads((d / "A.json").read_text())
    out = {"A": A}
    for name, sub in (("G", "GPT"), ("S", "SB")):
        f = d / sub / "result.json"
        if f.exists(): out[name] = json.loads(f.read_text())
    return out


def noproofs(c):
    """a reader whose proof failed still has a definition to compare"""
    return re.sub(r"(?ms)^theorem\b.*?(?=^(?:def|abbrev|theorem|structure|inductive|namespace|end|/-)|\Z)", "", c)


def wrap(tag, r):
    codes = [re.sub(r"(?m)^(namespace (C\d+))[ \t]*$", r"\1\nopen _root_.\2", c if r["res"][ns]["ok"] else noproofs(c)) for ns, c in r["codes"].items()]
    return f"\nnamespace {tag}x\n" + "\n".join(l for c in codes for l in c.splitlines() if not l.startswith("import ")) + f"\nend {tag}x\n"


def combined():
    R = readers()
    base = (lib8e.pdir() / "block.lean").read_text() + "".join(wrap(t, r) for t, r in R.items())
    pairs = [(f"{ns}_{t}", ns, t) for t, r in R.items() if t != "A" for ns, _ in lib8e.claims()
             if ns in R["A"]["codes"] and ns in r["codes"]]
    return base, pairs


def compile_(src):
    try:
        ok, out, n = lib8e.compile_(src)
        return ok, out, False
    except subprocess.TimeoutExpired:
        return False, "timed out", True


def status(base, lean, pairs):
    full = base + "\n" + lean + "\n"
    names = re.findall(r"(?m)^theorem\s+((?:n?eq)_\w+)", lean)
    ok, out, to = compile_(full + "".join(f"#print axioms {n}\n" for n in names))
    errs = [int(m) for m in re.findall(r"Check\.lean:(\d+):\d+: error", out)]
    marks = [(m.group(1), full[:m.start()].count("\n") + 1) for m in re.finditer(r"(?m)^(?:theorem|lemma|def|abbrev|end|namespace)\s*(\S*)", full)]
    good, detail = {}, {}
    for i, (name, line) in enumerate(marks):
        if name not in names: continue
        end = marks[i + 1][1] if i + 1 < len(marks) else full.count("\n") + 1
        body = "\n".join(full.splitlines()[line - 1:end - 1])
        m = re.search("'?" + re.escape(name) + r"'? depends on axioms: \[([^\]]*)\]", out)
        clean = m or re.search("'?" + re.escape(name) + r"'? does not depend on any axioms", out)
        extra = sorted({a.strip() for a in m.group(1).split(",")} - {"propext", "Classical.choice", "Quot.sound"}) if m else []
        good[name] = bool(clean) and not extra and not any(line <= e < end for e in errs) and not re.search(r"\b(sorry|native_decide)\b", body)
        detail[name] = {"errors": [e for e in errs if line <= e < end][:3], "extra_axioms": extra}
    st = {}
    for k, *_ in pairs:
        st[k] = "timed out" if to else "proved" if good.get("eq_" + k) else "refuted" if good.get("neq_" + k) else "failed"
    outside = [e for e in errs if not any(marks[i][0] in names and marks[i][1] <= e < (marks[i + 1][1] if i + 1 < len(marks) else 10**9) for i in range(len(marks)))]
    return st, detail, out, outside


def main():
    base, pairs = combined()
    d = lib8e.pdir() / "EQ"; d.mkdir(exist_ok=True)
    ok, out, _ = compile_(base)
    print(lib8e.PAPER, "combined compiles", ok, "pairs", [p[0] for p in pairs])
    if not ok:
        print(out[-2000:]); sys.exit(1)
    if "--check" in sys.argv: return
    R = readers()
    listing = "\n".join(f"- k={k}: A `Ax.{ns}.claimA`, B `{t}x.{ns}.claimB`, block type `{ns}.Block`" for k, ns, t in pairs)
    user = f"```lean\n{base}\n```\n\n## Pairs\n\n{listing}\n\n{TASK}"
    j = lib8e.call("EQ", "1", llm.SONNET, SYS, None, user, reserve=1.0)
    lean = run6a.blocks(j["result"], "lean"); text = j["result"]
    st, detail, out, outside = status(base, lean, pairs)
    first = dict(st); calls = 1
    if (outside or any(v["errors"] for v in detail.values())) and lib8e.spent() + 0.6 < lib8e.CEILING:
        msg = "Your block has errors (line numbers are of the combined file):\n```\n" + "\n".join(l for l in out.splitlines() if "depends on" not in l)[:9000] + "\n```\nReply with the whole corrected ```lean block and the ```json block."
        j2 = lib8e.call("EQ", "2", llm.SONNET, SYS, None, llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": text}, {"role": "user", "content": msg}]), reserve=0.5)
        lean2 = run6a.blocks(j2["result"], "lean")
        st2, detail2, out2, _ = status(base, lean2, pairs); calls = 2
        # a pair keeps whatever either compiled attempt settled
        won = {k for k in st2 if st2[k] in ("proved", "refuted")}
        st = {k: st2[k] if k in won or st[k] not in ("proved", "refuted") else st[k] for k in st}
        text, lean = j2["result"], lean2
    notes = json.loads(run6a.blocks(text, "json") or "{}", strict=False).get("pairs", [])
    (d / "attempt.lean").write_text(base + "\n" + lean)
    (d / "result.json").write_text(json.dumps({"status": st, "first": first, "calls": calls, "notes": notes, "out": out[-4000:]}, indent=1, ensure_ascii=False))
    for k, v in st.items():
        n = next((x for x in notes if x.get("k") == k), {})
        print(" ", k, v, n.get("result"), (n.get("divergence") or {}).get("type"), (n.get("divergence") or {}).get("note"))
    print("spent", round(lib8e.spent(), 2))

if __name__ == "__main__":
    main()
