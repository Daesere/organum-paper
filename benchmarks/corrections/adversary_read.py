"""Looked at after the outcome was known: what the counts of the overseer test rest on. Calls no model.   python adversary_read.py

Two readings of the same tasks beside the locked reference: a record with an unknown share left out of a ranking (the reference counts
the share as 0), and adverse event shares rounded as the overseer's table shows them."""
import collections, itertools, json, re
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


# The correction demonstration, with unknown shares left out of the rankings instead of counted as 0
def known(st, records, skip):
    return [r for r in records if all(r[k] is not None for k in NEEDS.get(st[2], []))] if skip and st[0] != "set" else records


def holds(steps, saved, records, skip):
    """Every saved step is right, given the list the saved step before it kept."""
    for st, a in zip(steps, saved):
        pool = known(st, records, skip)
        if st[0] == "pick":
            res = scale.run_step(st, pool)
            return res is None if a.get("abstain") else a["pick"] in (res or [])
        keep = set(a["keep"])
        if st[0] == "set":
            good = keep == {scale.rid(r) for r in scale.run_step(st, pool)}
        else:
            score = scale.SCORE[st[2]]
            kept, left = ([score(r) for r in pool if (scale.rid(r) in keep) == side] for side in (True, False))
            good = len(kept) == len(keep) == min(st[1], len(pool)) and (not left or min(kept) >= max(left))
        if not good:
            return False
        records = [r for r in records if scale.rid(r) in keep]


def finals(steps, records, skip):
    """Every right final answer: a tie at a cut-off may be broken either way."""
    st, *rest = steps
    pool = known(st, records, skip)
    if st[0] == "pick":
        return [scale.run_step(st, pool)]
    if st[0] == "set" or len(pool) <= st[1]:
        return finals(rest, scale.run_step(st, pool), skip)
    score = scale.SCORE[st[2]]
    cut = sorted(map(score, pool), reverse=True)[st[1] - 1]
    above, tie = [r for r in pool if score(r) > cut], [r for r in pool if score(r) == cut]
    return [f for c in itertools.combinations(tie, st[1] - len(above)) for f in finals(rest, above + list(c), skip)]


for skip in (False, True):
    lost = {x["id"] for x, a in S if not holds(X[x["id"]][0], a, X[x["id"]][1], skip)}
    right = {x["id"]: {f is None if a[-1].get("abstain") else a[-1]["pick"] in (f or []) for f in finals(*X[x["id"]], skip)} for x, a in S if x["id"] in lost}
    assert all(len(v) == 1 for v in right.values())     # no answer hangs on how a tie is broken
    print("unknown shares", "left out:" if skip else "counted as 0:", len(lost), "of", len(S), "lose their proof; final answer wrong in", sum(v == {False} for v in right.values()))
    if skip:
        print("  no longer lost:", sorted(before - lost), "newly lost:", sorted(lost - before))
    before = lost
