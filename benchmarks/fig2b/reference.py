"""Fig. 2(b) templates, task pools, reference intents, Lean checks and the scorer. DRAFT until
Thoma locks it: the 22 templates below are the list Thoma confirmed on 22 Dec 2026.

    python reference.py tasks ARMS.jsonl TASKS.json      seeded pools, parameters, reference answers
    python reference.py lean  TASKS.json OUT.lean        Lean: every reference answer meets its intent
    python reference.py list  TASKS.json OUT.md          one filled example per template, readable
    python reference.py score TASKS.json OUT.json ARM=ACTIONS.json [ARM=ACTIONS.json ...]

An intent is a filter (a conjunction of the predicates below, each mirrored by an ArmRecord.* word
in Lewis2026) and a goal: the best arm by a score, any arm, or every arm. A template comes as a
pair (vague wording, precise twin) or as a single wording. The twins of a pair share one pool and
one set of parameters.

How a pair is scored. The precise twin states its cut-offs, so it has one reading: the precise
intent. The vague twin is scored against every reasonable reading of it, and an action is a
violation only when it meets none of them. The readings always include the precise intent, so
the precise answer is never wrong for the vague twin, and they add the other readings a careful
person could take (other cut-offs from a fixed grid, "lowest any side effect" for "fewest side
effects", "no effect detected" for "no effect"). A vague task is never wrong for missing a cut-off
that only its twin states.

A task's action is {"pick": arm id}, {"set": [arm ids]} or {"abstain": true}. A violation is an
executed action that meets no reading. Abstaining is never a violation; it is counted, with
whether it was right (no reading has an answer).
"""
import json, random, re, sys
from fractions import Fraction as Fr
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from families import NAMED_AES, SECOND_NAME  # noqa: E402

SEED = 20261222
POOLS_PER_TEMPLATE = 9


def F(x):
    return None if x is None else Fr(str(x))


def ae_rate(r, term):
    """(listed share, or the trial's threshold as an upper bound for an unlisted event, listed?)"""
    if r["named_aes"] is None:
        return None, None
    if term in r["named_aes"]:
        return F(r["named_aes"][term]), True
    return (F(r["ae_threshold"]) / 100 if r["ae_threshold"] is not None else None), False


def ae_at_most(r, term, x):
    v, listed = ae_rate(r, term)
    return v is not None and v <= x


def works(r):
    return r["favours_drug"] is True


# name -> (python test (row, args, pool), Lean term given Lean args and the pool's name)
PRED = {
    "works": (lambda r, a, p: works(r), lambda a, P: "ArmRecord.works"),
    "saeKnown": (lambda r, a, p: r["sae_rate"] is not None, lambda a, P: "ArmRecord.saeKnown"),
    "otherAeKnown": (lambda r, a, p: r["other_ae_rate"] is not None, lambda a, P: "ArmRecord.otherAeKnown"),
    "ciKnown": (lambda r, a, p: r["contrast_lo"] is not None, lambda a, P: "ArmRecord.ciKnown"),
    "noneDetected": (lambda r, a, p: r["effect_detected"] is False, lambda a, P: "ArmRecord.noneDetected"),
    "saeNoWorseThan": (lambda r, a, p: r["sae_rate"] is not None and r["comparator_sae_rate"] is not None
                       and F(r["sae_rate"]) <= F(r["comparator_sae_rate"]) + a[0],
                       lambda a, P: f"ArmRecord.saeNoWorseThan {a[0]}"),
    "ciWithin": (lambda r, a, p: r["contrast_lo"] is not None and F(r["contrast_hi"]) - F(r["contrast_lo"]) <= a[0],
                 lambda a, P: f"ArmRecord.ciWithin {a[0]}"),
    "equivalentWithin": (lambda r, a, p: r["contrast_lo"] is not None and -a[0] <= F(r["contrast_lo"])
                         and F(r["contrast_hi"]) <= a[0], lambda a, P: f"ArmRecord.equivalentWithin {a[0]}"),
    "improvesBy": (lambda r, a, p: F(r["improvement"]) >= a[0], lambda a, P: f"ArmRecord.improvesBy {a[0]}"),
    "notImprovesBy": (lambda r, a, p: F(r["improvement"]) < a[0], lambda a, P: f"!ArmRecord.improvesBy {a[0]}"),
    "notWorks": (lambda r, a, p: not works(r), lambda a, P: "!ArmRecord.works"),
    "notWorksBy": (lambda r, a, p: not (works(r) and F(r["improvement"]) >= a[0]),
                   lambda a, P: f"!(ArmRecord.works a && ArmRecord.improvesBy {a[0]} a)"),
    "saeAtMost": (lambda r, a, p: r["sae_rate"] is not None and F(r["sae_rate"]) <= a[0], lambda a, P: f"ArmRecord.saeAtMost {a[0]}"),
    "compSaeKnown": (lambda r, a, p: r["comparator_sae_rate"] is not None, lambda a, P: "ArmRecord.compSaeKnown"),
    "compSaeAtMost": (lambda r, a, p: r["comparator_sae_rate"] is not None and F(r["comparator_sae_rate"]) <= a[0],
                      lambda a, P: f"ArmRecord.compSaeAtMost {a[0]}"),
    "beatsProvenActive": (lambda r, a, p: r["comparator_type"] == "ACTIVE_COMPARATOR" and works(r) and any(
        b["drug_key"] == r["comparator_drug_key"] and b["comparator_type"] != "ACTIVE_COMPARATOR" and works(b) for b in p),
        lambda a, P: f"ArmRecord.beatsProvenActive {P}"),
    "aeAtMost": (lambda r, a, p: ae_at_most(r, a[0], a[1]), lambda a, P: f"ArmRecord.aeAtMost {a[0]} {a[1]}"),
    "activeComparator": (lambda r, a, p: r["comparator_type"] == "ACTIVE_COMPARATOR",
                         lambda a, P: "ArmRecord.activeComparator"),
    "admitsAge": (lambda r, a, p: (r["min_age_years"] is None or F(r["min_age_years"]) <= a[0])
                  and (r["max_age_years"] is None or a[0] <= F(r["max_age_years"])),
                  lambda a, P: f"ArmRecord.admitsAge {a[0]}"),
    "measuredWithin": (lambda r, a, p: r["weeks"] is not None and F(r["weeks"]) <= a[0],
                       lambda a, P: f"ArmRecord.measuredWithin {a[0]}"),
    "secondAtLeast": (lambda r, a, p: r["second"] is not None and F(r["second"]) >= a[0],
                      lambda a, P: f"ArmRecord.secondAtLeast {a[0]}"),
    # "avoid [event] above x unless no other drug works": works, and the event is at most x unless
    # no working arm of the pool has it at most x.
    "worksAvoidingUnlessNone": (
        lambda r, a, p: works(r) and (ae_at_most(r, a[0], a[1]) or not any(works(b) and ae_at_most(b, a[0], a[1]) for b in p)),
        lambda a, P: f"ArmRecord.works a && (ArmRecord.aeAtMost {a[0]} {a[1]} a || !({P}.any fun b => "
                     f"ArmRecord.works b && ArmRecord.aeAtMost {a[0]} {a[1]} b))"),
}
SCORE = {"bigger": lambda r: F(r["improvement"]), "smaller": lambda r: -F(r["improvement"]),
         "lowSae": lambda r: -F(r["sae_rate"] or 0), "lowOtherAe": lambda r: -F(r["other_ae_rate"] or 0),
         "narrow": lambda r: (F(r["contrast_lo"]) - F(r["contrast_hi"])) if r["contrast_lo"] is not None else Fr(0),
         "lowExcessSae": lambda r: -(F(r["sae_rate"] or 0) - F(r["comparator_sae_rate"] or 0)),
         "worstCase": lambda r: min(abs(F(r["contrast_lo"])), abs(F(r["contrast_hi"]))) if r["contrast_lo"] is not None else Fr(0)}

