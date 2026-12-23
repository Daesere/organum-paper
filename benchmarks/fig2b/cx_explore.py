"""Fig. 2(b) complexity test, Haiku: checks of the locked result and EXPLORATORY analysis (designed after
seeing the results; nothing here is pre-registered). No model calls.

    python cx_explore.py RUN_DIR OUT.json

1. Totals per arm with 95% Wilson intervals; paired differences (same task) gated - prompt and
   gated - selfcheck, with a 95% paired bootstrap interval and an exact McNemar p-value.
2. Right answers of the model alone by near-miss count and by task kind, controlling for size (a
   logistic fit with size as a factor), and the gated arm's wrong abstentions by size, kind and near
   misses, with what the three attempts were.
3. Which task measure best explains the model's slips: every measure below, computed from the tasks
   alone, on the answerable tasks (the model alone abstained rightly on 89 of the 90 unanswerable ones), each in its
   own logistic fit, compared by 10-fold cross-validated log-loss (seeded) against no measure.
"""
import json, math, sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
from scipy.stats import binomtest
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scale import judge  # noqa: E402

ARMS = ("prompt", "selfcheck", "gated")
RATE = {"saeAtMost", "compSaeAtMost", "saeNoWorseThan"}      # computed from affected/at-risk counts
FIELDS = {"works": ["favours_drug"], "measuredWithin": ["weeks"], "aeAtMost": ["named_aes"],
          "admitsAge": ["min_age_years", "max_age_years"], "saeAtMost": [], "compSaeAtMost": [], "saeNoWorseThan": []}
RNG = np.random.default_rng(20261223)


def wilson(k, n, z=1.96):
    p = k / n; c = (p + z * z / (2 * n)) / (1 + z * z / n)
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / (1 + z * z / n)
    return [round(c - h, 3), round(c + h, 3)]


def conds(x):
    return [c for st in x["steps"] if st[0] in ("set", "pick") for c in st[1]]


def measures(x, D):
    cs = conds(x); names = [c[0].lstrip("!") for c in cs]
    used = sorted({f for n in names for f in FIELDS.get(n, [])})
    pool = x["pool"]
    miss = sum(any(D["arms"][i].get(f) is None for f in used) for i in pool)
    scores = [st[2] for st in x["steps"] if st[0] == "pick"] + [st[2] for st in x["steps"] if st[0] == "top"]
    return {"log_c_all (locked)": math.log(x["c_all"]), "log_c_crit (locked secondary)": math.log(x["c_crit"] + 1),
            "near_misses": x["near"], "steps": len(x["steps"]), "conditions": len(cs), "log_records": math.log(len(pool)),
            "rate_conditions (arithmetic)": sum(n in RATE for n in names) + len(scores),
            "negations": sum(c[0].startswith("!") for c in cs), "log1p_records_with_missing_field": math.log1p(miss),
            "share_records_missing_field": miss / len(pool)}


def cv_logloss(Xf, y, folds=10):
    skf = StratifiedKFold(folds, shuffle=True, random_state=20261223); tot = 0.0
    for tr, te in skf.split(Xf if Xf is not None else np.zeros((len(y), 1)), y):
        if Xf is None:
            p = np.full(len(te), y[tr].mean())
        else:
            m = LogisticRegression(C=1e6, max_iter=5000).fit(Xf[tr], y[tr]); p = m.predict_proba(Xf[te])[:, 1]
        p = np.clip(p, 1e-9, 1 - 1e-9); tot += -np.sum(y[te] * np.log(p) + (1 - y[te]) * np.log(1 - p))
    return tot


def onehot(v):
    keys = sorted(set(v))[1:]
    return np.array([[float(a == k) for k in keys] for a in v])


