"""MAT-READ-5c: stage 2 alone on bench5c's 80 numbers, two arms on Sonnet, 3 samples each: A3 (whole index) and A5 (A4's 40-nearest
index). A sample is one stage-2 pass, as in 5b. The fill rules and the no-shared-method rule are the reader's default now.

  python3 -u run5c.py check      code only
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run5c.py run
Each (arm, sample, paper) is saved in ~/organum-data/mat-read-5/5c/; every reply, with its prompt tokens, in replies.jsonl. Writes
answers5c.json beside this file."""
import json
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import run5b
from run5b import HERE, PAPERS, SAMPLES, llm, resolver, run3d, SLOTS, staged_5b

run5b.OUT = OUT = Path.home() / "organum-data" / "mat-read-5" / "5c"
run5b.BENCH = BENCH = json.loads((HERE / "bench5c.json").read_text())
run5b.ARMS = ARMS = {"A3": ({}, llm.SONNET), "A5": (dict(cut=True), llm.SONNET)}


def check(L, known):
    res = resolver({q: {} for q in BENCH["words"]}, BENCH["retired"])
    for k in PAPERS:
        a3, a5 = (run5b.reader(a, k, L, known, "check" + a) for a in ARMS)
        idx = a3.work.index_lines(members=a3.members)
        assert idx == BENCH["index"] and a3.fill and a3.own_method and not a3.cut and a5.cut
        assert len(a3.block_batches(a3.items)) == 1 and a3.head(idx).count(staged_5b.FILL) == 1
        cut = a5.near(a5.items, idx).splitlines()
        names = {ln.split(" | ")[1] for ln in cut}
        reach = {s: [0, 0] for s in SLOTS}
        for n in BENCH["numbers"]:
            if n["paper"] == k:
                for s in SLOTS:
                    words = [w for w in n["acceptable"][s] if w not in ("none", "new")]
                    if words:
                        reach[s][1] += 1
                        reach[s][0] += any(res(w) in names for w in words)
        blocks = dict.fromkeys(a3.block_id(it["unit"]) for it in a3.items)
        print(k, len(a3.items), "numbers,", len(blocks), "blocks; no block method in:", [b for b in blocks if a3.several_methods(b)])
        print(f"  block prompt chars: A3 {len(a3.block_prompt('', a3.items, idx))}, A5 {len(a5.block_prompt('', a5.items, idx))}; A5 index "
              f"{len(cut)} of {len(idx.splitlines())} lines; acceptable library word still listed: {({s: f'{a}/{b}' for s, (a, b) in reach.items()})}")


def main(cmd):
    L, known = run3d.layer()
    if cmd == "check":
        return check(L, known)
    if run3d.ROUTE != "sub":
        sys.exit("5c runs on the subscription route only (ORG_ROUTE=sub)")
    OUT.mkdir(parents=True, exist_ok=True)
    llm.CALL_LOG["path"] = str(OUT / "calls.jsonl")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    lock = threading.Lock()
    jobs = [(a, i, k) for i in SAMPLES for a in ARMS for k in PAPERS]
    try:
        with ThreadPoolExecutor(4) as ex:
            list(ex.map(lambda j: run5b.one(j, L, known, lock), jobs))
    except llm.UsageLimit as e:
        sys.exit(f"USAGE LIMIT ({e}); finished runs are saved: run the same command again")
    answers = {a: [{n: w for k in PAPERS for n, w in json.loads((OUT / f"{a}_{i}_{k}.json").read_text())["answers"].items()} for i in SAMPLES] for a in ARMS}
    (HERE / "answers5c.json").write_text(json.dumps(answers, indent=1, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] not in (["check"], ["run"]):
        sys.exit(__doc__)
    main(sys.argv[1])