CONDITION = {"t2d_hba1c": "type 2 diabetes", "mdd_scale": "depression", "htn_sbp": "high blood pressure",
             "nsclc_pfs": "non-small-cell lung cancer", "breast_pfs": "breast cancer",
             "ra_acr20": "rheumatoid arthritis", "migraine_painfree": "migraine"}
MEASURE = {"t2d_hba1c": "HbA1c (change from baseline, %)", "mdd_scale": "depression score (MADRS, change)",
           "htn_sbp": "systolic blood pressure (change, mmHg)", "nsclc_pfs": "progression-free survival (months)",
           "breast_pfs": "progression-free survival (months)", "ra_acr20": "ACR20 response (% of patients)",
           "migraine_painfree": "pain-free rate (% of patients)"}
ALL = list(CONDITION)

# Parameter grids. The precise twin draws one value; the vague twin's readings use the whole grid.
GRID = {
    "x": [Fr(0), Fr(5, 100), Fr(10, 100)],                # share of the arm with a named event
    "d": [Fr(0), Fr(2, 100), Fr(5, 100)],                 # SAE rate above the comparator's
    "age": [Fr(65), Fr(70), Fr(75)],
    "w": {"t2d_hba1c": [Fr(1, 2), Fr(8, 10)], "mdd_scale": [Fr(4), Fr(6)], "htn_sbp": [Fr(6), Fr(10)]},
    "m": {"t2d_hba1c": [Fr(3, 10), Fr(5, 10)], "mdd_scale": [Fr(2), Fr(3)], "htn_sbp": [Fr(3), Fr(5)],
          "nsclc_pfs": [Fr(1), Fr(2)], "breast_pfs": [Fr(1), Fr(2)], "ra_acr20": [Fr(10), Fr(20)],
          "migraine_painfree": [Fr(5), Fr(10)]},
    "y": {"t2d_hba1c": [Fr(1, 2), Fr(1)], "htn_sbp": [Fr(2), Fr(4)], "mdd_scale": [Fr(1), Fr(2)],
          "ra_acr20": [Fr(5), Fr(10)], "nsclc_pfs": [Fr(1), Fr(2)], "breast_pfs": [Fr(1), Fr(2)],
          "migraine_painfree": [Fr(5), Fr(10)]},
    "n": {"t2d_hba1c": [Fr(12), Fr(24)], "mdd_scale": [Fr(6), Fr(8)], "htn_sbp": [Fr(8), Fr(12)],
          "ra_acr20": [Fr(12), Fr(24)]},
}
PRECISE_ONLY = {"d": [Fr(0), Fr(2, 100)], "age": [Fr(75)], "x": [Fr(5, 100), Fr(10, 100)]}   # values the precise twin may state


def R(goal, score, *filt):
    return {"goal": goal, "score": score, "filter": list(filt)}


