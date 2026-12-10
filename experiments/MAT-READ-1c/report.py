"""MAT-READ-1c tables. Usage: python3 -I report.py > results.md"""
import json, re, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import merge
from lib import Lib
H = Path.home() / "organum-data"
ld = lambda d: {json.loads(f.read_text())["paper"]: json.loads(f.read_text()) for f in sorted(d.glob("*.json"))}
old, b1, oldre, b1re = ld(H / "mat-read-1/runs"), ld(H / "mat-read-1b/runs"), ld(H / "mat-read-1/reruns"), ld(H / "mat-read-1b/reruns")
C = H / "mat-read-1c"
srcs = sorted((json.loads(f.read_text()) for f in (C / "runs_sources").glob("*.json")), key=lambda r: r["rank"])
runs = {}
for f in sorted((C / "runs").glob("*.json")):
    r = json.loads(f.read_text()); runs.setdefault(r["paper"], {})[r["reading"]] = r
mg = json.loads((C / "merges" / "sources.json").read_text())
lib = Lib(C / "frozen", HERE.parents[1])

print("## Words per source (1c: slot words, library from scratch)\n")
print("| Rank | Source | Compiled | Repairs | Words | Types | New slot types | …in a slot that already had a type | “New because” lines | Reused words | Lookups | Cost $ |\n|---|---|---|---|---|---|---|---|---|---|---|---|")
T = Counter()
for r in srcs:
    w = r.get("report", {})
    v = dict(words=w.get("words", 0), types=w.get("types", 0), nst=len(w.get("new_slot_types", {})), tk=w.get("new_in_taken_slot", 0),
             nb=w.get("new_because", 0), re=w.get("reused_words", 0), lk=r["lookups"], rp=r["repairs"], cost=r["cost_usd"])
    T.update(v)
    print(f"| {r['rank']} | {r['source']} | {'yes' if r['compiled'] else 'NO'} | {v['rp']} | {v['words']} | {v['types']} | {v['nst']} | {v['tk']} | {v['nb']} | {v['re']} | {v['lk']} | {v['cost']:.4f} |")
print(f"| | **Total** | {sum(r['compiled'] for r in srcs)}/12 | {T['rp']} | {T['words']} | {T['types']} | {T['nst']} | {T['tk']} | {T['nb']} | {T['re']} | {T['lk']} | {T['cost']:.4f} |\n")
slotcount = Counter(s for e in lib.entries for s in (e.get("slots") or {}).values())
print("Types filling each slot in the frozen library:", dict(slotcount))
print("Types without a slot instance (support types):", sum(len(r.get("report", {}).get("types_without_slot", [])) for r in srcs), "\n")

print("## Merges (words only)\n")
print(f"{mg['groups_proposed']} groups proposed, {mg['groups_dropped']} dropped (named a type), cost ${mg['cost_usd']:.4f}.\n")
print("| Kept | Replaced | Result | The model's one-line reason |\n|---|---|---|---|")
for row in mg["merges"]:
    for x in row["replaced"]:
        print(f"| {row['kept']} | {x['member']} | {x['status']} | {row['reason']} |")
for d in mg["dropped"]:
    print(f"| (dropped) | {d.get('members')} | {d.get('why dropped', 'not two real definitions in two files')} | {d.get('reason', '')} |")
print()

def first(k): return runs[k].get(1)
print("## Papers: old library → 1b → 1c (1c = reading 1 of 2)\n")
cols = "| Rank | Paper | Records | Grounded | Grounded-altered caught | MP named / checkable / matched | Repairs | Not-fitting | Cost $ (1c: both readings) |\n|---|---|---|---|---|---|---|---|---|"
print(cols)
tot = [Counter(), Counter(), Counter()]
def row(r, two=None):
    d, g = r["datacheck"], r["grounding"]
    return dict(rec=d["records"], gr=g["grounded"], ga=g["altered_caught"], gt=g["altered_tested"], nm=d["named"], ck=d["checkable"], mt=d["matched"],
                rp=r["repairs"], nf=len(r["not_fitting"]), cost=r["cost_usd"] + (two["cost_usd"] if two else 0))
