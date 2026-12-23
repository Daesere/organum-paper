"""Offline stand-in run of the search pilot (no model): all tasks through combo_run's three arms with its own
prompt, table, parser and gate. Task k gets: k % 3 == 0 the reference answer; 1 a wrong answer first
(an id not listed), then the reference; 2 an unreadable reply every time.

    python combo_standin.py ../runs/fig2b-search2/tasks.json OUT.json
"""
import json, sys, threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parent / "reader"))
import combo_run as R  # noqa: E402
import scale_run as S  # noqa: E402


class Fake:
    version = "stand-in"

    def __init__(self, x, mode):
        self.x, self.mode = x, mode

    def call(self, model, system, turns):
        ref = self.x["reference"]
        good = json.dumps(ref if "pick" in ref else {"none": True})
        k = sum(t["role"] == "assistant" for t in turns)
        if self.mode == 2:
            return "I cannot tell.", {}
        if self.mode == 1 and k == 0:
            return json.dumps({"pick": ["NCT00000000|not listed"] + (ref.get("pick") or [c[0] for c in self.x["candidates"]])[1:]}), {}
        return "Done.\n" + good, {}


def main(tasks, out):
    D = json.loads(Path(tasks).read_text())
    S.LEAN_SEM = threading.BoundedSemaphore(2)
    S.BACKOFF[:] = [5.0]
    repo = str(HERE.parent.parent)
    want = {("alone", 0): "right", ("alone", 1): "wrong", ("alone", 2): "abstained",
            ("selfcheck", 0): "right", ("selfcheck", 1): "right", ("selfcheck", 2): "abstained",
            ("gated", 0): "right", ("gated", 1): "right", ("gated", 2): "abstained"}

    def one(job):
        arm, k, x = job
        try:
            log, res, _ = R.run_task(D, x, arm, "claude-haiku-5-5", Fake(x, k % 3), repo)
        except Exception as e:
            return {"arm": arm, "task": x["id"], "crash": f"{type(e).__name__}: {e}"}
        fin = res["final"]
        o = "abstained" if fin is None else "right" if R.right(D, x, fin) else "wrong"
        return {"arm": arm, "task": x["id"], "mode": k % 3, "outcome": o, "expected": want[(arm, k % 3)],
                "attempts": len(log["attempts"])}

    jobs = [(arm, k, x) for arm in ("alone", "selfcheck", "gated") for k, x in enumerate(D["tasks"])]
    with ThreadPoolExecutor(4) as ex:
        rows = list(ex.map(one, jobs))
    crash = [r for r in rows if "crash" in r]
    bad = [r for r in rows if "crash" not in r and r["outcome"] != r["expected"]]
    summ = {"runs": len(rows), "crashes": len(crash), "unexpected": len(bad)}
    Path(out).write_text(json.dumps({"summary": summ, "crashes": crash, "unexpected": bad, "rows": rows}, indent=1))
    print(json.dumps(summ), json.dumps(crash[:3]), json.dumps(bad[:3]))


if __name__ == "__main__":
    main(*sys.argv[1:])
