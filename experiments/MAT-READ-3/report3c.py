"""MAT-READ-3c: results3c.md tables, 3b Haiku vs 3c on the 5 papers, both read twice. Code only; data from ~/organum-data/mat-read-3/{3b,3c}."""
import collections, json, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE)); sys.path.insert(0, str(HERE.parents[1] / "harness"))
import report as R0  # noqa: E402
from organum_harness import staged, staged_3c  # noqa: E402

D3 = R0.D3; B = D3 / "3b"; D = D3 / "3c"
KEYS = json.loads((B / "sonnet_papers.json").read_text())["chosen"]
RUNS = ("r1", "r2"); CLAIM = R0.CLAIM; IN = ("data", "both")
CUR = {}
R0.cands = lambda key: CUR[key]


def load(d): return {k: v for k, v in R0.load(d).items() if k in KEYS}


A = {"3b Haiku": {r: load(B / f"read_{r}") for r in RUNS}, "3c": {r: load(D / f"read_{r}") for r in RUNS}}
assert all(len(A[a][r]) == 5 for a in A for r in RUNS), {a: {r: len(A[a][r]) for r in RUNS} for a in A}
names = list(A)


def mean(v):
    v = list(v); return sum(v) / len(v) if v else 0.0


def f(x, p=2): return "n/a" if x is None else f"{x:.{p}f}"


def lost_at(it):
    s = it["status"]
    if s in ("record", *CLAIM): return None
    notes = " ".join(it.get("notes") or [])
    if it["kind"] == "none": return "1 labels"
    if "omitted by stage 2" in notes: return "2 words"
    if "omitted by stage 4" in notes: return "4 records"
    if "flagged by stage 6" in notes: return "6 checks"
    return "4 records" if it["kind"] == "data" else "5 claims"


def used_of(a, r):
    out = {}
    for k, res in A[a][r].items():
        CUR[k] = res["cands"]
        out.update(R0.used("S", {k: res}))
    return out


def coverage(a, r, U, only=None):
    """Numbers of candidates a stage-1 majority labels data or both; covered = a record of that value, or a decided claim naming it."""
    tot = cov = covd = 0
    for k, res in A[a][r].items():
        for c in res["cands"]:
            if c["label"] not in IN or (only is not None and c["id"] not in only[k]): continue
            for v in c["values"]:
                tot += 1
                u = U[k]
                d = any(sg == v["sig"] for sg, *_ in u["recs"].get(c["id"], []))
                cl = v["sig"] in u["claims"].get(c["id"], set())
                cov += d or cl; covd += d
    return cov, covd, tot


common = {k: {c["id"] for c in A["3b Haiku"]["r1"][k]["cands"]} & {c["id"] for c in A["3c"]["r1"][k]["cands"]} for k in KEYS}
U = {a: {r: used_of(a, r) for r in RUNS} for a in names}
for a in names:
    for r in RUNS:
        for k, res in A[a][r].items(): CUR[k] = res["cands"]
AG = {a: R0.agreement(U[a]["r1"], U[a]["r2"]) for a in names}


def unit_checks(a, r):
    c = collections.Counter(); ck = collections.Counter(); wrong = []
    for k, res in A[a][r].items():
        known = res.get("known_units") or staged_3c.known_units([])
        import organum_harness.paperparse as pp
        parsed = pp.parse((R0.TEXTS / f"{k}.txt").read_text())
        if a == "3c":
            parsed, _ = pp.recover((R0.TEXTS / f"{k}.txt").read_text(), parsed)
        units = {u["id"]: u for u in parsed["units"]}
        st = {i["id"]: i["status"] for i in res["items"]}
        for rec in res["records"]:
            u = units.get(rec["unit"])
            if u and u["kind"] == "row":
                t = next(t for t in parsed["tables"] if t["id"] == u["table"])
                span, hdr = u["text"], ("" if t.get("noheader") else units[t["rows"][0]]["text"]) + " " + (t["caption"] or "")
            else:
                span, hdr = (u["text"] if u else rec["quote"]), ""
            try: v = staged_3c.unit_error(rec, span, hdr, known)
            except Exception: v = "unchecked"
            c[v] += 1
            if st.get(rec["item"]) == "record":
                ck[v] += 1
                if v == "wrong": wrong.append((k, rec["item"], rec["number"], rec["unit_h"]))
    return c, ck, wrong


UC = {a: {r: unit_checks(a, r) for r in RUNS} for a in names}


def stat(res):
    st = collections.Counter(); items = recs = 0
    for r in res.values():
        items += len(r["items"]); recs += len(r["records"])
        for i in r["items"]:
            st[i["status"] if i["status"] in ("record", *CLAIM) else ("none" if i["status"] is None else "reason:" + i["status"])] += 1
    return {"items": items, "records": recs, "st": st}


