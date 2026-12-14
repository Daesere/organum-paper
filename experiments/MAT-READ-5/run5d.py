"""MAT-READ-5d step 4: 5c's arm A3 (the better one under 5d's scorer) with the reply trimmed (staged_5b's `trim`), 3 samples, on
bench5c's 80 numbers. Stage 2 alone, as in 5c.

  python3 -u run5d.py check      code only: the prompts differ from 5c's A3 by the trim and nothing else
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run5d.py run
Saved in ~/organum-data/mat-read-5/5d/ as in 5c. Writes answers5d.json beside this file."""
import json
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import run5b
from run5b import HERE, PAPERS, SAMPLES, llm, run3d, staged_5b

run5b.OUT = OUT = Path.home() / "organum-data" / "mat-read-5" / "5d"
run5b.BENCH = BENCH = json.loads((HERE / "bench5c.json").read_text())
run5b.ARMS = {"A3": ({}, llm.SONNET), "A3T": (dict(trim=True), llm.SONNET)}


def check(L, known):
    for k in PAPERS:
        a, t = (run5b.reader(arm, k, L, known, "check" + arm) for arm in run5b.ARMS)
        idx = a.work.index_lines(members=a.members)
        assert idx == BENCH["index"] and t.trim and not a.trim and not t.cut
        cut, ask = staged_5b.ALTERNATIVES
        was, now = a.block_prompt("", a.items, idx), t.block_prompt("", t.items, idx)
        assert now == was.replace(cut, "") + staged_5b.TRIM_BLOCKS != was
        was, now = a.numbers_prompt("", a.items, idx, []), t.numbers_prompt("", t.items, idx, [])
        assert now == was.replace(cut, "").replace(ask, "") + staged_5b.TRIM_NUMBERS and "`alternatives`" not in now
        print(k, len(t.items), "numbers: A3T's prompts are A3's without `alternatives`, plus one line")


def main(cmd):
    L, known = run3d.layer()
    if cmd == "check":
        return check(L, known)
    if run3d.ROUTE != "sub":
        sys.exit("5d runs on the subscription route only (ORG_ROUTE=sub)")
    OUT.mkdir(parents=True, exist_ok=True)
    llm.CALL_LOG["path"] = str(OUT / "calls.jsonl")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    lock = threading.Lock()
    try:
        with ThreadPoolExecutor(4) as ex:
            list(ex.map(lambda j: run5b.one(j, L, known, lock), [("A3T", i, k) for i in SAMPLES for k in PAPERS]))
    except llm.UsageLimit as e:
        sys.exit(f"USAGE LIMIT ({e}); finished runs are saved: run the same command again")
    answers = {"A3T": [{n: w for k in PAPERS for n, w in json.loads((OUT / f"A3T_{i}_{k}.json").read_text())["answers"].items()} for i in SAMPLES]}
    (HERE / "answers5d.json").write_text(json.dumps(answers, indent=1, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] not in (["check"], ["run"]):
        sys.exit(__doc__)
    main(sys.argv[1])
