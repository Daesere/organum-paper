"""Builds results.md from ~/organum-data/mat-read-2/{S,A1,A0}_{r1,r2}/*.json and planted.json. Code only; no model calls."""
import collections, json, re, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(ROOT / "experiments/MAT-READ-1"))
from organum_harness import paperparse, staged, llm  # noqa: E402

H = Path.home() / "organum-data"
D = H / "mat-read-2"
TEXTS = H / "mat-read-1" / "papers"
ARMS = ("A0", "A1", "S")
RUNS = ("r1", "r2")
CLAIM = ("claim proved", "claim disproved", "claim open")


def load(arm, run):
    return {f.stem: json.loads(f.read_text()) for f in sorted((D / f"{arm}_{run}").glob("*.json"))}


R = {(a, r): load(a, r) for a in ARMS for r in RUNS}
PARSED = {}


def parsed(key):
    if key not in PARSED:
        PARSED[key] = paperparse.parse((TEXTS / f"{key}.txt").read_text())
    return PARSED[key]


def a0_unit(rec, key):
    """A0 records carry no quoted sentence: the unit whose numbers hold the record's value, best word overlap with its doc/feat."""
    sig = staged.value_sig(rec["v"])
    best, bs = None, -1.0
    for u in parsed(key)["units"]:
        if sig in staged.digits_in(u["text"]):
            s = staged.similar((rec.get("doc") or "") + " " + rec.get("feat", ""), u["text"])
            if s > bs:
                best, bs = u["id"], s
    return best


def used(arm, run):
    """{paper: {'data': {unit: [(value sig, property)]}, 'claim': {unit}}} of what the arm's records and claims quote."""
    out = {}
    for key, r in R[(arm, run)].items():
        data, claim = collections.defaultdict(list), set()
        if arm == "A0":
            for rec in r["records"]:
                u = a0_unit(rec, key)
                if u:
                    data[u].append((staged.value_sig(rec["v"]), (rec.get("feat") or "").split(" | ")[1] if " | " in (rec.get("feat") or "") else ""))
        else:
            ok = {i["id"]: i["status"] for i in r["items"]}
            for rec in r["records"]:
                if arm == "A1" or ok.get(rec["item"]) == "record":
                    uid = rec["unit"] or next((i["unit"] for i in r["items"] if i["id"] == rec["item"]), None)
                    if uid:
                        data[uid].append((staged.value_sig(rec["v"]), rec["types"]["P"]))
            for c in r["claims"]:
                if c.get("outcome") and ok.get(c["item"], "").startswith("claim"):
                    it = next(i for i in r["items"] if i["id"] == c["item"])
                    if it["unit"]:
                        claim.add(it["unit"])
        out[key] = {"data": dict(data), "claim": claim}
    return out


def reference():
    ref = {}
    for arm in ("S", "A1"):
        for run in RUNS:
            for key, r in R[(arm, run)].items():
                for i in r["items"]:
                    if i["unit"]:
                        ref.setdefault(key, set()).add((i["unit"], i["kind"]))
    return ref


REF = reference()
USED = {(a, r): used(a, r) for a in ARMS for r in RUNS}
n_ref = sum(len(v) for v in REF.values())
n_ref_data = sum(1 for v in REF.values() for _, k in v if k == "data")


def covered(arm, run):
    c = d = 0
    for key, items in REF.items():
        u = USED[(arm, run)].get(key, {"data": {}, "claim": set()})
        for unit, kind in items:
            if (kind == "data" and unit in u["data"]) or (kind == "claim" and unit in u["claim"]):
                c += 1; d += kind == "data"
    return c, d


def a0_nostatus(run):
    """Reference items covered by neither a record nor a Not-fitting line (3 or more shared words of 4+ letters)."""
    n = 0
    for key, items in REF.items():
        u = USED[("A0", run)].get(key, {"data": {}, "claim": set()})
        nf = [set(re.findall(r"[a-z]{4,}", x.lower())) for x in R[("A0", run)].get(key, {}).get("not_fitting", [])]
        for unit, kind in items:
            if kind == "data" and unit in u["data"]:
                continue
            words = set(re.findall(r"[a-z]{4,}", next(x["text"] for x in parsed(key)["units"] if x["id"] == unit).lower()))
            if not any(len(w & words) >= 3 for w in nf):
                n += 1
    return n


