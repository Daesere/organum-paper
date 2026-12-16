"""MAT-READ-8d step 4: for each pair (pair8d.py), Sonnet writes a translation between the two claims' block types if they differ (it must compile),
then proves `∀ b, claimA b ↔ claimX (tr b)` (tr = id when the types agree). Files go in namespaces Ax and Xx. One call per paper, one repair.
Checked in code: per-theorem errors, `sorry`, use of any claim's own `_holds` theorem, native_decide, axioms beyond the three standard ones (#print axioms).
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u equiv8d.py"""
import json, os, re, sys
from pathlib import Path
import lib8d, run6a
from organum_harness import llm

SYS = """You compare two Lean formalisations of one paper's claims, made by two independent readers: A (namespace `Ax`) and X (namespace `Xx`). Each states its claims in predicate form, `def claimN (b : T) : Prop`, with a theorem `claimN_holds` for this paper's data. You are given pairs of claims whose source quotes overlap. For each pair, decide whether the two predicates say the same thing, in Lean.

For pair k, with A's claim `Ax.claimA : TA → Prop` and X's claim `Xx.claimX : TX → Prop`:
 1. If TA and TX are the same type, the statement is `theorem eq_<k> : ∀ b : TA, Ax.claimA b ↔ Xx.claimX b`.
 2. If they differ, first write `def tr_<k> : TA → TX` (it must compile). It may only take `b` apart (projections, pattern matching) and rebuild a TX from its parts, converting between record types by their fields. It must not name any of this paper's records or insert any value of its own: nothing the claims are about may come from anywhere but `b`. Then the statement is `theorem eq_<k> : ∀ b : TA, Ax.claimA b ↔ Xx.claimX (tr_<k> b)`. If no such translation can be written (TX needs information TA does not hold, or the reverse makes it unsound), say so: translation "none".
 3. Prove it: try for real. Use `intro b`, unfolding, `simp`, `omega`, `constructor`, `decide` on closed parts, `norm_num`. The proof must not use any theorem named `*_holds`, nor `sorry`, `axiom` or `native_decide`. If you conclude after trying that the equivalence is false, leave the theorem with `sorry` as its proof and name the first point where the two claims diverge: one of "threshold" (a number or strictness differs), "sign" (direction or sign differs), "quantifier" (all/some/count differs), "scope" (one claim covers more or fewer records or statistics than the other, or no translation exists), with one sentence saying what differs.
Reply with two fenced blocks: a ```json block {"pairs": [{"k": "<k>", "a": "<claimA>", "x": "<claimX>", "translation": "id" | "written" | "none", "divergence": null | {"type": "threshold|sign|quantifier|scope", "note": "..."}}]} listing every pair given, and a ```lean block of the new definitions and theorems only (no imports, no namespace of its own; appended at the end of the combined file with both namespaces closed)."""

RELAX = os.environ.get("EQ_ARM") == "EQ2"
if RELAX:
    SYS = SYS.replace("It must not name any of this paper's records or insert any value of its own: nothing the claims are about may come from anywhere but `b`.",
        "It must not name any of this paper's records, and every value the claims compare (numbers, orderings, counts, labels, flags) must come from `b`. Where TX's records carry fields TA's records lack (conditions, state, method, subject tags, units tags), fill them with a fixed constant of the right type, chosen from the library's words; where the claim of X tests such a field, the constant you choose is then part of what is compared.")

def wrap(tag, lean):
    return f"namespace {tag}\n" + "\n".join(l for l in lean.splitlines() if not l.startswith("import ")) + f"\nend {tag}\n"

