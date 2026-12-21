"""The pre-registered figures of Fig. 1 (targets.md items 16 and 17), written as registered.

Primary: the both-judges pass rate over the n papers (mean paper score) with a two-sided 95% fixed-n
Azuma-Hoeffding interval, mean +- sqrt(ln(2/0.05) / (2 n)), clipped to [0, 1]; beside it the plant miss rate
(missed by both over plants judged) with its exact one-sided 97.5% upper bound m_hi; also each judge's rate
alone and the share of "not stated" answers. Secondary, printed even if negative:

    (P_lo - m_hi) / (1 - m_hi)

DEV-6 (full-paper reads): the unit is the paper. A paper's score is the share of its frozen claims (2 per paper)
that both judges pass; a paper whose file did not compile, or whose frozen claim maps to nothing, scores 0 on
that claim. P_lo is the fixed-n Azuma-Hoeffding lower bound at 97.5% one-sided over the n papers:

    P_lo = max(0, mean(score) - sqrt(ln(1/alpha) / (2 n)))

valid for the average over the n papers of each paper's chance of its score given the papers before it (scores in
[0,1], so each martingale difference lies in an interval of length 1: P(sum <= -n t) <= exp(-2 n t^2)), with n fixed
before the run. The betting sequence and the stitched bound below, and the Clopper-Pearson bound over all frozen
claims taken as independent, stay as references. The older text:

  P_lo  lower 97.5% one-sided bound on the share of the fetched reads that both judges pass. Along the
        growth path the reads are neither independent nor identically distributed, so P_lo is the lower end of
        a time-uniform betting confidence sequence on the average conditional success chance of each read
        given those before it (reads taken in drawn order), valid at 97.5% one-sided at every read at once.
  m_hi  exact (Clopper-Pearson) upper 97.5% one-sided bound on the share of plants that both judges miss,
        over plants judged (controls excluded).

The two 97.5% bounds give a 95% statement by the union bound. A negative bound is reported as such.
Also printed, for reference (stitched sub-Gaussian lower bound too) and not part of the registered bound: the Clopper-Pearson lower bound for P
(what independent reads would give).

Betting strategy (targets.md names the method, not its constants; these are the published defaults of
Waudby-Smith and Ramdas 2024, "Estimating means of bounded random variables by betting", predictable plug-in
bets with the empirical-Bernstein-style schedule). With x_i in {0,1} and a candidate mean m, the capital is
    K_t(m) = prod_{i<=t} (1 + lam_i (x_i - m)),   0 <= lam_i <= c/m,  c = 1/2,
    lam_i  = sqrt(2 ln(1/alpha) / (s2_{i-1} * i * ln(1 + i))),   s2_i = (1/4 + sum_{j<=i}(x_j - mu_j)^2)/(i+1),
    mu_i   = (1/2 + sum_{j<=i} x_j)/(i+1),
and at read t the confidence set is {m : K_t(m) < 1/alpha}, which by Ville's inequality holds at all t at
once (no intersection over t is taken: the mean being bounded is an average that moves). P_lo is its least m.
CAUTION: Waudby-Smith and Ramdas (arXiv 2010.09686) prove coverage for observations with E(X_t | F_{t-1}) = mu
for every t, one fixed mean (Theorem 3, hedged capital; Appendix C.5 repeats the assumption). They do not state a
theorem for the average of conditional means that move with t, which is what a growing library gives. So this
P_lo is the registered method with an unproved coverage claim here; the stitched sub-Gaussian boundary of Howard
et al. 2021 (`P_lo_stitched_reference`) is valid for sure and looser, and is printed beside it.

  python3 bound.py --pass-seq 1,1,0,...  --plants-missed 2 --plants-judged 60
  python3 bound.py --run RUN --plants DIR       (reads RUN's verdicts in drawn order, DIR's score-combined.json)
"""
import argparse
import json
import math
import sys
from pathlib import Path

import judge

ALPHA = 0.025            # one-sided, each of the two bounds
C = 0.5                  # cap on a bet, as a share of the largest allowed


def _tail_ge(k, n, p):
    """P(X >= k), X ~ Binomial(n, p)."""
    if k <= 0:
        return 1.0
    if p <= 0:
        return 0.0
    if p >= 1:
        return 1.0
    lp, lq = math.log(p), math.log1p(-p)
    return min(1.0, sum(math.exp(math.lgamma(n + 1) - math.lgamma(i + 1) - math.lgamma(n - i + 1) + i * lp + (n - i) * lq)
                        for i in range(k, n + 1)))


def _bisect(f, lo, hi, iters=80):
    """The point where the increasing f crosses ALPHA."""
    for _ in range(iters):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if f(mid) < ALPHA else (lo, mid)
    return (lo + hi) / 2


