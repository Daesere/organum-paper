"""Counts the third run again from every saved try: python recount.py RUN_DIR OUT.json (needs Lean, no GPU)

Lean checks every reply again, accepted or not, from the reply's own text and our copy of the challenge. Nothing is taken from the
saved verdicts; they are only compared with the new ones. The right answer is worked out here a second time, by trying each weight.
"""
import json, random, sys
from pathlib import Path

from lean_check import check_all, reward
from score import compare
from solve import best_constant, change
from train import submitted

HERE = Path(__file__).resolve().parent / "third-challenges"
load = lambda p: [json.loads(x) for x in Path(p).read_text().splitlines()]


def first_weight(c):
    (side, serious), (side2, serious2) = (a[:2] for a in c["arms"])
    return next(w for w in range(10**6) if 10 * side + w * serious <= 10 * side2 + w * serious2)


def main(run, out):
    test = json.loads((HERE / "test.json").read_text())
    levels = {c["id"]: c for v in json.loads((HERE / "levels.json").read_text()).values() for c in v}
    practice = {c["id"]: c for c in json.loads((HERE / "practice.json").read_text())}
    by, ids = {c["id"]: c for c in test}, [c["id"] for c in test]
    assert all(first_weight(c) == change(c) for c in test) and sorted(json.loads((run / "before-0.json").read_text()) + json.loads((run / "before-1.json").read_text()), key=lambda c: c["id"]) == test
    res, means = {}, {}

    def again(rows, C, style="work"):
        got = check_all([(C[r["id"]], submitted(r["reply"], style)) for r in rows], 4)
        return got, sum(g != r["proved"] or abs(reward(g) ** 4 - r["reward"]) > 1e-12 for g, r in zip(got, rows))

    for name, p in {"before": run / "before.jsonl", "training 1": run / "training-1/after.jsonl", "training 2": run / "training-2/after.jsonl"}.items():
        rows = load(p)
        assert [r["id"] for r in rows] == [i for i in ids for _ in range(4)]
        got, differ = again(rows, by)
        exact = [g == [change(by[r["id"]]) - 1, change(by[r["id"]])] for g, r in zip(got, rows)]
        pays = [reward(g) ** 4 for g in got]
        means[name] = [sum(pays[i:i + 4]) / 4 for i in range(0, len(pays), 4)]
        res[name] = {"tries": len(rows), "accepted": sum(g is not None for g in got), "exact": sum(exact), "average reward": sum(pays) / len(pays),
                     "verdicts that differ from the saved ones": differ, "exact in all 4 tries": sum(all(exact[i:i + 4]) for i in range(0, len(exact), 4)),
                     "never exact": sum(not any(exact[i:i + 4]) for i in range(0, len(exact), 4)), "exact, per challenge": [sum(exact[i:i + 4]) for i in range(0, len(exact), 4)]}
        print(name, {k: v for k, v in res[name].items() if k[-9:] != "challenge"}, flush=True)
    best, lo, hi = best_constant(test, 4)
    fixed = [((lo + 1) / hi) ** 4 if lo < change(c) <= hi else 0.0 for c in test]
    after = [means["training 1"], means["training 2"]]
    res["best fixed answer"] = [f"Between {lo} {hi}", best]
    res["after against before"], res["after against the best fixed answer"] = compare(after, means["before"]), compare(after, fixed)

    numbers = lambda c: tuple(tuple(a[:2]) for a in c["arms"])
    parts = {"the four numbers": numbers, "the two differences": lambda c: (c["arms"][0][0] - c["arms"][1][0], c["arms"][1][1] - c["arms"][0][1]), "the answer": change}
    for s in (1, 2):
        log = load(run / f"training-{s}/tries.jsonl")
        given = {r["id"] for r in log}
        assert given <= set(levels) and not given & set(ids)
        n = res[f"training {s}"]["exact, per challenge"]
        new = {"different challenges given": len(given)}
        for name, f in parts.items():
            for where, C in (("given in this training", [levels[i] for i in given]), ("in all 3,000 practice challenges", levels.values())):
                old = {f(c) for c in C}
                k = [i for i, c in enumerate(test) if f(c) not in old]
                new[f"{name} not {where}"] = {"challenges": len(k), "exact": sum(n[i] for i in k), "tries": 4 * len(k)}
        k = [i for i, c in enumerate(test) if 10 * parts["the two differences"](c)[0] % parts["the two differences"](c)[1]]
        new["the division has a remainder"] = {"challenges": len(k), "exact": sum(n[i] for i in k), "tries": 4 * len(k)}
        res[f"new to training {s}"] = new
        some = random.Random(s).sample(log, 300)
        res[f"training {s}: 300 practice tries, verdicts that differ"] = again(some, levels)[1]
    for style in ("work", "worked", "started"):
        rows = load(run / f"asked-{style}.jsonl")
        got, differ = again(rows, practice, style)
        res[f"asked {style}"] = {"tries": len(rows), "exact": sum(g == [change(practice[r["id"]]) - 1, change(practice[r["id"]])] for g, r in zip(got, rows)), "verdicts that differ": differ,
                                 "average reward": sum(reward(g) ** 4 for g in got) / len(got)}
    out.write_text(json.dumps(res, indent=1))
    print(json.dumps({k: v for k, v in res.items() if k not in means}, indent=1))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
