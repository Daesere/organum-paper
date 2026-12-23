"""Part A of the past-trials test, scored on its own (Part B's answers come later from Thomas's machine).
Runs past.py's own lock check and exactly its Part A block (same functions, same order); deterministic,
so `past.py score` after Part B gives the same Part A numbers. Logged in runs/fig2a-past/deviations.md.

    python past_score_a.py OUT
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import past as P

out = Path(sys.argv[1]); P.check_lock()
R = {r["nct"]: r for r in P.rows()}
res = {}
Sh = json.loads((out / "shrunk.json").read_text())
ids = sorted(Sh); ys = [int(R[i]["excludes_null"]) for i in ids]; ps = [Sh[i]["p"] for i in ids]
res["primary"] = {"what": f"shrunk rate, trials posted {P.A_FROM} to before {P.A_TO}: Cox recalibration (a = 0, b = 1, LR, 2 df)",
                  **(P.cox(ps, ys) or {"fit": "did not converge"})}
res["calibration"] = P.calib(ps, ys)
by = {}
for i in ids:
    by.setdefault(Sh[i]["window"][:4], []).append(i)
res["by_year"] = {y: {"n": len(v), **{k: c for k, c in (P.cox([Sh[i]["p"] for i in v], [int(R[i]["excludes_null"]) for i in v]) or {}).items()}}
                  for y, v in sorted(by.items())}
(out / "score_part_a.json").write_text(json.dumps(res, indent=1))
c = res["calibration"]
print(json.dumps({"n": len(ids), **{k: res["primary"][k] for k in ("p", "slope", "slope_ci95", "intercept", "intercept_ci95")},
                  "gap": c["observed_minus_mean_prediction"], "spiegelhalter_p": c["spiegelhalter_p"], "reliability": c["reliability"],
                  "brier": c["brier"], "mean_p": c["mean_prediction"], "observed": c["observed"]}, indent=1))