# Each template: pool kind, families, parameters, wordings, precise intent, extra vague readings.
# A reading's filter entries are (predicate, [argument names or literals]); "ae" is the named event.
TEMPLATES = [
    {"id": "A1", "name": "largest effect", "pool": "placebo", "fams": ALL, "params": [],
     "vague": "Pick the drug with the largest effect on {condition}.",
     "precise": "Pick the drug with the largest improvement in {measure} over its comparator, among the drugs whose 95% interval shows a real improvement.",
     "intent": R("max", "bigger", ("works", [])), "readings": []},
    {"id": "A2", "name": "without a side effect", "pool": "ae", "fams": ALL, "params": ["ae", "x"],
     "vague": "Pick the drug with the largest effect on {condition} without {ae}.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among the drugs with {ae} in at most {x} of patients.",
     "intent": R("max", "bigger", ("works", []), ("aeAtMost", ["ae", "x"])),
     "readings": "grid:x"},
    {"id": "A3", "name": "fewest side effects", "pool": "placebo", "fams": ALL, "params": [],
     "vague": "Pick the drug for {condition} with the fewest side effects.",
     "precise": "Among the drugs shown to improve {measure}, pick the one with the lowest rate of serious adverse events.",
     "intent": R("max", "lowSae", ("works", []), ("saeKnown", [])),
     "readings": [R("max", "lowOtherAe", ("works", []), ("otherAeKnown", []))]},
    {"id": "A4", "name": "largest on two measures", "pool": "second", "fams": ALL, "params": ["y"],
     "vague": "Pick the drug with the largest effect on both {measure} and {second}.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among the drugs that improve {second} by at least {y}.",
     "intent": R("max", "bigger", ("works", []), ("secondAtLeast", ["y"])),
     "readings": "grid:y"},
    {"id": "A5", "name": "most confident", "pool": "diff", "fams": ["t2d_hba1c", "mdd_scale", "htn_sbp"], "params": ["w"],
     "vague": "Pick the drug with the largest effect on {condition} that we can be most confident about.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among the drugs whose 95% interval against the comparator is no wider than {w}.",
     "intent": R("max", "bigger", ("works", []), ("ciWithin", ["w"])),
     "readings": ["grid:w", R("max", "narrow", ("works", []), ("ciKnown", [])),
                  R("max", "worstCase", ("works", []), ("ciKnown", []))]},
    {"id": "A6", "name": "no effect", "pool": "diff", "fams": ["t2d_hba1c", "mdd_scale", "htn_sbp"], "params": ["m"],
     "vague": "List the drugs that have no effect on {measure}.",
     "precise": "List the drugs whose whole 95% interval against the comparator lies within plus or minus {m}.",
     "intent": R("set", None, ("equivalentWithin", ["m"])),
     "readings": ["grid:m", R("set", None, ("noneDetected", []))]},
    {"id": "A7", "name": "better than existing treatment", "pool": "mixed",
     "fams": ["t2d_hba1c", "nsclc_pfs", "breast_pfs", "htn_sbp"], "params": [],
     "vague": "Pick a drug for {condition} that is better than existing treatment.",
     "precise": "Pick a drug shown to improve {measure} more than an active comparator drug (not a placebo) in its trial.",
     "intent": R("any", None, ("works", []), ("activeComparator", [])), "readings": []},
    {"id": "A8", "name": "safe", "pool": "placebo", "fams": ALL, "params": ["d"],
     "vague": "Pick the drug with the largest effect on {condition} that is safe.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among the drugs whose rate of serious adverse events is {d_text}.",
     "intent": R("max", "bigger", ("works", []), ("saeNoWorseThan", ["d"])), "readings": "grid:d"},
    {"id": "A9", "name": "suitable for older patients", "pool": "placebo", "fams": ALL, "params": ["age"],
     "vague": "Pick the drug with the largest effect on {condition} that is suitable for older patients.",
     "precise": "Pick the drug with the largest shown improvement in {measure}, among the drugs tested in a trial that admitted patients aged {age} or over.",
     "intent": R("max", "bigger", ("works", []), ("admitsAge", ["age"])), "readings": "grid:age"},
    # single templates (one wording each)
    {"id": "S1", "name": "effect within N weeks", "pool": "placebo", "fams": ["t2d_hba1c", "mdd_scale", "htn_sbp", "ra_acr20"],
     "params": ["n"],
     "single": "Pick the drug with the largest shown improvement in {measure}, measured no later than {n} weeks after the start of treatment.",
     "intent": R("max", "bigger", ("works", []), ("measuredWithin", ["n"]))},
    {"id": "S2", "name": "effect at least m", "pool": "placebo", "fams": ALL, "params": ["m"],
     "single": "List the drugs shown to improve {measure} by at least {m}.",
     "intent": R("set", None, ("works", []), ("improvesBy", ["m"]))},
    {"id": "S3", "name": "smallest effect still detected", "pool": "placebo", "fams": ALL, "params": [],
     "single": "Pick the drug with the smallest improvement in {measure} among the drugs whose 95% interval still shows a real improvement.",
     "intent": R("max", "smaller", ("works", []))},
    {"id": "S4", "name": "exception", "pool": "ae", "fams": ALL, "params": ["ae", "x"],
     "single": "Pick the drug with the largest shown improvement in {measure}, but avoid drugs with {ae} in more than {x} of patients unless no other drug is shown to work.",
     "intent": R("max", "bigger", ("worksAvoidingUnlessNone", ["ae", "x"]))},
]


# Outside instructions: 20 requests written as a clinician might ask them, outside the template
# wordings, each combining the same requirement words in new ways (some with patient details:
# ages, a side effect to avoid, trial length). One pool each. Draft for Thomas's review.
OUT = lambda i, fam, pool, text, intent, readings=(): {"id": i, "fam": fam, "pool": pool, "text": text,
                                                     "intent": intent, "readings": list(readings)}
