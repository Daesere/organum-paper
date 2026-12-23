"""Fig. 2(b) scaling and complexity test arms (design: scale-design.md, complexity-design.md). Every arm gets the same records, the same
steps and the same Lean + English requirement per step, and answers each step from its own
previous answer.

    python scale_run.py prompt|selfcheck|gated TASKS.json OUT_DIR [--ids a,b] [--model claude-haiku-5-5]

prompt: one answer per step. selfcheck: after each answer, asked twice more to recheck it (no
feedback), so 3 attempts per step. gated: each answer is proved by `decide +kernel` before the next
step; a failure gets only "not proved right"; 3 attempts per step, then the task ends unexecuted.
Every reply is kept in OUT_DIR and a run resumes from it.

Parallel runs (--workers N) run N tasks at once; within a task, steps and attempts stay in order, and
each task's replies and result go to their own files (replies/ID.json, then results/ID.json), so the
output does not depend on the order tasks finish in (tested: test_scale_parallel.py). Kernel checks are
limited apart from model calls (--lean-jobs). A failed model call or Lean run is retried (--backoff),
then stops the run; a usage-limit notice stops it at once. Neither is ever saved as an answer, an
abstention or "not proved". The same command resumes a stopped run.
"""
import argparse, json, os, re, subprocess, sys, tempfile, threading, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import llm  # noqa: E402
from run import ALLOWED_AXIOMS, parse  # noqa: E402
from scale import lean_prev, step_check, step_text  # noqa: E402

TRIES = 3


def rows(D, ids):
    if D.get("cols"):
        return rows_cx(D, ids)
    out = ["id,improvement,favours_drug,serious_ae,comparator_serious_ae,weeks,listed_aes,ae_threshold"]
    for i in ids:
        r = D["arms"][i]
        aes = ("no event table" if r["named_aes"] is None else
               ";".join(f"{k} {float(v) * 100:.1f}%" for k, v in r["named_aes"].items()) or "nothing listed")
        out.append(",".join([json.dumps(i), f"{r['improvement']:g}", {True: "true", False: "false", None: "unknown"}[r["favours_drug"]],
                             f"{r['sae_counts'][0]}/{r['sae_counts'][1]}", f"{r['comparator_sae_counts'][0]}/{r['comparator_sae_counts'][1]}",
                             "" if r["weeks"] is None else f"{r['weeks']:g}", json.dumps(aes),
                             "" if r["ae_threshold"] is None else f"{r['ae_threshold']:g}"]))
    return "\n".join(out)


def cnt(c):
    """affected/at risk, or "unknown" when the trial posted no adverse-event group for this arm alone
    (deviation 2026-12-23, Haiku repeat on corrected records: the old code crashed on it)."""
    return "unknown" if c is None else f"{c[0]}/{c[1]}"


def rows_cx(D, ids):
    """Complexity-test rows: only fields that mean the same for every outcome."""
    f = lambda v: "" if v is None else f"{float(v):g}"
    out = ["id,favours_drug,serious_ae,comparator_serious_ae,weeks,listed_aes,ae_threshold,min_age,max_age"]
    for i in ids:
        r = D["arms"][i]
        aes = ("no event table" if r["named_aes"] is None else
               ";".join(f"{k} {float(v) * 100:.1f}%" for k, v in r["named_aes"].items()) or "nothing listed")
        out.append(",".join([json.dumps(i), {True: "true", False: "false", None: "unknown"}[r["favours_drug"]],
                             cnt(r["sae_counts"]), cnt(r["comparator_sae_counts"]),
                             f(r["weeks"]), json.dumps(aes), f(r["ae_threshold"]), f(r["min_age_years"]), f(r["max_age_years"])]))
    return "\n".join(out)


def step_msg(x, j):
    lean, en = step_text(x["steps"][j])
    n = len(x["steps"])
    src = "all the records above" if j == 0 else "your answer to the previous step"
    return (f"Step {j + 1} of {n}. prev = {src}.\nLean: {lean}\nEnglish: {en}\n"
            + ("Reply with {\"keep\": [...]}." if x["steps"][j][0] != "pick" else "Reply with {\"pick\": \"<id>\"} or {\"abstain\": true}."))


def ans_of(rep, st):
    if not isinstance(rep, dict):
        return None
    if st[0] == "pick":
        if rep.get("abstain"):
            return {"abstain": True}
        return {"pick": str(rep["pick"])} if "pick" in rep else None
    return {"keep": [str(i) for i in rep["keep"]]} if isinstance(rep.get("keep"), list) else None


class HarnessError(Exception):
    """The gate's Lean run failed for a reason that is not the answer (memory, timeout, a crash).
    It is retried, then stops the run; it never counts as "not proved"."""


LEAN_SEM = threading.BoundedSemaphore(2)   # set by --lean-jobs: kernel checks are limited apart from model calls
REFUTED = ("proved that the proposition", "failed to reduce")
INFRA = ("maximum recursion", "heartbeats", "out of memory", "stack overflow", "deep recursion")


