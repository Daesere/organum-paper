"""Offline checks of the search pilot (no model calls).

    python combo_test.py TASKS.json OUT.json [--jobs 3]

1. Every reference answer is kernel-proved (best combination, or that none qualifies).
2. Wrong answers are rejected by the kernel, and the Python reading agrees with the kernel on every answer
   tried. Per task: the second-best qualifying combination; the best combination that breaks one rule (a
   decoy) when there is one; "none" on a task with an answer, or a combination on a task without one; and an
   id that is not among the condition's records.
3. The runner, with a fake model: right answers are scored right, a wrong first answer is retried only by the
   gated and self-check arms, an unreadable reply never counts as an answer, a usage limit stops the run
   with nothing saved for the task it hit.
"""
import argparse, itertools, json, sys, tempfile, threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parent / "reader"))
import combo as C  # noqa: E402
import combo_run as R  # noqa: E402
import scale_run as S  # noqa: E402
import llm  # noqa: E402

REPO = HERE.parent.parent


def wrong_answers(D, x):
    cands = [[D["arms"][i] for i in c] for c in x["candidates"]]
    xx, cap = C.F(x["x"]), C.F(x["cap"])
    tot = lambda c: sum(C.other(r) for r in c)
    q = sorted((c for c in itertools.product(*cands) if C.qualifies(c, xx, cap)), key=tot)
    out = []
    if len(q) > 1:
        out.append(("second best", [C.rid(r) for r in q[1]]))
    best_t = tot(q[0]) if q else None
    dec = [c for c in itertools.product(*[[r for r in cc if C.works(r)] for cc in cands])
           if (best_t is None or tot(c) < best_t)
           and sum(C.stacks(a, b, xx) for a, b in itertools.combinations(c, 2)) + (sum(C.sae(r) for r in c) > cap) == 1]
    if dec:
        out.append(("decoy", [C.rid(r) for r in min(dec, key=tot)]))
    if q:
        out.append(("none, but one qualifies", None))
    else:
        out.append(("a pick, but none qualifies", [C.rid(min((r for r in cc if C.works(r)), key=C.other)) for cc in cands]))
    ref = x["reference"].get("pick") or [c[0] for c in x["candidates"]]
    out.append(("an id not listed", ["NCT00000000|not listed"] + ref[1:]))
    return out


def lean_ok(D, x, ans):
    return S.gate_lean(str(REPO), C.lean_task(D, x, ans))


def kernel_tests(D, jobs):
    S.LEAN_SEM = threading.BoundedSemaphore(jobs)
    jobs_ = []
    for x in D["tasks"]:
        jobs_.append((x, "reference", C.answer_of(x["reference"]), True))
        for name, a in wrong_answers(D, x):
            jobs_.append((x, name, a, False))

    def one(j):
        x, name, a, want = j
        k = lean_ok(D, x, a)
        py = R.right(D, x, {"none": True} if a is None else {"pick": a})
        return {"task": x["id"], "case": name, "kernel": k, "python": py, "want": want}

    with ThreadPoolExecutor(jobs) as ex:
        rows = list(ex.map(one, jobs_))
    return rows


class Fake:
    """A fake model: replies come from a script per task id and attempt number."""
    version = "fake"

    def __init__(self, script, limit_on=None):
        self.script, self.limit_on, self.n = script, limit_on, {}

    def call(self, model, system, turns):
        tid = self.task_of(turns[0]["content"])
        k = sum(t["role"] == "assistant" for t in turns)
        if tid == self.limit_on:
            raise llm.UsageLimit("fake limit")
        return self.script[tid][min(k, len(self.script[tid]) - 1)], {"input_tokens": 1, "output_tokens": 1}

    def task_of(self, text):
        return self.marks[next(m for m in self.marks if m in text)]


def runner_tests(D):
    xs = D["tasks"][:3]
    marks = {x["candidates"][0][0] + x["candidates"][-1][-1]: x["id"] for x in xs}
    ref = {x["id"]: x["reference"] for x in xs}
    js = lambda a: "work...\n" + json.dumps(a)
    wrong = {x["id"]: (["NCT00000000|not listed"] + (ref[x["id"]].get("pick") or [c[0] for c in x["candidates"]])[1:]) for x in xs}
    good = {i: js(ref[i] if "pick" in ref[i] else {"none": True}) for i in ref}
    script = {xs[0]["id"]: [good[xs[0]["id"]]],                                     # right at once
              xs[1]["id"]: [js({"pick": wrong[xs[1]["id"]]}), good[xs[1]["id"]]],   # wrong, then right
              xs[2]["id"]: ["no json here", "still none", "nothing"]}                # never readable
    res = {}
    old_usd = llm.usd
    llm.usd = lambda m, u: 0.0
    try:
        for arm in ("alone", "selfcheck", "gated"):
            f = Fake(script); f.marks = {}
            for x in xs:
                f.marks[R.table(D, x).splitlines()[1]] = x["id"]
            got = {}
            for x in xs:
                log, r_, _ = R.run_task(D, x, arm, "m", f, str(REPO))
                got[x["id"]] = {"outcome": "abstained" if r_["final"] is None else "right" if R.right(D, x, r_["final"]) else "wrong",
                                "attempts": len(log["attempts"])}
            res[arm] = got
        f = Fake(script, limit_on=xs[1]["id"]); f.marks = {R.table(D, x).splitlines()[1]: x["id"] for x in xs}
        try:
            R.run_task(D, xs[1], "gated", "m", f, str(REPO)); stopped = False
        except llm.UsageLimit:
            stopped = True
        res["usage_limit_stops"] = stopped
    finally:
        llm.usd = old_usd
    a, s, g = xs[0]["id"], xs[1]["id"], xs[2]["id"]
    want = {"alone": {a: ("right", 1), s: ("wrong", 1), g: (None, 1)},
            "selfcheck": {a: ("right", 3), s: ("right", 3), g: (None, 3)},
            "gated": {a: ("right", 1), s: ("right", 2), g: ("abstained", 3)}}
    ok = res["usage_limit_stops"]
    for arm, w in want.items():
        for i, (o, n) in w.items():
            ok &= res[arm][i]["attempts"] == n and (o is None or res[arm][i]["outcome"] == o)
    # an unreadable final reply is no answer, so alone and self-check score it as abstained, never as right
    ok &= res["alone"][g]["outcome"] == "abstained" and res["selfcheck"][g]["outcome"] == "abstained"
    return {"cases": res, "pass": bool(ok)}


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("tasks"); ap.add_argument("out"); ap.add_argument("--jobs", type=int, default=3)
    a = ap.parse_args()
    D = json.loads(Path(a.tasks).read_text())
    rows = kernel_tests(D, a.jobs)
    refs = [r for r in rows if r["want"]]; wr = [r for r in rows if not r["want"]]
    summ = {"references_proved": sum(r["kernel"] for r in refs), "references": len(refs),
            "wrong_rejected": sum(not r["kernel"] for r in wr), "wrong": len(wr),
            "python_agrees_with_kernel": sum(r["kernel"] == r["python"] for r in rows), "answers": len(rows),
            "wrong_by_case": {c: sum(r["case"] == c for r in wr) for c in sorted({r["case"] for r in wr})}}
    summ["runner"] = runner_tests(D)
    Path(a.out).write_text(json.dumps({"summary": summ, "rows": rows}, indent=1))
    print(json.dumps(summ, indent=1))


if __name__ == "__main__":
    main()
