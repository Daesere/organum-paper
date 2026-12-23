"""Fig. 2(a) retest (exploratory, asked 2026-12-22): the Organum rate with its uncertainty.

Predictor (Lewis2026.shrunkRate): along phase > phase+condition > phase+condition+intervention,
each level's rate is (k + M * parent) / (n + M), starting from the share over all earlier trials.
Its certified interval (Lewis2026.WidthWithin): half-width h, the smallest thousandth with
1.96^2 p (1 - p) <= h^2 (n + M), n = similar earlier trials (same three fields). M and the width
groups were chosen on trials posted before 2025-07-01 only (`retest_setup.json`).

    python retest.py choose ROWS SETUP.json      fix width-group cut points (pre-2025-07 windows)
    python retest.py pre    ROWS SETUP.json OUT.json   rolling windows 2025-07..2026-06 (earlier trials)
    python retest.py test   ROWS SETUP.json OUT.json   the 185 test trials (outcomes already seen)
    python retest.py lean   ROWS SETUP.json OUT.lean   certificates for the 185 (registry fields only)

Analysis per width group: count; calibration slope (1 = spread right, below 1 = too extreme), with a
95% bootstrap interval, the main measure; mean prediction, observed rate (95% Wilson) and their gap
(calibration in the large; extremes in both directions cancel in it). Also the locked arm's gap by
similar-group size (n < 30, 30-99, >= 100), to check the small-group explanation.
"""
import collections, json, math, random, sys
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from calibration import wilson  # noqa: E402

WINDOWS = ["2023-07-01", "2024-01-01", "2024-07-01", "2025-01-01", "2025-07-01", "2026-01-01", "2026-07-01"]
CHAIN = [lambda r: (r["phase"],), lambda r: (r["phase"], r["condition"]),
         lambda r: (r["phase"], r["condition"], r["intervention"])]


def share(rs):
    return Fraction(sum(r["excludes_null"] for r in rs), len(rs)) if rs else Fraction(0)


def predict(E, x, M):
    """Mirrors Lewis2026.shrunkRate and the locked baseRate exactly (fractions)."""
    p = share(E)
    for key in CHAIN:
        sim = [r for r in E if key(r) == key(x)]
        p = (sum(r["excludes_null"] for r in sim) + M * p) / (len(sim) + M)
    n = len([r for r in E if CHAIN[-1](r) == CHAIN[-1](x)])
    sim = [r for r in E if CHAIN[-1](r) == CHAIN[-1](x)] or E
    locked = share(sim)
    q = float(p)
    h = math.ceil(1000 * 1.96 * math.sqrt(q * (1 - q) / (n + M))) / 1000
    while Fraction(38416, 10000) * p * (1 - p) > Fraction(h).limit_denominator(1000) ** 2 * (n + M):
        h += 0.001
    return {"p": p, "n": n, "h": round(h, 3), "locked": locked}


def windows(R, lo, hi):
    out = []
    for a, b in zip(WINDOWS, WINDOWS[1:]):
        if a < lo or b > hi:
            continue
        E = [r for r in R if r["results_posted"] < a]
        for r in R:
            if a <= r["results_posted"] < b:
                out.append((r, E))
    return out


def slope(ps, ys):
    """Calibration slope: b in logit P(y) = a + b logit(p), by Newton's method; p clipped to
    [0.01, 0.99]. 1 = calibrated spread, below 1 = predictions too extreme."""
    xs = [math.log(min(max(p, .01), .99) / (1 - min(max(p, .01), .99))) for p in ps]
    a = b = 0.0
    for _ in range(50):
        g0 = g1 = h00 = h01 = h11 = 0.0
        for x, y in zip(xs, ys):
            m = 1 / (1 + math.exp(-(a + b * x)))
            w = m * (1 - m)
            g0 += y - m
            g1 += (y - m) * x
            h00 += w
            h01 += w * x
            h11 += w * x * x
        det = h00 * h11 - h01 * h01
        if abs(det) < 1e-12:
            break
        a += (h11 * g0 - h01 * g1) / det
        b += (h00 * g1 - h01 * g0) / det
    return b


def group_stats(items, key, ykey="y", pkey="p"):
    rng = random.Random(20261222)
    out = {}
    for g, its in sorted(items.items()):
        ys = [i[ykey] for i in its]
        ps = [i[pkey] for i in its]
        gap = sum(ys) / len(ys) - sum(ps) / len(ps)
        boot = []
        for _ in range(2000):
            s = [its[rng.randrange(len(its))] for _ in its]
            boot.append(sum(i[ykey] for i in s) / len(s) - sum(i[pkey] for i in s) / len(s))
        boot.sort()
        sl = []
        for _ in range(1000):
            smp = [its[rng.randrange(len(its))] for _ in its]
            sl.append(slope([i[pkey] for i in smp], [i[ykey] for i in smp]))
        sl.sort()
        out[g] = {"calibration_slope": slope(ps, ys), "slope_ci95": [sl[24], sl[974]],"n": len(its), "mean_p": sum(ps) / len(ps), "observed": sum(ys) / len(ys),
                  "observed_ci95": wilson(sum(ys), len(ys)), "gap": gap, "gap_ci95": [boot[49], boot[1949]],
                  "abs_gap": abs(gap)}
    return out


