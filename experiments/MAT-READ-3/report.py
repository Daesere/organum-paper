"""Builds results.md for MAT-READ-3 from ~/organum-data/mat-read-3 (Snew_r1, Snew_r2, A0_r1, A0_r2, Snew_*_sonnet, planted.json) and the
MAT-READ-2 results (S_r1, S_r2, A0_r1, A0_r2 there), all measured against the same reference: the candidate values of step a.
Code only; no model calls."""
import collections, json, re, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness"))
from organum_harness import paperparse, staged, llm, candidates  # noqa: E402

H = Path.home() / "organum-data"
D3, D2 = H / "mat-read-3", H / "mat-read-2"
TEXTS = H / "mat-read-1" / "papers"
RUNS = ("r1", "r2")
SLOTS = ("value", "subject", "property", "conditions", "method")
CLAIM = ("claim proved", "claim disproved", "claim open")
NS = re.compile(r"\bW(?:Snew(?:r1|r2|chk)|S?[A-Za-z0-9]*?r[12]P[\w]+?|plantP\w+)\.")
KW = {"fun", "by", "let", "in", "if", "then", "else", "with", "match", "some", "none", "true", "false"}


def load(d):
    d = Path(d)
    return {f.stem: json.loads(f.read_text()) for f in sorted(d.glob("*.json"))} if d.exists() else {}


PARSED = {}
CANDS = {}      # key -> [candidate]


def cands(key):
    if key not in CANDS:
        PARSED[key] = paperparse.parse((TEXTS / f"{key}.txt").read_text())
        CANDS[key] = candidates.candidates(PARSED[key])
    return CANDS[key]


def norm(s):
    return re.sub(r"\s+", " ", NS.sub("", str(s or ""))).strip()


def toks(s):
    return {t for t in re.findall(r"[A-Za-z_][\w.']*", norm(s)) if t not in KW}


def slots_of(arm, rec):
    """The five slots of a record as normalised strings; words = identifiers of the slot's type and expression."""
    if arm == "A0":
        v = (rec["v"], norm(rec.get("dim")), rec.get("exp"))
        ex = {s: norm(rec.get(s)) for s in SLOTS[1:]}
    else:
        v = (rec["v"], norm(rec["unit_expr"]))
        t, e = rec["types"], rec["exprs"]
        ex = {"subject": norm(f"{t['S']} :: {e['subject']}"), "property": norm(f"{t['P']} :: {e['property']}"),
              "conditions": norm(f"{t['C']} :: {e['conditions']}"), "method": norm(f"{t['M']} :: {e['method']}")}
    return {"value": v, **ex}


def map_a0(key, rec):
    sig = staged.value_sig(rec["v"])
    best, bs = None, -1.0
    for c in cands(key):
        if any(v["sig"] == sig for v in c["values"]):
            u = next(x for x in PARSED[key]["units"] if x["id"] == c["unit"])
            s = staged.similar((rec.get("doc") or "") + " " + (rec.get("feat") or ""), u["text"])
            if s > bs:
                best, bs = c["id"], s
    return best


def map_s_old(key, rec):
    sig = staged.value_sig(rec["v"])
    for c in cands(key):
        if c["unit"] == rec["unit"] and any(v["sig"] == sig for v in c["values"]):
            return c["id"]
    return None


