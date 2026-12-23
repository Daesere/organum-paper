"""Fig. 2(a) fresh test (runs/fig2a-fresh/LOCK.md). Trials whose results are first posted on
ClinicalTrials.gov from START to END inclusive, scored once, after END. Primary: calibration of
Organum's shrunk rate (Cox recalibration test). Secondary: accuracy against the other arms. Every
stated-arm result is given for all, recognised and unrecognised trials.

Real run (START 2026-12-19, END 2027-03-31; the fetch happens on or after 2027-04-01):

    python fetch.py SNAP_NEW                                     # here, after END
    python fresh.py rows   OUT SNAP_NEW                          # earlier = the frozen 18 Dec rows
    python fresh.py regs   OUT SNAP_NEW                          # anonymised registration records
    python fresh.py arms   OUT                                   # base, registry, shrunk + Fresh.lean
    python fresh.py stated OUT                                   # Thomas's machine (claude CLI)
    python fresh.py opus   OUT                                   # Opus inside Organum + FreshOpus.lean
    lake env lean OUT/Fresh.lean; lake env lean OUT/FreshOpus.lean   # from the repo root
    python fresh.py score  OUT                                   # refuses unless LOCKED and unchanged

Dry run on old data only (pipeline check; nothing new is seen):

    python fresh.py rows OUT --dry 2026-10-01 2026-12-18        # test = locked-window trials posted from START
    (then regs is skipped: the locked registrations are used; stated is copied from the locked run)

Earlier trials (every arm is fitted on them): the frozen 18 Dec rows (fig2a/rows.jsonl) posted before
START. Test trials: rows of the new fetch posted in [START, END] and not among the frozen rows.
Opus inside Organum: Lewis2026.adjustedIn, fitted ONCE on the stated answers of the locked run's trials
posted in [FIT_FROM, START) (the locked 185 in the real run), each frame (recognised / not recognised)
on its own; nothing is fitted on the test trials.
"""
import gzip, hashlib, json, math, random, shutil, sys
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import arms as A  # noqa: E402
from calibration import report  # noqa: E402
from retest import predict  # noqa: E402
from opus_in_organum import adjusted, lean_frame, FRAME  # noqa: E402
from score import paired  # noqa: E402

FROZEN_ROWS = HERE / "rows.jsonl"
FROZEN_SHA = "c9ef9f54"          # prefix of the frozen rows' sha256 (LOCK-draft.md)
LOCKED_STATED = HERE.parent / "runs/fig2a/stated/stated.json"
LOCKED_REGS = HERE / "registrations.json.gz"
REAL = {"start": "2026-12-19", "end": "2027-03-31", "fit_from": "2026-07-01", "fetch_on_or_after": "2027-04-01"}
M = 50
EPS = Fraction(1, 200)          # predictions are clipped to [0.005, 0.995] inside logit only


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def jl(p):
    return [json.loads(l) for l in open(p)]


def window(out):
    return json.loads((Path(out) / "window.json").read_text())


# ---------------------------------------------------------------- rows

def cmd_rows(out, snap=None, dry=None):
    out = Path(out); out.mkdir(parents=True, exist_ok=True)
    assert sha(FROZEN_ROWS).startswith(FROZEN_SHA), "the frozen 18 Dec rows changed"
    old = jl(FROZEN_ROWS)
    if dry:
        w = {"start": dry[0], "end": dry[1], "fit_from": REAL["fit_from"], "dry": True}
        cand = old
    else:
        w = dict(REAL, dry=False)
        man = json.loads((Path(snap) / "manifest.json").read_text())
        ts = man["version_before"]["dataTimestamp"]
        if ts[:10] < REAL["fetch_on_or_after"]:
            sys.exit(f"refused: the fetch is dated {ts}, before {REAL['fetch_on_or_after']} (no peeking)")
        A_extract = __import__("extract")
        A_extract.main(snap, str(out / "rows_new.jsonl"))
        cand = jl(out / "rows_new.jsonl")
        w["fetch"] = {"dataTimestamp": ts, "manifest_sha256": sha(Path(snap) / "manifest.json")}
    E = [r for r in old if r["results_posted"] < w["start"]]
    seen = {r["nct"] for r in E}
    T = [r for r in cand if w["start"] <= r["results_posted"] <= w["end"] and r["nct"] not in seen]
    if not dry:
        T = [r for r in T if r["nct"] not in {x["nct"] for x in old}]
    with open(out / "rows.jsonl", "w") as f:       # earlier + test; arms.py's cutoff = START splits them
        for r in E + sorted(T, key=lambda r: r["nct"]):
            f.write(json.dumps(r) + "\n")
    w.update(earlier=len(E), test=len(T))
    (out / "window.json").write_text(json.dumps(w, indent=1))
    print(json.dumps(w, indent=1))


