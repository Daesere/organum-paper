"""Power of a calibration test for the fresh Fig. 2(a) test, at n = 45, 60 and 105. No model calls.

Two questions:
1. Power: how often each test flags miscalibration as large as the locked bare base rate showed on the
   185 locked test trials. That alternative is the real thing: test sets of size n are drawn (with
   replacement) from the locked rate's own 185 (prediction, outcome) pairs.
   A milder, parametric family is also run: predictions spread like the shrunk rate's on the 185, and
   the truth is expit(a + b * logit(p)) for slopes b below 1.
2. What a calibrated result would rule out: when the shrunk rate is in fact calibrated (outcomes drawn
   from its own predictions), the median 95% interval for the calibration slope and for the
   calibration-in-the-large gap (observed minus mean prediction) at each n.

Tests (two-sided, 5%): Spiegelhalter's z; Cox's recalibration test (likelihood ratio, intercept 0 and
slope 1 jointly, 2 df).

    python calib_power.py OUT.json
"""
import json, sys
from pathlib import Path
import numpy as np
from scipy import stats

HERE = Path(__file__).resolve().parent
RUNS = HERE.parent / "runs"
NS = [45, 60, 105]
SIMS = 4000
EPS = 0.005


def logit(p):
    p = np.clip(p, EPS, 1 - EPS); return np.log(p / (1 - p))


def spieg_p(p, y):
    p = np.clip(p, EPS, 1 - EPS)
    z = np.sum((y - p) * (1 - 2 * p)) / np.sqrt(np.sum((1 - 2 * p) ** 2 * p * (1 - p)))
    return 2 * stats.norm.sf(abs(z))


def recal(p, y):
    """logistic fit y ~ a + b*logit(p): (a, b, se_b, LR p-value of a=0,b=1). None if it doesn't converge."""
    x = logit(p); X = np.column_stack([np.ones_like(x), x]); w = np.zeros(2)
    for _ in range(50):
        m = 1 / (1 + np.exp(-X @ w)); H = X.T @ (X * (m * (1 - m))[:, None]) + 1e-9 * np.eye(2)
        step = np.linalg.solve(H, X.T @ (y - m)); w += step
        if np.max(np.abs(step)) < 1e-8:
            break
    else:
        return None
    if np.max(np.abs(w)) > 50:
        return None
    m = np.clip(1 / (1 + np.exp(-X @ w)), 1e-12, 1 - 1e-12); q = np.clip(1 / (1 + np.exp(-x)), 1e-12, 1 - 1e-12)
    ll1 = np.sum(y * np.log(m) + (1 - y) * np.log(1 - m)); ll0 = np.sum(y * np.log(q) + (1 - y) * np.log(1 - q))
    H = X.T @ (X * (m * (1 - m))[:, None]); se_b = np.sqrt(np.linalg.inv(H)[1, 1])
    return w[0], w[1], se_b, stats.chi2.sf(2 * (ll1 - ll0), 2)


def power(draw, rng):
    out = {}
    for n in NS:
        s = c = bad = 0
        for _ in range(SIMS):
            p, y = draw(n, rng)
            s += spieg_p(p, y) < 0.05
            r = recal(p, y)
            if r is None or len(set(y)) < 2:
                bad += 1; c += 1          # a fit that runs off to infinity: counted as flagged (it is badly off)
            else:
                c += r[3] < 0.05
        out[n] = {"spiegelhalter": round(s / SIMS, 3), "cox_recalibration": round(c / SIMS, 3), "fits_diverged": bad}
    return out


def main(out):
    ids = list(json.loads((RUNS / "fig2a-retest/shrunk_preds.json").read_text()))
    rows = {r["nct"]: r for r in map(json.loads, open(HERE / "rows.jsonl"))}
    base = json.loads((RUNS / "fig2a/base.json").read_text())
    shr = json.loads((RUNS / "fig2a-retest/shrunk_preds.json").read_text())
    y = np.array([float(rows[i]["excludes_null"]) for i in ids])
    pb = np.array([base[i]["p"] for i in ids]); ps = np.array([shr[i]["p"] for i in ids])
    rng = np.random.default_rng(20261223)
    R = {"n_locked": len(ids), "sims": SIMS, "ns": NS, "clip": EPS}
    a, b, se, pv = recal(pb, y)
    R["locked_base_rate_on_185"] = {"spiegelhalter_p": spieg_p(pb, y), "slope": b, "intercept": a, "cox_p": pv}
    a, b, se, pv = recal(ps, y)
    R["shrunk_on_185"] = {"spiegelhalter_p": spieg_p(ps, y), "slope": b, "slope_se": se, "intercept": a, "cox_p": pv}

    def emp(n, rng):
        k = rng.integers(0, len(ids), n); return pb[k], y[k]
    R["power_vs_locked_base_rate_miscalibration"] = power(emp, rng)

    fam = {}
    for slope in [0.15, 0.37, 0.5, 0.7]:
        def par(n, rng, slope=slope):
            p = ps[rng.integers(0, len(ids), n)]
            t = 1 / (1 + np.exp(-(slope * logit(p)))); return p, (rng.random(n) < t).astype(float)
        fam[str(slope)] = power(par, rng)
    for shift in [0.10, 0.15]:     # calibration-in-the-large: the truth is the prediction plus a shift
        def sh(n, rng, shift=shift):
            p = ps[rng.integers(0, len(ids), n)]
            return p, (rng.random(n) < np.clip(p + shift, 0, 1)).astype(float)
        fam[f"shift+{shift}"] = power(sh, rng)
    R["power_parametric_on_shrunk_spread"] = fam

    rule = {}
    for n in NS:
        lo, hi, gl, gh, sp = [], [], [], [], 0
        for _ in range(SIMS):
            p = ps[rng.integers(0, len(ids), n)]; yy = (rng.random(n) < p).astype(float)
            sp += spieg_p(p, yy) < 0.05
            r = recal(p, yy)
            if r is not None:
                lo.append(r[1] - 1.96 * r[2]); hi.append(r[1] + 1.96 * r[2])
            gap = yy.mean() - p.mean(); se = np.sqrt(np.sum(p * (1 - p))) / n
            gl.append(gap - 1.96 * se); gh.append(gap + 1.96 * se)
        rule[n] = {"false_alarm_spiegelhalter": round(sp / SIMS, 3),
                   "median_slope_ci95": [round(float(np.median(lo)), 2), round(float(np.median(hi)), 2)],
                   "median_gap_ci95": [round(float(np.median(gl)), 3), round(float(np.median(gh)), 3)]}
    R["if_calibrated_what_is_ruled_out"] = rule
    Path(out).write_text(json.dumps(R, indent=1, default=float))
    print(json.dumps(R, indent=1, default=float))


if __name__ == "__main__":
    main(*sys.argv[1:])
