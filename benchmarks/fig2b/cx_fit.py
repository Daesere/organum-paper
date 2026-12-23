"""Fig. 2(b) complexity test: the pre-registered analysis (design: complexity-design.md, lock: runs/fig2b-cx/LOCK.md).

    python cx_fit.py TASKS.json OUT.json MODEL prompt=DIR/actions.json selfcheck=DIR/actions.json gated=DIR/actions.json

Main analysis, for one model, pooled over kinds of task:
- alone (prompt-only) is right with p = (1 - e)^C_all, one slip rate e per model (geometric);
  the comparison curve is logistic in log C_all: p = 1 / (1 + exp(-(a - b log C_all)));
- two held-out tests: interpolation (fit on levels 100, 400, 1600; predict 200, 800, 3200)
  and extrapolation (fit on 100, 200, 400; predict 800, 1600, 3200), at the levels the model ran;
- a curve *predicts* if, over the six held-out levels of both tests together, at most one level's
  number right falls outside its 95% prediction interval (bootstrap of the fit, then binomial);
- a flat line (one right rate at every level) is fitted and tested the same way; a curve *passes*
  if it predicts AND its held-out log-likelihood, summed over both tests, beats the flat line's by
  at least MARGIN = 2; otherwise no relationship with complexity is shown;
- the staging rule needs the geometric or the logistic curve to pass; the primary curve of the two
  is the one with the higher held-out log-likelihood.
Reported always: right / accepted wrong / abstained per arm and level, net effect (gated minus
alone, gated minus self-check), the gated curve 1 - (1 - p)(1 - (1 - rho) p)^2 fitted for rho, the
peak C* where it predicts the largest net effect, and as secondary: the same fits on C_crit (+1)
and per kind.
"""
import json, math, sys
from pathlib import Path

import numpy as np
from scipy.optimize import minimize, minimize_scalar

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scale import judge  # noqa: E402

INTERP = ([100, 400, 1600], [200, 800, 3200])
EXTRAP = ([100, 200, 400], [800, 1600, 3200])
BOOT = 1000
RNG = np.random.default_rng(20261226)


def ll(p, y):
    p = np.clip(p, 1e-9, 1 - 1e-9)
    return float(np.sum(y * np.log(p) + (1 - y) * np.log(1 - p)))


def geo_fit(C, y):
    r = minimize_scalar(lambda t: -ll((1 - math.exp(t)) ** C, y), bounds=(-25, -0.01), method="bounded")
    return (math.exp(r.x),)


def geo_p(th, C):
    return (1 - th[0]) ** C


def logi_fit(C, y):
    r = minimize(lambda t: -ll(1 / (1 + np.exp(-(t[0] - t[1] * np.log(C)))), y), [5.0, 1.0], method="Nelder-Mead")
    return tuple(r.x)


def logi_p(th, C):
    return 1 / (1 + np.exp(-(th[0] - th[1] * np.log(C))))


def flat_fit(C, y):
    return (float(np.clip(y.mean(), 1e-6, 1 - 1e-6)),)


def flat_p(th, C):
    return np.full(len(C), th[0])


CURVES = {"geometric": (geo_fit, geo_p), "logistic": (logi_fit, logi_p), "flat": (flat_fit, flat_p)}
MARGIN = 2.0    # a curve must beat the flat line's held-out log-likelihood by this much


def held_out(C, y, lv, train, test, curve):
    fit, pr = CURVES[curve]
    tr = np.isin(lv, train)
    te_lv = [l for l in test if np.any(lv == l)]
    if tr.sum() == 0 or not te_lv:
        return None
    th = fit(C[tr], y[tr])
    idx = np.flatnonzero(tr)
    boots = [fit(C[s], y[s]) for s in (RNG.choice(idx, len(idx)) for _ in range(BOOT))]
    rows, inside, held_ll = [], 0, 0.0
    for l in te_lv:
        m = lv == l
        k, n = int(y[m].sum()), int(m.sum())
        sims = [RNG.binomial(1, np.clip(pr(b, C[m]), 0, 1)).sum() for b in boots]
        lo, hi = np.percentile(sims, [2.5, 97.5])
        ok = lo <= k <= hi
        inside += ok
        held_ll += ll(pr(th, C[m]), y[m])
        rows.append({"level": l, "right": k, "n": n, "predicted": round(float(np.mean(pr(th, C[m])) * n), 1),
                     "interval": [float(lo), float(hi)], "inside": bool(ok)})
    return {"fit": [float(t) for t in th], "levels": rows, "misses": len(te_lv) - inside, "heldout_ll": held_ll}


