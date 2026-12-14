"""MAT-READ-5b's numbers from answers5b.json and the per-run token files: arms x slots, A0's two halves, calls and imputed $."""
import json
from pathlib import Path

from score5a import score
from words5a import SLOTS

HERE = Path(__file__).resolve().parent
OUT = Path.home() / "organum-data" / "mat-read-5" / "5b"
BENCH = json.loads((HERE / "bench5a.json").read_text())
ANSWERS = json.loads((HERE / "answers5b.json").read_text())

print("| arm | " + " | ".join(SLOTS) + " | calls | $ |")
print("|---|" + "---|" * (len(SLOTS) + 2))
for arm, samples in ANSWERS.items():
    s = score(BENCH, samples)
    runs = [json.loads(p.read_text()) for p in sorted(OUT.glob(f"{arm}_*.json"))]
    calls = sum(v["calls"] for r in runs for v in r["tokens"].values())
    print(f"| {arm} | " + " | ".join("{acceptable:.0%} / {agreement:.0%} / {none:.0%}".format(**s[q]) for q in SLOTS)
          + f" | {calls} | {sum(r['usd'] for r in runs):.2f} |")
print("missing answers:", {a: {q: score(BENCH, s)[q]["missing"] for q in SLOTS} for a, s in ANSWERS.items()})

# two halves of 30 numbers, alternating within each stratum
seen, halves = {}, ([], [])
for n in BENCH["numbers"]:
    i = seen[n["stratum"]] = seen.get(n["stratum"], -1) + 1
    halves[i % 2].append(n)
one, two = (score(dict(BENCH, numbers=h), ANSWERS["A0"]) for h in halves)
print("\nA0 halves (n =", len(halves[0]), "and", len(halves[1]), ")")
for q in SLOTS:
    for m in ("acceptable", "agreement", "none"):
        print(f"  {q} {m}: {one[q][m]:.0%} vs {two[q][m]:.0%}" + ("   > 10 points" if abs(one[q][m] - two[q][m]) > 0.10 else ""))

for stratum in ("band-gap table", "other tables", "prose"):
    print("\n" + stratum)
    for arm, samples in ANSWERS.items():
        s = score(BENCH, samples, stratum=stratum)
        print(f"  {arm}: " + " | ".join("{acceptable:.0%} / {agreement:.0%} / {none:.0%}".format(**s[q]) for q in SLOTS))
