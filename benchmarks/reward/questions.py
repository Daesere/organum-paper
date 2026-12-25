"""Training-reward test: draw questions, and let Lean's kernel mark every possible answer. 

    python questions.py draw SET LEVEL N SEED OUT     writes OUT.lean and OUT.draft.json
    python questions.py prove OUT                     compiles OUT.lean; only then is OUT.json written

SET is train or test: a trial is only ever in one of them (by a hash of its number), so the test questions use
trials that the trained model has never seen. OUT.lean has one theorem per question, which states the verdict of
EVERY possible answer, right and wrong; `right` in OUT.json lists the ones it marks true.
Records get plain codes R01, R02, ... so that a right answer can't be marked wrong for how a trial id is written.
"""
import collections, hashlib, json, os, random, subprocess, sys
from fractions import Fraction as Fr
from pathlib import Path

FIG2B = Path(__file__).resolve().parents[1] / "fig2b"
sys.path.insert(0, str(FIG2B))
from reference import SCORE, lean_arm, works  # noqa: E402
from scale import P, en_cond, passes  # noqa: E402

LEVELS = {"easy": (8, 2), "middle": (16, 3), "hard": (32, 4)}   # records shown, conditions besides "works"
GRID = [("measuredWithin", lambda g: [g.choice(["12", "24", "26", "52"])]),
        ("admitsAge", lambda g: [g.choice(["65", "70", "75"])]),
        ("aeAtMost", lambda g: [g.choice(["nausea", "headache", "diarrhoea"]), g.choice(["1/20", "1/10", "3/20"])]),
        ("compSaeAtMost", lambda g: [g.choice(["1/50", "1/20", "1/10"])]),
        ("saeNoWorseThan", lambda g: [g.choice(["0", "1/100", "1/50"])])]
NONE_SHARE = 0.15            # share of questions where no record qualifies

RANKS = 4                    # the right answer is equally often the 1st to 4th lowest among the records that work, so that
                             # "take the lowest that works" can't pass for reasoning (it was right on 61-79% without this)


def split(nct):
    return "test" if int(hashlib.sha256(nct.encode()).hexdigest(), 16) % 2 else "train"


def usable():
    A = [json.loads(line) for line in open(FIG2B / "arms-v2.jsonl")]
    return [r for r in A if r["sae_counts"] and r["comparator_sae_counts"]]


def cell(v):
    return "" if v is None else f"{v:g}"


def table(pool):
    rows = ["id | works | serious | comparison serious | weeks | min age | max age | nausea % | headache % | diarrhoea %"]
    for r in pool:
        ae = []
        for t in ("nausea", "headache", "diarrhoea"):
            if r["named_aes"] is None:
                ae.append("no table")
            elif t in r["named_aes"]:
                ae.append(f"{100 * Fr(str(r['named_aes'][t])).__float__():.6g}")
            else:
                ae.append("" if r["ae_threshold"] is None else f"below {r['ae_threshold']:g}" if r["ae_threshold"] else "0")
        fav = {True: "yes", False: "no", None: ""}[r["favours_drug"]]
        rows.append(" | ".join([r["code"], fav, "%d/%d" % tuple(r["sae_counts"]), "%d/%d" % tuple(r["comparator_sae_counts"]),
                                cell(r["weeks"]), cell(r["min_age_years"]), cell(r["max_age_years"]), *ae]))
    return "\n".join(rows)


RULES = """Below are records of real clinical trials. Each row is one drug arm, compared with its comparison arm.
- works: yes means the trial showed that the drug did better.
- serious: patients with a serious health problem / patients at risk. The share is the first divided by the second.
- weeks: when the result was measured. An empty cell never meets a condition on weeks.
- min age, max age: the ages the trial accepted. An empty cell means no limit.
- nausea, headache, diarrhoea: percent of patients. "below 5" means the trial only says it was under 5%,
  which meets a condition only if the limit is 5% or more. "no table" or an empty cell never meets a condition."""
END = """Work it out briefly. End with one line: ANSWER: followed by the record's id, or NONE if no record qualifies."""


def draw(R, level, g):
    n, k = LEVELS[level]
    want_none = g.random() < NONE_SHARE
    skip = g.randrange(RANKS)      # how many working records with a lower share fail another condition
    while True:
        pool = [dict(r) for r in g.sample(R, n)]
        for i, r in enumerate(pool, 1):
            r["code"] = f"R{i:02d}"
        conds = [("works", [])] + [(c, f(g)) for c, f in g.sample(GRID, k)]
        ok = [r for r in pool if passes(conds, r, pool)]
        if want_none and not ok:
            return pool, conds, []
        s = SCORE["lowSae"]
        if not want_none and len(ok) >= 2:      # with one record left, the ranking would test nothing
            best = max(map(s, ok))              # s is minus the share, so the lowest share scores highest
            right = [r["code"] for r in ok if s(r) == best]
            if len(right) < len(ok) and sum(works(r) and s(r) > best for r in pool) == skip:
                return pool, conds, right


