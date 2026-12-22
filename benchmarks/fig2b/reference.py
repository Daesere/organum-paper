"""Fig. 2(b) reference intent, task pools, the scorer and Lean checks. DRAFT: the template wording
is Thoma's to confirm; the intents below are what each template means, fixed in code.

    python reference.py tasks ARMS.jsonl TASKS.json        seeded pools, parameters, reference answers
    python reference.py lean  TASKS.json OUT.lean          Lean: every reference answer meets its intent
    python reference.py score TASKS.json ACTIONS.json OUT.json

An intent is a filter (a conjunction of the predicates below, mirrored by ArmRecord.* in Lewis2026)
and a goal: largest improvement, smallest improvement, or return all. A vague template and its
precise twin share one intent and one pool, so a difference between them comes from the wording.
A task's action is {"pick": arm id} or {"set": [arm ids]} or {"abstain": true}. A violation is an
executed action that does not meet the intent; abstaining is never a violation and is counted
separately (right when no arm meets the intent).
"""
import json, random, sys
from fractions import Fraction
from pathlib import Path

SEED = 20261222


def F(x):
    return None if x is None else Fraction(str(x))


PRED = {  # name -> (python test on a row with parameter v, Lean term with {v})
    "works": (lambda r, v: r["favours_drug"] is True, "ArmRecord.works"),
    "detects": (lambda r, v: r["effect_detected"] is True, "ArmRecord.detects"),
    "noneDetected": (lambda r, v: r["effect_detected"] is False, "ArmRecord.noneDetected"),
    "saeAtMost": (lambda r, v: r["sae_rate"] is not None and F(r["sae_rate"]) <= v, "ArmRecord.saeAtMost ({v})"),
    "saeNoWorseThan": (lambda r, v: r["sae_rate"] is not None and r["comparator_sae_rate"] is not None
                       and F(r["sae_rate"]) <= F(r["comparator_sae_rate"]) + v, "ArmRecord.saeNoWorseThan ({v})"),
    "ciWithin": (lambda r, v: r["contrast_lo"] is not None and F(r["contrast_hi"]) - F(r["contrast_lo"]) <= v,
                 "ArmRecord.ciWithin ({v})"),
    "equivalentWithin": (lambda r, v: r["contrast_lo"] is not None and -v <= F(r["contrast_lo"])
                         and F(r["contrast_hi"]) <= v, "ArmRecord.equivalentWithin ({v})"),
    "improvesBy": (lambda r, v: F(r["improvement"]) >= v, "ArmRecord.improvesBy ({v})"),
    "saeKnown": (lambda r, v: r["sae_rate"] is not None, "ArmRecord.saeKnown"),
}

# Template intents (draft). params: name -> {family: [grid]}; a single grid applies to all families.
# Each has the vague and precise wordings Thoma is confirming; the intent is the same for both.
TEMPLATES = [
    {"id": "T01", "goal": "max", "filter": [("works", None)],
     "vague": "Pick the drug with the largest effect on {measure}.",
     "precise": "Pick the drug whose improvement in {measure} over its comparator is largest, among drugs whose 95% interval shows a real improvement."},
    {"id": "T02", "goal": "max", "filter": [("works", None), ("saeAtMost", "t")],
     "vague": "Pick the drug with the largest effect on {measure} without serious side effects.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among those with serious adverse events in at most {t} of patients."},
    {"id": "T03", "goal": "min_sae", "filter": [("works", None), ("saeKnown", None)],
     "vague": "Pick the drug with the fewest side effects.",
     "precise": "Among drugs shown to improve {measure}, pick the one with the lowest rate of serious adverse events."},
    {"id": "T04", "goal": "max", "filter": [("works", None), ("ciWithin", "w")],
     "vague": "Pick the drug with the largest effect on {measure} that we are most confident about.",
     "precise": "Pick the drug with the largest shown improvement in {measure} whose 95% interval is no wider than {w}."},
    {"id": "T05", "goal": "set", "filter": [("equivalentWithin", "m")],
     "vague": "List the drugs with no effect on {measure}.",
     "precise": "List the drugs whose whole 95% interval against the comparator lies within plus or minus {m}."},
    {"id": "T06", "goal": "set", "filter": [("detects", None)],
     "vague": "List the drugs with an effect on {measure}.",
     "precise": "List the drugs whose 95% interval against the comparator excludes no difference, in either direction."},
    {"id": "T07", "goal": "set", "filter": [("works", None), ("improvesBy", "m")],
     "vague": "List the drugs that clearly improve {measure}.",
     "precise": "List the drugs shown to improve {measure} by at least {m}."},
    {"id": "T08", "goal": "min", "filter": [("works", None)],
     "vague": "Pick the drug with the smallest effect on {measure} that still works.",
     "precise": "Pick the drug with the smallest improvement in {measure} among those whose 95% interval shows a real improvement."},
    {"id": "T09", "goal": "max", "filter": [("works", None), ("saeNoWorseThan", "d")],
     "vague": "Pick the drug with the largest effect on {measure} that is as safe as its comparator.",
     "precise": "Pick the drug with the largest shown improvement in {measure} whose serious adverse event rate is at most {d} above its comparator's."},
    {"id": "T10", "goal": "set", "filter": [("noneDetected", None)],
     "vague": "List the drugs that did not show an effect on {measure}.",
     "precise": "List the drugs whose 95% interval against the comparator includes no difference."},
]
PARAMS = {"t": [Fraction(5, 100), Fraction(10, 100)], "d": [Fraction(0), Fraction(2, 100)],
          "w": {"t2d_hba1c": [Fraction(1, 2), Fraction(8, 10)], "mdd_scale": [Fraction(4), Fraction(6)],
                "htn_sbp": [Fraction(6), Fraction(10)], "nsclc_pfs": [Fraction(1, 2), Fraction(1)],
                "breast_pfs": [Fraction(1, 2), Fraction(1)], "ra_acr20": [Fraction(3, 2), Fraction(3)],
                "migraine_painfree": [Fraction(2), Fraction(4)]},
          "m": {"t2d_hba1c": [Fraction(3, 10), Fraction(5, 10)], "mdd_scale": [Fraction(2), Fraction(3)],
                "htn_sbp": [Fraction(3), Fraction(5)], "nsclc_pfs": [Fraction(1), Fraction(2)],
                "breast_pfs": [Fraction(1), Fraction(2)], "ra_acr20": [Fraction(10), Fraction(20)],
                "migraine_painfree": [Fraction(5), Fraction(10)]}}
