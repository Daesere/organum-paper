"""MAT-READ-3k step 2 (code only): the 3g-shared numbers where the reads take FundamentalGap or KohnShamGap against W3c.BandGap, with
each read's "what" and the words' index lines as P2D showed them. Writes step2_3k.md."""
import collections
import itertools
import json
import re
import shutil
import tempfile
from pathlib import Path

import report3f as f  # also puts the harness on sys.path
from organum_harness import libindex

H = Path.home() / "organum-data" / "mat-read-3"
K = "2104.10991"
HERE = Path(__file__).resolve().parent
res = {r: json.loads((H / "3g-shared" / f"read_{r}" / f"{K}.json").read_text()) for r in ("r1", "r2")}
items = {r: {i["id"]: i for i in res[r]["items"]} for r in res}
a, b = f.kept(res["r1"]), f.kept(res["r2"])
rows = []
for key in sorted(set(a) & set(b)):
    if f.measure(a[key]) == f.measure(b[key]):
        continue
    x, y = min(itertools.product(a[key], b[key]), key=lambda p: len(f.differing(*p)))
    p1, p2 = x["types"]["P"], y["types"]["P"]
    if p1 in ("Capelle2006.FundamentalGap", "Capelle2006.KohnShamGap") and p2 == "W3c.BandGap":
        rows.append((p1, x["number"], items["r1"][x["item"]], items["r2"][y["item"]]))

tmp = Path(tempfile.mkdtemp())
W = libindex.Work(f.FROZEN, tmp)
lib = H / "3e" / "layer_work" / "Reading"
gap = next(p for p in sorted(lib.glob("W3c*.lean")) if re.search(r"^structure BandGap\b", p.read_text(), re.M))
shutil.copy(gap, W.work / "Reading" / gap.name)
W.own = [gap.stem]
WORDS = ("Capelle2006.FundamentalGap", "Capelle2006.KohnShamGap", "W3c.BandGap", "Hasnip2014.bandGap", "Hasnip2014.kohnShamBandGap")
lines = {w: line for line in W.index_lines().splitlines() for w in WORDS if line.split(" | ")[1] == w}
shutil.rmtree(tmp)

flat = lambda s: " ".join(re.findall(r"[a-z0-9]+", s.lower()))
kind = lambda s: "Kohn-Sham" if re.search(r"kohn", s, re.I) else "fundamental" if re.search(r"fundamental", s, re.I) else \
    "band gap" if re.search(r"band[ -]?gap", s, re.I) else "other"
count = collections.Counter()
for p1, _, i, j in rows:
    count[(p1, "identical" if i["what"] == j["what"] else "same words, punctuation or case apart" if flat(i["what"]) == flat(j["what"]) else "different")] += 1
kinds = collections.Counter((p1, kind(i["what"]), kind(j["what"])) for p1, _, i, j in rows)

out = ["# MAT-READ-3k step 2: the gap disagreements of 3g-shared, paper " + K, "",
       f"{len(rows)} numbers ({dict(collections.Counter(p for p, *_ in rows))}); r2 writes `W3c.BandGap` in all of them.", "",
       "## The words' index lines, as P2D showed them", "", "```"] + [lines[w] for w in WORDS] + ["```", "",
       "r1's stage 2 wrote the constants `Hasnip2014.bandGap` / `Hasnip2014.kohnShamBandGap`, whose types are the two Capelle words.", "",
       "## Same or different `what`", "", "| r1 property | `what` of r1 and r2 | numbers |", "|---|---|---|"]
out += [f"| `{p}` | {c} | {n} |" for (p, c), n in sorted(count.items())]
out += ["", "| r1 property | quantity r1's `what` names | quantity r2's names | numbers |", "|---|---|---|---|"]
out += [f"| `{p}` | {x} | {y} | {n} |" for (p, x, y), n in sorted(kinds.items())]
out += ["", "## Every number", "", "| number | item | r1 property | r1 what | r2 what |", "|---|---|---|---|---|"]
out += [f"| {n} | {i['id']} | `{p.split('.')[-1]}` | {i['what']} | {j['what']} |".replace("\n", " ") for p, n, i, j in rows]
(HERE / "step2_3k.md").write_text("\n".join(out) + "\n")
print("\n".join(out[:45]))
