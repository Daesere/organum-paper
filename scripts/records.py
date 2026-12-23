"""Writes the paper's raw observations as Lean records (Results/Raw/*.lean) from the saved run files.

    python3 scripts/records.py            write them
    python3 scripts/records.py --check    fail if a file on disk differs from what the saved runs give

Only raw inputs are written: registry rows as read, what a model replied, what a seeded draw gave.
Nothing derived (no outcome, no prediction, no score, no verdict that Lean can work out itself).
Every record's intake names its source file by hash and says how the values arose.
"""
import hashlib, json, re, sys
from decimal import Decimal
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
B = ROOT / "benchmarks"
OUT = ROOT / "Results" / "Raw"
DAY = "2026-12-23"


def sha(p):
    return "sha256:" + hashlib.sha256((B / p).read_bytes()).hexdigest()


def intake(source, route):
    return f'{{ source := "{source}", entered := "{DAY}", route := "{route}", submitter := "Daesere" }}'


def module(name, doc, body, imports=("Results.Words",)):
    return "".join(f"import {i}\n" for i in imports) + f"\n/-!\n# {name}\n\n{doc}\nWritten by scripts/records.py; do not edit.\n-/\n\nnamespace Organum.Results\nopen Organum\n\n{body}\n\nend Organum.Results\n"


def lean_str(s):
    return json.dumps(s, ensure_ascii=False)


def balanced(parts):
    """The parts appended two by two, so Lean never nests deeply."""
    if len(parts) == 1:
        return parts[0]
    h = len(parts) // 2
    return f"({balanced(parts[:h])} ++\n  {balanced(parts[h:])})"


# ------------------------------------------------------------- registry rows (Fig. 2)

# results first posted in [CUTS[i], CUTS[i+1]); 23 half-years from 2012 to June 2023 are Fig. 2 Part A
CUTS = ([20080101] + [y * 10000 + m for y in range(2012, 2024) for m in (101, 701)][:24] + [20240701, 20250901, 20260101, 20260701, 20261219])


def rows():
    return [json.loads(l) for l in open(B / "fig2a/rows.jsonl")]


def tables(R):
    return [sorted({r[f] for r in R}) for f in ("phase", "condition", "intervention")]


def period(d):
    d = int(d.replace("-", ""))
    return next(i for i in range(len(CUTS) - 1) if CUTS[i] <= d < CUTS[i + 1])


def trial(r, T):
    lo, hi = Decimal(repr(r["lo"])).normalize(), Decimal(repr(r["hi"])).normalize()
    k = max(0, -lo.as_tuple().exponent, -hi.as_tuple().exponent)
    n = [str(int(x.scaleb(k))) for x in (lo, hi)]
    c = [t.index(r[f]) for t, f in zip(T, ("phase", "condition", "intervention"))]
    return (f"⟨{int(r['nct'][3:])}, {r['results_posted'].replace('-', '')}, {c[0]}, {c[1]}, {c[2]}, "
            f"{n[0]}, {n[1]}, {k}, {'true' if r['kind'] == 'ratio' else 'false'}⟩")


def trials():
    R = rows()
    T = tables(R)
    src, route = sha("fig2a/rows.jsonl"), "fetch:clinicaltrials.gov/api/v2, read by benchmarks/fig2a/extract.py"
    parts, files = [[] for _ in CUTS[1:]], {}
    for r in R:
        parts[period(r["results_posted"])].append(r)
    names = "\n\n".join(f"/-- the {w} classes in the rows, by code. -/\ndef {n} : List String :=\n  [" + ",\n   ".join(map(lean_str, t)) + "]"
                        for n, w, t in (("conditions", "condition", T[1]), ("interventions", "intervention", T[2])))
    assert T[0] == re.findall(r'"([^"]+)"', re.search(r"def phases.*?\]", (ROOT / "Results/Words.lean").read_text(), re.S)[0])
    defs = []
    for i, P in enumerate(parts):
        chunks = [P[j:j + 100] for j in range(0, len(P), 100)]     # short lists: Lean reads long ones slowly
        value = balanced(["[" + ",\n   ".join(trial(r, T) for r in c) + "]" for c in chunks])
        defs.append(f"/-- the {len(P)} trials whose results were first posted from {CUTS[i]} to before {CUTS[i + 1]}. -/\n"
                    f"def trials{i} : Record (List Trial) :=\n  {{ value :=\n  {value},\n    intake := {intake(src, route)} }}")
    k, cur = 0, []
    groups = []
    for d in defs:                                # Organum takes files under 100 KB
        if cur and sum(len(x.encode()) for x in cur) + len(d.encode()) > 90000:
            groups.append(cur); cur = []
        cur.append(d)
    groups.append(cur)
    for k, g in enumerate(groups):
        files[f"Trials{k}"] = module(f"Results.Raw.Trials{k}", "ClinicalTrials.gov entries as read on 2026-12-18.", (names + "\n\n" if k == 0 else "") + "\n\n".join(g))
    return files


