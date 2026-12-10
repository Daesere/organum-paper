"""MAT-READ-1d tables. Usage: python3 -I report.py > results.md"""
import json, re, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from lib import Lib
H = Path.home() / "organum-data"
ld = lambda d: {json.loads(f.read_text())["paper"]: json.loads(f.read_text()) for f in sorted(d.glob("*.json"))}
def ld2(d):
    o = {}
    for f in sorted(d.glob("*.json")):
        r = json.loads(f.read_text()); o.setdefault(r["paper"], {})[r["reading"]] = r
    return o
old, b1, oldre, b1re = ld(H / "mat-read-1/runs"), ld(H / "mat-read-1b/runs"), ld(H / "mat-read-1/reruns"), ld(H / "mat-read-1b/reruns")
c1 = ld2(H / "mat-read-1c/runs")
D = H / "mat-read-1d"
lay, runs = ld(D / "runs_layers"), ld2(D / "runs")
mgs = [json.loads((D / "merges" / f"layer{L}.json").read_text()) for L in (1, 2)]
lib = Lib(D / "frozen", HERE.parents[1])
keys = sorted(old, key=lambda k: old[k]["rank"])

print("## Words each paper added (reading while the library grew, in layer order)\n")
print("| Rank | Layer | Paper | Compiled | Repairs | New words | …types | …defs | …with “New because” | Reused words | Lookups | Records | Cost $ |\n|---|---|---|---|---|---|---|---|---|---|---|---|---|")
W = Counter()
for k in keys:
    r = lay[k]; w = r.get("words", {})
    v = dict(nw=w.get("new_words", 0), nt=w.get("new_types", 0), nd=w.get("new_defs", 0), nb=w.get("new_with_reason", 0), ru=w.get("reused_words", 0),
             lk=r["lookups"], rp=r["repairs"], rec=len(r.get("records") or []), cost=r["cost_usd"])
    W.update(v)
    print(f"| {r['rank']} | {r['layer']} | {k} | {'yes' if r['compiled'] else 'NO'} | {v['rp']} | {v['nw']} | {v['nt']} | {v['nd']} | {v['nb']} | {v['ru']} | {v['lk']} | {v['rec']} | {v['cost']:.4f} |")
print(f"| | | **Total** | {sum(r['compiled'] for r in lay.values())}/20 | {W['rp']} | {W['nw']} | {W['nt']} | {W['nd']} | {W['nb']} | {W['ru']} | {W['lk']} | {W['rec']} | {W['cost']:.4f} |\n")
print("New types by slot they fill (all papers):", dict(Counter(s for r in lay.values() for s in r.get("words", {}).get("slot_types", {}).values())),
      "; types with no slot instance:", sum(len(r.get("words", {}).get("types_without_slot", [])) for r in lay.values()), "\n")
print("### “New because” lines (new types, as written by the papers)\n")
for k in keys:
    for n, t in lay[k].get("words", {}).get("reasons", {}).items():
        print(f"- {k} `{n}`: {t}")
print()

print("## Merges after each layer (words only)\n")
for L, mg in zip((1, 2), mgs):
    print(f"After layer {L}: {mg['groups_proposed']} groups proposed, {mg['groups_dropped']} dropped, cost ${mg['cost_usd']:.4f}.\n")
    print("| Kept | Replaced | Result | The model's one-line reason |\n|---|---|---|---|")
    for row in mg["merges"]:
        for x in row["replaced"]:
            print(f"| {row['kept']} | {x['member']} | {x['status']} | {row['reason']} |")
    for d in mg["dropped"]:
        print(f"| (dropped) | {d.get('members')} | {d.get('why dropped', 'not two real definitions in two files')} | {d.get('reason', '')} |")
    print()
sl = Counter(s for e in lib.entries for s in (e.get("slots") or {}).values())
print("Types filling each slot in the frozen library (12 sources + 20 papers):", dict(sl), "; files:", len(lib.entries), "\n")

first = lambda k, d=runs: d.get(k, {}).get(1)
print("## Papers: old → 1b → 1c → 1d (1c, 1d = reading 1 of 2 on the frozen library)\n")
print("| Rank | Paper | Records | Grounded | Altered caught | MP named / checkable / matched | Repairs | Not-fitting | Cost $ (1c, 1d: both readings) |\n|---|---|---|---|---|---|---|---|---|")
tot = [Counter() for _ in range(4)]
def J(cells, *ks):
    f = lambda c: "/".join(f"{c[k]:.3f}" if k == "cost" else str(c[k]) for k in ks)
    return " → ".join(f(c) if c else "n/a" for c in cells)
