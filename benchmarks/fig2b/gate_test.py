"""Test of OUR gate harness (scale_run.check: answer -> Lean statement -> `decide +kernel` -> verdict), on
the complexity test's real tasks and pools. The kernel's own verdict is guaranteed; this checks that the
harness turns answers into the right statements and reads the kernel's output right: every reference
answer and every other right answer is accepted, every wrong answer is rejected, and nothing comes back
as a harness error. It also times each check against the pool size. No model calls.

    python gate_test.py TASKS.json OUT.json [TASKS_PER_CELL]
"""
import json, random, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import scale_run as S  # noqa: E402
from scale import SCORE  # noqa: E402

REPO = str(HERE.parent.parent)


def cases(x, D, rng):
    """(step, prev ids, answer, expected verdict, kind of answer) for each step of a task."""
    out, prev = [], x["pool"]
    for st, ref in zip(x["steps"], x["reference"]):
        others = [i for i in prev]
        if "keep" in ref:
            keep = ref["keep"]
            rest = [i for i in prev if i not in keep]
            out.append((st, prev, {"keep": keep}, True, "reference"))
            out.append((st, prev, {"keep": list(reversed(keep))}, True, "reordered"))
            if st[0] == "set":
                out.append((st, prev, {"keep": keep + keep[:1]}, True, "duplicate id (a set)"))
            if keep:
                out.append((st, prev, {"keep": keep[:-1]}, False, "one record left out"))
            if rest:
                out.append((st, prev, {"keep": keep + [rng.choice(rest)]}, False, "one record too many"))
                if keep:
                    out.append((st, prev, {"keep": keep[:-1] + [rng.choice(rest)]}, False, "one record swapped"))
            out.append((st, prev, {"keep": keep + ['NOT A RECORD "quoted" \\ back\tslash']}, False, "unknown id with odd characters"))
            prev = keep
        else:
            if "abstain" in ref:
                out.append((st, prev, {"abstain": True}, True, "reference (abstain)"))
                out.append((st, prev, {"pick": rng.choice(others)}, False, "pick when abstaining is right"))
            else:
                right = ref["pick_any_of"]
                for i in right[:3]:
                    out.append((st, prev, {"pick": i}, True, "reference or tied right pick"))
                wrong = [i for i in prev if i not in right]
                if wrong:
                    out.append((st, prev, {"pick": rng.choice(wrong)}, False, "another record"))
                out.append((st, prev, {"abstain": True}, False, "abstain when a pick is right"))
                out.append((st, prev, {"pick": "NCT00000000|no such arm"}, False, "unknown id"))
    return out


def main(tasks, out, per="1"):
    D = json.loads(Path(tasks).read_text())
    rng = random.Random(20261223)
    by = {}
    for x in D["tasks"]:
        by.setdefault((x["level"], x["kind"]), []).append(x)
    X = [t for v in by.values() for t in v[:int(per)]]
    # plus, for each kind, the first task (lowest level) whose reference abstains at some step, so the
    # abstention branch of the harness is tested too
    for k in sorted({x["kind"] for x in D["tasks"]}):
        ab = [x for x in D["tasks"] if x["kind"] == k and x not in X and any("abstain" in r for r in x["reference"])]
        X += ab[:1]
    C = [(x["id"], *c) for x in X for c in cases(x, D, rng)]
    S.LEAN_SEM = S.threading.BoundedSemaphore(2)

    def one(c):
        tid, st, prev, ans, want, kind = c
        t = time.time()
        try:
            got, err = S.check(D, prev, st, ans, REPO, tries=1), None
        except S.HarnessError as e:
            got, err = None, str(e)[:200]
        return {"task": tid, "step": st[0], "records": len(prev), "answer_kind": kind, "expected": want,
                "verdict": got, "harness_error": err, "seconds": round(time.time() - t, 2)}

    with ThreadPoolExecutor(2) as ex:
        R = list(ex.map(one, C))
    bad = [r for r in R if r["verdict"] != r["expected"]]
    summ = {"checks": len(R), "tasks": len(X), "right_answers_accepted": sum(r["verdict"] is True for r in R if r["expected"]),
            "right_answers": sum(r["expected"] for r in R),
            "wrong_answers_rejected": sum(r["verdict"] is False for r in R if not r["expected"]),
            "wrong_answers": sum(not r["expected"] for r in R), "harness_errors": sum(r["harness_error"] is not None for r in R),
            "mismatches": bad}
    Path(out).write_text(json.dumps({"summary": summ, "checks": R}, indent=1))
    print(json.dumps({k: v for k, v in summ.items() if k != "mismatches"}), "mismatches:", len(bad))
    for r in bad[:10]:
        print(r)


if __name__ == "__main__":
    main(*sys.argv[1:])
