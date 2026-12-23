"""Fig. 2(b) graph pilot: tasks shaped as dependency graphs (design: runs/fig2b-graph/DESIGN-draft.md).

    python graph.py tasks CX_TASKS.json OUT.json        seeded tasks (records from the complexity test's pool)
    python graph.py lean  TASKS.json OUT_DIR             every reference answer kernel-checked (one file per task)
    python graph.py show  TASKS.json ID                  one task in plain English

A task is a list of nodes in a fixed order. A node reads the pool or earlier nodes:
  filter  (one input)  the records of the input that meet the conditions
  top     (one input)  the k records of the input with the highest score (no ties at the cut)
  inter   (two inputs) the records of the first input that are also in the second
  diff    (two inputs) the records of the first input that are not in the second
  pick    (one or more inputs; their intersection) the record with the highest score among those that
          meet the conditions, or abstain if none does; always the last node
Every requirement is given in Lean (Organum words of Lewis2026 plus three small definitions below) and in
English made from it by fixed sentences; no model writes either.
"""
import itertools, json, math, random, sys
from fractions import Fraction as Fr
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from reference import SCORE, lean_arm, rid  # noqa: E402
from scale import P, en_cond, holds, SCORE_EN  # noqa: E402
from cx import WEIGHT, SCORE_W, AE_COMMON  # noqa: E402

SEED = 20261227
SHAPES = ["chain2", "chain4", "chain6", "tree6", "fan6"]
PER_SHAPE = 12
ABSTAIN_RANKS = {2, 6, 10}          # 3 of every 12: the right final answer is to abstain
C_TARGET, C_TOL = 800, 0.10
NEAR = 1                            # near misses at the final pick
DEP_MIN = 0.25                      # every non-final node: at least this share of one-record slips changes the final answer
LEAN_PRELUDE = """/-- the k records of l with the highest score s: those with fewer than k records of l scoring strictly higher. -/
def topK (s : ArmRecord → Rat) (k : Nat) (l : List ArmRecord) : List ArmRecord :=
  l.filter (fun a => decide (l.countP (fun b => decide (s a < s b)) < k))
/-- the records of l that are also in m (by id). -/
def inter (l m : List ArmRecord) : List ArmRecord := l.filter (fun a => m.any (·.id == a.id))
/-- the records of l that are not in m (by id). -/
def diff (l m : List ArmRecord) : List ArmRecord := l.filter (fun a => !(m.any (·.id == a.id)))
"""


def w(conds):
    return sum(WEIGHT[n.lstrip("!")] for n, _ in conds)


# ------------------------------------------------------------------ shapes

def draw(shape, rng):
    n, age = rng.choice(["12", "24", "26", "52"]), rng.choice(["65", "70", "75"])
    ae = rng.sample(AE_COMMON, 3)
    x = lambda: rng.choice(["1/20", "1/10", "3/20"])
    d, c = rng.choice(["0", "1/100", "1/50", "1/20"]), rng.choice(["1/20", "1/10", "3/20"])
    k = lambda lo, hi: rng.randint(lo, hi)
    F = lambda name, i, conds: {"name": name, "op": "filter", "in": i, "conds": conds}
    T = lambda name, i, kk, s: {"name": name, "op": "top", "in": i, "k": kk, "score": s}
    if shape == "chain2":
        return [T("A", ["pool"], k(8, 14), "lowExcessSae"),
                {"name": "B", "op": "pick", "in": ["A"], "conds": [["works", []], ["measuredWithin", [n]]], "score": "lowSae"}]
    if shape == "chain4":
        return [F("A", ["pool"], [["works", []]]), T("B", ["A"], k(8, 14), "lowExcessSae"),
                F("C", ["B"], [["measuredWithin", [n]]]),
                {"name": "D", "op": "pick", "in": ["C"], "conds": [["aeAtMost", [ae[0], x()]]], "score": "lowSae"}]
    if shape == "chain6":
        return [F("A", ["pool"], [["works", []]]), T("B", ["A"], k(14, 20), "lowSae"),
                F("C", ["B"], [["measuredWithin", [n]]]), T("D", ["C"], k(5, 8), "lowExcessSae"),
                F("E", ["D"], [["admitsAge", [age]]]),
                {"name": "F", "op": "pick", "in": ["E"], "conds": [["aeAtMost", [ae[0], x()]]], "score": "lowSae"}]
    if shape == "tree6":
        return [F("A", ["pool"], [["works", []], ["measuredWithin", [n]]]), T("B", ["pool"], k(20, 30), "lowSae"),
                F("C", ["pool"], [["aeAtMost", [ae[0], x()]]]), {"name": "D", "op": "inter", "in": ["A", "B"]},
                T("E", ["C"], k(15, 25), "lowExcessSae"),
                {"name": "F", "op": "pick", "in": ["D", "E"], "conds": [["admitsAge", [age]]], "score": "lowSae"}]
    # fan6: five results from the pool, merged by the pick
    return [F("A", ["pool"], [["works", []]]), T("B", ["pool"], k(25, 35), "lowSae"),
            F("C", ["pool"], [["measuredWithin", [n]]]), T("D", ["pool"], k(25, 35), "lowExcessSae"),
            F("E", ["pool"], [["aeAtMost", [ae[0], x()]]]),
            {"name": "F", "op": "pick", "in": ["A", "B", "C", "D", "E"], "conds": [["admitsAge", [age]]], "score": "lowSae"}]


