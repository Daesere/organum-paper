"""MAT-READ-8e0 step 2: Opus (A2 setup: whole library, paper, cache layout) writes one block type and its data per drawn claim.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u block8e.py"""
import json, re
import lib8e, run6a
from organum_harness import llm

TASK = """## Task (this replaces the formalise-everything task and its reply format)

Below are sentences of the paper's abstract. For each, extract the observations the claim in that sentence rests on, as one Lean block type with its data, over which two other readers will each state the claim as a predicate `def claim (b : Block) : Prop`. You do not state any claim yourself now.

%s

Write one Lean file, starting `import Reading.All6a`. Put words and definitions that several claims share in `namespace Shared ... end Shared` first. Then for each sentence a `namespace C<n> ... end C<n>` holding `structure Block` (its fields are observation records or lists of records, with documentation saying what each field holds) and `def block : Block` (the paper's data). Rules:
- Data only: no `theorem`, no field of type `Prop`, no proof field, no definition or comment that says whether or how the claim holds.
- Records carry the paper's numbers with units, subject, property, conditions, method and source. Where the paper's numbers support the sentence, record the numbers; record a reported verdict in words only where no number stands behind it.
- Include everything a careful reader could need to state the sentence (the compared baselines, every quantity the sentence covers), and include it as the paper has it, also where it goes against the sentence.
Reply with one ```lean block holding the whole file."""


def main():
    x = lib8e.prompt()
    user = TASK % "\n".join(f"- {ns}: \"{s}\"" for ns, s in lib8e.claims())
    j = lib8e.call("block", "1", llm.OPUS, x["system"], x["block"], user, reserve=6.0 if lib8e.spent() < 9 else 2.0)
    lean = run6a.blocks(j["result"], "lean"); ok, out, n = lib8e.compile_(lean)
    res = {"first_ok": ok, "first_errors": n, "first_out": out[-6000:]}
    if not ok:
        u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": j["result"]},
                             {"role": "user", "content": run6a.REPAIR % out[:20000]}])
        j2 = lib8e.call("block", "2", llm.OPUS, x["system"], x["block"], u2, reserve=0.6)
        lean = run6a.blocks(j2["result"], "lean"); ok, out, n = lib8e.compile_(lean)
        res.update(repaired=ok, second_errors=n, second_out=out[-6000:])
    (lib8e.pdir() / "block.lean").write_text(lean)
    (lib8e.pdir() / "compile_block.json").write_text(json.dumps(res, indent=1))
    code = re.sub(r"--[^\n]*", "", re.sub(r"(?s)/-.*?-/", "", lean))
    print("block compiles", ok, "first", res["first_ok"], "| theorem/Prop/sorry/axiom hits:", re.findall(r"\b(theorem|Prop|sorry|axiom|native_decide)\b", code), "| spent", round(lib8e.spent(), 2))
    if not ok: print(out[-3000:])

main()
