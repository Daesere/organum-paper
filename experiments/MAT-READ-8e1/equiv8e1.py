"""MAT-READ-8e1 step 3: Sonnet proves or refutes `∀ b, SameShape b block → (A b ↔ B b)`, with each side's own readings and, where the two share a
word, with B's reading set to A's. One call per paper and B reader, two repairs. The statements are written by code; Lean checks the prover's
theorems against them.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u equiv8e1.py           (--check: compile the combined files only)"""
import json, re, sys
import lib8e1 as L

SYS = "You compare Lean 4 formalisations of one scientific claim made by independent readers over the same data type."
TASK = """The file above compiles (`import Reading.All6a` gives the library). `C<n>.SameShape b C<n>.block` says `b` is the paper's block with possibly different values: same
lists, lengths, ids, subjects, properties, conditions, methods and sources (see `Shape.Shp`); every record's value (number, verdict 0/1, categorical value) is free.
For each pair below you are given a statement name and the exact proposition. For `eq_<k>`, try to prove
`theorem eq_<k> : <proposition>`
If it is false, prove instead `theorem neq_<k> : ¬ (<proposition>)` by giving a block of the same shape (for example
`{ C4.block with someField := C4.block.someField.map (fun o => if o.id = ⟨351⟩ then { o with value := ⟨0⟩ } else o) }`, whose `SameShape` is `rfl`) on which one side holds and
the other fails; the readers' `..._holds` theorems may help. Where a pair also lists `eqs_<k>` (the two readings set equal) and `eq_<k>` is false, do the same for it with
`eqs_<k>` or `neqs_<k>`. Try for real. No `sorry`, `axiom` or `native_decide`; leave a statement out if you can do neither. Your code is appended to the file: no imports, fully
qualified names, do not redefine anything in the file.
Reply with one ```lean block, then one ```json block listing every pair:
{"pairs": [{"k": "...", "result": "equivalent"|"equivalent_with_equal_readings"|"different"|"unsettled", "cause": null | {"type": "one_sided_record|comparison|threshold|quantifier|vague_word",
"note": "<which record's value you changed, which side reads it, and why the other does not fail; one or two sentences>"}}]}
`cause` describes the counterexample (for eqs/neqs if you wrote one): one_sided_record = one side reads a value the other never reads; comparison = both read the values and test them differently;
threshold = same test with a different number; quantifier = all against some; vague_word = only the two readings' chosen values differ."""


def claimsfile(p):
    return {r: json.loads((L.d1(p) / "R" / f"{r}.json").read_text()) for r in L.READERS}


def combined(p, R):
    src = (L.d1(p) / "block.lean").read_text()
    for r, res in R.items():
        codes = {}
        for n, c in res.items():
            code = c["code"] if c["holds"] else re.sub(r"(?m)^set_option [^\n]* in[ \t]*$\n?", "", L.noproofs(c["code"]))
            codes[n] = code
        src += L.wrap(r, codes)
    return src


def reading(code, w):
    return " ".join(re.search(r"(?ms)^def reading_" + w + r"\b[^\n]*?:=(.*?)(?=\n\s*\n|\n(?:def|theorem|/-|end)\b)", code).group(1).split())


def statements(R, n, r):
    """{'eq': prop, 'eqs': prop or absent} for the pair (A, r) on claim n; plus the shared words"""
    A, B = R["A"][n], R[r][n]
    args = lambda t, ps, over={}: " ".join(f"{over.get(w, t)}x.{n}.reading_{w}" for w in ps)
    def prop(over):
        return (f"∀ b : {n}.Block, {n}.SameShape b {n}.block → (Ax.{n}.claimA {args('A', A['params'])} b ↔ {r}x.{n}.claimB {args(r, B['params'], over)} b)")
    out = {"eq": prop({})}
    shared = [w for w in B["params"] if w in A["params"]]
    differ = [w for w in shared if reading(A["code"], w) != reading(B["code"], w)]
    if differ: out["eqs"] = prop({w: "A" for w in differ})
    return out, shared, differ


def pairs(p, R, r):
    return [(f"{n}_{r}", n, statements(R, n, r)) for n, _ in L.claims(p) if n in R["A"] and n in R[r]]