for k in sorted(old, key=lambda k: old[k]["rank"]):
    cells = []
    for i, r in enumerate((old[k], b1[k], first(k))):
        if r is None or "datacheck" not in r:
            cells.append(None); continue
        v = row(r, runs[k].get(2) if i == 2 else None); tot[i].update(v); cells.append(v)
    f = lambda key, fmt=str: " → ".join(fmt(c[key]) if c else "n/a" for c in cells)
    print(f"| {old[k]['rank']} | {k} | {f('rec')} | " + " → ".join(f"{c['gr']}/{c['rec']}" if c else "n/a" for c in cells) + " | " +
          " → ".join(f"{c['ga']}/{c['gt']}" if c else "n/a" for c in cells) + " | " +
          " → ".join(f"{c['nm']}/{c['ck']}/{c['mt']}" if c else "n/a" for c in cells) + f" | {f('rp')} | {f('nf')} | " + " → ".join(f"{c['cost']:.3f}" if c else "n/a" for c in cells) + " |")
a, b, c = tot
print(f"| | **Total** | {a['rec']} → {b['rec']} → {c['rec']} | {a['gr']}/{a['rec']} → {b['gr']}/{b['rec']} → {c['gr']}/{c['rec']} | {a['ga']}/{a['gt']} → {b['ga']}/{b['gt']} → {c['ga']}/{c['gt']} | {a['nm']}/{a['ck']}/{a['mt']} → {b['nm']}/{b['ck']}/{b['mt']} → {c['nm']}/{c['ck']}/{c['mt']} | {a['rp']} → {b['rp']} → {c['rp']} | {a['nf']} → {b['nf']} → {c['nf']} | {a['cost']:.3f} → {b['cost']:.3f} → {c['cost']:.3f} |\n")
comp = lambda rs: sum(r["compiled"] for r in rs)
print(f"Compiled: old {comp(old.values())}/20, 1b {comp(b1.values())}/20, 1c reading 1 {comp(first(k) for k in runs if first(k))}/20, reading 2 {comp(runs[k][2] for k in runs if 2 in runs[k])}/20. "
      f"Without repair: old {sum(r['repairs']==0 for r in old.values())}, 1b {sum(r['repairs']==0 for r in b1.values())}, 1c reading 1 {sum(first(k)['repairs']==0 for k in runs if first(k))} (reading 2: {sum(runs[k][2]['repairs']==0 for k in runs if 2 in runs[k])}).\n")

print("## Do records use library words? (1c, both readings)\n")
print("| Paper | Reading | Records | Library subject | Library conditions | Both | Conditions empty (PUnit) | Own types defined | Imports |\n|---|---|---|---|---|---|---|---|---|")
S = Counter()
for k in sorted(runs, key=lambda k: runs[k][1]["rank"] if 1 in runs[k] else 99):
    for n, r in sorted(runs[k].items()):
        s = r.get("slots")
        if not s:
            print(f"| {k} | {n} | did not compile | | | | | | |"); continue
        S.update({x: s[x] for x in ("records", "library_subject", "library_conditions", "both", "conditions_empty")}); S["own"] += len(r["own_types"])
        print(f"| {k} | {n} | {s['records']} | {s['library_subject']} | {s['library_conditions']} | {s['both']} | {s['conditions_empty']} | {len(r['own_types'])} | {len(r['imports'])} |")
n = S["records"] or 1
print(f"| | **Total** | {S['records']} | {S['library_subject']} ({S['library_subject']/n:.0%}) | {S['library_conditions']} ({S['library_conditions']/n:.0%}) | {S['both']} ({S['both']/n:.0%}) | {S['conditions_empty']} | {S['own']} | |\n")

