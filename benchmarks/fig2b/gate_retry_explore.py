"""EXPLORATORY (not pre-registered), on the saved replies of the locked Haiku complexity run; no model calls.
Asks whether the gated arm's gain comes from extra tries plus feedback rather than from the proof check.

    python gate_retry_explore.py ../runs/fig2b-cx OUT.json
"""
import collections, json, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from scale import judge  # noqa: E402

M = "claude-haiku-5-5"


def ref_ok(st, ref, ans):
    """What an ordinary checker holding the reference answer would accept, step by step."""
    if ans is None:
        return False
    if "keep" in ref:
        return "keep" in ans and set(ans["keep"]) == set(ref["keep"]) and len(ans["keep"]) == len(set(ans["keep"]))
    if "abstain" in ref:
        return bool(ans.get("abstain"))
    return not ans.get("abstain") and ans.get("pick") in ref["pick_any_of"]


def key(a):
    return None if a is None else json.dumps(a, sort_keys=True) if "keep" not in a else json.dumps(sorted(a["keep"]))


def main(root, out):
    root = Path(root)
    D = json.loads((root / "tasks.json").read_text())
    lvs, per, _ = D["stages"][M]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    R = {a: {x["id"]: json.loads((root / f"{a}-{M}" / "replies" / f"{x['id']}.json").read_text()) for x in X}
         for a in ("prompt", "selfcheck", "gated")}
    acts = {a: json.loads((root / f"{a}-{M}" / "actions.json").read_text()) for a in R}
    res = {"note": "EXPLORATORY, after the locked run; on its saved replies; no model calls", "tasks": len(X)}

    # 1. gated arm's score if it had stopped after t tries per step
    by_t = {}
    for t in (1, 2, 3):
        right = acc_wrong = abst = abst_right = 0
        for x in X:
            ok, steps = True, R["gated"][x["id"]]["steps"]
            final = None
            for j, s in enumerate(steps):
                hit = next((k for k, at in enumerate(s["attempts"]) if at.get("proved")), None)
                if hit is None or hit >= t:
                    ok = False
                    break
                final = s["attempts"][hit]["answer"]
            if ok and len(steps) == len(x["steps"]):
                v = judge(x, final)
            else:
                v = judge(x, None)
            right += v["right"]; acc_wrong += v["accepted"] and not v["right"]
            abst += not v["accepted"]; abst_right += (not v["accepted"]) and v["right"]
        by_t[t] = {"right": right, "accepted_wrong": acc_wrong, "abstained": abst, "of_which_scored_right": abst_right}
    res["gated_by_tries"] = by_t
    a1 = sum(judge(x, acts["prompt"][x["id"]]["final"])["right"] for x in X)
    res["alone_right"] = a1
    # tasks the gated arm gets "right" only because it ran out of tries on an abstain-reference task
    res["gated_right_by_running_out"] = sum(
        1 for x in X if acts["gated"][x["id"]]["final"] is None and "abstain" in x["reference"][-1]
        and not any(at["answer"] and at["answer"].get("abstain") and at.get("proved")
                    for s in R["gated"][x["id"]]["steps"] for at in s["attempts"]))

    # 2. what happened after each "not proved right"
    after = collections.Counter()
    for x in X:
        for s in R["gated"][x["id"]]["steps"]:
            at = s["attempts"]
            for k in range(len(at) - 1):
                if at[k].get("proved"):
                    break
                nxt = at[k + 1]
                if nxt.get("proved"):
                    after["corrected"] += 1
                elif nxt["answer"] is None:
                    after["unreadable"] += 1
                elif key(nxt["answer"]) == key(at[k]["answer"]):
                    after["same wrong answer again"] += 1
                elif any(key(nxt["answer"]) == key(at[i]["answer"]) for i in range(k)):
                    after["back to an earlier wrong answer"] += 1
                else:
                    after["a different wrong answer"] += 1
    first_wrong = sum(1 for x in X for s in R["gated"][x["id"]]["steps"] if not s["attempts"][0].get("proved"))
    res["after_not_proved"] = {"steps_wrong_on_first_try": first_wrong, **after}
    # the same for self-check: does "check again" change a wrong answer?
    sc = collections.Counter()
    for x in X:
        prev_ref = x["reference"]
        for j, s in enumerate(R["selfcheck"][x["id"]]["steps"]):
            ref, st = prev_ref[j], x["steps"][j]
            a = [at["answer"] for at in s["attempts"]]
            if ref_ok(st, ref, a[0]):
                sc["first right"] += 1
                sc["first right, final wrong"] += not ref_ok(st, ref, a[-1])
            else:
                sc["first wrong"] += 1
                sc["first wrong, final right"] += ref_ok(st, ref, a[-1])
                sc["first wrong, never changed"] += all(key(b) == key(a[0]) for b in a)
    res["selfcheck_steps"] = dict(sc)

    # 3 and 5. gate decisions against a checker that holds the reference answer
    n = agree = 0
    dis = []
    rejected_right = 0
    for x in X:
        steps = R["gated"][x["id"]]["steps"]
        for j, s in enumerate(steps):
            for at in s["attempts"]:
                r = ref_ok(x["steps"][j], x["reference"][j], at["answer"])
                n += 1
                agree += r == bool(at.get("proved"))
                rejected_right += r and not at.get("proved")
                if r != bool(at.get("proved")):
                    dis.append({"task": x["id"], "step": j, "answer": at["answer"], "proved": at.get("proved")})
    ties = sum(1 for x in X for ref in x["reference"] if len(ref.get("pick_any_of", [])) > 1)
    res["gate_vs_reference_checker"] = {"attempts": n, "same_decision": agree, "gate_rejected_a_right_answer": rejected_right,
                                        "disagreements": dis[:20], "steps_with_tied_best": ties,
                                        "abstain_reference_steps": sum("abstain" in r for x in X for r in x["reference"])}

    # 4. budget per arm, and what was used
    calls = {a: sum(len(s["attempts"]) for x in X for s in R[a][x["id"]]["steps"]) for a in R}
    res["budget"] = {
        "prompt": {"answers per step": 1, "feedback": "none", "calls used": calls["prompt"]},
        "selfcheck": {"answers per step": 3, "feedback": "'check your answer again' after the 1st and 2nd (no verdict)", "calls used": calls["selfcheck"]},
        "gated": {"answers per step": "up to 3", "feedback": "'not proved right' after a failed check (1 bit), nothing after a pass", "calls used": calls["gated"]}}
    Path(out).write_text(json.dumps(res, indent=1))
    print(json.dumps({k: v for k, v in res.items() if k != "gate_vs_reference_checker"}, indent=1))
    g = dict(res["gate_vs_reference_checker"]); g["disagreements"] = g["disagreements"][:5]
    print(json.dumps(g, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])