S = {a: {r: stat(A[a][r]) for r in RUNS} for a in names}
reasons = sorted({k for a in names for r in RUNS for k in S[a][r]["st"] if k.startswith("reason:")})
cost = {a: {r: sum(x["cost_usd"] for x in A[a][r].values()) for r in RUNS} for a in names}
pt = json.loads((D / "pass_tokens.json").read_text())
spend = json.loads((D / "spend2.json").read_text())
first = json.loads((D / "spend.json").read_text())


def row(label, fn): return f"| {label} | " + " | ".join(fn(a) for a in names) + " |\n"


hdr = "| Measure | " + " | ".join(names) + " |\n|" + "---|" * (len(names) + 1) + "\n"
t = hdr
t += row("Papers done (r1/r2)", lambda a: "5/5")
t += row("Candidates (numbers) labelled data or both by the stage-1 majority, mean of r1 r2", lambda a: f"{mean(sum(1 for res in A[a][r].values() for c in res['cands'] if c['label'] in IN) for r in RUNS):.0f} ({mean(sum(len(c['values']) for res in A[a][r].values() for c in res['cands'] if c['label'] in IN) for r in RUNS):.0f})")
t += row("Ledger items", lambda a: f"{mean(S[a][r]['items'] for r in RUNS):.0f}")
t += row("Records (kept after stage 6)", lambda a: f"{mean(S[a][r]['st']['record'] for r in RUNS):.1f}")
t += row("Records written (before stage 6)", lambda a: f"{mean(S[a][r]['records'] for r in RUNS):.1f}")
for k in CLAIM: t += row(k.capitalize() + "s", lambda a, k=k: f"{mean(S[a][r]['st'][k] for r in RUNS):.1f}")
for k in reasons: t += row(k.replace("reason:", "Reason: "), lambda a, k=k: f"{mean(S[a][r]['st'][k] for r in RUNS):.1f}")
t += row("Items with no status", lambda a: f"{mean(S[a][r]['st']['none'] for r in RUNS):.1f}")
t += row("Coverage per number (denominator: numbers a stage-1 majority labels data or both, each arm's own candidates), record or decided claim", lambda a: f"{mean(coverage(a, r, U[a][r])[0] / coverage(a, r, U[a][r])[2] for r in RUNS):.1%}  ({mean(coverage(a, r, U[a][r])[0] for r in RUNS):.0f} of {mean(coverage(a, r, U[a][r])[2] for r in RUNS):.0f})")
t += row("Coverage per number by a record", lambda a: f"{mean(coverage(a, r, U[a][r])[1] / coverage(a, r, U[a][r])[2] for r in RUNS):.1%}")
t += row("Same, on the candidates both arms have (3b's set; recovered tables left out)", lambda a: f"{mean(coverage(a, r, U[a][r], common)[0] / coverage(a, r, U[a][r], common)[2] for r in RUNS):.1%}  ({mean(coverage(a, r, U[a][r], common)[0] for r in RUNS):.0f} of {mean(coverage(a, r, U[a][r], common)[2] for r in RUNS):.0f})")
t += row("Choice agreement r1 vs r2 (Jaccard over candidate ids used)", lambda a: f"{f(AG[a]['choice'])} (union {AG[a]['union']})")
t += row("Translation agreement on candidates both runs used", lambda a: f"{f(AG[a]['translation'])} (of {AG[a]['shared']})")
t += row("Judge 'different' rate (records written)", lambda a: f"{sum(R0.judged(A[a][r], 'S')[0] for r in RUNS)}/{sum(R0.judged(A[a][r], 'S')[1] for r in RUNS)} = {sum(R0.judged(A[a][r], 'S')[0] for r in RUNS) / max(1, sum(R0.judged(A[a][r], 'S')[1] for r in RUNS)):.1%}")
t += row("$ (imputed) of the reads only, both runs", lambda a: f"{sum(cost[a].values()):.2f}")
main_table = t

# ledger loss
loss = {a: {r: collections.Counter(lost_at(i) or "kept" for res in A[a][r].values() for i in res["items"]) for r in RUNS} for a in names}
stages = ["kept", "1 labels", "2 words", "4 records", "5 claims", "6 checks"]
L = "| Stage | " + " | ".join(names) + " |\n|---|" + "---|" * len(names) + "\n"
for s in stages: L += f"| {'lost at ' + s if s != 'kept' else 'kept (record or decided claim)'} | " + " | ".join(f"{mean(loss[a][r][s] for r in RUNS):.1f}" for a in names) + " |\n"
# stage 4-5 losses by reason
L2 = "| Stage 4-5 reason (mean of r1 r2) | " + " | ".join(names) + " |\n|---|" + "---|" * len(names) + "\n"
for k in ("word not definable", "failed check", "no compile after 3 rounds", "no compile after repair", "no value stated", "duplicate of item"):
    L2 += f"| {k} | " + " | ".join(f"{mean(S[a][r]['st']['reason:' + k] for r in RUNS):.1f}" for a in names) + " |\n"

