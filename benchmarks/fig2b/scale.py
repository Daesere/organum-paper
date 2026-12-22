"""Fig. 2(b) scaling test: tasks, Lean reference checks and the scorer (design: scale-design.md).

    python scale.py tasks ARMS.jsonl OUT.json run|pilot [RUN.json]   seeded tasks (the pilot avoids the run's anchors)
    python scale.py lean  TASKS.json OUT.lean                        every step's reference answer, kernel-checked
    python scale.py score TASKS.json OUT.json ARM=DIR/actions.json ...

The requirement of every step is given in Lean (ArmRecord words of Lewis2026) and in English made
from it by one fixed sentence per word; no model writes either. Records: diabetes, placebo-
controlled arms with posted serious adverse event counts. A task is a list of steps; each step
reads the previous step's list (the first reads the pool) and returns a list, a pick, or an
abstention.
"""
import json, random, sys
from fractions import Fraction as Fr
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from reference import PRED, SCORE, F, lean_arm, rid, works  # noqa: E402

SEEDS = {"run": 20261224, "pilot": 20261225}
FAM = "t2d_hba1c"
D_GRID, WEEKS_GRID, AE_GRID, X_GRID = ["1/100", "1/50", "3/100"], ["12", "24", "26", "52"], \
    ["nausea", "diarrhoea", "vomiting", "headache", "constipation"], ["1/20", "1/10"]


def draw_params(rng):
    """The cut-offs of one task (so tasks on the same records still differ)."""
    return {"d": rng.choice(D_GRID), "n": rng.choice(WEEKS_GRID), "ae": rng.choice(AE_GRID), "x": rng.choice(X_GRID)}


def base(p):
    return [("works", []), ("saeNoWorseThan", [p["d"]]), ("measuredWithin", [p["n"]]), ("aeAtMost", [p["ae"], p["x"]])]


def chain(p):
    return [("set", [("saeNoWorseThan", [p["d"]])], None),
            ("set", [("works", [])], None),
            ("top", 5, "bigger"),
            ("set", [("measuredWithin", [p["n"]])], None),
            ("set", [("aeAtMost", [p["ae"], p["x"]])], None),
            ("pick", [], "lowExcessSae")]
CHAIN_STEPS = {1: [5], 2: [0, 5], 4: [0, 1, 2, 5], 6: [0, 1, 2, 3, 4, 5]}   # length -> steps used
LEVELS = {"run": {"records": [10, 25, 50, 100, 194], "conflict": [0, 1, 3, 10], "chain": [1, 2, 4, 6]},
          "pilot": {"records": [100, 194], "conflict": [3, 10], "chain": [4, 6]}}
PER_LEVEL = {"run": 30, "pilot": 5}

# One fixed English sentence per word (the Lean is the requirement; this is its reading aid)
EN = {"works": "shown to work (favours_drug is true)",
      "saeNoWorseThan": "serious adverse event share at most {0} percentage points above the comparator's (from the counts)",
      "measuredWithin": "outcome measured no later than week {0}",
      "aeAtMost": "{0} in at most {1}% of patients (not listed = below the trial's reporting threshold; no event table = fails)",
      "admitsAge": "the trial admitted patients aged {0} (unknown age limits = no limit)",
      "saeAtMost": "serious adverse event share at most {0}% (from the counts)",
      "compSaeAtMost": "the comparator's serious adverse event share at most {0}% (from the counts)",
      "noneDetected": "no effect detected (effect_detected is false)"}
SCORE_EN = {"bigger": "the largest improvement", "lowSae": "the smallest serious adverse event share (from the counts)", "lowExcessSae": "the smallest excess of serious adverse event share over the comparator's (it can be negative)"}


def q(v):
    v = Fr(v)
    return f"({v.numerator}/{v.denominator})"


def lean_cond(n, a):
    if n.startswith("!"):
        return f"!({lean_cond(n[1:], a)})"
    args = [json.dumps(x) if not any(c.isdigit() for c in x) else q(x) for x in a]
    return f"ArmRecord.{n} " + " ".join(args) + " a" if args else f"ArmRecord.{n} a"


def en_cond(n, a):
    if n.startswith("!"):
        return "NOT (" + en_cond(n[1:], a) + ")"
    if n in ("saeAtMost", "compSaeAtMost"):
        return EN[n].format(f"{float(Fr(a[0]) * 100):g}")
    if n == "saeNoWorseThan":
        return EN[n].format(f"{float(Fr(a[0]) * 100):g}")
    if n == "aeAtMost":
        return EN[n].format(a[0], f"{float(Fr(a[1]) * 100):g}")
    return EN[n].format(*a)