def jaccard(a, b):
    return len(a & b) / len(a | b) if a | b else None


def agreement(arm):
    """Choice agreement (Jaccard over sentences used) and translation agreement on shared sentences, pooled over papers."""
    inter = union = shared = same = 0
    for key in set(USED[(arm, "r1")]) | set(USED[(arm, "r2")]):
        a = USED[(arm, "r1")].get(key, {"data": {}, "claim": set()}); b = USED[(arm, "r2")].get(key, {"data": {}, "claim": set()})
        sa, sb = set(a["data"]) | a["claim"], set(b["data"]) | b["claim"]
        inter += len(sa & sb); union += len(sa | sb)
        for u in sa & sb:
            shared += 1
            same += sorted(a["data"].get(u, [])) == sorted(b["data"].get(u, []))
    return (inter / union if union else None), (same / shared if shared else None), union, shared


def stats(arm, run):
    rs = R[(arm, run)]
    s = {"papers": len(rs), "cost": sum(r["cost_usd"] for r in rs.values())}
    if arm == "A0":
        s["items"] = sum(len(r["records"]) + len(r["not_fitting"]) for r in rs.values())
        s["records"] = sum(len(r["records"]) for r in rs.values())
        s["compiled"] = sum(bool(r["compiled"]) for r in rs.values())
        return s
    st = collections.Counter()
    for r in rs.values():
        for i in r["items"]:
            st[i["status"] if i["status"] in ("record", *CLAIM) else ("none" if i["status"] is None else "reason:" + i["status"])] += 1
    s["items"] = sum(len(r["items"]) for r in rs.values())
    s["records"] = sum(1 for r in rs.values() for rec in r["records"])
    s["status"] = st
    s["errors"] = sum(bool(r["error"]) for r in rs.values())
    return s


def tokens_table():
    out = collections.defaultdict(lambda: {k: 0 for k in (*llm.KEYS, "calls")})
    for (arm, run), rs in R.items():
        for r in rs.values():
            for k, t in r["tokens"].items():
                o = out[(arm, k.split("|")[0], k.split("|")[1])]
                for x in o:
                    o[x] += t[x]
    return out