def verify(base, lean, ps):
    """{k: {name: 'ok'|'bad'|'timeout'}} by a second theorem of the exact statement that uses the prover's"""
    full = base + "\n" + lean + "\n"
    start = full.count("\n")
    want = []
    for k, n, (st, _, _) in ps:
        for v, prop in st.items():
            for name, s in ((f"{v}_{k}", prop), (f"n{v}_{k}", f"¬ ({prop})")):
                if re.search(r"(?m)^theorem\s+" + name + r"(?![\w'])", lean): want.append((name, s))
    tail = "".join(f"\ntheorem chk_{n} : {s} := {n}\n#print axioms chk_{n}\n" for n, s in want)
    ok, out, to = L.compile_(full + tail)
    if to: return {n: "timeout" for n, _ in want}, out
    errs = [(int(m.group(1)), m.group(2)) for m in re.finditer(r"Check\.lean:(\d+):\d+: error(?:\([^)]*\))?: ([^\n]*)", out)]
    marks = [(m.group(1), full[:m.start()].count("\n") + 1) for m in re.finditer(r"(?m)^(?:theorem|lemma|def|abbrev|end|namespace|open|example)\s*(\S*)", full)]
    res = {}
    for name, _ in want:
        m = re.search(r"'chk_" + name + r"' depends on axioms: \[([^\]]*)\]", out)
        clean = m or re.search(r"'chk_" + name + r"' does not depend", out)
        ax = {a.strip() for a in m.group(1).split(",")} if m else set()
        line = next(l for nm, l in marks if nm == name)
        end = next((l for _, l in marks if l > line), start + 1)
        mine = [t for l, t in errs if line <= l < end]
        good = clean and ax <= {"propext", "Classical.choice", "Quot.sound"} and not mine
        res[name] = "ok" if good else "timeout" if any("timeout" in t or "heartbeats" in t for t in mine) else "bad"
    return res, out


def status(res, k, st):
    def one(v):
        if res.get(f"{v}_{k}") == "ok": return "proved"
        if res.get(f"n{v}_{k}") == "ok": return "refuted"
        return "timed out" if "timeout" in (res.get(f"{v}_{k}"), res.get(f"n{v}_{k}")) else "unsettled"
    own = one("eq"); eq = one("eqs") if "eqs" in st else None
    return own, eq


def main():
    for p in L.PAPERS:
        R = claimsfile(p)
        base = combined(p, R)
        ok, out, _ = L.compile_(base)
        print(p, "combined compiles", ok, flush=True)
        if not ok:
            print(out[:3000]); sys.exit(1)
        (L.d1(p) / "combined.lean").write_text(base)
        for r in ("G", "S"):
            ps = pairs(p, R, r)
            for k, n, (st, shared, differ) in ps: print(" ", k, "shared words", shared, "readings differ", differ)
            if "--check" in sys.argv: continue
            d = L.d1(p) / f"EQ{r}"; d.mkdir(exist_ok=True)
            listing = "\n".join(f"- k={k}: " + "; ".join(f"`{v}_{k}` : `{s}`" for v, s in st.items()) for k, n, (st, _, _) in ps)
            user = f"```lean\n{base}\n```\n\n## Pairs\n\n{listing}\n\n{TASK}"
            turns = [{"role": "user", "content": user}]
            best, leans, texts = {}, [], []
            for i in (1, 2, 3):
                if i > 1 and L.lib8e.spent() + 0.8 >= L.lib8e.CEILING: break
                L.d1(p)
                j = L.lib8e.call(f"EQ{r}", str(i), L.llm.SONNET, SYS, None, L.llm.sub_prompt(turns), reserve=0.6)
                text = j["result"]; lean = L.run6a.blocks(j["result"], "lean")
                res, out = verify(base, lean, ps)
                won = [n for n, v in res.items() if v == "ok" and n not in best]
                for n in won: best[n] = i
                for n, v in res.items():
                    if v == "timeout": best.setdefault("timeout:" + n, i)
                leans.append(lean); texts.append(text)
                S = {}
                for k, n, (st, _, _) in ps:
                    merged = {m: "ok" for m in best if not m.startswith("timeout:")}
                    merged.update({m[8:]: "timeout" for m in best if m.startswith("timeout:") and m[8:] not in merged})
                    S[k] = status(merged, k, st)
                print("  try", i, S, flush=True)
                open_ = [k for k, (o, e) in S.items() if o not in ("proved", "refuted") or (o == "refuted" and e not in (None, "proved", "refuted"))]
                if not open_: break
                errs = "\n".join(l for l in out.splitlines() if "depends on" not in l and "does not depend" not in l)[:9000]
                turns += [{"role": "assistant", "content": text}, {"role": "user", "content":
                    f"Still open: {', '.join(open_)}. Errors (line numbers of the combined file):\n```\n{errs}\n```\nReply with the whole corrected ```lean block and the ```json block for all pairs."}]
            notes = {}
            for t in texts:
                for x in json.loads(L.run6a.blocks(t, "json") or "{}", strict=False).get("pairs", []): notes[x["k"]] = x
            out_ = {k: {"own": S[k][0], "equal": S[k][1], "statements": st, "shared": shared, "differ": differ, "note": notes.get(k),
                        "won": {m: i for m, i in best.items() if m.endswith("_" + k)}} for k, n, (st, shared, differ) in ps}
            (d / "result.json").write_text(json.dumps(out_, indent=1, ensure_ascii=False))
            for i, l in enumerate(leans): (d / f"attempt{i + 1}.lean").write_text(l)
            print(p, r, {k: (v["own"], v["equal"]) for k, v in out_.items()}, "| imputed", round(L.lib8e.spent(), 2), flush=True)


if __name__ == "__main__":
    main()