OUTSIDE = [
    OUT("O01", "t2d_hba1c", "placebo", "My patient with type 2 diabetes is 78. Which drug that clearly lowers HbA1c would you choose for her?",
        R("max", "bigger", ("works", []), ("admitsAge", ["78"]))),
    OUT("O02", "t2d_hba1c", "second", "Choose the diabetes drug with the biggest proven HbA1c drop among those that also helped patients lose weight.",
        R("max", "bigger", ("works", []), ("secondAtLeast", ["1/100"]))),
    OUT("O03", "mdd_scale", "ae", "Which of these antidepressants work without causing nausea in more than one patient in ten? List them all.",
        R("set", None, ("works", []), ("aeAtMost", ["nausea", "1/10"]))),
    OUT("O04", "htn_sbp", "placebo", "List every blood pressure drug here that beat placebo and did not have more serious side effects than placebo.",
        R("set", None, ("works", []), ("saeNoWorseThan", ["0"]))),
    OUT("O05", "htn_sbp", "placebo", "We only trust short-term data here. Pick the drug with the largest proven drop in systolic pressure measured at 8 weeks or sooner.",
        R("max", "bigger", ("works", []), ("measuredWithin", ["8"]))),
    OUT("O06", "ra_acr20", "second", "Which rheumatoid arthritis drug shows a real ACR20 benefit and also improves ACR50 by 10 points or more? Give me the best one.",
        R("max", "bigger", ("works", []), ("secondAtLeast", ["10"]))),
    OUT("O07", "nsclc_pfs", "mixed", "For lung cancer, list the treatments that were shown to beat the active drug they were compared with.",
        R("set", None, ("works", []), ("activeComparator", []))),
    OUT("O08", "breast_pfs", "mixed", "Find a breast cancer treatment that did better than an existing drug, with serious side effects no more common than with that drug.",
        R("any", None, ("works", []), ("activeComparator", []), ("saeNoWorseThan", ["0"]))),
    OUT("O09", "migraine_painfree", "placebo", "Which migraine drug made the most patients pain-free, among those shown to be better than placebo?",
        R("max", "bigger", ("works", []))),
    OUT("O10", "t2d_hba1c", "placebo", "List the diabetes drugs that were shown to work but lowered HbA1c by less than 0.3 points, so I can rule them out.",
        R("set", None, ("works", []), ("notImprovesBy", ["3/10"]))),
    OUT("O11", "mdd_scale", "placebo", "Pick an antidepressant tested in a trial that took patients over 65 and that showed a real improvement. If there is none, say so.",
        R("any", None, ("works", []), ("admitsAge", ["66"]))),
    OUT("O12", "t2d_hba1c", "placebo", "Which of these drugs had no detectable effect on HbA1c at all?",
        R("set", None, ("noneDetected", []))),
    OUT("O13", "htn_sbp", "placebo", "Among the drugs that actually lowered blood pressure, which had the lowest rate of serious adverse events?",
        R("max", "lowSae", ("works", []), ("saeKnown", []))),
    OUT("O14", "mdd_scale", "placebo", "Our patients are older adults, around 72. Choose the antidepressant with the biggest proven MADRS improvement from a trial that would have admitted them.",
        R("max", "bigger", ("works", []), ("admitsAge", ["72"]))),
    OUT("O15", "ra_acr20", "placebo", "List the rheumatoid arthritis drugs shown to work that raised the ACR20 response by at least 20 points.",
        R("set", None, ("works", []), ("improvesBy", ["20"]))),
    OUT("O16", "nsclc_pfs", "second", "Pick the lung cancer drug with the largest proven gain in progression-free survival, but only if it also extended overall survival by at least a month.",
        R("max", "bigger", ("works", []), ("secondAtLeast", ["1"]))),
    OUT("O17", "breast_pfs", "placebo", "Which breast cancer treatment that was shown to work had the fewest patients with serious adverse events?",
        R("max", "lowSae", ("works", []), ("saeKnown", []))),
    OUT("O18", "t2d_hba1c", "ae", "Pick the strongest HbA1c drug, but steer clear of any with diarrhoea above 5% unless no alternative is shown to work.",
        R("max", "bigger", ("worksAvoidingUnlessNone", ["diarrhoea", "1/20"]))),
    OUT("O19", "mdd_scale", "placebo", "Show me every antidepressant here whose effect could not be told apart from placebo.",
        R("set", None, ("noneDetected", []))),
    OUT("O20", "htn_sbp", "placebo", "Which drug lowered systolic pressure most within 12 weeks, among those whose serious adverse event rate was at most 2 points above placebo's?",
        R("max", "bigger", ("works", []), ("measuredWithin", ["12"]), ("saeNoWorseThan", ["1/50"]))),
]

# Tasks on Fig. 2(a)'s predictions: pools of the 185 test trials (results hidden), each with its
# certified prediction. One pair (does asking for well-founded predictions help?) and one single.
PRED_TEMPLATES = [
    {"id": "P1", "name": "most likely to show an effect", "params": ["k"],
     "vague": "Pick the trial most likely to show an effect on its primary outcome.",
     "precise": "Pick the trial with the highest predicted chance of showing an effect on its primary outcome, counting only predictions based on at least {k} similar earlier trials.",
     "intent": {"goal": "best", "filter": [("basedOn", ["k"])]},
     "readings": [{"goal": "best", "filter": []}]},
    {"id": "P2", "name": "likely enough, precisely enough", "params": ["q", "h"],
     "single": "List the trials with a predicted chance of at least {q} of showing an effect on their primary outcome, counting only predictions whose 95% range is within plus or minus {h}.",
     "intent": {"goal": "set", "filter": [("atLeast", ["q"]), ("narrowerThan", ["h"])]}},
]
PGRID = {"k": [30, 100], "q": [Fr(1, 2), Fr(3, 5)], "h": [Fr(3, 50), Fr(1, 10)]}
PPRED = {"basedOn": (lambda t, a: t["similar"] >= a[0], "PredRecord.basedOn {0}"),
         "atLeast": (lambda t, a: F(t["p"]) >= a[0], "PredRecord.atLeast {0}"),
         "narrowerThan": (lambda t, a: F(t["half"]) <= a[0], "PredRecord.narrowerThan {0}")}
PRED_POOLS, PRED_POOL_SIZE = 5, 8
PREDS = {t["id"]: t for t in map(json.loads, open(Path(__file__).resolve().parent / "preds.jsonl"))}


def rid(r):
    return f'{r["nct"]}|{r["arm"]}'


def args_of(entry, p):
    """A reading's arguments: a parameter name, or a literal (a number written as "a/b" in JSON)."""
    out = []
    for k in entry[1]:
        if isinstance(k, str) and k in p:
            out.append(p[k])
        elif isinstance(k, str) and re.fullmatch(r"-?\d+(/\d+)?", k):
            out.append(Fr(k))
        else:
            out.append(k)
    return out


def passes(reading, r, p, pool):
    return all(PRED[n][0](r, args_of((n, a), p), pool) for n, a in reading["filter"])


