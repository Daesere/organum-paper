"""EXPLORATORY (Thomas's question, 2026-12-23, after Part B was scored once): do the 412 Part B trials that
completed before the model's training cutoff (September 2025) differ from the 48 that completed after?
Saved answers only, no model calls. The checks are fixed here before running, and all are reported:

 1. Brier of each predictor, after minus before (48 minus 412): raw stated, inside Organum, and a predictor
    that can't recall anything: the shrunk registry rate (M = 50, retest.predict), fitted only on trials
    posted before Part B (results posted before 2025-09-01). 95% bootstrap interval (10,000 resamples within
    groups) and a two-sided permutation p (10,000 label shuffles).
 2. The difference of differences: (stated minus registry) after, minus the same before; and the same for
    inside Organum. This asks whether the model's edge over a no-recall predictor shrinks after the cutoff.
 3. Composition: outcome rate, phase, sponsor type, condition (top 5), recognition rate, and months from
    completion to results posting. Fisher's exact or Mann-Whitney p.
 4. Accuracy against completion date: Spearman correlation of each trial's squared error with its
    completion date, and Brier in fixed bands: before Sep 2024, Sep 2024 to Aug 2025, Sep 2025 on.
 5. Confidence of the raw stated answers in each group: mean |p - 0.5| and the share at p <= 0.1 or >= 0.9.
 6. Brier of the raw stated answers on recognised and unrecognised trials within each group.

    python past_cutoff_explore.py ../runs/fig2a-past OUT.json
"""
import json, random, statistics as stt, sys
from collections import Counter
from pathlib import Path

from scipy.stats import fisher_exact, mannwhitneyu, spearmanr

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import past  # noqa: E402
from retest import predict  # noqa: E402

M, B = 50, 10000


def brier(p, y):
    return sum((a - b) ** 2 for a, b in zip(p, y)) / len(p)


def months(a, b):
    ya, ma = int(a[:4]), int(a[5:7]); yb, mb = int(b[:4]), int(b[5:7])
    return (yb - ya) * 12 + (mb - ma)


