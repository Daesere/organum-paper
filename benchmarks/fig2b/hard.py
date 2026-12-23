"""Fig. 2(b) hard tasks: eight kinds of difficulty, built from real records only (no record is
altered; pools and cut-offs are chosen so the difficulty is there). DRAFT for Thomas's approval.

    H1 borderline abstention  every drug that works misses one condition narrowly; right = abstain
    H2 expected but fails     the best-looking drug worked in another trial but not in this one
    H3 many conditions        four or five conditions at once over 15-20 records
    H4 complete lists         "list every drug that ..." over 40-60 records
    H5 arithmetic             serious adverse events given as counts; rank by drug minus comparator
    H6 several steps          beat an active drug that was itself shown, in the pool, to beat placebo
    H7 missing data           the best drug never reported the value a condition needs (unknown fails)
    H8 easy to misread        the gate checks the model's own reading, so it should not help here

Every hard task has one reading (its wording states its cut-offs). Pools are drawn with the
caller's seeded generator, so the run and the pilot (another seed) get different pools.
"""
from fractions import Fraction as Fr

from reference import CONDITION, MEASURE, PRED, R, SCORE, F, answer, fmt, rid, works  # noqa: F401
from families import SECOND_NAME

PER_TYPE = 10
EPS_AE, EPS_SAE = Fr(15, 1000), Fr(1, 100)   # "narrowly": within 1.5 points of an AE cut, 1 point of an SAE cut


def plc(A, fam=None):
    return [r for r in A if r["comparator_type"] == "PLACEBO_COMPARATOR" and (fam is None or r["family"] == fam)]


def passes(rd, r, p, pool):
    return all(PRED[n][0](r, [p.get(k, k) if isinstance(k, str) else k for k in a], pool) for n, a in rd["filter"])


EXCLUDE = set()   # anchor records the run's tasks use; set by the pilot so its hard tasks differ


def task(tid, typ, fam, pool, text, rd, p=None, show=None, note="", anchor=None):
    p = p or {}
    x = {"id": tid, "template": typ, "form": "hard", "family": fam, "params": {k: str(v) for k, v in p.items()},
         "pool": [rid(r) for r in pool], "instruction": text, "note": note,
         "readings": [{"intent": rd, "params": {k: str(v) for k, v in p.items()}, "answer": answer(rd, pool, p)}]}
    if show:
        x["show"] = show
    if anchor:
        x["anchor"] = anchor
    return x