def test_rows(out):
    w = window(out)
    return [r for r in jl(Path(out) / "rows.jsonl") if r["results_posted"] >= w["start"]]


# ---------------------------------------------------------------- registrations, stated

def cmd_regs(out, snap):
    w = window(out)
    if w["dry"]:
        shutil.copy(LOCKED_REGS, Path(out) / "registrations.json.gz"); return
    keep = {r["nct"] for r in test_rows(out)}
    regs, snap = {}, Path(snap)
    for pg in json.loads((snap / "manifest.json").read_text())["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            n = s["protocolSection"]["identificationModule"]["nctId"]
            if n in keep:
                regs[n] = A.registration(s)
    missing = keep - set(regs)
    assert not missing, f"no registration for {sorted(missing)[:5]}"
    (Path(out) / "registrations.json.gz").write_bytes(gzip.compress(json.dumps(regs, sort_keys=True).encode(), mtime=0))


def cmd_stated(out):
    w = window(out)
    d = Path(out) / "stated"
    if w["dry"]:
        d.mkdir(exist_ok=True)
        S = json.loads(LOCKED_STATED.read_text())
        (d / "stated.json").write_text(json.dumps({r["nct"]: S[r["nct"]] for r in test_rows(out)}, indent=1))
        return
    A.arm_stated(str(Path(out) / "rows.jsonl"), w["start"], str(Path(out) / "registrations.json.gz"), str(d))


# ---------------------------------------------------------------- base, registry, shrunk (+ Lean)

def cmd_arms(out):
    out, w = Path(out), window(out)
    rows = str(out / "rows.jsonl")
    A.arm_base(rows, w["start"], str(out / "base.json"))
    A.arm_reg(rows, w["start"], str(out / "reg.json"))
    E, T = A.load(rows, w["start"])
    q = json.dumps
    P = {}
    L = ["import Lewis2026", "", "namespace Organum.Fig2aFresh", "open Organum", "",
         "set_option maxRecDepth 200000 in", f"/-- earlier trials: the frozen 18 Dec rows posted before {w['start']}. -/",
         "def earlier : List TrialRecord := ["]
    L.append(",\n".join(f"  ⟨⟨{q(r['phase'])}, {q(r['condition'])}, {q(r['intervention'])}⟩, "
                         f"{'true' if r['excludes_null'] else 'false'}⟩" for r in E))
    L.append("]\n")
    for t in T:
        d = predict(E, t, M)
        P[t["nct"]] = {"p": float(d["p"]), "exact": f"{d['p'].numerator}/{d['p'].denominator}", "similar": d["n"], "h": d["h"]}
        x = f"⟨{q(t['phase'])}, {q(t['condition'])}, {q(t['intervention'])}⟩"
        h = Fraction(d["h"]).limit_denominator(1000)
        L += [f"/-- Organum's shrunk likelihood for {t['nct']}, with its width. -/",
              f"theorem r_{t['nct']} : shrunkRate earlier {x} {M} = {d['p'].numerator}/{d['p'].denominator} ∧ "
              f"similarCount earlier {x} = {d['n']} ∧ "
              f"WidthWithin ({d['p'].numerator}/{d['p'].denominator}) {d['n'] + M} ({h.numerator}/{h.denominator}) := by decide +kernel", ""]
    L.append("end Organum.Fig2aFresh")
    (out / "Fresh.lean").write_text("\n".join(L))
    (out / "shrunk.json").write_text(json.dumps(P, indent=1))
    print(json.dumps({"earlier": len(E), "test": len(T)}))


# ---------------------------------------------------------------- Opus inside Organum (+ Lean)

def fit_records(w):
    """(stated p, outcome, recognised) of the locked run's trials posted in [FIT_FROM, START)."""
    S = json.loads(LOCKED_STATED.read_text())
    R = [r for r in jl(FROZEN_ROWS) if w["fit_from"] <= r["results_posted"] < w["start"]]
    out = []
    for r in R:
        s = S[r["nct"]]
        out.append((Fraction(str(s["p"] if s["p"] is not None else 0.5)), int(r["excludes_null"]), s.get("recognised")))
    return out


def cmd_opus(out):
    out, w = Path(out), window(out)
    fit = fit_records(w)
    S = json.loads((out / "stated" / "stated.json").read_text())
    P, L = {}, ["import Lewis2026", "", "namespace Organum.Fig2aFreshOpus", "open Organum", "",
                f"def recognisedFrame : StatedFrame := {lean_frame(True)}",
                f"def unrecognisedFrame : StatedFrame := {lean_frame(False)}", "",
                f"/-- the locked run's stated answers and outcomes, trials posted {w['fit_from']} to before {w['start']}. -/",
                "def fit : List FramedRecord := [" + ", ".join(
                    f"⟨{'recognisedFrame' if r else 'unrecognisedFrame'}, {p.numerator}/{p.denominator}, {'true' if y else 'false'}⟩"
                    for p, y, r in fit if r is not None) + "]\n"]
    for t in test_rows(out):
        s = S[t["nct"]]
        p = Fraction(str(s["p"] if s["p"] is not None else 0.5))
        rec = s.get("recognised")
        if rec is None:                     # no frame: the pooled fit, reported as such
            v = adjusted([(a, b) for a, b, _ in fit], p); fr = None
        else:
            v = adjusted([(a, b) for a, b, r in fit if r is rec], p); fr = "recognisedFrame" if rec else "unrecognisedFrame"
            L.append(f"theorem f_{t['nct']} : adjustedIn {fr} fit ({p.numerator}/{p.denominator}) = "
                     f"{v.numerator}/{v.denominator} := by decide +kernel")
        P[t["nct"]] = {"p": float(v), "exact": f"{v.numerator}/{v.denominator}", "frame": fr}
    L.append("\nend Organum.Fig2aFreshOpus")
    (out / "FreshOpus.lean").write_text("\n".join(L))
    (out / "opus.json").write_text(json.dumps({"fit_trials": len(fit), "frame": FRAME, "predictions": P}, indent=1))


# ---------------------------------------------------------------- scoring

def logit(p):
    p = min(max(p, float(EPS)), 1 - float(EPS)); return math.log(p / (1 - p))


def cox(ps, ys):
    """Cox recalibration: fit y ~ a + b logit(p) by Newton; LR test of a = 0, b = 1 (2 df). Wald 95%
    intervals for a and b. None when the fit runs off (all one outcome, or separation)."""
    x = [logit(p) for p in ps]
    a = b = 0.0
    for _ in range(100):
        m = [1 / (1 + math.exp(-(a + b * xi))) for xi in x]
        g0 = sum(y - mi for y, mi in zip(ys, m)); g1 = sum((y - mi) * xi for y, mi, xi in zip(ys, m, x))
        w_ = [mi * (1 - mi) for mi in m]
        h00 = sum(w_); h01 = sum(wi * xi for wi, xi in zip(w_, x)); h11 = sum(wi * xi * xi for wi, xi in zip(w_, x))
        det = h00 * h11 - h01 * h01
        if det <= 1e-12:
            return None
        da, db = (h11 * g0 - h01 * g1) / det, (h00 * g1 - h01 * g0) / det
        a, b = a + da, b + db
        if abs(a) > 50 or abs(b) > 50:
            return None
        if max(abs(da), abs(db)) < 1e-10:
            break
    m = [min(max(1 / (1 + math.exp(-(a + b * xi))), 1e-12), 1 - 1e-12) for xi in x]
    q = [min(max(1 / (1 + math.exp(-xi)), 1e-12), 1 - 1e-12) for xi in x]
    ll = lambda pr: sum(y * math.log(p) + (1 - y) * math.log(1 - p) for p, y in zip(pr, ys))
    lr = 2 * (ll(m) - ll(q))
    w_ = [mi * (1 - mi) for mi in m]
    h00 = sum(w_); h01 = sum(wi * xi for wi, xi in zip(w_, x)); h11 = sum(wi * xi * xi for wi, xi in zip(w_, x))
    det = h00 * h11 - h01 * h01
    se_a, se_b = math.sqrt(h11 / det), math.sqrt(h00 / det)
    return {"intercept": a, "intercept_ci95": [a - 1.96 * se_a, a + 1.96 * se_a],
            "slope": b, "slope_ci95": [b - 1.96 * se_b, b + 1.96 * se_b],
            "lr": lr, "p": math.exp(-lr / 2)}          # chi-square, 2 df: survival = exp(-x/2)


def calib(ps, ys):
    d = report(ps, ys)
    d["cox_recalibration"] = cox(ps, ys)
    n = len(ps); gap = d["observed"] - d["mean_prediction"]; se = math.sqrt(sum(p * (1 - p) for p in ps)) / n
    d["observed_minus_mean_prediction"] = {"gap": gap, "ci95": [gap - 1.96 * se, gap + 1.96 * se]}
    return d


def check_lock(out):
    lock = HERE.parent / "runs/fig2a-fresh/LOCK.md"
    if not lock.exists() or "LOCKED by Thomas" not in lock.read_text():
        sys.exit("refused: runs/fig2a-fresh/LOCK.md is not LOCKED")
    L = json.loads((HERE.parent / "runs/fig2a-fresh/lock.json").read_text())
    bad = [f for f, h in L["files"].items() if sha(HERE.parent.parent / f) != h]
    if bad:
        sys.exit(f"refused: frozen files changed: {bad}")


def cmd_score(out):
    out, w = Path(out), window(out)
    if not w["dry"]:
        check_lock(out)
    T = test_rows(out)
    ids = [t["nct"] for t in T]; ys = [int(t["excludes_null"]) for t in T]
    S = json.loads((out / "stated" / "stated.json").read_text())
    rd = lambda f: json.loads((out / f).read_text())
    arms = {"organum_shrunk": [rd("shrunk.json")[i]["p"] for i in ids],
            "registry": [rd("reg.json")[i]["p"] for i in ids],
            "stated": [S[i]["p"] if S[i]["p"] is not None else 0.5 for i in ids],
            "opus_inside_organum": [rd("opus.json")["predictions"][i]["p"] for i in ids],
            "reference_locked_base_rate": [rd("base.json")[i]["p"] for i in ids]}
    rec = [S[i].get("recognised") for i in ids]
    groups = {"all": list(range(len(ids))), "recognised": [k for k, r in enumerate(rec) if r is True],
              "not_recognised": [k for k, r in enumerate(rec) if r is False],
              "flag_missing": [k for k, r in enumerate(rec) if r is None]}
    res = {"window": w, "n": len(ids), "stated_no_answer_counted_as_half": sum(S[i]["p"] is None for i in ids),
           "primary": {"what": "calibration of the shrunk rate on all test trials: Cox recalibration test (a = 0, b = 1, LR, 2 df)",
                       **(cox(arms["organum_shrunk"], ys) or {"fit": "did not converge"})},
           "calibration": {}, "accuracy": {}}
    for g, idx in groups.items():
        if len(idx) < 2:
            res["calibration"][g] = {"n": len(idx)}; continue
        yy = [ys[k] for k in idx]
        res["calibration"][g] = {a: calib([ps[k] for k in idx], yy) for a, ps in arms.items()}
    B = {a: [(p - y) ** 2 for p, y in zip(ps, ys)] for a, ps in arms.items()}
    for name, a, b, g in [("shrunk_minus_stated_not_recognised", "organum_shrunk", "stated", "not_recognised"),
                          ("shrunk_minus_stated_all", "organum_shrunk", "stated", "all"),
                          ("shrunk_minus_stated_recognised", "organum_shrunk", "stated", "recognised"),
                          ("opus_inside_minus_stated_all", "opus_inside_organum", "stated", "all"),
                          ("opus_inside_minus_stated_not_recognised", "opus_inside_organum", "stated", "not_recognised"),
                          ("shrunk_minus_registry_all", "organum_shrunk", "registry", "all")]:
        idx = groups[g]
        res["accuracy"][name] = paired([B[a][k] - B[b][k] for k in idx]) if len(idx) >= 2 else {"n": len(idx)}
        res["accuracy"][name]["n"] = len(idx)
    (out / "score.json").write_text(json.dumps(res, indent=1))
    p = res["primary"]
    print(json.dumps({"n": len(ids), "primary_cox_p": p.get("p"), "slope": p.get("slope"), "slope_ci95": p.get("slope_ci95"),
                      "groups": {g: len(i) for g, i in groups.items()}}, indent=1))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "rows":
        cmd_rows(a[1], dry=a[3:5]) if len(a) > 2 and a[2] == "--dry" else cmd_rows(a[1], a[2])
    elif a[0] == "regs":
        cmd_regs(a[1], a[2] if len(a) > 2 else None)
    elif a[0] == "stated":
        cmd_stated(a[1])
    elif a[0] == "arms":
        cmd_arms(a[1])
    elif a[0] == "opus":
        cmd_opus(a[1])
    elif a[0] == "score":
        cmd_score(a[1])
