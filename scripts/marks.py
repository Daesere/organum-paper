"""Checks the paper's Lean marks against the build.

Every \\lm{S}{name} in paper/ must name a declaration of Lewis2026.lean, PaperClaims.lean,
PaperLogic.lean, Organum.Core or the Results modules in Decls.lean. Marks P (proved), C (a count that Lean
works out from saved results) and A (arithmetic on cited values) must name theorems, C only theorems of
Results, and D (definition) must name definitions. Every theorem must use no
axiom beyond Lean's three.

  lake build && lake env lean --run scripts/Decls.lean > decls.txt
  python3 scripts/marks.py decls.txt
"""
import glob, re, sys

ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
WANT = {"P": "theorem", "A": "theorem", "C": "theorem", "D": "def"}

decls = {}
bad = []
for line in open(sys.argv[1]):
    name, kind, axs = (line.rstrip("\n").split(" ") + [""])[:3]
    decls.setdefault(name.split(".")[-1], []).append((name, kind))
    extra = set(filter(None, axs.split(","))) - ALLOWED
    if extra: bad.append(f"{name}: axioms {sorted(extra)}")

marks = set()
for tex in glob.glob("paper/**/*.tex", recursive=True):
    for s, n in re.findall(r"\\lm\{([A-Z])\}\{([^}]*)\}", open(tex, encoding="utf-8").read()):
        marks.add((s, n.replace("\\_", "_"), tex))
for s, n, tex in sorted(marks):
    found = decls.get(n.split(".")[-1], [])
    if not found: bad.append(f"{tex}: [{s}: {n}] names no declaration")
    elif s in WANT and all(k != WANT[s] for _, k in found):
        bad.append(f"{tex}: [{s}: {n}] is not a {WANT[s]}")
    elif s in "PC" and all((".Results." in full) != (s == "C") for full, _ in found):
        bad.append(f"{tex}: [{s}: {n}]: C is for theorems of Results, P for the others")
    elif s not in WANT and s not in "TL": bad.append(f"{tex}: unknown status {s}")

print("\n".join(bad) or f"{len({(s, n) for s, n, _ in marks})} marks resolve")
sys.exit(1 if bad else 0)
