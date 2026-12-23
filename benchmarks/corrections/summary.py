"""Numbers for README.md, from the result files.   python summary.py RESULTS_DIR"""
import collections, itertools, json, sys
from pathlib import Path

import demo
from scale import SCORE, run_step

R = Path(sys.argv[1])
load = lambda n: json.loads((R / n).read_text())
D, S = demo.saved()
F = demo.fixes()
A = {**D["arms"], **{i: f["record"] for i, f in F.items()}}
sweep, again = load("sweep.json"), load("again-all.json")
ex = load("again-example.json")
lost = sorted(k for k, v in again.items() if v["decision"] != "proved again")
print("kernel, all corrections:", len(again), "affected,", len(lost), "lose their proof")
print("compiled agrees with kernel (all):", sorted(sweep["all"]) == lost)
exl = sorted(k for k, v in ex.items() if v["decision"] != "proved again")
print("kernel, example:", len(ex), "affected, lost", exl, "| compiled agrees:", exl == sorted(sweep["corrected"][demo.EX]["lost"]),
      len(ex) == sweep["corrected"][demo.EX]["rests"])
untouched = {x["id"] for x, _ in S} - set(again)
print("not affected:", len(untouched), "| of these the compiled run loses:", len(untouched & set(sweep["all"])))


def finals(steps, pool):
    """Every right final answer: a tie at a top-k cut-off may be broken either way."""
    st, rest = steps[0], steps[1:]
    if st[0] == "pick":
        return [run_step(st, pool)]
    if st[0] == "set":
        return finals(rest, run_step(st, pool))
    score = sorted((SCORE[st[2]](r) for r in pool), reverse=True)
    if len(pool) <= st[1]:
        return finals(rest, pool)
    cut = score[st[1] - 1]
    above, tie = [r for r in pool if SCORE[st[2]](r) > cut], [r for r in pool if SCORE[st[2]](r) == cut]
    return [f for c in itertools.combinations(tie, st[1] - len(above)) for f in finals(rest, above + list(c))]


still = 0
for x, a in S:
    if x["id"] in lost:
        R, last = finals([tuple(s) for s in x["steps"]], [A[i] for i in x["pool"]]), a[-1]
        ok = [r is None if last.get("abstain") else last["pick"] in (r or []) for r in R]
        assert all(ok) == any(ok), x["id"]      # no answer hangs on how a tie is broken
        still += all(ok)
print("of the lost, final answer still the right one on corrected records:", still)
print("lost by kind:", dict(collections.Counter(k.split("-")[2] for k in lost)), "of affected", dict(collections.Counter(k.split("-")[2] for k in again)))
first = collections.Counter(min(int(s[-1]) for s in v["failed_steps"]) for v in again.values() if v["failed_steps"])
print("first failing step:", dict(first))
for kind in ("corrected", "withdrawn"):
    v = [q for q in sweep[kind].values() if q["rests"]]
    l = sorted(len(q["lost"]) for q in v)
    print(kind, len(v), "changes; mean resting", round(sum(q["rests"] for q in v) / len(v), 1), "; share of resting decisions lost",
          round(sum(l) / sum(q["rests"] for q in v), 3), "; median lost", l[len(l) // 2], "max", l[-1], "; none lost", l.count(0))
