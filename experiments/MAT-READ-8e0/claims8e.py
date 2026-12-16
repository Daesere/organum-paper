"""MAT-READ-8e0 step 1: split each abstract into sentences (code), Haiku tags those that state a finding, seeded draw of 4 per paper.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u claims8e.py"""
import json, random, re
from pathlib import Path
import lib8e
from organum_harness import llm

SEED = 8500
SYS = "You label sentences of a paper's abstract."
TASK = """Tag each numbered sentence: true if it states a finding of the paper (a result, a comparison, or a quantity it reports), false if it is background, method, motivation or an outline of what the text covers. A sentence that both says what is proposed and reports how it performs is a finding.
Reply with one ```json block: {"tags": [{"n": 1, "finding": true|false, "why": "<at most 8 words>"}]} with one entry per sentence."""


def sentences(tail):
    a = " ".join(re.search(r"(?s)<abstract>(.*?)</abstract>", tail).group(1).split())
    return re.split(r"(?<=[.?!])\s+(?=[A-Z])(?![^\[]*\])", a.replace("Phys. Rev.", "Phys.\x00Rev.")) 


def main():
    prompts = json.loads((Path.home() / "organum-data/mat-read-8b/prompts.json").read_text())
    rng, log = random.Random(SEED), {"seed": SEED, "papers": {}}
    for x in prompts:
        s = [t.replace("\x00", " ") for t in sentences(x["tail"])]
        user = "\n".join(f"{i+1}. {t}" for i, t in enumerate(s)) + "\n\n" + TASK
        j = lib8e.call("C", x["key"], llm.HAIKU, SYS, None, user)
        tags = llm.parse_json(j["result"])["tags"]
        cand = sorted(t["n"] for t in tags if t["finding"])
        drawn = sorted(rng.sample(cand, min(4, len(cand))))
        log["papers"][x["key"]] = {"paper": x["paper"], "sentences": s, "tags": tags, "candidates": cand, "drawn": drawn}
        print(x["key"], "sentences", len(s), "candidates", cand, "drawn", drawn)
        for n in cand: print("  ", n, "*" if n in drawn else " ", s[n - 1])
    (lib8e.OUT / "claims.json").write_text(json.dumps(log, indent=1, ensure_ascii=False))

main()
