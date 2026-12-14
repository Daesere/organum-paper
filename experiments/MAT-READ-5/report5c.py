"""MAT-READ-5c's numbers: A3 and A5 by slot on the 60 old and 20 new numbers, calls, imputed $ and prompt tokens per call."""
import collections
import json
import re
import statistics
from pathlib import Path

from score5a import score
from words5a import SLOTS, resolver

HERE = Path(__file__).resolve().parent
OUT = Path.home() / "organum-data" / "mat-read-5" / "5c"
BENCH = json.loads((HERE / "bench5c.json").read_text())
ANSWERS = json.loads((HERE / "answers5c.json").read_text())


def part(keep):
    return dict(BENCH, numbers=[n for n in BENCH["numbers"] if keep(n)])


PARTS = {"60 old": part(lambda n: n["set"] == "old"), "20 new": part(lambda n: n["set"] == "new"),
         "new: review (14)": part(lambda n: n["set"] == "new" and n["paper"] == "2103.17110"),
         "new: T4 temperature-corrected (6)": part(lambda n: n["set"] == "new" and n["paper"] == "2104.10991")}
for name, b in PARTS.items():
    print(f"\n{name}\n| arm | " + " | ".join(SLOTS) + " |\n|---|" + "---|" * len(SLOTS))
    for arm, samples in ANSWERS.items():
        s = score(b, samples)
        print(f"| {arm} | " + " | ".join("{acceptable:.0%} / {agreement:.0%} / {none:.0%}".format(**s[q]) for q in SLOTS) + " |")
        missing = sum(s[q]["missing"] for q in SLOTS)
        if missing:
            print("  missing:", missing)

replies = [json.loads(x) for x in (OUT / "replies.jsonl").open()]
print()
for arm in ANSWERS:
    runs = [json.loads(p.read_text()) for p in sorted(OUT.glob(f"{arm}_*.json"))]
    total = collections.Counter()
    for r in runs:
        for v in r["tokens"].values():
            total.update({k: x for k, x in v.items() if k != "usd"})
    tok = [x["prompt_tokens"] for x in replies if x["arm"] == arm]
    print(arm, "runs", len(runs), "calls", total["calls"], f"usd {sum(r['usd'] for r in runs):.2f}", "output", total["output_tokens"],
          "cache write", total["cache_write_tokens"], "cache read", total["cache_read_tokens"], "replies", len(tok),
          "prompt tokens per call: min", min(tok), "median", int(statistics.median(tok)), "max", max(tok))

res = resolver({q: {} for q in BENCH["words"]}, BENCH["retired"])
for arm, samples in ANSWERS.items():
    print("\n", arm, "conditions given on the new numbers:")
    c = collections.Counter(res(a[f"{n['paper']}/{n['id']}"].get("conditions")) for a in samples for n in PARTS["20 new"]["numbers"])
    print("  ", dict(c.most_common()))

# A check beside the main table: the model sometimes writes an index line's module before the word ("Reading.W3bC118.W3b.X"), which
# score5a's resolver reads as a new word. The same scores with that module prefix cut off:
MODULE = re.compile(r"^(new:)?(?:Reading\.)?W3[bc]C\d+\.(?=.)")
print("\nwith a module prefix cut off")
for arm, samples in ANSWERS.items():
    cut = [{k: {q: MODULE.sub("", str(v)) if v is not None else v for q, v in w.items()} for k, w in a.items()} for a in samples]
    n = sum(bool(MODULE.match(str(v))) for a in samples for w in a.values() for v in w.values())
    print(arm, n, "answers carried one")
    for name in ("60 old", "20 new"):
        s = score(PARTS[name], cut)
        print(f"  {name}: " + " | ".join("{acceptable:.0%} / {agreement:.0%} / {none:.0%}".format(**s[q]) for q in SLOTS))
