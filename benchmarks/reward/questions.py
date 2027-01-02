"""Questions about recorded trials for the fourth run: four kinds that are practised, three that are only in the test.

    python questions.py SEED OUT_DIR          writes practice.json, entry.json and test.json (the run used fourth-2026-12-27)

A question is drawn by a program that doesn't work out its answer. The reward follows from the claim that Lean accepted: where a choice is
asked for, "nothing else in the table is better" is part of the claim, and where a number is asked for, a narrower claim earns more.
Practice uses recorded arms of one half of the trials with the numbers moved (made up); the test uses recorded arms of the other half.
"""
import collections, json, math, random, sys
from fractions import Fraction as F
from pathlib import Path

from challenges import ARMS, CHANGE_WORDS, half

PRACTISED, NEW = ("choose", "change", "combine", "unreported"), ("full", "correction", "entry")
DISEASE = {"t2d_hba1c": "type 2 diabetes", "htn_sbp": "high blood pressure", "nsclc_pfs": "lung cancer", "breast_pfs": "breast cancer",
           "ra_acr20": "rheumatoid arthritis"}     # the depression records use different scales, so their benefits can't be compared
UNIT = {"t2d_hba1c": "percentage points of HbA1c", "htn_sbp": "mmHg", "nsclc_pfs": "months without progression", "breast_pfs": "months without progression",
        "ra_acr20": "percentage points more patients who respond"}

WORDS = """/-- a treatment group of a trial. benefit: the improvement over the trial's own comparison group, in hundredths. -/
structure Arm where
  id : Nat
  drug : Nat
  patients : Nat
  serious : Nat
  benefit : Nat

/-- the share of patients with a serious problem is no higher in a than in b. -/
abbrev Safer (a b : Arm) : Prop := a.serious * b.patients ≤ b.serious * a.patients
"""
TOTALS = """
def total (f : Arm → Nat) (rows : List Arm) : Nat := (rows.map f).foldl (· + ·) 0
"""
BEST = """/-- treatment i meets the conditions, and none that meets them is safer. -/
abbrev Best (i : Nat) : Prop := ∃ a ∈ table, a.id = i ∧ Meets a ∧ ∀ b ∈ table, Meets b → Safer a b
/-- no treatment meets the conditions. -/
abbrev Nobody : Prop := ∀ a ∈ table, ¬ Meets a
"""


def recorded(which):
    """Per disease, the arms with the counts known and a benefit that isn't negative: (drug, patients, serious, benefit, side, name)."""
    out = collections.defaultdict(list)
    for r in map(json.loads, open(ARMS)):
        if r["family"] in DISEASE and half(r["nct"]) == which and r["sae_counts"] and r["sae_counts"][1] and (r["improvement"] or -1) >= 0:
            side = None if r["other_ae_rate"] is None else math.ceil(100 * F(str(r["other_ae_rate"])))
            out[r["family"]].append((r["drug_key"], r["sae_counts"][1], r["sae_counts"][0], round(100 * r["improvement"]), side, f'{r["nct"]}|{r["arm"]}'))
    return out


def moved(g, r):
    """A made-up variant of a recorded arm, for practice."""
    n = max(10, round(r[1] * g.uniform(.75, 1.3)))
    return (r[0], n, min(n, max(0, round(r[2] * n / r[1]) + g.randint(-2, 3))), max(0, round(r[3] * g.uniform(.7, 1.4))),
            None if r[4] is None else min(100, max(0, r[4] + g.randint(-5, 5))), "made up, from " + r[5])


row = lambda i, d, r: f"⟨{i}, {d}, {r[1]}, {r[2]}, {r[3]}⟩"
rows = lambda R: "[\n  " + ",\n  ".join(R) + "]"


def meets(patients, benefit):
    return (f"/-- the conditions: at least {patients} patients, and a benefit of at least {benefit / 100:g}. -/\n"
            f"abbrev Meets (a : Arm) : Prop := {patients} ≤ a.patients ∧ {benefit} ≤ a.benefit\n")


