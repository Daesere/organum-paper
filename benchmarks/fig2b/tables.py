"""Fig. 2(b) record table: one row per (trial, drug arm, comparator arm) of a family trial, by fixed
rules and no model. Reads the Fig. 2(a) snapshot (outcomes, protocol) and fetch_safety.py's pages.

    python tables.py SNAP_DIR SAFETY_DIR arms.jsonl

Arm roles come from the protocol's arm types, matched to outcome and adverse-event groups by
normalised title (equal, else one contains the other); an unmatched group is left out. A drug arm is
EXPERIMENTAL; its comparator is a PLACEBO_COMPARATOR (preferred) or ACTIVE_COMPARATOR arm of the
same trial. improvement = drug value minus comparator value, signed so that positive is better by
the family's rule. The contrast is the posted two-group analysis between the two, if its CI is a
two-sided 95% one; effect_detected = that CI excludes the null; favours_drug = effect detected and
improvement > 0 (the sign comes from the arms' own values, so no analysis orientation is needed).
"""
import collections, gzip, json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from families import AE_ALIAS, CHANGE_BOUNDS, FAMILIES, NAMED_AES, SECOND, family_of, norm  # noqa: E402
import re  # noqa: E402


def num(x):
    """A posted number, rounded to 6 decimals so it reads back as the decimal that was posted."""
    try:
        v = float(x)
        return round(v, 6) if v == v else None
    except (TypeError, ValueError):
        return None


def pages(d):
    d = Path(d)
    for pg in json.loads((d / "manifest.json").read_text())["pages"]:
        yield from json.loads(gzip.decompress((d / pg["file"] if (d / pg["file"]).exists() else d / "pages" / pg["file"]).read_bytes()))["studies"]


def match(title, arms):
    t = norm(title)
    if t in arms:
        return t
    hits = [k for k in arms if k and (k in t or t in k)]
    return hits[0] if len(hits) == 1 else None


UNIT_WEEKS = {"week": 1, "wk": 1, "month": 4.345, "mo": 4.345, "day": 1 / 7, "year": 52.18, "hour": 1 / 168}


def weeks(tf):
    """The latest time point named in a time frame, in weeks: every "N weeks", "week N", "N months",
    "month N", "N days", "day N", "N years", "N hours" is read and the largest kept. A time frame
    with "until", "up to" or "end of study" names no fixed time, so it is unknown (None)."""
    t = (tf or "").lower()
    if re.search(r"until|up to|end of (the )?study|approximately|maximum of", t):
        return None
    vals = []
    for n, u in re.findall(r"(\d+(?:\.\d+)?)[ -]*(weeks?|wks?|months?|days?|years?|hours?)\b", t):
        vals.append(float(n) * UNIT_WEEKS[re.sub(r"s$", "", u)])
    for u, n in re.findall(r"\b(weeks?|wks?|months?|days?|years?|hours?)[ -]*(\d+(?:\.\d+)?)", t):
        vals.append(float(n) * UNIT_WEEKS[re.sub(r"s$", "", u)])
    for u, n in re.findall(r"\b(weeks?|wks?|months?|days?|years?)[ -]*\d+(?:\.\d+)? *(?:-|to|through) *(\d+(?:\.\d+)?)", t):
        vals.append(float(n) * UNIT_WEEKS[re.sub(r"s$", "", u)])
    return round(max(vals), 6) if vals else None


def years(a):
    """A structured age limit ("75 Years", "18 Months") in years; None when there is none."""
    m = re.match(r"(\d+(?:\.\d+)?) (year|month|week|day)", (a or "").lower())
    return round(float(m.group(1)) * {"year": 1, "month": 1 / 12, "week": 1 / 52.18, "day": 1 / 365.25}[m.group(2)], 6) if m else None


