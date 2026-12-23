"""Fig. 2(b) search pilot arms (design: runs/fig2b-search/DESIGN-draft.md). Every arm gets the same records,
the same request in Lean and in fixed English, and gives one answer per task.

    python combo_run.py alone|selfcheck|gated TASKS.json OUT_DIR [--model claude-haiku-5-5] [--workers 4]
    python combo_run.py score TASKS.json OUT_ROOT            right / wrong / abstained per arm, from saved answers

alone: one answer. selfcheck: asked twice more to check it again against the requirement (no feedback), so
3 attempts, the last one counts. gated: each answer is proved by `decide +kernel` against the requirement; a
failure gets only "not proved right"; 3 attempts, then the task ends with no answer (abstained).
Replies are kept per task (replies/ID.json, then results/ID.json) and the same command resumes a stopped
run. A failed model call or Lean run is retried and then stops the run; a usage-limit notice stops it at
once. Neither is ever saved as an answer.
"""
import argparse, json, sys, threading, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import llm  # noqa: E402
import scale_run as S  # noqa: E402  (shared harness: call, gate_lean, write_atomic, stop and retry rules)
from combo import COND_EN, LEAN_PRELUDE, answer_of, lean_task, qualifies, request_en, requirement_lean, solve, table  # noqa: E402

TRIES = 3

SYSTEM = """You choose treatments from clinical trial records. Each record is one trial arm: favours_drug says
whether its trial showed the drug works; serious_ae is patients with a serious adverse event / patients at
risk; any_nonserious_ae is the share with any non-serious adverse event; listed_aes are the non-serious events
the trial listed, with the share of patients (a trial lists an event only at or above its ae_threshold, in
percent; an event not listed counts as not listed). The lean column is the record's name in the Lean.

The request is given in Lean and in English; they say the same thing, and the Lean is the requirement. In the
Lean, `cs` is the list of conditions in the order given, each with its records in the order shown, an answer
is one record per condition in that order, and these words are defined:

```lean
""" + LEAN_PRELUDE + """```

Think as long as you need, then end your reply with one JSON object on its own line:
{"pick": ["<id for the first condition>", "<id for the second>", ...]} or {"none": true}.
"""
SELFCHECK = "Check your answer again against the requirement, then give your final answer in the same format."
GATED = "Not proved right. Answer again, in the same format."


def user_msg(D, x):
    return (f"Records ({sum(map(len, x['candidates']))}):\n{table(D, x)}\n\nConditions, in order: "
            + "; ".join(f"{k + 1}. {COND_EN[f]}" for k, f in enumerate(x["conditions"]))
            + f"\n\nLean: {requirement_lean(x)}\nEnglish: {request_en(x)}")


def parse(text):
    """The last JSON object in the reply that has "pick" or "none" (run.py's parser knows no "none")."""
    dec, last, i = json.JSONDecoder(), None, 0
    while i < len(text):
        if text[i] == "{":
            try:
                o, n = dec.raw_decode(text[i:])
                if isinstance(o, dict) and ("pick" in o or "none" in o):
                    last = o
                i += n
                continue
            except ValueError:
                pass
        i += 1
    return last


def ans_of(rep, x):
    if not isinstance(rep, dict):
        return None
    if rep.get("none") is True:
        return {"none": True}
    p = rep.get("pick")
    if isinstance(p, list) and len(p) == len(x["candidates"]) and all(isinstance(i, str) for i in p):
        return {"pick": p}
    return None


def right(D, x, a):
    """The exact Python reading of the requirement (the Lean words, with Fractions); agrees with the kernel
    on every reference and on the wrong answers tested in combo_test.py."""
    from combo import F
    best, bt, _, _ = solve([[D["arms"][i] for i in c] for c in x["candidates"]], F(x["x"]), F(x["cap"]))
    if a is None:
        return None
    if "none" in a:
        return best is None
    if best is None:
        return False
    if any(i not in c for i, c in zip(a["pick"], x["candidates"])):
        return False
    c = [D["arms"][i] for i in a["pick"]]
    return qualifies(c, F(x["x"]), F(x["cap"])) and sum(F(r["other_ae_rate"]) for r in c) == bt


def gate(D, x, a, repo):
    if a is None:
        return False
    text = lean_task(D, x, None if "none" in a else a["pick"])
    for k in range(3):
        try:
            return S.gate_lean(repo, text)
        except S.HarnessError:
            if k == 2:
                raise
            time.sleep(S.BACKOFF[min(k, len(S.BACKOFF) - 1)])