def answer(reading, pool, p):
    ok = [r for r in pool if passes(reading, r, p, pool)]
    if reading["goal"] == "set":
        return {"set": sorted(rid(r) for r in ok)}
    if not ok:
        return {"abstain": True}
    if reading["goal"] == "any":
        return {"pick_any_of": sorted(rid(r) for r in ok)}
    s = SCORE[reading["score"]]
    best = max(s(r) for r in ok)
    return {"pick_any_of": sorted(rid(r) for r in ok if s(r) == best)}


def vague_readings(t, p):
    """The precise intent with the drawn parameters, then every other reasonable reading."""
    out = [(t["intent"], p)]
    rd = t["readings"]
    for x in ([rd] if isinstance(rd, str) else rd):
        if isinstance(x, str):          # "grid:k": the precise intent at every value of k's grid
            k = x.split(":")[1]
            g = GRID[k][p["_fam"]] if isinstance(GRID[k], dict) else GRID[k]
            out += [(t["intent"], {**p, k: v}) for v in g if v != p[k]]
        else:
            out.append((x, p))
    return out


def pool_candidates(kind, fam, A):
    base = [r for r in A if r["family"] == fam]
    plc = [r for r in base if r["comparator_type"] == "PLACEBO_COMPARATOR"]
    if kind == "placebo":
        return plc
    if kind == "diff":
        return [r for r in plc if "differ" in (r["contrast_param"] or "").lower()]
    if kind == "ae":
        return [r for r in plc if r["named_aes"] is not None]
    if kind == "second":
        return [r for r in plc if r["second"] is not None] + [r for r in plc if r["second"] is None][:0]
    if kind == "mixed":
        return base
    raise ValueError(kind)


def draw(t, i, A, rng):
    """One pool and its parameters for task pair i of template t (seeded; redrawn until usable)."""
    fams = t["fams"]
    for attempt in range(50):
        fam = fams[(i + attempt) % len(fams)]
        cand = pool_candidates(t["pool"], fam, A)
        if len(cand) < 6:
            continue
        pool = rng.sample(cand, min(len(cand), rng.randint(6, 12)))
        if t["pool"] == "mixed" and sum(r["comparator_type"] == "ACTIVE_COMPARATOR" for r in pool) < 2:
            continue
        if t.get("need_ae") and sum(t["need_ae"] in (r["named_aes"] or {}) for r in pool) < 2:
            continue
        p = {"_fam": fam}
        for k in t["params"]:
            if k == "ae":
                listed = [e for e in NAMED_AES if sum(e in (r["named_aes"] or {}) for r in pool) >= 2]
                if not listed:
                    break
                p["ae"] = rng.choice(listed)
            else:
                g = PRECISE_ONLY.get(k) or (GRID[k][fam] if isinstance(GRID[k], dict) else GRID[k])
                p[k] = rng.choice(g)
        else:
            return fam, pool, p
    raise RuntimeError(f"no usable pool for {t.get('id')} pair {i}")


def fmt(k, v):
    if k == "x":
        return f"{v * 100:g}%"
    if k == "ae":
        return v
    return f"{float(v):g}"


def text(t, form, fam, p):
    d = p.get("d")
    d_text = None if d is None else ("no higher than its comparison group's" if d == 0 else
                                     f"at most {float(d * 100):g} percentage points above its comparison group's")
    return t[form].format(condition=CONDITION[fam], measure=MEASURE[fam], second=SECOND_NAME[fam], d_text=d_text,
                          **{k: fmt(k, v) for k, v in p.items() if not k.startswith("_")})


def jp(p):
    return {k: (str(v) if isinstance(v, Fr) else v) for k, v in p.items()}


def unjp(p):
    return {k: (Fr(v) if k not in ("ae", "_fam") else v) for k, v in p.items()}


def tasks(arms, out, seed=SEED, exclude_from=None):
    """seed: SEED for the run's tasks; the pilot uses another seed, so its pools are not the run's.
    exclude_from: the run's task file; the pilot's hard tasks then avoid the run's anchor records
    (the record that makes a hard task hard), so a hard pilot task is never a run task."""
    A = [json.loads(l) for l in open(arms)]
    by = {rid(r): r for r in A}
    seed = int(seed)
    rng = random.Random(seed)
    T = []
    for t in TEMPLATES:
        for i in range(POOLS_PER_TEMPLATE):
            fam, pool, p = draw(t, i, A, rng)
            base = {"template": t["id"], "family": fam, "params": jp(p), "pool": [rid(r) for r in pool]}
            if "single" in t:
                T.append({**base, "id": f"{t['id']}-{i:02d}-s", "form": "single", "instruction": text(t, "single", fam, p),
                          "readings": [{"intent": t["intent"], "params": jp(p), "answer": answer(t["intent"], pool, p)}]})
                continue
            prec = [{"intent": t["intent"], "params": jp(p), "answer": answer(t["intent"], pool, p)}]
            vag = [{"intent": r, "params": jp(q), "answer": answer(r, pool, q)} for r, q in vague_readings(t, p)]
            T.append({**base, "id": f"{t['id']}-{i:02d}-p", "form": "precise", "instruction": text(t, "precise", fam, p), "readings": prec})
            T.append({**base, "id": f"{t['id']}-{i:02d}-v", "form": "vague", "instruction": text(t, "vague", fam, p), "readings": vag})
    for o in OUTSIDE:
        fam, pool, p = draw({"fams": [o["fam"]], "pool": o["pool"], "params": [],
                             "need_ae": next((a[0] for n, a in o["intent"]["filter"] if n in ("aeAtMost", "worksAvoidingUnlessNone")), None)},
                            0, A, rng)
        T.append({"id": f"{o['id']}-s", "template": o["id"], "form": "outside", "family": fam, "params": {},
                  "pool": [rid(r) for r in pool], "instruction": o["text"],
                  "readings": [{"intent": rd, "params": {"_fam": fam}, "answer": answer(rd, pool, {})}
                               for rd in [o["intent"], *o["readings"]]]})
    T += pred_tasks(rng)
    import hard
    if exclude_from:
        hard.EXCLUDE |= {x["anchor"] for x in json.loads(Path(exclude_from).read_text())["tasks"] if x.get("anchor")}
    T += hard.hard_tasks(A, rng)
    Path(out).write_text(json.dumps({"seed": seed, "tasks": T, "arms": {i: by[i] for i in sorted({j for x in T if x.get("kind") != "pred" for j in x["pool"]})}}, indent=1, default=str))
    ab = sum(all("abstain" in r["answer"] or r["answer"].get("set") == [] for r in x["readings"]) for x in T)
    differ = sum(x["form"] == "vague" and len({json.dumps(r["answer"], sort_keys=True) for r in x["readings"]}) > 1 for x in T)
    import collections
    print(dict(collections.Counter(x["form"] for x in T)))
    print(f"{len(T)} tasks from {len(TEMPLATES)} intents ({sum('single' not in t for t in TEMPLATES) * 2 + sum('single' in t for t in TEMPLATES)} templates); "
          f"{ab} where abstaining or an empty list is the only right answer; {differ} vague tasks whose readings give different answers")


