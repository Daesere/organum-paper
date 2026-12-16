"""MAT-READ-8e0 step 7: planted differences. B predicates the judge found faithful are altered by code and compared with their unaltered
selves (A against an altered B would say nothing: no A-B pair was proved). One unaltered copy is the control, which should be proved.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u plant8e.py"""
import json, re
import lib8e, equiv8e, run6a
from organum_harness import llm

# (id, paper, reader folder, claim, kind, old text, new text)
PLANTS = [
    ("flip", "P1", "SB", "C6", "flipped inequality", "Lower b.surfaceMare RMGGAC SCAN", "Lower b.surfaceMare SCAN RMGGAC"),
    ("shift", "P1", "SB", "C5", "shifted threshold (at least 10% -> at least 20%)", "10 * x ≤ 9 * y", "10 * x ≤ 8 * y"),
    ("strict", "P1", "GPT", "C4", "strictness (< -> ≤)", "revised.value.v < previous.value.v", "revised.value.v ≤ previous.value.v"),
    ("drop", "P1", "SB", "C4", "dropped quantified condition (no condition lost)", None, None),
    ("narrow", "P1", "SB", "C6", "narrowed scope (monolayers left out)", "Closer b.monolayerCalc b.monolayerExp RMGGAC SCAN ∧", ""),
    ("control", "P1", "SB", "C5", "none (control)", "", ""),
    ("quant", "2102.02401", "SB", "C9", "quantifier (all -> some)", "∀ r ∈ b.modelInputs,", "∃ r ∈ b.modelInputs,"),
]


def alter(code, old, new, kind):
    if old is None:     # drop the last conjunct of claimB, the "∀ q" one
        out, n = re.subn(r"(?s) ∧\s*\(∀ q ∈ b\.conditionsMet.*?(?=\n\ntheorem|\n\n/|\n\nend|\ntheorem)", "", code)
        assert n == 1, kind
        return out
    if old:
        assert code.count(old) >= 1, kind
        return code.replace(old, new, 1)
    return code


def main():
    results = {}
    for paper in dict.fromkeys(p[1] for p in PLANTS):
        lib8e.PAPER = paper
        base, pairs, listing = (lib8e.pdir() / "block.lean").read_text(), [], []
        done = set()
        for pid, pp, sub, ns, kind, old, new in PLANTS:
            if pp != paper: continue
            code = equiv8e.noproofs(re.sub(r"(?s)/-.*?-/", "", json.loads((lib8e.pdir() / sub / "result.json").read_text())["codes"][ns]))
            code = re.sub(r"(?m)^set_option [^\n]* in[ \t]*$\n?", "", code)
            code = re.sub(r"(?m)^(namespace (C\d+))[ \t]*$", r"\1\nopen _root_.\2", code)
            strip = "\n".join(l for l in code.splitlines() if not l.startswith("import "))
            if (sub, ns) not in done:
                done.add((sub, ns)); base += f"\nnamespace Orig{sub}\n{strip}\nend Orig{sub}\n"
            altered = alter(strip, old, new, pid)
            assert (altered == strip) == (pid == "control"), pid
            base += f"\nnamespace Alt_{pid}\n{altered}\nend Alt_{pid}\n"
            pairs.append((pid, ns, sub)); listing.append(f"- k={pid}: A `Orig{sub}.{ns}.claimB`, B `Alt_{pid}.{ns}.claimB`, block type `{ns}.Block`")
        ok, out, _ = equiv8e.compile_(base)
        if not ok: raise SystemExit(f"{paper} planted file does not compile\n" + "\n".join(base.splitlines()[1045:1054]) + f"\n{out[-600:]}")
        user = f"```lean\n{base}\n```\n\n## Pairs\n\n" + "\n".join(listing) + "\n\n" + equiv8e.TASK
        j = lib8e.call("PL", "1", llm.SONNET, equiv8e.SYS, None, user, reserve=0.4)
        lean = run6a.blocks(j["result"], "lean")
        st, detail, out, outside = equiv8e.status(base, lean, pairs)
        if "failed" in st.values() and lib8e.spent() + 0.35 < lib8e.CEILING:
            msg = "Some theorems have errors:\n```\n" + "\n".join(l for l in out.splitlines() if "depends on" not in l)[:6000] + "\n```\nReply with the whole corrected ```lean block and the ```json block."
            j2 = lib8e.call("PL", "2", llm.SONNET, equiv8e.SYS, None, llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": j["result"]}, {"role": "user", "content": msg}]), reserve=0.3)
            lean2 = run6a.blocks(j2["result"], "lean")
            st2 = equiv8e.status(base, lean2, pairs)[0]
            st = {k: st2[k] if st[k] == "failed" else st[k] for k in st}
            lean = lean + "\n-- repair --\n" + lean2
        (lib8e.pdir() / "PL" / "attempt.lean").write_text(base + "\n" + lean)
        for pid, ns, sub in pairs:
            kind = next(p[4] for p in PLANTS if p[0] == pid)
            results[pid] = {"paper": paper, "claim": ns, "reader": sub, "kind": kind, "status": st[pid]}
            print(pid, paper, ns, sub, "|", kind, "|", st[pid])
    (lib8e.OUT / "planted.json").write_text(json.dumps(results, indent=1, ensure_ascii=False))
    print("spent", round(lib8e.spent(), 2))

if __name__ == "__main__":
    main()