def second_measure(s, o, fam, arms, ga, gc):
    """The improvement of arm label ga over gc on the family's second measure in the same trial,
    signed by its own rule; None when no such outcome has values for both arms."""
    tr, mr, better, ur = SECOND[fam]
    for om in s.get("resultsSection", {}).get("outcomeMeasuresModule", {}).get("outcomeMeasures") or []:
        if om is o or not re.search(tr, om.get("title", ""), re.I) or not re.search(mr, om.get("title", ""), re.I) \
                or not re.search(ur, (om.get("unitOfMeasure") or "").lower().strip(), re.I):
            continue
        gid = {}
        for g in om.get("groups") or []:
            k = match(g.get("title"), arms)
            if k:
                gid.setdefault(k, []).append(g["id"])
        if len(gid.get(ga, [])) != 1 or len(gid.get(gc, [])) != 1:
            continue
        v = {}
        for cl in (om.get("classes") or [])[:1]:
            for cat in (cl.get("categories") or [])[:1]:
                for m in cat.get("measurements") or []:
                    v[m["groupId"]] = num(m.get("value"))
        a, c = v.get(gid[ga][0]), v.get(gid[gc][0])
        if a is None or c is None:
            continue
        return round((a - c) if better == "higher" else (c - a), 6)
    return None


def drug_key(names):
    """The arm's active drugs as one key: intervention names without the type prefix, placebo,
    doses or brackets, lower case, sorted and joined by "+" ("" when only a placebo)."""
    out = set()
    for d in names:
        d = re.sub(r"^[a-z ]+: ", "", d.lower())
        d = re.sub(r"\(.*?\)|\[.*?\]|\d+(\.\d+)? ?(mg|mcg|µg|g|ml|iu|units?|%)\b.*$", "", d).strip(" ,-")
        if d and "placebo" not in d:
            out.add(d)
    return "+".join(sorted(out))


