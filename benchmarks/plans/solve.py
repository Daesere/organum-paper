"""Finds treatment plans, and makes questions whose level is calculated. No model is used here.

A question is 20 recorded groups, a limit on serious risk, a limit on weeks and a target. It is kept only if a plan meets
the target and none of ten simple rules does. Its level comes from the easiest plan that meets the target: the fewest
steps in a row that any plan needs, and with that many steps the fewest situations in which a plan must decide."""
import csv
import math
import random
from fractions import Fraction as F
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
EFFECTS = ("headache", "nausea", "diarrhoea", "rash", "constipation", "dizziness", "fatigue", "vomiting")
# level: steps in a row, situations, how many of the 20 groups have a side effect, and the limits (serious risk, weeks)
LEVELS = {1: ((3, 3), (3, 4), 12, [(8, 36), (8, 52), (10, 52)]),
          2: ((4, 4), (5, 7), 14, [(8, 78), (10, 64), (12, 78)]),
          3: ((5, 5), (8, 12), 16, [(12, 78), (14, 90), (16, 104)]),
          4: ((6, 99), (13, 999), 16, [(16, 104), (18, 104), (20, 104)])}
SIZE = 20


def groups():
    out = []
    for r in csv.DictReader(open(HERE / "project/data/arthritis.csv", encoding="utf-8")):
        out.append({"id": r["id"], "medicine": r["medicine"], "works": F(r["works"]), "events": int(r["events"]), "patients": int(r["patients"]),
                    "serious": F(int(r["events"]), int(r["patients"])), "weeks": int(r["weeks"]), "effects": [e for e in EFFECTS if r[e] == "true"]})
    return out


GROUPS = groups()
BY = {g["id"]: g for g in GROUPS}


class Table:
    def __init__(self, ids, risk, weeks):
        """risk: how many serious events per 100 patients the treatments in a row may add up to."""
        t = self.t = [BY[i] for i in ids]
        n, self.weeks = len(t), weeks
        whole = math.lcm(100, *(g["patients"] for g in t))                 # risks as whole numbers, so nothing is rounded
        self.risk, self.serious = risk * whole // 100, [int(g["serious"] * whole) for g in t]
        self.left = [float(1 - g["works"]) for g in t]
        same = [sum(1 << j for j in range(n) if t[j]["medicine"] == g["medicine"]) for g in t]
        causes = {e: sum(1 << j for j in range(n) if e in t[j]["effects"]) for e in EFFECTS}
        self.after = [[same[i]] + [same[i] | causes[e] for e in g["effects"]] for i, g in enumerate(t)]
        self.all = (1 << n) - 1

    def options(self, av, b, w):
        return [i for i in range(len(self.t)) if av >> i & 1 and self.serious[i] <= b and self.t[i]["weeks"] <= w]

    def later(self, i, av, b, w):
        return [(av & ~d, b - self.serious[i], w - self.t[i]["weeks"]) for d in self.after[i]]

    def best(self):
        """The smallest share left without improvement by a plan of at most d steps in a row."""
        @lru_cache(None)
        def v(av, b, w, d):
            return min([1.0] + [self.left[i] * max(v(*s, d - 1) for s in self.later(i, av, b, w)) for i in self.options(av, b, w)]) if d else 1.0
        return v

    def follow(self, choose):
        """The plan of a rule that says what to give next."""
        def go(av, b, w):
            o = self.options(av, b, w)
            if not o:
                return None
            i = choose(o, av, b, w)
            return self.node(i, [go(*s) for s in self.later(i, av, b, w)])
        return go(self.all, self.risk, self.weeks)

    def node(self, i, plans):
        return {"give": self.t[i]["id"], "next": plans[0], "after": dict(zip(self.t[i]["effects"], plans[1:]))}

    def rules(self):
        """Ten shortcuts: five simple ones, and each of them looking one step further."""
        t, s, left = self.t, self.serious, self.left
        most = lambda o, *_: min(o, key=lambda i: (left[i], i))
        simple = {"works most often": most,
                  "fewest side effects": lambda o, *_: min(o, key=lambda i: (len(t[i]["effects"]), left[i], i)),
                  "least serious risk": lambda o, *_: min(o, key=lambda i: (s[i], left[i], i)),
                  "most for its risk": lambda o, *_: max(o, key=lambda i: ((1 - left[i]) / (float(t[i]["serious"]) + 0.005), -i)),
                  "most for its weeks": lambda o, *_: max(o, key=lambda i: ((1 - left[i]) / t[i]["weeks"], -i))}
        out = dict(simple)
        for name, rule in simple.items():
            @lru_cache(None)
            def value(av, b, w, rule=rule):
                o = self.options(av, b, w)
                if not o:
                    return 1.0
                i = rule(o)
                return left[i] * max(value(*x) for x in self.later(i, av, b, w))
            out["one step further: " + name] = lambda o, av, b, w, value=value: min(o, key=lambda i: (left[i] * max(value(*x) for x in self.later(i, av, b, w)), i))
        return out

    def smallest(self, v, steps, target):
        """The plan with the fewest situations, among those of at most `steps` steps that stay under the target."""
        @lru_cache(None)
        def go(av, b, w, d, under):
            if under > 1 + 1e-9:
                return 0, None
            if v(av, b, w, d) >= under - 1e-9:
                return None
            found = None
            for i in self.options(av, b, w):
                need, total, plans = under / self.left[i] if self.left[i] else 2.0, 1, []
                states = self.later(i, av, b, w)
                if any(v(*s, d - 1) >= need - 1e-9 for s in states):
                    continue
                for s in states:
                    x = go(*s, d - 1, round(need, 12))
                    if x is None or found and total + x[0] >= found[0]:
                        break
                    total += x[0]
                    plans.append(x[1])
                else:
                    found = total, self.node(i, plans)
            return found
        return go(self.all, self.risk, self.weeks, steps, float(target))


