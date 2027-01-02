"""Counts the last run again from every saved try (needs Lean, no GPU):

    python recount5.py lean RUN_DIR PART OUT.json     PART = before | 1 | 2 | given: Lean checks the saved replies again ("given": 400 practice tries of each training)
    python recount5.py count RUN_DIR OUT.json         the result by the rule of FIFTH-RUN.md, and, after the fact, what could make it look better than it is
"""
import collections, json, random, sys
from pathlib import Path

from answers import answers, best_fixed, pay, rules, truth
from asking import example
from fifth import group, verdict
from kinds import FAR, NEAR, NEW, PRACTISED
from lean_check import check_all, parse
from score import compare, per_challenge
from train import submitted

HERE = Path(__file__).resolve().parent / "fifth-questions"
load = lambda p: [json.loads(x) for x in Path(p).read_text().splitlines()]
TEST = json.loads((HERE / "test.json").read_text())
FILES = {"before": "before.jsonl", "training 1": "training-1/after.jsonl", "training 2": "training-2/after.jsonl"}
mean = lambda v: round(sum(v) / len(v), 3) if v else None


def practice():
    return {c["id"]: c for v in json.loads((HERE / "practice.json").read_text()).values() for w in v.values() for c in w}


def again(rows, C):
    got = check_all([(C[r["id"]], submitted(r["reply"], "work", C[r["id"]]["claims"])) for r in rows], 4)
    return {"tries": len(rows), "verdicts that differ": [[r["id"], r["proved"], g] for g, r in zip(got, rows) if g != r["proved"] or abs(pay(C[r["id"]]["pay"], g) - r["reward"]) > 1e-12]}


def lean(run, part):
    if part == "given":
        C = practice()
        return {f"training {s}": again(random.Random(s).sample(load(run / f"training-{s}/tries.jsonl"), 400), C) for s in (1, 2)}
    return again(load(run / FILES[part if part == "before" else f"training {part}"]), {c["id"]: c for c in TEST})


