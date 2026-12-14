"""MAT-READ-5a step 4: the bench scorer. No model call.

  python3 score5a.py [answers.json]      {"<name>": [sample, ...]}; a sample is {"<paper>/<number id>": {slot: word}}
Per slot: the share of answers in the acceptable set, the agreement between samples (the share of sample pairs, per number, that
give the same word) and the share of answers that are "none". A word is resolved first (the module its index line names cut off
the front, a constructor cut off, a retired word counted as its earliest); "new:<any name>" is acceptable where the bench says "new", but two different new names disagree.
A number a sample does not answer counts in none of the three, and is reported."""
import itertools
import json
import re
import sys
from pathlib import Path

from words5a import SLOTS, resolver

HERE = Path(__file__).resolve().parent


def unqualified(index: str):
    """A raw answer without the index line's module before its word ("Reading.W3bC118.W3b.X", or the same without "Reading.")."""
    mods = {ln.split(" | ")[0] for ln in index.splitlines() if " | " in ln}
    mods |= {m.removeprefix("Reading.") for m in mods}
    if not mods:
        return lambda x: x
    alt = "|".join(map(re.escape, sorted(mods, key=len, reverse=True)))
    pat = re.compile(rf"^(?:new:)?(?:{alt})\.(?=\w)")
    return lambda x: x if x is None else pat.sub("", str(x).strip())


def score(bench: dict, samples: list[dict], slots=SLOTS, stratum: str | None = None) -> dict:
    res = resolver({q: {} for q in bench["words"]}, bench["retired"])
    bare = unqualified(bench.get("index", ""))
    nums = [n for n in bench["numbers"] if stratum in (None, n["stratum"])]
    out = {}
    for s in slots:
        hit = total = none = same = pairs = missing = 0
        for n in nums:
            key = f"{n['paper']}/{n['id']}"
            got = [res(bare(a[key].get(s))) for a in samples if key in a]
            missing += len(samples) - len(got)
            for x in got:
                total += 1
                none += x == "none"
                hit += ("new" if x.startswith("new:") else x) in n["acceptable"][s]
            for x, y in itertools.combinations(got, 2):
                pairs += 1
                same += x == y
        share = lambda a, b: a / b if b else None
        out[s] = {"acceptable": share(hit, total), "agreement": share(same, pairs), "none": share(none, total), "answers": total, "missing": missing}
    return out


def table(bench: dict, answers: dict) -> list[str]:
    pct = lambda x: "n/a" if x is None else f"{x:.0%}"
    lines = []
    for name, samples in answers.items():
        slots = ("method", "conditions") if name == "block" else SLOTS
        lines += [f"**{name}** ({len(samples)} samples)", "", "| Slot | in the acceptable set | agreement | none-rate | answers |", "|---|---|---|---|---|"]
        for s, x in score(bench, samples, slots).items():
            lines.append(f"| {s} | {pct(x['acceptable'])} | {pct(x['agreement'])} | {pct(x['none'])} | {x['answers']}"
                         + (f" ({x['missing']} missing)" if x["missing"] else "") + " |")
        lines += ["", "| In the acceptable set, by stratum | " + " | ".join(slots) + " |", "|---|" + "---|" * len(slots)]
        for st in ("band-gap table", "other tables", "prose"):
            lines.append(f"| {st} | " + " | ".join(pct(x["acceptable"]) for x in score(bench, samples, slots, st).values()) + " |")
        lines.append("")
    return lines


if __name__ == "__main__":
    bench = json.loads((HERE / "bench5a.json").read_text())
    answers = json.loads(Path(sys.argv[1] if len(sys.argv) > 1 else HERE / "answers4d.json").read_text())
    print("\n".join(table(bench, answers)))