def row(r, two=None):
    d, g = r["datacheck"], r["grounding"]
    return dict(rec=d["records"], gr=g["grounded"], ga=g["altered_caught"], gt=g["altered_tested"], nm=d["named"], ck=d["checkable"], mt=d["matched"],
                rp=r["repairs"], nf=len(r["not_fitting"]), cost=r["cost_usd"] + (two["cost_usd"] if two else 0))
for k in keys:
    cells = []
    for i, (r, two) in enumerate(((old[k], None), (b1[k], None), (c1[k].get(1), c1[k].get(2)), (runs[k].get(1), runs[k].get(2)))):
        if r is None or "datacheck" not in r:
            cells.append(None); continue
        v = row(r, two); tot[i].update(v); cells.append(v)
    print(f"| {old[k]['rank']} | {k} | {J(cells, 'rec')} | {J(cells, 'gr')} | {J(cells, 'ga', 'gt')} | {J(cells, 'nm', 'ck', 'mt')} | {J(cells, 'rp')} | {J(cells, 'nf')} | {J(cells, 'cost')} |")
print(f"| | **Total** | {J(tot, 'rec')} | {J(tot, 'gr', 'rec')} | {J(tot, 'ga', 'gt')} | {J(tot, 'nm', 'ck', 'mt')} | {J(tot, 'rp')} | {J(tot, 'nf')} | {J(tot, 'cost')} |\n")
comp = lambda it: sum(r["compiled"] for r in it)
print(f"Compiled: old {comp(old.values())}/20, 1b {comp(b1.values())}/20, 1c {comp(v[1] for v in c1.values())}/20 (reading 2: {comp(v[2] for v in c1.values())}), "
      f"1d {comp(v[1] for v in runs.values())}/20 (reading 2: {comp(v[2] for v in runs.values())}). Without repair: old {sum(r['repairs']==0 for r in old.values())}, "
      f"1b {sum(r['repairs']==0 for r in b1.values())}, 1c {sum(v[1]['repairs']==0 for v in c1.values())}, 1d {sum(v[1]['repairs']==0 for v in runs.values())} (reading 2: {sum(v[2]['repairs']==0 for v in runs.values())}).\n")

def uses(title, R, readings=(1, 2)):
    print(f"## Do records use library words? ({title})\n")
    print("| Paper | Reading | Records | Library subject | Library conditions | Both | Conditions empty (PUnit) | Own types | Imports |\n|---|---|---|---|---|---|---|---|---|")
    S = Counter()
    for k in keys:
        for n in readings:
            r = R.get(k, {}).get(n) if isinstance(R.get(k), dict) and n in R.get(k, {}) else None
            if r is None: continue
            s = r.get("slots")
            if not s:
                print(f"| {k} | {n} | did not compile | | | | | | |"); continue
            S.update({x: s[x] for x in ("records", "library_subject", "library_conditions", "both", "conditions_empty")}); S["own"] += len(r["own_types"])
            print(f"| {k} | {n} | {s['records']} | {s['library_subject']} | {s['library_conditions']} | {s['both']} | {s['conditions_empty']} | {len(r['own_types'])} | {len(r.get('imports') or r.get('words', {}).get('imports', []))} |")
    n = S["records"] or 1
    print(f"| | **Total** | {S['records']} | {S['library_subject']} ({S['library_subject']/n:.0%}) | {S['library_conditions']} ({S['library_conditions']/n:.0%}) | {S['both']} ({S['both']/n:.0%}) | {S['conditions_empty']} | {S['own']} | |\n")
uses("1d, frozen library, both readings", runs)
lay2 = {k: {1: r} for k, r in lay.items()}
uses("1d, while the library grew: share is against the library as it then stood", lay2, (1,))