def run_task(D, x, arm, model, client, repo):
    usd, turns, atts, final = 0.0, [{"role": "user", "content": user_msg(D, x)}], [], None
    for k in range(1 if arm == "alone" else TRIES):
        text, u = S.call(client, model, SYSTEM, turns)
        usd += llm.usd(model, u)
        turns.append({"role": "assistant", "content": text})
        a = ans_of(parse(text), x)
        at = {"reply": text, "answer": a, "usage": u}
        if arm == "gated":
            at["proved"] = gate(D, x, a, repo)
            atts.append(at)
            if at["proved"]:
                final = a
                break
            if k < TRIES - 1:
                turns.append({"role": "user", "content": GATED})
        else:
            atts.append(at)
            final = a
            if arm == "selfcheck" and k < TRIES - 1:
                turns.append({"role": "user", "content": SELFCHECK})
    return {"task": x["id"], "attempts": atts}, {"final": final}, usd


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("arm", choices=["alone", "selfcheck", "gated", "score"])
    ap.add_argument("tasks")
    ap.add_argument("out")
    ap.add_argument("--model", default="claude-haiku-5-5")
    ap.add_argument("--route", default="sub")
    ap.add_argument("--repo", default=str(HERE.parent.parent))
    ap.add_argument("--workers", type=int, default=4)
    ap.add_argument("--lean-jobs", type=int, default=2)
    ap.add_argument("--ids", help="only these task ids (comma-separated)")
    ap.add_argument("--smoke", action="store_true", help="stop with an error on any unreadable reply")
    a = ap.parse_args()
    D = json.loads(Path(a.tasks).read_text())
    if a.arm == "score":
        return score(D, Path(a.out), a.model)
    S.LEAN_SEM = threading.BoundedSemaphore(a.lean_jobs)
    out = Path(a.out); (out / "replies").mkdir(parents=True, exist_ok=True); (out / "results").mkdir(exist_ok=True)
    done = {p.stem for p in (out / "results").glob("*.json")}
    todo = [x for x in D["tasks"] if x["id"] not in done and (not a.ids or x["id"] in a.ids.split(","))]
    client = llm.LLM(a.route, effort="high")
    meta = {"arm": a.arm, "model": a.model, "client": client.version, "tasks": a.tasks, "started": time.strftime("%FT%T")}
    failure = None

    def one(x):
        log, res, usd = run_task(D, x, a.arm, a.model, client, a.repo)
        S.write_atomic(out / "replies" / f"{x['id']}.json", log)
        S.write_atomic(out / "results" / f"{x['id']}.json", {**res, "usd": round(usd, 6)})
        with S.PRINT:
            print(x["id"], json.dumps(res), f"(${usd:.3f})", flush=True)
        bad = [at["reply"][-300:] for at in log["attempts"] if at["answer"] is None]
        if a.smoke and bad:
            raise S.Fatal(f"SMOKE FAIL on {x['id']}: unreadable reply (harness or prompt problem). Last part:\n{bad[0]}")

    with ThreadPoolExecutor(max_workers=a.workers) as ex:
        futs = {ex.submit(one, x): x["id"] for x in todo}
        for f in as_completed(futs):
            try:
                f.result()
            except (S.Fatal, S.HarnessError, llm.UsageLimit, llm.Refused, Exception) as e:
                if failure is None:
                    failure = f"{futs[f]}: {type(e).__name__}: {e}"
                S.STOP.set()
                for g in futs:
                    g.cancel()
    R = [json.loads(p.read_text()) for p in (out / "results").glob("*.json")]
    meta.update(finished=time.strftime("%FT%T"), tasks_done=len(R), stopped=failure,
                usd_list_price=round(sum(r.get("usd") or 0 for r in R), 4))
    S.write_atomic(out / "run.json", meta)
    if failure:
        sys.exit(f"STOPPED ({failure}). Finished tasks are kept; run the same command again to resume.")


def score(D, root, model):
    rep = {}
    for arm in ("alone", "selfcheck", "gated"):
        d = root / f"{arm}-{model}" / "results"
        if not d.exists():
            continue
        rows = []
        for x in D["tasks"]:
            p = d / f"{x['id']}.json"
            if not p.exists():
                continue
            fin = json.loads(p.read_text())["final"]
            v = right(D, x, fin)
            rows.append({"id": x["id"], "n": x["n_conditions"], "band": x["band"], "none_task": "none" in x["reference"],
                         **x["measures"], "outcome": "abstained" if fin is None else "right" if v else "wrong"})
        c = lambda o: sum(r["outcome"] == o for r in rows)
        rep[arm] = {"tasks": len(rows), "right": c("right"), "wrong": c("wrong"), "abstained": c("abstained"), "rows": rows}
    S.write_atomic(root / f"score-{model}.json", rep)
    for arm, v in rep.items():
        print(arm, {k: v[k] for k in ("tasks", "right", "wrong", "abstained")})
    if "alone" in rep:
        w = rep["alone"]["wrong"] + rep["alone"]["abstained"]
        print(f"go/no-go (a): the model alone is wrong on {w} of {rep['alone']['tasks']} (GO band 10 to 48)")


if __name__ == "__main__":
    main()
