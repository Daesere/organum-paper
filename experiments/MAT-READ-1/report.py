"""MAT-READ-1: tables from ~/organum-data/mat-read-1/runs and reruns. Usage: python3 -I report.py > results.md"""
import json, re
from collections import Counter
from pathlib import Path
DATA = Path.home() / "organum-data" / "mat-read-1"
runs = sorted((json.loads(f.read_text()) for f in (DATA / "runs").glob("*.json")), key=lambda r: r["rank"])
reruns = {json.loads(f.read_text())["paper"]: json.loads(f.read_text()) for f in (DATA / "reruns").glob("*.json")}
T = lambda r: r["tokens"]
print("| Rank | Paper | Layer | Records | Grounded | Grounded altered caught | MP named | MP checkable | MP matched | MP altered caught | Repairs | Trunc. | Source-check fails | Not-fitting | Cost $ |")
print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
tot = Counter()
for r in runs:
    d, g = r["datacheck"], r["grounding"]
    row = dict(rec=d["records"], gr=g["grounded"], ga=g["altered_caught"], gt=g["altered_tested"], nm=d["named"], ck=d["checkable"],
               mt=d["matched"], ac=d["altered_caught"], at=d["altered_tested"], rp=r["repairs"], tr=r["truncations"],
               sf=len(r["source_failures"]), nf=len(r["not_fitting"]), cost=r["cost_usd"])
    tot.update(row)
    print(f"| {r['rank']} | {r['paper']} | {r['layer']} | {row['rec']} | {row['gr']}/{row['rec']} | {row['ga']}/{row['gt']} | {row['nm']} | {row['ck']} | {row['mt']}/{row['ck']} | {row['ac']}/{row['at']} | {row['rp']} | {row['tr']} | {row['sf']} | {row['nf']} | {row['cost']:.4f} |")
t = tot
print(f"| | **Total** | | {t['rec']} | {t['gr']}/{t['rec']} | {t['ga']}/{t['gt']} | {t['nm']} | {t['ck']} | {t['mt']}/{t['ck']} | {t['ac']}/{t['at']} | {t['rp']} | {t['tr']} | {t['sf']} | {t['nf']} | {t['cost']:.4f} |")
print()
tk = Counter()
for r in list(runs) + list(reruns.values()):
    tk.update(T(r))
print("Tokens (main + reruns):", dict(tk), f"; main cost ${sum(r['cost_usd'] for r in runs):.4f}, reruns ${sum(r['cost_usd'] for r in reruns.values()):.4f}")
print("Compiled:", sum(r["compiled"] for r in runs), "of", len(runs), "; no repair:", sum(r["repairs"] == 0 for r in runs), "; papers with 0 records:", sum(not r["datacheck"]["records"] for r in runs))
print("Source failures:", [(r["paper"], r["source_failures"]) for r in runs if r["source_failures"]])
print()

def norm(o):
    f = re.sub(r"\b[A-Za-z0-9_]+\.(?=[A-Za-z])", "", o["feat"]); f = re.sub(r"\s+", " ", f)
    return (f, o["mant"], o["exp"], o["v"])
print("| Paper | Records run 1 | Records run 2 | Same (conditions, unit, value) | Same (unit, value) | Same grounded | Repairs 1/2 |")
print("|---|---|---|---|---|---|---|")
for k, b in reruns.items():
    a = next(r for r in runs if r["paper"] == k)
    A, B = Counter(map(norm, a["records"] or [])), Counter(map(norm, b["records"] or []))
    A2, B2 = Counter((x[1], x[2], x[3]) for x in A.elements()), Counter((x[1], x[2], x[3]) for x in B.elements())
    s1, s2 = sum((A & B).values()), sum((A2 & B2).values())
    u = sum((A | B).values()) or 1; u2 = sum((A2 | B2).values()) or 1
    print(f"| {k} | {sum(A.values())} | {sum(B.values())} | {s1} ({s1/u:.0%} of union) | {s2} ({s2/u2:.0%} of union) | {a['grounding']['grounded']}/{a['grounding']['records']} vs {b['grounding']['grounded']}/{b['grounding']['records']} | {a['repairs']}/{b['repairs']} |")
