"""SUB-ROUTE-1 step 6 (cut): ORG_ROUTE=sub python3 -u sub_check.py calls | labels [paper]
calls   three live calls on the subscription: Haiku, Sonnet, a repair loop (Haiku); usage and imputed $ of each.
labels  stage 1 for one paper with ONE vote per candidate (3b's prompt and chunks), against 3b's cached r1 votes:
        (a) sub label vs the API majority; (b) baseline: each API vote vs the majority of the other two."""
import collections
import json
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import libindex, llm, staged_new  # noqa: E402

assert os.environ.get("ORG_ROUTE") == "sub", "ORG_ROUTE=sub"
H = Path.home() / "organum-data"
B = H / "mat-read-3" / "3b"
OUT = H / "mat-read-3" / "sub_check"
OUT.mkdir(parents=True, exist_ok=True)
llm.SUB_LOG["path"] = str(OUT / "sub_command.log")


def delta(m, before):
    now = m.snapshot()
    d = {}
    for k, t in now.items():
        b = before.get(k, {})
        d[k] = {x: t[x] - b.get(x, 0) for x in t}
    return {k: v for k, v in d.items() if v["calls"]}


def calls():
    m = llm.LLM(None, route="sub")
    rows = []
    for name, f in (("haiku", lambda: m.call("t", llm.HAIKU, "Reply with the single word: ready")),
                    ("sonnet", lambda: m.call("t", llm.SONNET, "Reply with the single word: ready")),
                    ("repair loop (haiku)", lambda: m.json("t", llm.HAIKU, "Reply with the single word hello, and nothing else (no JSON, no code block)."))):
        before = m.snapshot()
        out = f()
        d = delta(m, before)
        rows.append({"call": name, "reply": out, "usage": d, "imputed_usd": sum(llm.usd(k.split("|")[1], v) for k, v in d.items())})
    (OUT / "calls.json").write_text(json.dumps(rows, indent=1) + "\n")
    print(json.dumps(rows, indent=1))


def labels(key):
    staged_new.N_VOTES = 1
    work = libindex.Work(H / "mat-read-1d" / "frozen", OUT / "work" / key)
    m = llm.LLM(None, route="sub")
    r = staged_new.ReaderNew(key, (H / "mat-read-1" / "papers" / f"{key}.txt").read_text(), m, work, tag="SUBCHK", lns="W3b", broad=True, frozen=True)
    api = {c["id"]: c["votes"] for c in json.loads((B / "read_r1_pre" / f"{key}.json").read_text())["cands"]}
    assert set(api) == {c["id"] for c in r.cands}, "candidates differ from 3b's"
    r.stage1()
    sub = {c["id"]: c["votes"][0] for c in r.cands}
    maj = lambda v: (lambda t: t[0][0] if t and t[0][1] >= 2 else None)(collections.Counter(x for x in v if x).most_common(1))
    a_pairs, a_conf = [], collections.Counter()
    for i, v in api.items():
        mj = maj(v)
        if mj and sub[i]:
            a_pairs.append(sub[i] == mj); a_conf[(mj, sub[i])] += 1
    b_pairs, b_conf = [], collections.Counter()
    for i, v in api.items():
        for j in range(3):
            others = [x for k, x in enumerate(v) if k != j]
            mo = others[0] if others[0] and others[0] == others[1] else None
            if mo and v[j]:
                b_pairs.append(v[j] == mo); b_conf[(mo, v[j])] += 1
    res = {"paper": key, "candidates": len(sub), "sub_missing": sum(x is None for x in sub.values()),
           "a_n": len(a_pairs), "a_agree": sum(a_pairs), "a_pct": 100 * sum(a_pairs) / len(a_pairs),
           "b_n": len(b_pairs), "b_agree": sum(b_pairs), "b_pct": 100 * sum(b_pairs) / len(b_pairs),
           "a_by_api_label": {k: [sum(1 for (x, y), n in a_conf.items() if x == k for _ in range(n)), sum(n for (x, y), n in a_conf.items() if x == k and y == k)] for k in sorted({x for x, _ in a_conf})},
           "b_by_other_majority": {k: [sum(n for (x, y), n in b_conf.items() if x == k), sum(n for (x, y), n in b_conf.items() if x == k and y == k)] for k in sorted({x for x, _ in b_conf})},
           "a_disagreements": {f"api {x} -> sub {y}": n for (x, y), n in sorted(a_conf.items()) if x != y},
           "b_disagreements": {f"others {x} -> vote {y}": n for (x, y), n in sorted(b_conf.items()) if x != y},
           "tokens": m.snapshot(), "imputed_usd": m.cost(), "notes": r.log["notes"]}
    (OUT / f"labels_{key}.json").write_text(json.dumps(res, indent=1) + "\n")
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    {"calls": calls, "labels": lambda: labels(sys.argv[2] if len(sys.argv) > 2 else "2104.10991")}[sys.argv[1]]()