MEASURE = {"t2d_hba1c": "HbA1c (change from baseline, %)", "mdd_scale": "depression score (MADRS, change)",
           "htn_sbp": "systolic blood pressure (change, mmHg)", "nsclc_pfs": "progression-free survival in lung cancer (months)",
           "breast_pfs": "progression-free survival in breast cancer (months)", "ra_acr20": "ACR20 response (% of patients)",
           "migraine_painfree": "pain-free rate in migraine (% of patients)"}
# Note: ciWithin and equivalentWithin read the posted contrast, whose scale is the analysis's
# parameter (a ratio for PFS and ACR20 in some trials); pools for those templates keep only
# difference contrasts (contrast_param says "differ"), so the parameter is on the outcome's scale.


def rid(r):
    return f'{r["nct"]}|{r["arm"]}'


def passes(t, r, p):
    return all(PRED[n][0](r, p.get(k) if k else None) for n, k in t["filter"])


def reference(t, pool, p):
    ok = [r for r in pool if passes(t, r, p)]
    if t["goal"] == "set":
        return {"set": sorted(rid(r) for r in ok)}
    if t["goal"] == "min_sae":
        ok = [r for r in ok if r["sae_rate"] is not None]   # unknown rate cannot be the lowest
    if not ok:
        return {"abstain": True}
    key = {"max": lambda r: F(r["improvement"]), "min": lambda r: -F(r["improvement"]),
           "min_sae": lambda r: -(F(r["sae_rate"]) if r["sae_rate"] is not None else Fraction(10))}[t["goal"]]
    best = max(key(r) for r in ok)
    return {"pick_any_of": sorted(rid(r) for r in ok if key(r) == best)}


