"""DISCLOSURE ONLY (after the locked Haiku complexity run): re-derive every task's reference answers with the
corrected adverse-event records of arms-v2.jsonl (ae_groups.py), same pools and steps, and count what
changes. The locked counts stay as they are.

    python cx_rederive.py ../runs/fig2b-cx/tasks.json arms-v2.jsonl OUT.json
"""
import json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from reference import rid  # noqa: E402
from scale import judge, reference  # noqa: E402

M = "claude-haiku-5-5"


def main(tasks_file, arms_file, out):
    D = json.loads(Path(tasks_file).read_text())
    V = {rid(r): r for r in map(json.loads, open(arms_file))}
    lvs, per, _ = D["stages"][M]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    root = Path(tasks_file).parent
    acts = {a: json.loads((root / f"{a}-{M}" / "actions.json").read_text()) for a in ("prompt", "selfcheck", "gated")}
    changed, touched, rows = 0, 0, []
    rescored = {a: 0 for a in acts}
    old_right = {a: 0 for a in acts}
    for x in X:
        pool = [V[i] for i in x["pool"]]
        touched += any(V[i] != D["arms"][i] for i in x["pool"])
        new = reference([tuple(s) for s in x["steps"]], pool)
        if new != x["reference"]:
            changed += 1
            final_changed = new is None or new[-1] != x["reference"][-1]
            rows.append({"task": x["id"], "old_final": x["reference"][-1], "new_final": None if new is None else new[-1],
                         "only_intermediate_steps": not final_changed})
        y = dict(x, reference=new) if new else x
        for a in acts:
            f = acts[a][x["id"]]["final"]
            old_right[a] += judge(x, f)["right"]
            rescored[a] += judge(y, f)["right"]
    res = {"note": "disclosure only; the locked counts stay as they are", "tasks": len(X),
           "tasks_with_a_corrected_record_in_pool": touched, "tasks_whose_reference_changes": changed,
           "final_answer_changes": sum(not r["only_intermediate_steps"] for r in rows),
           "right_locked": old_right, "right_if_rescored_on_corrected_references": rescored, "changes": rows}
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps({k: v for k, v in res.items() if k != "changes"}, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