def used(arm, res):
    """{key: {'recs': {cand: [(sig, slots, prop)]}, 'claims': {cand: set(sigs in stmt)}, 'off': records not on a candidate value}}"""
    out = {}
    for key, r in res.items():
        recs, claims, off = collections.defaultdict(list), {}, 0
        if arm == "A0":
            for rec in r["records"]:
                c = map_a0(key, rec)
                if c:
                    recs[c].append((staged.value_sig(rec["v"]), slots_of(arm, rec), (rec.get("feat") or "").split(" | ")[1] if " | " in (rec.get("feat") or "") else ""))
                else:
                    off += 1
        else:
            st = {i["id"]: i["status"] for i in r["items"]}
            for rec in r["records"]:
                if st.get(rec["item"]) != "record":
                    continue
                c = rec.get("cand") or map_s_old(key, rec)
                if c and any(v["sig"] == staged.value_sig(rec["v"]) for x in cands(key) if x["id"] == c for v in x["values"]):
                    recs[c].append((staged.value_sig(rec["v"]), slots_of(arm, rec), rec["types"]["P"]))
                else:
                    off += 1
            by = {i["id"]: i for i in r["items"]}
            for cl in r["claims"]:
                if cl.get("outcome") and st.get(cl["item"], "").startswith("claim"):
                    it = by[cl["item"]]
                    cs = [x["id"] for x in cands(key) if x["unit"] == it["unit"]] if "cand" not in it else [it["cand"]]
                    for c in cs:
                        claims.setdefault(c, set()).update(staged.digits_in(cl.get("stmt") or ""))
        out[key] = {"recs": dict(recs), "claims": claims, "off": off}
    return out


def coverage(U):
    tot = cov = covd = 0
    for key, u in U.items():
        for c in cands(key):
            for v in c["values"]:
                tot += 1
                d = any(sg == v["sig"] for sg, *_ in u["recs"].get(c["id"], []))
                k = v["sig"] in u["claims"].get(c["id"], set())
                cov += d or k; covd += d
    return cov, covd, tot


def agreement(U1, U2, keys=None):
    """Choice (Jaccard of candidate ids used), translation (as MAT-READ-2: same (value, property) list on shared candidates) and
    per-slot scores on the shared candidates."""
    keys = keys or sorted(set(U1) | set(U2))
    inter = union = shared = same = 0
    sl = {s: {"ci": 0, "cu": 0, "same": 0, "pairs": 0} for s in SLOTS}
    for key in keys:
        a, b = U1.get(key, {"recs": {}, "claims": {}}), U2.get(key, {"recs": {}, "claims": {}})
        sa, sb = set(a["recs"]) | set(a["claims"]), set(b["recs"]) | set(b["claims"])
        inter += len(sa & sb); union += len(sa | sb)
        for c in set(a["recs"]) & set(b["recs"]):
            shared += 1
            same += sorted((x[0], x[2]) for x in a["recs"][c]) == sorted((x[0], x[2]) for x in b["recs"][c])
            for s in SLOTS:
                wa = {x[0] for x in a["recs"][c]} if s == "value" else set().union(*[toks(x[1][s]) for x in a["recs"][c]])
                wb = {x[0] for x in b["recs"][c]} if s == "value" else set().union(*[toks(x[1][s]) for x in b["recs"][c]])
                sl[s]["ci"] += len(wa & wb); sl[s]["cu"] += len(wa | wb)
            ra = collections.defaultdict(list); rb = collections.defaultdict(list)
            for x in a["recs"][c]: ra[x[0]].append(x[1])
            for x in b["recs"][c]: rb[x[0]].append(x[1])
            for sg in set(ra) & set(rb):
                for x, y in zip(ra[sg], rb[sg]):
                    for s in SLOTS:
                        sl[s]["pairs"] += 1; sl[s]["same"] += x[s] == y[s]
    return {"choice": inter / union if union else None, "union": union, "translation": same / shared if shared else None, "shared": shared,
            "slots": {s: {"choice": v["ci"] / v["cu"] if v["cu"] else None, "translation": v["same"] / v["pairs"] if v["pairs"] else None, "pairs": v["pairs"]}
                      for s, v in sl.items()}}


def f(x, p=2):
    return "n/a" if x is None else f"{x:.{p}f}"


def judged(res, arm):
    n = d = 0
    for r in res.values():
        for rec in r["records"]:
            if "verdict" in rec:
                n += 1; d += rec["verdict"] == "different"
    return d, n


