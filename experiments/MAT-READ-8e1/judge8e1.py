"""MAT-READ-8e1 step 5: faithfulness of the predicates compared in step 3, blind: GPT judges the Claude readers (A Opus, S Sonnet), Sonnet judges the GPT
reader. Comments and proofs are stripped, the predicate is renamed `claim`, labels are shuffled (seed 8510).
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge8e1.py"""
import json, random, re
import lib8e1 as L

SYS = "You judge whether Lean 4 predicates say what one sentence of a paper says."
TASK = """For each sentence above, each labelled predicate (over the block type shown) is meant to state the claim the sentence makes. Judge each on the predicate alone: does it say
what the sentence says, no more and no less? Parameters `θ_<word>` stand for a vague word of the sentence and `reading_<word>` gives the value chosen; a reasonable reading of a vague word
is not a misreading. A misreading is a wrong direction or comparison, a dropped or added part of the claim, a wrong scope, or a "claim" that only checks that records or labels exist where
the sentence asserts something about values that the block holds.
Reply with one ```json block: {"verdicts": [{"claim": "<id>", "label": "<label>", "faithful": true|false, "misreads": "<the words of the sentence it misreads, or empty>", "note": "<one sentence>"}]} with one entry per predicate."""


def defs(code):
    code = L.noproofs(L.nocomments(code))
    return re.sub(r"\n{3,}", "\n\n", re.sub(r"\bclaim[AB]\b", "claim", code)).strip()


def part(p, ns, sent, readers, rng, key):
    block = (L.d0(p) / "block.lean").read_text()
    typ = re.search(r"(?ms)^namespace " + ns + r"\b.*?(^structure Block\b.*?)(?=^/--|^def )", block).group(1).strip()
    rs = list(readers); rng.shuffle(rs)
    text = f"## Claim {p}/{ns}\n\nSentence: \"{sent}\"\n\n```lean\n{typ}\n```\n"
    for lab, r in zip("XYZ", rs):
        key[f"{p}/{ns}/{lab}"] = r
        c = json.loads((L.d1(p) / "R" / f"{r}.json").read_text())[ns]
        text += f"\n### {lab}\n```lean\n{defs(c['code'])}\n```\n"
    return text


def main():
    rng, key, V = random.Random(8510), {}, []
    for p in L.PAPERS:
        body = "\n".join(part(p, ns, s, ["A", "S"], rng, key) for ns, s in L.claims(p))
        text = L.openrouter([{"role": "system", "content": SYS}, {"role": "user", "content": body + "\n\n" + TASK}], p, "J", "1")
        for v in L.llm.parse_json(text)["verdicts"]: v["judge"] = "GPT"; V.append(v)
    body = "\n".join(part(p, ns, s, ["G"], rng, key) for p in L.PAPERS for ns, s in L.claims(p))
    lib = L.lib8e; lib.PAPER = "P1"
    j = lib.call("J", "1", L.llm.SONNET, SYS, None, body + "\n\n" + TASK, reserve=0.4)
    for v in L.llm.parse_json(j["result"])["verdicts"]: v["judge"] = "Sonnet"; V.append(v)
    for v in V: v["reader"] = key.get(f"{v['claim']}/{v['label']}")
    assert len(V) == 36 and all(v["reader"] for v in V), (len(V), [v["claim"] for v in V if not v["reader"]])
    (L.OUT / "judge.json").write_text(json.dumps(V, indent=1, ensure_ascii=False))
    for v in V: print(v["claim"], v["reader"], v["judge"], v["faithful"], "|", v.get("misreads"), "|", v["note"])
    print("imputed", round(lib.spent(), 2), "openrouter", round(L.router_spent(), 3))


if __name__ == "__main__":
    main()
