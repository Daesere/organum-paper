"""MAT-READ-3d report: 3c against 3d on the same papers and the same stage-1 labels, per number. Writes results3d_tables.md.

  python3 report3d.py [papers comma-separated]
A number is a value of a candidate the stage-1 majority labels data or both (the same set in both arms: 3d reuses 3c's labels).
3c: a number is kept when a kept 3c record of its candidate has the same digits; otherwise it takes the status of its 3c item.
3d: a number is kept when its item is a record or a condition of a record.
"""
import collections
import json
import os
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import staged  # noqa: E402

H = Path.home() / "organum-data" / "mat-read-3"
C = H / "3c"
D = Path(os.environ["ORG3D_D"]) if os.environ.get("ORG3D_D") else H / "3d"
PAPERS = sys.argv[1].split(",") if len(sys.argv) > 1 else ["2104.10991", "2103.17110"]
RUNS = tuple(sys.argv[2].split(",")) if len(sys.argv) > 2 else ("r1", "r2")
KEPT = ("record", "condition of record")
# MAT-READ-4d: ORG3D_RETIRED = a json file {retired word: earliest word}; a retired word is counted as its earliest word
RETIRED = json.loads(Path(os.environ["ORG3D_RETIRED"]).read_text()) if os.environ.get("ORG3D_RETIRED") else {}


def load(arm, run_, k):
    return json.loads(((C if arm == "3c" else D) / f"read_{run_}" / f"{k}.json").read_text())


def numbers_3c(res):
    """{(cand, value index): (sig, status, record or None)} for 3c."""
    st = {i["id"]: i["status"] for i in res["items"]}
    kept = collections.defaultdict(list)
    for r in res["records"]:
        if st.get(r["item"]) == "record":
            kept[r["cand"]].append(r)
    item_of = {}
    for i in res["items"]:
        if i["kind"] == "data":
            item_of.setdefault(i["cand"], i)
    out = {}
    for c in res["cands"]:
        if c["label"] not in ("data", "both"):
            continue
        for j, v in enumerate(c["values"], 1):
            rec = next((r for r in kept.get(c["id"], []) if staged.value_sig(r["v"]) == v["sig"]), None)
            it = item_of.get(c["id"])
            s = "record" if rec else ((it or {}).get("status") or "no data item")
            if s == "record" and not rec:
                s = "record, other number of the sentence"
            out[(c["id"], j)] = (v["sig"], s, rec)
    return out


def numbers_3d(res):
    recs = {r["item"]: r for r in res["records"]}
    out = {}
    for i in res["items"]:
        if i["kind"] != "data" or not i["values"]:
            continue
        out[(i["cand"], i["vi"])] = (i["values"][0]["sig"], i["status"], recs.get(i["id"]) if i["status"] == "record" else None)
    return out


def kept_set(nums):
    return {(cid, sig) for (cid, j), (sig, s, _) in nums.items() if s in KEPT or s == "record"}


def kept_n(nums):
    """kept numbers, counted one by one (kept_set keys on (candidate, digits), which merges numbers of one sentence with the same digits, e.g. 51 and 0.51)"""
    return sum(1 for (sig, s, _) in nums.values() if s in KEPT or s == "record")


def fx(x):
    return "n/a" if x is None else f"{x:.2f}"


def jacc(a, b):
    return len(a & b) / len(a | b) if a | b else None


A = {arm: {r: {k: load(arm, r, k) for k in PAPERS} for r in RUNS} for arm in ("3c", "3d")}
N = {arm: {r: {k: (numbers_3c if arm == "3c" else numbers_3d)(A[arm][r][k]) for k in PAPERS} for r in RUNS} for arm in ("3c", "3d")}

rows = []


def row(name, f):
    rows.append(f"| {name} | " + " | ".join(f(arm, r) for arm in ("3c", "3d") for r in RUNS) + " |")


def tot(arm, r):
    return sum(len(N[arm][r][k]) for k in PAPERS)


row("Numbers (data or both)", lambda a, r: str(tot(a, r)))
row("Kept (record or condition of record)", lambda a, r: str(sum(kept_n(N[a][r][k]) for k in PAPERS)))
row("Coverage per number", lambda a, r: f"{sum(kept_n(N[a][r][k]) for k in PAPERS) / max(1, tot(a, r)):.1%}")
statuses = sorted({s for a in A for r in RUNS for k in PAPERS for (_, s, _) in N[a][r][k].values()})
for s in statuses:
    row(f"status: {s}", lambda a, r, s=s: str(sum(1 for k in PAPERS for (_, x, _) in N[a][r][k].values() if x == s)))
row("Records written / judged 'different'", lambda a, r: (lambda recs: f"{len(recs)} / {sum(1 for x in recs if x.get('verdict') == 'different')}")(
    [x for k in PAPERS for x in A[a][r][k]["records"]]))
