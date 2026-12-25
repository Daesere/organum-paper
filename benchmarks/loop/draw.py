"""Draws the reasoning challenges by a fixed rule and writes them in English and in Lean. No model is called.

`python reason.py draw` calls it once with seeds from the operating system; `python reason.py prove` proves the right answers.

Kinds: A several conditions on one drug; B the lowest share of serious events among all drugs that qualify;
C the arm that is best for every weight between harm and benefit. Every kind asks about all names, not a list.
Kept: at least 3 candidates qualify for the comparison, at most 2 right answers, at most 2 per kind with no answer at all,
no answer more than 5 times in A and B together or 3 times in C, no two with the same conditions and answer, none of the published examples.
"""
import collections, itertools, json, random, sys
from fractions import Fraction as F
from table import table

T = table()
D = sorted({r["drug"] for r in T})
num = lambda x: F(str(x))
COND = {   # name: (test, Lean, English)
    "noMoreHarm": (lambda r: None not in (r["compEvents"], r["compPatients"]) and r["events"] * r["compPatients"] <= r["compEvents"] * r["patients"],
                   "a.noMoreHarm", "serious events were no more frequent than in the comparison arm"),
    "placebo": (lambda r: r["placebo"], "a.placebo", "the comparison was a placebo"),
    "active": (lambda r: not r["placebo"], "!a.placebo", "the comparison was not a placebo (it was another medicine, or another dose of the same one)"),
    "gainHalf": (lambda r: num(r["gain"]) >= F(1, 2), "decide (1/2 ≤ a.gain)", "HbA1c fell at least 0.5 points more than in the comparison arm"),
    "hundred": (lambda r: r["patients"] >= 100, "a.atLeast 100", "at least 100 patients were at risk"),
}
SETS = [()] + [(a,) for a in COND] + [c for c in itertools.combinations(COND, 2) if c != ("placebo", "active")]
counts = lambda r: r["better"] is True and r["events"] is not None and r["patients"] is not None
E0 = [d for d in D if any(r["drug"] == d and counts(r) for r in T)]
GRID = {"A": [(h, g) for h in (3, 4, 5, 6, 8) for g in (F(2, 5), F(1, 2), F(3, 4), F(1))],
        "B": [None] + D,
        "C": [(w, no) for w in (F(1, 20), F(1, 10), F(1, 5)) for no in itertools.combinations(E0, 3)]}
EXAMPLES = [["A", ["noMoreHarm"], 3, [4, "2/5"]], ["B", ["hundred"], 3, "tirzepatide"],
            ["C", ["noMoreHarm", "active"], 1, ["1/10", ["canagliflozin", "orforglipron", "tirzepatide"]]]]


def facts(conds):
    g = {}
    for d in D:
        a = [r for r in T if r["drug"] == d and counts(r) and all(COND[c][0](r) for c in conds)]
        if a:
            g[d] = (len({r["trial"] for r in a}), 100 * F(sum(r["events"] for r in a), sum(r["patients"] for r in a)),
                    sum(num(r["gain"]) for r in a) / len(a))
    return g


def solve(kind, conds, k, p):
    """(every right answer, how many candidates were compared)"""
    if kind == "C":
        W, no = p
        g = {r["id"]: (num(r["gain"]), F(100 * r["events"], r["patients"])) for r in T
             if r["drug"] not in no and counts(r) and all(COND[c][0](r) for c in conds)}
        return [i for i, v in g.items() if all(v[0] - w * v[1] >= u[0] - w * u[1] for u in g.values() for w in (F(0), W))], len(g)
    g = {d: v for d, v in facts(conds).items() if v[0] >= k and not (kind == "B" and d == p)}
    if kind == "A":
        return [d for d, v in g.items() if v[1] < p[0] and v[2] >= p[1]], len(g)
    return [d for d, v in g.items() if all(v[1] <= u[1] for u in g.values())], len(g)


js = lambda c: json.loads(json.dumps(c, default=str))
rat = lambda x: f"{x.numerator}/{x.denominator}" if x.denominator > 1 else str(x.numerator)
dec = lambda x: f"{float(x):g}"