def main(root, out):
    root = Path(root)
    R = past.rows()
    B_rows = past.part_b_rows()
    ids = [r["nct"] for r in B_rows]
    E = [r for r in R if r["results_posted"] < past.B_FROM]
    S = json.loads((root / "stated" / "stated.json").read_text())
    O = json.loads((root / "opus.json").read_text())["predictions"]
    comp = json.loads((root / "completion.json").read_text())
    y = {r["nct"]: int(r["excludes_null"]) for r in B_rows}
    P = {"stated": {i: (S[i]["p"] if S[i]["p"] is not None else 0.5) for i in ids},
         "inside_organum": {i: O[i]["p"] for i in ids},
         "registry_no_recall": {r["nct"]: float(predict(E, r, M)["p"]) for r in B_rows}}
    after = [i for i in ids if (comp.get(i) or "") >= "2025-09"]
    before = [i for i in ids if (comp.get(i) or "") < "2025-09"]
    rng = random.Random(20261223)
    se = {k: {i: (v[i] - y[i]) ** 2 for i in ids} for k, v in P.items()}

    def diff(stat, a, b):
        return stat(a) - stat(b)

    def boot_perm(stat):
        obs = diff(stat, after, before)
        bs = sorted(diff(stat, [rng.choice(after) for _ in after], [rng.choice(before) for _ in before]) for _ in range(B))
        pool, na, k = after + before, len(after), 0
        for _ in range(B):
            rng.shuffle(pool)
            k += abs(diff(stat, pool[:na], pool[na:])) >= abs(obs) - 1e-12
        return {"after_minus_before": round(obs, 4), "ci95": [round(bs[int(0.025 * B)], 4), round(bs[int(0.975 * B)], 4)],
                "permutation_p": round((k + 1) / (B + 1), 4)}

    res = {"note": "EXPLORATORY, after Part B was scored once; saved answers only; checks fixed before running",
           "n_before": len(before), "n_after": len(after)}
    # 1
    res["1_brier"] = {k: {"before": round(stt.mean(se[k][i] for i in before), 4), "after": round(stt.mean(se[k][i] for i in after), 4),
                          **boot_perm(lambda g, k=k: stt.mean(se[k][i] for i in g))} for k in P}
    # 2
    res["2_difference_of_differences"] = {
        f"{k}_minus_registry": boot_perm(lambda g, k=k: stt.mean(se[k][i] - se["registry_no_recall"][i] for i in g))
        for k in ("stated", "inside_organum")}
    for k in ("stated", "inside_organum"):
        res["2_difference_of_differences"][f"{k}_minus_registry"].update(
            before=round(stt.mean(se[k][i] - se["registry_no_recall"][i] for i in before), 4),
            after=round(stt.mean(se[k][i] - se["registry_no_recall"][i] for i in after), 4))
    # 3
    Rb = {r["nct"]: r for r in B_rows}
    def fx(pred):
        a = sum(pred(i) for i in after); b = sum(pred(i) for i in before)
        return {"after": f"{a}/{len(after)}", "before": f"{b}/{len(before)}",
                "fisher_p": round(fisher_exact([[a, len(after) - a], [b, len(before) - b]])[1], 4)}
    comp3 = {"outcome_excludes_null": fx(lambda i: y[i] == 1),
             "recognised": fx(lambda i: S[i]["recognised"] is True)}
    for f in ("phase", "sponsor", "condition"):
        ca, cb = Counter(Rb[i][f] for i in after), Counter(Rb[i][f] for i in before)
        top = [k for k, _ in (ca + cb).most_common(5)]
        comp3[f] = {k: {"after": ca[k], "before": cb[k],
                        "fisher_p": round(fisher_exact([[ca[k], len(after) - ca[k]], [cb[k], len(before) - cb[k]]])[1], 4)} for k in top}
    ma = [months(comp[i], Rb[i]["results_posted"]) for i in after if comp.get(i)]
    mb = [months(comp[i], Rb[i]["results_posted"]) for i in before if comp.get(i)]
    comp3["months_completion_to_posting"] = {"after_median": stt.median(ma), "before_median": stt.median(mb),
                                             "mann_whitney_p": round(mannwhitneyu(ma, mb).pvalue, 6)}
    res["3_composition"] = comp3
    # 4
    dated = [i for i in ids if comp.get(i)]
    key = lambda d: int(d[:4]) * 12 + int(d[5:7])
    res["4_trend"] = {k: {"spearman_rho": round(spearmanr([key(comp[i]) for i in dated], [se[k][i] for i in dated])[0], 4),
                          "spearman_p": round(spearmanr([key(comp[i]) for i in dated], [se[k][i] for i in dated])[1], 4)} for k in P}
    bands = {"before Sep 2024": lambda d: d < "2024-09", "Sep 2024 to Aug 2025": lambda d: "2024-09" <= d < "2025-09",
             "Sep 2025 on": lambda d: d >= "2025-09"}
    res["4_bands"] = {b: {"n": len([i for i in dated if f(comp[i])]),
                          **{k: round(stt.mean(se[k][i] for i in dated if f(comp[i])), 4) for k in P}} for b, f in bands.items()}
    # 5
    res["5_confidence_stated"] = {g: {"mean_abs_p_minus_half": round(stt.mean(abs(P["stated"][i] - 0.5) for i in v), 4),
                                      "share_extreme": round(sum(P["stated"][i] <= 0.1 or P["stated"][i] >= 0.9 for i in v) / len(v), 4)}
                                  for g, v in (("before", before), ("after", after))}
    # 6
    res["6_stated_by_recognition"] = {g: {rec: (lambda w: {"n": len(w), "brier": round(stt.mean(se["stated"][i] for i in w), 4) if w else None})(
                                              [i for i in v if S[i]["recognised"] is (rec == "recognised")])
                                          for rec in ("recognised", "not_recognised")}
                                      for g, v in (("before", before), ("after", after))}
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