row("Judge 'different' rate", lambda a, r: (lambda recs: f"{sum(1 for x in recs if x.get('verdict') == 'different') / max(1, len(recs)):.1%}")(
    [x for k in PAPERS for x in A[a][r][k]["records"]]))
row("$ of the read (imputed)", lambda a, r: f"{sum(A[a][r][k].get('cost_usd') or 0 for k in PAPERS):.2f}")

agree = {}
for a in (("3c", "3d") if len(RUNS) == 2 else ()):
    k1 = set().union(*[{(k,) + x for x in kept_set(N[a]["r1"][k])} for k in PAPERS])
    k2 = set().union(*[{(k,) + x for x in kept_set(N[a]["r2"][k])} for k in PAPERS])
    same = both = 0
    for k in PAPERS:
        def tr(nums):
            m = collections.defaultdict(set)
            for (cid, j), (sig, s, rec) in nums.items():
                if rec:
                    m[(cid, sig)].add((RETIRED.get(rec["types"]["P"], rec["types"]["P"]), RETIRED.get(rec.get("unit_word"), rec.get("unit_word")), rec["v"]))
            return m
        t1, t2 = tr(N[a]["r1"][k]), tr(N[a]["r2"][k])
        for key in set(t1) & set(t2):
            both += 1; same += t1[key] == t2[key]
    agree[a] = (jacc(k1, k2), len(k1 | k2), same, both)

hdr = "| Measure | " + " | ".join(f"{a} {r}" for a in ("3c", "3d") for r in RUNS) + " |"
out = ["## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)", "", "Papers: " + ", ".join(PAPERS) + "; reads: " + ", ".join(RUNS), "",
       hdr, "|---|" + "---|" * (2 * len(RUNS))] + rows + ([""] if not agree else ["",
       "| Agreement r1 vs r2 | 3c | 3d |", "|---|---|---|",
       f"| Choice (Jaccard over kept numbers) | {fx(agree['3c'][0])} (union {agree['3c'][1]}) | {fx(agree['3d'][0])} (union {agree['3d'][1]}) |",
       f"| Translation (same property type, unit word and value, numbers kept by a record in both) | {agree['3c'][2]} of {agree['3c'][3]} | {agree['3d'][2]} of {agree['3d'][3]} |", ""])

# 3d extras
ext = ["| 3d, per read | " + " | ".join(f"{k} {r}" for r in RUNS for k in PAPERS) + " |", "|---|" + "---|" * (len(RUNS) * len(PAPERS))]
for name, f in (("roles from stage 2", lambda res: json.dumps(res["log"].get("roles"))),
                ("word proposals", lambda res: str(len(res.get("word_proposals") or {}))),
                ("unit proposals", lambda res: str(len(res.get("unit_proposals") or {}))),
                ("methods text found (chars)", lambda res: str(len(res.get("methods") or ""))),
                ("cells with glued citations (counted, not split)", lambda res: str(len(res.get("glued_cells") or []))),
                ("compile rounds (checked / failing)", lambda res: "; ".join(f"{x['checked']}/{x['failing']}" for x in res["log"].get("records_rounds", []))),
                ("records module compiled", lambda res: str((res["log"].get("records_module") or {}).get("ok"))),
                ("unit check of records (ok / wrong / unchecked)", lambda res: "/".join(str(sum(1 for x in res["records"] if x.get("unit_check") == v)) for v in ("ok", "wrong", "unchecked"))),
                ("claims: proved / disproved / open / other", lambda res: (lambda c: f"{c['claim proved']}/{c['claim disproved']}/{c['claim open']}/{sum(v for s, v in c.items() if not s.startswith('claim '))}")(
                    collections.Counter(i["status"] for i in res["items"] if i["kind"] == "claim")))):
    ext.append(f"| {name} | " + " | ".join(f(A["3d"][r][k]) for r in RUNS for k in PAPERS) + " |")
sp = json.loads((D / "spend.json").read_text()) if (D / "spend.json").exists() else {}
out += ext + ["", f"Definition passes and grouping (imputed $): {sp.get('pass')}; whole round: {sp.get('total')}.", ""]

# 10 lost numbers of 3d
random.seed(0)
lost = [(r, k, i) for r in RUNS for k in PAPERS for i in A["3d"][r][k]["items"] if i["kind"] == "data" and i["status"] not in KEPT and i["values"]]
out += ["### 10 numbers 3d lost (seed 0)", ""]
for r, k, i in random.sample(lost, min(10, len(lost))):
    out.append(f"- {k} {r} {i['id']} \"{i['values'][0]['text']}\": **{i['status']}**; {'; '.join(i.get('notes') or [])[:300]}\n  > {i['quote'][:300]}")
(HERE / "results3d_tables.md").write_text("\n".join(out) + "\n")
print("\n".join(out))