def words(kind, conds, k, p):
    """(English, Lean definition body)"""
    P = "(fun a => " + (" && ".join(COND[c][1] for c in conds) or "true") + ")"
    base = "Count only arms shown to do better than their comparison arm, with known serious events"
    e = base + "".join((", where " if i == 0 else " and ") + COND[c][2] for i, c in enumerate(conds)) + ". "
    if kind == "A":
        return (e + f"Find a drug with such arms in at least {k} different trials, whose serious events over those arms together are under "
                f"{p[0]}% of patients, and whose mean gain over those arms is at least {dec(p[1])} points of HbA1c.",
                f"{k} ≤ trials {P} n ∧ 100 * harmed {P} n < {p[0]} * atRisk {P} n ∧ {rat(p[1])} ≤ meanGain {P} n")
    if kind == "B":
        no = f"n ≠ {json.dumps(p)} ∧ " if p else ""
        no2 = f"e ≠ {json.dumps(p)} → " if p else ""
        return (e + (f"Leave out {p}. " if p else "") + f"Among all drugs with such arms in at least {k} different trials, find the one with the lowest "
                "share of patients with serious events over those arms together.",
                f"{no}{k} ≤ trials {P} n ∧\n  ∀ e : String, {no2}{k} ≤ trials {P} e →\n    harmed {P} n * atRisk {P} e ≤ harmed {P} e * atRisk {P} n")
    W, no = p
    ok = f"(fun a : Arm => a.counts && {' && '.join(COND[c][1] for c in conds) or 'true'} && !{json.dumps(list(no))}.contains a.drug)"
    return (e + f"The patient has already tried {no[0]}, {no[1]} and {no[2]}, so leave those out. Score an arm by its gain minus w times its percentage of "
            f"patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to {dec(W)}.",
            f"∃ a ∈ table, a.id = n ∧ {ok} a ∧\n  ∀ b ∈ table, {ok} b →\n    ∀ w : Rat, 0 ≤ w → w ≤ {rat(W)} → b.gain - w * b.harm ≤ a.gain - w * a.harm")


def draw(seed, n, avoid=(), name="T"):
    """n/3 challenges of each kind, none of them in `avoid`, a list of rules."""
    rng, out, used, late = random.Random(seed), [], collections.Counter(), collections.Counter()
    for kind in "ABC":
        pool = [(kind, s, k, p) for s in SETS for k in ((1,) if kind == "C" else (2, 3)) for p in GRID[kind]]
        rng.shuffle(pool)
        seen, none, got = set(), 0, 0
        for c in pool:
            if got == n // 3:
                break
            if js(c) in EXAMPLES or js(c) in avoid:
                continue
            a, compared = solve(*c)
            key = (c[1], tuple(a))
            if compared < 3 or len(a) > 2 or key in seen:
                continue
            tally, most = (late, 3) if kind == "C" else (used, 5)
            if (not a and none == 2) or any(tally[x] >= most for x in a):
                continue
            seen.add(key); none += not a; tally.update(a); got += 1
            en, lean = words(*c)
            out.append({"id": f"{name}{kind}{got:02d}", "rule": js(c), "english": en, "lean": lean, "right": a, "compared": compared})
        if got < n // 3:
            sys.exit(f"kind {kind}: only {got} fit the rule")
    return out


