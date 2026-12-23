"""Fig. 2(b) complexity test: tasks, complexity counts, Lean reference checks, cost (design: complexity-design.md).

    python cx.py tasks ARMS.jsonl OUT.json [EXCLUDE.json ...]   seeded tasks; never repeats a task of the files given
    python cx.py lean  TASKS.json OUT_DIR [PARTS]                 every step's reference answer, kernel-checked (split in PARTS files)
    python cx.py show  TASKS.json ID ...                          a task as the arms see it (Lean + English per step)
    python cx.py cost  TASKS.json                                 list-price estimate per model and stage

Every task has a fixed challenge file: each step's requirement in Lean (ArmRecord words of
Lewis2026) and English made from it by one fixed sentence per word (scale.py). No model writes
either. Records: all ClinicalTrials.gov arms with posted serious adverse event counts for the arm
and its comparator (673 of 722), drawn the same way at every level. Only words that mean the same
for every outcome are used, so pools can mix outcomes.

Complexity C_all counts the checks the reference verification needs, from the Lean, before any
run (rules in WEIGHT, SCORE_W and c_all). C_crit counts only the condition checks whose flip alone
changes that step's answer (secondary).
"""
import collections, json, math, random, sys
from fractions import Fraction as Fr
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from reference import SCORE, rid  # noqa: E402
from scale import holds, lean_prev, passes, reference, step_check  # noqa: E402

SEED = 20261226
LEVELS = [100, 200, 400, 800, 1600, 3200]   # chains (M) need ~80 checks at least; above ~3,500 the 673 records can't hold the near-miss mix
KINDS = ["F", "A", "N", "U", "R", "M"]
PER_CELL = 10                 # tasks per kind and level: 60 per level
TOL = 1.15                    # a task's C_all is within a factor 1.15 of its level
STAGES = {                    # model -> (levels, tasks per kind and level, arms); the first PER of each cell
    "claude-haiku-5-5": (LEVELS, 10, ["prompt", "selfcheck", "gated"]),
    "claude-sonnet-5-5": (LEVELS, 5, ["prompt", "selfcheck", "gated"]),
    "claude-opus-5-5": ([800, 1600, 3200], 5, ["prompt", "gated"]),
}

# checks per record for each word (reading a field and comparing = 1; each arithmetic operation = 1)
WEIGHT = {"works": 1, "noneDetected": 1, "measuredWithin": 1, "aeAtMost": 1, "admitsAge": 2,
          "saeAtMost": 2, "compSaeAtMost": 2, "saeNoWorseThan": 4}
SCORE_W = {"lowSae": 1, "lowExcessSae": 3}
AE_COMMON, AE_RARE = ["nausea", "diarrhoea", "headache", "vomiting", "constipation"], ["rash", "fatigue", "dizziness"]
FR = lambda v: f"{Fr(v).numerator}/{Fr(v).denominator}"


def w(conds):
    return sum(WEIGHT[n.lstrip("!")] for n, _ in conds)


def draw(kind, rng):
    """The steps of one task of a kind, with its drawn cut-offs."""
    n, age = rng.choice(["12", "24", "26", "52"]), rng.choice(["65", "70", "75"])
    ae = rng.sample(AE_COMMON, 2)
    x = lambda: rng.choice(["1/20", "1/10", "3/20"])
    t, d, c = rng.choice(["1/50", "1/20", "1/10"]), rng.choice(["0", "1/100", "1/50", "1/20"]), rng.choice(["1/50", "1/20", "1/10"])
    if kind == "F":   # filter: six conditions, then the lowest serious adverse event share
        return [["pick", [["works", []], ["measuredWithin", [n]], ["admitsAge", [age]], ["aeAtMost", [ae[0], x()]],
                          ["aeAtMost", [ae[1], x()]], ["saeAtMost", [t]]], "lowSae"]]
    if kind == "A":   # arithmetic from the posted counts
        return [["pick", [["works", []], ["saeNoWorseThan", [d]], ["compSaeAtMost", [c]]], "lowExcessSae"]]
    if kind == "N":   # negation
        return [["pick", [["works", []], ["!measuredWithin", [n]], ["!aeAtMost", [ae[0], x()]], ["!saeAtMost", [t]],
                          ["admitsAge", [age]]], "lowSae"]]
    if kind == "U":   # unknown fields: events often unlisted or without a table; abstaining is often right
        r3 = rng.sample(AE_RARE, 3)
        xs = lambda: rng.choice(["1/50", "1/20"])
        return [["pick", [["works", []], ["measuredWithin", [n]], ["aeAtMost", [r3[0], xs()]], ["aeAtMost", [r3[1], xs()]],
                          ["aeAtMost", [r3[2], xs()]], ["admitsAge", [age]]], "lowSae"]]
    if kind == "R":   # ranking: top k, then a pick on another score
        return [["top", 10, "lowExcessSae"], ["pick", [["works", []], ["measuredWithin", [n]]], "lowSae"]]
    # M: several steps, each on the previous step's list (the first is loose, so the chain does not empty at once)
    dl = rng.choice(["1/20", "1/10"])
    return [["set", [["saeNoWorseThan", [dl]], ["admitsAge", [age]]], None], ["set", [["works", []], ["measuredWithin", [n]]], None],
            ["top", 5, "lowSae"], ["pick", [["aeAtMost", [ae[0], x()]], ["compSaeAtMost", [c]]], "lowExcessSae"]]