# ------------------------------------------------------------------ reference

def run_node(nd, ins, pool):
    """A node's result from its inputs (lists of records). top: None if the cut is tied."""
    op = nd["op"]
    if op == "filter":
        return [r for r in ins[0] if all(holds(n, a, r, pool) for n, a in nd["conds"])]
    if op == "top":
        s = SCORE[nd["score"]]; l = ins[0]
        if len(l) <= nd["k"]:
            return list(l)
        v = sorted((s(r) for r in l), reverse=True)
        if v[nd["k"] - 1] == v[nd["k"]]:
            return None
        return [r for r in l if s(r) >= v[nd["k"] - 1]]
    if op in ("inter", "diff"):
        m = {rid(r) for r in ins[1]}
        return [r for r in ins[0] if (rid(r) in m) == (op == "inter")]
    raise ValueError(op)


def cand_of(ins):
    m = [{rid(r) for r in l} for l in ins[1:]]
    return [r for r in ins[0] if all(rid(r) in s for s in m)]


def evaluate(X, pool, override=None):
    """{name: list} for every node but the last, and the final answer: ("pick", ids) | ("abstain",) | None (tie)."""
    res = {"pool": pool}
    for nd in X[:-1]:
        out = override[nd["name"]] if override and nd["name"] in override else run_node(nd, [res[i] for i in nd["in"]], pool)
        if out is None:
            return res, None
        res[nd["name"]] = out
    pk = X[-1]
    cand = cand_of([res[i] for i in pk["in"]])
    ok = [r for r in cand if all(holds(n, a, r, pool) for n, a in pk["conds"])]
    if not ok:
        return res, ("abstain",)
    s = SCORE[pk["score"]]; best = max(s(r) for r in ok)
    return res, ("pick", tuple(sorted(rid(r) for r in ok if s(r) == best)))


def c_all(X, res):
    c = 0
    for nd in X:
        ins = [res[i] for i in nd["in"]]
        if nd["op"] == "filter":
            c += len(ins[0]) * w(nd["conds"]) + len(res[nd["name"]])
        elif nd["op"] == "top":
            k, N = nd["k"], len(ins[0])
            c += N * SCORE_W[nd["score"]] + k * max(N - k, 0) + k
        elif nd["op"] in ("inter", "diff"):
            c += len(ins[0]) + len(ins[1])
        else:
            cand = cand_of(ins)
            c += (sum(len(l) for l in ins[1:]) if len(ins) > 1 else 0) + len(cand) * (w(nd["conds"]) + SCORE_W[nd["score"]]) + max(len(cand) - 1, 0) + 1
    return c


def near_misses(X, res, ans, pool):
    pk = X[-1]; s = SCORE[pk["score"]]
    cand = cand_of([res[i] for i in pk["in"]])
    best = None if ans[0] == "abstain" else s(next(r for r in cand if rid(r) == ans[1][0]))
    return sum(1 for r in cand if sum(not holds(n, a, r, pool) for n, a in pk["conds"]) == 1 and (best is None or s(r) >= best))