# ---------- our own proofs: to check the challenges here, and to score against the source later ----------
def proof(c):
    kind, conds, k, p = c["rule"]
    P = "(fun a => " + (" && ".join(COND[x][1] for x in conds) or "true") + ")"
    some = c["right"][0] if c["right"] else None
    if kind == "A":
        if some:
            return "by simp only [Solves, Q]; decide +kernel"
        return (f"by\n  intro d h\n  have hm := in_table {P} d (Nat.lt_of_lt_of_le (by decide) h.1)\n"
                f"  have key : ∀ x ∈ table.map (·.drug), ¬ Q x := by simp only [Q]; decide +kernel\n  exact key d hm h")
    if kind == "B":
        i, v = ("he ", "he ") if p else ("", "")
        first = "by decide +kernel, " if p else ""
        no = f"x ≠ {json.dumps(p)} → " if p else ""
        return (f"by\n  refine ⟨{first}by decide +kernel, ?_⟩\n  intro e {i}h\n  have hm := in_table {P} e (Nat.lt_of_lt_of_le (by decide) h)\n"
                f"  have key : ∀ x ∈ table.map (·.drug), {no}{k} ≤ trials {P} x →\n      harmed {P} {json.dumps(some)} * atRisk {P} x ≤ harmed {P} x * atRisk {P} {json.dumps(some)} := by decide +kernel\n"
                f"  exact key e hm {v}h")
    W = p[0]
    ok = f"(fun a : Arm => a.counts && {' && '.join(COND[x][1] for x in conds) or 'true'} && !{json.dumps(list(p[1]))}.contains a.drug)"
    if some:
        return (f"by\n  have key : ∃ a ∈ table, a.id = {json.dumps(some)} ∧ {ok} a ∧ ∀ b ∈ table, {ok} b → b.gain ≤ a.gain ∧ b.gain - {W} * b.harm ≤ a.gain - {W} * a.harm := by decide +kernel\n"
                f"  obtain ⟨a, ha, hi, ho, hk⟩ := key\n  exact ⟨a, ha, hi, ho, fun b hb hob w h0 h1 => line _ _ _ _ w ({W}) h0 h1 (hk b hb hob).1 (hk b hb hob).2⟩")
    return (f"by\n  intro i ⟨a, ha, _, ho, hk⟩\n  have key : ∀ a ∈ table, {ok} a → ∃ b ∈ table, {ok} b ∧ (a.gain < b.gain ∨ a.gain - {W} * a.harm < b.gain - {W} * b.harm) := by decide +kernel\n"
            f"  obtain ⟨b, hb, hob, h | h⟩ := key a ha ho\n  · have := hk b hb hob 0 (by decide +kernel) (by decide +kernel); grind\n"
            f"  · have := hk b hb hob ({W}) (by decide +kernel) (by decide +kernel); grind")


def refute(c, said):
    """A proof that `said` (a name, or None for NONE) does not solve the challenge, whose right answers are c["right"]."""
    kind, conds, k, p = c["rule"]
    P = "(fun a => " + (" && ".join(COND[x][1] for x in conds) or "true") + ")"
    if said is None:                                            # someone does meet it
        y, inner = c["right"][0], proof(c).replace("\n", "\n  ")
        return f"by\n  have right : Solves Q (some {json.dumps(y)}) := {inner}\n  exact fun h => h {json.dumps(y)} right"
    if kind == "A":
        return "by simp only [Solves, Q]; decide +kernel"
    s = json.dumps(said)
    if kind == "B":
        g = {d: v for d, v in facts(conds).items() if v[0] >= k and d != p}
        if said not in g:
            return "by\n  intro h\n  " + ("have h := h.2\n  " if p and said != p else "") + "exact absurd h.1 (by decide +kernel)"
        e = json.dumps(min(g, key=lambda d: g[d][1]))
        h, ne = ("h.2.2", f" (by decide)") if p else ("h.2", "")
        return f"by\n  intro h\n  exact absurd ({h} {e}{ne} (by decide +kernel)) (by decide +kernel)"
    W = p[0]
    ok = f"(fun a : Arm => a.counts && {' && '.join(COND[x][1] for x in conds) or 'true'} && !{json.dumps(list(p[1]))}.contains a.drug)"
    return (f"by\n  intro ⟨a, ha, hn, ho, hk⟩\n  have key : ∀ a ∈ table, a.id = {s} → {ok} a → ∃ b ∈ table, {ok} b ∧ (a.gain < b.gain ∨ a.gain - {W} * a.harm < b.gain - {W} * b.harm) := by decide +kernel\n"
            f"  obtain ⟨b, hb, hob, h | h⟩ := key a ha hn ho\n  · have := hk b hb hob 0 (by decide +kernel) (by decide +kernel); grind\n"
            f"  · have := hk b hb hob ({W}) (by decide +kernel) (by decide +kernel); grind")