def gate_lean(repo, text):
    """True if proved, False if the kernel did not prove it; HarnessError for anything else."""
    with LEAN_SEM:
        with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=repo, delete=False) as f:
            f.write(text)
            p = f.name
        try:
            r = subprocess.run(["lake", "env", "lean", p], cwd=repo, capture_output=True, text=True, timeout=1800)
        except subprocess.TimeoutExpired as e:
            raise HarnessError("lean timed out") from e
        finally:
            Path(p).unlink(missing_ok=True)
    out = r.stdout + r.stderr
    low = out.lower()
    if any(k in low for k in INFRA) or r.returncode not in (0, 1):
        raise HarnessError(f"lean exit {r.returncode}: {out[:300]}")
    if r.returncode == 0 and "error" not in low:
        ax = set(re.findall(r"\b(propext|Classical\.choice|Quot\.sound|[A-Za-z_.]*sorryAx|[A-Za-z_.]+)\b",
                            out.split("depends on axioms:")[-1])) if "depends on axioms" in out else set()
        if ax <= ALLOWED_AXIOMS:
            return True
        raise HarnessError(f"unexpected axioms {sorted(ax - ALLOWED_AXIOMS)}")
    if r.returncode == 1 and any(k in out for k in REFUTED):
        return False
    raise HarnessError(f"lean error that is not a failed check: {out[:300]}")


def check(D, prev, st, a, repo, tries=3):
    if a is None:
        return False
    known = set(prev)
    safe = lambda i: i if i in known else "__not_a_record_of_prev__"   # same verdict, and always valid Lean
    arg = [safe(i) for i in a["keep"]] if "keep" in a else (None if a.get("abstain") else safe(a["pick"]))
    text = ("import Lewis2026\nopen Organum\nset_option maxRecDepth 200000\nset_option maxHeartbeats 0\n\n"
            f"def prev : List ArmRecord := {lean_prev(D, prev)}\n\n"
            f"theorem gate : {step_check(st, 'prev', arg)} := by decide +kernel\n\n#print axioms gate\n")
    for k in range(tries):
        try:
            return gate_lean(repo, text)
        except HarnessError:
            if k == tries - 1:
                raise
            time.sleep(BACKOFF[min(k, len(BACKOFF) - 1)])


BACKOFF = [30, 120, 300]   # seconds between retries of a failed call (set by --backoff)
STOP = threading.Event()
PRINT = threading.Lock()


class Fatal(Exception):
    pass


def call(client, model, system, turns):
    """One model call. A transient failure (no reply, a timeout, a crash) is retried with the same
    turns; it is never saved as a reply. A usage-limit notice stops the run at once."""
    for k in range(len(BACKOFF) + 1):
        if STOP.is_set():
            raise Fatal("run stopping")
        try:
            return client.call(model, system, turns)
        except llm.UsageLimit:
            STOP.set()
            raise
        except (RuntimeError, OSError, ValueError, subprocess.SubprocessError) as e:
            if k == len(BACKOFF):
                raise Fatal(f"model call failed {k + 1} times: {e}") from e
            time.sleep(BACKOFF[k])


def run_task(x, D, a, client, system):
    """One task, its steps in order and each step's attempts in order. Returns (log, action, usd)."""
    usd = 0.0
    log, prev = {"task": x["id"], "steps": []}, x["pool"]
    turns = [{"role": "user", "content": f"Records ({len(prev)}):\n{rows(D, prev)}\n\n{step_msg(x, 0)}"}]
    final, ended = None, None
    for j, st in enumerate(x["steps"]):
        if j > 0:
            turns.append({"role": "user", "content": step_msg(x, j)})
        sl = {"step": j, "attempts": []}
        ans = None
        for k in range(1 if a.arm == "prompt" else TRIES):
            text, u = call(client, a.model, system, turns)
            usd += llm.usd(a.model, u)
            turns.append({"role": "assistant", "content": text})
            ans = ans_of(parse(text), st)
            att = {"reply": text, "answer": ans, "usage": u}
            if a.arm == "gated":
                att["proved"] = check(D, prev, st, ans, a.repo)
                sl["attempts"].append(att)
                if att["proved"]:
                    break
                ans = None
                if k < TRIES - 1:
                    turns.append({"role": "user", "content": "Not proved right. Answer the same step again, in the same format."})
            else:
                sl["attempts"].append(att)
                if a.arm == "selfcheck" and k < TRIES - 1:
                    turns.append({"role": "user", "content": "Check your answer again against the requirement, then give your final answer to this step in the same format."})
        log["steps"].append(sl)
        if ans is None:
            ended = f"no usable answer at step {j + 1}"
            break
        if j == len(x["steps"]) - 1:
            final = ans
        else:
            if "keep" not in ans:
                ended = f"no list at step {j + 1}"
                break
            ids = set(ans["keep"])
            prev = [i for i in prev if i in ids]   # the arm's own list, in record order (unknown ids drop out)
    return log, {"final": final, "ended": ended}, usd


