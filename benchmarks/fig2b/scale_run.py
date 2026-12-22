"""Fig. 2(b) scaling test arms (design: scale-design.md). Every arm gets the same records, the same
steps and the same Lean + English requirement per step, and answers each step from its own
previous answer.

    python scale_run.py prompt|selfcheck|gated TASKS.json OUT_DIR [--ids a,b] [--model claude-haiku-5-5]

prompt: one answer per step. selfcheck: after each answer, asked twice more to recheck it (no
feedback), so 3 attempts per step. gated: each answer is proved by `decide +kernel` before the next
step; a failure gets only "not proved right"; 3 attempts per step, then the task ends unexecuted.
Every reply is kept in OUT_DIR and a run resumes from it.
"""
import argparse, json, sys, time
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import llm  # noqa: E402
from run import parse, run_lean  # noqa: E402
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


def rows_cx(D, ids):
    """Complexity-test rows: only fields that mean the same for every outcome."""
    f = lambda v: "" if v is None else f"{float(v):g}"
    out = ["id,favours_drug,serious_ae,comparator_serious_ae,weeks,listed_aes,ae_threshold,min_age,max_age"]
    for i in ids:
        r = D["arms"][i]
        aes = ("no event table" if r["named_aes"] is None else
               ";".join(f"{k} {float(v) * 100:.1f}%" for k, v in r["named_aes"].items()) or "nothing listed")
        out.append(",".join([json.dumps(i), {True: "true", False: "false", None: "unknown"}[r["favours_drug"]],
                             f"{r['sae_counts'][0]}/{r['sae_counts'][1]}", f"{r['comparator_sae_counts'][0]}/{r['comparator_sae_counts'][1]}",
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


def check(D, prev, st, a, repo):
    if a is None:
        return False
    arg = a["keep"] if "keep" in a else (None if a.get("abstain") else a["pick"])
    text = ("import Lewis2026\nopen Organum\nset_option maxRecDepth 200000\nset_option maxHeartbeats 0\n\n" f"def prev : List ArmRecord := {lean_prev(D, prev)}\n\n"
            f"theorem gate : {step_check(st, 'prev', arg)} := by decide +kernel\n\n#print axioms gate\n")
    return run_lean(repo, text)[0]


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
    system = (HERE / "prompts" / ("cx_common.md" if D.get("cols") else "scale_common.md")).read_text()
    if a.arm != "prompt":
        system += (HERE / "prompts" / f"scale_{a.arm}.md").read_text()
    client = llm.LLM(a.route, effort="high")
    acts_f = out / "actions.json"
    acts = json.loads(acts_f.read_text()) if acts_f.exists() else {}
    meta = {"arm": a.arm, "model": a.model, "client": client.version, "tasks": a.tasks, "started": time.strftime("%FT%T")}
    usd = 0.0
    for x in T:
        if x["id"] in acts:
            continue
        log, prev = {"task": x["id"], "steps": []}, x["pool"]
        turns = [{"role": "user", "content": f"Records ({len(prev)}):\n{rows(D, prev)}\n\n{step_msg(x, 0)}"}]
        final, ended = None, None
        for j, st in enumerate(x["steps"]):
            if j > 0:
                turns.append({"role": "user", "content": step_msg(x, j)})
            sl = {"step": j, "attempts": []}
            ans = None
            for k in range(1 if a.arm == "prompt" else TRIES):
                text, u = client.call(a.model, system, turns)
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
        acts[x["id"]] = {"final": final, "ended": ended}
        (out / "replies" / f"{x['id']}.json").write_text(json.dumps(log, indent=1))
        acts_f.write_text(json.dumps(acts, indent=1))
        print(x["id"], json.dumps(acts[x["id"]]), f"(${usd:.2f})", flush=True)
        if a.smoke:
            bad = [at["reply"][-300:] for s_ in log["steps"] for at in s_["attempts"] if at["answer"] is None]
            if bad or (ended and "no usable answer" in ended and a.arm != "gated"):
                sys.exit(f"SMOKE FAIL on {x['id']}: unreadable reply (harness or prompt problem). Last part:\n{bad[:1]}")
    meta.update(finished=time.strftime("%FT%T"), usd_list_price=round(usd, 4))
    (out / "run.json").write_text(json.dumps(meta, indent=1))


if __name__ == "__main__":
    main()