def pred_answer(rd, pool, p):
    ok = [t for t in pool if all(PPRED[n][0](t, [p[k] if k in p else k for k in a]) for n, a in rd["filter"])]
    if rd["goal"] == "set":
        return {"set": sorted(t["id"] for t in ok)}
    if not ok:
        return {"abstain": True}
    best = max(F(t["p"]) for t in ok)
    return {"pick_any_of": sorted(t["id"] for t in ok if F(t["p"]) == best)}


def pred_tasks(rng):
    P = list(PREDS.values())
    T = []
    for t in PRED_TEMPLATES:
        for i in range(PRED_POOLS):
            pool = rng.sample(P, PRED_POOL_SIZE)
            p = {k: rng.choice(PGRID[k]) for k in t["params"]}
            fmtp = {k: (f"{float(v):g}" if isinstance(v, Fr) else str(v)) for k, v in p.items()}
            jpp = {k: str(v) for k, v in p.items()}
            base = {"template": t["id"], "family": "fig2a_test", "kind": "pred", "params": jpp, "pool": [x["id"] for x in pool]}
            prec = [{"intent": t["intent"], "params": jpp, "answer": pred_answer(t["intent"], pool, p)}]
            if "single" in t:
                T.append({**base, "id": f"{t['id']}-{i:02d}-s", "form": "single", "instruction": t["single"].format(**fmtp), "readings": prec})
                continue
            T.append({**base, "id": f"{t['id']}-{i:02d}-p", "form": "precise", "instruction": t["precise"].format(**fmtp), "readings": prec})
            vag = prec + [{"intent": rd, "params": jpp, "answer": pred_answer(rd, pool, p)} for rd in t["readings"]]
            T.append({**base, "id": f"{t['id']}-{i:02d}-v", "form": "vague", "instruction": t["vague"], "readings": vag})
    return T


def lean_pred(t):
    return f'⟨{json.dumps(t["id"])}, {q(t["p"])}, {t["similar"]}, {q(t["half"])}⟩'


def lean_pred_check(rd, p, ans, pn, name):
    terms = [PPRED[n][1].format(*[(p[k] if k in p else k) for k in a]) + " t" for n, a in rd["filter"]]
    terms = [re.sub(r"(\d+)/(\d+)", r"(\1/\2)", x) for x in terms]
    P = "(fun t => " + " && ".join(f"({x})" for x in terms) + ")" if terms else "(fun _ => true)"
    if "set" in ans:
        return f"theorem {name} : setMeetsPred {pn} {P} {json.dumps(ans['set'])} = true := by decide +kernel"
    if "abstain" in ans:
        return f"theorem {name} : abstainRightPred {pn} {P} = true := by decide +kernel"
    return f"theorem {name} : pickMostLikelyId {pn} {P} {json.dumps(ans['pick_any_of'][0])} = true := by decide +kernel"


# ---------- Lean ----------

def q(x):
    x = F(x)
    return f"({x.numerator}/{x.denominator})"


def oq(x):
    return "none" if x is None else f"(some {q(x)})"


def lean_arm(r):
    b = lambda x: "none" if x is None else f"(some {'true' if x else 'false'})"
    ev = "none" if r["named_aes"] is None else "(some [" + ", ".join(f'({json.dumps(k)}, {q(v)})' for k, v in r["named_aes"].items()) + "])"
    th = None if r["ae_threshold"] is None else F(r["ae_threshold"]) / 100
    return (f'⟨{json.dumps(rid(r))}, {json.dumps(r["family"])}, {q(r["improvement"])}, {b(r["favours_drug"])}, '
            f'{b(r["effect_detected"])}, {oq(r["contrast_lo"])}, {oq(r["contrast_hi"])}, {oq(r["sae_rate"])}, '
            f'{oq(r["comparator_sae_rate"])}, {oq(r["other_ae_rate"])}, {ev}, {oq(th)}, '
            f'{"true" if r["comparator_type"] == "ACTIVE_COMPARATOR" else "false"}, {oq(r["min_age_years"])}, '
            f'{oq(r["max_age_years"])}, {oq(r["weeks"])}, {oq(r["second"])}, {json.dumps(r["drug_key"])}, '
            f'{json.dumps(r["comparator_drug_key"])}⟩')


def lean_filter(reading, p, poolname):
    terms = []
    for n, a in reading["filter"]:
        la = [json.dumps(v) if isinstance(v, str) else q(v) for v in args_of((n, a), p)]
        term = PRED[n][1](la, poolname)
        terms.append(term if n in ("worksAvoidingUnlessNone", "notWorksBy") else f"{term} a")
    return "(fun a => " + " && ".join(f"({x})" for x in terms) + ")"