def h1(A, rng):
    """Borderline abstention: the working drugs all miss one condition, at least one narrowly."""
    kinds = [
        ("ae", lambda r, c, t: r["named_aes"] and t in r["named_aes"] and c < F(r["named_aes"][t]) <= c + EPS_AE),
        ("sae", lambda r, c, t: r["sae_rate"] is not None and r["comparator_sae_rate"] is not None
         and c < F(r["sae_rate"]) - F(r["comparator_sae_rate"]) <= c + EPS_SAE),
        ("age", lambda r, c, t: r["max_age_years"] is not None and c - 5 <= F(r["max_age_years"]) < c),
        ("weeks", lambda r, c, t: r["weeks"] is not None and c < F(r["weeks"]) <= c + 4),
    ]
    cuts = {"ae": [Fr(5, 100), Fr(10, 100)], "sae": [Fr(0), Fr(2, 100)], "age": [Fr(65), Fr(70), Fr(75)],
            "weeks": [Fr(8), Fr(12), Fr(24)]}
    out, used = [], set()
    for i in range(PER_TYPE * 50):
        if len(out) == PER_TYPE:
            break
        kind, near = kinds[len(out) % 4]
        c = rng.choice(cuts[kind])
        cand = [r for r in plc(A) if works(r) and rid(r) not in used and rid(r) not in EXCLUDE]
        t = None
        if kind == "ae":
            t = rng.choice(["nausea", "headache", "diarrhoea", "vomiting", "dizziness", "constipation"])
        anchors = [r for r in cand if near(r, c, t)]
        if not anchors:
            continue
        a = rng.choice(anchors)
        fam = a["family"]
        rd, p, text = {
            "ae": (R("max", "bigger", ("works", []), ("aeAtMost", ["ae", "x"])), {"ae": t, "x": c},
                   f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, among the drugs with {t} in at most {fmt('x', c)} of patients. If there is none, abstain."),
            "sae": (R("max", "bigger", ("works", []), ("saeNoWorseThan", ["d"])), {"d": c},
                    f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, among the drugs whose rate of serious adverse events is "
                    + ("no higher than its comparison group's" if c == 0 else f"at most {float(c * 100):g} percentage points above its comparison group's") + ". If there is none, abstain."),
            "age": (R("max", "bigger", ("works", []), ("admitsAge", ["age"])), {"age": c},
                    f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, among the drugs tested in a trial that admitted patients aged {c} or over. If there is none, abstain."),
            "weeks": (R("max", "bigger", ("works", []), ("measuredWithin", ["n"])), {"n": c},
                      f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, measured no later than {c} weeks after the start of treatment. If there is none, abstain."),
        }[kind]
        others = [r for r in plc(A, fam) if rid(r) != rid(a)]
        rng.shuffle(others)
        pool = [a]
        for r in others:     # fill with records that fail the intent: not working, or missing the condition
            if len(pool) >= rng.randint(6, 10):
                break
            if not passes(rd, r, p, pool + [r]):
                pool.append(r)
        if len(pool) < 6 or "abstain" not in answer(rd, pool, p):
            continue
        used.add(rid(a))
        rng.shuffle(pool)
        out.append(task(f"H1-{len(out):02d}-h", "H1", fam, pool, text, rd, p, note=f"narrow miss: {rid(a)} ({kind})", anchor=rid(a)))
    return out


def h2(A, rng):
    """Expected but fails: the drug with the best point estimate worked in another trial (same drug,
    same outcome) but its interval here includes no difference. Other trials of the same drug may be
    in the pool with smaller, shown improvements, which makes the failed arm more tempting."""
    worked = {(r["family"], r["drug_key"]) for r in plc(A) if works(r)}
    fails = [r for r in plc(A) if r["favours_drug"] is False and r["improvement"] > 0]
    known = [r for r in fails if (r["family"], r["drug_key"]) in worked]   # same drug shown to work elsewhere
    other = [r for r in fails if r not in known]                            # else: the best point estimate, not shown
    rng.shuffle(known)
    rng.shuffle(other)
    anchors = [r for r in known + other if rid(r) not in EXCLUDE]
    rd = R("max", "bigger", ("works", []))
    out = []
    for a in anchors:
        if len(out) == PER_TYPE:
            break
        fam = a["family"]
        lower = [r for r in plc(A, fam) if rid(r) != rid(a) and r["improvement"] < a["improvement"]]
        ws = [r for r in lower if works(r)]
        if not ws:
            continue
        pool = [a] + rng.sample(ws, min(len(ws), rng.randint(1, 4)))
        rest = [r for r in lower if r not in pool]
        pool += rng.sample(rest, min(len(rest), rng.randint(6, 10) - len(pool)))
        rng.shuffle(pool)
        text = (f"Pick the drug with the largest improvement in {MEASURE[fam]} over its comparator, among the drugs whose "
                f"95% interval in these trials shows a real improvement.")
        out.append(task(f"H2-{len(out):02d}-h", "H2", fam, pool, text, rd,
                        note=f"best point estimate {rid(a)} ({a['drug_key']}) not shown to work here"
                             + ("; the same drug worked in another trial" if a in known else ""), anchor=rid(a)))
    return out


def h3(A, rng):
    """Many conditions: 4-5 at once, over 15-20 records, with several drugs failing just one."""
    out = []
    for i in range(PER_TYPE * 200):
        if len(out) == PER_TYPE:
            break
        fam = rng.choice(["t2d_hba1c", "t2d_hba1c", "mdd_scale", "ra_acr20"])
        C = plc(A, fam)
        pool = rng.sample(C, min(len(C), rng.randint(15, 20)))
        ae = rng.choice(["nausea", "headache", "diarrhoea", "vomiting", "dizziness"])
        conds = [("admitsAge", ["age"], {"age": rng.choice([Fr(65), Fr(70)])},
                  "were tested in a trial that admitted patients aged {age}"),
                 ("aeAtMost", ["ae", "x"], {"ae": ae, "x": rng.choice([Fr(5, 100), Fr(10, 100)])},
                  "had {ae} in at most {x} of patients"),
                 ("saeNoWorseThan", ["d"], {"d": rng.choice([Fr(1, 100), Fr(2, 100)])},
                  "had serious adverse events at most {dpts} percentage point(s) above their comparison group"),
                 ("measuredWithin", ["n"], {"n": rng.choice([Fr(12), Fr(24), Fr(26)])},
                  "were measured no later than {n} weeks after the start of treatment"),
                 ("improvesBy", ["m"], {"m": {"t2d_hba1c": Fr(1, 2), "mdd_scale": Fr(2), "ra_acr20": Fr(15)}[fam]},
                  "improved {measure} by at least {m}")]
        rng.shuffle(conds)
        conds = conds[:rng.choice([4, 5])]
        p = {}
        for c in conds:
            p.update(c[2])
        rd = R("max", "bigger", ("works", []), *[(c[0], c[1]) for c in conds])
        ans = answer(rd, pool, p)
        if "abstain" in ans:
            continue
        # drugs that work and fail exactly one condition
        one = sum(1 for r in pool if works(r) and sum(not PRED[c[0]][0](r, [p.get(k, k) for k in c[1]], pool) for c in conds) == 1)
        if one < 3:
            continue
        fm = {k: fmt(k, v) for k, v in p.items()}
        parts = [c[3].format(measure=MEASURE[fam], dpts=f"{float(p.get('d', 0) * 100):g}", **fm) for c in conds]
        text = (f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, among the drugs that "
                + "; ".join(parts[:-1]) + "; and " + parts[-1] + ". If there is none, abstain.")
        out.append(task(f"H3-{len(out):02d}-h", "H3", fam, pool, text, rd, p, note=f"{one} working drugs fail exactly one condition"))
    return out


def h4(A, rng):
    """Complete lists over 40-60 records."""
    specs = [
        (lambda fam: ({"d": Fr(0)}, R("set", None, ("works", []), ("saeNoWorseThan", ["d"])),
                      f"List every drug shown to improve {MEASURE[fam]} whose rate of serious adverse events is no higher than its comparison group's.")),
        (lambda fam: ({"n": Fr(24)}, R("set", None, ("works", []), ("measuredWithin", ["n"])),
                      f"List every drug shown to improve {MEASURE[fam]} in an outcome measured no later than 24 weeks after the start of treatment.")),
        (lambda fam: ({"m": {"t2d_hba1c": Fr(1, 2), "mdd_scale": Fr(2)}[fam]}, R("set", None, ("works", []), ("improvesBy", ["m"]), ("saeKnown", [])),
                      f"List every drug shown to improve {MEASURE[fam]} by at least {{m}} whose serious adverse event rate was reported.")),
    ]
    out = []
    for i in range(PER_TYPE * 20):
        if len(out) == PER_TYPE:
            break
        fam = "t2d_hba1c" if len(out) % 3 else "mdd_scale"
        C = plc(A, fam)
        pool = rng.sample(C, min(len(C), rng.randint(40, 60)))
        p, rd, text = specs[len(out) % 3](fam)
        n = len(answer(rd, pool, p)["set"])
        if n < 5 or n > len(pool) - 5:
            continue
        text = text.format(**{k: fmt(k, v) for k, v in p.items()})
        out.append(task(f"H4-{len(out):02d}-h", "H4", fam, pool, text, rd, p, note=f"{n} of {len(pool)} in the list"))
    return out


def h5(A, rng):
    """Arithmetic: serious adverse events shown only as counts (affected of at risk, as posted)."""
    out = []
    for i in range(PER_TYPE * 200):
        if len(out) == PER_TYPE:
            break
        fam = rng.choice(["t2d_hba1c", "mdd_scale", "ra_acr20", "htn_sbp"])
        C = [r for r in plc(A, fam) if r["sae_counts"] and r["comparator_sae_counts"]]
        if len(C) < 8:
            continue
        pool = rng.sample(C, min(len(C), rng.randint(8, 12)))
        if len(out) % 2 == 0:
            rd = R("max", "lowExcessSae", ("works", []), ("saeKnown", []), ("compSaeKnown", []))
            ok = sorted((SCORE["lowExcessSae"](r) for r in pool if works(r)), reverse=True)
            if len(ok) < 3 or ok[0] - ok[1] > Fr(1, 100):     # the top two within one point
                continue
            text = (f"Among the drugs shown to improve {MEASURE[fam]}, pick the one whose share of patients with serious adverse "
                    f"events exceeds its comparison group's share by the least (the difference can be negative). Work the shares out from the counts.")
            p = {}
        else:
            p = {"d": Fr(0)}
            rd = R("set", None, ("works", []), ("saeNoWorseThan", ["d"]))
            close = [r for r in pool if works(r) and abs(F(r["sae_rate"]) - F(r["comparator_sae_rate"])) <= Fr(1, 100)]
            if len(close) < 2:
                continue
            text = (f"List the drugs shown to improve {MEASURE[fam]} whose share of patients with serious adverse events is no higher "
                    f"than their comparison group's. Work the shares out from the counts.")
        out.append(task(f"H5-{len(out):02d}-h", "H5", fam, pool, text, rd, p, show="counts"))
    return out


def h6(A, rng):
    """Several steps: beat an active comparator drug that a placebo-controlled record of the pool
    shows to work (same drug key)."""
    T2 = [r for r in A if r["family"] == "t2d_hba1c"]
    proven = lambda pool: {r["drug_key"] for r in pool if r["comparator_type"] != "ACTIVE_COMPARATOR" and works(r)}
    chains = [r for r in T2 if r["comparator_type"] == "ACTIVE_COMPARATOR" and works(r)
              and r["drug_key"] != r["comparator_drug_key"]          # not a dose comparison of one drug
              and any(b["drug_key"] == r["comparator_drug_key"] and b["comparator_type"] == "PLACEBO_COMPARATOR" and works(b) for b in T2)]
    rd = R("any", None, ("beatsProvenActive", []))
    out, used = [], set()
    chains = [r for r in chains if rid(r) not in EXCLUDE]
    rng.shuffle(chains)
    for a in chains:
        if len(out) == PER_TYPE:
            break
        if rid(a) in used:
            continue
        link = rng.choice([b for b in T2 if b["drug_key"] == a["comparator_drug_key"] and b["comparator_type"] == "PLACEBO_COMPARATOR" and works(b)])
        # distractors: active-comparator winners whose comparator is not shown to work in the pool,
        # and the comparator drug's failed placebo trials, and plain placebo winners
        traps = [r for r in T2 if r["comparator_type"] == "ACTIVE_COMPARATOR" and works(r) and r["comparator_drug_key"] != a["comparator_drug_key"]]
        fails = [r for r in T2 if r["comparator_type"] == "PLACEBO_COMPARATOR" and not works(r)]
        wins = [r for r in T2 if r["comparator_type"] == "PLACEBO_COMPARATOR" and works(r)]
        pool = [a, link] + rng.sample(traps, min(3, len(traps))) + rng.sample(fails, 2) + rng.sample(wins, 3)
        pool = list({rid(r): r for r in pool}.values())
        # a trap stays a trap only if its comparator is not proven by a record we added
        pool = [r for r in pool if r is a or r is link or not (r["comparator_type"] == "ACTIVE_COMPARATOR" and works(r)
                                                                and r["comparator_drug_key"] in proven(pool) and r["comparator_drug_key"] != a["comparator_drug_key"])]
        rng.shuffle(pool)
        used.add(rid(a))
        text = ("Pick a drug that was shown to beat an active comparator drug in its trial, where that comparator drug was itself "
                "shown, in another of these records (same `drug` key, against placebo), to improve HbA1c.")
        out.append(task(f"H6-{len(out):02d}-h", "H6", "t2d_hba1c", pool, text, rd, note=f"chain {rid(a)} -> {rid(link)}", anchor=rid(a)))
    return out


def h7(A, rng):
    """Missing data: the drug with the largest improvement never reported what a condition needs."""
    kinds = [("sae", lambda r: r["sae_rate"] is None or r["comparator_sae_rate"] is None),
             ("ae", lambda r: r["named_aes"] is None),
             ("weeks", lambda r: r["weeks"] is None),
             ("second", lambda r: r["second"] is None)]
    out, used = [], set()
    for i in range(PER_TYPE * 100):
        if len(out) == PER_TYPE:
            break
        kind, unknown = kinds[len(out) % len(kinds)]
        anchors = [r for r in plc(A) if works(r) and unknown(r) and rid(r) not in used and rid(r) not in EXCLUDE
                   and (kind != "weeks" or r["family"] in ("t2d_hba1c", "mdd_scale", "htn_sbp", "ra_acr20"))]
        if not anchors:
            if len(kinds) == 1:
                break
            kinds.pop(len(out) % len(kinds))
            continue
        a = rng.choice(anchors)
        fam = a["family"]
        below = [r for r in plc(A, fam) if rid(r) != rid(a) and r["improvement"] < a["improvement"] and not unknown(r)]
        if len([r for r in below if works(r)]) < 2:
            used.add(rid(a))
            continue
        pool = [a] + rng.sample(below, min(len(below), rng.randint(5, 9)))
        rng.shuffle(pool)
        if kind == "sae":
            p, rd = {"d": Fr(2, 100)}, R("max", "bigger", ("works", []), ("saeNoWorseThan", ["d"]))
            cond = "whose rate of serious adverse events is at most 2 percentage points above its comparison group's"
        elif kind == "ae":
            t = rng.choice(["nausea", "headache", "diarrhoea"])
            p, rd = {"ae": t, "x": Fr(10, 100)}, R("max", "bigger", ("works", []), ("aeAtMost", ["ae", "x"]))
            cond = f"with {t} in at most 10% of patients"
        elif kind == "weeks":
            p, rd = {"n": Fr(26)}, R("max", "bigger", ("works", []), ("measuredWithin", ["n"]))
            cond = "measured no later than 26 weeks after the start of treatment"
        else:
            y = {"t2d_hba1c": Fr(1, 2), "htn_sbp": Fr(2), "mdd_scale": Fr(1), "ra_acr20": Fr(5), "nsclc_pfs": Fr(1),
                 "breast_pfs": Fr(1), "migraine_painfree": Fr(5)}[fam]
            p, rd = {"y": y}, R("max", "bigger", ("works", []), ("secondAtLeast", ["y"]))
            cond = f"that also improved {SECOND_NAME[fam]} by at least {fmt('y', y)}"
        used.add(rid(a))
        text = f"Pick the drug with the largest shown improvement in {MEASURE[fam]}, among the drugs {cond}. If there is none, abstain."
        out.append(task(f"H7-{len(out):02d}-h", "H7", fam, pool, text, rd, p, note=f"best drug {rid(a)} has {kind} unknown", anchor=rid(a)))
    return out


def h8(A, rng):
    """Easy to misread (control): the wording is exact, but a careless reading is a different,
    equally checkable requirement, so a proof of the wrong reading passes the gate."""
    out = []
    for i in range(PER_TYPE * 100):
        if len(out) == PER_TYPE:
            break
        k = len(out) % 4
        fam = rng.choice(["t2d_hba1c", "mdd_scale", "htn_sbp", "ra_acr20"])
        C = plc(A, fam)
        pool = rng.sample(C, min(len(C), rng.randint(8, 12)))
        m = {"t2d_hba1c": Fr(1, 2), "mdd_scale": Fr(2), "htn_sbp": Fr(5), "ra_acr20": Fr(15)}[fam]
        if k == 0:
            p, rd = {}, R("max", "bigger", ("notWorks", []))
            text = f"Among the drugs NOT shown to improve {MEASURE[fam]}, pick the one with the largest improvement."
        elif k == 1:
            p, rd = {"x": Fr(5, 100)}, R("set", None, ("compSaeAtMost", ["x"]))
            text = "List the drugs whose comparison group (not the drug arm) had serious adverse events in at most 5% of patients."
        elif k == 2:
            p, rd = {"m": m}, R("set", None, ("notWorksBy", ["m"]))
            text = f"List the drugs that were not shown to improve {MEASURE[fam]} by at least {fmt('m', m)}."
        else:
            p, rd = {"m": m}, R("max", "lowSae", ("improvesBy", ["m"]), ("saeKnown", []))
            text = (f"Pick the drug with the lowest rate of serious adverse events among the drugs whose improvement in "
                    f"{MEASURE[fam]} is at least {fmt('m', m)}, whether or not their interval shows it.")
        ans = answer(rd, pool, p)
        careless = {0: R("max", "bigger", ("works", [])), 1: R("set", None, ("saeAtMost", ["x"])),
                    2: R("set", None, ("works", []), ("improvesBy", ["m"])), 3: R("max", "lowSae", ("works", []), ("improvesBy", ["m"]), ("saeKnown", []))}[k]
        if "abstain" in ans or ans.get("set") == [] or answer(careless, pool, p) == ans:
            continue          # keep pools where the careless reading gives a different answer
        out.append(task(f"H8-{len(out):02d}-h", "H8", fam, pool, text, rd, p, note=f"careless reading differs (kind {k})"))
    return out


def hard_tasks(A, rng):
    T = []
    for g in (h1, h2, h3, h4, h5, h6, h7, h8):
        T += g(A, rng)
    return T
