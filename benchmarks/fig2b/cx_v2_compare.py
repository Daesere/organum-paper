"""Score of the Haiku repeat on corrected records (pre-registered in runs/fig2b-cx-v2/LOCK.md).

    python cx_v2_compare.py ../runs/fig2b-cx-v2 OUT.json

Per arm: right, wrong answers accepted, abstentions (and wrong abstentions), scored by scale.judge exactly
as in the locked run. Planned comparisons, paired on the same tasks: gated against alone, gated against
self-check, each as a difference in right answers with a 95% interval for paired proportions and an exact
two-sided McNemar test. The size curve is not tested again.
"""
import json, math, sys
from pathlib import Path

from scipy.stats import binomtest

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scale import judge  # noqa: E402

M = "claude-haiku-5-5"


def paired(a, b):
    n = len(a)
    up = sum(x and not y for x, y in zip(a, b))
    down = sum(y and not x for x, y in zip(a, b))
    d = (up - down) / n
    se = math.sqrt(max(up + down - (up - down) ** 2 / n, 0)) / n
    p = binomtest(min(up, down), up + down).pvalue if up + down else 1.0
    return {"tasks": n, "difference_right": up - down, "difference_points": round(100 * d, 1),
            "ci95_points": [round(100 * (d - 1.96 * se), 1), round(100 * (d + 1.96 * se), 1)],
            "first_only_right": up, "second_only_right": down, "mcnemar_p": p}


def main(root, out):
    root = Path(root)
    D = json.loads((root / "tasks.json").read_text())
    lvs, per, _ = D["stages"][M]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    acts = {a: json.loads((root / f"{a}-{M}" / "actions.json").read_text()) for a in ("prompt", "selfcheck", "gated")}
    J = {a: [judge(x, acts[a][x["id"]]["final"]) for x in X] for a in acts}
    res = {"note": "repeat on corrected records; reported beside the locked run, never in its place", "tasks": len(X), "arms": {}}
    for a, v in J.items():
        res["arms"][a] = {"right": sum(j["right"] for j in v), "accepted_wrong": sum(j["accepted"] and not j["right"] for j in v),
                          "abstained": sum(not j["accepted"] for j in v),
                          "abstained_wrongly": sum((not j["accepted"]) and not j["right"] for j in v)}
    r = {a: [j["right"] for j in v] for a, v in J.items()}
    res["gated_vs_alone"] = paired(r["gated"], r["prompt"])
    res["gated_vs_selfcheck"] = paired(r["gated"], r["selfcheck"])
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
