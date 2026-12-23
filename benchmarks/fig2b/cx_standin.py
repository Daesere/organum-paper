"""Offline stand-in run of the Haiku repeat (no model): every task of the stage through all three arms of
scale_run.py, with the run's own prompt (--common file), rows, parser and gate, and stand-in replies.
Task k gets: k % 3 == 0 the reference answer; 1 a wrong answer first, then the reference; 2 an abstention
every time. Records whether anything crashes, and that the outcome is what the replies imply.

    python cx_standin.py ../runs/fig2b-cx-v3/tasks.json cx_common_v2.md OUT.json [--lean-jobs 2]
"""
import argparse, json, sys, threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parent / "reader"))
import scale_run as S  # noqa: E402
from scale import judge  # noqa: E402

M = "claude-haiku-5-5"


def ref_reply(x, j):
    r = x["reference"][j]
    return {"keep": r["keep"]} if "keep" in r else {"abstain": True} if "abstain" in r else {"pick": r["pick_any_of"][0]}


def wrong_reply(x, j, prev):
    r = x["reference"][j]
    if "keep" in r:
        return {"keep": r["keep"][:-1] if r["keep"] else prev[:1]}
    if "abstain" in r:
        return {"pick": prev[0]}
    other = [i for i in prev if i not in r["pick_any_of"]]
    return {"pick": other[0]} if other else {"abstain": True}


class Fake:
    version = "stand-in"

    def __init__(self, x, mode):
        self.x, self.mode, self.prev = x, mode, x["pool"]

    def call(self, model, system, turns):
        x = self.x
        j = sum(t["role"] == "user" and t["content"].startswith(("Step", "Records")) for t in turns) - 1
        prev = x["pool"]
        for r in x["reference"][:j]:
            prev = r.get("keep", prev)
        last_user = turns[-1]["content"]
        if self.mode == 2:
            rep = {"abstain": True} if x["steps"][j][0] == "pick" else {"keep": []}
        elif self.mode == 1 and (last_user.startswith(("Step", "Records"))):
            rep = wrong_reply(x, j, prev)
        else:
            rep = ref_reply(x, j)
        return "Working.\n" + json.dumps(rep), {"input_tokens": 0, "output_tokens": 0}


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("tasks"); ap.add_argument("common"); ap.add_argument("out")
    ap.add_argument("--lean-jobs", type=int, default=2)
    a = ap.parse_args()
    D = json.loads(Path(a.tasks).read_text())
    lvs, per, _ = D["stages"][M]
    X = [x for x in D["tasks"] if x["level"] in lvs and x["rank"] < per]
    S.LEAN_SEM = threading.BoundedSemaphore(a.lean_jobs)
    S.BACKOFF[:] = [5.0]
    base = (HERE / "prompts" / a.common).read_text()
    repo = str(HERE.parent.parent)

    def one(args):
        arm, k, x = args
        system = base + ((HERE / "prompts" / f"scale_{arm}.md").read_text() if arm != "prompt" else "")
        ns = argparse.Namespace(arm=arm, model=M, repo=repo)
        try:
            log, act, usd = S.run_task(x, D, ns, Fake(x, k % 3), system)
        except Exception as e:
            return {"arm": arm, "task": x["id"], "crash": f"{type(e).__name__}: {e}"}
        j = judge(x, act["final"])
        ok_rows = "unknown" in S.rows(D, x["pool"]) if any(D["arms"][i]["sae_counts"] is None for i in x["pool"]) else True
        return {"arm": arm, "task": x["id"], "mode": k % 3, "right": j["right"], "accepted": j["accepted"],
                "ended": act["ended"], "attempts": [len(s["attempts"]) for s in log["steps"]], "unknown_shown": ok_rows}

    jobs = [(arm, k, x) for arm in ("prompt", "selfcheck", "gated") for k, x in enumerate(X)]
    with ThreadPoolExecutor(6) as ex:
        R = list(ex.map(one, jobs))
    crashes = [r for r in R if "crash" in r]
    bad = []
    for r in R:
        if "crash" in r:
            continue
        # what the replies imply
        if r["mode"] == 0 and not r["right"]:
            bad.append(r)
        if r["mode"] == 1 and r["arm"] == "prompt" and r["right"] and r["accepted"]:
            pass   # a wrong first reply can still be judged right only if the wrong pick ties; listed below
        if r["mode"] == 1 and r["arm"] in ("selfcheck", "gated") and not r["right"]:
            bad.append(r)
        if not r["unknown_shown"]:
            bad.append(r)
    summ = {"tasks": len(X), "runs": len(R), "crashes": len(crashes), "unexpected": len(bad),
            "by_arm_mode": {f"{arm}/{m}": sum(r.get("right", False) for r in R if r["arm"] == arm and r.get("mode") == m)
                            for arm in ("prompt", "selfcheck", "gated") for m in (0, 1, 2)},
            "per_arm_mode_n": {m: sum(1 for k in range(len(X)) if k % 3 == m) for m in (0, 1, 2)}}
    Path(a.out).write_text(json.dumps({"summary": summ, "crashes": crashes, "unexpected": bad, "runs": R}, indent=1))
    print(json.dumps(summ, indent=1))
    if crashes:
        print(json.dumps(crashes[:5], indent=1))
    if bad:
        print(json.dumps(bad[:5], indent=1))


if __name__ == "__main__":
    main()
