"""Extra dev round (FIG2A-DEV2): compare predictor setups on pre-July-2026 trials only.

    python dev_setups.py rows.jsonl OUT.json

Rolling origin: for each half-year window from 2023-07 to 2026-06, predictors are fit on trials
posted before the window and scored (Brier) on the window. No test trial (posted 2026-07-01 or
later) is read. No model calls.
"""
import collections, json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from arms import features  # noqa: E402

WINDOWS = ["2023-07-01", "2024-01-01", "2024-07-01", "2025-01-01", "2025-07-01", "2026-01-01", "2026-07-01"]
ENROL = [0, 50, 100, 200, 500, 1000, 10 ** 9]


def ebin(r):
    n = r["enrolment"] or 0
    return next(i for i in range(len(ENROL) - 1) if n < ENROL[i + 1])


KEYS = {
    "all": lambda r: (),
    "phase": lambda r: (r["phase"],),
    "condition": lambda r: (r["condition"],),
    "phase+condition": lambda r: (r["phase"], r["condition"]),
    "phase+cond+interv (locked)": lambda r: (r["phase"], r["condition"], r["intervention"]),
    "phase+cond+masking": lambda r: (r["phase"], r["condition"], r["masking"]),
    "phase+masking+enrolment": lambda r: (r["phase"], r["masking"], ebin(r)),
    "cond+masking+enrolment": lambda r: (r["condition"], r["masking"], ebin(r)),
}


def table(E, key):
    t = collections.defaultdict(lambda: [0, 0])
    for r in E:
        c = t[key(r)]
        c[0] += r["excludes_null"]
        c[1] += 1
    return t


def rate(t, k, fallback):
    k1, n = t.get(k, (0, 0))
    return k1 / n if n else fallback


def shrink(E, chain, m):
    """Hierarchical shrinkage along a chain of keys from coarse to fine: each level's rate is
    (k + m * parent) / (n + m)."""
    tabs = [table(E, KEYS[c]) for c in chain]
    allp = sum(r["excludes_null"] for r in E) / len(E)

    def f(r):
        p = allp
        for c, t in zip(chain, tabs):
            k, n = t.get(KEYS[c](r), (0, 0))
            p = (k + m * p) / (n + m)
        return p
    return f


def backoff(E, chain, nmin):
    """Finest level with at least nmin similar trials; else coarser."""
    tabs = [table(E, KEYS[c]) for c in chain]
    allp = sum(r["excludes_null"] for r in E) / len(E)

    def f(r):
        p = allp
        for c, t in zip(chain, tabs):
            k, n = t.get(KEYS[c](r), (0, 0))
            if n >= nmin:
                p = k / n
        return p
    return f


def predictors(E):
    allp = sum(r["excludes_null"] for r in E) / len(E)
    P = {}
    for name, key in KEYS.items():
        t = table(E, key)
        P["rate: " + name] = (lambda t, key: lambda r: rate(t, key(r), allp))(t, key)
    fine = ["phase", "phase+condition", "phase+cond+interv (locked)"]
    for m in (5, 20, 50):
        P[f"shrink m={m}: phase>cond>interv"] = shrink(E, fine, m)
    P["shrink m=20: phase>cond>masking"] = shrink(E, ["phase", "phase+condition", "phase+cond+masking"], 20)
    P["backoff n>=30: phase>cond>interv"] = backoff(E, fine, 30)
    from sklearn.feature_extraction import DictVectorizer
    from sklearn.linear_model import LogisticRegression
    v = DictVectorizer()
    mdl = LogisticRegression(alpha=1.0, max_iter=5000).fit(v.fit_transform([features(r) for r in E]),
                                                            [int(r["excludes_null"]) for r in E])
    P["registry regression (as locked)"] = lambda r: float(mdl.predict_proba(v.transform([features(r)]))[0, 1])
    return P


def main(rows, out):
    R = [json.loads(l) for l in open(rows)]
    R = [r for r in R if r["results_posted"] < "2026-07-01"]
    per = collections.defaultdict(list)
    windows = []
    for a, b in zip(WINDOWS, WINDOWS[1:]):
        E = [r for r in R if r["results_posted"] < a]
        W = [r for r in R if a <= r["results_posted"] < b]
        P = predictors(E)
        windows.append({"from": a, "to": b, "fit": len(E), "scored": len(W)})
        for name, f in P.items():
            per[name] += [(f(r) - r["excludes_null"]) ** 2 for r in W]
    ref = per["rate: phase+cond+interv (locked)"]
    res = {"windows": windows, "setups": {}}
    import random
    rng = random.Random(20261222)
    for name, b in per.items():
        d = [x - y for x, y in zip(b, ref)]
        boot = sorted(sum(d[rng.randrange(len(d))] for _ in d) / len(d) for _ in range(2000))
        res["setups"][name] = {"brier": sum(b) / len(b), "minus_locked": sum(d) / len(d),
                               "ci95": [boot[49], boot[1949]]}
    Path(out).write_text(json.dumps(res, indent=1))
    for name, v in sorted(res["setups"].items(), key=lambda x: x[1]["brier"]):
        print(f'{v["brier"]:.4f}  {v["minus_locked"]:+.4f} [{v["ci95"][0]:+.4f},{v["ci95"][1]:+.4f}]  {name}')
    print(windows)


if __name__ == "__main__":
    main(*sys.argv[1:3])