def graph_measures(X):
    names = [nd["name"] for nd in X]
    ins = {nd["name"]: [i for i in nd["in"] if i != "pool"] for nd in X}
    depth = {}
    for nd in X:
        depth[nd["name"]] = 1 + max((depth[i] for i in ins[nd["name"]]), default=0)
    users = {n: [m for m in names if n in ins[m]] for n in names}

    def peak(order):
        held, mx, done = set(), 0, set()
        for n in order:
            held.add(n); mx = max(mx, len(held)); done.add(n)
            held = {h for h in held if any(u not in done for u in users[h])}
        return mx

    best = min(peak(o) for o in itertools.permutations(names)
               if all(o.index(i) < o.index(n) for n in names for i in ins[n]))
    # Dziri et al. 2023 ("Faith and Fate", arXiv 2305.18654, sec. 2.2), on the graph with the pool as the one
    # source node: layer = longest path from a source; reasoning depth = largest layer; reasoning width = mode
    # of d(v), the shortest distance from v to a source (reported literally, and as the number of nodes at that
    # distance, the reading that matches the paper's "variables held in parallel"); average parallelism = |V| / depth.
    short = {"pool": 0}
    for nd in X:
        short[nd["name"]] = 1 + min(short[i] for i in nd["in"])
    from collections import Counter
    cnt = Counter(short.values()); md = max(sorted(cnt), key=lambda v: cnt[v])
    dz_depth = max(depth.values())
    return {"steps": len(X), "depth": max(depth.values()), "peak_held": best - 1,   # the last node's own result is the answer
            "merges": sum(len(nd["in"]) > 1 for nd in X),
            "dziri": {"reasoning_depth": dz_depth, "reasoning_width_mode": md, "nodes_at_mode": cnt[md],
                      "average_parallelism": round((len(X) + 1) / dz_depth, 3)}}


def dependence(X, pool, res, ans):
    """Per non-final node: the share of one-record slips (one record of its input put in or left out of its
    result) that change the final answer, everything downstream recomputed."""
    out = {}
    for nd in X[:-1]:
        src = [res[i] for i in nd["in"]][0]
        mine = {rid(r) for r in res[nd["name"]]}
        ch = tot = 0
        for r in src:
            new = [q for q in src if (rid(q) in mine) != (rid(q) == rid(r))]
            _, a2 = evaluate(X, pool, {nd["name"]: new})
            tot += 1; ch += a2 != ans
        out[nd["name"]] = round(ch / tot, 3) if tot else 0.0
    return out


def make(shape, rank, T, rng, tries=40000):
    abstain = rank in ABSTAIN_RANKS
    for _ in range(tries):
        X = draw(shape, rng)
        n = rng.randint(30, 140)
        pool = rng.sample(T, n)
        res, ans = evaluate(X, pool)
        if ans is None or (ans[0] == "abstain") != abstain or (ans[0] == "pick" and len(ans[1]) != 1):
            continue
        if any(len(res[nd["name"]]) < 2 for nd in X[:-1]):
            continue
        c = c_all(X, res)
        if abs(c - C_TARGET) > C_TOL * C_TARGET or near_misses(X, res, ans, pool) != NEAR:
            continue
        dep = dependence(X, pool, res, ans)
        if min(dep.values()) < DEP_MIN:
            continue
        return {"id": f"g-{shape}-{rank:02d}", "shape": shape, "rank": rank, "nodes": X, "pool": [rid(r) for r in pool],
                "reference": {"abstain": True} if abstain else {"pick": ans[1][0]},
                "intermediate": {k: [rid(r) for r in v] for k, v in res.items() if k != "pool"},
                "c_all": c, "near": NEAR, "dependence": dep, **graph_measures(X)}
    return None


def tasks(cx_file, out):
    C = json.loads(Path(cx_file).read_text())
    T = [C["arms"][i] for i in sorted(C["arms"])]
    rng = random.Random(SEED)
    X = []
    for shape in SHAPES:
        for rank in range(PER_SHAPE):
            x = make(shape, rank, T, rng)
            if x is None:
                sys.exit(f"could not build {shape} {rank}")
            X.append(x); print(x["id"], len(x["pool"]), x["c_all"], x["dependence"], file=sys.stderr)
    Path(out).write_text(json.dumps({"seed": SEED, "cols": C.get("cols"), "arms": {rid(r): r for r in T if rid(r) in {i for x in X for i in x["pool"]}},
                                     "tasks": X}, indent=1))
    print(len(X), "tasks")


# ------------------------------------------------------------------ Lean and English