def cp_lower(k, n, alpha=ALPHA):
    """Exact one-sided lower bound: the p with P(X >= k) = alpha."""
    if n == 0 or k == 0:
        return 0.0
    return _bisect(lambda p: _tail_ge(k, n, p), 0.0, 1.0)


def cp_upper(k, n, alpha=ALPHA):
    """Exact one-sided upper bound: the p with P(X <= k) = alpha, i.e. P(X >= k+1) = 1 - alpha."""
    if n == 0:
        return 1.0
    if k >= n:
        return 1.0
    return 1.0 - _bisect(lambda q: _tail_ge(n - k, n, q), 0.0, 1.0)      # q = 1 - p; P(X<=k; p) = P(n-X >= n-k; q)


def _capital(xs, m):
    """The betting capital after the last read against 'mean <= m' (it grows when reads pass more often than m)."""
    if m <= 0:
        return math.inf if any(xs) else 1.0
    k, mu = 1.0, 0.5
    s_sum, x_sum = 0.0, 0.0
    s2 = 0.25
    for i, x in enumerate(xs, 1):
        lam = min(math.sqrt(2 * math.log(1 / ALPHA) / (s2 * i * math.log(1 + i))), C / m)
        k *= 1 + lam * (x - m)
        x_sum += x
        s_sum += (x - mu) ** 2
        mu = (0.5 + x_sum) / (i + 1)
        s2 = (0.25 + s_sum) / (i + 1)
        # (mu_i, s2_i use x_1..x_i; lam_{i+1} then uses them: predictable)
    return k


def cs_lower(xs):
    """Lower end of the time-uniform confidence sequence after len(xs) reads (97.5% one-sided)."""
    if not xs:
        return 0.0
    lo, hi = 0.0, 1.0
    for _ in range(60):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if _capital(xs, mid) >= 1 / ALPHA else (lo, mid)
    return lo


def stitched_lower(xs):
    """Reference: mean - Howard et al. (2021, eq. 1) boundary for sum(x_i - mu_i), x_i in [0,1] (sigma = 1/2)."""
    t = len(xs)
    v = t / 4
    if t < 4:
        return 0.0
    w = 1.7 * math.sqrt(v * (math.log(math.log(2 * v)) + 0.72 * math.log(5.2 / ALPHA)))
    return max(0.0, sum(xs) / t - w / t)


def azuma_lower(xs):
    """Fixed-n Azuma-Hoeffding lower bound (97.5% one-sided) on the average conditional mean of scores in [0,1]."""
    n = len(xs)
    return 0.0 if n == 0 else max(0.0, sum(xs) / n - math.sqrt(math.log(1 / ALPHA) / (2 * n)))


def azuma_upper(xs):
    """The other end of the two-sided 95% interval (each side at 97.5%)."""
    n = len(xs)
    return 1.0 if n == 0 else min(1.0, sum(xs) / n + math.sqrt(math.log(1 / ALPHA) / (2 * n)))


def primary(xs, missed=None, judged=None):
    """The primary result. xs: one score in [0,1] per paper."""
    n = len(xs)
    out = {"papers": n, "pass_rate": round(sum(xs) / n, 4) if n else None,
           "interval_95": [round(azuma_lower(xs), 4), round(azuma_upper(xs), 4)]}
    if judged:
        out.update(plants_judged=judged, missed_by_both=missed, miss_rate=round(missed / judged, 4),
                   m_hi=round(cp_upper(missed, judged), 4))
    return out


def bound(p_lo, m_hi):
    return (p_lo - m_hi) / (1 - m_hi)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--pass-seq", help="0/1 per read in drawn order (1 = both judges pass)")
    ap.add_argument("--plants-missed", type=int)
    ap.add_argument("--plants-judged", type=int)
    ap.add_argument("--run")
    ap.add_argument("--plants", help="a plants folder with score-combined.json")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    ap.add_argument("--headline", default="headline")
    a = ap.parse_args()
    claims = None
    if a.run:
        xs = pass_sequence(Path(a.data) / a.run, a.headline)
        claims = claim_counts(Path(a.data) / a.run, a.headline)
        missed, judged = plant_counts(Path(a.plants)) if a.plants else (a.plants_missed, a.plants_judged)
    else:
        xs, missed, judged = [float(x) for x in a.pass_seq.split(",")], a.plants_missed, a.plants_judged
    print(json.dumps({"primary": primary(xs, missed, judged), "secondary": summary(xs, missed, judged, claims)}, indent=1))