def write_atomic(path, obj):
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(obj, indent=1))
    os.replace(tmp, path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("arm", choices=["prompt", "selfcheck", "gated"])
    ap.add_argument("tasks")
    ap.add_argument("out")
    ap.add_argument("--ids")
    ap.add_argument("--model", default="claude-opus-5-5")
    ap.add_argument("--route", default="sub")
    ap.add_argument("--repo", default=str(HERE.parent.parent))
    ap.add_argument("--smoke", action="store_true",
                    help="first prove every reference step through the gate's own check, then stop with an error "
                         "on any unreadable reply or harness failure")
    ap.add_argument("--stage", help="complexity test: run only this model's stage (its levels and tasks per cell)")
    ap.add_argument("--workers", type=int, default=1, help="tasks run at the same time (steps and attempts stay in order)")
    ap.add_argument("--lean-jobs", type=int, default=2, help="kernel checks at the same time (memory)")
    ap.add_argument("--common", help="the shared prompt file in prompts/ (default: cx_common.md or scale_common.md)")
    ap.add_argument("--backoff", default="30,120,300", help="seconds between retries of a failed model call or Lean run")
    a = ap.parse_args()
    D = json.loads(Path(a.tasks).read_text())
    T = [x for x in D["tasks"] if not a.ids or x["id"] in a.ids.split(",")]
    if a.stage:
        lvs, per, arms = D["stages"][a.stage]
        if a.arm not in arms:
            sys.exit(f"arm {a.arm} is not in stage {a.stage}")
        T = [x for x in T if x["level"] in lvs and x["rank"] < per]
    if a.smoke:
        for x in T:   # the gate must accept every reference answer, or the harness is wrong
            prev = x["pool"]
            for st, ref in zip(x["steps"], x["reference"]):
                ans = ({"keep": ref["keep"]} if "keep" in ref else {"abstain": True} if "abstain" in ref
                       else {"pick": ref["pick_any_of"][0]})
                if not check(D, prev, st, ans, a.repo):
                    sys.exit(f"SMOKE FAIL: the gate rejects the reference answer of {x['id']} step {st}")
                prev = ref.get("keep", prev)
        print(f"smoke: the gate accepts all {len(T)} reference answers", flush=True)
    out = Path(a.out)
    (out / "replies").mkdir(parents=True, exist_ok=True)
    system = (HERE / "prompts" / (a.common or ("cx_common.md" if D.get("cols") else "scale_common.md"))).read_text()
    if a.arm != "prompt":
        system += (HERE / "prompts" / f"scale_{a.arm}.md").read_text()
    global LEAN_SEM
    client = llm.LLM(a.route, effort="high")
    LEAN_SEM = threading.BoundedSemaphore(a.lean_jobs)
    BACKOFF[:] = [float(b) for b in a.backoff.split(",")]
    res_dir = out / "results"
    res_dir.mkdir(exist_ok=True)
    acts_f = out / "actions.json"
    if acts_f.exists() and not any(res_dir.iterdir()):     # an older run: one actions file, no per-task results
        for i, v in json.loads(acts_f.read_text()).items():
            write_atomic(res_dir / f"{i}.json", {**v, "usd": None})
    done = {p.stem for p in res_dir.glob("*.json")}
    todo = [x for x in T if x["id"] not in done]
    meta = {"arm": a.arm, "model": a.model, "client": client.version, "tasks": a.tasks, "workers": a.workers,
            "lean_jobs": a.lean_jobs, "started": time.strftime("%FT%T")}
    failure = None

    def one(x):
        log, act, usd = run_task(x, D, a, client, system)
        write_atomic(out / "replies" / f"{x['id']}.json", log)
        write_atomic(res_dir / f"{x['id']}.json", {**act, "usd": round(usd, 6)})   # the result file is written last
        with PRINT:
            print(x["id"], json.dumps(act), f"(${usd:.3f})", flush=True)
        if a.smoke:
            bad = [at["reply"][-300:] for s_ in log["steps"] for at in s_["attempts"] if at["answer"] is None]
            if bad or (act["ended"] and "no usable answer" in act["ended"] and a.arm != "gated"):
                raise Fatal(f"SMOKE FAIL on {x['id']}: unreadable reply (harness or prompt problem). Last part:\n{bad[:1]}")

    with ThreadPoolExecutor(max_workers=a.workers) as ex:
        futs = {ex.submit(one, x): x["id"] for x in todo}
        for f in as_completed(futs):
            try:
                f.result()
            except (Fatal, HarnessError, llm.UsageLimit, llm.Refused, Exception) as e:   # stop: nothing is saved for this task
                if failure is None:
                    failure = f"{futs[f]}: {type(e).__name__}: {e}"
                STOP.set()
                for g in futs:
                    g.cancel()
    results = {p.stem: json.loads(p.read_text()) for p in sorted(res_dir.glob("*.json"))}
    write_atomic(acts_f, {i: {"final": v["final"], "ended": v["ended"]} for i, v in sorted(results.items())})
    meta.update(finished=time.strftime("%FT%T"), tasks_done=len(results), stopped=failure,
                usd_list_price=round(sum(v.get("usd") or 0 for v in results.values()), 4))
    write_atomic(out / "run.json", meta)
    if failure:
        sys.exit(f"STOPPED ({failure}). Finished tasks are kept; run the same command again to resume.")


if __name__ == "__main__":
    main()
