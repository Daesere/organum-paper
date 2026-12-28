"""A program for each kind of question. NEVER used for training or for the reward: only after the test, to score how exact the claims
are, and beforehand, to measure what a simple rule or a fixed answer would earn."""
import collections
from fractions import Fraction as F

from kinds import KINDS                              # the kinds of the fifth run bring their own answers and shortcuts

share = lambda r: F(r[2], r[1])


def bests(rows, ok):
    """The places, from 1, of all rows that meet the conditions and that none beats."""
    good = [i for i, r in enumerate(rows, 1) if ok(r)]
    return [i for i in good if all(share(rows[i - 1]) <= share(rows[j - 1]) for j in good)]


def drugs(c):
    G = collections.defaultdict(list)
    for d, *r in c["data"]:
        G[d].append(r)
    return [(None, sum(r[0] for r in v), sum(r[1] for r in v), min(r[2] for r in v)) for _, v in sorted(G.items())]


def answers(c):
    """All claims that earn 1, as [name, numbers...]."""
    k, D = c["kind"], c["data"]
    if k in KINDS:
        return KINDS[k].answer(D)
    if k == "change":
        (o1, s1), (o2, s2) = D
        x = -(-10 * (o1 - o2) // (s2 - s1))
        return [["Between", x - 1, x]]
    if k == "combine":
        x = 1000 * sum(r[2] for r in D) // sum(r[1] for r in D)
        return [["Share", x, x + 1]]
    if k == "unreported":
        a, b = D
        x = b[2] * a[1] // b[1] - a[2]              # the most missing problems with which R1 is still no worse
        return [["Between", x, x + 1]]
    if k == "full":
        return [["BestDrug", i] for i in bests(drugs(c), lambda r: r[3] >= c["least"])] or [["NoDrug"]]
    if k == "entry":
        b = [i for i in bests(D, lambda r: True) if 1000 * D[i - 1][2] <= c["bound"] * D[i - 1][1]]
        return [["LeastOfAll", i] for i in b] or [["NotSettled"]]
    ok = lambda r: r[1] >= c["meets"][0] and r[3] >= c["meets"][1]
    if k == "correction":
        D = [[*r[:2], c["new"], *r[3:]] if i == c["wrong"] else r for i, r in enumerate(D, 1)]
        b = bests(D, ok)
        return [["Stands"]] if c["old"] in b else [["Now", i] for i in b]
    return [["Best", i] for i in bests(D, ok)] or [["Nobody"]]


CHANGE = "\n  constructor\n  · simp [harm]\n  · intro w hw\n    simp only [harm]\n    omega"
UNREPORTED = "\n  constructor\n  · intro m hm\n    simp only [Safer]\n    omega\n  · intro m hm\n    simp only [Safer]\n    omega"
ENTRY = "\n  refine ⟨ROW, by simp [table], by decide, by decide, ?_⟩\n  intro older h o ho\n  have := h o ho\n  simp only [Safer]\n  omega"


def proof(c, claim):
    """A proof of a true claim, in the form that the examples in the prompts show."""
    way = {"change": CHANGE, "unreported": UNREPORTED}.get(c["kind"], " decide")
    if claim[0] == "LeastOfAll":
        r = c["data"][claim[1] - 1]
        way = ENTRY.replace("ROW", f"⟨{claim[1]}, {claim[1]}, {r[1]}, {r[2]}, {r[3]}⟩")
    return " ".join(map(str, claim)) + " := by" + way + "\n```"


def truth(c, claim):
    """Whether a claim is true, for claims with a range too."""
    A = answers(c)
    if c["pay"] == "exact":
        return list(claim) in A
    return claim[1] <= A[0][1] and A[0][2] <= claim[2]


def pay(kind, claim):
    """The reward of an accepted claim. It is worked out from the claim alone. Choices earn 1, since "nothing is better" is part of the
    claim. Numbers earn 1 if hi = lo + 1, and steeply less for a wider range."""
    if claim is None:
        return 0.0
    if kind == "ratio":
        return ((claim[1] + 1) / max(claim[2], 1)) ** 4
    return 1.0 if kind == "exact" else 1 / max(claim[2] - claim[1], 1) ** 2


def rules(c):
    """Simple rules that read only part of the question. If one of them earned much, the test would not show what it should."""
    k, D = c["kind"], c["data"]
    if k in KINDS:
        return {n: r(D) for n, r in KINDS[k].rules.items()}
    least = lambda R, key: [min(range(1, len(R) + 1), key=lambda i: key(R[i - 1]))]
    if k in ("choose", "entry", "correction"):
        name = {"choose": "Best", "entry": "LeastOfAll", "correction": "Now"}[k]
        out = {"smallest share, conditions ignored": [name, *least(D, share)], "fewest problems": [name, *least(D, lambda r: r[2])],
               "highest benefit": [name, *least(D, lambda r: -r[3])], "most patients": [name, *least(D, lambda r: -r[1])]}
        if k != "entry":
            ok = [i for i, r in enumerate(D, 1) if r[1] >= c["meets"][0] and r[3] >= c["meets"][1]]
            out["first that meets the conditions"] = [name, ok[0]] if ok else ["Nobody"]
        if k == "correction":
            out["stands unless the best one was corrected"] = ["Stands"] if c["wrong"] != c["old"] else [name, *least(D, share)]
        return out
    if k == "full":
        R = drugs(c)
        return {"smallest share, condition ignored": ["BestDrug", *least(R, share)], "highest least benefit": ["BestDrug", *least(R, lambda r: -r[3])],
                "drug of the best single group": ["BestDrug", min(D, key=lambda r: F(r[2], r[1]))[0]]}
    if k == "combine":
        x = round(1000 * sum(share(r) for r in D) / len(D))
        return {"average of the shares": ["Share", x, x + 1]}
    if k == "unreported":
        return {"difference of the counts": ["Between", max(0, D[1][2] - D[0][2]), max(0, D[1][2] - D[0][2]) + 1]}
    x = 10 * (D[0][0] - D[1][0]) // (D[1][1] - D[0][1])
    return {"rounded down": ["Between", max(0, x - 1), max(1, x)]}


def best_fixed(C):
    """The best average reward of one claim that never looks at the question, for questions of one kind."""
    n, how = len(C), C[0]["pay"]
    A = [answers(c) for c in C]
    if how == "exact":
        t = collections.Counter(tuple(a) for v in A for a in v)
        return max((x / n, list(a)) for a, x in t.items())
    name, lows, highs = A[0][0][0], sorted({v[0][1] for v in A}), sorted({v[0][2] for v in A})
    return max((sum(lo <= v[0][1] and v[0][2] <= hi for v in A) * pay(how, [name, lo, hi]) / n, [name, lo, hi]) for lo in lows for hi in highs if lo < hi)