def judge(base, lean, out):
    full = base + lean
    errs = {int(m.group(1)) for m in re.finditer(r"Check\.lean:(\d+):\d+: error", out)}
    lines = full.splitlines()
    heads = [(m.group(1), full[:m.start()].count("\n") + 1) for m in re.finditer(r"(?m)^(?:theorem|def)\s+((?:eq|tr)_\w+)", full)]
    st = {}
    for n, (name, line) in enumerate(heads):
        end = heads[n + 1][1] if n + 1 < len(heads) else len(lines) + 2
        body = "\n".join(lines[line - 1:end - 1]); bad = sorted(e for e in errs if line <= e < end)
        st[name] = {"errors": bad[:3], "sorry": "sorry" in body, "uses_holds": bool(re.search(r"_holds", body)), "native": "native_decide" in body, "line": line}
    return st

def main():
    ARM = os.environ.get("EQ_ARM", "EQ"); OUT = lib8d.OUT / ARM; OUT.mkdir(parents=True, exist_ok=True)
    P = json.loads((lib8d.OUT / "pairs.json").read_text()); rows = {}
    for key in ("P1", "P2"):
        a = (lib8d.OUT / "A" / f"{key}.lean").read_text(); x = (lib8d.OUT / "X" / f"{key}.lean").read_text()
        base = "import Reading.All6a\n\n" + wrap("Ax", a) + "\n" + wrap("Xx", x) + "\n"
        ok, out = run6a.compile_(base)
        r = {"combined_compiles": ok}
        if not ok:
            r["out"] = out[-3000:]; rows[key] = r; print(key, "combined does not compile", out[-500:]); continue
        plist = "\n".join(f"- k={i+1}: A `{p['a']}` with X `{p['x']}`" for i, p in enumerate(P[key]["pairs"]))
        user = f"## A (namespace Ax)\n\n```lean\n{a}\n```\n\n## X (namespace Xx)\n\n```lean\n{x}\n```\n\n## Pairs to attempt\n\n{plist}\n"
        j = lib8d.call(ARM, f"{key}.1", llm.SONNET, SYS, None, user, reserve=0.6)
        text = j["result"]; lean = run6a.blocks(text, "lean"); ok2, out2 = run6a.compile_(base + lean); n = 1
        st = judge(base, lean, out2)
        if any(v["errors"] for v in st.values()):
            u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": text}, {"role": "user", "content":
                "The appended block has errors. Compiler:\n```\n" + out2[:20000] + "\n```\nReply with the whole corrected ```lean block and the ```json block. Fix real errors; keep `sorry` only where you conclude the equivalence is false."}])
            j2 = lib8d.call(ARM, f"{key}.2", llm.SONNET, SYS, None, u2, reserve=0.4)
            text = j2["result"]; lean = run6a.blocks(text, "lean") or lean; ok2, out2 = run6a.compile_(base + lean); n = 2
            st = judge(base, lean, out2)
        names = [k for k in st if k.startswith("eq_")]
        ax_src = base + lean + "".join(f"\n#print axioms {k}" for k in names)
        _, axout = run6a.compile_(ax_src)
        for k in names:
            m = re.search(re.escape(k) + r" depends on axioms: \[([^\]]*)\]", axout)
            axs = {s.strip() for s in m.group(1).split(",")} if m else set()
            st[k]["axioms_extra"] = sorted(axs - {"propext", "Classical.choice", "Quot.sound"})
            st[k]["proved"] = not (st[k]["errors"] or st[k]["sorry"] or st[k]["uses_holds"] or st[k]["native"] or st[k]["axioms_extra"] or (m is None))
        pj = json.loads(run6a.blocks(text, "json") or "{}", strict=False)
        (OUT / f"{key}.lean").write_text(base + lean); (OUT / f"{key}_base.lean").write_text(base)
        r.update(calls=n, status=st, pairs=pj, out=out2[-2500:]); rows[key] = r
        print(key, "calls", n, {k: ("proved" if v["proved"] else "NOT") for k, v in st.items() if k.startswith("eq_")}, "| spent", round(lib8d.spent(), 2), flush=True)
    (OUT / "result.json").write_text(json.dumps(rows, indent=1, ensure_ascii=False))

if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ: sys.exit(__doc__)
    main()
