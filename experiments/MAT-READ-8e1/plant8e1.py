"""MAT-READ-8e1 step 4: planted differences under SameShape.
(a) every pair proved in step 3: one side (B) altered, compared with A's predicate;
(b) added: 8e0's alterations (value-dependent predicates) against their own unaltered selves, with 8e0's control.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u plant8e1.py            (--check: compile only)"""
import json, re, sys
import lib8e1 as L
import equiv8e1 as E
import plant8e

# (id, paper, claim, B reader, kind, old, new)
PROVED = [
    ("c9g_drop", "2102.02401", "C9", "G", "record dropped from scope (the V1 record)",
     'b.modelInputs .atomSetsV1 "V1"', '(b.modelInputs.filter fun r => r.item != "V1") .atomSetsV1 "V1"'),
    ("c9s_flip", "2102.02401", "C9", "S", "flipped inequality", "≤ θ_minimal", "> θ_minimal"),
    ("c6g_shift", "2106.01829", "C6", "G", "shifted threshold (52 -> 53)", "= 52", "= 53"),
    ("c6s_count", "2106.01829", "C6", "S", "record dropped from scope (one QM9 record, from the count)",
     "b.qm9Regression.map (fun r", "b.qm9Regression.tail.map (fun r"),
    ("c6s_all", "2106.01829", "C6", "S", "record dropped from scope (one MP record, from a for-all)",
     "(∀ r ∈ b.mpRegression, AlignnOn", "(∀ r ∈ b.mpRegression.tail, AlignnOn"),
]


def clean(code):
    return re.sub(r"(?m)^set_option [^\n]* in[ \t]*$\n?", "", L.noproofs(re.sub(r"(?s)/-.*?-/", "", code)))


def proved(p, k, r):
    return json.loads((L.d1(p) / f"EQ{r}" / "result.json").read_text())[k]["own"] == "proved"


def build(p):
    """(file, pairs for E.verify, prompt listing)"""
    src, ps = (L.d1(p) / "block.lean").read_text(), []
    R = E.claimsfile(p); done = set()
    def add(tag, ns, code):
        return L.wrap(tag, {ns: code})[:]
    args = lambda t, n, names: " ".join(f"{t}.{n}.reading_{w}" for w in names)
    for pid, pp, ns, r, kind, old, new in PROVED:
        if pp != p: continue
        assert proved(p, f"{ns}_{r}", r), pid
        a, b = R["A"][ns], R[r][ns]
        if ("A", ns) not in done:
            done.add(("A", ns)); src += add(f"A{ns}", ns, clean(a["code"]))
        code = clean(b["code"]); assert code.count(old) == 1, (pid, code.count(old))
        src += add(f"Alt_{pid}", ns, code.replace(old, new))
        prop = (f"∀ b : {ns}.Block, {ns}.SameShape b {ns}.block → (A{ns}x.{ns}.claimA {args(f'A{ns}x', ns, a['params'])} b ↔ "
                f"Alt_{pid}x.{ns}.claimB {args(f'Alt_{pid}x', ns, b['params'])} b)")
        ps.append((pid, ns, ({"eq": prop}, [], [])))
    for pid, pp, sub, ns, kind, old, new in plant8e.PLANTS:
        if pp != p: continue
        code = clean(json.loads((L.d0(p) / sub / "result.json").read_text())["codes"][ns])
        if (sub, ns) not in done:
            done.add((sub, ns)); src += add(f"Orig{sub}{ns}", ns, code)
        alt = plant8e.alter(code, old, new, pid)
        assert (alt == code) == (pid == "control"), pid
        src += add(f"Alt_{pid}", ns, alt)
        prop = f"∀ b : {ns}.Block, {ns}.SameShape b {ns}.block → (Orig{sub}{ns}x.{ns}.claimB b ↔ Alt_{pid}x.{ns}.claimB b)"
        ps.append((pid, ns, ({"eq": prop}, [], [])))
    return src, ps


def main():
    results = {}
    kinds = {x[0]: ("proved pair", x[1], x[2], x[3], x[4]) for x in PROVED}
    kinds.update({x[0]: ("8e0 alteration (added)", x[1], x[3], x[2], x[4]) for x in plant8e.PLANTS})
    for p in dict.fromkeys([x[1] for x in PROVED] + [x[1] for x in plant8e.PLANTS]):
        base, ps = build(p)
        ok, out, _ = L.compile_(base)
        print(p, "planted file compiles", ok, [x[0] for x in ps], flush=True)
        if not ok: sys.exit(out[:2500])
        if "--check" in sys.argv: continue
        listing = "\n".join(f"- k={k}: `eq_{k}` : `{st['eq']}`" for k, n, (st, _, _) in ps)
        turns = [{"role": "user", "content": f"```lean\n{base}\n```\n\n## Pairs\n\n{listing}\n\n{E.TASK}"}]
        got, leans = {}, []
        for i in (1, 2):
            L.d1(p)
            j = L.lib8e.call("PL", str(i), L.llm.SONNET, E.SYS, None, L.llm.sub_prompt(turns), reserve=0.5)
            lean = L.run6a.blocks(j["result"], "lean"); leans.append(lean)
            res, out = E.verify(base, lean, ps)
            for k, n, (st, _, _) in ps:
                s = E.status(res, k, st)[0]
                if got.get(k) not in ("proved", "refuted"): got[k] = s
            open_ = [k for k in got if got[k] not in ("proved", "refuted")]
            if not open_: break
            turns += [{"role": "assistant", "content": j["result"]}, {"role": "user", "content": f"Still open: {', '.join(open_)}. Errors:\n```\n"
                       + "\n".join(l for l in out.splitlines() if "depends on" not in l)[:8000] + "\n```\nReply with the whole corrected ```lean block and the ```json block."}]
        (L.d1(p) / "PL" / "attempts.lean").write_text("\n-- next attempt --\n".join(leans))
        for k, n, _ in ps:
            src, pp, ns, r, kind = kinds[k]
            results[k] = {"set": src, "paper": pp, "claim": ns, "reader": r, "kind": kind, "status": got[k]}
            print(k, "|", src, "|", kind, "|", got[k], flush=True)
    if "--check" not in sys.argv:
        (L.OUT / "planted.json").write_text(json.dumps(results, indent=1, ensure_ascii=False))
    print("imputed", round(L.lib8e.spent(), 2))


if __name__ == "__main__":
    main()