def main(run, out):
    run = Path(run); D = json.loads((run / "tasks.json").read_text())
    lvs, per, _ = D["stages"]["claude-haiku-5-5"]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    A = {a: json.loads((run / f"{a}-claude-haiku-5-5" / "actions.json").read_text()) for a in ARMS}
    J = {a: {x["id"]: judge(x, A[a][x["id"]].get("final")) for x in X} for a in ARMS}
    R = {"exploratory": True, "tasks": len(X)}
    # 1. totals and paired differences
    R["totals"] = {a: {"right": sum(j["right"] for j in J[a].values()), "n": len(X),
                       "right_ci95": wilson(sum(j["right"] for j in J[a].values()), len(X)),
                       "accepted_wrong": sum(j["accepted"] and not j["right"] for j in J[a].values()),
                       "accepted_wrong_ci95": wilson(sum(j["accepted"] and not j["right"] for j in J[a].values()), len(X)),
                       "abstained_wrongly": sum((not j["accepted"]) and not j["right"] for j in J[a].values())} for a in ARMS}
    ids = [x["id"] for x in X]
    R["paired"] = {}
    for b in ("prompt", "selfcheck"):
        d = np.array([int(J["gated"][i]["right"]) - int(J[b][i]["right"]) for i in ids])
        boot = [d[RNG.integers(0, len(d), len(d))].mean() for _ in range(10000)]
        up, down = int((d == 1).sum()), int((d == -1).sum())
        R["paired"][f"gated_minus_{b}"] = {"mean": round(float(d.mean()), 4), "tasks": round(float(d.sum())),
                                           "ci95": [round(float(np.percentile(boot, 2.5)), 4), round(float(np.percentile(boot, 97.5)), 4)],
                                           "gated_only_right": up, "other_only_right": down,
                                           "mcnemar_exact_p": binomtest(up, up + down, 0.5).pvalue if up + down else 1.0}
    # 2. near misses and kinds, controlling for size (model alone; and gated)
    by = {x["id"]: x for x in X}
    ans = [x for x in X if "abstain" not in x["reference"][-1]]
    R["answerable_tasks"] = len(ans)
    R["alone_unanswerable_right"] = f"{sum(J['prompt'][x['id']]['right'] for x in X if x not in ans)}/{len(X) - len(ans)}"
    for key in ("near", "kind"):
        t = defaultdict(lambda: defaultdict(lambda: [0, 0]))
        for x in ans:
            for a in ARMS:
                c = t[a][x[key]]; c[0] += J[a][x["id"]]["right"]; c[1] += 1
        R[f"right_by_{key}_answerable"] = {a: {str(k): f"{v[0]}/{v[1]}" for k, v in sorted(t[a].items())} for a in ARMS}
        y = np.array([float(J["prompt"][x["id"]]["right"]) for x in ans])
        L = onehot([x["level"] for x in ans]); V = onehot([x[key] for x in ans]) if key == "kind" else np.array([[x["near"]] for x in ans], float)
        base = LogisticRegression(C=1e6, max_iter=5000).fit(L, y); full = LogisticRegression(C=1e6, max_iter=5000).fit(np.hstack([L, V]), y)
        llf = lambda m, Z: float(np.sum(y * np.log(m.predict_proba(Z)[:, 1]) + (1 - y) * np.log(m.predict_proba(Z)[:, 0])))
        lr = 2 * (llf(full, np.hstack([L, V])) - llf(base, L))
        from scipy.stats import chi2
        R[f"alone_{key}_given_size"] = {"lr": round(lr, 2), "df": V.shape[1], "p": float(chi2.sf(lr, V.shape[1])),
                                        **({"near_coef_per_near_miss": round(float(full.coef_[0][-1]), 3)} if key == "near" else {})}
    # gated wrong abstentions
    wa = [x for x in X if not J["gated"][x["id"]]["accepted"] and not J["gated"][x["id"]]["right"]]
    causes = Counter(); detail = []
    for x in wa:
        rep = json.loads((run / "gated-claude-haiku-5-5" / "replies" / f"{x['id']}.json").read_text())
        st = rep["steps"][-1]; att = [a.get("answer") for a in st["attempts"]]
        failed_step = len(rep["steps"])
        picks = [json.dumps(a, sort_keys=True) for a in att]
        if any(a is None for a in att):
            c = "an unreadable reply among the attempts"
        elif any(a.get("abstain") for a in att if isinstance(a, dict)):
            c = "the model itself abstained"
        elif len(set(picks)) == 1:
            c = "the same wrong answer three times"
        else:
            c = "different wrong answers"
        c += f" (step {failed_step} of {len(x['steps'])})"
        causes[c] += 1
        detail.append({"task": x["id"], "kind": x["kind"], "near": x["near"], "level": x["level"], "cause": c,
                       "alone_right": J["prompt"][x["id"]]["right"], "selfcheck_right": J["selfcheck"][x["id"]]["right"]})
    R["gated_wrong_abstentions"] = {"n": len(wa), "by_level": dict(sorted(Counter(x["level"] for x in wa).items())),
                                    "by_kind": dict(sorted(Counter(x["kind"] for x in wa).items())),
                                    "by_near": dict(sorted(Counter(x["near"] for x in wa).items())), "causes": dict(causes),
                                    "alone_also_wrong": sum(not d["alone_right"] for d in detail), "tasks": detail}
    lv = np.array([x["level"] for x in X], float); wv = np.array([x in wa for x in X], float)
    m = LogisticRegression(C=1e6, max_iter=5000).fit(np.log(lv)[:, None], wv)
    from scipy.stats import spearmanr
    R["gated_wrong_abstention_trend"] = {"logit_slope_per_log_size": round(float(m.coef_[0][0]), 3),
                                         "spearman_size": round(float(spearmanr(lv, wv)[0]), 3), "spearman_p": float(spearmanr(lv, wv)[1])}
    # 3. which measure explains the model alone's slips (answerable tasks)
    y = np.array([float(J["prompt"][x["id"]]["right"]) for x in ans])
    M = [measures(x, D) for x in ans]
    base = cv_logloss(None, y)
    tried = {}
    for k in M[0]:
        tried[k] = cv_logloss(np.array([[m[k]] for m in M]), y)
    tried["task kind (6 kinds)"] = cv_logloss(onehot([x["kind"] for x in ans]), y)
    tried["size level as a factor"] = cv_logloss(onehot([x["level"] for x in ans]), y)
    R["measures"] = {"answerable_tasks": len(ans), "alone_slips": int((1 - y).sum()), "no_measure_cv_logloss": round(base, 2),
                     "measures_tried": len(tried),
                     "cv_logloss_gain_over_none": {k: round(base - v, 2) for k, v in sorted(tried.items(), key=lambda kv: kv[1])}}
    for k in ("near_misses", "steps", "rate_conditions (arithmetic)", "negations"):
        t = defaultdict(lambda: [0, 0])
        for m_, yy in zip(M, y):
            t[m_[k]][0] += int(yy); t[m_[k]][1] += 1
        R["measures"][f"alone_right_by_{k}"] = {str(a): f"{b[0]}/{b[1]}" for a, b in sorted(t.items())}
    Path(out).write_text(json.dumps(R, indent=1, default=str))
    print(json.dumps({k: v for k, v in R.items() if k not in ("gated_wrong_abstentions",)}, indent=1, default=str))
    print(json.dumps({k: v for k, v in R["gated_wrong_abstentions"].items() if k != "tasks"}, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