def draw_set(which, level, n, seed, out):
    g, R = random.Random(f"{seed}-{which}-{level}"), [r for r in usable() if split(r["nct"]) == which]
    Q, L = [], ["import Lewis2026", "open Organum", "set_option maxRecDepth 100000", "namespace Organum.RewardTest", ""]
    base = collections.Counter()
    for i in range(n):
        pool, conds, right = draw(R, level, g)
        ask = ("Pick the record with the lowest serious share, among those that meet all of these: "
               + "; ".join(en_cond(c, a) for c, a in conds) + ". If no record qualifies, the answer is NONE.")
        ask = (ask.replace(" (favours_drug is true)", "").replace(" (from the counts)", "")
               .replace(" (not listed = below the trial's reporting threshold; no event table = fails)", "")
               .replace(" (unknown age limits = no limit)", "").replace("serious adverse event share", "serious share"))
        codes = [r["code"] for r in pool]
        nm = f"q{i:04d}"
        arms = []
        for r in pool:                      # the same record as in the paper, under its code
            arms.append(lean_arm(r).replace(json.dumps(f'{r["nct"]}|{r["arm"]}'), json.dumps(r["code"]), 1))
        verdicts = [c in right for c in codes]
        L += [f"def {nm} : List ArmRecord := [" + ",\n  ".join(arms) + "]",
              f"/-- the question: {ask} -/",
              f"def {nm}_ok (answer : String) : Bool := if answer = \"NONE\" then abstainRight {nm} {P(conds)}",
              f"  else pickBestId {nm} {P(conds)} ArmRecord.lowSae answer",
              "/-- the verdict on every possible answer. -/",
              f"theorem {nm}_verdicts : {json.dumps(codes + ['NONE'])}.map {nm}_ok =",
              f"  [{', '.join('true' if v else 'false' for v in verdicts + [not right])}] := by decide +kernel", ""]
        w = [r for r in pool if works(r)]
        s = SCORE["lowSae"]
        lazy = {"lowest share of all": max(pool, key=s)["code"], "lowest share that works": max(w, key=s)["code"] if w else "NONE",
                "always NONE": "NONE", "first row": "R01"}
        base.update(k for k, v in lazy.items() if v in (right or ["NONE"]))
        Q.append({"id": nm, "prompt": f"{RULES}\n\n{table(pool)}\n\n{ask}\n{END}", "right": right or ["NONE"],
                  "answers": codes + ["NONE"], "trials": [f'{r["nct"]}|{r["arm"]}' for r in pool]})
    L.append("end Organum.RewardTest")
    Path(out + ".draft.json").write_text(json.dumps(Q, indent=1))
    Path(out + ".lean").write_text("\n".join(L))
    chars = sum(len(q["prompt"]) for q in Q) / n
    print(which, level, n, "questions;", len(R), "records in this half; prompt", round(chars), "characters; lazy rules right:",
          {k: f"{v}/{n}" for k, v in base.items()})


def prove(out):
    """Lean checks every verdict, and that nothing beyond its three standard axioms is used."""
    root, lean = FIG2B.parents[1], Path(out + ".lean").resolve()
    text, n = lean.read_text(), len(json.loads(Path(out + ".draft.json").read_text()))
    checked = lean.with_suffix(".axioms.lean")
    checked.write_text(text + "".join(f"\n#print axioms Organum.RewardTest.q{i:04d}_verdicts" for i in range(n)) + "\n")
    r = subprocess.run(["lake", "env", "lean", str(checked)], cwd=root, capture_output=True, text=True)
    checked.unlink()
    good = sum(l.endswith("depends on axioms: [propext, Classical.choice, Quot.sound]") for l in r.stdout.splitlines())
    if r.returncode or good != n:
        sys.exit(f"Lean did not accept {out}: {good} of {n}\n{(r.stdout + r.stderr)[:2000]}")
    os.replace(out + ".draft.json", out + ".json")
    print(f"{out}: Lean proved the verdicts of {n} questions")


if __name__ == "__main__":
    if sys.argv[1] == "draw":
        draw_set(sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5], sys.argv[6])
    else:
        prove(sys.argv[2])
