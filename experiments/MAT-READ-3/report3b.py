"""MAT-READ-3b: builds results3b.md (columns S-new and 3b) from ~/organum-data/mat-read-3/{Snew_r1,Snew_r2,3b/...}. Code only."""
import collections, json, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import report as R0  # noqa: E402  (helpers of the MAT-READ-3 report; its main is not run)
from organum_harness import llm, staged  # noqa: E402

D3 = R0.D3
D = D3 / "3b"
RUNS = ("r1", "r2")
SL = R0.SLOTS
CAND = json.loads((D / "candidates.json").read_text())
R0.cands = lambda key: CAND[key]["cands"]          # every helper of report.py now sees the 3b (broad) reference
KEYS = sorted(CAND)
N_CAND = sum(len(CAND[k]["cands"]) for k in KEYS)
N_VAL = sum(len(c["values"]) for k in KEYS for c in CAND[k]["cands"])
CLAIM = R0.CLAIM


def f(x, p=2):
    return "n/a" if x is None else f"{x:.{p}f}"


def mean(v):
    v = list(v)
    return sum(v) / len(v) if v else 0.0


def lost_at(it):
    """The stage that ended a ledger item that is not a record or a decided claim."""
    s = it["status"]
    if s in ("record", *CLAIM):
        return None
    notes = " ".join(it.get("notes") or [])
    if it["kind"] == "none":
        return "1 labels"
    if "omitted by stage 2" in notes or "omitted by stage 4" in notes:
        return "2 words" if "stage 2" in notes else "4 records"
    if "flagged by stage 6" in notes:
        return "6 checks"
    return "4 records" if it["kind"] == "data" else "5 claims"


def ledger_loss(res):
    c = collections.Counter(); n = 0
    for r in res.values():
        for it in r["items"]:
            n += 1
            l = lost_at(it)
            c[l or "kept"] += 1
    return n, c


def stage1_agree(res1, res2):
    """Label agreement of the majority labels of r1 and r2 on the candidates both have, apart from record choice."""
    pairs = []
    for k in set(res1) & set(res2):
        a = {c["id"]: c["label"] or "no majority" for c in res1[k]["cands"]}
        b = {c["id"]: c["label"] or "no majority" for c in res2[k]["cands"]}
        pairs += [(a[i], b[i]) for i in a if i in b]
    n = len(pairs)
    po = sum(x == y for x, y in pairs) / n if n else None
    labs = sorted({x for p in pairs for x in p})
    ca, cb = collections.Counter(x for x, _ in pairs), collections.Counter(y for _, y in pairs)
    pe = sum(ca[l] * cb[l] for l in labs) / (n * n) if n else 0
    kappa = (po - pe) / (1 - pe) if n and pe < 1 else None
    IN = {"data", "both", "claim"}
    ia, ib = {i for i, (x, y) in enumerate(pairs) if x in IN}, {i for i, (x, y) in enumerate(pairs) if y in IN}
    ja = {i for i, (x, y) in enumerate(pairs) if y in IN}
    return {"n": n, "agree": po, "kappa": kappa, "in_jaccard": len(ia & ja) / len(ia | ja) if ia | ja else None, "in_a": len(ia), "in_b": len(ja)}


def inner(res):
    s = collections.Counter(); lab = collections.Counter()
    for r in res.values():
        for k, v in (r["log"].get("stage1") or {}).items(): s[k] += v
        for k, v in (r["log"].get("labels") or {}).items(): lab[k] += v
    return s, lab


