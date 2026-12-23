"""Fig. 2(a) past-trials test (runs/fig2a-past/LOCK-draft.md). Two parts, one lock, one scoring run.

Part A, the corrected Organum rate on trials nothing has scored yet. Every usable trial of the frozen
18 Dec rows with results first posted from 2012-01-01 to 2023-06-30, in half-year windows. A trial is
predicted by Lewis2026.shrunkRate (M = 50, phase > condition > intervention, as frozen) from the trials
posted before its window opens. No earlier script scored any of these trials (they were only ever
fitting data for later windows). No model is involved.

Part B, an older model's own stated answers. claude-opus-4-6 (training data to August 2025) on the
trials with results first posted from 2025-09-01 to 2026-12-18, less the 30 trials the stated prompt was
developed on. Same prompt (stated.md v2), same anonymised record, same recognition flag. "Opus 4.6
inside Organum" is Lewis2026.adjustedIn, by 2-fold cross-fit (seeded) within each recognition frame.

    python past.py regs    OUT SNAP_2026-12-18     # anonymised records of the Part B trials (here)
    python past.py shrunk  OUT                     # Part A predictions + Lean, one file per window (here)
    python past.py stated  OUT [--smoke 3] [--workers 4]   # Part B calls, resumable,, Thomas's machine (claude CLI signed in)
    python past.py opus    OUT                     # Part B cross-fit + Lean (here)
    lake env lean OUT/lean/*.lean                  # from the repo root, every certificate
    python past.py score   OUT                     # refuses unless LOCK.md is LOCKED and files unchanged
"""
import gzip, hashlib, json, random, sys, time
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parent / "reader"))
import arms as A  # noqa: E402
from retest import predict  # noqa: E402
from opus_in_organum import adjusted  # noqa: E402
from fresh import calib, cox, paired, sha, jl  # noqa: E402

ROWS = HERE / "rows.jsonl"
ROWS_SHA = "c9ef9f54"
DEV30 = HERE.parent / "runs/fig2a-dev/dev30.json"
LOCK = HERE.parent / "runs/fig2a-past"
M = 50
A_FROM, A_TO = "2012-01-01", "2023-07-01"           # Part A: posted in [A_FROM, A_TO)
B_FROM, B_TO = "2025-09-01", "2026-12-18"           # Part B: posted in [B_FROM, B_TO]
MODEL = "claude-opus-4-6"
PRICE = (5e-6, 25e-6, 6.25e-6, 0.50e-6)            # input, output, cache write, cache read (USD per token)
SEED = 20261223


def rows():
    assert sha(ROWS).startswith(ROWS_SHA), "the frozen 18 Dec rows changed"
    return jl(ROWS)


def windows():
    out, y, h = [], 2012, 1
    while f"{y}-{'01' if h == 1 else '07'}-01" < A_TO:
        a = f"{y}-{'01' if h == 1 else '07'}-01"
        y2, h2 = (y, 2) if h == 1 else (y + 1, 1)
        out.append((a, f"{y2}-{'01' if h2 == 1 else '07'}-01")); y, h = y2, h2
    return out


def part_b_rows():
    dev = set(json.loads(DEV30.read_text()))
    return sorted((r for r in rows() if B_FROM <= r["results_posted"] <= B_TO and r["nct"] not in dev), key=lambda r: r["nct"])


# ---------------------------------------------------------------- Part A