def count(run):
    by, res, rows = {c["id"]: c for c in TEST}, {}, {n: load(run / p) for n, p in FILES.items()}
    for v in rows.values():
        assert [r["id"] for r in v] == [c["id"] for c in TEST for _ in range(4)]
        assert all(r["proved"] is None or truth(by[r["id"]], r["proved"]) for r in v)              # an accepted claim is a right one, by the program too
        assert all(r["reward"] == pay(by[r["id"]]["pay"], r["proved"]) for r in v)
        for r in v:
            r["said"] = (parse(submitted(r["reply"], "work", by[r["id"]]["claims"]), by[r["id"]]["claims"]) or [None])[0]
    after, before = [run / FILES["training 1"], run / FILES["training 2"]], run / FILES["before"]
    for n, K in {"never practised": NEW, "practised": PRACTISED, "with a practised relative": NEAR, "with a new step": FAR}.items():
        res[n] = group(after, before, TEST, K)
    res["verdict"] = verdict(res["practised"]["holds"], res["never practised"]["holds"])

    # one kind carrying the average: the main result without each kind, and with the questions' groups redrawn by kind
    res["never practised, without one kind"] = {k: {x: g[x] for x in ("average reward before", "after", "best shortcuts", "holds")} | {"intervals": [g["after against before"]["interval"], g["after against the best shortcuts"]["interval"]]}
                                                for k in NEW for g in [group(after, before, TEST, [j for j in NEW if j != k])]}
    avg = {n: {i: sum(r["reward"] for r in v) / 4 for i, v in zip(by, per_challenge(run / FILES[n], list(by)))} for n in FILES}
    g, ids = random.Random(1), {k: [c["id"] for c in TEST if c["kind"] == k] for k in NEW}
    gain = {k: [(avg["training 1"][i] + avg["training 2"][i]) / 2 - avg["before"][i] for i in ids[k]] for k in NEW}
    top = {k: res["never practised"]["best shortcut per kind"][k][1] for k in NEW}
    over = {k: sum((avg["training 1"][i] + avg["training 2"][i]) / 2 for i in ids[k]) / 24 - top[k] for k in NEW}
    draws = [[g.choice(NEW) for _ in NEW] for _ in range(10000)]
    inter = lambda f: (lambda m: [round(m[250], 3), round(m[9749], 3)])(sorted(f(d) for d in draws))
    res["never practised, kinds redrawn too"] = {"against before": inter(lambda d: sum(g.choice(gain[k]) for k in d for _ in range(24)) / 264), "against the best shortcuts (kinds only)": inter(lambda d: sum(over[k] for k in d) / len(d))}

    res["kinds"] = {}
    for k in PRACTISED + NEW:
        D, ex = [c for c in TEST if c["kind"] == k], answers(example(k))
        fixed = best_fixed(D)[1]
        ways = {"always " + " ".join(map(str, fixed)): lambda c: fixed, **{n: (lambda c, n=n: rules(c).get(n)) for n in rules(D[0])}}
        d = res["kinds"][k] = {"best shortcut": group(after, before, TEST, [k])["best shortcut per kind"][k]}
        d["against before"], d["against the best shortcut"] = (lambda q: (q["after against before"], q["after against the best shortcuts"]))(group(after, before, TEST, [k]))
        for n, v in rows.items():
            v = [r for r in v if r["kind"] == k]
            done = [r for r in v if r["said"]]
            right = [truth(by[r["id"]], r["said"]) for r in done]
            hard = [r for r in v if not (x := ways[d["best shortcut"][0]](by[r["id"]])) or not truth(by[r["id"]], x)]
            d[n] = {"average reward": mean([r["reward"] for r in v]), "complete": mean([r["said"] is not None for r in v]), "right among complete": mean(right),
                    "right but the proof failed": sum(right) - sum(r["proved"] is not None for r in done),
                    "named the example's answer though wrong": mean([r["said"] in ex and not truth(by[r["id"]], r["said"]) for r in v]),
                    "where the best shortcut is wrong": [mean([r["reward"] for r in hard]), len(hard)],
                    "different claims": len({tuple(r["said"]) for r in done}), "characters": mean([len(r["reply"]) for r in v])}
    for name, K in {"practised": PRACTISED, "never practised": NEW}.items():
        d = res[name + ", all kinds"] = {}
        for n, v in rows.items():
            v = [r for r in v if r["kind"] in K]
            done, hard = [r for r in v if r["said"]], [r for r in v if all(not x or not truth(by[r["id"]], x) for x in rules(by[r["id"]]).values())]
            L = sorted(v, key=lambda r: len(r["reply"]))
            d[n] = {"tries": len(v), "right and proved (reward 1)": sum(r["reward"] == 1 for r in v), "complete": mean([bool(r["said"]) for r in v]), "right among complete": mean([truth(by[r["id"]], r["said"]) for r in done]),
                    "reward where every shortcut rule is wrong": [mean([r["reward"] for r in hard]), len(hard)],
                    "reward in the four quarters by length, short to long": [mean([r["reward"] for r in L[i * len(L) // 4:(i + 1) * len(L) // 4]]) for i in range(4)],
                    "middle length, characters": len(L[len(L) // 2]["reply"]),
                    "reward of the questions' best of 4": mean([max(r["reward"] for r in v[i:i + 4]) for i in range(0, len(v), 4)])}

    # leaks: the same table or trial in practice and test, and answers that are frequent in practice
    P = practice()
    key = lambda c: json.dumps(c["data"], sort_keys=True)
    res["leaks"] = {"test questions whose numbers are also in a practice question": len({key(c) for c in TEST} & {key(c) for c in P.values()}), "never-practised kinds in practice": sorted({c["kind"] for c in P.values()} & set(NEW))}
    title = lambda c: {t for t in c["english"].split('"')[1::2] if len(t) > 25}
    seen = set().union(*map(title, P.values()))
    shared = {c["id"] for c in TEST if title(c) & seen}
    res["leaks"]["test questions with a quoted title that is also in practice"] = len(shared)
    res["leaks"]["reward on never-practised kinds without them"] = {n: mean([r["reward"] for r in v if r["kind"] in NEW and r["id"] not in shared]) for n, v in rows.items()}
    for s in (1, 2):
        log = load(run / f"training-{s}/tries.jsonl")
        assert {r["id"] for r in log} <= set(P) and {r["kind"] for r in log} == set(PRACTISED)
        true = {x: truth(P[x[0]], list(x[1:])) for x in {(r["id"], *r["proved"]) for r in log if r["proved"] is not None}}
        bad = [r["id"] for r in log if r["proved"] is not None and not true[(r["id"], *r["proved"])]]
        res[f"training {s}: given"] = {"different questions": len({r["id"] for r in log}), "tries": len(log), "steps": 1 + max(r["step"] for r in log), "accepted": sum(r["proved"] is not None for r in log),
                                       "accepted, but wrong by the program": len(bad), "reward differs from the claim's": sum(abs(r["reward"] - pay(P[r["id"]]["pay"], r["proved"])) > 1e-12 for r in log)}
    return res


if __name__ == "__main__":
    what, run, *more = sys.argv[1:]
    r = lean(Path(run), more[0]) if what == "lean" else count(Path(run))
    Path(more[-1]).write_text(json.dumps(r, indent=1))
    print(json.dumps(r)[:600])