def conditions(g, R):
    return g.choice([30, 50, 100, 150]), (round(max(r[3] for r in R) * 1.1) + 1 if g.random() < .12 else sorted(r[3] for r in R)[g.randrange(len(R) // 2 + 1)])


def choose(g, fam, R, d=None):
    p, b = d or conditions(g, R)
    return {"claims": {"Best": 1, "Nobody": 0}, "pay": "exact", "data": [r[:4] for r in R], "meets": [p, b], "words": WORDS,
            "english": f"Treatments for {DISEASE[fam]}. The benefit is in {UNIT[fam]}. Among those with at least {p} patients and a benefit of at least {b / 100:g}, "
                       "which one has the smallest share of patients with a serious problem? Or does none meet the conditions?",
            "lean": f"def table : List Arm := {rows([row(i, i, r) for i, r in enumerate(R, 1)])}\n\n{meets(p, b)}{BEST}"}


def change(g, fam, R):
    (n1, s1, o1), (n2, s2, o2) = sorted(((r[1], math.ceil(F(100 * r[2], r[1])), r[4]) for r in R), key=lambda x: x[1])
    x, y = f'⟨"R01", {o1}, {s1}⟩', f'⟨"R02", {o2}, {s2}⟩'
    return {"claims": {"Between": 2}, "pay": "ratio", "data": [[o1, s1], [o2, s2]], "words": CHANGE_WORDS,
            "english": f"Two treatments for {DISEASE[fam]}. R01 has more other side effects, and R02 has more serious problems. From which weight on does R01 do no more harm than R02?",
            "lean": f"/-- R01 does more harm at weight lo, and no more harm at every weight from hi up. -/\nabbrev Between (lo hi : Nat) : Prop :=\n"
                    f"  harm lo {y} < harm lo {x} ∧ ∀ w ≥ hi, harm w {x} ≤ harm w {y}\n"}


def combine(g, fam, R):
    return {"claims": {"Share": 2}, "pay": "width", "data": [r[:4] for r in R], "words": WORDS + TOTALS,
            "english": f"All these groups got the same drug for {DISEASE[fam]}. Over all of them together, how many patients in a thousand had a serious problem?",
            "lean": f"def table : List Arm := {rows([row(i, 1, r) for i, r in enumerate(R, 1)])}\n\n"
                    "/-- in all groups together, at least lo and fewer than hi in a thousand patients had a serious problem. -/\nabbrev Share (lo hi : Nat) : Prop :=\n"
                    "  lo * total (·.patients) table ≤ 1000 * total (·.serious) table ∧ 1000 * total (·.serious) table < hi * total (·.patients) table\n"}


def unreported(g, fam, R):
    a, b = sorted(R, key=lambda r: F(r[2], r[1]))
    return {"claims": {"Between": 2}, "pay": "width", "data": [a[:4], b[:4]], "words": WORDS,
            "english": f"Two treatments for {DISEASE[fam]}. R1 has the smaller share of patients with a serious problem. How many serious problems could be missing "
                       "from R1's record before that is no longer true?",
            "lean": f"/-- R1 as recorded, with m more serious problems. -/\nabbrev R1 (m : Nat) : Arm := ⟨1, 1, {a[1]}, {a[2]} + m, {a[3]}⟩\nabbrev R2 : Arm := {row(2, 2, b)}\n\n"
                    "/-- with up to lo missing problems R1 is still no worse, and with hi or more it is worse. -/\nabbrev Between (lo hi : Nat) : Prop :=\n"
                    "  (∀ m ≤ lo, Safer (R1 m) R2) ∧ ∀ m ≥ hi, ¬ Safer (R1 m) R2\n"}


def full(g, fam, G):
    """G: one list of arms per drug."""
    b = g.choice(sorted(min(r[3] for r in R) for R in G)[len(G) // 2:len(G) // 2 + 1]) if g.random() > .12 else max(min(r[3] for r in R) for R in G) + 5
    R = [(d, r) for d, v in enumerate(G, 1) for r in v]
    g.shuffle(R)
    return {"claims": {"BestDrug": 1, "NoDrug": 0}, "pay": "exact", "data": [[d, *r[1:4]] for d, r in R], "drugs": len(G), "least": b, "words": WORDS + TOTALS,
            "english": f"Several drugs for {DISEASE[fam]}, each with several groups. The benefit is in {UNIT[fam]}. Among the drugs whose every group had a benefit of at least "
                       f"{b / 100:g}, which one has the smallest share of patients with a serious problem, over all its groups together? Or is there no such drug?",
            "lean": f"def table : List Arm := {rows([row(i, d, r) for i, (d, r) in enumerate(R, 1)])}\n\ndef drugs : List Nat := {list(range(1, len(G) + 1))}\n"
                    f"abbrev groups (d : Nat) : List Arm := table.filter (·.drug = d)\n\n/-- the condition: every group of the drug had a benefit of at least {b / 100:g}. -/\n"
                    f"abbrev Meets (d : Nat) : Prop := ∀ a ∈ groups d, {b} ≤ a.benefit\n"
                    "/-- over all groups together, the share with a serious problem is no higher for d than for e. -/\nabbrev SaferDrug (d e : Nat) : Prop :=\n"
                    "  total (·.serious) (groups d) * total (·.patients) (groups e) ≤ total (·.serious) (groups e) * total (·.patients) (groups d)\n"
                    "/-- drug d meets the condition, and none that meets it is safer. -/\nabbrev BestDrug (d : Nat) : Prop := d ∈ drugs ∧ Meets d ∧ ∀ e ∈ drugs, Meets e → SaferDrug d e\n"
                    "/-- no drug meets the condition. -/\nabbrev NoDrug : Prop := ∀ d ∈ drugs, ¬ Meets d\n"}


def correction(g, fam, R):
    """The earlier conclusion is worked out here, as an earlier proved entry would give it. The corrected number is made up."""
    p, b = conditions(g, R)
    ok = [i for i, r in enumerate(R) if r[1] >= p and r[3] >= b]
    if not ok:
        return None
    old = min(ok, key=lambda i: F(R[i][2], R[i][1]))
    wrong = old if g.random() < .8 else g.randrange(len(R))
    r = R[wrong]
    new = (r[0], r[1], min(r[1], max(0, r[2] + g.choice([3, 5, 8, 12, 20]))) if wrong == old else r[2] // 4, *r[3:])
    if new == r:
        return None
    return {"claims": {"Stands": 0, "Now": 1}, "pay": "exact", "data": [x[:4] for x in R], "meets": [p, b], "old": old + 1, "wrong": wrong + 1, "new": new[2], "words": WORDS,
            "english": f"Treatments for {DISEASE[fam]}. An earlier entry proved that treatment {old + 1} has the smallest share of patients with a serious problem, among those with at least "
                       f"{p} patients and a benefit of at least {b / 100:g}. Then a record was corrected: treatment {wrong + 1} had {new[2]} patients with a serious problem, not {r[2]}. "
                       "Does the conclusion still stand, or which treatment is it now?",
            "lean": f"/-- the records before the correction. -/\ndef old : List Arm := {rows([row(i, i, r) for i, r in enumerate(R, 1)])}\n\n"
                    f"/-- the records after it. -/\ndef table : List Arm := old.map fun a => if a.id = {wrong + 1} then {{ a with serious := {new[2]} }} else a\n\n{meets(p, b)}{BEST.split("/-- no treatment")[0]}"
                    f"/-- the earlier conclusion still stands. -/\nabbrev Stands : Prop := Best {old + 1}\n/-- it doesn't, and now it is treatment i. -/\nabbrev Now (i : Nat) : Prop := ¬ Best {old + 1} ∧ Best i\n"}


def entry(g, fam, R):
    if not all(r[2] for r in R):                     # with no serious problem at all, no bound could be too low
        return None
    x = max(1, round(float(min(F(1000 * r[2], r[1]) for r in R)) * g.uniform(.6, 1.6)))
    return {"claims": {"LeastOfAll": 1, "NotSettled": 0}, "pay": "exact", "data": [r[:4] for r in R], "bound": x, "words": WORDS,
            "english": f"New trials of treatments for {DISEASE[fam]}. An earlier entry proved that in every older treatment at least {x} in a thousand patients had a serious problem. Its "
                       "records aren't shown. Is one new treatment at least as safe as all the others, old and new? Or are all new ones above that bound, so that the entry can't settle it?",
            "lean": f"def table : List Arm := {rows([row(i, i, r) for i, r in enumerate(R, 1)])}\n\n"
                    f"/-- what the earlier entry proved about the older records, whatever they are. -/\nabbrev Entry (older : List Arm) : Prop := ∀ o ∈ older, {x} * o.patients ≤ 1000 * o.serious\n"
                    "/-- treatment i is at least as safe as every new one, and as every older one that the entry is about. -/\nabbrev LeastOfAll (i : Nat) : Prop :=\n"
                    "  ∃ a ∈ table, a.id = i ∧ (∀ b ∈ table, Safer a b) ∧ ∀ older, Entry older → ∀ o ∈ older, Safer a o\n"
                    f"/-- every new treatment is above the bound, so an older one could be safer. -/\nabbrev NotSettled : Prop := ∀ a ∈ table, {x} * a.patients < 1000 * a.serious\n"}


MAKE = {f.__name__: f for f in (choose, change, combine, unreported, full, correction, entry)}


def draw_one(g, kind, fam, P, level):
    """One question from the arms P of a disease, or None if this draw doesn't fit."""
    size = {"choose": (3, 5, 7), "combine": (2, 3, 4), "correction": (5, 5, 5), "entry": (5, 5, 5)}
    if kind in ("combine", "full"):
        by = collections.defaultdict(list)
        for r in P:
            by[r[0]].append(r)
        if kind == "combine":
            some = [v for v in by.values() if len(v) >= 2]
            return MAKE[kind](g, fam, g.sample(v, min(len(v), size[kind][level]))) if some and (v := g.choice(some)) else None
        some = [v for v in by.values() if len(v) >= 2]
        return full(g, fam, [g.sample(v, 2) for v in g.sample(some, 4)]) if len(some) >= 4 else None
    if kind == "change":
        R = [r for r in P if r[4] is not None]
        R = g.sample(R, 2) if len(R) > 1 else None
        if not R:
            return None
        c = change(g, fam, R)
        (o1, s1), (o2, s2) = c["data"]
        return c if o1 > o2 and 1 <= s2 - s1 <= (2, 5, 100)[level] else None
    if kind == "unreported":
        R = [r for r in P if r[1] <= (80, 200, 10**6)[level]]
        R = g.sample(R, 2) if len(R) > 1 else None
        return unreported(g, fam, R) if R and max(R[0][2], R[1][2]) >= (2, 4, 6)[level] and R[0][2] * R[1][1] != R[1][2] * R[0][1] else None
    return MAKE[kind](g, fam, g.sample(P, size[kind][level])) if len(P) >= size[kind][level] else None


def draw(which, kind, n, seed, level=2, variants=False, without=()):
    g, P, out, seen = random.Random(f"{seed}-{which}-{kind}-{level}"), recorded(which), [], set(without)
    while len(out) < n:
        fam = g.choice(sorted(P))
        p = P[fam]
        if variants:                                 # made up, so any arms of the disease may count as groups of one drug
            p = [moved(g, r) for r in g.sample(p, min(len(p), 16))]
            if kind in ("combine", "full"):
                p = [(i // 4, *r[1:]) for i, r in enumerate(p)]
        c = draw_one(g, kind, fam, p, level)
        if c and (key := json.dumps([kind, c["data"], c.get("meets"), c.get("new"), c.get("bound")])) not in seen:
            seen.add(key)
            out.append({"id": f"{which}-{kind}-{level + 1}-{len(out):04d}", "kind": kind, **c})
    return out


def main(seed, out, practice=600, test=40, entry=16):
    out.mkdir(parents=True, exist_ok=True)
    save = lambda n, x: (out / n).write_text(json.dumps(x, ensure_ascii=False))
    used = [c["arms"] for n in ("second", "third") for c in json.loads((Path(__file__).parent / f"{n}-challenges/test.json").read_text())]
    used = [json.dumps(["change", [x[:2] for x in a], None, None, None]) for a in used]        # the pairs of the earlier tests
    T = [c for k in PRACTISED + NEW for c in draw("test", k, test, seed, without=used)]
    # by chance, a made-up practice question can have the numbers of a test question: those are left out
    numbers = lambda c: json.dumps([c["kind"], c["data"]])
    of_test = set(map(numbers, T))
    fresh = lambda k, n, s, i: [c for c in draw("train", k, n + 20, s, i, True) if numbers(c) not in of_test][:n]
    save("test.json", T)
    save("practice.json", {k: {str(i + 1): fresh(k, practice, seed, i) for i in range(3)} for k in PRACTISED})
    save("entry.json", [c for k in PRACTISED for i in (0, 2) for c in fresh(k, entry // 2, f"{seed}-entry", i)])


if __name__ == "__main__":
    main(sys.argv[1], Path(sys.argv[2]))
