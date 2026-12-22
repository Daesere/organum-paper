"""How often the complexity test's pass rule passes, on the real task set, for known true curves.
python cx_passrule_sim.py TASKS.json REPS  (synthetic prompt-only answers only; no model calls)"""
import json, sys
import numpy as np
import cx_fit as F

D = json.load(open(sys.argv[1]))
reps = int(sys.argv[2])
X = [x for x in D["tasks"]]
C = np.array([x["c_all"] for x in X], float)
near = np.array([x["near"] for x in X], float)
lv = np.array([x["level"] for x in X])
F.BOOT = 200
TRUE = {"geometric e=4e-4": (1 - 4e-4) ** C,
        "geometric e=1e-4": (1 - 1e-4) ** C,
        "logistic, midpoint 800": 1 / (1 + np.exp(-3 * (np.log(800) - np.log(C)))),
        "flat 0.8": np.full(len(C), 0.8),
        "near misses only (0.95 x 0.8^near)": 0.95 * 0.8 ** near}
rng = np.random.default_rng(7)
print("true curve | geometric predicts: old rule (<=1 miss per test), new (<=1 of 6) | logistic predicts new"
      " | staging passes (new rule and beats flat by 2)")
for name, p in TRUE.items():
    old = new = lnew = stage = 0
    for _ in range(reps):
        y = (rng.random(len(p)) < p).astype(float)
        r = F.fit_model(C, y, lv)
        g = r["geometric"]
        old += g["interpolation"]["misses"] <= 1 and g["extrapolation"]["misses"] <= 1
        new += g["predicts"]
        lnew += r["logistic"]["predicts"]
        stage += r["curve_passes"]
    print(f"{name:38s} | {old / reps:.2f} {new / reps:.2f} | {lnew / reps:.2f} | {stage / reps:.2f}", flush=True)