def P(conds):
    return "(fun a => " + (" && ".join(f"({lean_cond(n, a)})" for n, a in conds) if conds else "true") + ")"


def step_text(st):
    """(Lean requirement over `prev`, English) for one step; `answer` is the model's answer."""
    kind = st[0]
    if kind == "set":
        return (f"setMeets prev {P(st[1])} answer = true",
                "Keep exactly the records of the previous list that meet: " + "; and ".join(en_cond(n, a) for n, a in st[1]) + ".")
    if kind == "top":
        return (f"topKMeets prev ArmRecord.{st[2]} {st[1]} answer = true",
                f"Keep exactly the {st[1]} records of the previous list with {SCORE_EN[st[2]]}.")
    conds = st[1]
    en = (f"Pick the record of the previous list with {SCORE_EN[st[2]]}"
          + (", among those that meet: " + "; and ".join(en_cond(n, a) for n, a in conds) if conds else "")
          + ". If none qualifies, abstain.")
    return (f"pickBestId prev {P(conds)} ArmRecord.{st[2]} answer = true   (abstaining: abstainRight prev {P(conds)} = true)", en)


def holds(n, a, r, pool):
    if n.startswith("!"):
        return not holds(n[1:], a, r, pool)
    return PRED[n][0](r, [Fr(x) if any(c.isdigit() for c in x) else x for x in a], pool)


def passes(conds, r, pool):
    return all(holds(n, a, r, pool) for n, a in conds)


def run_step(st, prev):
    """The reference answer of a step on a list of records: a list of records, or (pick ids | None)."""
    kind = st[0]
    if kind == "set":
        return [r for r in prev if passes(st[1], r, prev)]
    if kind == "top":
        return sorted(prev, key=lambda r: -SCORE[st[2]](r))[:st[1]]
    ok = [r for r in prev if passes(st[1], r, prev)]
    if not ok:
        return None
    best = max(SCORE[st[2]](r) for r in ok)
    return [rid(r) for r in ok if SCORE[st[2]](r) == best]


def reference(steps, pool):
    """Every step's reference answer, or None if a top-k step has a tie at its boundary."""
    prev, out = pool, []
    for st in steps:
        if st[0] == "top":
            sc = sorted((SCORE[st[2]](r) for r in prev), reverse=True)
            if len(sc) > st[1] and sc[st[1] - 1] == sc[st[1]]:
                return None
        res = run_step(st, prev)
        if st[0] == "pick":
            out.append({"abstain": True} if res is None else {"pick_any_of": sorted(res)})
        else:
            out.append({"keep": [rid(r) for r in res]})
            prev = res
    return out


def records(A):
    return [r for r in A if r["family"] == FAM and r["comparator_type"] == "PLACEBO_COMPARATOR"
            and r["sae_counts"] and r["comparator_sae_counts"]]


def conflict_pool(T, c, rng, conds, size=50):
    """A pool of `size` whose right answer has exactly c working drugs above it that break a condition."""
    W = [r for r in T if works(r)]
    ok = [r for r in W if passes(conds, r, T)]
    for _ in range(200 if ok else 0):
        a = rng.choice(ok)
        above = [r for r in W if r["improvement"] > a["improvement"] and not passes(conds, r, T)]
        if len(above) < c:
            continue
        below = [r for r in T if r["improvement"] < a["improvement"] and rid(r) != rid(a)]
        if len(below) < size - 1 - c:
            continue
        pool = [a] + rng.sample(above, c) + rng.sample(below, size - 1 - c)
        rng.shuffle(pool)
        return pool, rid(a)
    return None, None