def fix_k(steps, n):
    """Top-k steps keep k = min(5, max(2, n // 3)) of the pool size n, so every kind grows linearly with n."""
    out, size = [], n
    for st in steps:
        st = list(st)
        if st[0] == "top" and st[1] is None:
            st[1] = min(5, max(2, size // 3))
        out.append(st)
    return out


def c_all(steps, pool, ref):
    """Checks needed to verify the reference answer (the counting rules of the design)."""
    size, c = len(pool), 0
    for st, r in zip(steps, ref):
        if st[0] == "set":
            c += size * w(st[1]) + len(r["keep"])
        elif st[0] == "top":
            k = st[1]
            c += size * SCORE_W[st[2]] + k * max(size - k, 0) + k
        else:
            c += size * (w(st[1]) + SCORE_W[st[2]]) + max(size - 1, 0) + 1
        if "keep" in r:
            size = len(r["keep"])
    return c


def c_crit(steps, pool, ref, A):
    """Condition checks whose flip alone changes that step's answer (comparisons not counted)."""
    prev, c = [A[i] for i in pool], 0
    for st, r in zip(steps, ref):
        if st[0] in ("set", "pick"):
            conds = st[1]
            fails = lambda a: [k for k, (n, x) in enumerate(conds) if not holds(n, x, a, prev)]
            if st[0] == "set":
                for a in prev:
                    f = fails(a)
                    c += len(conds) if not f else (1 if len(f) == 1 else 0)
            else:
                picks = set(r.get("pick_any_of", []))
                s = SCORE[st[2]]
                best = max((s(A[i]) for i in picks), default=None)
                for a in prev:
                    f = fails(a)
                    if rid(a) in picks and not f:
                        c += len(conds) if len(picks) == 1 else 0
                    elif len(f) == 1 and (best is None or s(a) >= best):
                        c += 1   # a record that would take (or tie) the pick if one check flipped
        if "keep" in r:
            prev = [A[i] for i in r["keep"]]
    return c


def near_misses(steps, pool, ref, A):
    """Records of the final step's list that would take (or tie) the pick, or end an abstention,
    if exactly one of their condition checks flipped."""
    prev = [A[i] for i in pool]
    for st, r in zip(steps[:-1], ref[:-1]):
        prev = [A[i] for i in r["keep"]] if "keep" in r else prev
    st, r = steps[-1], ref[-1]
    s = SCORE[st[2]]
    best = None if "abstain" in r else max(s(A[i]) for i in r["pick_any_of"])
    k = 0
    for a in prev:
        f = sum(not holds(n, x, a, prev) for n, x in st[1])
        if f == 1 and (best is None or s(a) >= best):
            k += 1
    return k


def build(st, T, n, c, abstain, rng):
    """A pool of n records for one pick step with exactly c near misses: records that fail exactly one
    condition and score at least the answer (any score when the right answer is to abstain).
    The rest pass with a lower score than the answer, or fail two or more conditions."""
    s = SCORE[st[2]]
    f = {rid(r): sum(not holds(nm, x, r, T) for nm, x in st[1]) for r in T}
    if abstain:
        near = [r for r in T if f[rid(r)] == 1]
        inert = [r for r in T if f[rid(r)] >= 2]
        if len(near) < c or len(inert) < n - c:
            return None
        pool = rng.sample(near, c) + rng.sample(inert, n - c)
    else:
        ok = [r for r in T if f[rid(r)] == 0]
        if not ok:
            return None
        a = rng.choice(ok)
        sa = s(a)
        near = [r for r in T if f[rid(r)] == 1 and s(r) >= sa]
        inert = [r for r in T if r is not a and ((f[rid(r)] == 0 and s(r) < sa) or (f[rid(r)] == 1 and s(r) < sa) or f[rid(r)] >= 2)]
        inert = [r for r in inert if not (f[rid(r)] >= 2 and False)]
        if len(near) < c or len(inert) < n - 1 - c:
            return None
        pool = [a] + rng.sample(near, c) + rng.sample(inert, n - 1 - c)
    rng.shuffle(pool)
    return pool


def build_multi(steps, T, n, c, abstain, rng):
    """A pool of n records for [set steps..., top k by s1, pick by s2]: the final k pass every set
    step, hold the c near misses of the pick, and score strictly above every other record of the
    pool that passes the set steps (so the top k is unique)."""
    pre = [st for st in steps if st[0] == "set"]
    top, pk = steps[-2], steps[-1]
    K = top[1]
    s1, s2 = SCORE[top[2]], SCORE[pk[2]]
    passpre = lambda r: all(passes(st[1], r, T) for st in pre)
    cand = [r for r in T if passpre(r)]
    if rng.random() < 0.5 and cand:       # often take the final k from the best-scoring ones, so big pools fit
        cand = sorted(cand, key=lambda r: -s1(r))[:4 * K]
    f2 = {rid(r): sum(not holds(nm, x, r, T) for nm, x in pk[1]) for r in cand}
    if abstain:
        near = [r for r in cand if f2[rid(r)] == 1]
        inert = [r for r in cand if f2[rid(r)] >= 2]
        if len(near) < c or len(inert) < K - c:
            return None
        S = rng.sample(near, c) + rng.sample(inert, K - c)
    else:
        ok = [r for r in cand if f2[rid(r)] == 0]
        if not ok:
            return None
        a = rng.choice(ok)
        near = [r for r in cand if r is not a and f2[rid(r)] == 1 and s2(r) >= s2(a)]
        inert = [r for r in cand if r is not a and (f2[rid(r)] >= 2 or s2(r) < s2(a))]
        if len(near) < c or len(inert) < K - 1 - c:
            return None
        S = [a] + rng.sample(near, c) + rng.sample(inert, K - 1 - c)
    m = min(s1(r) for r in S)
    ids = {rid(r) for r in S}
    fill = [r for r in T if rid(r) not in ids and (not passpre(r) or s1(r) < m)]
    if len(fill) < n - K:
        return None
    pool = S + rng.sample(fill, n - K)
    rng.shuffle(pool)
    return pool


NEAR = [0, 1, 2, 3]   # near misses per task, the same mix at every level (task rank % 4)
ABSTAIN = {"U": {1, 3, 5, 7, 9}}   # ranks whose right answer is an abstention; other kinds: 3 and 8


def tasks(arms, out, *exclude):
    A_all = [json.loads(l) for l in open(arms)]
    T = [r for r in A_all if r["sae_counts"] and r["comparator_sae_counts"]]
    A = {rid(r): r for r in T}
    rng = random.Random(SEED)
    avoid = set()
    for f in exclude:   # earlier pilots: no task repeats one (same records and same steps)
        for x in json.loads(Path(f).read_text())["tasks"]:
            avoid.add(json.dumps([sorted(x["pool"]), x.get("steps")], sort_keys=True))
            if x.get("anchor"):
                avoid.add(x["anchor"])
    X, gaps = [], {}
    for lv in LEVELS:
        for kind in KINDS:
            got, tries, n = 0, 0, max(3, lv // 12)
            while got < PER_CELL and tries < 15000:
                tries += 1
                c, want_abstain = NEAR[got % 4], got in ABSTAIN.get(kind, {3, 8})
                steps = draw(kind, rng)
                if len(steps) == 1:   # one pick: build the pool around its answer (pool size fixes C_all)
                    st = steps[0]
                    per = w(st[1]) + SCORE_W[st[2]] + 1
                    n = max(c + 2, round(lv / per))
                    pool = build(st, T, n, c, want_abstain, rng)
                    if pool is None:
                        continue
                else:                 # filters, top 5, then a pick: build the pool around the final five
                    n = min(max(n, steps[-2][1] + 2), len(T))
                    pool = build_multi(steps, T, n, c, want_abstain, rng)
                    if pool is None:
                        n = max(steps[-2][1] + 2, int(n * 0.9))
                        continue
                ref = reference([tuple(s_) for s_ in steps], pool)
                if ref is None:
                    continue
                C = c_all(steps, [rid(r) for r in pool], ref)
                if C < lv / TOL:
                    if n >= len(T):
                        break
                    n = max(n + 1, int(n * math.sqrt(lv / max(C, 1))))
                    continue
                if C > lv * TOL:
                    n = max(3, min(n - 1, int(n * math.sqrt(lv / C))))
                    continue
                if ("abstain" in ref[-1]) != want_abstain or any(r.get("keep") == [] for r in ref[:-1]):
                    continue
                ids = [rid(r) for r in pool]
                if near_misses(steps, ids, ref, A) != c:
                    continue
                key = json.dumps([sorted(ids), steps], sort_keys=True)
                if key in avoid:
                    continue
                avoid.add(key)
                X.append({"id": f"cx-{lv}-{kind}-{got:02d}", "kind": kind, "level": lv, "rank": got, "pool": ids,
                          "steps": steps, "reference": ref, "c_all": C, "c_crit": c_crit(steps, ids, ref, A), "near": c})
                got += 1
            print(f"level {lv} kind {kind}: {got} tasks ({tries} draws)", file=sys.stderr, flush=True)
            if got < PER_CELL:
                gaps[f"{lv}-{kind}"] = got
    used = {i for x in X for i in x["pool"]}
    Path(out).write_text(json.dumps({"seed": SEED, "levels": LEVELS, "kinds": KINDS, "stages": STAGES,
                                     "cols": ["age"], "tasks": X, "arms": {i: A[i] for i in sorted(used)}},
                                    indent=1, default=str))
    print(len(X), "tasks; cells short of", PER_CELL, ":", gaps or "none")
    summary(X)


def summary(X):
    by = collections.defaultdict(list)
    for x in X:
        by[x["level"]].append(x)
    print("level  n  mean_C_all  mean_C_crit  crit/all  mean_pool  abstain_right  mean_near")
    for lv in sorted(by):
        v = by[lv]
        ca, cc = sum(x["c_all"] for x in v) / len(v), sum(x["c_crit"] for x in v) / len(v)
        print(f"{lv:5d} {len(v):3d} {ca:10.0f} {cc:11.1f} {cc / ca:9.3f} {sum(len(x['pool']) for x in v) / len(v):9.0f}"
              f" {sum('abstain' in x['reference'][-1] for x in v):5d} {sum(x['near'] for x in v) / len(v):8.2f}")


def lean(tasks_file, out_dir, parts="8"):
    D = json.loads(Path(tasks_file).read_text())
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    chunks = [D["tasks"][i::int(parts)] for i in range(int(parts))]
    total = 0
    for k, ch in enumerate(chunks):
        L = ["import Lewis2026", "open Organum", "", "set_option maxRecDepth 200000", "set_option maxHeartbeats 0", "", f"namespace Organum.Fig2bCx{k}", ""]
        for x in ch:
            nm = x["id"].replace("-", "_")
            prev = x["pool"]
            for j, (st, ref) in enumerate(zip(x["steps"], x["reference"])):
                L.append(f"def p_{nm}_{j} : List ArmRecord := {lean_prev(D, prev)}")
                ans = ref["keep"] if "keep" in ref else (None if "abstain" in ref else ref["pick_any_of"][0])
                L.append(f"theorem r_{nm}_{j} : {step_check(st, f'p_{nm}_{j}', ans)} := by decide +kernel")
                total += 1
                if "keep" in ref:
                    prev = ref["keep"]
            L.append("")
        L.append(f"end Organum.Fig2bCx{k}")
        (out / f"Cx{k}.lean").write_text("\n".join(L))
    print(total, "step checks in", parts, "files")


def show(tasks_file, *ids):
    from scale import step_text
    D = json.loads(Path(tasks_file).read_text())
    for x in D["tasks"]:
        if x["id"] in ids:
            print(f"== {x['id']}  kind {x['kind']}  records {len(x['pool'])}  C_all {x['c_all']}  C_crit {x['c_crit']}")
            for j, st in enumerate(x["steps"]):
                lean_t, en = step_text(st)
                print(f"  step {j + 1}  Lean: {lean_t}\n          English: {en}")
            print("  right final answer:", x["reference"][-1])


# list-price cost per record shown, all arms of the scaling pilot together (30 tasks, 2,370 records shown)
PER_RECORD = {"claude-haiku-5-5": 0.80 / 2370, "claude-sonnet-5-5": 14.53 / 2 / 2370, "claude-opus-5-5": 14.53 / 2370}
ARM_SHARE = {"prompt": 3.42 / 14.53, "selfcheck": 7.99 / 14.53, "gated": 3.12 / 14.53}   # Opus pilot split


def cost(tasks_file):
    D = json.loads(Path(tasks_file).read_text())
    tot = 0
    for m, (lvs, per, arms) in D["stages"].items():
        recs = sum(len(x["pool"]) for x in D["tasks"] if x["level"] in lvs and x["rank"] < per)
        n = sum(1 for x in D["tasks"] if x["level"] in lvs and x["rank"] < per)
        usd = recs * PER_RECORD[m] * sum(ARM_SHARE[a] for a in arms)
        tot += usd
        print(f"{m}: {n} tasks, {recs} records shown, arms {arms}: about ${usd:.0f}")
    print(f"all stages: about ${tot:.0f}")


if __name__ == "__main__":
    {"tasks": tasks, "lean": lean, "show": show, "cost": cost}[sys.argv[1]](*sys.argv[2:])