def check(ids, risk, weeks, plan):
    """What Lean computes: the exact share left without improvement, or the rule the plan breaks. (share, complaint)"""
    ids = set(ids)

    def go(p, tried, seen, b, w):
        if p is None:
            return F(1)
        g = BY.get(p["give"])
        if g is None or p["give"] not in ids:
            raise ValueError("a treatment that is not listed")
        if g["medicine"] in tried:
            raise ValueError("a medicine twice")
        if seen & set(g["effects"]):
            raise ValueError("a side effect again")
        if g["serious"] > b:
            raise ValueError("too much serious risk")
        if g["weeks"] > w:
            raise ValueError("too many weeks")
        b, w, tried = b - g["serious"], w - g["weeks"], tried | {g["medicine"]}
        worst = [go(p["next"], tried, seen, b, w)]
        for e in g["effects"]:
            if e not in p["after"]:
                raise ValueError("nothing said for a side effect")
            worst.append(go(p["after"][e], tried, seen | {e}, b, w))
        return (1 - g["works"]) * max(worst)
    try:
        return go(plan, frozenset(), frozenset(), F(risk, 100), weeks), None
    except ValueError as e:
        return None, str(e)


def steps(p):
    return 0 if p is None else 1 + max(steps(x) for x in (p["next"], *p["after"].values()))


def situations(p):
    return 0 if p is None else 1 + sum(situations(x) for x in (p["next"], *p["after"].values()))


def make(seed, level):
    """The question this seed gives at this level, or None."""
    rng = random.Random(seed)
    (few, many), (small, large), some, limits = LEVELS[level]
    ids = sorted(rng.sample([i for i in BY if BY[i]["effects"]], some) + rng.sample([i for i in BY if not BY[i]["effects"]], SIZE - some))
    risk, weeks = rng.choice(limits)
    t = Table(ids, risk, weeks)
    top = 12
    v = t.best()
    best = v(t.all, t.risk, t.weeks, top)
    shortcuts = {}
    for name, rule in t.rules().items():
        shortcuts[name] = p = t.follow(rule)
        share, _ = check(ids, risk, weeks, p)
        if share < best * 1.03:
            return None
    target = F(int(min(check(ids, risk, weeks, p)[0] for p in shortcuts.values()) * 10000), 10000)       # every shortcut just misses it
    if best >= float(target) - 1e-6:
        return None
    k = next(d for d in range(1, top + 1) if v(t.all, t.risk, t.weeks, d) < float(target) - 1e-9)
    if not few <= k <= many:
        return None
    n, plan = t.smallest(v, k, target)
    if not small <= n <= large:
        return None
    share, wrong = check(ids, risk, weeks, plan)
    assert wrong is None and share < target and steps(plan) == k and situations(plan) == n
    return {"seed": seed, "level": level, "groups": ids, "risk": risk, "weeks": weeks, "target": int(target * 10000), "steps": k, "situations": n,
            "plan": plan, "shortcuts": list(shortcuts.values())}
