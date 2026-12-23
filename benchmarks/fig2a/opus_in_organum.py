"""Fig. 2(a), exploratory (asked 2026-12-22): the model inside Organum. No new model calls.

Each saved stated answer of the locked run (runs/fig2a/stated) is an observation. Organum's
prediction for a trial is Lewis2026.adjusted: among the other fold's trials whose stated answer
falls in the same fifth of [0, 1], (excluded + 1) / (count + 2). Two folds, by a seeded draw
(seed 20261222); each fold is predicted only from the other, so every one of the 185 trials is
scored on data it was not fitted on. Frame of every certificate: this model (claude-opus-5-5),
this prompt (stated.md, anonymised record), this kind of trial (the 2(a) frame).

    python opus_in_organum.py split ROWS STATED.json SPLIT.json    fix the folds
    python opus_in_organum.py lean  ROWS STATED.json SPLIT.json OUT.lean
    python opus_in_organum.py score ROWS STATED.json SPLIT.json SHRUNK.json REG.json OUT.json
    python opus_in_organum.py frames-lean ROWS STATED.json SPLIT.json OUT.lean
    python opus_in_organum.py frames ROWS STATED.json SPLIT.json SHRUNK.json REG.json OUT.json OUT.lean
"""
import json, random, sys
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from arms import load  # noqa: E402
from calibration import report  # noqa: E402

SEED = 20261222


def band(p):
    return 0 if p < Fraction(1, 5) else 1 if p < Fraction(2, 5) else 2 if p < Fraction(3, 5) else 3 if p < Fraction(4, 5) else 4


def adjusted(fit, p):
    l = [r for r in fit if band(r[0]) == band(p)]
    return Fraction(sum(r[1] for r in l) + 1, len(l) + 2)


def records(rows, stated):
    _, T = load(rows, "2026-07-01")
    S = json.loads(Path(stated).read_text())
    return [(t["nct"], Fraction(str(S[t["nct"]]["p"] if S[t["nct"]]["p"] is not None else 0.5)),
             int(t["excludes_null"]), S[t["nct"]].get("recognised")) for t in T]


def folds(split):
    return json.loads(Path(split).read_text())["folds"]


def predictions(R, F):
    out = {}
    for k in (0, 1):
        fit = [(p, y) for n, p, y, _ in R if F[n] != k]
        for n, p, y, rec in R:
            if F[n] == k:
                out[n] = adjusted(fit, p)
    return out


FRAME = {"model": "claude-opus-5-5 (claude CLI 2.1.353)", "prompt": "fig2a/stated.md sha256 0d28d3a80d8f00d4",
         "record": "arms.registration (anonymised registration record)",
         "trials": "Fig. 2(a) frame: completed interventional Phase 2-4, results first posted 2026-07-01..2026-12-18",
         "outcome": "first primary two-group two-sided 95% CI excludes the null (extract.py)"}


def lean_frame(rec):
    q = json.dumps
    return ("⟨" + ", ".join(q(FRAME[k]) for k in ("model", "prompt", "record", "trials", "outcome")) +
            f", {'true' if rec else 'false'}⟩")


def frames(R, F, shr, reg, out_json, out_lean):
    """Separately labelled analysis (Thoma: the frame must be equivalent). Recognised and not
    recognised are separate frames; each trial is predicted only from the other fold's trials of
    its own frame. Every arm is scored on the same trials."""
    P = {}
    for k in (0, 1):
        for rec in (True, False):
            fit = [(p, y) for n, p, y, r in R if F[n] != k and r is rec]
            for n, p, y, r in R:
                if F[n] == k and r is rec:
                    P[n] = adjusted(fit, p)
    L = ["import Lewis2026", "", "namespace Organum.Fig2aOpusFrames", "open Organum", "",
         f"def recognisedFrame : StatedFrame := {lean_frame(True)}",
         f"def unrecognisedFrame : StatedFrame := {lean_frame(False)}", ""]
    for k in (0, 1):
        fit = [(p, y, r) for n, p, y, r in R if F[n] != k]
        L.append(f"def fitFor{k} : List FramedRecord := [" + ", ".join(
            f"⟨{'recognisedFrame' if r else 'unrecognisedFrame'}, {p.numerator}/{p.denominator}, {'true' if y else 'false'}⟩"
            for p, y, r in fit) + "]\n")
        for n, p, y, r in R:
            if F[n] == k:
                q = P[n]
                fr = "recognisedFrame" if r else "unrecognisedFrame"
                L.append(f"theorem f_{n} : adjustedIn {fr} fitFor{k} ({p.numerator}/{p.denominator}) = "
                         f"{q.numerator}/{q.denominator} := by decide +kernel")
    for rec, fr in ((True, "recognisedFrame"), (False, "unrecognisedFrame")):
        sc = [(n, y) for n, p, y, r in R if r is rec]
        mb = sum((P[n] - y) ** 2 for n, y in sc) / len(sc)
        L.append(f"\n/-- held-out mean Brier of the framed adjusted predictions, frame {fr}. -/")
        L.append(f"theorem brier_{fr} : meanBrier [" + ", ".join(
            f"({P[n].numerator}/{P[n].denominator}, {'true' if y else 'false'})" for n, y in sc) +
            f"] = {mb.numerator}/{mb.denominator} := by decide +kernel")
    L.append("\nend Organum.Fig2aOpusFrames")
    Path(out_lean).write_text("\n".join(L))
    if out_json is None:
        return
    rng = random.Random(SEED)
    res = {"exploratory": True, "frame": FRAME, "frames": {}}
    for key, rec in (("not_recognised", False), ("recognised", True), ("pooled", None)):
        idx = [i for i, x in enumerate(R) if rec is None or x[3] is rec]
        ys = [R[i][2] for i in idx]
        arms = {"organum_framed_adjusted_opus": [float(P[R[i][0]]) for i in idx],
                "raw_stated": [float(R[i][1]) for i in idx],
                "organum_shrunk_rate": [shr[R[i][0]]["p"] for i in idx], "registry": [reg[R[i][0]]["p"] for i in idx]}
        d = {a: report(ps, ys) for a, ps in arms.items()}
        for a, ps in arms.items():
            b = [(p - y) ** 2 for p, y in zip(ps, ys)]
            bt = sorted(sum(b[rng.randrange(len(b))] for _ in b) / len(b) for _ in range(5000))
            d[a]["brier_ci95"] = [bt[124], bt[4874]]
        res["frames"][key] = d
    Path(out_json).write_text(json.dumps(res, indent=1))