def lean_node(nd):
    a = ["pool" if i == "pool" else f"n{i}" for i in nd["in"]]
    if nd["op"] == "filter":
        return f"def n{nd['name']} : List ArmRecord := {a[0]}.filter {P(nd['conds'])}"
    if nd["op"] == "top":
        return f"def n{nd['name']} : List ArmRecord := topK ArmRecord.{nd['score']} {nd['k']} {a[0]}"
    return f"def n{nd['name']} : List ArmRecord := {nd['op']} {a[0]} {a[1]}"


def lean_final_input(pk):
    a = ["pool" if i == "pool" else f"n{i}" for i in pk["in"]]
    e = a[0]
    for b in a[1:]:
        e = f"(inter {e} {b})"
    return e


def lean_check(pk, ans):
    """ans: an id string, or None for abstaining."""
    inp = lean_final_input(pk)
    if ans is None:
        return f"abstainRight {inp} {P(pk['conds'])} = true"
    return f"pickBestId {inp} {P(pk['conds'])} ArmRecord.{pk['score']} {json.dumps(ans)} = true"


def src_en(i):
    return "all the records" if i == "pool" else f"result {i}"


def en_node(nd):
    if nd["op"] == "filter":
        return f"{nd['name']} = the records of {src_en(nd['in'][0])} that meet: " + "; and ".join(en_cond(n, a) for n, a in nd["conds"]) + "."
    if nd["op"] == "top":
        return f"{nd['name']} = the {nd['k']} records of {src_en(nd['in'][0])} with {SCORE_EN[nd['score']]}."
    if nd["op"] == "inter":
        return f"{nd['name']} = the records of {src_en(nd['in'][0])} that are also in {src_en(nd['in'][1])}."
    if nd["op"] == "diff":
        return f"{nd['name']} = the records of {src_en(nd['in'][0])} that are not in {src_en(nd['in'][1])}."
    among = " and ".join(src_en(i) for i in nd["in"])
    return (f"{nd['name']} (the answer) = the record with {SCORE_EN[nd['score']]} among the records in {among}"
            + (" that meet: " + "; and ".join(en_cond(n, a) for n, a in nd["conds"]) if nd["conds"] else "")
            + ". If none qualifies, abstain.")


def lean_task(D, x, ans):
    """The whole requirement as a Lean file, with `ans` (id or None) as the final answer to check."""
    L = ["import Lewis2026", "open Organum", "set_option maxRecDepth 200000", "set_option maxHeartbeats 0", "",
         LEAN_PRELUDE, f"def pool : List ArmRecord := [" + ", ".join(lean_arm(D["arms"][i]) for i in x["pool"]) + "]", ""]
    L += [lean_node(nd) for nd in x["nodes"][:-1]]
    L += ["", f"theorem gate : {lean_check(x['nodes'][-1], ans)} := by decide +kernel", "", "#print axioms gate", ""]
    return "\n".join(L)


def requirement_text(x):
    """What every arm is shown: the Lean of every node and its English."""
    L = []
    for nd in x["nodes"][:-1]:
        L.append(f"- {en_node(nd)}\n  Lean: {lean_node(nd)}")
    pk = x["nodes"][-1]
    L.append(f"- {en_node(pk)}\n  Lean: {lean_check(pk, 'answer').replace(json.dumps('answer'), 'answer')}"
             f"   (abstaining: {lean_check(pk, None)})")
    return "\n".join(L)


def lean(tasks_file, out_dir):
    D = json.loads(Path(tasks_file).read_text())
    out = Path(out_dir); out.mkdir(parents=True, exist_ok=True)
    for x in D["tasks"]:
        ans = None if "abstain" in x["reference"] else x["reference"]["pick"]
        (out / f"{x['id']}.lean").write_text(lean_task(D, x, ans))
    print(len(D["tasks"]), "files")


def show(tasks_file, tid):
    D = json.loads(Path(tasks_file).read_text())
    x = next(t for t in D["tasks"] if t["id"] == tid)
    print(f"{x['id']}: {len(x['pool'])} records, C_all {x['c_all']}, steps {x['steps']}, depth {x['depth']}, "
          f"peak held {x['peak_held']}, merges {x['merges']}, dependence {x['dependence']}")
    for nd in x["nodes"]:
        print(" ", en_node(nd))
    print("  reference:", x["reference"], {k: len(v) for k, v in x["intermediate"].items()})


if __name__ == "__main__":
    a = sys.argv[1:]
    {"tasks": tasks, "lean": lean, "show": show}[a[0]](*a[1:])