def fit_model(C, y, lv):
    out = {}
    for curve in CURVES:
        it, ex = held_out(C, y, lv, *INTERP, curve), held_out(C, y, lv, *EXTRAP, curve)
        misses = sum(t["misses"] for t in (it, ex) if t) if (it and ex) else None
        out[curve] = {"interpolation": it, "extrapolation": ex, "misses": misses,
                      "predicts": misses is not None and misses <= 1,
                      "heldout_ll": sum(t["heldout_ll"] for t in (it, ex) if t),
                      "all_levels_fit": [float(t) for t in CURVES[curve][0](C, y)]}
    for curve in ("geometric", "logistic"):
        out[curve]["beats_flat"] = out[curve]["heldout_ll"] >= out["flat"]["heldout_ll"] + MARGIN
        out[curve]["passes"] = out[curve]["predicts"] and out[curve]["beats_flat"]
    out["primary"] = max(("geometric", "logistic"), key=lambda c: out[c]["heldout_ll"])
    out["curve_passes"] = out["geometric"]["passes"] or out["logistic"]["passes"]
    return out


def main(tasks_file, out, model, *arm_files):
    D = json.loads(Path(tasks_file).read_text())
    lvs, per, arms = D["stages"][model]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    acts = {s.split("=", 1)[0]: json.loads(Path(s.split("=", 1)[1]).read_text()) for s in arm_files}
    J = {a: {x["id"]: judge(x, act[x["id"]].get("final")) for x in X if x["id"] in act} for a, act in acts.items()}
    res = {"model": model, "tasks": len(X), "table": {}, "net_effect": {}}
    for l in lvs:
        row = {}
        for a in J:
            v = [J[a][x["id"]] for x in X if x["level"] == l and x["id"] in J[a]]
            row[a] = {"n": len(v), "right": sum(j["right"] for j in v), "accepted_wrong": sum(j["accepted"] and not j["right"] for j in v),
                      "abstained": sum(not j["accepted"] for j in v), "abstained_wrongly": sum((not j["accepted"]) and not j["right"] for j in v)}
        res["table"][l] = row
        if "gated" in row and "prompt" in row and row["prompt"]["n"]:
            res["net_effect"][l] = {"gated_minus_alone": row["gated"]["right"] - row["prompt"]["right"],
                                    **({"gated_minus_selfcheck": row["gated"]["right"] - row["selfcheck"]["right"]} if "selfcheck" in row else {})}
    ids = [x["id"] for x in X if x["id"] in J.get("prompt", {})]
    by = {x["id"]: x for x in X}
    C = np.array([by[i]["c_all"] for i in ids], float)
    Cc = np.array([by[i]["c_crit"] + 1 for i in ids], float)
    lv = np.array([by[i]["level"] for i in ids])
    y = np.array([J["prompt"][i]["right"] for i in ids], float)
    res["alone"] = fit_model(C, y, lv)
    res["secondary_c_crit"] = fit_model(Cc, y, lv)
    res["per_kind"] = {}
    for k in D["kinds"]:
        m = np.array([by[i]["kind"] == k for i in ids])
        if m.sum():
            res["per_kind"][k] = {"n": int(m.sum()), "right": int(y[m].sum()), "e_geometric": geo_fit(C[m], y[m])[0]}
    if "gated" in J:   # gated: 1 - (1 - p)(1 - (1 - rho) p)^2 with p from the alone fit
        e = res["alone"]["geometric"]["all_levels_fit"][0]
        g_ids = [i for i in ids if i in J["gated"]]
        p = (1 - e) ** np.array([by[i]["c_all"] for i in g_ids], float)
        yg = np.array([J["gated"][i]["right"] for i in g_ids], float)
        r = minimize_scalar(lambda rho: -ll(1 - (1 - p) * (1 - (1 - rho) * p) ** 2, yg), bounds=(0, 1), method="bounded")
        rho = float(r.x)
        grid = np.exp(np.linspace(math.log(10), math.log(1e6), 4000))
        pa = (1 - e) ** grid
        gain = 1 - (1 - pa) * (1 - (1 - rho) * pa) ** 2 - pa
        res["gated_curve"] = {"rho": rho, "peak_C": float(grid[np.argmax(gain)]), "peak_gain": float(gain.max())}
    res["staging"] = ("Haiku's curve passes: run the Sonnet and Opus stages" if res["alone"]["curve_passes"]
                      else "the curve fails the held-out test: stop and report") if model == "claude-haiku-5-5" else None
    Path(out).write_text(json.dumps(res, indent=1, default=str))
    print(json.dumps({k: res[k] for k in ("table", "net_effect", "staging")}, indent=1, default=str))
    for c in CURVES:
        print(c, "held-out misses:", res["alone"][c]["misses"], "passes:", res["alone"][c].get("passes"),
              "held-out log-lik:", round(res["alone"][c]["heldout_ll"], 2))
    print("primary:", res["alone"]["primary"], "| gated curve:", res.get("gated_curve"))


if __name__ == "__main__":
    main(*sys.argv[1:])
