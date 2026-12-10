"""MAT-READ-1b tables. Usage: python3 -I report.py > results.md"""
import json, re, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import merge
from lib import Lib
N = Path.home() / "organum-data" / "mat-read-1b"; O = Path.home() / "organum-data" / "mat-read-1"
ld = lambda d: {json.loads(f.read_text())["paper"]: json.loads(f.read_text()) for f in sorted(d.glob("*.json"))}
old, new, oldre, newre = ld(O / "runs"), ld(N / "runs"), ld(O / "reruns"), ld(N / "reruns")
srcs = sorted((json.loads(f.read_text()) for f in (N / "runs_sources").glob("*.json")), key=lambda r: r["rank"])
mg = {s: json.loads((N / "merges" / f"{s}.json").read_text()) for s in ("sources", "layer1", "layer2")}
cov = json.loads((N / "coverage.json").read_text())
lib = Lib(N / "lib", HERE.parents[1])

print("## Defining sources (words only)\n")
print("| Rank | Source | Compiled | Repairs | Declarations | Not-fitting | Cost $ |\n|---|---|---|---|---|---|---|")
for r in srcs:
    print(f"| {r['rank']} | {r['source']} | {'yes' if r['compiled'] else 'NO'} | {r['repairs']} | {len(r['declarations'])} | {len(r['not_fitting'])} | {r['cost_usd']:.4f} |")
print(f"| | **Total** | {sum(r['compiled'] for r in srcs)}/12 | {sum(r['repairs'] for r in srcs)} | {sum(len(r['declarations']) for r in srcs)} | {sum(len(r['not_fitting']) for r in srcs)} | {sum(r['cost_usd'] for r in srcs):.4f} |\n")

print("## Merges\n")
for st, m in mg.items():
    ok = sum(x["status"] == "merged" for row in m["merges"] for x in row["replaced"])
    tot = sum(len(row["replaced"]) for row in m["merges"])
    print(f"**After {st}:** {m['groups_proposed']} groups proposed ({m['groups_dropped_invalid']} dropped as naming no real definition in two files), {ok} of {tot} replaced definitions merged, cost ${m['cost_usd']:.4f}.\n")
    print("| Concept (the model's words) | Kept (earliest file) | Replaced | Result |\n|---|---|---|---|")
    for row in m["merges"]:
        for x in row["replaced"]:
            print(f"| {row['concept']} | {row['kept']} | {x['member']} | {x['status']} |")
    print()

print("## Papers: old library (MAT-READ-1) → new library (MAT-READ-1b)\n")
print("| Rank | Paper | Records | Grounded | Grounded-altered caught | MP named | MP checkable | MP matched | Repairs | Not-fitting | Cost $ |\n|---|---|---|---|---|---|---|---|---|---|---|")
T = [Counter(), Counter()]
for k in sorted(old, key=lambda k: old[k]["rank"]):
    cells = []
    for i, r in enumerate((old[k], new[k])):
        d, g = r["datacheck"], r["grounding"]
        v = dict(rec=d["records"], gr=g["grounded"], ga=g["altered_caught"], gt=g["altered_tested"], nm=d["named"], ck=d["checkable"],
                 mt=d["matched"], rp=r["repairs"], nf=len(r["not_fitting"]), cost=r["cost_usd"])
        T[i].update(v); cells.append(v)
    a, b = cells
    print(f"| {old[k]['rank']} | {k} | {a['rec']} → {b['rec']} | {a['gr']}/{a['rec']} → {b['gr']}/{b['rec']} | {a['ga']}/{a['gt']} → {b['ga']}/{b['gt']} | {a['nm']} → {b['nm']} | {a['ck']} → {b['ck']} | {a['mt']} → {b['mt']} | {a['rp']} → {b['rp']} | {a['nf']} → {b['nf']} | {a['cost']:.4f} → {b['cost']:.4f} |")
