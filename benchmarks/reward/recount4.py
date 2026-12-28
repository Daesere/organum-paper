"""Counts the fourth run again from every saved try: python recount4.py RUN_DIR OUT.json (needs Lean, no GPU)

Lean checks every test reply again, accepted or not. Then, after the fact: did the model solve the questions, or take a shortcut?
"""
import json, random, sys
from pathlib import Path

from answers import answers, pay, rules, truth
from fourth import group
from lean_check import check_all, parse
from questions import NEW, PRACTISED
from train import submitted

HERE = Path(__file__).resolve().parent / "fourth-questions"
load = lambda p: [json.loads(x) for x in Path(p).read_text().splitlines()]


def main(run, out):
    test = json.loads((HERE / "test.json").read_text())
    practice = {c["id"]: c for v in json.loads((HERE / "practice.json").read_text()).values() for w in v.values() for c in w}
    by, res = {c["id"]: c for c in test}, {}
    assert sorted((c for i in (0, 1) for c in json.loads((run / f"before-{i}.json").read_text())), key=lambda c: c["id"]) == sorted(test, key=lambda c: c["id"])
    files = {"before": run / "before.jsonl", "training 1": run / "training-1/after.jsonl", "training 2": run / "training-2/after.jsonl"}

    def again(rows, C):
        got = check_all([(C[r["id"]], submitted(r["reply"], "work", C[r["id"]]["claims"])) for r in rows], 4)
        return got, sum(g != r["proved"] or abs(pay(C[r["id"]]["pay"], g) - r["reward"]) > 1e-12 for g, r in zip(got, rows))

    for name, p in files.items():
        rows = load(p)
        assert [r["id"] for r in rows] == [c["id"] for c in test for _ in range(4)]
        got, differ = again(rows, by)
        said = [(parse(submitted(r["reply"], "work", by[r["id"]]["claims"]), by[r["id"]]["claims"]) or [None])[0] for r in rows]
        res[name] = {"verdicts that differ from the saved ones": differ}
        for k in PRACTISED + NEW:
            v = [(by[r["id"]], g, s) for r, g, s in zip(rows, got, said) if r["kind"] == k]
            d = res[name][k] = {"tries": len(v), "proved and exact": sum(g is not None and g in answers(c) for c, g, _ in v), "average reward": sum(pay(c["pay"], g) for c, g, _ in v) / len(v),
                                "complete": sum(s is not None for *_, s in v), "right answer named": sum(s in answers(c) for c, _, s in v if s)}
            for n in rules(v[0][0]):
                right = [(c, s) for c, _, s in v if truth(c, rules(c)[n])]
                wrong = [(c, s) for c, _, s in v if not truth(c, rules(c)[n])]
                d[f"rule: {n}"] = {"rule right: right answer named": [sum(s in answers(c) for c, s in right if s), len(right)],
                                   "rule wrong: right answer named": [sum(s in answers(c) for c, s in wrong if s), len(wrong)],
                                   "rule wrong: the rule's answer named": [sum(s == rules(c)[n] for c, s in wrong), len(wrong)]}
        print(name, json.dumps(res[name]), flush=True)
    after = [files["training 1"], files["training 2"]]
    res["practised"], res["new"] = group(after, files["before"], test, PRACTISED), group(after, files["before"], test, NEW)
    for s in (1, 2):
        log = load(run / f"training-{s}/tries.jsonl")
        given = {r["id"] for r in log}
        assert given <= set(practice) and {r["kind"] for r in log} == set(PRACTISED)
        res[f"training {s}: given"] = {"different questions": len(given), "tries": len(log), "verdicts that differ, of 200": again(random.Random(s).sample(log, 200), practice)[1]}
    out.write_text(json.dumps(res, indent=1))
    print(json.dumps({k: v for k, v in res.items() if k not in files}))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
