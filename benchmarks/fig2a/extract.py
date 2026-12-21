"""Fig. 2(a) rows: one per trial, from the snapshot pages (fetch.py), by fixed rules and no model.

    python extract.py SNAP_DIR rows.jsonl

Outcome: the trial's first primary outcome; its first analysis with exactly two groups and both CI
ends. Only a two-sided 95% CI is used (others are dropped and counted, so every outcome is the same
event). The measure is a difference if its parameter type says "differ", else a ratio or a difference
by the two patterns below. The result excludes the null when the CI lies wholly above or below it: 1 for a ratio measure,
0 for a difference. Any other type is dropped and counted. Trials without such an analysis are counted, not rows.
"""
import collections, gzip, json, re, sys
from pathlib import Path

RATIO = re.compile(r"ratio|hazard|cox|\bor\b|\bhr\b|\brr\b|\bgmr\b|relative risk", re.I)
DIFF = re.compile(r"differ|mean|change|slope|\brd\b|delta|effect", re.I)

# Top-level MeSH disease categories (tree C and F03), matched by descriptor name in the trial's
# condition terms and their ancestors. A trial's class is the first in this fixed order it matches.
TOP = ["Neoplasms", "Infections", "Cardiovascular Diseases", "Nervous System Diseases", "Mental Disorders",
       "Respiratory Tract Diseases", "Digestive System Diseases", "Nutritional and Metabolic Diseases",
       "Endocrine System Diseases", "Immune System Diseases", "Skin and Connective Tissue Diseases",
       "Musculoskeletal Diseases", "Hemic and Lymphatic Diseases", "Urogenital Diseases",
       "Female Urogenital Diseases and Pregnancy Complications", "Eye Diseases", "Otorhinolaryngologic Diseases",
       "Stomatognathic Diseases", "Congenital, Hereditary, and Neonatal Diseases and Abnormalities",
       "Wounds and Injuries", "Chemically-Induced Disorders", "Disorders of Environmental Origin",
       "Occupational Diseases", "Pathological Conditions, Signs and Symptoms"]


def num(x):
    try:
        v = float(x)
    except (TypeError, ValueError):
        return None
    return v if v == v else None


def condition_class(s):
    cb = s.get("derivedSection", {}).get("conditionBrowseModule", {})
    terms = {m.get("term") for m in (cb.get("meshes") or []) + (cb.get("ancestors") or [])}
    return next((t for t in TOP if t in terms), "none")


def row(s, drops):
    ps = s["protocolSection"]
    nct = ps["identificationModule"]["nctId"]
    om = s.get("resultsSection", {}).get("outcomeMeasuresModule", {}).get("outcomeMeasures") or []
    prim = [o for o in om if o.get("type") == "PRIMARY"]
    if not prim:
        drops["no primary outcome"] += 1
        return None
    o = prim[0]
    a = next((a for a in o.get("analyses") or [] if len(a.get("groupIds") or []) == 2
              and num(a.get("ciLowerLimit")) is not None and num(a.get("ciUpperLimit")) is not None), None)
    if a is None:
        drops["no two-group CI on the first primary"] += 1
        return None
    p = a.get("paramType") or ""
    kind = ("diff" if re.search(r"differ", p, re.I) else "ratio" if RATIO.search(p)
            else "diff" if DIFF.search(p) else None)
    if kind is None:
        drops["measure type not ratio or difference"] += 1
        return None
    if num(a.get("ciPctValue")) != 95.0 or a.get("ciNumSides") == "ONE_SIDED":
        drops["CI not two-sided 95%"] += 1
        return None
    lo, hi = num(a["ciLowerLimit"]), num(a["ciUpperLimit"])
    if not lo < hi:
        drops["CI ends not ordered"] += 1
        return None
    null = 1.0 if kind == "ratio" else 0.0
    d, st = ps.get("designModule", {}), ps["statusModule"]
    ivs = ps.get("armsInterventionsModule", {}).get("interventions") or []
    return {
        "nct": nct,
        "results_posted": (st.get("resultsFirstPostDateStruct") or {}).get("date"),
        "phase": "+".join(sorted(d.get("phases") or [])),
        "condition": condition_class(s),
        "intervention": "+".join(sorted({i.get("type", "?") for i in ivs})) or "none",
        "enrolment": (d.get("enrollmentInfo") or {}).get("count"),
        "sponsor": (ps.get("sponsorCollaboratorsModule", {}).get("leadSponsor") or {}).get("class"),
        "masking": ((d.get("designInfo") or {}).get("maskingInfo") or {}).get("masking"),
        "allocation": (d.get("designInfo") or {}).get("allocation"),
        "outcome_title": o.get("title"),
        "param_type": p, "kind": kind, "null": null, "lo": lo, "hi": hi, "est": num(a.get("paramValue")),
        "ci_pct": num(a.get("ciPctValue")), "ci_sides": a.get("ciNumSides"),
        "non_inferiority": a.get("nonInferiorityType"),
        "excludes_null": lo > null or hi < null,
    }


def main(snap, out):
    snap = Path(snap)
    man = json.loads((snap / "manifest.json").read_text())
    drops, rows = collections.Counter(), []
    for pg in man["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            r = row(s, drops)
            if r:
                rows.append(r)
    with open(out, "w") as f:
        for r in sorted(rows, key=lambda r: r["nct"]):
            f.write(json.dumps(r) + "\n")
    print(json.dumps({"studies": man["studies"], "rows": len(rows), "dropped": drops,
                      "data_timestamp": man["version_before"]["dataTimestamp"]}, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:3])
