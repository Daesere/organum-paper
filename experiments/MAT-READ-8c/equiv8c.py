"""MAT-READ-8c step 4: Lean equivalence between A3's claims and a second reader's, per paper. Both files go into one file, each inside its own
namespace (A3x, Xx); Sonnet pairs the claims both readers state and writes `theorem eq_k : (A3x statement) ↔ (Xx statement)` for each pair,
not using either side's own claim theorems; compile; one repair. Per pair: proved / failed, and where.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u equiv8c.py PARTNER_DIR PARTNER_TAG"""
import json
import os
import re
import sys
from pathlib import Path

import lib8c
import run6a
from organum_harness import llm

SYS = """You compare two Lean formalisations of the same paper's claims, made by two readers, A3 and X. Both files are given inside namespaces `A3x` and `Xx` (the file you will extend opens with `import Reading.All6a`, then `namespace A3x ... end A3x`, then `namespace Xx ... end Xx`).

1. Pair each claim of A3x with a claim of Xx that says the same thing in the paper's terms. Leave a claim unpaired if the other reader has none like it.
2. For each pair write one Lean theorem `theorem eq_<k> : (<A3x statement>) ↔ (<Xx statement>) := by ...` where each statement is the claim's proposition, written out fully qualified (`A3x.name`, `Xx.name`) from its definition in its own file; if a claim is stated only as a theorem's type, copy that type. The proof must not use the claims' own theorems (the proofs inside the two files); it may unfold the records and use `decide`, `simp`, `norm_num`, `omega`, `rfl`, `constructor`, `intro`.
3. Reply with two fenced blocks: a ```json block listing every pair as {"k": "<k>", "a3": "<name in A3x>", "x": "<name in Xx>"} and the unpaired names as {"unpaired_a3": [...], "unpaired_x": [...]}; and a ```lean block holding only the new theorems (no imports, no namespace of its own; they are appended at the end of the combined file with the two namespaces closed)."""


def wrap(tag: str, lean: str) -> str:
    return f"namespace {tag}\n" + "\n".join(l for l in lean.splitlines() if not l.startswith("import ")) + f"\nend {tag}\n"


def main(pdir: Path, ptag: str):
    OUT = lib8c.OUT / "EQ"
    OUT.mkdir(exist_ok=True)
    rows = {}
    for key in ("P1", "P2"):
        a = (lib8c.OUT / "A3" / f"{key}.lean").read_text()
        x = (pdir / f"{key}.lean").read_text()
        base = "import Reading.All6a\n\n" + wrap("A3x", a) + "\n" + wrap("Xx", x) + "\n"
        ok, out = run6a.compile_(base)
        r = {"combined_compiles": ok, "combined_errors": len(re.findall(r": error", out)), "combined_out": out[-3000:]}
        if not ok:
            print(key, "combined file does not compile:", out[-400:].replace("\n", " "), flush=True)
            rows[key] = r
            continue
        user = f"## A3 (namespace A3x)\n\n```lean\n{a}\n```\n\n## X (namespace Xx)\n\n```lean\n{x}\n```\n"
        j = lib8c.call("EQ", f"{key}.{ptag}.1", llm.SONNET, SYS, None, user, reserve=0.5)
        text = j["result"]
        lean = run6a.blocks(text, "lean")
        pairs = json.loads(run6a.blocks(text, "json") or "{}", strict=False)
        ok2, out2 = run6a.compile_(base + lean)
        if not ok2:
            u2 = llm.sub_prompt([{"role": "user", "content": user}, {"role": "assistant", "content": text},
                                 {"role": "user", "content": "The appended theorems did not compile (the file is the combined file followed by your lean block). Compiler:\n```\n" + out2[:20000] + "\n```\nReply with the whole corrected ```lean block (new theorems only)."}])
            j2 = lib8c.call("EQ", f"{key}.{ptag}.2", llm.SONNET, SYS, None, u2, reserve=0.3)
            lean = run6a.blocks(j2["result"], "lean") or lean
            ok2, out2 = run6a.compile_(base + lean)
        # per theorem: failed if an error line falls inside its text
        full = base + lean
        start = len(base.splitlines())
        errs = {int(m.group(1)) for m in re.finditer(r"Check\.lean:(\d+):\d+: error", out2)}
        thm = [(m.group(1), full[:m.start()].count("\n") + 1) for m in re.finditer(r"(?m)^theorem\s+(eq_\w+)", full)]
        status = {}
        for n, (name, line) in enumerate(thm):
            end = thm[n + 1][1] if n + 1 < len(thm) else full.count("\n") + 2
            bad = sorted(e for e in errs if line <= e < end)
            status[name] = {"proved": not bad and "sorry" not in "\n".join(full.splitlines()[line - 1:end - 1]), "error_lines": bad[:3]}
        r.update(pairs=pairs, theorems=status, file_compiles=ok2, out=out2[-3000:])
        (OUT / f"{key}_{ptag}.lean").write_text(full)
        rows[key] = r
        print(key, ptag, "pairs", len(status), "proved", sum(v["proved"] for v in status.values()), "unpaired a3/x",
              len(pairs.get("unpaired_a3", [])), len(pairs.get("unpaired_x", [])), "| spent", round(lib8c.spent(), 2), flush=True)
    (OUT / f"result_{ptag}.json").write_text(json.dumps(rows, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ or len(sys.argv) != 3:
        sys.exit(__doc__)
    main(Path(sys.argv[1]), sys.argv[2])
