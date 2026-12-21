"""Fig. 2(a) arms. Each writes one prediction per test trial.

    python arms.py base   ROWS CUTOFF OUT.json       Organum: base rate over earlier similar trials
    python arms.py reg    ROWS CUTOFF OUT.json       registry baseline: L2 logistic regression
    python arms.py regs   ROWS SNAP REGS.json.gz         registration records of the dev window and test
    python arms.py stated ROWS CUTOFF REGS.json.gz OUT_DIR [--only IDS.json]   the model's stated probability
    python arms.py lean   ROWS CUTOFF BASE.json OUT.lean [--only IDS.json]   Lean records and certificates

Earlier = results first posted before CUTOFF; test = on or after it. A row is one trial (extract.py).
"""
import gzip, json, math, re, sys
from fractions import Fraction
from pathlib import Path


def load(rows, cutoff):
    R = [json.loads(l) for l in open(rows)]
    return [r for r in R if r["results_posted"] < cutoff], [r for r in R if r["results_posted"] >= cutoff]


def fields(r):
    return (r["phase"], r["condition"], r["intervention"])


def base_rate(earlier, x):
    """Mirrors Lewis2026.baseRate exactly (as a fraction): share among similar earlier trials, or among
    all earlier trials when none is similar."""
    sim = [r for r in earlier if fields(r) == x] or earlier
    return Fraction(sum(r["excludes_null"] for r in sim), len(sim)), len(sim)


def arm_base(rows, cutoff, out):
    E, T = load(rows, cutoff)
    preds = {}
    for t in T:
        v, n = base_rate(E, fields(t))
        preds[t["nct"]] = {"p": float(v), "exact": f"{v.numerator}/{v.denominator}", "similar": n}
    Path(out).write_text(json.dumps(preds, indent=1))


ENROL = [0, 50, 100, 200, 500, 1000, 10 ** 9]


def features(r):
    n = r["enrolment"] or 0
    b = next(i for i in range(len(ENROL) - 1) if n < ENROL[i + 1])
    return {"phase=" + r["phase"]: 1, "condition=" + r["condition"]: 1, "intervention=" + r["intervention"]: 1,
            "enrolment_bin=" + str(b): 1, "sponsor=" + str(r["sponsor"]): 1, "masking=" + str(r["masking"]): 1}


def arm_reg(rows, cutoff, out):
    from sklearn.feature_extraction import DictVectorizer
    from sklearn.linear_model import LogisticRegression
    E, T = load(rows, cutoff)
    v = DictVectorizer()
    X = v.fit_transform([features(r) for r in E])
    m = LogisticRegression(alpha=1.0, max_iter=5000).fit(X, [int(r["excludes_null"]) for r in E])  # L2 by default
    p = m.predict_proba(v.transform([features(t) for t in T]))[:, 1]
    Path(out).write_text(json.dumps({t["nct"]: {"p": float(q)} for t, q in zip(T, p)}, indent=1))


def registration(study):
    """The registration record the stated arm sees, anonymised by fixed rules: kept are the
    conditions, design, arms and interventions, eligibility, planned outcomes, the brief summary,
    the start year and the lead sponsor's class. Dropped are ids, titles, acronym, sponsor and
    collaborator names, people, sites, oversight, references, the detailed description and every
    date but the start year; any id, acronym or sponsor name left in the kept text is replaced by
    [removed]. Post-start status (which can hint at the result) is never included."""
    ps = study["protocolSection"]
    idm = ps.get("identificationModule", {})
    sc = ps.get("sponsorCollaboratorsModule", {})
    names = [idm.get("nctId"), idm.get("acronym"), (idm.get("orgStudyIdInfo") or {}).get("id"),
             (sc.get("leadSponsor") or {}).get("name")] + [c.get("name") for c in sc.get("collaborators") or []] \
        + [x.get("id") for x in idm.get("secondaryIdInfos") or []]
    names = sorted({n for n in names if n and len(n) >= 3}, key=len, reverse=True)
    rec = {k: ps[k] for k in ("conditionsModule", "designModule", "armsInterventionsModule",
                              "eligibilityModule", "outcomesModule") if k in ps}
    rec["briefSummary"] = (ps.get("descriptionModule") or {}).get("briefSummary", "")
    rec["startYear"] = ((ps.get("statusModule") or {}).get("startDateStruct") or {}).get("date", "")[:4]
    rec["leadSponsorClass"] = (sc.get("leadSponsor") or {}).get("class")
    text = json.dumps(rec)
    for n in names:
        text = re.sub(re.escape(json.dumps(n)[1:-1]), "[removed]", text, flags=re.I)
    return json.loads(text)


