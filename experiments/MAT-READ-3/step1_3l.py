"""MAT-READ-3l step 1 (code only) on 3k: "word not definable" split into "new word did not compile" and "writer gave up", the
writer's `why` texts grouped by the word they name (staged_3d.why_word), and 20 judged-"different" records at seed 0.
Writes step1_3l.md."""
import collections
import json
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import staged_3d  # noqa: E402

D = Path.home() / "organum-data" / "mat-read-3" / "3k"
PAPERS, RUNS = ("2104.10991", "2103.17110"), ("r1", "r2")
res = {(k, r): json.loads((D / f"read_{r}" / f"{k}.json").read_text()) for k in PAPERS for r in RUNS}

out = ["# MAT-READ-3l step 1: 3k's \"word not definable\" and judged-\"different\" (code only)", "",
       "## Numbers that ended \"word not definable\"", "", "| paper, read | total | new word did not compile | writer gave up | of which the why names one of the number's words |",
       "|---|---|---|---|---|"]
groups, unnamed = collections.defaultdict(list), []
for (k, r), d in res.items():
    g = [i for i in d["items"] if i["kind"] == "data" and i["status"] == "word not definable"]
    nc = [i for i in g if any("did not compile" in n for n in i.get("notes") or [])]
    gave = [i for i in g if i not in nc]
    named = 0
    for i in gave:
        why = str((i.get("s4") or {}).get("why") or "")
        hit = staged_3d.why_word(why, (i.get("s2") or {}).get("words") or {})
        named += bool(hit)
        (groups[hit[1]] if hit else unnamed).append((k, r, i["id"], why))
    out.append(f"| {k} {r} | {len(g)} | {len(nc)} | {len(gave)} | {named} |")

out += ["", "## Writer's why, grouped by the word it names", "",
        "The word is the number's own slot word that the why names first. Each group's distinct why texts follow, with their counts.", "",
        "| word | numbers |", "|---|---|"]
ranked = sorted(groups.items(), key=lambda x: (-len(x[1]), x[0]))
out += [f"| `{w}` | {len(v)} |" for w, v in ranked] + [f"| (no word named) | {len(unnamed)} |"]
for w, v in ranked + [("(no word named)", unnamed)]:
    out += ["", f"### {w} ({len(v)})", ""]
    for why, n in collections.Counter(x[3] for x in v).most_common():
        ex = next(x for x in v if x[3] == why)
        out.append(f"- {n} × ({ex[0]} {ex[1]} {ex[2]}) {why}")

diff = [(k, r, x) for (k, r), d in res.items() for x in d["records"] if x.get("verdict") == "different"]
out += ["", f"## 20 of the {len(diff)} records judged \"different\" (seed 0)", ""]
for k, r, x in random.Random(0).sample(diff, min(20, len(diff))):
    out += [f"- **{k} {r} {x['item']}**: {x.get('why')}", f"  - sentence: {x['quote'][:250]}", f"  - record: {x['fields']}"]
(HERE / "step1_3l.md").write_text("\n".join(out) + "\n")
print("\n".join(out))