def tokens_rows(arm, res_list, extra=()):
    out = collections.defaultdict(lambda: {k: 0 for k in (*llm.KEYS, "calls")})
    for res in res_list:
        for r in res.values():
            for k, t in r["tokens"].items():
                o = out[(k.split("|")[0], k.split("|")[1])]
                for x in o: o[x] += t[x]
    for snap in extra:
        for k, t in snap.items():
            o = out[(k.split("|")[0], k.split("|")[1])]
            for x in o: o[x] += t[x]
    return out


def main():
    R = {("Snew", r): load(D3 / f"Snew_{r}") for r in RUNS}
    R.update({("A0", r): load(D3 / f"A0_{r}") for r in RUNS})
    OLD = {("S", r): load(D2 / f"S_{r}") for r in RUNS}
    OLD.update({("A0", r): load(D2 / f"A0_{r}") for r in RUNS})
    P = json.loads((D3 / "planted.json").read_text()) if (D3 / "planted.json").exists() else None
    LAY = {r: json.loads((D3 / f"Snew_{r}_layer.json").read_text()) for r in RUNS if (D3 / f"Snew_{r}_layer.json").exists()}
    n_cand = n_val = 0
    for k in sorted(R[("Snew", "r1")] or load(D3 / "Snew_r1") or {}):
        pass
    keys = sorted(json.loads((D3 / "candidates.json").read_text()))
    for k in keys:
        n_cand += len(cands(k)); n_val += sum(len(c["values"]) for c in cands(k))
    U = {("Snew", r): used("Snew", R[("Snew", r)]) for r in RUNS}
    U.update({("A0", r): used("A0", R[("A0", r)]) for r in RUNS})
    UO = {("S", r): used("S", OLD[("S", r)]) for r in RUNS}
    UO.update({("A0", r): used("A0", OLD[("A0", r)]) for r in RUNS})
    L = [f"## MAT-READ-3: S-new (fixed candidates, 3-run majority, per-layer definitions, Sonnet judge with context) vs A0 and MAT-READ-2's S\n"]
    L.append(f"Reference: the {n_cand} candidates of step a (sentences and table cells holding a number with a unit) with their {n_val} values, 20 papers. "
             "Coverage is per value. MAT-READ-2's S and A0 are measured against the same reference from their saved results (rows marked 'on the new reference'), "
             "and its own published numbers are given beside them (different reference: sentences and rows from S and A1 stage 1). Counts are means of r1 and r2 unless noted.\n")

    def mean(vals): return sum(vals) / len(vals)
    arms = [("S-new", "Snew", R, U), ("A0", "A0", R, U), ("S (MAT-READ-2), on the new reference", "S", OLD, UO), ("A0 (MAT-READ-2), on the new reference", "A0", OLD, UO)]
    # statuses
    def stat(arm, res):
        st = collections.Counter(); items = recs = 0
        for r in res.values():
            if arm == "A0":
                items += len(r["records"]) + len(r["not_fitting"]); recs += len(r["records"]); continue
            items += len(r["items"]); recs += len(r["records"])
            for i in r["items"]:
                st[i["status"] if i["status"] in ("record", *CLAIM) else ("none" if i["status"] is None else "reason:" + i["status"])] += 1
        return {"items": items, "records": recs, "st": st, "papers": len(res)}
    cols, T = [], {}
    for name, arm, res, UU in arms:
        S = {r: stat(arm, res[(arm, r)]) for r in RUNS}
        cv = {r: coverage(UU[(arm, r)]) for r in RUNS}
        ag = agreement(UU[(arm, "r1")], UU[(arm, "r2")])
        jd = {r: judged(res[(arm, r)], arm) for r in RUNS}
        cost = {r: sum(x["cost_usd"] for x in res[(arm, r)].values()) + (LAY[r]["cost_usd"] if arm == "Snew" and r in LAY else 0) for r in RUNS}
        T[name] = {"S": S, "cv": cv, "ag": ag, "jd": jd, "cost": cost, "arm": arm}
    names = list(T)
    reasons = sorted({k for n in names for r in RUNS for k in T[n]["S"][r]["st"] if k.startswith("reason:")})
    hdr = "| Measure | " + " | ".join(names) + " |\n|" + "---|" * (len(names) + 1) + "\n"

    def row(label, fn): return f"| {label} | " + " | ".join(fn(T[n]) for n in names) + " |\n"
    t = hdr
    t += row("Papers done (r1/r2)", lambda x: f"{x['S']['r1']['papers']}/{x['S']['r2']['papers']}")
    t += row("Candidates in the reference (values)", lambda x: f"{n_cand} ({n_val})")
    t += row("Ledger items (A0: records + Not-fitting lines)", lambda x: f"{mean([x['S'][r]['items'] for r in RUNS]):.0f}")
    t += row("Records", lambda x: f"{mean([x['S'][r]['records'] for r in RUNS]):.0f}")
    for k in CLAIM:
        t += row(k.capitalize() + "s", lambda x, k=k: "n/a" if x["arm"] == "A0" else f"{mean([x['S'][r]['st'][k] for r in RUNS]):.1f}")
    for k in reasons:
        t += row(k.replace("reason:", "Reason: "), lambda x, k=k: "-" if x["arm"] == "A0" else f"{mean([x['S'][r]['st'][k] for r in RUNS]):.1f}")
    t += row("Items with no status", lambda x: "n/a" if x["arm"] == "A0" else f"{mean([x['S'][r]['st']['none'] for r in RUNS]):.1f}")
    t += row("Coverage per value, record or decided claim", lambda x: f"{mean([x['cv'][r][0] for r in RUNS]) / n_val:.1%}")
    t += row("Coverage per value, by a record", lambda x: f"{mean([x['cv'][r][1] for r in RUNS]) / n_val:.1%}")
    t += row("Choice agreement r1 vs r2 (Jaccard over candidate ids used)", lambda x: f"{f(x['ag']['choice'])} (union {x['ag']['union']})")
    t += row("Translation agreement on candidates both runs used", lambda x: f"{f(x['ag']['translation'])} (of {x['ag']['shared']})")
    t += row("Judge 'different' rate (records)", lambda x: "n/a" if x["arm"] == "A0" else f"{sum(x['jd'][r][0] for r in RUNS)}/{sum(x['jd'][r][1] for r in RUNS)} = {sum(x['jd'][r][0] for r in RUNS) / max(1, sum(x['jd'][r][1] for r in RUNS)):.1%}")
    if P:
        rc, cc = P["records_caught"], P["claims_caught"]
        vr = {"S-new": f"{rc['S-new stage 6']} (stage 6)", "A0": f"{rc['A0 grounding']} (A0 grounding check, on the S-new r1 plants)",
              "S (MAT-READ-2), on the new reference": "50 (stage 6, MAT-READ-2's plants)", "A0 (MAT-READ-2), on the new reference": "16 (A0 grounding check, MAT-READ-2's plants)"}
        vc = {"S-new": f"{cc['S-new stage 6']} (stage 6)", "A0": f"{cc['A0 grounding']} (A0 grounding check, on the S-new r1 plants)",
              "S (MAT-READ-2), on the new reference": "15 of 29 (stage 6, MAT-READ-2's plants)", "A0 (MAT-READ-2), on the new reference": "3 of 29 (A0 grounding check, MAT-READ-2's plants)"}
        t += f"| Planted value errors caught ({P['records_planted']} records, x1.1) | " + " | ".join(vr[n] for n in names) + " |\n"
        t += f"| Planted claim errors caught ({P['claims_planted']} claims; pool {P['claims_pool']}) | " + " | ".join(vc[n] for n in names) + " |\n"
    t += row("$ per paper (imputed, mean of r1 and r2; S-new includes the layer)", lambda x: f"{mean([x['cost'][r] for r in RUNS]) / x['S']['r1']['papers']:.3f}")
    t += row("$ total, both runs", lambda x: f"{sum(x['cost'].values()):.2f}")
    L.append(t)
    L.append("MAT-READ-2's own published numbers (other reference): S choice 0.36, coverage 9.5% (all items), translation 0.34, judge 'different' 521/1,664, 50/50 and 15/29 planted caught, $0.256 per paper; "
             "A0 choice 0.80, coverage 3.3%, translation 0.79, 16/50 and 3/29 caught, $0.019 per paper.\n")
    L.append("\n### Per-slot agreement, r1 vs r2\n")
    L.append("Choice per slot: Jaccard (pooled over the candidates both runs used) of the words chosen for the slot: for `value`, the digit signatures of the values written; for the "
             "other slots, the identifiers of the slot's type and expression with the run's own namespace removed. Translation per slot: the share of record pairs "
             "(same candidate, same value signature, in both runs) whose slot content is identical text (`value`: integer and unit expression; other slots: type and expression "
             "for S arms, expression for A0; run namespaces removed).\n")
    L.append("| Arm | Slot | Choice (words) | Translation (identical) | Record pairs |\n|---|---|---|---|---|")
    for n in names:
        for s in SLOTS:
            x = T[n]["ag"]["slots"][s]
            L.append(f"| {n} | {s} | {f(x['choice'])} | {f(x['translation'])} | {x['pairs']} |")
    # stage-1 agreement
    s1 = collections.Counter(); lab = collections.Counter()
    for r in RUNS:
        for rr in R[("Snew", r)].values():
            for k, v in (rr["log"].get("stage1") or {}).items(): s1[k] += v
            for k, v in (rr["log"].get("labels") or {}).items(): lab[k] += v
    L.append(f"\n### S-new stage 1 (3 Haiku runs per candidate, both runs pooled)\n\nLabel after majority: {dict(lab)}. Candidates labelled unanimously (3 of 3): {s1['unanimous']}; by 2 of 3: {s1['majority']}; no majority: {s1['no majority']}. "
             f"Pairwise agreement among the 3 runs: {s1['pairs_agree']}/{s1['pairs']} = {f(s1['pairs_agree'] / s1['pairs'] if s1['pairs'] else None)}. Votes missing (unparsed or invalid): {s1['votes_missing']}.\n")
    # layer
    for r, d in LAY.items():
        cs = d["log"]["concepts"]
        L.append(f"Layer {r}: {d['log']['proposals']} proposals -> {len(cs)} concepts, {sum(c['ok'] for c in cs)} compiled, repairs {sum(c['repairs'] for c in cs)}, "
                 f"grouping fixes by code {len(d['log']['grouping_fixes'])}, layer cost ${d['cost_usd']:.3f}.")
    # ledger closure
    led = [r["log"].get("ledger", {}) for run in RUNS for r in R[("Snew", run)].values()]
    L.append(f"\nS-new ledgers that close: {sum(l.get('closes', False) for l in led)}/{len(led)}; papers with an error: " + str([r['paper'] for run in RUNS for r in R[('Snew', run)].values() if r.get('error')]) + ".\n")
    # per run
    L.append("### Per run\n\n| Arm | Run | Papers | Ledger items | Records | Cost $ |\n|---|---|---|---|---|---|")
    for n in names[:2]:
        for r in RUNS:
            L.append(f"| {n} | {r} | {T[n]['S'][r]['papers']} | {T[n]['S'][r]['items']} | {T[n]['S'][r]['records']} | {T[n]['cost'][r]:.3f} |")
    # tokens
    L.append("\n### Tokens and imputed cost by stage and model\n\n| Arm | Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |\n|---|---|---|---|---|---|---|---|---|")
    for arm, lst, extra in (("S-new", [R[("Snew", r)] for r in RUNS], [d["tokens"] for d in LAY.values()]), ("A0", [R[("A0", r)] for r in RUNS], [])):
        tr = tokens_rows(arm, lst, extra)
        for (stg, mdl), tt in sorted(tr.items()):
            L.append(f"| {arm} | {stg} | {mdl} | {tt['calls']} | {tt['input_tokens']} | {tt['output_tokens']} | {tt['cache_write_tokens']} | {tt['cache_read_tokens']} | {llm.usd(mdl, tt):.3f} |")
    L.append("(Stage s3g = concept grouping, s3d = definitions, both in the layer; s6 holds the Haiku restatement and the Sonnet judge.)")
    if P:
        L.append(f"\nPlanted-error checks: ${P['cost_usd']:.3f} (Haiku restatements and Sonnet judge).")
    # sonnet reader
    sk = sorted({k for r in RUNS for k in load(D3 / f"Snew_{r}_sonnet")})
    if sk:
        SS = {r: load(D3 / f"Snew_{r}_sonnet") for r in RUNS}
        US = {r: used("Snew", SS[r]) for r in RUNS}
        UH = {r: {k: U[("Snew", r)][k] for k in sk if k in U[("Snew", r)]} for r in RUNS}
        agS, agH = agreement(US["r1"], US["r2"], sk), agreement(UH["r1"], UH["r2"], sk)
        L.append(f"\n### Sonnet as the stage 4-5 reader, papers {', '.join(sk)} (same stage 1-3 results and layer as the main run; stages 4-6 rerun)\n")
        L.append("| Measure | Haiku reader (main run) | Sonnet reader |\n|---|---|---|")
        def cvx(UU): return mean([coverage({k: UU[r][k] for k in sk})[0] for r in RUNS]) / sum(len(c['values']) for k in sk for c in cands(k))
        L.append(f"| Records (mean of r1, r2) | {mean([sum(len(R[('Snew', r)][k]['records']) for k in sk) for r in RUNS]):.1f} | {mean([sum(len(SS[r][k]['records']) for k in sk) for r in RUNS]):.1f} |")
        L.append(f"| Coverage per value | {cvx(UH):.1%} | {cvx(US):.1%} |")
        L.append(f"| Choice agreement r1 vs r2 | {f(agH['choice'])} (union {agH['union']}) | {f(agS['choice'])} (union {agS['union']}) |")
        L.append(f"| Translation agreement | {f(agH['translation'])} (of {agH['shared']}) | {f(agS['translation'])} (of {agS['shared']}) |")
        for s in SLOTS:
            L.append(f"| {s}: choice / translation (pairs) | {f(agH['slots'][s]['choice'])} / {f(agH['slots'][s]['translation'])} ({agH['slots'][s]['pairs']}) | {f(agS['slots'][s]['choice'])} / {f(agS['slots'][s]['translation'])} ({agS['slots'][s]['pairs']}) |")
        jdh = [judged({k: R[('Snew', r)][k] for k in sk}, 'Snew') for r in RUNS]; jds = [judged(SS[r], 'Snew') for r in RUNS]
        L.append(f"| Judge 'different' (records) | {sum(a for a, _ in jdh)}/{sum(b for _, b in jdh)} | {sum(a for a, _ in jds)}/{sum(b for _, b in jds)} |")
        tok = tokens_rows("S", [SS[r] for r in RUNS])
        L.append("\nSonnet-reader run, stages 4-6 only (stage 1-2 tokens of the main run are in the files and left out here):\n\n| Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |\n|---|---|---|---|---|---|---|---|")
        base = tokens_rows("S", [{k: R[("Snew", r)][k] for k in sk} for r in RUNS])
        for (stg, mdl), tt in sorted(tok.items()):
            if stg in ("s1", "s2"):
                continue
            L.append(f"| {stg} | {mdl} | {tt['calls']} | {tt['input_tokens']} | {tt['output_tokens']} | {tt['cache_write_tokens']} | {tt['cache_read_tokens']} | {llm.usd(mdl, tt):.3f} |")
        ledc = [r["log"].get("ledger", {}).get("closes") for run in RUNS for r in SS[run].values()]
        L.append(f"\nLedgers that close (Sonnet reader): {sum(bool(x) for x in ledc)}/{len(ledc)}.")
    out = HERE / "results.md"
    body = "\n".join(L) + "\n"
    notes = HERE / "notes.md"
    if notes.exists():
        body += "\n" + notes.read_text()
    out.write_text(body)
    print(body)


if __name__ == "__main__":
    main()
