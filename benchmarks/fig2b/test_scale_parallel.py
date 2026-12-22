"""Offline test of scale_run.py's parallel runner: fake model replies (no model calls), real Lean gate.
Checks that a serial run and a parallel run write identical files, that transient failures are retried
and never saved, that a lasting failure stops the run without saving the task, and that a stopped run
resumes to the same files.

    python test_scale_parallel.py TASKS.json IDS
"""
import filecmp, hashlib, json, shutil, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import llm  # noqa: E402
import scale_run  # noqa: E402

D = json.loads(Path(sys.argv[1]).read_text())
REF = {x["id"]: x for x in D["tasks"]}
FAIL_ONCE, FAIL_ALWAYS = set(), set()


class Fake:
    """Deterministic replies from the turns alone: right or wrong by a hash, so order can't matter."""
    version = "FAKE (offline test)"

    def __init__(self, *a, **k):
        self.seen = set()

    def call(self, model, system, turns):
        key = hashlib.sha256(json.dumps(turns).encode()).hexdigest()
        tid = next((i for i in REF if f'"{i}"' in turns[0]["content"][:400] or i in turns[0]["content"][-200:]), None)
        if key in FAIL_ALWAYS:
            raise RuntimeError("fake lasting failure")
        if key in FAIL_ONCE and key not in self.seen:
            self.seen.add(key)
            raise RuntimeError("fake transient failure")
        n = sum(t["role"] == "user" and t["content"].startswith("Step") or t["content"].startswith("Records") for t in turns)
        last = turns[-1]["content"]
        h = int(key[:8], 16)
        x = self.task_of(turns)
        j = sum(1 for t in turns if t["role"] == "user" and ("Step " in t["content"][:60] or "Records (" in t["content"][:20])) - 1
        ref = x["reference"][j]
        right = h % 3 != 0
        if "keep" in ref:
            ans = {"keep": ref["keep"] if right else ref["keep"][:-1]}
        elif "abstain" in ref:
            ans = {"abstain": True} if right else {"pick": x["pool"][0]}
        else:
            ans = {"pick": ref["pick_any_of"][0]} if right else {"abstain": True}
        text = ("Some prose first. " if h % 2 else "") + json.dumps(ans)
        return text, {"input_tokens": 1000, "output_tokens": 100}

    def task_of(self, turns):
        first = turns[0]["content"]
        for x in D["tasks"]:
            if json.dumps(x["pool"][0]) in first and json.dumps(x["pool"][-1]) in first and f"Records ({len(x['pool'])})" in first \
                    and scale_run.step_msg(x, 0) in first:
                return x
        raise AssertionError("task not found")


def run(arm, out, ids, workers, extra=()):
    sys.argv = ["scale_run.py", arm, sys.argv_tasks, str(out), "--ids", ids, "--model", "claude-haiku-5-5",
                "--workers", str(workers), "--lean-jobs", "2", "--backoff", "0,0,0", *extra]
    scale_run.STOP.clear()
    try:
        scale_run.main()
        return 0
    except SystemExit as e:
        return e.code


def same(a, b):
    for sub in ("replies", "results"):
        fa, fb = sorted(p.name for p in (a / sub).iterdir()), sorted(p.name for p in (b / sub).iterdir())
        assert fa == fb, (sub, fa, fb)
        for n in fa:
            assert filecmp.cmp(a / sub / n, b / sub / n, shallow=False), (sub, n)
    assert filecmp.cmp(a / "actions.json", b / "actions.json", shallow=False)


if __name__ == "__main__":
    sys.argv_tasks, ids = sys.argv[1], sys.argv[2]
    llm.LLM = Fake
    tmp = Path(tempfile.mkdtemp())
    for arm in ("prompt", "selfcheck", "gated"):
        s, p = tmp / f"{arm}-serial", tmp / f"{arm}-par"
        assert run(arm, s, ids, 1) is None or run(arm, s, ids, 1) == 0
        assert run(arm, p, ids, 6) in (None, 0)
        same(s, p)
        print(arm, "serial == parallel:", len(list((s / "results").iterdir())), "tasks, identical files")
    # transient failures: every first call fails once; the files must not change
    FAIL_ONCE.add("*")
    orig = Fake.call

    def flaky(self, model, system, turns):
        key = hashlib.sha256(json.dumps(turns).encode()).hexdigest()
        if key not in self.seen:
            self.seen.add(key)
            raise RuntimeError("fake transient failure")
        return orig(self, model, system, turns)
    Fake.call = flaky
    f = tmp / "gated-flaky"
    assert run("gated", f, ids, 6) in (None, 0)
    same(tmp / "gated-serial", f)
    print("transient failures retried: files identical to the clean run")
    # a lasting failure on one task: the run stops, that task has no result, and a rerun resumes
    first = ids.split(",")[0]

    def broken(self, model, system, turns):
        if self.task_of(turns)["id"] == first:
            raise RuntimeError("fake lasting failure")
        return orig(self, model, system, turns)
    Fake.call = broken
    b = tmp / "gated-broken"
    code = run("gated", b, ids, 6)
    assert code not in (None, 0) and "STOPPED" in str(code), code
    assert not (b / "results" / f"{first}.json").exists()
    print("lasting failure: run stopped, failed task not saved:", str(code)[:90])
    Fake.call = orig
    assert run("gated", b, ids, 6) in (None, 0)
    same(tmp / "gated-serial", b)
    print("resumed run: files identical to the clean run")
    # a Lean harness failure is not "not proved"
    real = scale_run.gate_lean

    def lean_oom(repo, text):
        raise scale_run.HarnessError("fake out of memory")
    scale_run.gate_lean = lean_oom
    o = tmp / "gated-oom"
    code = run("gated", o, ids.split(",")[0], 1)
    assert code not in (None, 0) and not any((o / "results").iterdir()), code
    scale_run.gate_lean = real
    print("Lean failure: run stopped, nothing saved:", str(code)[:90])
    shutil.rmtree(tmp)
    print("ALL PASS")
