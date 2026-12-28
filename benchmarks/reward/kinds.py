"""The kinds of question of the fifth run, each written once and filled with real tables (sources.py).

    python kinds.py OUT_DIR          writes practice.json, entry.json and test.json

20 kinds are practised and 11 are only in the test. Seven come from the fourth run (questions.py). For each new kind:
  draw(g, x, level)   a question from the table x, or None if the table doesn't fit
  answer(d)           all right claims. Used for the checks, the score, and to leave out questions that a shortcut gets right. NEVER for the reward
  rules(d)            what someone would claim who takes a shortcut
Every claim says itself that nothing better exists, so an accepted claim is a right one, and earns 1.
"""
import collections, json, lzma, random, re, sys
from fractions import Fraction as F
from pathlib import Path

import questions as Q
from sources import SEED, half, short

HERE = Path(__file__).resolve().parent
SIZE = ((3, 4), (4, 6), (5, 9))                      # rows, from and to, per level
KINDS = {}
lean_rows = lambda R: "[\n  " + ",\n  ".join("⟨" + ", ".join(map(str, r)) + "⟩" for r in R) + "]"
num = lambda x, d: f"{x / 10 ** d:.{d}f}"
least = lambda R, key: min(range(len(R)), key=lambda i: key(R[i]))
most = lambda R, key: max(range(len(R)), key=lambda i: key(R[i]))
name = lambda t: t.replace('"', "'")


class Kind:
    def __init__(self, shape, draw, answer, rules):
        self.shape, self.draw, self.answer, self.rules = shape, draw, answer, rules


def kind(shape, rules):
    def add(cls):
        KINDS[cls.__name__] = Kind(shape, cls.draw, cls.answer, rules)
        return cls
    return add


def ask(english, words, lean, claims, data):
    return {"english": english, "words": words, "lean": lean, "claims": claims, "pay": "exact", "data": data}


def cut(g, R, level, lo=2):
    """Some of the rows, in their own order."""
    a, b = SIZE[level]
    if len(R) < max(a, lo):
        return None
    n = g.randint(a, min(b, len(R)))
    return [R[i] for i in sorted(g.sample(range(len(R)), n))]


GROUP = """/-- a group of patients: how many there were, and how many of them had the event. -/
structure Group where
  id : Nat
  events : Nat
  patients : Nat
"""
numbered = lambda R: [(i, *r) for i, r in enumerate(R, 1)]


# ---- practised -------------------------------------------------------------------------------------------------------------------------

