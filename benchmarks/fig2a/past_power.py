"""Power and rule-out sizes for the past-trials 2(a) test (runs/fig2a-past/DESIGN-draft.md). No candidate
test trial is scored: prediction spreads are taken from the locked 185 (already seen), as proxies.

    python past_power.py OUT.json
"""
import json, sys
from pathlib import Path
import numpy as np
import calib_power as C

RUNS = Path(__file__).resolve().parent.parent / "runs"


def main(out):
    ids = list(json.loads((RUNS / "fig2a-retest/shrunk_preds.json").read_text()))
    rows = {r["nct"]: r for r in map(json.loads, open(Path(C.HERE) / "rows.jsonl"))}
    y = np.array([float(rows[i]["excludes_null"]) for i in ids])
    pb = np.array([json.loads((RUNS / "fig2a/base.json").read_text())[i]["p"] for i in ids])
    spreads = {"shrunk": np.array([json.loads((RUNS / "fig2a-retest/shrunk_preds.json").read_text())[i]["p"] for i in ids])}
    S = json.loads((RUNS / "fig2a/stated/stated.json").read_text())
    spreads["stated (Opus 5.5 answers as proxy)"] = np.array([S[i]["p"] if S[i]["p"] is not None else 0.5 for i in ids])
    rng = np.random.default_rng(20261223)
    R = {"sims": 2000}
    for name, ns in [("shrunk", [2000, 5079]), ("stated (Opus 5.5 answers as proxy)", [150, 300, 460])]:
        ps = spreads[name]; d = {}
        for n in ns:
            lo, hi, gl, gh, pw_emp, pw_s37 = [], [], [], [], 0, 0
            for _ in range(R["sims"]):
                p = ps[rng.integers(0, len(ps), n)]; yy = (rng.random(n) < p).astype(float)
                r = C.recal(p, yy)
                if r: lo.append(r[1] - 1.96 * r[2]); hi.append(r[1] + 1.96 * r[2])
                gap = yy.mean() - p.mean(); se = np.sqrt(np.sum(p * (1 - p))) / n
                gl.append(gap - 1.96 * se); gh.append(gap + 1.96 * se)
                k = rng.integers(0, len(ids), n); r = C.recal(pb[k], y[k]); pw_emp += (r is None) or r[3] < 0.05
                t = 1 / (1 + np.exp(-(0.7 * C.logit(p)))); r = C.recal(p, (rng.random(n) < t).astype(float)); pw_s37 += (r is None) or r[3] < 0.05
            d[n] = {"if_calibrated_median_slope_ci95": [round(float(np.median(lo)), 2), round(float(np.median(hi)), 2)],
                    "if_calibrated_median_gap_ci95": [round(float(np.median(gl)), 3), round(float(np.median(gh)), 3)],
                    "power_vs_locked_base_rate_miscalibration": round(pw_emp / R["sims"], 3),
                    "power_vs_slope_0.7": round(pw_s37 / R["sims"], 3)}
        R[name] = d
    Path(out).write_text(json.dumps(R, indent=1)); print(json.dumps(R, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
