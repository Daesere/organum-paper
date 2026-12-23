"""Fig. 2(a) calibration, post hoc (asked after the locked run; the lock fixed only Brier and the
5-bin reliability table). From saved predictions; no model calls.

    python calibration.py ROWS CUTOFF BASE.json REG.json STATED.json OUT.json

Per arm: mean prediction vs observed rate (calibration in the large) with a 95% Wilson interval;
5 equal-mass bins with counts and Wilson intervals; the Murphy decomposition over those bins
(Brier ~ reliability - resolution + uncertainty; reliability = calibration error, resolution =
sharpness that helps); Spiegelhalter's Z test of calibration; 95% bootstrap intervals (2,000,
seeded) for the reliability term and for each arm's reliability minus Organum's.
"""
import json, math, random, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from arms import load  # noqa: E402


def wilson(k, n, z=1.96):
    if n == 0:
        return [0, 1]
    p = k / n
    c = (p + z * z / (2 * n)) / (1 + z * z / n)
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return [c - h, c + h]


def bins(ps, ys, k=5):
    order = sorted(range(len(ps)), key=lambda i: ps[i])
    return [order[j * len(ps) // k:(j + 1) * len(ps) // k] for j in range(k)]


def murphy(ps, ys):
    n, ybar = len(ps), sum(ys) / len(ys)
    rel = res = 0.0
    for idx in bins(ps, ys):
        m, o = sum(ps[i] for i in idx) / len(idx), sum(ys[i] for i in idx) / len(idx)
        rel += len(idx) * (m - o) ** 2
        res += len(idx) * (o - ybar) ** 2
    return rel / n, res / n, ybar * (1 - ybar)


def spiegelhalter(ps, ys):
    num = sum((y - p) * (1 - 2 * p) for p, y in zip(ps, ys))
    den = math.sqrt(sum((1 - 2 * p) ** 2 * p * (1 - p) for p in ps))
    z = num / den if den else 0.0
    return z, math.erfc(abs(z) / math.sqrt(2))


def report(ps, ys):
    rel, res, unc = murphy(ps, ys)
    z, pz = spiegelhalter(ps, ys)
    return {"n": len(ps), "mean_prediction": sum(ps) / len(ps), "observed": sum(ys) / len(ys),
            "observed_ci95": wilson(sum(ys), len(ys)),
            "brier": sum((p - y) ** 2 for p, y in zip(ps, ys)) / len(ps),
            "reliability": rel, "resolution": res, "uncertainty": unc,
            "spiegelhalter_z": z, "spiegelhalter_p": pz,
            "bins": [{"n": len(i), "mean_p": sum(ps[j] for j in i) / len(i),
                      "observed": sum(ys[j] for j in i) / len(i),
                      "ci95": wilson(sum(ys[j] for j in i), len(i))} for i in bins(ps, ys)]}


def main(rows, cutoff, base, reg, stated, out):
    E, T = load(rows, cutoff)
    A = {"organum": json.loads(Path(base).read_text()), "registry": json.loads(Path(reg).read_text()),
         "stated": json.loads(Path(stated).read_text())}
    ys = [int(t["excludes_null"]) for t in T]
    P = {a: [(v[t["nct"]]["p"] if v[t["nct"]]["p"] is not None else .5) for t in T] for a, v in A.items()}
    res = {"post_hoc": True, "arms": {a: report(P[a], ys) for a in P}}
    rec = [A["stated"][t["nct"]].get("recognised") for t in T]
    for key, val in (("recognised", True), ("not_recognised", False)):
        idx = [i for i, r in enumerate(rec) if r is val]
        res["split_" + key] = {a: report([P[a][i] for i in idx], [ys[i] for i in idx]) for a in P}
    rng = random.Random(20261222)
    boots = {a: [] for a in P}
    for _ in range(2000):
        s = [rng.randrange(len(ys)) for _ in ys]
        for a in P:
            boots[a].append(murphy([P[a][i] for i in s], [ys[i] for i in s])[0])
    for a in P:
        b = sorted(boots[a])
        res["arms"][a]["reliability_ci95"] = [b[49], b[1949]]
        d = sorted(x - y for x, y in zip(boots[a], boots["organum"]))
        res["arms"][a]["reliability_minus_organum_ci95"] = [d[49], d[1949]]
    Path(out).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:7])
