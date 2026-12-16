"""MAT-READ-8e0 step 6: Sonnet judges each reader's predicate against its sentence, blind to the reader (labels shuffled per claim, seed 8502;
comments, docstrings and proofs stripped from the predicates). One call for all papers.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge8e.py"""
import json, random, re
import lib8e
from organum_harness import llm

PAPERS = ["P1", "2104.11431", "2102.02401", "2106.01829"]
SYS = "You judge whether Lean 4 predicates say what one sentence of a paper says."
TASK = """For each sentence above, each of X, Y, Z (as given) is a predicate over the block type shown, meant to state the claim the sentence makes. Judge each on the predicate alone: does it say what the sentence says, no more and no less? A sentence's vague word ("impressive", "several") needs some reading: a reasonable one is not a misreading. A misreading is a wrong direction or comparison, a dropped or added part of the claim, a wrong scope, or a "claim" that only checks that records or labels exist where the sentence asserts something about values that the block holds.
Reply with one ```json block: {"verdicts": [{"claim": "<id>", "label": "X", "faithful": true|false, "misreads": "<the words of the sentence it misreads, or empty>", "note": "<one sentence>"}]} with one entry per predicate."""


def defs(code):
    code = re.sub(r"--[^\n]*", "", re.sub(r"(?s)/-.*?-/", "", code))
    code = re.sub(r"(?ms)^theorem\b.*?(?=^(?:def|abbrev|theorem|structure|inductive|namespace|end)\b|\Z)", "", code)
    return re.sub(r"\n{3,}", "\n\n", code).strip()


def main():
    rng, key, parts = random.Random(8502), {}, []
    for p in PAPERS:
        lib8e.PAPER = p
        d = lib8e.pdir()
        if not (d / "A.json").exists(): continue
        block = (d / "block.lean").read_text()
        R = {n: json.loads((d / f).read_text()) for n, f in (("A", "A.json"), ("G", "GPT/result.json"), ("S", "SB/result.json")) if (d / f).exists()}
        for ns, sent in lib8e.claims():
            ok = [n for n, r in R.items() if r["res"].get(ns, {}).get("ok")]
            if not ok: continue
            rng.shuffle(ok)
            typ = re.search(r"(?ms)^namespace " + ns + r"\b.*?(^structure Block\b.*?)(?=^/--|^def )", block)
            cid = f"{p}/{ns}"
            text = f"## Claim {cid}\n\nSentence: \"{sent}\"\n\n```lean\n{typ.group(1).strip() if typ else ''}\n```\n"
            for lab, n in zip("XYZ", ok):
                key[f"{cid}/{lab}"] = n
                text += f"\n### {lab}\n```lean\n{defs(R[n]['codes'][ns])}\n```\n"
            parts.append(text)
    j = lib8e.call("J", "1", llm.SONNET, SYS, None, "\n".join(parts) + "\n\n" + TASK, reserve=0.4)
    V = llm.parse_json(j["result"])["verdicts"]
    for v in V: v["reader"] = key.get(f"{v['claim']}/{v['label']}")
    (lib8e.OUT / "judge.json").write_text(json.dumps(V, indent=1, ensure_ascii=False))
    for v in V: print(v["claim"], v["reader"], v["faithful"], "|", v.get("misreads"), "|", v["note"])
    print("spent", round(lib8e.spent(), 2))

main()
