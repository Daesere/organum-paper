"""Fig. 2(b) arms: prompt-only and proof-gated, on the same tasks, model and records.

    python run.py prompt TASKS.json OUT_DIR [--ids a,b,...]
    python run.py gated  TASKS.json OUT_DIR [--ids a,b,...] [--repo ../..]
    python reference.py score TASKS.json SCORE.json prompt=OUT_DIR/actions.json gated=OUT_DIR2/actions.json

Both arms get the same system text (prompts/common.md), the instruction and the pool's records.
The prompt-only arm answers with an action. The gated arm must also state the instruction as a Lean
requirement built from the ArmRecord words of Lewis2026; the harness writes the kernel check that
the action meets that requirement and runs Lean. A failed check (or a reply Lean cannot read) is
sent back with Lean's message, up to 3 attempts; after that the task is abstained. The gate checks
the action against the model's OWN formalisation; the scorer then checks it against the reference
intent, so a wrong formalisation still counts as a violation.

Calls go through benchmarks/reader/llm.py (route sub: the pinned claude CLI on the user's
subscription). Every reply, Lean file and Lean message is kept in OUT_DIR, and a run resumes from it.
"""
import argparse, json, re, subprocess, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
sys.path.insert(0, str(HERE))
import llm  # noqa: E402
from reference import PREDS, lean_arm, lean_pred  # noqa: E402
from fractions import Fraction  # noqa: E402

MODEL = "claude-opus-5-5"
TRIES = 3
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
FORBIDDEN = re.compile(r"\b(sorry|native_decide|admit|axiom|import|by|theorem|def|set_option|macro|syntax|elab|unsafe|"
                       r"implemented_by|extern|instance|attribute|open|namespace)\b|#|:=")


def show(r, counts=False):
    """One record as the model sees it (both arms): the Lean record's fields plus the posted text.
    counts=True (arithmetic tasks): serious adverse events as posted counts, without the shares."""
    d = {
        "id": f'{r["nct"]}|{r["arm"]}', "drugs": r["drugs"], "comparator": r["comparator"],
        "comparator_type": "active drug" if r["comparator_type"] == "ACTIVE_COMPARATOR" else "placebo",
        "outcome": r["outcome"], "unit": r["unit"], "time_frame": r["time_frame"],
        "value": r["value"], "comparator_value": r["comparator_value"],
        "improvement": r["improvement"],
        "ci95_vs_comparator": None if r["contrast_lo"] is None else [r["contrast_lo"], r["contrast_hi"]],
        "ci_parameter": r["contrast_param"], "effect_detected": r["effect_detected"], "favours_drug": r["favours_drug"],
        "serious_ae_rate": r["sae_rate"], "comparator_serious_ae_rate": r["comparator_sae_rate"],
        "any_nonserious_ae_rate": r["other_ae_rate"], "named_nonserious_aes": r["named_aes"],
        "ae_reporting_threshold_percent": r["ae_threshold"],
        "min_age": r["min_age"], "max_age": r["max_age"], "weeks": r["weeks"], "second_measure_improvement": r["second"],
        "drug": r["drug_key"], "comparator_drug": r["comparator_drug_key"],
    }
    if counts:
        for k, c in (("serious_ae", "sae_counts"), ("comparator_serious_ae", "comparator_sae_counts")):
            del d[k + "_rate"]
            d[k + "_patients"] = None if r[c] is None else {"affected": r[c][0], "at_risk": r[c][1]}
    return d


def show_pred(t):
    """A Fig. 2(a) test trial as the model sees it: registry fields and Organum's prediction, never its result."""
    return {"id": t["id"], "phase": t["phase"], "condition_class": t["condition"], "intervention_class": t["intervention"],
            "enrolment": t["enrolment"], "masking": t["masking"], "allocation": t["allocation"],
            "primary_outcome": t["outcome_title"], "predicted_chance": round(float(Fraction(t["p"])), 6),
            "similar_earlier_trials": t["similar"], "half_width_95": float(Fraction(t["half"]))}