def main():
    mode = sys.argv[1]
    if mode == "split":
        R = records(sys.argv[2], sys.argv[3])
        ids = sorted(n for n, *_ in R)
        random.Random(SEED).shuffle(ids)
        Path(sys.argv[4]).write_text(json.dumps({"seed": SEED, "folds": {n: i % 2 for i, n in enumerate(ids)}}, indent=1))
        return
    R = records(sys.argv[2], sys.argv[3])
    F = folds(sys.argv[4])
    P = predictions(R, F)
    if mode in ("frames-lean", "frames"):
        shr = json.loads(Path(sys.argv[5]).read_text()) if mode == "frames" else None
        reg = json.loads(Path(sys.argv[6]).read_text()) if mode == "frames" else None
        return frames(R, F, shr, reg, sys.argv[7] if mode == "frames" else None,
                      sys.argv[8] if mode == "frames" else sys.argv[5])
    if mode == "lean":
        L = ["import Lewis2026", "", "namespace Organum.Fig2aOpus", "open Organum", ""]
        for k in (0, 1):
            fit = [(p, y) for n, p, y, _ in R if F[n] != k]
            L.append(f"/-- the stated answers and outcomes of the trials not in fold {k}. -/")
            L.append(f"def fitFor{k} : List StatedRecord := [" + ", ".join(
                f"⟨{p.numerator}/{p.denominator}, {'true' if y else 'false'}⟩" for p, y in fit) + "]\n")
            sc = [(n, p, y) for n, p, y, _ in R if F[n] == k]
            for n, p, y in sc:
                q = P[n]
                L.append(f"theorem a_{n} : adjusted fitFor{k} ({p.numerator}/{p.denominator}) = {q.numerator}/{q.denominator} := by decide +kernel")
            mb = sum((P[n] - y) ** 2 for n, p, y in sc) / len(sc)
            L.append(f"\n/-- held-out mean Brier of the adjusted predictions on fold {k}. -/")
            L.append(f"theorem brier_fold{k} : meanBrier [" + ", ".join(
                f"({P[n].numerator}/{P[n].denominator}, {'true' if y else 'false'})" for n, p, y in sc) +
                f"] = {mb.numerator}/{mb.denominator} := by decide +kernel\n")
        L.append("end Organum.Fig2aOpus")
        Path(sys.argv[5]).write_text("\n".join(L))
        return
    # score
    shr, reg = json.loads(Path(sys.argv[5]).read_text()), json.loads(Path(sys.argv[6]).read_text())
    ys = [y for _, _, y, _ in R]
    arms = {"organum_adjusted_opus": [float(P[n]) for n, *_ in R], "raw_stated": [float(p) for _, p, _, _ in R],
            "organum_shrunk_rate": [shr[n]["p"] for n, *_ in R], "registry": [reg[n]["p"] for n, *_ in R]}
    res = {"exploratory": True, "n": len(R), "arms": {a: report(ps, ys) for a, ps in arms.items()}}
    rng = random.Random(SEED)
    B = {a: [(p - y) ** 2 for p, y in zip(ps, ys)] for a, ps in arms.items()}
    for a in arms:
        if a == "organum_adjusted_opus":
            continue
        d = [x - z for x, z in zip(B["organum_adjusted_opus"], B[a])]
        bt = sorted(sum(d[rng.randrange(len(d))] for _ in d) / len(d) for _ in range(5000))
        res["adjusted_minus_" + a] = {"mean": sum(d) / len(d), "ci95": [bt[124], bt[4874]]}
    for key, val in (("recognised", True), ("not_recognised", False)):
        idx = [i for i, r in enumerate(R) if r[3] is val]
        res["split_" + key] = {a: report([ps[i] for i in idx], [ys[i] for i in idx]) for a, ps in arms.items()}
    res["bands"] = {}
    for b in range(5):
        idx = [i for i, r in enumerate(R) if band(r[1]) == b]
        if idx:
            res["bands"][b] = {"n": len(idx), "mean_stated": sum(float(R[i][1]) for i in idx) / len(idx),
                               "observed": sum(ys[i] for i in idx) / len(idx),
                               "mean_adjusted": sum(float(P[R[i][0]]) for i in idx) / len(idx)}
    Path(sys.argv[7]).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