def arm_regs(rows, snap, out):
    """The registration records (registration() of each study) of every row posted on or after
    2026-01-01 (dev window and test), gzipped, so the stated arm needs no snapshot pages."""
    keep = {json.loads(l)["nct"] for l in open(rows) if json.loads(l)["results_posted"] >= "2026-01-01"}
    regs = {}
    snap = Path(snap)
    for pg in json.loads((snap / "manifest.json").read_text())["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            n = s["protocolSection"]["identificationModule"]["nctId"]
            if n in keep:
                regs[n] = registration(s)
    Path(out).write_bytes(gzip.compress(json.dumps(regs, sort_keys=True).encode(), mtime=0))


def arm_stated(rows, cutoff, regs, out_dir, only=None):
    here = Path(__file__).resolve().parent
    sys.path.insert(0, str(here.parent / "reader"))
    import llm
    E, T = load(rows, cutoff)
    want = {t["nct"] for t in T} if only is None else set(json.loads(Path(only).read_text()))
    records = json.loads(gzip.decompress(Path(regs).read_bytes()))
    prompt = (here / "stated.md").read_text()
    client = llm.LLM("sub", effort="high")
    out = Path(out_dir)
    (out / "calls").mkdir(parents=True, exist_ok=True)
    preds = {}
    for n in sorted(want):
        f = out / "calls" / f"{n}.json"
        if f.exists():
            r = json.loads(f.read_text())
        else:
            text, usage = client.call("claude-opus-5-5", prompt, [{"role": "user", "content":
                                      "```json\n" + json.dumps(records[n], indent=1) + "\n```"}])
            r = {"text": text, "usage": usage, "usd": llm.usd("claude-opus-5-5", usage)}
            f.write_text(json.dumps(r, indent=1))
        try:
            p = float(llm.parse_json(r["text"])["p"])
            ok = 0 <= p <= 1
        except (ValueError, KeyError, TypeError):
            ok = False
        try:
            rec = llm.parse_json(r["text"]).get("recognised")
        except (ValueError, KeyError, TypeError, AttributeError):
            rec = None
        preds[n] = {"p": p if ok else None, "recognised": rec if isinstance(rec, bool) else None, "usd": r["usd"]}
        print(n, preds[n]["p"], file=sys.stderr)
    (out / "stated.json").write_text(json.dumps(preds, indent=1))
    print(json.dumps({"trials": len(preds), "no answer": sum(v["p"] is None for v in preds.values()),
                      "usd": round(sum(v["usd"] for v in preds.values()), 4), "client": client.version}))


def lean_str(s):
    return json.dumps(s)


def arm_lean(rows, cutoff, base, out, only=None):
    """Lean file: the earlier records and, for each test trial, a kernel-checked certificate that
    baseRate gives the prediction the base arm wrote."""
    E, T = load(rows, cutoff)
    preds = json.loads(Path(base).read_text())
    if only:
        keep = set(json.loads(Path(only).read_text()))
        T = [t for t in T if t["nct"] in keep]
    L = ["import Lewis2026", "", "namespace Organum.Fig2a", "open Organum", "",
         "set_option maxRecDepth 200000 in",
         f"/-- earlier trials: results first posted before {cutoff}. -/", "def earlier : List TrialRecord := ["]
    L.append(",\n".join(f"  ⟨⟨{lean_str(r['phase'])}, {lean_str(r['condition'])}, {lean_str(r['intervention'])}⟩, "
                        f"{'true' if r['excludes_null'] else 'false'}⟩" for r in E))
    L.append("]\n")
    for t in T:
        th = "p_" + t["nct"]
        L += [f"/-- Organum's likelihood for {t['nct']}. -/",
              f"theorem {th} : baseRate earlier ⟨{lean_str(t['phase'])}, {lean_str(t['condition'])}, "
              f"{lean_str(t['intervention'])}⟩ = {preds[t['nct']]['exact']} := by decide +kernel", ""]
    L.append("end Organum.Fig2a")
    Path(out).write_text("\n".join(L))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "base":
        arm_base(*a[1:4])
    elif a[0] == "reg":
        arm_reg(*a[1:4])
    elif a[0] == "regs":
        arm_regs(*a[1:4])
    elif a[0] == "stated":
        arm_stated(a[1], a[2], a[3], a[4], a[6] if len(a) > 6 and a[5] == "--only" else None)
    elif a[0] == "lean":
        arm_lean(*a[1:5], a[6] if len(a) > 6 and a[5] == "--only" else None)