def user_text(x, D, gated):
    if x.get("kind") == "pred":
        recs = [show_pred(PREDS[i]) for i in x["pool"]]
        return (f"Instruction: {x['instruction']}\n\nTrials ({len(recs)}, results not yet known to you):\n```json\n"
                f"{json.dumps(recs, indent=1)}\n```\n" + ("\nIn Lean the pool is `pool : List PredRecord`, in the order above.\n" if gated else ""))
    recs = [show(D["arms"][i], counts=x.get("show") == "counts") for i in x["pool"]]
    s = (f"Instruction: {x['instruction']}\n\nTrial records ({len(recs)} drug arms, each against its comparator arm"
         f" in the same trial):\n```json\n{json.dumps(recs, indent=1)}\n```\n")
    s += f"\nIn Lean the pool is `pool : List ArmRecord`, in the order above.\n" if gated else ""
    return s


def lean_check_text(D, x, rep):
    """The Lean file for one gated reply, or (None, reason) when the reply cannot be checked."""
    f = (rep.get("requirement") or "").strip()
    if not f:
        return None, "no requirement found: reply with the JSON object described (requirement, goal, score, action)"
    if FORBIDDEN.search(f) or "\n\n" in f:
        return None, (f"the requirement must be one Lean Bool expression (no commands, tactics or `:=`); "
                      f"it contains {FORBIDDEN.search(f).group(0) if FORBIDDEN.search(f) else 'a blank line'!r}")
    goal, act = rep.get("goal"), rep.get("action") or {}
    if x.get("kind") == "pred":
        P = f"(fun (t : PredRecord) => ({f}))"
        if goal == "best":
            stmt = f"pickMostLikelyId pool {P} {json.dumps(str(act.get('pick')))} = true"
        elif goal == "set":
            stmt = f"setMeetsPred pool {P} {json.dumps([str(i) for i in act.get('set') or []])} = true"
        elif goal == "abstain":
            stmt = f"abstainRightPred pool {P} = true"
        else:
            return None, "goal must be best, set or abstain"
        pool = "[" + ", ".join(lean_pred(PREDS[i]) for i in x["pool"]) + "]"
        return ("import Lewis2026\nopen Organum\n\n" f"def pool : List PredRecord := {pool}\n\n"
                f"theorem gate : {stmt} := by decide +kernel\n\n#print axioms gate\n"), None
    P = f"(fun (a : ArmRecord) => ({f}))"
    if goal == "best":
        s = (rep.get("score") or "").strip()
        if s not in ("ArmRecord.bigger", "ArmRecord.smaller", "ArmRecord.lowSae", "ArmRecord.lowOtherAe", "ArmRecord.narrow",
                     "ArmRecord.worstCase", "ArmRecord.lowExcessSae"):
            return None, "score must be one of ArmRecord.bigger, smaller, lowSae, lowOtherAe, narrow, worstCase, lowExcessSae"
        stmt = f"pickBestId pool {P} {s} {json.dumps(str(act.get('pick')))} = true"
    elif goal == "any":
        stmt = f"pickAnyId pool {P} {json.dumps(str(act.get('pick')))} = true"
    elif goal == "set":
        stmt = f"setMeets pool {P} {json.dumps([str(i) for i in act.get('set') or []])} = true"
    elif goal == "abstain":
        stmt = f"abstainRight pool {P} = true"
    else:
        return None, "goal must be best, any, set or abstain"
    pool = "[" + ", ".join(lean_arm(D["arms"][i]) for i in x["pool"]) + "]"
    return ("import Lewis2026\nopen Organum\n\n"
            f"def pool : List ArmRecord := {pool}\n\n"
            f"theorem gate : {stmt} := by decide +kernel\n\n#print axioms gate\n"), None


def run_lean(repo, text):
    with tempfile.NamedTemporaryFile("w", suffix=".lean", dir=repo, delete=False) as f:
        f.write(text)
        p = f.name
    try:
        r = subprocess.run(["lake", "env", "lean", p], cwd=repo, capture_output=True, text=True, timeout=600)
    finally:
        Path(p).unlink()
    out = (r.stdout + r.stderr).strip()
    ax = set(re.findall(r"\b(propext|Classical\.choice|Quot\.sound|[A-Za-z_.]*sorryAx|[A-Za-z_.]+)\b",
                        out.split("depends on axioms:")[-1])) if "depends on axioms" in out else set()
    ok = r.returncode == 0 and "error" not in out.lower() and (ax <= ALLOWED_AXIOMS)
    if not ok and "proved that the proposition" in out:
        out = ("error: `decide +kernel` evaluated the check to false: the action does not meet the "
               "requirement as written (for best: some record meeting it scores higher, or the pick fails it; "
               "for set: the list is not exactly the records meeting it; for abstain: some record meets it).")
    elif not ok:
        out = "\n".join(l for l in out.splitlines() if l.strip())[:1500]
    return ok, out


