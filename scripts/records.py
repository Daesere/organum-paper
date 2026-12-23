"""Writes the paper's raw observations as Lean records (Results/Raw/*.lean) from the saved run files.

    python3 scripts/records.py            write them
    python3 scripts/records.py --check    fail if a file on disk differs from what the saved runs give

Only raw inputs are written: registry rows as read, what a model replied, what a seeded draw gave.
Nothing derived (no outcome, no prediction, no score, no verdict that Lean can work out itself).
Every record's intake names its source file by hash and says how the values arose.
"""
import hashlib, json, re, sys
from decimal import Decimal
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
CUTS = ([20080101] + [y * 10000 + m for y in range(2012, 2024) for m in (101, 701)][:24] + [20240701, 20250901, 20260701, 20261219])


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
    n = len(parts)
    return files, len(groups)


def main(check):
    files, _ = trials()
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