# rescues
by3b = {r: {k: {i["id"]: i for i in res["items"]} for k, res in A["3b Haiku"][r].items()} for r in RUNS}
resc = collections.Counter(); resc_list = collections.defaultdict(list)
for r in RUNS:
    for k, res in A["3c"][r].items():
        known = res["known_units"]; recs_by_item = collections.defaultdict(list)
        for rec in res["records"]: recs_by_item[rec["item"]].append(rec)
        retried = set(res["hist"].get("retried", [])); aff = set(res["hist"].get("affected", []))
        for it in res["items"]:
            ok = it["status"] == "record" or it["status"] in CLAIM
            old = by3b[r][k].get(it["id"])
            was_lost = old is not None and not (old["status"] == "record" or old["status"] in CLAIM)
            if it["id"] in aff:
                resc["change 3 pass-2 word: items sent back to stages 4-5"] += 1
                if ok: resc["change 3 pass-2 word: ended kept"] += 1; resc["change 3 pass-2 word: kept, and lost in 3b"] += was_lost
            if it["id"] in retried:
                resc["change 4 judge retry: items retried"] += 1
                if ok:
                    resc["change 4 judge retry: ended kept"] += 1
                    v = [x.get("verdict") for x in recs_by_item[it["id"]]]
                    resc["change 4 judge retry: kept with the judge no longer 'different'"] += all(x != "different" for x in v)
            uw = {x.get("unit_word") for x in recs_by_item[it["id"]]}
            newunit = any(w in known and not known[w].get("lib", True) for w in uw if w)
            if it["status"] == "record" and newunit and it["id"] not in aff and it["id"] not in retried:
                resc["change 2 new unit word: kept records using one"] += 1; resc["change 2 new unit word: kept, and lost in 3b"] += was_lost
            if it["id"] in set(res["new_cands"]) or any(it["cand"] == c for c in res["new_cands"]):
                if ok: resc["change 1 recovered table: kept items from new candidates"] += 1
            if ok and was_lost and it["id"] not in aff and it["id"] not in retried and not newunit:
                resc["other: kept in 3c, lost in 3b, no change above applied"] += 1
# lost the other way
back = collections.Counter()
for r in RUNS:
    for k, res in A["3c"][r].items():
        for it in res["items"]:
            old = by3b[r][k].get(it["id"])
            if old and (old["status"] == "record") and it["status"] != "record": back["kept in 3b, not a record in 3c"] += 1
            if old and old["status"] == "record" and it["status"] == "record": back["record in both"] += 1
RS = "| Item count (r1 + r2 together) | Items |\n|---|---|\n" + "".join(f"| {k} | {v} |\n" for k, v in sorted(resc.items())) + "".join(f"| {k} | {v} |\n" for k, v in back.items())

# unit errors
UT = "| Records | 3b Haiku r1 | 3b Haiku r2 | 3c r1 | 3c r2 |\n|---|---|---|---|---|\n"
for lab, ix in (("Written: checked wrong", 0), ("Written: checked ok", 0), ("Written: unchecked", 0)):
    key = lab.split(": ")[1].replace("checked ", "")
    UT += f"| {lab} | " + " | ".join(str(UC[a][r][0].get(key, 0)) for a in names for r in RUNS) + " |\n"
for lab in ("wrong", "ok", "unchecked"):
    UT += f"| Kept after stage 6: {lab} | " + " | ".join(str(UC[a][r][1].get(lab, 0)) for a in names for r in RUNS) + " |\n"
dim_rej = sum(len(json.loads(p.read_text()).get("dimless_rejected", [])) for p in (D / "work_ckpt").glob("*.json")) if (D / "work_ckpt").exists() else 0
flag_unit = sum(1 for r in RUNS for res in A["3c"][r].values() for rec in res["records"] if rec.get("unit_ok") is False)
flag_unit_reason = sum(1 for r in RUNS for res in A["3c"][r].values() for rec in res["records"] if rec.get("unit_reason"))
wrong_kept = {a: [w for r in RUNS for w in UC[a][r][2]] for a in names}

out = {"main": main_table, "loss": L, "loss45": L2, "rescue": RS, "units": UT, "dim_rej": dim_rej, "flag_unit": flag_unit, "flag_unit_reason": flag_unit_reason,
       "cost": {"reads": {a: cost[a] for a in names}, "pass_tokens": pt["cost_usd"], "spend2": spend, "first_attempt": first},
       "wrong_kept_3c": wrong_kept["3c"][:20], "wrong_kept_3b": wrong_kept["3b Haiku"][:10], "n_wrong_kept": {a: len(wrong_kept[a]) for a in names}}
(D / "report3c_tables.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
for k in ("main", "loss", "loss45", "rescue", "units"): print("\n" + out[k])
print({k: out[k] for k in ("dim_rej", "flag_unit", "flag_unit_reason", "cost", "n_wrong_kept")})
print("3c kept wrong:", wrong_kept["3c"][:12])