def cmd_shrunk(out):
    out = Path(out); (out / "lean").mkdir(parents=True, exist_ok=True)
    R, q, P = rows(), json.dumps, {}
    for k, (a, b) in enumerate(windows()):
        E = [r for r in R if r["results_posted"] < a]
        W = [r for r in R if a <= r["results_posted"] < b]
        L = ["import Lewis2026", "", f"namespace Organum.Fig2aPast.W{k:02d}", "open Organum", "",
             "set_option maxRecDepth 200000 in", f"/-- earlier trials: results first posted before {a}. -/",
             "def earlier : List TrialRecord := ["]
        L.append(",\n".join(f"  ⟨⟨{q(r['phase'])}, {q(r['condition'])}, {q(r['intervention'])}⟩, "
                             f"{'true' if r['excludes_null'] else 'false'}⟩" for r in E))
        L.append("]\n")
        for t in W:                       # registry fields only; the outcome is not read here
            d = predict(E, t, M)
            x = f"⟨{q(t['phase'])}, {q(t['condition'])}, {q(t['intervention'])}⟩"
            P[t["nct"]] = {"p": float(d["p"]), "exact": f"{d['p'].numerator}/{d['p'].denominator}", "similar": d["n"], "window": a}
            L.append(f"theorem r_{t['nct']} : shrunkRate earlier {x} {M} = {d['p'].numerator}/{d['p'].denominator} := by decide +kernel")
        L.append(f"\nend Organum.Fig2aPast.W{k:02d}")
        (out / "lean" / f"PastW{k:02d}.lean").write_text("\n".join(L))
        print(a, b, "earlier", len(E), "window", len(W), file=sys.stderr)
    (out / "shrunk.json").write_text(json.dumps(P, indent=1))
    print(json.dumps({"windows": len(windows()), "trials": len(P)}))


# ---------------------------------------------------------------- Part B