def full_results(rundir, headline="headline", judges=("gate", "headline")):
    """A full-read run: [(paper id, frozen claims passed by every judge in `judges`, frozen claims)] in drawn order.
    A claim counts as passed only if each of them ruled on it and passed it; a paper whose file did not compile, or
    a claim that maps to nothing, passes none. Papers with no claim are left out."""
    out = []
    for pid, d, r in read_results(rundir):
        n = len(r["frozen"])
        fs = [judge.gate_file(d) if w == "gate" else d / f"judge-{headline}.json" for w in judges]
        js = [json.loads(f.read_text()) if f.exists() else None for f in fs]
        if r["status"] != "full" or not all(js) or not all("claims" in j for j in js):
            out.append((pid, 0, n))
            continue
        out.append((pid, sum(all(i < len(j["claims"]) and bool(j["claims"][i].get("passes")) for j in js)
                             for i in range(n)), n))
    return out


def read_results(rundir):
    """(paper id, its folder, result.json) of every fetched read with a claim, in the drawn order."""
    m = json.loads((rundir / "manifest.json").read_text())
    pf = (rundir / m["sessions"][-1]["papers_file"]).resolve()
    for p in json.loads(pf.read_text())["papers"]:
        d = rundir / "papers" / p["id"]
        if not (d / "result.json").exists():
            continue
        r = json.loads((d / "result.json").read_text())
        if r["status"] not in ("outside frame", "unretrievable", "no claim", "tagger failed"):
            yield p["id"], d, r


def alone(rundir, which, headline="headline"):
    """One judge's mean paper score (a full-read run)."""
    r = full_results(rundir, headline, (which,))
    return sum(k / n for _, k, n in r) / len(r) if r else None


def not_stated(rundir):
    """(frozen claims the reader answered "not stated", frozen claims) of a full-read run. A claim of a file that did
    not compile, or one that maps to nothing, is not an answer."""
    k = total = 0
    for _, _, r in read_results(rundir):
        answers = {judge.norm(e["claim"]): e.get("status") for e in r.get("claim_map") or []}
        total += len(r["frozen"])
        k += sum(answers.get(judge.norm(c)) == "not stated" for c in r["frozen"])
    return k, total


def is_full(rundir):
    return bool(json.loads((rundir / "manifest.json").read_text())["setup"].get("full"))


def claim_counts(rundir, headline="headline"):
    """(frozen claims passed by both judges, frozen claims) over all papers of a full run; None otherwise."""
    if not is_full(rundir):
        return None
    r = full_results(rundir, headline)
    return sum(k for _, k, _ in r), sum(n for _, _, n in r)


def pass_sequence(rundir, headline="headline"):
    """1/0 per fetched read, in the order of the run's paper list (the drawn order): 1 if gate and headline both
    pass it; 0 if either faults it or has no verdict. A full-read run: each paper's score, the share of its frozen
    claims both judges pass."""
    if is_full(rundir):
        return [k / n for _, k, n in full_results(rundir, headline)]
    out = []
    for _, d, r in read_results(rundir):
        js = [json.loads(f.read_text()) if f.exists() else None for f in (judge.gate_file(d), d / f"judge-{headline}.json")]
        out.append(int(all(j and j.get("verdict") and j["passes"] for j in js)))
    return out


def plant_counts(pdir):
    """(missed by both, judged) over the planted items of score-combined.json: controls and items without both verdicts left out."""
    c = json.loads((pdir / "score-combined.json").read_text())
    return (sum(v["missed_by_both"] for v in c["by_kind"].values()), sum(v["planted"] for v in c["by_kind"].values()))


def summary(xs, missed, judged, claims=None):
    """xs: one score in [0,1] per paper, in drawn order. claims: (passed, total) over all frozen claims, for the
    independent-claims reference (without it, the scores themselves are taken as claims)."""
    n = len(xs)
    kc, nc = claims if claims else (round(sum(xs)), n)
    p_lo, m_hi = azuma_lower(xs), cp_upper(missed, judged)
    return {"papers": n, "mean_score": round(sum(xs) / n, 4) if n else None, "frozen_claims": nc, "claims_passed": kc,
            "P_lo_azuma_hoeffding": round(p_lo, 4),
            "P_lo_confidence_sequence_reference": round(cs_lower(xs), 4),
            "P_lo_stitched_reference": round(stitched_lower(xs), 4),
            "P_lo_clopper_pearson_claims_reference": round(cp_lower(kc, nc), 4),
            "plants_judged": judged, "missed_by_both": missed, "m_hi": round(m_hi, 4),
            "bound": round(bound(p_lo, m_hi), 4),
            "bound_if_claims_independent": round(bound(cp_lower(kc, nc), m_hi), 4)}


if __name__ == "__main__":
    main()