# ------------------------------------------------------------- model replies and draws (Fig. 2)

def read(p):
    return json.loads((B / p).read_text())


def record(name, doc, typ, items, source, route, chunk=100):
    chunks = [items[j:j + chunk] for j in range(0, len(items), chunk)]
    return (f"/-- {doc} -/\ndef {name} : Record (List {typ}) :=\n  {{ value :=\n  "
            + balanced(["[" + ", ".join(c) + "]" for c in chunks]) + f",\n    intake := {intake(source, route)} }}")


def reply(n, v):
    p = Decimal(repr(v["p"])).scaleb(3)
    usd = Decimal(repr(round(v["usd"], 10))).scaleb(8)
    assert p == int(p) and usd == int(usd), (n, v)
    return f"⟨{int(n[3:])}, {int(p)}, {'true' if v['recognised'] else 'false'}, {int(usd)}⟩"


def fig2_ids():
    R = rows()
    dev = set(read("runs/fig2a-dev/dev30.json"))
    locked = [r["nct"] for r in R if r["results_posted"] >= "2026-07-01"]
    partb = sorted(r["nct"] for r in R if r["results_posted"] >= "2025-09-01" and r["nct"] not in dev)
    return dev, locked, partb


def replies():
    dev, locked, partb = fig2_ids()
    S, P = read("runs/fig2a/stated/stated.json"), read("runs/fig2a-past/stated/stated.json")
    reg, comp = read("runs/fig2a/reg.json"), read("runs/fig2a-past/completion.json")
    f1, f2 = read("runs/fig2a-opus/split.json")["folds"], read("runs/fig2a-past/opus.json")["predictions"]
    assert set(S) == set(locked) == set(reg) == set(f1) and set(P) == set(partb) == set(comp) == set(f2)
    prompt = "sha256:" + hashlib.sha256((B / "fig2a/stated.md").read_bytes()).hexdigest()
    said = "output: {} (claude CLI), prompt " + prompt + "; the model run was not repeated by Lean"
    drawn = "draw: folds from Python random.Random({}).shuffle"
    return {"Replies": module("Results.Raw.Replies", "What the models replied, and the seeded draws, for Fig. 2.", "\n\n".join([
        record("statedLocked", "what Opus 5.5 answered on the 185 locked test trials, in the order of the trials.", "Reply",
               [reply(n, S[n]) for n in locked], sha("runs/fig2a/stated/stated.json"), said.format("claude-opus-5-5")),
        record("statedPast", "what Opus 4.6 answered on the 460 Part B trials, in the order of the trials.", "Reply",
               [reply(n, P[n]) for n in partb], sha("runs/fig2a-past/stated/stated.json"), said.format("claude-opus-4-6")),
        record("registryLocked", "the registry regression's predictions for the 185 locked test trials, in units of 10⁻¹⁸.", "Nat",
               [str(int(Decimal(repr(reg[n]["p"])).scaleb(18))) for n in locked], sha("runs/fig2a/reg.json"),
               "output: scikit-learn logistic regression, benchmarks/fig2a/arms.py; not proved"),
        record("promptTrials", "the 30 trials the stated prompt was developed on, by registry number.", "Nat",
               [str(int(n[3:])) for n in sorted(dev)], sha("runs/fig2a-dev/dev30.json"), "draw: benchmarks/fig2a, development round"),
        record("completedPast", "the month (yyyymm) in which each Part B trial reached primary completion.", "Nat",
               [comp[n][:7].replace("-", "") for n in partb], sha("runs/fig2a-past/completion.json"),
               "fetch:clinicaltrials.gov/api/v2, primary completion date, snapshot 2026-12-18"),
        record("foldsLocked", "the half each of the 185 trials was drawn into.", "Nat",
               [str(f1[n]) for n in locked], sha("runs/fig2a-opus/split.json"), drawn.format(20261222)),
        record("foldsPast", "the half each Part B trial was drawn into.", "Nat",
               [str(f2[n]["fold"]) for n in partb], sha("runs/fig2a-past/opus.json"), drawn.format(20261223)),
    ]))}