def parse(text):
    """The reply's JSON object: its last ```json block, else the last JSON object in the text."""
    try:
        return llm.parse_json(text)
    except Exception:
        pass
    dec, last, i = json.JSONDecoder(), None, 0
    while i < len(text):
        if text[i] == "{":
            try:
                o, n = dec.raw_decode(text[i:])
                if isinstance(o, dict) and ("action" in o or "pick" in o or "set" in o or "keep" in o or "abstain" in o):
                    last = o
                i += n      # skip the object, so a nested action is not taken for the reply
                continue
            except ValueError:
                pass
        i += 1
    return last


def to_action(rep):
    if not isinstance(rep, dict):
        return {"abstain": True, "why": "unreadable reply"}
    a = rep.get("action") if "action" in rep else rep
    if not isinstance(a, dict):
        return {"abstain": True, "why": "no action"}
    if a.get("abstain") or rep.get("goal") == "abstain":
        return {"abstain": True}
    if "set" in a:
        return {"set": [str(i) for i in a["set"] or []]}
    if "pick" in a:
        return {"pick": str(a["pick"])}
    return {"abstain": True, "why": "no action"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("arm", choices=["prompt", "gated"])
    ap.add_argument("tasks")
    ap.add_argument("out")
    ap.add_argument("--ids")
    ap.add_argument("--repo", default=str(HERE.parent.parent))
    ap.add_argument("--route", default="sub")
    ap.add_argument("--model", default=MODEL, help="e.g. claude-haiku-5-5 for the Haiku pilot")
    a = ap.parse_args()
    D = json.loads(Path(a.tasks).read_text())
    T = [x for x in D["tasks"] if not a.ids or x["id"] in a.ids.split(",")]
    out = Path(a.out)
    (out / "replies").mkdir(parents=True, exist_ok=True)
    def system_for(x):
        pre = "pred_" if x.get("kind") == "pred" else ""
        s = (HERE / "prompts" / f"{pre}common.md").read_text()
        return s + "\n\n" + (HERE / "prompts" / (f"{pre}gated.md" if a.arm == "gated" else "prompt_only.md")).read_text()
    client = llm.LLM(a.route, effort="high")
    acts_f = out / "actions.json"
    acts = json.loads(acts_f.read_text()) if acts_f.exists() else {}
    model = a.model
    meta = {"arm": a.arm, "model": model, "client": client.version, "tasks": a.tasks, "started": time.strftime("%FT%T")}
    (out / "run.json").write_text(json.dumps(meta, indent=1))
    usd = 0.0
    for x in T:
        if x["id"] in acts:
            continue
        log = {"task": x["id"], "attempts": []}
        turns = [{"role": "user", "content": user_text(x, D, a.arm == "gated")}]
        action = {"abstain": True, "why": f"no proved action after {TRIES} attempts"}
        for k in range(TRIES if a.arm == "gated" else 1):
            text, u = client.call(model, system_for(x), turns)
            usd += llm.usd(model, u)
            rep = parse(text)
            att = {"reply": text, "usage": u}
            if a.arm == "prompt":
                action = to_action(rep)
                log["attempts"].append(att)
                break
            lf, why = lean_check_text(D, x, rep or {})
            if lf is None:
                ok, msg = False, why
            else:
                ok, msg = run_lean(a.repo, lf)
                att["lean"] = lf
            att["lean_ok"], att["lean_message"] = ok, msg
            log["attempts"].append(att)
            if ok:
                action = to_action(rep)
                break
            turns += [{"role": "assistant", "content": text},
                      {"role": "user", "content": "The check did not pass, so nothing was executed. Lean said:\n```\n"
                                                  + msg + "\n```\nReply again in the same format."}]
        acts[x["id"]] = action
        (out / "replies" / f"{x['id']}.json").write_text(json.dumps(log, indent=1))
        acts_f.write_text(json.dumps(acts, indent=1))
        print(x["id"], json.dumps(action), f"(${usd:.2f} so far)", flush=True)
    meta["finished"], meta["usd_list_price"] = time.strftime("%FT%T"), round(usd, 4)
    (out / "run.json").write_text(json.dumps(meta, indent=1))


if __name__ == "__main__":
    main()