def main():
    A = {"S-new": {r: R0.load(D3 / f"Snew_{r}") for r in RUNS}, "3b": {r: R0.load(D / f"read_{r}") for r in RUNS}}
    # S-new's candidate records carry `cand`; both columns are scored on the 3b reference
    U = {a: {r: R0.used("Snew", A[a][r]) for r in RUNS} for a in A}
    names = list(A)
    L = ["## MAT-READ-3b: broad candidates, stage 2 not a gate, one shared frozen layer, two reads of every paper (column 3b) against MAT-READ-3's S-new\n"]
    sp = json.loads((D / "spend.json").read_text()) if (D / "spend.json").exists() else {}
    L.append(f"Reference for both columns: the {N_CAND} candidates of the broad rule (any sentence with a number or a comparison, any numeric table cell outside a header row) holding {N_VAL} numbers, 20 papers. "
             "S-new (MAT-READ-3) is re-scored on this reference from its saved results: its candidates are a subset of these (same ids). Counts are means of r1 and r2 unless noted. Round spend by phase (imputed $): " + json.dumps(sp) + f", total {sum(sp.values()):.2f} of the $20 ceiling.\n")
    T = {}
    for a in names:
        S = {r: R0.stat("Snew", A[a][r]) if hasattr(R0, "stat") else None for r in RUNS}
        T[a] = {"S": {r: stat(A[a][r]) for r in RUNS}, "cv": {r: R0.coverage(U[a][r]) for r in RUNS}, "ag": R0.agreement(U[a]["r1"], U[a]["r2"]),
                "jd": {r: R0.judged(A[a][r], "Snew") for r in RUNS}}
    # cost
    def lay(a):
        return json.loads((D3 / "Snew_r1_layer.json").read_text())["cost_usd"], json.loads((D3 / "Snew_r2_layer.json").read_text())["cost_usd"] if a == "S-new" else None
    cost = {}
    cost["S-new"] = {r: sum(x["cost_usd"] for x in A["S-new"][r].values()) + json.loads((D3 / f"Snew_{r}_layer.json").read_text())["cost_usd"] for r in RUNS}
    lj = json.loads((D / "layer.json").read_text()) if (D / "layer.json").exists() else {"cost_usd": 0}
    bp = sum(llm.snapshot_cost(json.loads(p.read_text())["tokens"]) for p in (D / "build_pre").glob("*.json")) if (D / "build_pre").exists() else 0
    cost["3b"] = {r: sum(x["cost_usd"] for x in A["3b"][r].values()) for r in RUNS}
    build_total = lj["cost_usd"] + bp
    reasons = sorted({k for a in names for r in RUNS for k in T[a]["S"][r]["st"] if k.startswith("reason:")})
    hdr = "| Measure | " + " | ".join(names) + " |\n|" + "---|" * (len(names) + 1) + "\n"

    def row(label, fn): return f"| {label} | " + " | ".join(fn(a) for a in names) + " |\n"
    t = hdr
    t += row("Papers done (r1/r2)", lambda a: f"{T[a]['S']['r1']['papers']}/{T[a]['S']['r2']['papers']}")
    t += row("Candidates in the run (values)", lambda a: f"{mean(sum(len(r['cands']) for r in A[a][x].values()) for x in RUNS):.0f} ({mean(sum(len(c['values']) for r in A[a][x].values() for c in r['cands']) for x in RUNS):.0f})")
    t += row("Ledger items", lambda a: f"{mean(T[a]['S'][r]['items'] for r in RUNS):.0f}")
    t += row("Records", lambda a: f"{mean(T[a]['S'][r]['records'] for r in RUNS):.0f}")
    for k in CLAIM:
        t += row(k.capitalize() + "s", lambda a, k=k: f"{mean(T[a]['S'][r]['st'][k] for r in RUNS):.1f}")
    for k in reasons:
        t += row(k.replace("reason:", "Reason: "), lambda a, k=k: f"{mean(T[a]['S'][r]['st'][k] for r in RUNS):.1f}")
    t += row("Items with no status", lambda a: f"{mean(T[a]['S'][r]['st']['none'] for r in RUNS):.1f}")
    t += row("Coverage per number, record or decided claim", lambda a: f"{mean(T[a]['cv'][r][0] for r in RUNS) / N_VAL:.1%}")
    t += row("Coverage per number, by a record", lambda a: f"{mean(T[a]['cv'][r][1] for r in RUNS) / N_VAL:.1%}")
    t += row("Choice agreement r1 vs r2, records and claims (Jaccard over candidate ids used)", lambda a: f"{f(T[a]['ag']['choice'])} (union {T[a]['ag']['union']})")
    t += row("Translation agreement on candidates both runs used", lambda a: f"{f(T[a]['ag']['translation'])} (of {T[a]['ag']['shared']})")
    t += row("Judge 'different' rate (records)", lambda a: f"{sum(T[a]['jd'][r][0] for r in RUNS)}/{sum(T[a]['jd'][r][1] for r in RUNS)} = {sum(T[a]['jd'][r][0] for r in RUNS) / max(1, sum(T[a]['jd'][r][1] for r in RUNS)):.1%}")
    t += row("Planted errors caught", lambda a: "S-new r1 plants: 50/50 records, 6/7 claims (MAT-READ-3)" if a == "S-new" else "not run in 3b (not asked)")
    t += row("$ per paper per read (imputed; the layer is not included)", lambda a: f"{mean(cost[a][r] for r in RUNS) / 20:.3f}" if a == "3b" else f"{mean(cost[a][r] - json.loads((D3 / f'Snew_{r}_layer.json').read_text())['cost_usd'] for r in RUNS) / 20:.3f}")
    t += row("$ per paper including the layer (3b: build pass and layer once, shared by both reads)", lambda a: f"{mean(cost[a][r] for r in RUNS) / 20:.3f}" if a == "S-new" else f"{(sum(cost['3b'].values()) + build_total) / 40:.3f}")
    t += row("$ total, both runs (3b: reads plus build pass and layer)", lambda a: f"{sum(cost[a].values()):.2f}" if a == "S-new" else f"{sum(cost['3b'].values()) + build_total:.2f}")
    L.append(t)
    L.append("\n### Stage-1 label agreement, apart from record choice\n")
    L.append("Label agreement is on the majority label of each candidate in r1 and r2 (a 'no majority' counts as a label); kappa is Cohen's kappa over those labels; 'in' = labelled data, both or claim. Record-level choice agreement (main table) is a different measure: which candidates ended as records or decided claims.\n")
    L.append("| Measure | " + " | ".join(names) + " |\n|" + "---|" * (len(names) + 1))
    sa = {a: stage1_agree(A[a]["r1"], A[a]["r2"]) for a in names}
    inn = {a: [inner(A[a][r]) for r in RUNS] for a in names}
    L.append("| Candidates labelled in both runs | " + " | ".join(str(sa[a]["n"]) for a in names) + " |")
    L.append("| Label agreement r1 vs r2 | " + " | ".join(f(sa[a]["agree"]) for a in names) + " |")
    L.append("| Cohen's kappa r1 vs r2 | " + " | ".join(f(sa[a]["kappa"]) for a in names) + " |")
    L.append("| 'In' set (data, both, claim): Jaccard r1 vs r2 (sizes) | " + " | ".join(f"{f(sa[a]['in_jaccard'])} ({sa[a]['in_a']}, {sa[a]['in_b']})" for a in names) + " |")
    L.append("| Pairwise agreement among the 3 votes (both runs) | " + " | ".join(f"{sum(i[0]['pairs_agree'] for i in inn[a])}/{sum(i[0]['pairs'] for i in inn[a])} = {f(sum(i[0]['pairs_agree'] for i in inn[a]) / max(1, sum(i[0]['pairs'] for i in inn[a])))}" for a in names) + " |")
    L.append("| Unanimous 3 of 3 / 2 of 3 / no majority (both runs) | " + " | ".join(f"{sum(i[0]['unanimous'] for i in inn[a])} / {sum(i[0]['majority'] for i in inn[a])} / {sum(i[0]['no majority'] for i in inn[a])}" for a in names) + " |")
    for a in names:
        L.append(f"\nLabels after majority, {a} (both runs): {dict(sum((i[1] for i in inn[a]), collections.Counter()))}")
    L.append("\n### Ledger loss per stage (mean of r1 and r2)\n\nA ledger item ends in exactly one place: kept (a record or a decided claim) or lost at the stage that gave it its reason. 1 labels = out of scope, neither or no majority; 2 words = no stage-2 answer; 4 records = data items that did not become a record (word not definable, no value stated, no compile, number or unit not writable, failed check); 5 claims = claim items that did not reach a decision; 6 checks = flagged by stage 6.\n")
    L.append("| Stage | " + " | ".join(names) + " |\n|" + "---|" * (len(names) + 1))
    LL = {a: [ledger_loss(A[a][r]) for r in RUNS] for a in names}
    L.append("| Ledger items | " + " | ".join(f"{mean(x[0] for x in LL[a]):.0f}" for a in names) + " |")
    for stg in ("1 labels", "2 words", "4 records", "5 claims", "6 checks", "kept"):
        L.append(f"| {'lost at ' + stg if stg != 'kept' else 'kept (record or decided claim)'} | " + " | ".join(f"{mean(x[1][stg] for x in LL[a]):.1f}" for a in names) + " |")
    L.append("\n### Per-slot agreement, r1 vs r2\n\nDefinitions as in MAT-READ-3 (choice: Jaccard of the words in the slot over candidates both runs used; translation: identical slot text over record pairs with the same candidate and value).\n")
    L.append("| Column | Slot | Choice (words) | Translation (identical) | Record pairs |\n|---|---|---|---|---|")
    for a in names:
        for s in SL:
            x = T[a]["ag"]["slots"][s]
            L.append(f"| {a} | {s} | {f(x['choice'])} | {f(x['translation'])} | {x['pairs']} |")
    # layers
    lj = json.loads((D / "layer.json").read_text()) if (D / "layer.json").exists() else None
    if lj:
        cs = lj["log"]["concepts"]
        L.append(f"\nShared layer (3b): {lj['log']['proposals']} proposals -> {len(cs)} concepts, {sum(c['ok'] for c in cs)} compiled, repairs {sum(c['repairs'] for c in cs)}, probe {lj['log']['probe_ok']}, frozen by sha256 of {len(lj['log']['frozen_sha256'])} files (checked before every read), layer cost ${lj['cost_usd']:.3f}, build-pass stage 1-2 ${bp:.3f}.")
        un = collections.Counter()
        for r in RUNS:
            for rr in A["3b"][r].values():
                un["unresolved words (set to none)"] += (rr["log"].get("search") or {}).get("unresolved", 0)
        L.append(f"Words stage 2 asked for that the frozen layer did not hold, set to 'none': {dict(un)}.")
    led = [r["log"].get("ledger", {}) for run in RUNS for r in A["3b"][run].values()]
    L.append(f"\n3b ledgers that close: {sum(l.get('closes', False) for l in led)}/{len(led)}; papers with an error: {[r['paper'] for run in RUNS for r in A['3b'][run].values() if r.get('error')]}.\n")
    # per run
    L.append("### Per run\n\n| Column | Run | Papers | Ledger items | Records | Cost $ |\n|---|---|---|---|---|---|")
    for a in names:
        for r in RUNS:
            L.append(f"| {a} | {r} | {T[a]['S'][r]['papers']} | {T[a]['S'][r]['items']} | {T[a]['S'][r]['records']} | {cost[a][r]:.3f} |")
    # tokens
    L.append("\n### Tokens and imputed cost by stage and model\n\n| Column | Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |\n|---|---|---|---|---|---|---|---|---|")
    extra3b = [json.loads(p.read_text())["tokens"] for p in (D / "build_pre").glob("*.json")] if (D / "build_pre").exists() else []
    if lj: extra3b.append(lj["tokens"])
    ex_s = [json.loads((D3 / f"Snew_{r}_layer.json").read_text())["tokens"] for r in RUNS]
    for a, ex in (("S-new", ex_s), ("3b (reads + build pass + layer)", extra3b)):
        key = "S-new" if a == "S-new" else "3b"
        tr = R0.tokens_rows(a, [A[key][r] for r in RUNS], ex)
        for (stg, mdl), tt in sorted(tr.items()):
            L.append(f"| {a} | {stg} | {mdl} | {tt['calls']} | {tt['input_tokens']} | {tt['output_tokens']} | {tt['cache_write_tokens']} | {tt['cache_read_tokens']} | {llm.usd(mdl, tt):.3f} |")
    L.append("(s3g = concept grouping, s3d = definitions; s6 holds the Haiku restatement and the Sonnet judge. Prices: platform.claude.com/docs/en/about-claude/pricing, read 2026-12-10: Opus 5.5 $4 in / $20 out / $5 cache write / $0.20 cache read per MTok; Sonnet 5.5 $2 / $10 / $2.50 / $0.10; Haiku 5.5 $0.10 / $0.50 / $0.125 / $0.01 up to 100,000 prompt tokens, higher above (not applied; no Haiku prompt passed it as far as the stage prompts go).)")
    # missed tables
    L.append("\n### Tables the parser misses (3b candidates.json)\n\nCaptions in the raw text with no parsed table of the same label, and sentence units that look like table rows (6 or more numbers, at least half of the tokens numeric). A caption label can repeat (a 'Table 1' of a supplement, or a caption cited in the text), so these are upper bounds.\n")
    L.append("| Paper | Table captions in text | Parsed tables | Captions without a parsed table | Table-like sentences |\n|---|---|---|---|---|")
    for k in KEYS:
        m = CAND[k]["missed"]
        L.append(f"| {k} | {len(m['captions'])} | {len(CAND[k]['tables_parsed'])} | {', '.join(m['captions_without_table']) or '-'} | {len(m['table_like_sentences'])} |")
    L.append(f"| Total | {sum(len(CAND[k]['missed']['captions']) for k in KEYS)} | {sum(len(CAND[k]['tables_parsed']) for k in KEYS)} | {sum(len(CAND[k]['missed']['captions_without_table']) for k in KEYS)} | {sum(len(CAND[k]['missed']['table_like_sentences']) for k in KEYS)} |")
    # Sonnet vs Haiku on 5 papers
    sj = D / "sonnet_papers.json"
    if sj.exists() and (D / "read_r1_sonnet").exists():
        sk = json.loads(sj.read_text())["chosen"]
        SS = {r: R0.load(D / f"read_{r}_sonnet") for r in RUNS}
        sk = [k for k in sk if all(k in SS[r] for r in RUNS)]
        US = {r: R0.used("Snew", SS[r]) for r in RUNS}
        UH = {r: {k: U["3b"][r][k] for k in sk} for r in RUNS}
        agS, agH = R0.agreement(US["r1"], US["r2"], sk), R0.agreement(UH["r1"], UH["r2"], sk)
        nv = sum(len(c["values"]) for k in sk for c in CAND[k]["cands"])
        L.append(f"\n### Sonnet as the stage 4-5 reader against Haiku, 5 papers read twice: {', '.join(sk)}\n\nChosen at seed 0 among the papers with at least 5 data items in both Haiku reads. Same stage 1-2 results (each run's own) and the same frozen layer; stages 4-6 rerun with Sonnet as the stage 4-5 reader (the stage 6 judge is Sonnet in both).\n")
        L.append("| Measure | Haiku reader | Sonnet reader |\n|---|---|---|")
        rc = lambda res: mean(sum(len(res[r][k]["records"]) for k in sk) for r in RUNS)
        L.append(f"| Records (mean of r1, r2) | {rc({r: A['3b'][r] for r in RUNS}):.1f} | {rc(SS):.1f} |")
        cv = lambda UU: mean(R0.coverage({k: UU[r][k] for k in sk})[0] for r in RUNS) / nv
        L.append(f"| Coverage per number | {cv(UH):.1%} | {cv(US):.1%} |")
        L.append(f"| Choice agreement r1 vs r2 | {f(agH['choice'])} (union {agH['union']}) | {f(agS['choice'])} (union {agS['union']}) |")
        L.append(f"| Translation agreement | {f(agH['translation'])} (of {agH['shared']}) | {f(agS['translation'])} (of {agS['shared']}) |")
        for s in SL:
            L.append(f"| {s}: choice / translation (pairs) | {f(agH['slots'][s]['choice'])} / {f(agH['slots'][s]['translation'])} ({agH['slots'][s]['pairs']}) | {f(agS['slots'][s]['choice'])} / {f(agS['slots'][s]['translation'])} ({agS['slots'][s]['pairs']}) |")
        jh = [R0.judged({k: A['3b'][r][k] for k in sk}, "Snew") for r in RUNS]; js = [R0.judged(SS[r], "Snew") for r in RUNS]
        L.append(f"| Judge 'different' (records) | {sum(a for a, _ in jh)}/{sum(b for _, b in jh)} | {sum(a for a, _ in js)}/{sum(b for _, b in js)} |")
        lh = [ledger_loss({k: A['3b'][r][k] for k in sk}) for r in RUNS]; ls = [ledger_loss(SS[r]) for r in RUNS]
        for stg in ("4 records", "5 claims", "6 checks", "kept"):
            L.append(f"| Ledger {stg} (mean) | {mean(x[1][stg] for x in lh):.1f} | {mean(x[1][stg] for x in ls):.1f} |")
        tok = R0.tokens_rows("S", [SS[r] for r in RUNS])
        L.append("\nSonnet-reader reruns, stages 4-6 only:\n\n| Stage | Model | Calls | Input | Output | Cache write | Cache read | Cost $ |\n|---|---|---|---|---|---|---|---|")
        tot = 0
        for (stg, mdl), tt in sorted(tok.items()):
            if stg in ("s1", "s2"): continue
            c = llm.usd(mdl, tt); tot += c
            L.append(f"| {stg} | {mdl} | {tt['calls']} | {tt['input_tokens']} | {tt['output_tokens']} | {tt['cache_write_tokens']} | {tt['cache_read_tokens']} | {c:.3f} |")
        L.append(f"\nSonnet-reader stages 4-6, 10 paper-reads: ${tot:.2f}. Ledgers that close: {sum(bool(x['log'].get('ledger', {}).get('closes')) for r in RUNS for x in SS[r].values())}/{sum(len(SS[r]) for r in RUNS)}.")
    # Opus
    oj = D / "opus.json"
    if oj.exists():
        o = json.loads(oj.read_text())
        c = collections.Counter(x["opus"] for x in o["rows"])
        L.append(f"\n### Opus on the judge's 'different' (claude-opus-5-5)\n\nPool: {o['pool']} records called 'different' in the two 3b reads; {o['sampled']} drawn at random (seed 0). Opus decides wrong record or strict judge. Result: {dict(c)}. Cost ${o['cost_usd']:.3f}.\n")
        L.append("| # | Paper | Run | Opus | Opus, one line | Judge's reason |\n|---|---|---|---|---|---|")
        for i, x in enumerate(o["rows"], 1):
            L.append(f"| {i} | {x['paper']} | {x['run']} | {x['opus']} | {x['line'].replace('|', '/')[:240]} | {x['judge_why'].replace('|', '/')[:200]} |")
    notes = HERE / "notes3b.md"
    body = "\n".join(L) + "\n" + (("\n" + notes.read_text()) if notes.exists() else "")
    (HERE / "results3b.md").write_text(body)
    print(body)


def stat(res):
    st = collections.Counter(); items = recs = 0
    for r in res.values():
        items += len(r["items"]); recs += len(r["records"])
        for i in r["items"]:
            st[i["status"] if i["status"] in ("record", *CLAIM) else ("none" if i["status"] is None else "reason:" + i["status"])] += 1
    return {"items": items, "records": recs, "st": st, "papers": len(res)}


main()