print("## Consistency between the two readings (1c)\n")
def recs(r): return r.get("records") or []
def key(o): return (o["mant"], o["exp"], o["v"])
def consist(A, B):
    used, pairs = set(), []
    for a in A:
        best = None
        for j, b in enumerate(B):
            if j in used or key(a) != key(b): continue
            sc = (a["subject"] == b["subject"]) * 2 + (a["conditions"] == b["conditions"])
            if best is None or sc > best[0]: best = (sc, j)
        if best: used.add(best[1]); pairs.append((a, B[best[1]]))
    u = len(A) + len(B) - len(pairs)
    return {"A": len(A), "B": len(B), "value": len(pairs), "subject": sum(a["subject"] == b["subject"] for a, b in pairs),
            "conditions": sum(a["conditions"] == b["conditions"] for a, b in pairs),
            "all": sum(a["subject"] == b["subject"] and a["conditions"] == b["conditions"] for a, b in pairs), "union": u}
print("| Paper | Records 1 / 2 | Same value (of union) | …same subject | …same conditions | …all three (of union) | Old: same value / 1b: same value (5 reruns) |\n|---|---|---|---|---|---|---|")
Tt = Counter()
def val_only(a, b):
    A, B = Counter(map(key, recs(a))), Counter(map(key, recs(b))); u = sum((A | B).values()) or 1
    return f"{sum((A & B).values()) / u:.0%}"
for k in sorted(runs, key=lambda k: runs[k][1]["rank"] if 1 in runs[k] else 99):
    if 1 not in runs[k] or 2 not in runs[k] or not runs[k][1]["compiled"] or not runs[k][2]["compiled"]:
        print(f"| {k} | a reading did not compile | | | | | |"); continue
    c = consist(recs(runs[k][1]), recs(runs[k][2])); Tt.update(c)
    u = c["union"] or 1; v = c["value"] or 1
    prev = f"{val_only(old[k], oldre[k])} / {val_only(b1[k], b1re[k])}" if k in oldre and k in b1re else ""
    print(f"| {k} | {c['A']} / {c['B']} | {c['value']} ({c['value']/u:.0%}) | {c['subject']} ({c['subject']/v:.0%}) | {c['conditions']} ({c['conditions']/v:.0%}) | {c['all']} ({c['all']/u:.0%}) | {prev} |")
u, v = Tt["union"] or 1, Tt["value"] or 1
print(f"| **Total** | {Tt['A']} / {Tt['B']} | {Tt['value']} ({Tt['value']/u:.0%}) | {Tt['subject']} ({Tt['subject']/v:.0%}) | {Tt['conditions']} ({Tt['conditions']/v:.0%}) | {Tt['all']} ({Tt['all']/u:.0%}) | |\n")

print("## Cost and tokens\n")
tk = Counter()
allp = [r for k in runs for r in runs[k].values()]
for r in srcs + allp: tk.update(r["tokens"])
tk.update(mg["tokens"])
cs, cp, cm = sum(r["cost_usd"] for r in srcs), sum(r["cost_usd"] for r in allp), mg["cost_usd"]
print(f"Sources ${cs:.3f}; merge ${cm:.3f}; papers (40 readings) ${cp:.3f}; total ${cs+cp+cm:.3f}. Tokens: {dict(tk)}")
print(f"Index: {allp[0]['index_lines'] if allp else 0} lines for the frozen library. Lookups by papers: {sum(r['lookups'] for r in allp)}.")

print("\n## Gaps the sources leave (from the papers' own Not-fitting lines)\n")
by = {}
for e in lib.entries:
    for t, s in (e.get("slots") or {}).items():
        by.setdefault(s, []).append(t)
for s in ("subject", "property", "conditions", "method"):
    print(f"- {s}: {len(by.get(s, []))} types: " + ", ".join(by.get(s, [])[:14]) + (" …" if len(by.get(s, [])) > 14 else ""))
cnt = Counter()
for r in allp:
    for n in r["not_fitting"]:
        for w in ("subject", "property", "conditions", "method"):
            if re.search(w, n, re.I): cnt[w] += 1
print(f"\nNot-fitting lines naming a slot (both readings): {dict(cnt)}; lines in total: {sum(len(r['not_fitting']) for r in allp)}.")
print("Records written in 40 readings:", sum(len(r.get('records') or []) for r in allp), "; readings that wrote none:", sum(not (r.get('records') or []) for r in allp if r['compiled']), "of", sum(r['compiled'] for r in allp), "compiled.")