# ------------------------------------------------------------- values for Lean to check

def outs():
    """Predictions worked out here only as candidates: a theorem in Results/ checks each list."""
    sys.path.insert(0, str(B / "fig2a"))
    from retest import predict
    from arms import load
    from opus_in_organum import adjusted
    _, locked, partb = fig2_ids()
    R = {r["nct"]: r for r in rows()}
    base = read("runs/fig2a/base.json")
    old, _ = load(str(B / "fig2a/rows.jsonl"), "2026-07-01")
    older, _ = load(str(B / "fig2a/rows.jsonl"), "2025-09-01")
    fr = lambda f: f"({f.numerator}, {f.denominator})"

    S, F = read("runs/fig2a/stated/stated.json"), read("runs/fig2a-opus/split.json")["folds"]
    past = read("runs/fig2a-past/opus.json")["predictions"]

    def carried(n, same_frame):
        fit = [(Fraction(str(S[m]["p"])), int(R[m]["excludes_null"])) for m in locked
               if F[m] != F[n] and (not same_frame or S[m]["recognised"] is S[n]["recognised"])]
        return adjusted(fit, Fraction(str(S[n]["p"])))
    pooled, framed = ({n: carried(n, k) for n in locked} for k in (False, True))

    def lit(name, doc, xs):
        chunks = [xs[j:j + 60] for j in range(0, len(xs), 60)]
        return f"/-- {doc} -/\ndef {name} : List Rat := List.map ratio\n  " + balanced(["[" + ", ".join(c) + "]" for c in chunks])
    return {"Predictions": module("Results.Raw.Predictions",
        "Not observations: predictions written out so that the scores need not work them out again.\nEach list is proved equal to its definition where it is used.", "\n\n".join([
        lit("baseLockedOut", "the base rates for the 185 locked test trials.", ["(" + base[n]["exact"].replace("/", ", ") + ")" for n in locked]),
        lit("shrunkLockedOut", "the shrunk rates for the same trials.", [fr(predict(old, R[n], 50)["p"]) for n in locked]),
        lit("carriedLockedOut", "Opus 5.5 carried inside Organum on the 185, all trials as one frame.", [fr(pooled[n]) for n in locked]),
        lit("framedLockedOut", "the same, with recognised and unrecognised trials as separate frames.", [fr(framed[n]) for n in locked]),
        lit("insidePastOut", "Opus 4.6 inside Organum on the Part B trials.",
            ["(" + past[n]["exact"].replace("/", ", ") + ")" for n in partb]),
        lit("shrunkPastOut", "the shrunk rates for the Part B trials, from trials posted before September 2025.",
            [fr(predict(older, R[n], 50)["p"]) for n in partb])]))}


def main(check):
    files = {**trials(), **replies(), **outs()}
    OUT.mkdir(parents=True, exist_ok=True)
    bad = []
    for n, t in files.items():
        f = OUT / f"{n}.lean"
        if check:
            if not f.exists() or f.read_text() != t:
                bad.append(str(f))
        else:
            f.write_text(t)
    if bad:
        sys.exit("not what the saved runs give: " + ", ".join(bad))
    print(len(files), "record files", "match the saved runs" if check else "written")


if __name__ == "__main__":
    main("--check" in sys.argv)
