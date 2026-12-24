"""Fig. 2(b) complexity test, REPEAT ON CORRECTED RECORDS (not the locked run; reported beside it).
The locked run's 360 tasks (same ids, pools, steps, prompts and arms), with every record replaced by its row
in arms-v2.jsonl (ae_groups.py: corrected adverse-event groups) and every reference answer derived again.
No task is regenerated or selected, except by the rule fixed here before any model call:

  UNUSABLE RULE: a task is left out only if its reference answer can no longer be stated, i.e. a top-k
  step now has a tie at its boundary (scale.reference returns None). Every other task is kept as it is,
  whatever its new size, near misses or answer (an abstention included).

    python cx_v2.py ../runs/fig2b-cx/tasks.json arms-v2.jsonl ../runs/fig2b-cx-v2/tasks.json ../runs/fig2b-cx-v2/shift.json
"""
import collections, json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from cx import c_all, c_crit, near_misses  # noqa: E402
from reference import rid  # noqa: E402
from scale import reference  # noqa: E402

M = "claude-haiku-5-5"


def main(old_file, arms_file, out, shift_out):
    D = json.loads(Path(old_file).read_text())
    V = {rid(r): r for r in map(json.loads, open(arms_file))}
    A = {i: V[i] for i in D["arms"]}
    lvs, per, _ = D["stages"][M]
    X, dropped, rows = [], [], []
    for x in D["tasks"]:
        ref = reference([tuple(s) for s in x["steps"]], [A[i] for i in x["pool"]])
        if ref is None:
            dropped.append(x["id"])
            continue
        y = dict(x, reference=ref, c_all=c_all(x["steps"], x["pool"], ref), c_crit=c_crit(x["steps"], x["pool"], ref, A),
                 near=near_misses(x["steps"], x["pool"], ref, A), locked={k: x[k] for k in ("reference", "c_all", "c_crit", "near")})
        X.append(y)
        if x["level"] in lvs and x["rank"] < per:
            rows.append(y)
    n = len(rows)
    ab_old = sum("abstain" in y["locked"]["reference"][-1] for y in rows)
    ab_new = sum("abstain" in y["reference"][-1] for y in rows)
    ratio = sorted(y["c_all"] / y["locked"]["c_all"] for y in rows)
    out_band = sum(not (y["level"] / 1.15 <= y["c_all"] <= y["level"] * 1.15) for y in rows)
    by_level = {}
    for lv in lvs:
        v = [y for y in rows if y["level"] == lv]
        by_level[lv] = {"tasks": len(v), "mean_c_all_locked": round(sum(y["locked"]["c_all"] for y in v) / len(v), 1),
                        "mean_c_all_now": round(sum(y["c_all"] for y in v) / len(v), 1),
                        "mean_near_locked": round(sum(y["locked"]["near"] for y in v) / len(v), 2),
                        "mean_near_now": round(sum(y["near"] for y in v) / len(v), 2),
                        "abstain_right_locked": sum("abstain" in y["locked"]["reference"][-1] for y in v),
                        "abstain_right_now": sum("abstain" in y["reference"][-1] for y in v)}
    shift = {"tasks_in_haiku_stage": n, "dropped_by_rule": dropped,
             "reference_changed": sum(y["reference"] != y["locked"]["reference"] for y in rows),
             "final_answer_changed": sum(y["reference"][-1] != y["locked"]["reference"][-1] for y in rows),
             "abstain_right": {"locked": ab_old, "now": ab_new},
             "c_all_ratio_now_over_locked": {"min": round(ratio[0], 3), "median": round(ratio[n // 2], 3), "max": round(ratio[-1], 3),
                                             "unchanged": sum(r == 1 for r in ratio)},
             "c_all_outside_level_band_1.15": out_band,
             "near_changed": sum(y["near"] != y["locked"]["near"] for y in rows),
             "near_change_counts": dict(collections.Counter(y["near"] - y["locked"]["near"] for y in rows)),
             "by_level": by_level}
    used = {i for y in X for i in y["pool"]}
    D2 = dict(D, tasks=X, arms={i: A[i] for i in sorted(used)}, repeat_of="runs/fig2b-cx (locked 2026-12-22T23:45Z)",
              arms_file="fig2b/arms-v2.jsonl")
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    Path(out).write_text(json.dumps(D2, indent=1, default=str))
    Path(shift_out).write_text(json.dumps(shift, indent=1))
    print(json.dumps({k: v for k, v in shift.items() if k != "by_level"}, indent=1))
    for lv, v in by_level.items():
        print(lv, v)


if __name__ == "__main__":
    main(*sys.argv[1:])