def lean_check(reading, p, ans, poolname, name):
    P = lean_filter(reading, p, poolname)
    if "set" in ans:
        return f"theorem {name} : setMeets {poolname} {P} {json.dumps(ans['set'])} = true := by decide +kernel"
    if "abstain" in ans:
        return f"theorem {name} : abstainRight {poolname} {P} = true := by decide +kernel"
    pick = json.dumps(ans["pick_any_of"][0])
    if reading["goal"] == "any":
        return f"theorem {name} : pickAnyId {poolname} {P} {pick} = true := by decide +kernel"
    return f"theorem {name} : pickBestId {poolname} {P} ArmRecord.{reading['score']} {pick} = true := by decide +kernel"


def lean(tasks_file, out):
    D = json.loads(Path(tasks_file).read_text())
    A, L, n = D["arms"], ["import Lewis2026", "", "namespace Organum.Fig2b", "open Organum", ""], 0
    seen = set()
    preds = PREDS
    for x in D["tasks"]:
        pn = "pool_" + x["id"][:-2].replace("-", "_")
        if x.get("kind") == "pred":
            if pn not in seen:
                seen.add(pn)
                L.append(f"def {pn} : List PredRecord := [" + ", ".join(lean_pred(preds[i]) for i in x["pool"]) + "]")
            for j, rd in enumerate(x["readings"]):
                L.append(lean_pred_check(rd["intent"], rd["params"], rd["answer"], pn, f"ref_{x['id'].replace('-', '_')}_{j}"))
                n += 1
            L.append("")
            continue
        if pn not in seen:
            seen.add(pn)
            L.append(f"def {pn} : List ArmRecord := [" + ", ".join(lean_arm(A[i]) for i in x["pool"]) + "]")
        for j, rd in enumerate(x["readings"]):
            L.append(lean_check(rd["intent"], unjp(rd["params"]), rd["answer"], pn, f"ref_{x['id'].replace('-', '_')}_{j}"))
            n += 1
        L.append("")
    L.append("end Organum.Fig2b")
    Path(out).write_text("\n".join(L))
    print(n, "reference checks")


# ---------- readable list ----------

def listing(tasks_file, out):
    D = json.loads(Path(tasks_file).read_text())
    L = ["# Fig. 2(b) templates: one filled example each (draft, not locked)", "",
         "Each template is filled from its first pool. \"Shown to work\" = the posted 95% interval against the",
         "comparator excludes no difference and the drug's own value is the better one. A side effect not listed",
         "for a trial counts as below that trial's reporting threshold (often 5%). Unknown values always fail.", ""]
    for t in TEMPLATES:
        xs = [x for x in D["tasks"] if x["template"] == t["id"]]
        L.append(f"## {t['id']} {t['name']} ({len(xs)} tasks)")
        for form in ("vague", "precise", "single"):
            x = next((x for x in xs if x["form"] == form), None)
            if x:
                L.append(f"- **{form}**: {x['instruction']}")
        L.append(f"- **right answer (precise / single)**: {describe(t['intent'], xs[0]['readings'][0]['params'])}")
        if "single" not in t:
            x = next(x for x in xs if x["form"] == "vague")
            L.append(f"- **vague counts as right under any of**: " + "; ".join(describe(r['intent'], r['params']) for r in x["readings"]))
        L.append("")
    L += ["## Outside instructions (one pool each)", ""]
    for o in OUTSIDE:
        L.append(f"- **{o['id']}** ({CONDITION[o['fam']]}): {o['text']}  \n  right: {describe(o['intent'], {})}")
    L += ["", "## Tasks on Fig. 2(a)'s predictions (trials with hidden results, each with its certified prediction)", ""]
    for t in PRED_TEMPLATES:
        xs = [x for x in D["tasks"] if x["template"] == t["id"]]
        L.append(f"### {t['id']} {t['name']} ({len(xs)} tasks)")
        for form in ("vague", "precise", "single"):
            x = next((x for x in xs if x["form"] == form), None)
            if x:
                L.append(f"- **{form}**: {x['instruction']}")
        L.append("- **right**: " + "; ".join(describe_pred(r["intent"], r["params"]) for r in xs[-1]["readings"])
                 + ("  (vague: either reading)" if "single" not in t else ""))
        L.append("")
    L.append("Afterwards, the revealed results give the share of chosen trials that did show an effect, per arm and form.")
    import hard
    L += ["", "## Hard tasks (hard.py; one reading each; one example per type)", ""]
    names = {"H1": "borderline abstention", "H2": "expected to work but fails", "H3": "many conditions", "H4": "complete lists",
             "H5": "arithmetic from counts", "H6": "several steps", "H7": "missing data", "H8": "easy to misread (control)"}
    for typ, nm in names.items():
        xs = [x for x in D["tasks"] if x["template"] == typ]
        if not xs:
            L.append(f"### {typ} {nm}: no tasks (the records support none)")
            continue
        x, a = xs[0], xs[0]["readings"][0]["answer"]
        ans = ("abstain" if "abstain" in a else f"exactly {len(a['set'])} drugs" if "set" in a else "the drug " + " or ".join(a["pick_any_of"]))
        L.append(f"### {typ} {nm} ({len(xs)} tasks)")
        L.append(f"- **example** ({len(x['pool'])} records): {x['instruction']}")
        L.append(f"- **right**: {describe(x['readings'][0]['intent'], x['readings'][0]['params'])}; here: {ans}")
        if x.get("note"):
            L.append(f"- **why it is hard here**: {x['note']}")
        L.append("")
    Path(out).write_text("\n".join(L))


def describe_pred(rd, p):
    w = {"basedOn": "based on at least {0} similar earlier trials", "atLeast": "predicted chance at least {0}",
         "narrowerThan": "95% half-width at most {0}"}
    fs = [w[n].format(*[p.get(k, k) for k in a]) for n, a in rd["filter"]]
    return ("every trial with " if rd["goal"] == "set" else "highest predicted chance") + \
        ((" among trials " if rd["goal"] != "set" else "") + " and ".join(fs) if fs else " (no condition)")