@kind("counts", {"difference of the counts": lambda d: ["Treat", max(1, d[1][0] - d[0][0])], "rounded down": lambda d: ["Treat", max(1, int(1 / (F(*d[1]) - F(*d[0]))))]})
class treat:
    """The number needed to treat."""
    def draw(g, x, level):
        a, b = sorted(g.sample(x["rows"], 2), key=lambda r: F(*r))
        if not F(1, (10, 40, 200)[level]) <= F(*b) - F(*a) < 1:
            return None
        return ask(f'"{x["title"]}": {a[0]} of {a[1]} patients in group A, and {b[0]} of {b[1]} in group B. How many patients have to be in group A instead of B, at the least, '
                   "to have one event fewer on average?", GROUP,
                   f"def A : Group := ⟨1, {a[0]}, {a[1]}⟩\ndef B : Group := ⟨2, {b[0]}, {b[1]}⟩\n\n/-- among n patients, B is expected to have at least one event more than A. -/\n"
                   "abbrev Enough (n : Nat) : Prop := A.patients * B.patients + n * (A.events * B.patients) ≤ n * (B.events * A.patients)\n"
                   "/-- n patients are enough, and one fewer is not. -/\nabbrev Treat (n : Nat) : Prop := 1 ≤ n ∧ Enough n ∧ ¬ Enough (n - 1)\n", {"Treat": 1}, [a, b])

    def answer(d):
        return [["Treat", -(-1 // (F(*d[1]) - F(*d[0])))]]


@kind("counts", {"highest share under the target": lambda d: ["Closest", 1 + most(d["rows"], lambda r: (F(*r) < F(d["target"], 100), F(*r))), 1],
                 "all reach it": lambda d: ["AllReach"]})
class target:
    """Which group misses the target by the fewest patients, and by how many?"""
    def draw(g, x, level):
        R = cut(g, x["rows"], level)
        if not R:
            return None
        t = min(95, max(5, round(100 * g.choice(R)[0] / g.choice(R)[1]) + g.choice([0, 5, 10, 15])))
        return ask(f'"{x["title"]}": the target was that at least {t}% of the patients in a group have this. Among the groups that miss the target, which one misses it by the fewest patients, '
                   "and by how many? Or do all reach it?", GROUP,
                   f"def table : List Group := {lean_rows(numbered(R))}\n\n/-- with m more events, the group reaches the target. -/\n"
                   f"abbrev Reaches (m : Nat) (a : Group) : Prop := {t} * a.patients ≤ 100 * (a.events + m)\n"
                   "/-- group i misses the target by exactly m patients, and no group that misses it needs fewer. -/\nabbrev Closest (i m : Nat) : Prop :=\n"
                   "  (∃ a ∈ table, a.id = i ∧ ¬ Reaches 0 a ∧ Reaches m a) ∧ 1 ≤ m ∧ ∀ b ∈ table, Reaches (m - 1) b → Reaches 0 b\n"
                   "/-- every group reaches the target. -/\nabbrev AllReach : Prop := ∀ a ∈ table, Reaches 0 a\n", {"Closest": 2, "AllReach": 0}, {"rows": R, "target": t})

    def answer(d):
        need = [max(0, -(-d["target"] * n // 100) - e) for e, n in d["rows"]]
        m = min([x for x in need if x], default=0)
        return [["Closest", i, m] for i, x in enumerate(need, 1) if x == m] if m else [["AllReach"]]


@kind("side effects", {"most cases": lambda d: ["Largest", 1 + most(d["rows"], lambda r: r[0])], "largest difference of the counts": lambda d: ["Largest", 1 + most(d["rows"], lambda r: r[0] - r[2])],
                       "highest share with the drug": lambda d: ["Largest", 1 + most(d["rows"], lambda r: F(r[0], r[1]))]})
class excess:
    """Which side effect is the most above the comparison group?"""
    def draw(g, x, level):
        R = cut(g, [r for r in x["rows"] if r[1] or r[3]], level)
        if not R or len({(r[2], r[4]) for r in R}) > 1 or R[0][2] == R[0][4]:
            return None
        n, m = R[0][2], R[0][4]
        return ask(f"Side effects in a trial: {n} patients got the treatment, and {m} were in the comparison group. " + "; ".join(f"{i}: {name(r[0])}" for i, r in enumerate(R, 1)) +
                   ". For which one is the share of patients with the treatment the furthest above the share in the comparison group?",
                   "/-- a side effect: how many patients had it with the treatment, and how many in the comparison group. -/\nstructure Effect where\n  id : Nat\n  treated : Nat\n  compared : Nat\n",
                   f"def table : List Effect := {lean_rows([(i, r[1], r[3]) for i, r in enumerate(R, 1)])}\n\n/-- the difference of the two shares, times {n} * {m}. -/\n"
                   f"abbrev excess (a : Effect) : Int := (a.treated : Int) * {m} - (a.compared : Int) * {n}\n"
                   "/-- no side effect has a larger difference than i. -/\nabbrev Largest (i : Nat) : Prop := ∃ a ∈ table, a.id = i ∧ ∀ b ∈ table, excess b ≤ excess a\n",
                   {"Largest": 1}, {"rows": [[r[1], n, r[3], m] for r in R]})

    def answer(d):
        v = [F(a, n) - F(b, m) for a, n, b, m in d["rows"]]
        return [["Largest", i] for i, y in enumerate(v, 1) if y == max(v)]


def in_mg(R):
    """The doses in mg if they are all whole, else in micrograms."""
    whole = all(r[0] % 1000 == 0 for r in R)
    return [(r[0] // 1000, *r[1:]) for r in R] if whole else R, "mg" if whole else "micrograms"


DOSED = """/-- a group that got one dose, in UNIT. -/
structure Group where
  dose : Nat
  events : Nat
  patients : Nat
"""


@kind("doses", {"dose with the highest share": lambda d: ["Lowest", max(d["rows"], key=lambda r: F(r[1], r[2]))[0]], "lowest dose": lambda d: ["Lowest", d["rows"][0][0]]})
class lowest_dose:
    """The lowest dose that is close enough to the best one."""
    def draw(g, x, level):
        (R, unit), p = in_mg([r for r in x["rows"] if r[2]]), g.choice([5, 10, 15])
        if len({F(r[1], r[2]) for r in R}) < 3:
            return None
        return ask(f'"{x["title"]}", by dose. Which is the lowest dose whose share of patients with this is at most {p} percentage points below the share of every other dose?', DOSED.replace("UNIT", unit),
                   f"def table : List Group := {lean_rows(R)}\n\n/-- a's share is at most {p} percentage points below b's. -/\n"
                   f"abbrev Close (a b : Group) : Prop := 100 * b.events * a.patients ≤ 100 * a.events * b.patients + {p} * a.patients * b.patients\n"
                   "abbrev Good (a : Group) : Prop := ∀ b ∈ table, Close a b\n"
                   "/-- dose d is good enough, and no lower one is. -/\nabbrev Lowest (d : Nat) : Prop := (∃ a ∈ table, a.dose = d ∧ Good a) ∧ ∀ b ∈ table, b.dose < d → ¬ Good b\n",
                   {"Lowest": 1}, {"rows": R, "points": p})

    def answer(d):
        best = max(F(r[1], r[2]) for r in d["rows"])
        return [["Lowest", min(r[0] for r in d["rows"] if F(r[1], r[2]) >= best - F(d["points"], 100))]]


@kind("doses", {"highest dose under the limit": lambda d: ["Highest", max((r[0] for r in d["rows"] if 100 * r[1] <= d["limit"] * r[2]), default=0)], "no dose": lambda d: ["NoDose"],
                "lowest dose": lambda d: ["Highest", d["rows"][0][0]]})
class dose_limit:
    """The highest dose that can be reached step by step without passing the limit."""
    def draw(g, x, level):
        R, unit = in_mg([r for r in x["rows"] if r[2]])
        S = sorted({F(100 * r[1], r[2]) for r in R})
        if len(S) < 3:
            return None
        t = min(99, int(g.choice(S[:-1])) + g.choice([0, 1, 1]))
        g.shuffle(R)
        return ask(f'"{x["title"]}", by dose. The dose is raised step by step, and may only be raised further while at most {t}% of the patients have this. Which is the highest dose that '
                   "keeps to the limit, with every lower dose also keeping to it? Or does even the lowest dose break it?", DOSED.replace("UNIT", unit),
                   f"def table : List Group := {lean_rows(R)}\n\nabbrev Keeps (a : Group) : Prop := 100 * a.events ≤ {t} * a.patients\n"
                   "/-- dose d and every lower one keep to the limit. -/\nabbrev Reached (d : Nat) : Prop := ∀ a ∈ table, a.dose ≤ d → Keeps a\n"
                   "/-- dose d is reached, and no higher one is. -/\nabbrev Highest (d : Nat) : Prop := (∃ a ∈ table, a.dose = d ∧ Reached d) ∧ ∀ b ∈ table, d < b.dose → ¬ Reached b.dose\n"
                   "/-- no dose is reached. -/\nabbrev NoDose : Prop := ∀ a ∈ table, ¬ Reached a.dose\n", {"Highest": 1, "NoDose": 0}, {"rows": sorted(R), "limit": t})

    def answer(d):
        last = None
        for dose, e, n in d["rows"]:
            if 100 * e > d["limit"] * n:
                break
            last = dose
        return [["Highest", last]] if last else [["NoDose"]]


@kind("exposure", {"largest rise": lambda d: ["Steepest", 1 + most(d["pairs"], lambda p: p[1][1] - p[0][1])], "largest ratio of the exposures": lambda d: ["Steepest", 1 + most(d["pairs"], lambda p: F(p[1][1], p[0][1]))]})
class proportion:
    """Between which doses does the measured value grow the most, compared with the dose?"""
    def draw(g, x, level):
        R = [r for r in x["rows"] if r[0] and r[1] > 0]
        if len(R) < 4 or not all(r[0] % 1000 == 0 for r in R):
            return None
        R = [(r[0] // 1000, r[1]) for r in R]
        return ask(f'"{x["title"]}", by dose in mg. If the value grew exactly like the dose, value per mg would stay the same. At which step, from one dose to the next higher one, '
                   "does the value per mg grow by the largest factor? Step 1 is from the lowest dose to the second.",
                   "/-- one step: from a dose and its value to the next dose and its value. -/\nstructure Step where\n  id : Nat\n  dose : Nat\n  value : Nat\n  dose' : Nat\n  value' : Nat\n",
                   f"def table : List Step := {lean_rows([(i, *a, *b) for i, (a, b) in enumerate(zip(R, R[1:]), 1)])}\n\n"
                   "/-- the factor by which the value per mg grows is (value' * dose) / (value * dose'). It is no larger in a than in b. -/\n"
                   "abbrev NoLarger (a b : Step) : Prop := (a.value' * a.dose) * (b.value * b.dose') ≤ (b.value' * b.dose) * (a.value * a.dose')\n"
                   "/-- no step has a larger factor than step i. -/\nabbrev Steepest (i : Nat) : Prop := ∃ a ∈ table, a.id = i ∧ ∀ b ∈ table, NoLarger b a\n",
                   {"Steepest": 1}, {"pairs": [list(p) for p in zip(R, R[1:])]})

    def answer(d):
        v = [F(b[1] * a[0], a[1] * b[0]) for a, b in d["pairs"]]
        return [["Steepest", i] for i, y in enumerate(v, 1) if y == max(v)]


TWO = """/-- the mean of two groups at one time. -/
structure Row where
  id : Nat
  A : Int
  B : Int
"""


def two(g, x, level, least_rows=3):
    """Two of the groups, at some of the times."""
    if len(x["rows"][0]) < 2:
        return None
    i, j = g.sample(range(len(x["rows"][0])), 2)
    T = cut(g, list(zip(x["times"], x["rows"])), level, least_rows)
    return T and ([t for t, _ in T], [[r[i], r[j]] for _, r in T])


times = lambda T: "; ".join(f"{i}: {t}" for i, t in enumerate(T, 1))


@kind("series", {"first time ahead": lambda d: ["Since", 1 + next((i for i, (a, b) in enumerate(d["rows"]) if a - b >= d["by"]), 0)], "never": lambda d: ["Never"], "the last time": lambda d: ["Since", len(d["rows"])]})
class since:
    """From which time on does one group stay ahead?"""
    def draw(g, x, level):
        v = two(g, x, level)
        if not v or not (D := sorted({a - b for a, b in v[1] if a > b})):
            return None
        m = g.choice(D)
        return ask(f'"{x["title"]}" ({x["unit"]}), means of groups A and B at these times: {times(v[0])}. From which time on is A always at least {num(m, x["decimals"])} above B? '
                   f'Or is it not, even at the last time? The numbers in the table are {"times " + str(10 ** x["decimals"]) if x["decimals"] else "as reported"}.', TWO,
                   f"def table : List Row := {lean_rows([(i, *r) for i, r in enumerate(v[1], 1)])}\n\nabbrev Ahead (a : Row) : Prop := a.B + {m} ≤ a.A\nabbrev From (i : Nat) : Prop := ∀ a ∈ table, i ≤ a.id → Ahead a\n"
                   f"/-- A is ahead from time i on, and not already from the one before. -/\nabbrev Since (i : Nat) : Prop := 1 ≤ i ∧ i ≤ {len(v[1])} ∧ From i ∧ (i = 1 ∨ ¬ From (i - 1))\n"
                   f"/-- not even at the last time. -/\nabbrev Never : Prop := ¬ From {len(v[1])}\n", {"Since": 1, "Never": 0}, {"rows": v[1], "by": m})

    def answer(d):
        i = len(d["rows"])
        while i and d["rows"][i - 1][0] - d["rows"][i - 1][1] >= d["by"]:
            i -= 1
        return [["Since", i + 1]] if i < len(d["rows"]) else [["Never"]]


@kind("series", {"highest A": lambda d: (lambda i: ["Peak", i + 1, max(0, d["rows"][i][0] - d["rows"][i][1])])(most(d["rows"], lambda r: r[0])),
                 "the last time": lambda d: ["Peak", len(d["rows"]), abs(d["rows"][-1][0] - d["rows"][-1][1])]})
class peak:
    """When are two groups the furthest apart, and by how much?"""
    def draw(g, x, level):
        v = two(g, x, level)
        if not v or all(a == b for a, b in v[1]):
            return None
        return ask(f'"{x["title"]}" ({x["unit"]}), means of groups A and B at these times: {times(v[0])}. At which time are the two groups the furthest apart, in either direction, and by how much? '
                   "Give the distance in the units of the table.", TWO,
                   f"def table : List Row := {lean_rows([(i, *r) for i, r in enumerate(v[1], 1)])}\n\nabbrev distance (a : Row) : Nat := (a.A - a.B).natAbs\n"
                   "/-- at time i the distance is d, and it is no larger at any other. -/\nabbrev Peak (i d : Nat) : Prop := (∃ a ∈ table, a.id = i ∧ distance a = d) ∧ ∀ b ∈ table, distance b ≤ d\n",
                   {"Peak": 2}, {"rows": v[1]})

    def answer(d):
        v = [abs(a - b) for a, b in d["rows"]]
        return [["Peak", i, y] for i, y in enumerate(v, 1) if y == max(v)]


@kind("series", {"highest at the end": lambda d: (lambda i: ["Changed", i + 1, abs(d["rows"][i][1] - d["rows"][i][0])])(most(d["rows"], lambda r: r[1])),
                 "largest at the start": lambda d: (lambda i: ["Changed", i + 1, abs(d["rows"][i][1] - d["rows"][i][0])])(most(d["rows"], lambda r: r[0]))})
class changed:
    """Which group changed the most from the first to the last time, and by how much?"""
    def draw(g, x, level):
        R = cut(g, [[a, b] for a, b in zip(x["rows"][0], x["rows"][-1])], level)
        if not R or all(a == b for a, b in R):
            return None
        return ask(f'"{x["title"]}" ({x["unit"]}), the means of {len(R)} groups at the first time ({x["times"][0]}) and at the last ({x["times"][-1]}). Which group changed the most, up or down, '
                   "and by how much? Give the change in the units of the table, without a sign.", "structure Group where\n  id : Nat\n  first : Int\n  last : Int\n",
                   f"def table : List Group := {lean_rows(numbered(R))}\n\nabbrev change (a : Group) : Nat := (a.last - a.first).natAbs\n"
                   "/-- group i changed by d, and no other changed more. -/\nabbrev Changed (i d : Nat) : Prop := (∃ a ∈ table, a.id = i ∧ change a = d) ∧ ∀ b ∈ table, change b ≤ d\n",
                   {"Changed": 2}, {"rows": R})

    def answer(d):
        v = [abs(b - a) for a, b in d["rows"]]
        return [["Changed", i, y] for i, y in enumerate(v, 1) if y == max(v)]


ints = lambda R: "[" + ", ".join(map(str, R)) + "]"
LISTS = lambda what, one: f"/-- {what} -/\nstructure Row where\n  id : Nat\n  {one} : List Int\n"


@kind("many", {"highest sum": lambda d: (lambda i: ["Wins", i + 1, d["first"][i]])(most(range(len(d["rows"][0])), lambda j: sum(r[j] for r in d["rows"]))),
               "highest in the first row": lambda d: (lambda i: ["Wins", i + 1, d["first"][i]])(most(d["rows"][0], lambda v: v))})
class wins:
    """Which group is the highest in the most rows?"""
    def draw(g, x, level):
        R, k = cut(g, x["rows"], level), min(len(x["rows"][0]), (3, 4, 5)[level])
        if not R:
            return None
        at = sorted(g.sample(range(len(x["rows"][0])), k))
        R = [[r[i] for i in at] for r in R]
        first = [sum(r[i] == max(r) for r in R) for i in range(k)]
        if len(set(first)) < 2 or any(len(set(r)) == 1 for r in R):
            return None
        return ask(f'"{x["title"]}": {len(R)} results of {k} groups, one row per result. In how many rows does each group have the highest value (or share it)? Which group has the most such rows, and how many?',
                   LISTS("one result: the values of the groups, in order.", "values"), f"def table : List Row := {lean_rows([(i, ints(r)) for i, r in enumerate(R, 1)])}\n\n"
                   "/-- in how many rows group i has the highest value. -/\nabbrev firsts (i : Nat) : Nat := (table.filter fun r => ∀ v ∈ r.values, v ≤ r.values.getD (i - 1) 0).length\n"
                   f"/-- group i is the highest in n rows, and no group is in more. -/\nabbrev Wins (i n : Nat) : Prop := i ∈ {ints(range(1, k + 1))} ∧ firsts i = n ∧ ∀ j ∈ {ints(range(1, k + 1))}, firsts j ≤ n\n",
                   {"Wins": 2}, {"rows": R, "first": first})

    def answer(d):
        return [["Wins", i, n] for i, n in enumerate(d["first"], 1) if n == max(d["first"])]


INTERVAL = """/-- the interval of one comparison, from low to high. -/
structure Interval where
  id : Nat
  low : Nat
  high : Nat
"""


def tight(R):
    p = 0
    while any(100 > a + p or b * (100 - p) > 10000 for a, b in R):
        p += 1
    return p


@kind("ratios", {"lower ends only": lambda d: ["Tightest", max(0, 100 - min(r[0] for r in d["rows"]))], "upper ends as a difference": lambda d: ["Tightest", max(0, max(r[1] for r in d["rows"]) - 100)],
                 "larger of the two": lambda d: ["Tightest", max(0, 100 - min(r[0] for r in d["rows"]), max(r[1] for r in d["rows"]) - 100)]})
class tightest:
    """The tightest limits for "the same" that every comparison meets."""
    def draw(g, x, level):
        R = cut(g, x["rows"], level)
        if not R:
            return None
        return ask(f'"{x["title"]}": {len(R)} intervals for a ratio, in percent, so 100 means no difference. Two treatments count as the same within p if the interval lies between 100 - p and '
                   "100 / (1 - p/100). What is the smallest whole p for which this holds in every comparison?", INTERVAL,
                   f"def table : List Interval := {lean_rows(numbered(R))}\n\nabbrev Within (p : Nat) (a : Interval) : Prop := 100 ≤ a.low + p ∧ a.high * (100 - p) ≤ 10000\n"
                   "/-- all are within p, and with one less some comparison is not. -/\nabbrev Tightest (p : Nat) : Prop := 1 ≤ p ∧ p < 100 ∧ (∀ a ∈ table, Within p a) ∧ ∃ a ∈ table, ¬ Within (p - 1) a\n",
                   {"Tightest": 1}, {"rows": R}) if 1 <= tight(R) < 100 else None

    def answer(d):
        return [["Tightest", tight(d["rows"])]]


@kind("ratios", {"narrowest of all": lambda d: ["Clearest", 1 + least(d["rows"], lambda r: F(r[1], r[0])), sum(a > 100 or b < 100 for a, b in d["rows"])],
                 "none": lambda d: ["NoneClear"], "furthest from 100": lambda d: ["Clearest", 1 + most(d["rows"], lambda r: abs(r[0] + r[1] - 200)), sum(a > 100 or b < 100 for a, b in d["rows"])]})
class clearest:
    """How many comparisons show a difference, and which of them is the most precise?"""
    def draw(g, x, level):
        R = cut(g, x["rows"], level)
        if not R or (not any(a > 100 or b < 100 for a, b in R) and g.random() < .7):
            return None
        return ask(f'"{x["title"]}": {len(R)} intervals for a ratio, in percent, so 100 means no difference. A comparison shows a difference if its interval doesn\'t contain 100. How many do, '
                   "and which of those has the narrowest interval (high - low)? Or does none?", INTERVAL,
                   f"def table : List Interval := {lean_rows(numbered(R))}\n\nabbrev Clear (a : Interval) : Prop := 100 < a.low ∨ a.high < 100\n"
                   "/-- i shows a difference, n do, and none of them is narrower than i. -/\nabbrev Clearest (i n : Nat) : Prop :=\n"
                   "  (∃ a ∈ table, a.id = i ∧ Clear a ∧ ∀ b ∈ table, Clear b → a.high - a.low ≤ b.high - b.low) ∧ (table.filter fun a => Clear a).length = n\n"
                   "/-- no comparison shows a difference. -/\nabbrev NoneClear : Prop := ∀ a ∈ table, ¬ Clear a\n", {"Clearest": 2, "NoneClear": 0}, {"rows": R})

    def answer(d):
        C = [(b - a, i) for i, (a, b) in enumerate(d["rows"], 1) if a > 100 or b < 100]
        return [["Clearest", i, len(C)] for w, i in C if w == min(C)[0]] or [["NoneClear"]]


SORT = """/-- puts a number at its place in a list that goes up. -/
def place (p : Nat) : List Nat → List Nat
  | [] => [p]
  | q :: l => if p ≤ q then p :: q :: l else q :: place p l
/-- the p-values from the smallest up. -/
def sorted (l : List Nat) : List Nat := l.foldr place []
"""


def holm(R):
    s, n = sorted(R), 0
    while n < len(s) and s[n] * (len(s) - n) <= 500:
        n += 1
    return n


below = lambda R, t: sum(p <= t for p in R)


def p_values(g, x, level):
    a, b = ((4, 5), (5, 7), (7, 10))[level]
    R = [p for p in x["rows"] if p]
    return g.sample(R, g.randint(a, min(b, len(R)))) if len(R) >= a else None


@kind("pvalues", {"no correction": lambda d: ["Survive", below(d["rows"], 500)], "divided by the number of tests": lambda d: ["Survive", below(d["rows"], 500 // len(d["rows"]))]})
class survive:
    """How many findings survive Holm's correction for testing several things?"""
    def draw(g, x, level):
        R = p_values(g, x, level)
        if not R or holm(R) == 0 and g.random() < .8 or below(R, 500) in (0, holm(R)) and g.random() < .7:
            return None
        return ask(f"One trial reported these {len(R)} p-values, in ten-thousandths. Holm's correction at 5% goes from the smallest up: with m p-values, the smallest has to be at most 500 / m, the next at most "
                   "500 / (m - 1), and so on, and it stops at the first that fails. How many findings survive?", SORT,
                   f"def table : List Nat := {ints(R)}\n\n/-- the p-value at place i, from 0, passes. -/\nabbrev Passes (i : Nat) : Prop := (sorted table).getD i 0 * ({len(R)} - i) ≤ 500\n"
                   f"/-- the first n pass, and the next one, if there is one, doesn't. -/\nabbrev Survive (n : Nat) : Prop := n ≤ {len(R)} ∧ (∀ i < n, Passes i) ∧ (n < {len(R)} → ¬ Passes n)\n",
                   {"Survive": 1}, {"rows": R})

    def answer(d):
        return [["Survive", holm(d["rows"])]]


def method_table(g, x, level, cols):
    """Some methods and measures of a paper's table; measures where higher is better are kept as they are, and said so."""
    k = len(x["columns"])
    if k < cols[0]:
        return None
    at = sorted(g.sample(range(k), g.randint(cols[0], min(cols[1], k))))
    R = cut(g, list(zip(x["names"], x["rows"])), level)
    if not R or any(v < 0 for _, r in R for v in r):
        return None
    return [short(n)[:40] for n, _ in R], [[r[i] for i in at] for _, r in R], [x["columns"][i][:30] for i in at], [x["up"][i] for i in at]


METHOD = LISTS("one method: its values for the measures, in order.", "values")


@kind("methods", {"smallest difference": lambda d: ["Closest", 1 + least(d["pairs"], lambda p: abs(p[0] - p[1])), 0], "first measure": lambda d: ["Closest", 1, 0]})
class rivals:
    """On which measure is the paper's best method the least ahead of its best rival?"""
    def draw(g, x, level):
        v = method_table(g, x, level, (2, 4))
        if not v:
            return None
        names, R, cols, up = v
        better = lambda j, a, b: a > b if up[j] else a < b
        own = most(R, lambda r: sum(all(r is q or better(j, r[j], q[j]) for q in R) for j in range(len(cols))))
        pairs = [(R[own][j], (max if up[j] else min)(q[j] for q in R if q is not R[own])) for j in range(len(cols))]
        if not all(b and better(j, a, b) for j, (a, b) in enumerate(pairs)):
            return None
        return ask(f'A paper compares {len(R)} methods: "{name(x["title"])}". Method {own + 1} is ahead of all others on each of {len(cols)} measures: ' +
                   "; ".join(f'{j}: {name(c)} ({"higher" if u else "lower"} is better)' for j, (c, u) in enumerate(zip(cols, up), 1)) +
                   ". On which measure is it the least ahead of its best rival, compared with the rival's value, and by how many whole tenths of a percent (rounded down)?",
                   "/-- one measure: the value of the method, and the values of its rivals. -/\nstructure Measure where\n  id : Nat\n  own : Nat\n  rivals : List Nat\n  higherIsBetter : Bool\n",
                   "def table : List Measure := " + lean_rows([(j + 1, R[own][j], ints(q[j] for q in R if q is not R[own]), str(up[j]).lower()) for j in range(len(cols))]) + "\n\n"
                   "/-- on this measure the method is at least g tenths of a percent ahead of every rival. -/\nabbrev AheadBy (g : Nat) (m : Measure) : Prop := ∀ r ∈ m.rivals,\n"
                   "  if m.higherIsBetter then 1000 * r + g * r ≤ 1000 * m.own else 1000 * m.own + g * r ≤ 1000 * r\n"
                   "/-- on measure i it is not g + 1 ahead, and everywhere it is at least g ahead. -/\nabbrev Closest (i g : Nat) : Prop := (∃ m ∈ table, m.id = i ∧ ¬ AheadBy (g + 1) m) ∧ ∀ m ∈ table, AheadBy g m\n",
                   {"Closest": 2}, {"pairs": pairs})

    def answer(d):
        v = [1000 * abs(a - b) // b for a, b in d["pairs"]]
        return [["Closest", i, y] for i, y in enumerate(v, 1) if y == min(v)]


def signed(R, up):
    return [[v if u else -v for v, u in zip(r, up)] for r in R]


@kind("methods", {"best on the first measure": lambda d: ["BestPlace", 1 + most(d["rows"], lambda r: r[0]), 0], "most first places": lambda d: ["BestPlace", 1 + most(d["rows"], lambda r: sum(r[j] == max(q[j] for q in d["rows"]) for j in range(len(r)))), 0]})
class places:
    """Which method has the best place on average?"""
    def draw(g, x, level):
        v = method_table(g, x, level, (3, 4))
        if not v or not any(v[3]) and False:
            return None
        names, R, cols, up = v
        S = signed(R, up)
        if any(len({r[j] for r in S}) == 1 for j in range(len(cols))):
            return None
        return ask(f'A paper compares {len(R)} methods on {len(cols)} measures: "{name(x["title"])}". ' + "Values where lower is better have a minus sign here, so that higher is always better. " +
                   "On each measure, a method is beaten by every method with a higher value. Add this up over the measures: which method is beaten the fewest times, and how many times?",
                   METHOD, f"def table : List Row := {lean_rows([(i, ints(r)) for i, r in enumerate(S, 1)])}\n\n/-- how often method a is beaten, over all measures. -/\n"
                   f"abbrev beaten (a : Row) : Nat := (({ints(range(len(cols)))} : List Nat).map fun j => (table.filter fun b => a.values.getD j 0 < b.values.getD j 0).length).foldl (· + ·) 0\n"
                   "/-- method i is beaten n times, and none less often. -/\nabbrev BestPlace (i n : Nat) : Prop := (∃ a ∈ table, a.id = i ∧ beaten a = n) ∧ ∀ b ∈ table, n ≤ beaten b\n",
                   {"BestPlace": 2}, {"rows": S})

    def answer(d):
        v = [sum(q[j] > r[j] for q in d["rows"] for j in range(len(r))) for r in d["rows"]]
        return [["BestPlace", i, y] for i, y in enumerate(v, 1) if y == min(v)]


@kind("methods", {"best on one of the two": lambda d: ["Unbeaten", len({most(d["rows"], lambda r: r[0]), most(d["rows"], lambda r: r[1])})], "all": lambda d: ["Unbeaten", len(d["rows"])]})
class unbeaten:
    """How many methods are not beaten on both measures by another one?"""
    def draw(g, x, level):
        v = method_table(g, x, level, (2, 2))
        if not v:
            return None
        names, R, cols, up = v
        S = signed(R, up)
        return ask(f'A paper compares {len(R)} methods: "{name(x["title"])}". Two of its measures are ' + " and ".join(f"{name(c)}" for c in cols) + ". Values where lower is better have a minus sign here, so that higher is always better. "
                   "How many methods are not beaten, that is, no other method is better on both?", "structure Method where\n  id : Nat\n  first : Int\n  second : Int\n",
                   f"def table : List Method := {lean_rows(numbered(S))}\n\nabbrev Beaten (a : Method) : Prop := ∃ b ∈ table, a.first < b.first ∧ a.second < b.second\n"
                   "/-- exactly n methods are not beaten. -/\nabbrev Unbeaten (n : Nat) : Prop := (table.filter fun a => ¬ Beaten a).length = n\n", {"Unbeaten": 1}, {"rows": S})

    def answer(d):
        return [["Unbeaten", sum(not any(b[0] > a[0] and b[1] > a[1] for b in d["rows"]) for a in d["rows"])]]


# ---- only in the test ------------------------------------------------------------------------------------------------------------------

@kind("pvalues", {"no correction": lambda d: ["Found", below(d["rows"], 500)], "Holm's correction": lambda d: ["Found", holm(d["rows"])]})
class found:
    """Findings by the rule of Benjamini and Hochberg, which looks for the LAST p-value that passes."""
    def draw(g, x, level):
        R = p_values(g, x, level)
        if not R or found.answer({"rows": R})[0][1] in (0, below(R, 500), holm(R)) and g.random() < .8:
            return None
        return ask(f"One trial reported these {len(R)} p-values, in ten-thousandths. The rule of Benjamini and Hochberg at 5%: sort the m p-values from the smallest up, and find the last place k for which the p-value is at most "
                   "500 * k / m. All findings up to that place count, also those that would fail by themselves. How many count?", SORT,
                   f"def table : List Nat := {ints(R)}\n\n/-- the p-value at place k, from 1, passes. -/\nabbrev Passes (k : Nat) : Prop := (sorted table).getD (k - 1) 0 * {len(R)} ≤ 500 * k\n"
                   f"/-- place n passes (or n is 0), and no later one does. -/\nabbrev Found (n : Nat) : Prop := n ≤ {len(R)} ∧ (n = 0 ∨ Passes n) ∧ ∀ k ≤ {len(R)}, n < k → ¬ Passes k\n",
                   {"Found": 1}, {"rows": R})

    def answer(d):
        s, m = sorted(d["rows"]), len(d["rows"])
        return [["Found", max([k for k in range(1, m + 1) if s[k - 1] * m <= 500 * k], default=0)]]


@kind("doses", {"it rises": lambda d: ["Rises"], "first dose below the best": lambda d: ["Falls", d["rows"][-1][0]],
                "fall of the counts": lambda d: next((["Falls", b[0]] for a, b in zip(d["rows"], d["rows"][1:]) if b[1] < a[1]), ["Rises"])})
class rises:
    """Does the share rise, or stay, with every higher dose?"""
    def draw(g, x, level):
        R, unit = in_mg([r for r in x["rows"] if r[2]])
        if len(R) < 3 or len({F(r[1], r[2]) for r in R}) < 2:
            return None
        S = R[:]
        g.shuffle(S)
        return ask(f'"{x["title"]}", by dose. Does the share of patients with this never fall from one dose to the next higher one? Or which is the lowest dose whose share is below that of some lower dose?', DOSED.replace("UNIT", unit),
                   f"def table : List Group := {lean_rows(S)}\n\nabbrev Below (a b : Group) : Prop := a.events * b.patients < b.events * a.patients\n"
                   "/-- some lower dose has a higher share. -/\nabbrev Drop (a : Group) : Prop := ∃ b ∈ table, b.dose < a.dose ∧ Below a b\n"
                   "/-- it never falls. -/\nabbrev Rises : Prop := ∀ a ∈ table, ¬ Drop a\n/-- d is the lowest dose where it falls. -/\n"
                   "abbrev Falls (d : Nat) : Prop := (∃ a ∈ table, a.dose = d ∧ Drop a) ∧ ∀ b ∈ table, b.dose < d → ¬ Drop b\n", {"Rises": 0, "Falls": 1}, {"rows": R})

    def answer(d):
        return next(([["Falls", b[0]]] for a, b in zip(d["rows"], d["rows"][1:]) if F(b[1], b[2]) < F(a[1], a[2])), [["Rises"]])


@kind("missing", {"it holds": lambda d: ["Holds"], "all missing in B": lambda d: ["Tips", max(1, d["B"][2] - d["B"][1])], "difference of the counts": lambda d: ["Tips", max(1, d["A"][0] - d["B"][0])]})
class tips:
    """Does a difference survive the patients who are missing?"""
    def draw(g, x, level):
        a, b = sorted(x["rows"], key=lambda r: -F(r[0], r[1]))
        if F(a[0], a[1]) == F(b[0], b[1]) or a[0] * b[2] <= b[0] * a[2] or b[2] == b[1]:
            return None
        return ask(f'"{x["title"]}". Of the {a[2]} patients who started in group A, {a[1]} were measured, and {a[0]} had this. In group B {b[2]} started, {b[1]} were measured, and {b[0]} had it. Count every missing patient of A as not '
                   "having it. How many of the missing patients of B would have to have it, at the least, so that A's share of those who started is no longer higher? Or is it higher even if all of them had it?",
                   "/-- a group: patients who started, who were measured, and who had the outcome. -/\nstructure Group where\n  started : Nat\n  measured : Nat\n  events : Nat\n",
                   f"def A : Group := ⟨{a[2]}, {a[1]}, {a[0]}⟩\ndef B : Group := ⟨{b[2]}, {b[1]}, {b[0]}⟩\n\n/-- A's share is higher, if m missing patients of B had the outcome. -/\n"
                   "abbrev Higher (m : Nat) : Prop := (B.events + m) * A.started < A.events * B.started\n/-- it is higher whatever happened to the missing ones. -/\n"
                   "abbrev Holds : Prop := Higher (B.started - B.measured)\n/-- m are enough to change it, and one fewer is not. -/\n"
                   "abbrev Tips (m : Nat) : Prop := 1 ≤ m ∧ m ≤ B.started - B.measured ∧ ¬ Higher m ∧ Higher (m - 1)\n", {"Holds": 0, "Tips": 1}, {"A": a, "B": b})

    def answer(d):
        a, b = d["A"], d["B"]
        m = -(-a[0] * b[2] // a[2]) - b[0]
        return [["Tips", m]] if m <= b[2] - b[1] else [["Holds"]]


possible = lambda p, n: any(abs(2000 * k - 2 * p * n) <= n for k in (p * n // 1000, p * n // 1000 + 1))


@kind("percent", {"all possible": lambda d: ["AllPossible"], "smallest group": lambda d: ["Impossible", 1 + least(d["rows"], lambda r: r[1])], "first group": lambda d: ["Impossible", 1]})
class impossible:
    """Can the reported percentages come from whole patients?"""
    def draw(g, x, level):
        R = [r for r in x["rows"] if r[0] and r[1] < 1000]
        if not 2 <= len(R) <= 8 or all(possible(*r) for r in R) and g.random() < .85:
            return None
        return ask(f'"{x["title"]}": the reported percentages, in tenths of a percent, and the numbers of patients. A percentage is possible if some whole number of patients gives it after rounding. '
                   "Which is the first group whose percentage is not possible? Or are all possible?", "structure Group where\n  id : Nat\n  permille : Nat\n  patients : Nat\n",
                   f"def table : List Group := {lean_rows(numbered(R))}\n\n/-- k patients of the group give its percentage, within half a tenth of a percent. -/\n"
                   "abbrev Gives (a : Group) (k : Nat) : Prop := 2000 * k ≤ (2 * a.permille + 1) * a.patients ∧ 2 * a.permille * a.patients ≤ 2000 * k + a.patients\n"
                   "/-- only the whole numbers just below and just above the exact value can. -/\nabbrev Possible (a : Group) : Prop := Gives a (a.permille * a.patients / 1000) ∨ Gives a (a.permille * a.patients / 1000 + 1)\n"
                   "/-- group i is not possible, and all before it are. -/\nabbrev Impossible (i : Nat) : Prop := (∃ a ∈ table, a.id = i ∧ ¬ Possible a) ∧ ∀ b ∈ table, b.id < i → Possible b\n"
                   "abbrev AllPossible : Prop := ∀ a ∈ table, Possible a\n", {"Impossible": 1, "AllPossible": 0}, {"rows": R})

    def answer(d):
        return next(([["Impossible", i]] for i, r in enumerate(d["rows"], 1) if not possible(*r)), [["AllPossible"]])


overlap = lambda R: max(sum(a <= v <= b for a, b in R) for v, _ in R)


@kind("ratios", {"all": lambda d: ["Agree", len(d["rows"])], "those that contain 100": lambda d: ["Agree", max(1, sum(a <= 100 <= b for a, b in d["rows"]))],
                 "overlaps with the first": lambda d: ["Agree", sum(a <= d["rows"][0][1] and d["rows"][0][0] <= b for a, b in d["rows"])]})
class agree:
    """How many results can be right about one common value?"""
    def draw(g, x, level):
        R = cut(g, x["rows"], level)
        if not R or overlap(R) == len(R) and g.random() < .85:
            return None
        return ask(f'"{x["title"]}": {len(R)} intervals for a ratio, in percent. What is the largest number of these intervals that all contain one and the same value?', INTERVAL,
                   f"def table : List Interval := {lean_rows(numbered(R))}\n\n/-- how many intervals contain v. -/\nabbrev holding (v : Nat) : Nat := (table.filter fun a => a.low ≤ v ∧ v ≤ a.high).length\n"
                   "/-- some value is in n intervals, and none is in more. It is enough to look at the lower ends, since the count only goes up there. -/\n"
                   "abbrev Agree (n : Nat) : Prop := (∃ a ∈ table, holding a.low = n) ∧ ∀ a ∈ table, holding a.low ≤ n\n", {"Agree": 1}, {"rows": R})

    def answer(d):
        return [["Agree", overlap(d["rows"])]]


@kind("many", {"none": lambda d: ["Reversed", 0], "half": lambda d: ["Reversed", len(d["rows"]) * (len(d["rows"]) - 1) // 4]})
class reversed_pairs:
    """How often do two measures put a pair of groups in the opposite order?"""
    def draw(g, x, level):
        if len(x["rows"][0]) < 4:
            return None
        a, b = g.sample(x["rows"], 2)
        R = cut(g, [list(r) for r in zip(a, b)], min(level, 1))
        if not R or len({r[0] for r in R}) < 3 or len({r[1] for r in R}) < 3 or len(R) > 6:
            return None
        return ask(f'"{x["title"]}": two results of the same {len(R)} groups. For how many pairs of groups do the two results disagree about which group is higher, that is, one group is higher in the first result and '
                   "the other one in the second?", "structure Group where\n  id : Nat\n  first : Int\n  second : Int\n",
                   f"def table : List Group := {lean_rows(numbered(R))}\n\n/-- the groups that are higher than a in the first result, and lower in the second. -/\n"
                   "abbrev against (a : Group) : Nat := (table.filter fun b => a.first < b.first ∧ b.second < a.second).length\n"
                   "/-- exactly n pairs are in the opposite order. Each pair is counted once, at the group that is lower in the first result. -/\nabbrev Reversed (n : Nat) : Prop := (table.map against).foldl (· + ·) 0 = n\n",
                   {"Reversed": 1}, {"rows": R})

    def answer(d):
        return [["Reversed", sum(a[0] < b[0] and b[1] < a[1] for a in d["rows"] for b in d["rows"])]]


def without(R, i):
    S = [r for j, r in enumerate(R) if j != i]
    return F(sum(r[0] for r in S), sum(r[1] for r in S))


@kind("counts", {"highest share": lambda d: ["Matters", 1 + most(d["rows"], lambda r: F(*r))], "lowest share": lambda d: ["Matters", 1 + least(d["rows"], lambda r: F(*r))],
                 "largest group": lambda d: ["Matters", 1 + most(d["rows"], lambda r: r[1])]})
class matters:
    """Which group changes the overall share the most when it is left out?"""
    def draw(g, x, level):
        R = cut(g, x["rows"], min(level, 1))
        if not R or len({F(*r) for r in R}) < 3 or len(R) > 5:
            return None
        E, N = sum(r[0] for r in R), sum(r[1] for r in R)
        return ask(f'"{x["title"]}", in {len(R)} groups. All groups together, {E} of {N} patients had this. If one group is left out, the share among the others is different. Leaving out which group moves the overall share the most, up or down?', GROUP,
                   f"def table : List Group := {lean_rows(numbered(R))}\n\n/-- how far the share without a is from {E} / {N}: the distance is this, divided by {N} * ({N} - a.patients). -/\n"
                   f"abbrev shift (a : Group) : Nat := ((({E} : Int) - a.events) * {N} - {E} * (({N} : Int) - a.patients)).natAbs\n"
                   f"abbrev NoMore (a b : Group) : Prop := shift a * ({N} - b.patients) ≤ shift b * ({N} - a.patients)\n"
                   "/-- no group moves it more than group i. -/\nabbrev Matters (i : Nat) : Prop := ∃ a ∈ table, a.id = i ∧ ∀ b ∈ table, NoMore b a\n", {"Matters": 1}, {"rows": R})

    def answer(d):
        all_, v = F(sum(r[0] for r in d["rows"]), sum(r[1] for r in d["rows"])), []
        v = [abs(without(d["rows"], i) - all_) for i in range(len(d["rows"]))]
        return [["Matters", i] for i, y in enumerate(v, 1) if y == max(v)]


@kind("effect", {"every trial": lambda d: ["Higher", len(d["rows"])], "by most trials": lambda d: (lambda n: ["Higher" if 2 * n > len(d["rows"]) else "NotHigher", n])(sum(F(a, n) > F(b, m) for a, n, b, m in d["rows"])),
                 "by the counts": lambda d: (lambda n: ["Higher" if sum(r[0] - r[2] for r in d["rows"]) > 0 else "NotHigher", n])(sum(r[0] > r[2] for r in d["rows"]))})
class pooled:
    """All patients in one pot, against each trial by itself: the two can disagree."""
    def draw(g, x, level):
        R = cut(g, x["rows"], min(level, 1))
        if not R:
            return None
        n, up, high = len(R), sum(F(r[0], r[1]) > F(r[2], r[3]) for r in R), F(sum(r[0] for r in R), sum(r[1] for r in R)) > F(sum(r[2] for r in R), sum(r[3] for r in R))
        if up in (0, n) or (high == (2 * up > n)) and g.random() < .6:
            return None
        return ask(f"{n} trials of different treatments counted how many patients had this side effect: {name(x['title'])}. If all patients of all trials are put in one pot, is the share higher with treatment than in the comparison groups? "
                   "And in how many of the trials by themselves is it higher with treatment?",
                   "/-- a trial: patients with the side effect and all patients, with the treatment and in the comparison group. -/\nstructure Trial where\n  id : Nat\n  treated : Nat\n  ofTreated : Nat\n  compared : Nat\n  ofCompared : Nat\n",
                   f"def table : List Trial := {lean_rows(numbered(R))}\n\nabbrev total (f : Trial → Nat) : Nat := (table.map f).foldl (· + ·) 0\n"
                   "/-- higher with treatment, all patients in one pot. -/\nabbrev Pot : Prop := total (·.compared) * total (·.ofTreated) < total (·.treated) * total (·.ofCompared)\n"
                   "abbrev inTrials : Nat := (table.filter fun a => a.compared * a.ofTreated < a.treated * a.ofCompared).length\n"
                   "/-- higher in one pot, and in exactly n trials. -/\nabbrev Higher (n : Nat) : Prop := Pot ∧ inTrials = n\n/-- not higher in one pot, and higher in exactly n trials. -/\nabbrev NotHigher (n : Nat) : Prop := ¬ Pot ∧ inTrials = n\n",
                   {"Higher": 1, "NotHigher": 1}, {"rows": R})

    def answer(d):
        s = [sum(r[k] for r in d["rows"]) for k in range(4)]
        return [["Higher" if F(s[0], s[1]) > F(s[2], s[3]) else "NotHigher", sum(F(a, n) > F(b, m) for a, n, b, m in d["rows"])]]


OLD = Q.PRACTISED + Q.NEW
PRACTISED = Q.PRACTISED + ("treat", "target", "excess", "lowest_dose", "dose_limit", "proportion", "since", "peak", "changed", "wins", "tightest", "clearest", "survive", "rivals", "places", "unbeaten")
# written down before any run: "near" kinds have a practised relative, "far" ones need a step that no practised kind has
NEAR, FAR = ("full", "correction", "found", "rises"), ("entry", "tips", "impossible", "agree", "reversed_pairs", "matters", "pooled")
NEW = NEAR + FAR


def load_tables(which):
    T = {k: [x for x in v if half(x["id"]) == which] for k, v in json.load(lzma.open(HERE / "fifth-tables.json.xz", "rt")).items()}
    by = collections.defaultdict(dict)               # one side effect in several trials
    for x in T["side effects"]:
        for t, *r in x["rows"]:
            if r[0] + r[2]:
                by[t.lower()][x["id"]] = r
    T["effect"] = [{"id": t, "title": t, "rows": list(v.values())} for t, v in sorted(by.items()) if len(v) >= 3]
    return T


def easy(g, c):
    """Whether to leave a question out because a shortcut happens to give its answer: three in four of those are."""
    from answers import answers, rules
    right = answers(c)
    return any(r in right for r in rules(c).values()) and g.random() < .75


def draw(which, kind, n, seed, level, skip=()):
    g = random.Random(f"{seed}-{which}-{kind}-{level}")
    if kind in Q.PRACTISED:                          # practice on moved numbers, the test on recorded ones, as in the fourth run
        return Q.draw(which, kind, n, seed, level, which == "train", skip)
    if kind == "entry":                              # leaving easy ones out would make "it can't settle it" right nearly always
        return Q.draw(which, kind, n, seed, level, which == "train", skip)
    if kind in Q.NEW:
        C = [c for c in Q.draw(which, kind, 5 * n, seed, level, which == "train", skip) if not easy(g, c)][:n]
        return [{**c, "id": f"{which}-{kind}-{level + 1}-{i:04d}"} for i, c in enumerate(C)]
    k, by, out, seen, misses = KINDS[kind], collections.defaultdict(list), [], set(), 0
    for x in load_tables(which)[k.shape]:
        by[x["id"]].append(x)                        # first the trial, then one of its tables, so no trial dominates
    names = sorted(by)
    while len(out) < n and misses < 4000:
        c = k.draw(g, g.choice(by[g.choice(names)]), level)
        key = c and json.dumps(c["data"])
        if not c or key in seen or re.search(r"\d{7}", c["lean"]) or easy(g, {"kind": kind, **c}):
            misses += 1
            continue
        seen.add(key)
        misses = 0
        out.append({"id": f"{which}-{kind}-{level + 1}-{len(out):04d}", "kind": kind, **c})
    return out


def main(out, practice=150, old=8, new=24, entry=3):
    out.mkdir(parents=True, exist_ok=True)
    save = lambda n, x: (out / n).write_text(json.dumps(x, ensure_ascii=False))
    before = json.loads((HERE / "fourth-questions/test.json").read_text())
    skip = [json.dumps([c["kind"], c["data"], c.get("meets"), c.get("new"), c.get("bound")]) for c in before]
    used = [c["arms"] for n in ("second", "third") for c in json.loads((HERE / f"{n}-challenges/test.json").read_text())]
    skip += [json.dumps(["change", [x[:2] for x in a], None, None, None]) for a in used]
    T = [c for k in PRACTISED + NEW for c in draw("test", k, new if k in NEW else old, SEED, 2, skip)]
    numbers = lambda c: json.dumps([c["kind"], c["data"]])
    of_test = set(map(numbers, T))
    E = {k: draw("train", k, 1, SEED + "-example", 0)[0] for k in KINDS}       # the finished example in every prompt of that kind
    save("examples.json", E)
    of_test |= set(map(numbers, E.values()))
    P = {k: {str(i + 1): [c for c in draw("train", k, practice + entry, SEED, i) if numbers(c) not in of_test] for i in range(3)} for k in PRACTISED}
    save("test.json", T)
    save("entry.json", [c for v in P.values() for i in "13" for c in v[i][:entry]])
    save("practice.json", {k: {i: w[entry:] for i, w in v.items()} for k, v in P.items()})
    for k in PRACTISED + NEW:
        print(k, sum(c["kind"] == k for c in T), [len(v) for v in P.get(k, {}).values()])


if __name__ == "__main__":
    main(Path(sys.argv[1]))