def rows_for(s, safety, drops):
    ps = s["protocolSection"]
    nct = ps["identificationModule"]["nctId"]
    fam, o = family_of(s)
    arms = {norm(a["label"]): a for a in ps.get("armsInterventionsModule", {}).get("armGroups") or []}
    og, hits = {}, collections.Counter()
    for g in o.get("groups") or []:
        k = match(g.get("title"), arms)
        if k:
            og[g["id"]] = arms[k]
            hits[k] += 1
    for g in [g for g, a in og.items() if hits[norm(a["label"])] > 1]:
        drops["outcome group matched to an arm another group also matched"] += 1
        del og[g]
    vals = {}
    for cl in (o.get("classes") or [])[:1]:
        for cat in (cl.get("categories") or [])[:1]:
            for m in cat.get("measurements") or []:
                vals[m["groupId"]] = m
    denom = {c["groupId"]: num(c.get("value")) for d in (o.get("denoms") or [])[:1] for c in d.get("counts") or []}
    drugs = [g for g, a in og.items() if a.get("type") == "EXPERIMENTAL" and num((vals.get(g) or {}).get("value")) is not None]
    comps = [g for g, a in og.items() if a.get("type") == "PLACEBO_COMPARATOR"] or \
            [g for g, a in og.items() if a.get("type") == "ACTIVE_COMPARATOR"]
    comps = [g for g in comps if num((vals.get(g) or {}).get("value")) is not None]
    if not drugs or not comps:
        drops["no drug arm and comparator with values"] += 1
        return []
    comp = comps[0]
    better = FAMILIES[fam][3]
    ae = (safety.get(nct) or {}).get("resultsSection", {}).get("adverseEventsModule") or {}
    eg = {}
    for g in ae.get("eventGroups") or []:
        k = match(g.get("title"), arms)
        if k:
            eg[k] = g
    named = collections.defaultdict(dict)   # event group id -> {named AE: rate}
    for e in ae.get("otherEvents") or []:
        t = (e.get("term") or "").lower().strip()
        t = AE_ALIAS.get(t, t)
        if t in NAMED_AES:
            for st in e.get("stats") or []:
                n, k = num(st.get("numAtRisk")), num(st.get("numAffected"))
                if n and k is not None:
                    named[st["groupId"]][t] = max(named[st["groupId"]].get(t, 0), round(k / n, 6))
    el = ps.get("eligibilityModule", {})
    out = []
    for g in drugs:
        dv, cv = num(vals[g]["value"]), num(vals[comp]["value"])
        b = CHANGE_BOUNDS.get(fam)
        if b and not (b[0] <= dv <= b[1] and b[0] <= cv <= b[1]):
            drops["change value outside bounds"] += 1
            continue
        imp = round((dv - cv) if better == "higher" else (cv - dv), 6)
        an = next((a for a in o.get("analyses") or [] if set(a.get("groupIds") or []) == {g, comp}
                   and num(a.get("ciPctValue")) == 95.0 and a.get("ciNumSides") != "ONE_SIDED"
                   and num(a.get("ciLowerLimit")) is not None and num(a.get("ciUpperLimit")) is not None), None)
        lo = hi = None
        detected = None
        if an:
            lo, hi = num(an["ciLowerLimit"]), num(an["ciUpperLimit"])
            p = an.get("paramType") or ""
            null = 0.0 if re.search(r"differ", p, re.I) else 1.0 if re.search(r"ratio|hazard|odds", p, re.I) else 0.0
            detected = lo > null or hi < null
        a = og[g]
        ag = eg.get(norm(a["label"])) or {}
        cg = eg.get(norm(og[comp]["label"])) or {}
        def counts(gr, key):
            n, k = num(gr.get(key + "NumAtRisk")), num(gr.get(key + "NumAffected"))
            return [int(k), int(n)] if n and k is not None else None

        def rate(gr, key):
            n, k = num(gr.get(key + "NumAtRisk")), num(gr.get(key + "NumAffected"))
            return k / n if n and k is not None else None
        out.append({
            "nct": nct, "family": fam, "arm": a["label"], "drugs": a.get("interventionNames") or [],
            "comparator": og[comp]["label"], "comparator_type": og[comp].get("type"),
            "outcome": o.get("title"), "unit": o.get("unitOfMeasure"), "time_frame": o.get("timeFrame"),
            "param": o.get("paramType"), "dispersion": o.get("dispersionType"),
            "value": dv, "comparator_value": cv, "n": denom.get(g), "comparator_n": denom.get(comp),
            "improvement": imp, "contrast_lo": lo, "contrast_hi": hi, "contrast_param": an.get("paramType") if an else None,
            "effect_detected": detected, "favours_drug": (detected and imp > 0) if detected is not None else None,
            "sae_rate": rate(ag, "serious"), "comparator_sae_rate": rate(cg, "serious"),
            "sae_counts": counts(ag, "serious"), "comparator_sae_counts": counts(cg, "serious"),
            "comparator_drugs": og[comp].get("interventionNames") or [],
            "drug_key": drug_key(a.get("interventionNames") or []),
            "comparator_drug_key": drug_key(og[comp].get("interventionNames") or []),
            "other_ae_rate": rate(ag, "other"), "deaths": num(ag.get("deathsNumAffected")),
            "ae_threshold": num(ae.get("frequencyThreshold")),
            "named_aes": dict(sorted(named.get(ag.get("id"), {}).items())) if ag else None,
            "weeks": weeks(o.get("timeFrame")),
            "second": second_measure(s, o, fam, arms, norm(a["label"]), norm(og[comp]["label"])),
            "min_age": el.get("minimumAge"), "max_age": el.get("maximumAge"), "sex": el.get("sex"),
            "min_age_years": years(el.get("minimumAge")), "max_age_years": years(el.get("maximumAge")),
        })
    return out


def main(snap, safety_dir, out):
    safety = {s["protocolSection"]["identificationModule"]["nctId"]: s for s in pages(safety_dir)}
    drops, rows = collections.Counter(), []
    for s in pages(snap):
        if family_of(s)[0]:
            rows += rows_for(s, safety, drops)
    with open(out, "w") as f:
        for r in sorted(rows, key=lambda r: (r["family"], r["nct"], r["arm"])):
            f.write(json.dumps(r) + "\n")
    c = collections.Counter(r["family"] for r in rows)
    print(json.dumps({"rows": len(rows), "trials": len({r["nct"] for r in rows}), "per_family": c, "dropped": drops,
                      "with_contrast": sum(r["contrast_lo"] is not None for r in rows),
                      "with_sae": sum(r["sae_rate"] is not None for r in rows)}, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:4])