def tasks(arms, out, which, run_file=None):
    A = [json.loads(l) for l in open(arms)]
    T = records(A)
    rng = random.Random(SEEDS[which])
    avoid, seen = set(), set()
    if run_file:   # the pilot avoids every run task, and every record that anchors a run conflict task
        R = json.loads(Path(run_file).read_text())["tasks"]
        avoid = {x["key"] for x in R} | {x["anchor"] for x in R if x.get("anchor")}
    X = []
    for axis, levels in LEVELS[which].items():
        for lv in levels:
            k, tries = 0, 0
            while k < PER_LEVEL[which] and tries < 5000:
                tries += 1
                anchor, p = None, draw_params(rng)
                if axis == "records":
                    pool = T if lv >= len(T) else rng.sample(T, lv)
                    steps = [("pick", base(p), "bigger")]
                elif axis == "conflict":
                    pool, anchor = conflict_pool(T, lv, rng, base(p))
                    if pool is None or anchor in avoid:
                        continue
                    steps = [("pick", base(p), "bigger")]
                else:
                    pool = rng.sample(T, 40)
                    steps = [chain(p)[i] for i in CHAIN_STEPS[lv]]
                ref = reference(steps, pool)
                if ref is None:
                    continue
                if axis == "chain" and lv > 1 and any(r.get("keep") == [] for r in ref):
                    continue          # a chain that empties early tests nothing after that step
                # identity of a task: its records and its cut-offs; the pilot never repeats a run task
                key = json.dumps([sorted(rid(r) for r in pool), p, axis, lv], sort_keys=True)
                if key in avoid or key in seen:
                    continue
                seen.add(key)
                X.append({"id": f"{axis}-{lv}-{k:02d}", "axis": axis, "level": lv, "pool": [rid(r) for r in pool],
                          "params": p, "steps": [list(s) for s in steps], "reference": ref, "key": key,
                          **({"anchor": anchor} if anchor else {})})
                k += 1
    Path(out).write_text(json.dumps({"seed": SEEDS[which], "which": which, "tasks": X,
                                     "arms": {rid(r): r for r in T}}, indent=1, default=str))
    import collections
    print(len(X), "tasks", dict(collections.Counter((x["axis"], x["level"]) for x in X)))


def lean_prev(D, ids):
    return "[" + ", ".join(lean_arm(D["arms"][i]) for i in ids) + "]"


def step_check(st, prev_name, ans):
    """The Lean theorem body that an answer to a step meets the step."""
    kind = st[0]
    if kind == "set":
        return f"setMeets {prev_name} {P(st[1])} {json.dumps(ans)} = true"
    if kind == "top":
        return f"topKMeets {prev_name} ArmRecord.{st[2]} {st[1]} {json.dumps(ans)} = true"
    if ans is None:
        return f"abstainRight {prev_name} {P(st[1])} = true"
    return f"pickBestId {prev_name} {P(st[1])} ArmRecord.{st[2]} {json.dumps(ans)} = true"


def lean(tasks_file, out):
    D = json.loads(Path(tasks_file).read_text())
    L, n = ["import Lewis2026", "open Organum", "", "namespace Organum.Fig2bScale", ""], 0
    for x in D["tasks"]:
        nm = x["id"].replace("-", "_")
        prev = x["pool"]
        for j, (st, ref) in enumerate(zip(x["steps"], x["reference"])):
            L.append(f"def p_{nm}_{j} : List ArmRecord := {lean_prev(D, prev)}")
            ans = ref["keep"] if "keep" in ref else (None if "abstain" in ref else ref["pick_any_of"][0])
            L.append(f"theorem r_{nm}_{j} : {step_check(st, f'p_{nm}_{j}', ans)} := by decide +kernel")
            n += 1
            if "keep" in ref:
                prev = ref["keep"]
        L.append("")
    L.append("end Organum.Fig2bScale")
    Path(out).write_text("\n".join(L))
    print(n, "step checks")


def judge(x, final):
    ref = x["reference"][-1]
    if final is None or final.get("abstain"):
        return {"accepted": False, "right": "abstain" in ref}
    ok = final.get("pick") in ref.get("pick_any_of", [])
    return {"accepted": True, "right": ok}


def score(tasks_file, out, *arm_files):
    import math
    D = json.loads(Path(tasks_file).read_text())
    res = {}
    for spec in arm_files:
        arm, f = spec.split("=", 1)
        act = json.loads(Path(f).read_text())
        cells = {}
        for x in D["tasks"]:
            if x["id"] not in act:
                continue
            j = judge(x, act[x["id"]].get("final"))
            c = cells.setdefault(f"{x['axis']}={x['level']}", {"tasks": 0, "right": 0, "accepted": 0, "accepted_wrong": 0,
                                                               "abstained": 0, "abstained_wrongly": 0})
            c["tasks"] += 1
            c["right"] += j["right"]
            c["accepted"] += j["accepted"]
            c["accepted_wrong"] += j["accepted"] and not j["right"]
            c["abstained"] += not j["accepted"]
            c["abstained_wrongly"] += (not j["accepted"]) and not j["right"]
        for c in cells.values():
            c["errors_among_accepted"] = round(c["accepted_wrong"] / c["accepted"], 3) if c["accepted"] else None
        res[arm] = cells
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    {"tasks": tasks, "lean": lean, "score": score}[sys.argv[1]](*sys.argv[2:])