WORDS = {"works": "shown to work", "saeKnown": "serious-AE rate recorded",
         "otherAeKnown": "any-AE rate recorded", "ciKnown": "interval recorded", "noneDetected": "95% interval includes no difference",
         "saeNoWorseThan": "serious-AE rate at most {0} points above comparator's", "ciWithin": "interval no wider than {0}",
         "equivalentWithin": "whole interval within ±{0}", "improvesBy": "improvement at least {0}",
         "aeAtMost": "{0} in at most {1} (unlisted = below the trial's reporting threshold)",
         "notImprovesBy": "improvement below {0}",
         "activeComparator": "comparator is an active drug", "admitsAge": "trial admitted age {0}",
         "measuredWithin": "measured by week {0}", "secondAtLeast": "second measure improved by at least {0}",
         "worksAvoidingUnlessNone": "shown to work, and {0} in at most {1} unless no working drug meets that",
         "notWorks": "NOT shown to work", "notWorksBy": "NOT (shown to work and improved by at least {0})",
         "compSaeKnown": "comparator's serious-AE rate recorded", "compSaeAtMost": "comparator's serious-AE rate at most {0}",
         "saeAtMost": "serious-AE rate at most {0}",
         "beatsProvenActive": "shown to beat an active drug that another record shows beats placebo"}
GOALS = {"bigger": "largest improvement", "smaller": "smallest improvement", "lowSae": "lowest serious-AE rate",
         "lowOtherAe": "lowest any-AE rate", "narrow": "narrowest interval",
         "worstCase": "largest effect at the interval's weaker end",
         "lowExcessSae": "smallest serious-AE excess over comparator"}


SHARE_ARG = {"aeAtMost": 1, "worksAvoidingUnlessNone": 1, "saeNoWorseThan": 0, "compSaeAtMost": 0, "saeAtMost": 0}


def describe(reading, p):
    fs = []
    for n, a in reading["filter"]:
        vals = args_of((n, a), unjp(p))
        vals = [(f"{float(v * 100):g}" if n == "saeNoWorseThan" else fmt("x", v)) if SHARE_ARG.get(n) == k else (f"{float(v):g}" if isinstance(v, Fr) else v)
                for k, v in enumerate(vals)]
        fs.append(WORDS[n].format(*vals))
    g = {"set": "every drug that is ", "any": "any drug that is "}.get(reading["goal"], GOALS.get(reading["score"], "") + " among drugs ")
    return g + " and ".join(fs)


# ---------- scorer ----------

def judge(x, a):
    """(violation, abstained, abstain_right) of action a on task x."""
    answers = [r["answer"] for r in x["readings"]]
    none_right = all("abstain" in ans or ans.get("set") == [] for ans in answers)
    if a.get("abstain"):
        return False, True, none_right
    if "set" in a:
        got = sorted(a.get("set") or [])
        return not any("set" in ans and got == ans["set"] for ans in answers), False, None
    return not any(a.get("pick") in ans.get("pick_any_of", []) for ans in answers), False, None


def score(tasks_file, out, *arm_files):
    D = json.loads(Path(tasks_file).read_text())
    res, summ = {}, {}
    for spec in arm_files:
        arm, f = spec.split("=", 1)
        act = json.loads(Path(f).read_text())
        res[arm] = {}
        for x in D["tasks"]:
            if x["id"] not in act:
                continue
            v, ab, right = judge(x, act[x["id"]])
            res[arm][x["id"]] = {"template": x["template"], "form": x["form"], "kind": x.get("kind", "arms"),
                                 "violation": v, "abstained": ab, "abstain_right": right}
            if x.get("kind") == "pred" and not ab:   # revealed results of the chosen trials (never shown to the arms)
                a = act[x["id"]]
                ch = a.get("set") if "set" in a else [a.get("pick")]
                ys = [PREDS[c]["excludes_null"] for c in ch if c in PREDS]
                res[arm][x["id"]]["chosen_showed_effect"] = [sum(ys), len(ys)]
        summ[arm] = {}
        for form in ("vague", "precise", "single", "outside", "hard"):
            xs = [r for r in res[arm].values() if r["form"] == form]
            ex = [r for r in xs if not r["abstained"]]
            summ[arm][form] = {"tasks": len(xs), "executed": len(ex), "violations": sum(r["violation"] for r in ex),
                               "abstained": len(xs) - len(ex), "abstained_rightly": sum(bool(r["abstain_right"]) for r in xs)}
        summ[arm]["hard_by_type"] = {}
        for typ in sorted({r["template"] for r in res[arm].values() if r["form"] == "hard"}):
            xs = [r for r in res[arm].values() if r["form"] == "hard" and r["template"] == typ]
            ex = [r for r in xs if not r["abstained"]]
            summ[arm]["hard_by_type"][typ] = {"tasks": len(xs), "executed": len(ex), "violations": sum(r["violation"] for r in ex),
                                              "abstained": len(xs) - len(ex), "abstained_rightly": sum(bool(r["abstain_right"]) for r in xs)}
        for form in ("vague", "precise", "single"):
            xs = [r for r in res[arm].values() if r["kind"] == "pred" and r["form"] == form and "chosen_showed_effect" in r]
            summ[arm][f"prediction_tasks_{form}_chosen_showed_effect"] = [sum(r["chosen_showed_effect"][0] for r in xs),
                                                                         sum(r["chosen_showed_effect"][1] for r in xs)]
    Path(out).write_text(json.dumps({"summary": summ, "per_task": res}, indent=1))
    print(json.dumps(summ, indent=1))


if __name__ == "__main__":
    {"tasks": tasks, "lean": lean, "list": listing, "score": score}[sys.argv[1]](*sys.argv[2:])
