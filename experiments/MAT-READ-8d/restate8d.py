"""MAT-READ-8d step 1: Sonnet restates A2's claim theorems (MAT-READ-8b) as `def claimX (b : T) : Prop` plus `theorem claimX_holds : claimX <block>`,
same records and words, meaning unchanged. Appended after A2's file in a re-opened namespace; compile; one repair.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u restate8d.py"""
import json, os, re, sys
from pathlib import Path
import lib8d, run6a
from organum_harness import llm
from rule8d import RULE

SYS = """You edit Lean 4 files that formalise a paper's claims. The file you are given already compiles. Its closing section holds claims stated as closed theorems about named records.""" 
TASK = """Restate each paper-claim theorem of the file (the `theorem`s in the final claims part that state a claim of the paper or a limit of one; skip auxiliary identities such as alpha_zero, slowlyVarying_recorded, tmae_is_mean, and skip `def`s that are already parameterised) in predicate form. Same records, same words, same meaning: the new `claimX_holds` must say exactly what the old theorem says, in the same terms, and be proved the same way. Do not strengthen, weaken, add or drop a conjunct.
""" + RULE + """
Reply with two fenced blocks: a ```lean block holding only the new definitions and theorems (they are appended at the end of the file, after `end <namespace>`, so open with `namespace <namespace>` and close with `end <namespace>`; use unique names that do not clash with the file's, e.g. prefix `claim`), and a ```json block listing {"claims": [{"name": "claimX", "old": "<old theorem name>", "doc": "<one line>"}]}."""


def main():
    OUT = lib8d.OUT / "A"
    OUT.mkdir(parents=True, exist_ok=True)
    for key in ("P1", "P2"):
        a = (Path.home() / "organum-data/mat-read-8b/A2" / f"{key}.lean").read_text()
        ns = re.findall(r"(?m)^namespace (\S+)", a)[-1]
        user = f"Namespace to re-open: {ns}\n\n```lean\n{a}\n```\n\n" + TASK
        j = lib8d.call("A", f"{key}.1", llm.SONNET, SYS, None, user, reserve=0.6)
        text = j["result"]; add = run6a.blocks(text, "lean")
        base = a + "\n"
        ok, out = run6a.compile_(base + add)
        n = 1
        if not ok:
            u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": text},
                                 {"role": "user", "content": "The appended block did not compile. Compiler:\n```\n" + out[:20000] + "\n```\nReply with the whole corrected ```lean block (new definitions only) and the ```json block."}])
            j2 = lib8d.call("A", f"{key}.2", llm.SONNET, SYS, None, u2, reserve=0.4)
            text = j2["result"]; add = run6a.blocks(text, "lean") or add
            ok, out = run6a.compile_(base + add); n = 2
        (OUT / f"{key}.lean").write_text(base + add)
        (OUT / f"{key}.json").write_text(run6a.blocks(text, "json") or "{}")
        print(key, "compiles", ok, "after", n, "call(s); errors", len(re.findall(r": error", out)), "| spent", round(lib8d.spent(), 2), flush=True)
        if not ok: print(out[-1500:])

if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ: sys.exit(__doc__)
    main()