def main():
    L = []
    P = json.loads((D / "planted.json").read_text()) if (D / "planted.json").exists() else None
    S = {k: stats(*k) for k in R}
    L.append("## MAT-READ-2: staged reader (S) vs plain stages (A1) vs one-call reader (A0), 20 papers, two runs each\n")
    L.append(f"Reference items: the union of stage-1 items of S r1, S r2, A1 r1, A1 r2, keyed by (sentence or table row, data|claim), items on a sentence the run could place: {n_ref} ({n_ref_data} data). Counts are means of r1 and r2 unless a column says otherwise.\n")
    hdr = "| Measure | A0 (one call) | A1 (stages 1-5) | S (stages 0-7) |\n|---|---|---|---|\n"
    def mean(arm, f):
        v = [f(S[(arm, r)]) for r in RUNS]
        return sum(v) / len(v)
    def row(name, cells):
        return f"| {name} | " + " | ".join(cells) + " |\n"
    t = hdr
    t += row("Papers done (r1/r2)", [f"{S[(a, 'r1')]['papers']}/{S[(a, 'r2')]['papers']}" for a in ARMS])
    t += row("Items (A0: records + Not-fitting lines)", [f"{mean(a, lambda s: s['items']):.0f}" for a in ARMS])
    t += row("Records", [f"{mean(a, lambda s: s['records']):.0f}" for a in ARMS])
    for k in CLAIM:
        t += row(k.capitalize() + "s", ["n/a (not written in Lean)"] + [f"{sum(S[(a, r)]['status'][k] for r in RUNS) / 2:.1f}" for a in ("A1", "S")])
    reasons = sorted({k for a in ("A1", "S") for r in RUNS for k in S[(a, r)]["status"] if k.startswith("reason:")})
    for k in reasons:
        t += row(k.replace("reason:", "Reason: "), ["-"] + [f"{sum(S[(a, r)]['status'][k] for r in RUNS) / 2:.1f}" for a in ("A1", "S")])
    ns = {"A0": sum(a0_nostatus(r) for r in RUNS) / 2}
    for a in ("A1", "S"):
        ns[a] = sum(S[(a, r)]["status"]["none"] for r in RUNS) / 2
    t += row("Items with no status (A0: reference items neither covered nor matched by a Not-fitting line)", [f"{ns[a]:.1f}" for a in ARMS])
    t += row("Coverage of the reference, all items", [f"{sum(covered(a, r)[0] for r in RUNS) / 2 / n_ref:.1%}" for a in ARMS])
    t += row("Coverage of the reference, data items", [f"{sum(covered(a, r)[1] for r in RUNS) / 2 / n_ref_data:.1%}" for a in ARMS])
    ag = {a: agreement(a) for a in ARMS}
    t += row("Choice agreement r1 vs r2 (Jaccard over sentences used)", [f"{ag[a][0]:.2f} (union {ag[a][2]})" if ag[a][0] is not None else "n/a" for a in ARMS])
    t += row("Translation agreement on shared items", [f"{ag[a][1]:.2f} (of {ag[a][3]})" if ag[a][1] is not None else "n/a" for a in ARMS])
    if P:
        t += row(f"Planted value errors caught ({P['records_planted']} records, x1.1)", [f"{P['records_caught']['A0 grounding']} (A0 grounding check)", "not run", f"{P['records_caught']['S stage 6']} (stage 6)"])
        t += row(f"Planted claim errors caught ({P['claims_planted']} claims; pool {P['claims_pool']})", [f"{P['claims_caught']['A0 grounding']} (A0 grounding check)", "not run", f"{P['claims_caught']['S stage 6']} (stage 6)"])
    t += row("$ per paper (imputed, mean over r1 and r2)", [f"{mean(a, lambda s: s['cost']) / S[(a, 'r1')]['papers']:.3f}" for a in ARMS])
    t += row("$ total, both runs", [f"{sum(S[(a, r)]['cost'] for r in RUNS):.2f}" for a in ARMS])
    L.append(t)
    L.append("\n### Per run\n\n| Arm | Run | Papers | Items | Records | Items with no status | Papers with an error | Cost $ |\n|---|---|---|---|---|---|---|---|")
    for (a, r), s in S.items():
        L.append(f"| {a} | {r} | {s['papers']} | {s['items']} | {s['records']} | {s['status']['none'] if 'status' in s else 'n/a'} | {s.get('errors', s.get('papers', 0) - s.get('compiled', 0))} | {s['cost']:.3f} |")
    L.append("\n(A0 'papers with an error' = papers whose file did not compile.)\n")
    L.append("\n### Tokens and imputed cost by stage and model (all runs of the arm)\n\n| Arm | Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |\n|---|---|---|---|---|---|---|---|---|")
    tot = collections.defaultdict(float)
    for (a, stg, mdl), tt in sorted(tokens_table().items()):
        c = llm.usd(mdl, tt); tot[a] += c
        L.append(f"| {a} | {stg} | {mdl} | {tt['calls']} | {tt['input_tokens']} | {tt['output_tokens']} | {tt['cache_write_tokens']} | {tt['cache_read_tokens']} | {c:.3f} |")
    if P:
        L.append(f"\nPlanted-error checks (Haiku calls): ${P['cost_usd']:.3f}.")
    # ledger closure for S
    led = [(r["paper"], r["log"].get("ledger", {})) for run in RUNS for r in R[("S", run)].values()]
    L.append(f"\nS ledgers that close: {sum(l.get('closes', False) for _, l in led)}/{len(led)}.")
    for run in RUNS:
        bad = [r["paper"] for r in R[("S", run)].values() if not r["log"].get("ledger", {}).get("closes")]
        if bad:
            L.append(f"S {run}: ledger did not close for {bad}")
    L.append((HERE / "notes.md").read_text())
    (HERE / "results.md").write_text("\n".join(L) + "\n")
    print("\n".join(L))


main()
