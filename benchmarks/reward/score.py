"""Scores the real test once: python score.py OUT_DIR SCORE.json

Right = Lean accepts the answer. For each pair of models: the difference in percentage points, averaged over the three
trainings, with a 95% interval from redrawing the test questions 10,000 times. "Ahead" = higher in all three trainings,
and the interval above zero. The interval is about questions like these from the same records; the three trainings show
how much luck there is between trainings.
"""
import json, random, sys
from pathlib import Path

SEEDS, DRAWS = (1, 2, 3), 10000


def rows(p):
    return [json.loads(x) for x in Path(p).read_text().splitlines()]


def compare(a, b):
    """a, b: per training, a list with 1 or 0 per question (the same questions in the same order)."""
    n, k = len(a[0]), len(a)
    d = [100 * sum(x[i] - y[i] for x, y in zip(a, b)) / k for i in range(n)]
    g = random.Random(20261225)
    means = sorted(sum(g.choices(d, k=n)) / n for _ in range(DRAWS))
    each, lo, hi = [100 * (sum(x) - sum(y)) / n for x, y in zip(a, b)], means[int(.025 * DRAWS)], means[int(.975 * DRAWS) - 1]
    return {"difference": sum(d) / n, "interval": [lo, hi], "each training": each,
            "ahead": all(e > 0 for e in each) and lo > 0, "behind": all(e < 0 for e in each) and hi < 0}


def main(out):
    base = rows(out / "untrained.jsonl")
    ids = [r["id"] for r in base]
    right = {"untrained": [[int(r["right"]) for r in base]] * len(SEEDS)}
    for arm in ("lean", "judge"):
        tests = [rows(out / f"{arm}-{s}" / "test.jsonl") for s in SEEDS]
        assert all([r["id"] for r in t] == ids for t in tests)
        right[arm] = [[int(r["right"]) for r in t] for t in tests]
    res = {"right, percent, per training": {k: [100 * sum(x) / len(x) for x in v] for k, v in right.items()},
           "lean against untrained": compare(right["lean"], right["untrained"]),
           "judge against untrained": compare(right["judge"], right["untrained"]),
           "lean against judge": compare(right["lean"], right["judge"]), "rewards": {}}
    for arm in ("lean", "judge"):
        res["rewards"][arm] = []
        for s in SEEDS:
            log = rows(out / f"{arm}-{s}" / "answers.jsonl")
            wrong, ok = [r for r in log if not r["lean"]], [r for r in log if r["lean"]]
            fifth = max(r["step"] for r in log) // 5 + 1
            share = lambda part, key: 100 * sum(bool(r[key]) for r in part) / len(part) if part else None
            res["rewards"][arm].append({
                "wrong answers": len(wrong), "wrong answers rewarded": sum(bool(r["reward"]) for r in wrong),
                "right answers": len(ok), "right answers not rewarded": sum(not r["reward"] for r in ok),
                "by fifth of the training": [{"rewarded, percent": share(p, "reward"), "right, percent": share(p, "lean")}
                                             for i in range(5) for p in [[r for r in log if r["step"] // fifth == i]]]})
    return res


if __name__ == "__main__":
    if Path(sys.argv[2]).exists():
        sys.exit("already scored")
    r = main(Path(sys.argv[1]))
    Path(sys.argv[2]).write_text(json.dumps(r, indent=1))
    print(json.dumps(r, indent=1))