a, b = T
print(f"| | **Total** | {a['rec']} → {b['rec']} | {a['gr']}/{a['rec']} → {b['gr']}/{b['rec']} | {a['ga']}/{a['gt']} → {b['ga']}/{b['gt']} | {a['nm']} → {b['nm']} | {a['ck']} → {b['ck']} | {a['mt']} → {b['mt']} | {a['rp']} → {b['rp']} | {a['nf']} → {b['nf']} | {a['cost']:.4f} → {b['cost']:.4f} |\n")
print("Compiled:", sum(r["compiled"] for r in new.values()), "of 20 (old 20 of 20); no repair:", sum(r["repairs"] == 0 for r in new.values()), "(old", sum(r["repairs"] == 0 for r in old.values()), ")")
print("Source-check failures:", sum(len(r["source_failures"]) for r in new.values()), "(old", sum(len(r["source_failures"]) for r in old.values()), ")")
print("Input tokens per paper call, mean: library chars", round(sum(r["library_chars"] for r in new.values()) / 20), "(old", round(sum(r["library_chars"] for r in old.values()) / 20), ")\n")

print("## Reruns (5 papers), new library\n")
def norm(o):
    f = re.sub(r"\b[A-Za-z0-9_]+\.(?=[A-Za-z])", "", o["feat"]); f = re.sub(r"\s+", " ", f)
    return (f, o["mant"], o["exp"], o["v"])
print("| Paper | Records run 1 / run 2 | Same (conditions, unit, value) | Same (unit, value) | Old library: records / same(c,u,v) / same(u,v) |\n|---|---|---|---|---|")
def cons(a, b):
    A, B = Counter(map(norm, a["records"] or [])), Counter(map(norm, b["records"] or []))
    A2, B2 = Counter((x[1], x[2], x[3]) for x in A.elements()), Counter((x[1], x[2], x[3]) for x in B.elements())
    u, u2 = sum((A | B).values()) or 1, sum((A2 | B2).values()) or 1
    s, s2 = sum((A & B).values()), sum((A2 & B2).values())
    return sum(A.values()), sum(B.values()), f"{s} ({s/u:.0%})", f"{s2} ({s2/u2:.0%})"
for k in newre:
    n = cons(new[k], newre[k]); o = cons(old[k], oldre[k])
    print(f"| {k} | {n[0]} / {n[1]} | {n[2]} | {n[3]} | {o[0]} / {o[1]} / {o[2]} / {o[3]} |")
print()

print("## Does the library get used?\n")
imp = {k: Counter(i[:1] for i in re.findall(r"^import Reading\.(\w+)", lib.text("P" + k.replace(".", "_")), re.M)) if ("P" + k.replace(".", "_")) in lib.modules() else None for k in new}
n_imp = sum(1 for k, v in imp.items() if v)
print(f"Papers whose merged file imports an earlier reading file: {n_imp} of 20 (none did before the merges: the instruction does not say the files can be imported).")
print("Remaining duplicate-looking top-level names across files:", {n: c for n, c in Counter(d.split('.')[-1] for m in lib.modules() for d, k in merge.decls(lib.text(m)) if k in ('structure', 'inductive')).items() if c >= 3 and n in ('Material', 'Conditions', 'Functional', 'CrystalStructure', 'Site', 'Calculation', 'SpinTreatment')})
print("\n## Coverage of the seven topics by the sources (model's reading of the merged files, names checked to exist)\n")
for t, v in cov["coverage"].items():
    print(f"- {t}: {len(v)} definitions" + (" **GAP**" if not v else ""), f"(not found: {cov['names_not_found'][t]})" if cov["names_not_found"][t] else "")
print("\n## Cost and tokens\n")
tk = Counter()
for r in list(srcs) + list(new.values()) + list(newre.values()):
    tk.update(r["tokens"])
for s in mg.values():
    tk.update(s["tokens"])
tk.update(cov["tokens"])
cost = sum(r["cost_usd"] for r in srcs) + sum(r["cost_usd"] for r in new.values()) + sum(r["cost_usd"] for r in newre.values()) + sum(s["cost_usd"] for s in mg.values()) + cov["cost_usd"]
print(f"Sources ${sum(r['cost_usd'] for r in srcs):.3f}; merges ${sum(s['cost_usd'] for s in mg.values()):.3f} (sources, layer 1, layer 2) plus one empty first attempt $0.014 and a repeated coverage call; papers ${sum(r['cost_usd'] for r in new.values()):.3f}; reruns ${sum(r['cost_usd'] for r in newre.values()):.3f}; coverage ${cov['cost_usd']:.3f}.")
print(f"Total imputed ${cost:.3f}. Tokens: {dict(tk)}")