def recs(r): return r.get("records") or []
def key(o): return (o["mant"], o["exp"], o["v"])
def consist(A, B):
    used, pairs = set(), []
    for a in A:
        best = None
        for j_, b in enumerate(B):
            if j_ in used or key(a) != key(b): continue
            sc = (a["subject"] == b["subject"]) * 2 + (a["conditions"] == b["conditions"])
            if best is None or sc > best[0]: best = (sc, j_)
        if best: used.add(best[1]); pairs.append((a, B[best[1]]))
    return {"A": len(A), "B": len(B), "value": len(pairs), "subject": sum(a["subject"] == b["subject"] for a, b in pairs),
            "conditions": sum(a["conditions"] == b["conditions"] for a, b in pairs),
            "all": sum(a["subject"] == b["subject"] and a["conditions"] == b["conditions"] for a, b in pairs), "union": len(A) + len(B) - len(pairs)}
def val_only(a, b):
    A, B = Counter(map(key, recs(a))), Counter(map(key, recs(b))); u = sum((A | B).values())
    return f"{sum((A & B).values()) / u:.0%}" if u else "n/a"
print("## Consistency between the two readings (1d, frozen library)\n")
print("| Paper | Records 1 / 2 | Same value (of union) | …same subject | …same conditions | …all three (of union) | Same value: old / 1b (5 reruns) |\n|---|---|---|---|---|---|---|")
Tt = Counter()
for k in keys:
    a, b = runs[k].get(1), runs[k].get(2)
    if not a or not b or not a["compiled"] or not b["compiled"]:
        print(f"| {k} | a reading did not compile | | | | | |"); continue
    c = consist(recs(a), recs(b)); Tt.update(c)
    u, v = c["union"] or 1, c["value"] or 1
    prev = f"{val_only(old[k], oldre[k])} / {val_only(b1[k], b1re[k])}" if k in oldre and k in b1re else ""
    print(f"| {k} | {c['A']} / {c['B']} | {c['value']} ({c['value']/u:.0%}) | {c['subject']} ({c['subject']/v:.0%}) | {c['conditions']} ({c['conditions']/v:.0%}) | {c['all']} ({c['all']/u:.0%}) | {prev} |")
u, v = Tt["union"] or 1, Tt["value"] or 1
print(f"| **Total** | {Tt['A']} / {Tt['B']} | {Tt['value']} ({Tt['value']/u:.0%}) | {Tt['subject']} ({Tt['subject']/v:.0%}) | {Tt['conditions']} ({Tt['conditions']/v:.0%}) | {Tt['all']} ({Tt['all']/u:.0%}) | |")
for nm, O, R in (("old", old, oldre), ("1b", b1, b1re)):
    ks = [k for k in R if k in O]; A = Counter(); B = Counter()
    for k in ks:
        A.update(Counter(map(key, recs(O[k])))); B.update(Counter(map(key, recs(R[k]))))
    print(f"\nPooled same-value share on the 5 rerun papers, {nm}: {sum((A&B).values())}/{sum((A|B).values())}")
ks5 = [k for k in oldre if k in runs]
Tf = Counter()
for k in ks5:
    if runs[k].get(1) and runs[k].get(2): Tf.update(consist(recs(runs[k][1]), recs(runs[k][2])))
print(f"Same five papers, 1d: {Tf['value']}/{Tf['union']}\n")

print("## Cost and tokens\n")
tk = Counter()
allp = [r for v in runs.values() for r in v.values()]
for r in list(lay.values()) + allp: tk.update(r["tokens"])
for m in mgs: tk.update(m["tokens"])
cl, cp, cm = sum(r["cost_usd"] for r in lay.values()), sum(r["cost_usd"] for r in allp), sum(m["cost_usd"] for m in mgs)
print(f"Layer readings ${cl:.3f}; merges ${cm:.3f}; frozen readings (40) ${cp:.3f}; total ${cl+cp+cm:.3f} (1d only; the 12 sources are the 1c library, ${0.248+0.011:.3f} in 1c). Tokens: {dict(tk)}")
print(f"Lookups: layers {sum(r['lookups'] for r in lay.values())}, frozen readings {sum(r['lookups'] for r in allp)}. Records written in 40 frozen readings: {sum(len(recs(r)) for r in allp)}; "
      f"readings with none: {sum(not recs(r) for r in allp if r['compiled'])} of {comp(allp)} compiled.")
print(f"Not-fitting lines in the frozen readings: {sum(len(r['not_fitting']) for r in allp)}; source-check failures: {sum(len(r['source_failures'] or []) for r in allp)}.")