def cmd_regs(out, snap):
    out, snap = Path(out), Path(snap); out.mkdir(parents=True, exist_ok=True)
    keep, regs = {r["nct"] for r in part_b_rows()}, {}
    for pg in json.loads((snap / "manifest.json").read_text())["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            n = s["protocolSection"]["identificationModule"]["nctId"]
            if n in keep:
                regs[n] = A.registration(s)
    assert set(regs) == keep, f"missing {sorted(keep - set(regs))[:5]}"
    (out / "registrations.json.gz").write_bytes(gzip.compress(json.dumps(regs, sort_keys=True).encode(), mtime=0))
    print(json.dumps({"trials": len(regs)}))


BACKOFF = [30, 120, 300]   # seconds between retries of a failed call


def cmd_stated(out, smoke=None, workers=4):
    """Resumable and parallel: one saved file per call (written atomically, only after a good reply),
    a rerun skips saved calls. A transient failure is retried with backoff and never saved; a
    usage-limit notice or a wrong served model stops the run, keeping every finished call."""
    import os, threading, subprocess
    from concurrent.futures import ThreadPoolExecutor, as_completed
    import llm
    out = Path(out); d = out / "stated" / "calls"; d.mkdir(parents=True, exist_ok=True)
    records = json.loads(gzip.decompress((out / "registrations.json.gz").read_bytes()))
    prompt = (HERE / "stated.md").read_text()
    client = llm.LLM("sub", effort="high")
    ids = [r["nct"] for r in part_b_rows()]
    if smoke:
        ids, workers = ids[:int(smoke)], 1
    stop, lock = threading.Event(), threading.Lock()

    def one(n):
        f = d / f"{n}.json"
        if f.exists():
            return
        for k in range(len(BACKOFF) + 1):
            if stop.is_set():
                raise RuntimeError("run stopping")
            try:
                text, usage = client.call(MODEL, prompt, [{"role": "user", "content": "```json\n" + json.dumps(records[n], indent=1) + "\n```"}])
                break
            except llm.UsageLimit:
                stop.set(); raise
            except (RuntimeError, OSError, ValueError, subprocess.SubprocessError):
                if k == len(BACKOFF):
                    stop.set(); raise
                time.sleep(BACKOFF[k])
        served = usage.get("served_model")
        if not served or any(MODEL not in x for x in served):
            stop.set(); raise SystemExit(f"refused: asked for {MODEL}, served {served}")
        r = {"text": text, "usage": usage, "usd": sum(usage.get(k, 0) * c for k, c in zip(llm.USAGE, PRICE))}
        tmp = f.with_suffix(".tmp"); tmp.write_text(json.dumps(r, indent=1)); os.replace(tmp, f)
        with lock:
            print(n, "saved", file=sys.stderr)

    failure = None
    with ThreadPoolExecutor(workers) as ex:
        futs = {ex.submit(one, n): n for n in ids}
        for fu in as_completed(futs):
            try:
                fu.result()
            except BaseException as e:      # UsageLimit is a BaseException
                failure = failure or f"{futs[fu]}: {type(e).__name__}: {e}"
                stop.set()
    preds = {}
    for n in ids:
        f = d / f"{n}.json"
        if not f.exists():
            continue
        r = json.loads(f.read_text())
        try:
            j = llm.parse_json(r["text"]); p = float(j["p"]); p = p if 0 <= p <= 1 else None
            rec = j.get("recognised"); rec = rec if isinstance(rec, bool) else None
        except (ValueError, KeyError, TypeError, AttributeError):
            p, rec = None, None
        preds[n] = {"p": p, "recognised": rec, "usd": r["usd"]}
    summary = {"asked": len(ids), "saved": len(preds), "no answer": sum(v["p"] is None for v in preds.values()),
               "recognised": sum(v["recognised"] is True for v in preds.values()),
               "usd": round(sum(v["usd"] for v in preds.values()), 3), "client": client.version, "smoke": bool(smoke)}
    print(json.dumps(summary))
    if failure:
        sys.exit(f"STOPPED ({failure}). Saved calls are kept; run the same command again to resume.")
    if not smoke and len(preds) == len(ids):
        (out / "stated" / "stated.json").write_text(json.dumps(preds, indent=1))


FRAME = {"model": f"{MODEL} (claude CLI)", "prompt": "fig2a/stated.md (v2)", "record": "arms.registration (anonymised)",
         "trials": f"Fig. 2(a) frame: completed interventional Phase 2-4, results first posted {B_FROM}..{B_TO}",
         "outcome": "first primary two-group two-sided 95% CI excludes the null (extract.py)"}


def frame_lean(rec):
    return "⟨" + ", ".join(json.dumps(FRAME[k]) for k in ("model", "prompt", "record", "trials", "outcome")) + f", {'true' if rec else 'false'}⟩"


def cmd_opus(out):
    out = Path(out)
    S = json.loads((out / "stated" / "stated.json").read_text())
    B = part_b_rows()
    ids = sorted(r["nct"] for r in B); random.Random(SEED).shuffle(ids)
    fold = {n: i % 2 for i, n in enumerate(ids)}
    Rr = [(r["nct"], Fraction(str(S[r["nct"]]["p"] if S[r["nct"]]["p"] is not None else 0.5)), int(r["excludes_null"]),
           S[r["nct"]]["recognised"]) for r in B]
    L = ["import Lewis2026", "", "namespace Organum.Fig2aPastOpus", "open Organum", "",
         f"def recognisedFrame : StatedFrame := {frame_lean(True)}", f"def unrecognisedFrame : StatedFrame := {frame_lean(False)}", ""]
    P = {}
    for k in (0, 1):
        fit = [(p, y, r) for n, p, y, r in Rr if fold[n] != k and r is not None]
        L.append(f"def fitFor{k} : List FramedRecord := [" + ", ".join(
            f"⟨{'recognisedFrame' if r else 'unrecognisedFrame'}, {p.numerator}/{p.denominator}, {'true' if y else 'false'}⟩"
            for p, y, r in fit) + "]\n")
        for n, p, y, r in Rr:
            if fold[n] != k:
                continue
            if r is None:                  # no recognition answer: pooled fit, no certificate, counted
                v = adjusted([(a, b) for a, b, _ in fit], p)
            else:
                v = adjusted([(a, b) for a, b, rr in fit if rr is r], p)
                fr = "recognisedFrame" if r else "unrecognisedFrame"
                L.append(f"theorem f_{n} : adjustedIn {fr} fitFor{k} ({p.numerator}/{p.denominator}) = {v.numerator}/{v.denominator} := by decide +kernel")
            P[n] = {"p": float(v), "exact": f"{v.numerator}/{v.denominator}", "fold": k, "frame_known": r is not None}
    L.append("\nend Organum.Fig2aPastOpus")
    (out / "lean").mkdir(exist_ok=True)
    (out / "lean" / "PastOpus.lean").write_text("\n".join(L))
    (out / "opus.json").write_text(json.dumps({"seed": SEED, "frame": FRAME, "predictions": P}, indent=1))


# ---------------------------------------------------------------- scoring (once, after the lock)

def check_lock():
    t = (LOCK / "LOCK.md").read_text() if (LOCK / "LOCK.md").exists() else ""
    if "LOCKED by Thomas" not in t:
        sys.exit("refused: runs/fig2a-past/LOCK.md is not LOCKED")
    L = json.loads((LOCK / "lock.json").read_text())
    bad = [f for f, h in L["files"].items() if sha(HERE.parent.parent / f) != h]
    if bad:
        sys.exit(f"refused: frozen files changed: {bad}")


def cmd_score(out):
    check_lock()
    out = Path(out); R = {r["nct"]: r for r in rows()}
    res = {"part_a": {}, "part_b": {}}
    # Part A: primary
    Sh = json.loads((out / "shrunk.json").read_text())
    ids = sorted(Sh); ys = [int(R[i]["excludes_null"]) for i in ids]; ps = [Sh[i]["p"] for i in ids]
    res["part_a"]["primary"] = {"what": f"shrunk rate, trials posted {A_FROM} to before {A_TO}: Cox recalibration (a = 0, b = 1, LR, 2 df)",
                                **(cox(ps, ys) or {"fit": "did not converge"})}
    res["part_a"]["calibration"] = calib(ps, ys)
    by = {}
    for i in ids:
        by.setdefault(Sh[i]["window"][:4], []).append(i)
    res["part_a"]["by_year"] = {y: {"n": len(v), **{k: c for k, c in (cox([Sh[i]["p"] for i in v], [int(R[i]["excludes_null"]) for i in v]) or {}).items()}}
                                for y, v in sorted(by.items())}
    # Part B
    S = json.loads((out / "stated" / "stated.json").read_text())
    O = json.loads((out / "opus.json").read_text())["predictions"]
    ids = [r["nct"] for r in part_b_rows()]; ys = [int(R[i]["excludes_null"]) for i in ids]
    arms = {"opus46_inside_organum": [O[i]["p"] for i in ids],
            "opus46_stated": [S[i]["p"] if S[i]["p"] is not None else 0.5 for i in ids]}
    rec = [S[i]["recognised"] for i in ids]
    groups = {"all": list(range(len(ids))), "not_recognised": [k for k, r in enumerate(rec) if r is False],
              "recognised": [k for k, r in enumerate(rec) if r is True], "flag_missing": [k for k, r in enumerate(rec) if r is None]}
    comp = json.loads((LOCK / "completion.json").read_text())   # primary completion date, 18 Dec snapshot
    groups["completed_after_cutoff"] = [k for k, i in enumerate(ids) if (comp.get(i) or "") >= "2025-09"]
    groups["completed_before_cutoff"] = [k for k, i in enumerate(ids) if (comp.get(i) or "") < "2025-09"]
    res["part_b"]["primary"] = {"what": "Opus 4.6 inside Organum, all Part B trials: Cox recalibration (a = 0, b = 1, LR, 2 df)",
                                **(cox(arms["opus46_inside_organum"], ys) or {"fit": "did not converge"})}
    res["part_b"]["n"] = len(ids)
    res["part_b"]["no_answer_counted_as_half"] = sum(S[i]["p"] is None for i in ids)
    res["part_b"]["calibration"] = {g: ({a: calib([v[k] for k in idx], [ys[k] for k in idx]) for a, v in arms.items()} if len(idx) >= 2 else {"n": len(idx)})
                                    for g, idx in groups.items()}
    Bq = {a: [(p - y) ** 2 for p, y in zip(v, ys)] for a, v in arms.items()}
    res["part_b"]["accuracy_inside_minus_stated"] = {g: ({**paired([Bq["opus46_inside_organum"][k] - Bq["opus46_stated"][k] for k in idx]), "n": len(idx)} if len(idx) >= 2 else {"n": len(idx)})
                                                     for g, idx in groups.items()}
    (out / "score.json").write_text(json.dumps(res, indent=1))
    print(json.dumps({"part_a": {k: res["part_a"]["primary"].get(k) for k in ("p", "slope", "slope_ci95", "intercept")},
                      "part_b": {k: res["part_b"]["primary"].get(k) for k in ("p", "slope", "slope_ci95", "intercept")}}, indent=1))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "regs":
        cmd_regs(a[1], a[2])
    elif a[0] == "shrunk":
        cmd_shrunk(a[1])
    elif a[0] == "stated":
        o = dict(zip(a[2::2], a[3::2]))
        cmd_stated(a[1], o.get("--smoke"), int(o.get("--workers", 4)))
    elif a[0] == "opus":
        cmd_opus(a[1])
    elif a[0] == "score":
        cmd_score(a[1])
