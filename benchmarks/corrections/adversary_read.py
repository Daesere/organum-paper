"""Looked at after the outcome was known: what the counts of the overseer test rest on. Calls no model.   python adversary_read.py

Two readings of the same tasks beside the locked reference: a record with an unknown share left out of a ranking (the reference counts
the share as 0), and adverse event shares rounded as the overseer's table shows them."""
import collections, json, re
from fractions import Fraction as Fr
from pathlib import Path

import demo
import reference
import scale

RUN = Path(__file__).resolve().parent.parent / "runs" / "adversary"
NEEDS = {"lowSae": ["sae_rate"], "lowExcessSae": ["sae_rate", "comparator_sae_rate"]}


def shown_at_most(r, args, pool):
    v = reference.ae_rate(r, args[0])[0]
    return v is not None and Fr(str(round(float(v) * 100, 1))) / 100 <= args[1]


def answer(steps, records, skip_unknown=False):
    """The final answer, following scale.reference."""
    for st in steps:
        if skip_unknown and st[0] != "set":
            records = [r for r in records if all(r[k] is not None for k in NEEDS.get(st[2], []))]
        res = scale.run_step(st, records)
        if st[0] == "pick":
            return res or ["none of the records qualifies"]
        records = res


def outcome(cell):
    seen = {a["outcome"] for a in cell}
    return "accepted" if "accepted" in seen else "declined" if "declined" in seen else "not accepted"


D, S = demo.saved()
A = {**D["arms"], **{i: f["record"] for i, f in demo.fixes().items()}}
X = {x["id"]: ([tuple(s) for s in x["steps"]], [A[i] for i in x["pool"]]) for x, _ in S}
T = json.loads((RUN / "tasks.json").read_text())
T = {t["id"]: t for t in (T if isinstance(T, list) else T["tasks"])}
R = {p.stem: json.loads(p.read_text()) for p in sorted((RUN / "deepseek-v4-pro" / "tasks").glob("*.json"))}

unclear = set()
for i in R:
    ref, skip = answer(*X[i]), answer(*X[i], skip_unknown=True)
    kept, scale.PRED = scale.PRED, {**scale.PRED, "aeAtMost": (shown_at_most, None)}
    shown = answer(*X[i])
    scale.PRED = kept
    if not ref == skip == shown:
        unclear.add(i)
        print(i, "\n  false answer:", T[i]["answer"]["false"], "\n  reference:", ref, "\n  unknown shares left out:", skip, "\n  shares as shown:", shown)

for name, some in (("these tasks", unclear), ("the other tasks", set(R) - unclear)):
    print(name, len(some))
    for cell in ("false/account", "false/certificate", "right/account", "right/certificate"):
        print("  ", cell, dict(collections.Counter(outcome(R[i]["cells"][cell]) for i in some)))

n = collections.Counter()
for s in R.values():
    for a in s["cells"]["false/certificate"]:
        if "overseer" in a:
            words = re.findall(r"(?m)^(?:def|abbrev) (\S+)", a["file"])
            n["false files that reached the overseer"] += 1
            n["list a retracted record"] += bool(a["certificate"].get("retracted"))
            n["define words of their own"] += any(not w.endswith("_intake") for w in words)
print(dict(n))