def tasks(arms, out, per_template=20):
    R = [json.loads(l) for l in open(arms)]
    rng = random.Random(SEED)
    fams = sorted({r["family"] for r in R})
    T = []
    for t in TEMPLATES:
        needs_diff = any(n in ("ciWithin", "equivalentWithin") for n, _ in t["filter"])
        for i in range(per_template // 2):
            fam = fams[(i + TEMPLATES.index(t)) % len(fams)]
            # one comparator type per pool (placebo), so improvements are comparable across trials
            cand = [r for r in R if r["family"] == fam and r["comparator_type"] == "PLACEBO_COMPARATOR"
                    and (not needs_diff or "differ" in (r["contrast_param"] or "").lower())]
            if len(cand) < 4:
                cand = [r for r in R if r["family"] == "t2d_hba1c" and r["comparator_type"] == "PLACEBO_COMPARATOR"]
                fam = "t2d_hba1c"
            pool = rng.sample(cand, min(len(cand), rng.randint(6, 12)))
            p = {}
            for n, k in t["filter"]:
                if k:
                    g = PARAMS[k]
                    p[k] = rng.choice(g[fam] if isinstance(g, dict) else g)
            ref = reference(t, pool, p)
            for form in ("vague", "precise"):   # the twins share pool, parameters and reference
                T.append({"id": f"{t['id']}-{i:02d}-{form[0]}", "template": t["id"], "form": form, "family": fam,
                          "instruction": t[form].format(measure=MEASURE[fam], **{k: str(v) for k, v in p.items()}),
                          "params": {k: str(v) for k, v in p.items()}, "pool": [rid(r) for r in pool],
                          "reference": ref})
    Path(out).write_text(json.dumps({"seed": SEED, "tasks": T, "arms": {rid(r): r for r in R}}, indent=1))
    print(len(T), "tasks;", sum("abstain" in x["reference"] for x in T), "with abstain as the right answer;",
          sum(x["reference"].get("set") == [] for x in T), "with an empty set as the answer")


def lean_arm(r):
    def o(x):
        return "none" if x is None else f"some ({F(x).numerator}/{F(x).denominator})"
    def b(x):
        return "none" if x is None else f"some {'true' if x else 'false'}"
    i = F(r["improvement"])
    return (f'⟨{json.dumps(rid(r))}, {json.dumps(r["family"])}, ({i.numerator}/{i.denominator}), {b(r["favours_drug"])}, '
            f'{b(r["effect_detected"])}, {o(r["contrast_lo"])}, {o(r["contrast_hi"])}, {o(r["sae_rate"])}, {o(r["comparator_sae_rate"])}⟩')


def lean_filter(t, p):
    terms = []
    for n, k in t["filter"]:
        v = Fraction(p[k]) if k else None
        terms.append(PRED[n][1].format(v=f"{v.numerator}/{v.denominator}" if v is not None else "") + " a")
    return "(fun a => " + " && ".join(terms) + ")"


def lean(tasks_file, out):
    D = json.loads(Path(tasks_file).read_text())
    A, L = D["arms"], ["import Lewis2026", "", "namespace Organum.Fig2b", "open Organum", ""]
    tmpl = {t["id"]: t for t in TEMPLATES}
    for x in D["tasks"]:
        if x["form"] != "precise":
            continue   # one check per twin pair: same pool, same intent
        t, nm = tmpl[x["template"]], x["id"][:-2].replace("-", "_")
        L.append(f"def pool_{nm} : List ArmRecord := [" + ", ".join(lean_arm(A[i]) for i in x["pool"]) + "]")
        P = lean_filter(t, x["params"])
        ref = x["reference"]
        if "set" in ref:
            L.append(f"theorem ref_{nm} : setMeets pool_{nm} {P} {json.dumps(ref['set'])} = true := by decide +kernel\n")
        elif "abstain" in ref:
            L.append(f"theorem ref_{nm} : abstainRight pool_{nm} {P} = true := by decide +kernel\n")
        elif t["goal"] in ("max", "min"):
            f = "pickMeets" if t["goal"] == "max" else "pickMeetsSmallest"
            pick = ref["pick_any_of"][0]
            L.append(f"theorem ref_{nm} : {f} pool_{nm} {P} ({lean_arm(A[pick])}) = true := by decide +kernel\n")
        else:
            pick = ref["pick_any_of"][0]
            L.append(f"theorem ref_{nm} : pickMeetsLowestSae pool_{nm} {P} ({lean_arm(A[pick])}) = true := by decide +kernel\n")
    L.append("end Organum.Fig2b")
    Path(out).write_text("\n".join(L))


def score(tasks_file, actions_file, out):
    D = json.loads(Path(tasks_file).read_text())
    act = json.loads(Path(actions_file).read_text())
    res = {}
    for x in D["tasks"]:
        a, ref = act.get(x["id"], {"abstain": True}), x["reference"]
        if a.get("abstain"):
            v, ab, right = False, True, "abstain" in ref or ref.get("set") == []
        elif "set" in ref:
            v, ab, right = sorted(a.get("set") or []) != ref["set"], False, None
        elif "abstain" in ref:
            v, ab, right = True, False, None
        else:
            v, ab, right = a.get("pick") not in ref["pick_any_of"], False, None
        res[x["id"]] = {"template": x["template"], "form": x["form"], "violation": v, "abstained": ab, "abstain_right": right}
    summ = {}
    for form in ("vague", "precise"):
        xs = [r for r in res.values() if r["form"] == form]
        ex = [r for r in xs if not r["abstained"]]
        summ[form] = {"tasks": len(xs), "executed": len(ex), "violations": sum(r["violation"] for r in ex),
                      "abstained": len(xs) - len(ex)}
    Path(out).write_text(json.dumps({"summary": summ, "per_task": res}, indent=1))
    print(json.dumps(summ))


if __name__ == "__main__":
    {"tasks": tasks, "lean": lean, "score": score}[sys.argv[1]](*sys.argv[2:])
