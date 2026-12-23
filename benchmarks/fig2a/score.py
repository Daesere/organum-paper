"""Fig. 2(a) scores, no thresholds (as for Fig. 1): reported whatever they are.

    python score.py ROWS CUTOFF CAL_FROM BASE.json REG.json STATED.json OUT.json

Brier per arm over the test trials; for Organum against each baseline, the paired mean difference
with a sign-flip permutation p-value (two-sided, 10,000 seeded flips) and a 95% paired bootstrap
interval. A stated probability with no answer counts as 0.5 and is counted.
Secondary: Brier per arm split by whether the model says it recognises the trial. Reliability in 5
equal-mass bins per arm. Conformal (Organum arm): nonconformity 1 - p(y); calibration trials are
those posted in [CAL_FROM, CUTOFF), scored with base rates from trials posted before CAL_FROM;
the set for a test trial is every label whose score is within the ceil(0.9 (n+1))-th smallest
calibration score; coverage and the share of two-label sets are reported.
"""
import json, math, random, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from arms import base_rate, fields, load  # noqa: E402

SEED = 20261221


def brier(p, y):
    return (p - (1.0 if y else 0.0)) ** 2


def bins(ps, ys, k=5):
    order = sorted(range(len(ps)), key=lambda i: ps[i])
    out = []
    for j in range(k):
        idx = order[j * len(ps) // k:(j + 1) * len(ps) // k]
        if idx:
            out.append({"n": len(idx), "mean_p": sum(ps[i] for i in idx) / len(idx),
                        "observed": sum(ys[i] for i in idx) / len(idx)})
    return out


def paired(d):
    rng = random.Random(SEED)
    n, m = len(d), sum(d) / len(d)
    flips = sum(abs(sum(x if rng.random() < .5 else -x for x in d) / n) >= abs(m) - 1e-15 for _ in range(10000))
    boot = sorted(sum(d[rng.randrange(n)] for _ in range(n)) / n for _ in range(10000))
    return {"mean_difference": m, "permutation_p": (flips + 1) / 10001, "ci95": [boot[249], boot[9749]]}


def conformal(rows, cutoff, cal_from, test, preds):
    pre, rest = load(rows, cal_from)
    cal = [r for r in rest if r["results_posted"] < cutoff]
    s = sorted(1 - (p if r["excludes_null"] else 1 - p) for r in cal for p in [float(base_rate(pre, fields(r))[0])])
    k = math.ceil(0.9 * (len(s) + 1))
    q = s[min(k, len(s)) - 1]
    cov = two = 0
    for t in test:
        p = preds[t["nct"]]["p"]
        labels = {y for y in (True, False) if 1 - (p if y else 1 - p) <= q}
        cov += t["excludes_null"] in labels
        two += len(labels) == 2
    return {"calibration_trials": len(s), "k": k, "threshold": q, "coverage": cov / len(test),
            "two_label_share": two / len(test)}


def main(rows, cutoff, cal_from, base, reg, stated, out):
    E, T = load(rows, cutoff)
    arms = {"organum": json.loads(Path(base).read_text()), "registry": json.loads(Path(reg).read_text()),
            "stated": json.loads(Path(stated).read_text())}
    T = [t for t in T if all(t["nct"] in a for a in arms.values())]
    ys = [t["excludes_null"] for t in T]
    res = {"test_trials": len(T), "excluded_null_share": sum(ys) / len(ys),
           "stated_no_answer": sum(arms["stated"][t["nct"]]["p"] is None for t in T), "arms": {}}
    P = {a: [(v[t["nct"]]["p"] if v[t["nct"]]["p"] is not None else 0.5) for t in T] for a, v in arms.items()}
    B = {a: [brier(p, y) for p, y in zip(P[a], ys)] for a in P}
    for a in P:
        res["arms"][a] = {"brier": sum(B[a]) / len(T), "reliability": bins(P[a], ys)}
    for a in ("registry", "stated"):
        res["organum_minus_" + a] = paired([x - y for x, y in zip(B["organum"], B[a])])
    rec = [arms["stated"][t["nct"]].get("recognised") for t in T]
    res["by_recognised"] = {}
    for key, val in (("recognised", True), ("not_recognised", False), ("no_flag", None)):
        idx = [i for i, r in enumerate(rec) if r is val]
        if idx:
            res["by_recognised"][key] = {"n": len(idx), **{a: sum(B[a][i] for i in idx) / len(idx) for a in B}}
    res["conformal_organum"] = conformal(rows, cutoff, cal_from, T, arms["organum"])
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:8])
