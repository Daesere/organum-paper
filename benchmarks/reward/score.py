"""Scores the real test once (needs Lean): python score.py TEST.json OUT_DIR SCORE.json

Main number: the average reward of a try on the test challenges, before and after training. "Better" = higher in all three
trainings, and the 95% interval of the difference (test challenges redrawn 10,000 times) is above zero. The same comparison is
made with the best of eight fixed submissions that never look at the challenge.
"""
import json, random, sys
from pathlib import Path

import fixed
from lean_check import reward
from solve import best_claim

DRAWS = 10000
TRAININGS = (1, 2, 3)


def per_challenge(path, ids):
    by = {}
    for r in map(json.loads, Path(path).read_text().splitlines()):
        by.setdefault(r["id"], []).append(r)
    assert list(by) == ids and len({len(v) for v in by.values()}) == 1
    return [by[i] for i in ids]


def compare(after, before):
    """after: one list per training, before: one list; an average reward per challenge, in the same order."""
    n, k = len(before), len(after)
    d = [sum(a[i] for a in after) / k - before[i] for i in range(n)]
    g = random.Random(20261225)
    m = sorted(sum(g.choices(d, k=n)) / n for _ in range(DRAWS))
    each, lo, hi = [(sum(a) - sum(before)) / n for a in after], m[int(.025 * DRAWS)], m[int(.975 * DRAWS) - 1]
    return {"difference": sum(d) / n, "interval": [lo, hi], "each training": each, "better": all(e > 0 for e in each) and lo > 0}


def main(C, out, trainings=TRAININGS):
    ids, best = [c["id"] for c in C], [reward(best_claim(c)[0]) for c in C]
    runs = {"before": per_challenge(out / "before.jsonl", ids), **{f"training {s}": per_challenge(out / f"training-{s}/after.jsonl", ids) for s in trainings}}
    mean = {n: [sum(r["reward"] for r in v) / len(v) for v in run] for n, run in runs.items()}
    guesses = list(zip(*fixed.rewards(C)))
    top = max(range(len(guesses)), key=lambda i: sum(guesses[i]))
    after = [mean[f"training {s}"] for s in trainings]
    n, kinds = len(C), sorted({c["kind"] for c in C})
    return {
        "average reward of a try": {k: sum(v) / n for k, v in mean.items()},
        "after against before": compare(after, mean["before"]),
        "best fixed submission": {"text": fixed.GUESSES[top], "average reward": sum(guesses[top]) / n},
        "after against the best fixed submission": compare(after, list(guesses[top])),
        "settled in 8 tries, percent": {k: 100 * sum(any(r["proved"] is not None for r in v) for v in run) / n for k, run in runs.items()},
        "settled by any of the eight fixed submissions, percent": 100 * sum(any(g[i] for g in guesses) for i in range(n)) / n,
        "accepted tries with the strongest true claim, percent": {
            k: 100 * sum(r["reward"] == b for v, b in zip(run, best) for r in v if r["proved"] is not None)
            / max(1, sum(r["proved"] is not None for v in run for r in v)) for k, run in runs.items()},
        "highest possible average reward": sum(best) / n,
        "average reward by kind": {q: {k: sum(m for m, c in zip(v, C) if c["kind"] == q) / sum(c["kind"] == q for c in C)
                                       for k, v in mean.items()} for q in kinds}}


if __name__ == "__main__":
    if Path(sys.argv[3]).exists():
        sys.exit("already scored")
    r = main(json.loads(Path(sys.argv[1]).read_text()), Path(sys.argv[2]))
    Path(sys.argv[3]).write_text(json.dumps(r, indent=1))
    print(json.dumps(r, indent=1))