def analyse(pairs, setup):
    M, cuts = setup["M"], setup["width_cuts"]
    rows = []
    for r, E in pairs:
        d = predict(E, r, M)
        rows.append({"nct": r["nct"], "y": int(r["excludes_null"]), "p": float(d["p"]), "exact": str(d["p"]),
                     "n": d["n"], "h": d["h"], "locked": float(d["locked"])})
    def wgroup(h):
        return "1 narrow" if h <= cuts[0] else "2 middle" if h <= cuts[1] else "3 wide"
    def ngroup(n):
        return "1 n<30" if n < 30 else "2 n 30-99" if n < 100 else "3 n>=100"
    by_w, by_n_locked, by_n_shrunk = (collections.defaultdict(list) for _ in range(3))
    for x in rows:
        by_w[wgroup(x["h"])].append(x)
        by_n_locked[ngroup(x["n"])].append(x)
        by_n_shrunk[ngroup(x["n"])].append(x)
    # per-trial calibration error measured within bins, for both arms (5 equal-mass bins)
    def rel(ps, ys):
        o = sorted(range(len(ps)), key=lambda i: ps[i])
        return sum(len(b) * (sum(ps[i] for i in b) / len(b) - sum(ys[i] for i in b) / len(b)) ** 2
                   for b in (o[j * len(o) // 5:(j + 1) * len(o) // 5] for j in range(5)) if b) / len(ps)
    ys = [x["y"] for x in rows]
    return {"n": len(rows), "M": M, "width_cuts": cuts,
            "brier": {"shrunk": sum((x["p"] - x["y"]) ** 2 for x in rows) / len(rows),
                      "locked": sum((x["locked"] - x["y"]) ** 2 for x in rows) / len(rows)},
            "calibration_error_5bins": {"shrunk": rel([x["p"] for x in rows], ys),
                                        "locked": rel([x["locked"] for x in rows], ys)},
            "shrunk_by_width": group_stats(by_w, "h"),
            "locked_by_group_size": group_stats(by_n_locked, "n", pkey="locked"),
            "shrunk_by_group_size": group_stats(by_n_shrunk, "n"),
            "predictions": rows}


def lean(R, setup, out):
    """Certificates for the 185 test trials: the shrunk rate, the similar count and the width.
    Reads registry fields only, not outcomes."""
    M = setup["M"]
    E = [r for r in R if r["results_posted"] < "2026-07-01"]
    T = [r for r in R if r["results_posted"] >= "2026-07-01"]
    q = json.dumps
    L = ["import Lewis2026", "", "namespace Organum.Fig2aRetest", "open Organum", "",
         "set_option maxRecDepth 200000 in", "/-- earlier trials: results first posted before 2026-07-01. -/",
         "def earlier : List TrialRecord := ["]
    L.append(",\n".join(f"  ⟨⟨{q(r['phase'])}, {q(r['condition'])}, {q(r['intervention'])}⟩, "
                         f"{'true' if r['excludes_null'] else 'false'}⟩" for r in E))
    L.append("]\n")
    for t in T:
        d = predict(E, t, M)
        x = f"⟨{q(t['phase'])}, {q(t['condition'])}, {q(t['intervention'])}⟩"
        h = Fraction(d["h"]).limit_denominator(1000)
        L += [f"/-- Organum's shrunk likelihood for {t['nct']}, with its width. -/",
              f"theorem r_{t['nct']} : shrunkRate earlier {x} {M} = {d['p'].numerator}/{d['p'].denominator} ∧ "
              f"similarCount earlier {x} = {d['n']} ∧ "
              f"WidthWithin ({d['p'].numerator}/{d['p'].denominator}) {d['n'] + M} ({h.numerator}/{h.denominator}) := by decide +kernel", ""]
    L.append("end Organum.Fig2aRetest")
    Path(out).write_text("\n".join(L))


def main():
    mode, rows = sys.argv[1], sys.argv[2]
    R = [json.loads(l) for l in open(rows)]
    if mode == "choose":
        pre = [r for r in R if r["results_posted"] < "2025-07-01"]
        M = 50  # chosen on windows 2023-07..2025-06 (Brier flat for M 35-75; see FIG2A-RETEST report)
        hs = sorted(predict(E, r, M)["h"] for r, E in windows(pre, "2023-07-01", "2025-07-01"))
        cuts = [hs[len(hs) // 3], hs[2 * len(hs) // 3]]
        Path(sys.argv[3]).write_text(json.dumps({"M": M, "width_cuts": cuts, "chosen_on":
                                                 "trials posted 2023-07-01 to 2025-06-30, each predicted from earlier ones",
                                                 "trials": len(hs)}, indent=1))
        return
    setup = json.loads(Path(sys.argv[3]).read_text())
    if mode == "lean":
        return lean(R, setup, sys.argv[4])
    if mode == "pre":
        pre = [r for r in R if r["results_posted"] < "2026-07-01"]
        res = analyse(windows(pre, "2025-07-01", "2026-07-01"), setup)
    else:
        E = [r for r in R if r["results_posted"] < "2026-07-01"]
        res = analyse([(r, E) for r in R if r["results_posted"] >= "2026-07-01"], setup)
    res["exploratory"] = mode == "test"
    Path(sys.argv[4]).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
