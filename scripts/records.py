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


def shas(folder):
    """One hash for a folder of replies: of the hashes of its files, in name order."""
    return "sha256:" + hashlib.sha256("".join(f"{p.name} {hashlib.sha256(p.read_bytes()).hexdigest()}\n" for p in sorted((B / folder).glob("*.json"))).encode()).hexdigest()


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


# ------------------------------------------------- why claims failed in Fig. 1

def causes():
    """The labels of the 114 claims, what the run gave for each, and the draw. Papers in the order of their folders."""
    kind = {"data": "record", "weaker": "weaker", "weaker-mark": "weakerByMark", "else": "different", "stronger": "stronger",
            "cannot": "wronglyNotStated", "cannot-be-stated": "wronglyNotStated", "mark": "wrongMark", "notcompiled": "notCompiled"}
    place = {"-": "used", "out": "unused", "doc": "comment"}
    test = {"yes": "whole", "part": "part", "no": "none"}
    answer = {"proved": "proved", "negation proved": "negationProved", "not stated": "notStated", None: "nothing"}
    b = lambda x: "true" if x else "false"
    found, run = read("fig1-failures/results.json"), {}
    sys.path.insert(0, str(B / "audit-fig1"))
    import build
    for x in build.judged():
        run.setdefault(x["paper"], []).append(x)
    O, L = [], []
    for pid, claims in run.items():
        o, l = [], []
        for x in claims:
            g, h = x["gate"], x["headline"]
            both = lambda f: bool(g and h and g["verdict"] and h["verdict"] and f(g) and f(h))
            status = (x["entry"] or {}).get("status") if g else None
            o.append(f"⟨.{answer[status]}, {b(both(lambda j: j['passes']))}, {b(both(lambda j: j['verdict']['theorem']['faithful']))}⟩")
            key = f"{pid}:{x['pos']}"
            if key in found["passed28"]:
                l.append(f"⟨.{test[found['passed28'][key]]}, none⟩")
                continue
            r = found["rows"][key]
            also = [kind[k.split("(")[0]] for k in r["other"].split(",") if k and "(mistaken)" not in k]
            l.append(f"⟨.{test[r['crit']]}, some ⟨.{kind[r['main']]}, [{', '.join('.' + k for k in also)}], .{place[r['flag']]}, {b(r['better'] == 'y')}, .{r['sm'].split()[-1]}⟩⟩")
        O.append(f"[{', '.join(o)}]")
        L.append(f"[{', '.join(l)}]")
    t = read("test.json")
    drawn = read("test-drawn.json")
    lost = sum(read(f"runs/fig1/papers/{p['id']}/result.json")["status"] == "outside frame" for p in t["papers"])
    body = ("/-- how the papers were drawn. -/\ndef draw : Record Draw :=\n  { value := "
            f"⟨{len(t['unfetchable'])}, {len(drawn['papers'])}, {t['skipped_no_claim_count']}, {len(t['papers'])}, {lost}⟩"
            f",\n    intake := {intake(sha('test-drawn.json') + '; ' + sha('test.json'), 'draw: OpenAlex sample, seed ' + str(t['seed']) + '; lists kept by the run')} }}\n\n"
            "/-- what the run gave for each claim, paper by paper. -/\ndef outcomes : Record (List (List Outcome)) :=\n  { value := [\n  " + ",\n  ".join(O)
            + f"],\n    intake := {intake(sha('runs/fig1/manifest.json') + '; papers/*/{result,judge,judge-headline}.json beside it', 'output: the reader and the two judge models named in the manifest; not repeated by Lean')} }}\n\n"
            "/-- the labels of the same claims, in the same order. -/\ndef labels : Record (List (List Label)) :=\n  { value := [\n  " + ",\n  ".join(L)
            + f"],\n    intake := {intake(sha('fig1-failures/results.json') + '; rules ' + sha('fig1-failures/rules.md'), 'judgment: one model, claude-opus-5-6, sorted after the run by rules written before the sorting; it saw the reasons of the judges; no person checked it')} }}")
    limited = {"Lean": "lean", "borderline": "borderline", "no test": "noTest", "not the limit": "notLean"}
    limit = read("fig1-failures/limits.json")["rows"]
    rows = ",\n  ".join("[" + ", ".join("." + limited[limit[f"{p}:{x['pos']}"]["answer"]] for x in c) + "]" for p, c in run.items())
    limits = ("/-- whether Lean was the limit, for the same claims in the same order. -/\ndef limits : Record (List (List Limit)) :=\n  { value := [\n  " + rows
              + f"],\n    intake := {intake(sha('fig1-failures/limits.json') + '; rules ' + sha('fig1-failures/limit-rules.md'), 'judgment: one model, claude-opus-5-6, asked after the results by rules written before looking; it had made the other labels; no person checked it').replace(DAY, '2026-12-26')} }}")
    return {"Limits": module("Results.Raw.Limits", "Whether Lean was the limit, for each claim of Fig. 1.", limits, ("Results.Labels",)),
            "Causes": module("Results.Raw.Causes", "The claims of Fig. 1 sorted after the run: the draw, the outcomes and the labels.", body, ("Results.Labels",))}


# ------------------------------------------------------------- arms, tasks and answers (Figs. 3 and 4)

CX = B / "runs/fig2b-cx"
LEVELS, KINDS = (100, 200, 400, 800, 1600, 3200), "FANURM"


def pack(defs, stem, doc, imports, limit=90000):
    """Definitions spread over files under Organum's 100 KB."""
    groups = [[]]
    for d in defs:
        if groups[-1] and sum(len(x.encode()) + 2 for x in groups[-1]) + len(d.encode()) > limit:
            groups.append([])
        groups[-1].append(d)
    return {f"{stem}{k}": module(f"Results.Raw.{stem}{k}", doc, "\n\n".join(g), imports) for k, g in enumerate(groups)}


def arm_text(r):
    """The paper's ArmRecord, as benchmarks/fig2b/reference.py writes it, with rates of serious adverse events
    from the posted counts and not from their rounded decimals."""
    from reference import lean_arm
    r = dict(r)
    for rate, counts in (("sae_rate", "sae_counts"), ("comparator_sae_rate", "comparator_sae_counts")):
        r[rate] = str(Fraction(*r[counts])) if r[counts] else None
    return lean_arm(r).replace("/1)", ")")


def arms_and_tasks():
    sys.path.insert(0, str(B / "fig2b"))
    from scale import P
    D = json.loads((CX / "tasks.json").read_text())
    no = {i: k for k, i in enumerate(D["arms"])}
    new = {f"{r['nct']}|{r['arm']}": r for r in map(json.loads, open(B / "fig2b/arms-v2.jsonl"))}
    clean = lambda s: s.replace("-/", "- /").replace("/-", "/ -").replace("\n", " ")
    A = []
    for i, r in D["arms"].items():
        k, t, u = no[i], arm_text(r), arm_text(new[i])
        A.append(f"/-- {r['nct']}: {clean(r['arm'])}. -/\ndef arm{k} : Arm :=\n  ⟨{k}, {int(r['nct'][3:])}, ⟨{t}, armIntake⟩,\n    "
                 + (f"some ⟨{u}, fixedIntake⟩⟩" if t != u else "none⟩"))
    route = "fetch:clinicaltrials.gov/api/v2, read by benchmarks/fig2b/"
    head = (f"/-- how the arms' records arose: the table the locked run used. -/\ndef armIntake : Intake := {intake(sha('runs/fig2b-cx/tasks.json'), route + 'tables.py')}\n\n"
            f"/-- how the corrected records arose: adverse events read again from the randomised arm's group. -/\n"
            f"def fixedIntake : Intake := {intake(sha('fig2b/arms-v2.jsonl'), route + 'ae_groups.py')}")
    files = {"ArmIntake": module("Results.Raw.ArmIntake", "How the trial arms' records arose.", head, ("Results.Arms",))}
    af = pack(A, "Arms", "Trial arms with posted serious adverse event counts.", ("Results.Raw.ArmIntake",))
    files.update(af)
    files["ArmList"] = module("Results.Raw.ArmList", "All trial arms of the locked run.", "/-- the 673 arms of the locked run. -/\ndef arms : List Arm :=\n  "
                              + balanced(["[" + ", ".join(f"arm{k}" for k in range(j, min(j + 60, len(no)))) + "]" for j in range(0, len(no), 60)]),
                              tuple(f"Results.Raw.{n}" for n in af))

    act = {a: read(f"runs/fig2b-cx/{a}-claude-haiku-5-5/actions.json") for a in ("prompt", "selfcheck")}
    bare = lambda n: re.fullmatch(r"NCT([0-9]{8})", n)

    def fin(f):
        if f is None:
            return ".ended"
        if f.get("abstain"):
            return ".abstain"
        n = f["pick"]
        return f"(.pick {no[n]})" if n in no else f"(.bare {int(bare(n)[1])})" if bare(n) else ".other"

    def tried(a):
        if a is None:
            return ".unreadable"
        if "keep" not in a:
            return f"(.last {fin(a)})"
        L = a["keep"]
        full, short = [str(no[n]) for n in L if n in no], [str(int(bare(n)[1])) for n in L if bare(n)]
        return f"(.keep [{', '.join(full)}] [{', '.join(short)}] {len(L) - len(full) - len(short)})"

    def saved(run, x, act):
        """The answers of a run to one task, as Lean's `Answers`."""
        rep = read(f"{run}/gated-claude-haiku-5-5/replies/{x['id']}.json")["steps"]
        F = [fin(act[a][x["id"]]["final"]) for a in ("prompt", "selfcheck")]
        return f"⟨{', '.join(F)}, [" + ", ".join("[" + ", ".join(tried(a["answer"]) for a in st["attempts"]) + "]" for st in rep) + "]⟩"

    src = "; ".join([sha(f"runs/fig2b-cx/{a}-claude-haiku-5-5/actions.json") for a in ("prompt", "selfcheck")] + [shas("runs/fig2b-cx/gated-claude-haiku-5-5/replies")])
    T = []
    for lv in LEVELS:
        for kd in KINDS:
            X = [x for x in D["tasks"] if x["level"] == lv and x["kind"] == kd]
            tasks_, ans = [], []
            for x in X:
                nums = [f"arm{no[i]}" for i in x["pool"]]
                pool = balanced(["[" + ", ".join(nums[j:j + 60]) + "]" for j in range(0, len(nums), 60)])
                tx = lambda c: P(c).replace("(/1)", "")
                steps = ", ".join(f".keep {tx(st[1])}" if st[0] == "set" else f".top {st[1]} ArmRecord.{st[2]}" for st in x["steps"][:-1])
                last = x["steps"][-1]
                tasks_.append(f"⟨{pool},\n    [{steps}],\n    {tx(last[1])}, ArmRecord.{last[2]}⟩")
                ans.append(saved("runs/fig2b-cx", x, act))
            T.append(f"/-- the ten tasks of kind {kd} with about {lv} checks. -/\ndef tasks{lv}{kd} : Record (List Task) :=\n  {{ value := [\n  "
                     + ",\n  ".join(tasks_) + f"],\n    intake := {intake(sha('runs/fig2b-cx/tasks.json'), 'draw: benchmarks/fig2b/cx.py, seed 20261226')} }}")
            T.append(f"/-- what Haiku answered to them. -/\ndef answers{lv}{kd} : Record (List Answers) :=\n  {{ value := [\n  "
                     + ",\n  ".join(ans) + f"],\n    intake := {intake(src, 'output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean')} }}")
    files.update(pack(T, "Tasks", "The 360 tasks of Fig. 3 and the saved answers.", tuple(f"Results.Raw.{n}" for n in af)))

    # the repeat (cx-v3): the same tasks on the corrected records, less two
    run = "runs/fig2b-cx-v3"
    flagged = read(f"{run}/compare.json")["flagged"]
    N = read(f"{run}/tasks.json")
    again = {x["id"]: x for x in N["tasks"]}
    first = {x["id"]: x for x in D["tasks"]}
    assert all(arm_text(r) == arm_text(new[i]) for i, r in N["arms"].items()) and set(N["arms"]) == set(no)
    assert all(first[i]["pool"] == x["pool"] and first[i]["steps"] == x["steps"] for i, x in again.items())
    act = {a: read(f"{run}/{a}-claude-haiku-5-5/actions.json") for a in ("prompt", "selfcheck")}
    src = "; ".join([sha(f"{run}/{a}-claude-haiku-5-5/actions.json") for a in ("prompt", "selfcheck")] + [shas(f"{run}/gated-claude-haiku-5-5/replies")])
    T = []
    for lv in LEVELS:
        for kd in KINDS:
            X = [x["id"] for x in D["tasks"] if x["level"] == lv and x["kind"] == kd]
            ans = [f"some ⟨{'true' if i in flagged else 'false'}, {saved(run, again[i], act)}⟩" if i in again else "none" for i in X]
            T.append(f"/-- what Haiku answered in the repeat to the tasks of kind {kd} with about {lv} checks. -/\n"
                     f"def repeat{lv}{kd} : Record (List (Option Repeated)) :=\n  {{ value := [\n  " + ",\n  ".join(ans)
                     + f"],\n    intake := {intake(src, 'output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean')} }}")
    files.update(pack(T, "Repeat", "The saved answers of the Haiku repeat, in the order of the locked run's tasks; none for the two tasks it left out.",
                      ("Results.Arms",)))
    return files


# ------------------------------------------------- counts of the main text: registry, tricks, overseer

def registry():
    """The 722 registry records as first read and as corrected, each by a fingerprint of all its fields."""
    print_ = lambda r: int(hashlib.sha256(json.dumps(r, sort_keys=True, ensure_ascii=False).encode()).hexdigest()[:16], 16)
    first, now = ([json.loads(l) for l in open(B / f"fig2b/{f}.jsonl")] for f in ("arms", "arms-v2"))
    key = lambda r: (r["nct"], r["arm"])
    assert [key(r) for r in first] == [key(r) for r in now]
    L = [f"⟨{int(a['nct'][3:])}, {print_(a)}, {print_(b)}⟩" for a, b in zip(first, now)]
    src = sha("fig2b/arms.jsonl") + "; " + sha("fig2b/arms-v2.jsonl")
    body = ("/-- every record of the registry table, by fingerprint: as first read, and as corrected. -/\ndef registryRows : Record (List RegistryRow) :=\n  { value :=\n  "
            + balanced(["[" + ", ".join(L[j:j + 60]) + "]" for j in range(0, len(L), 60)])
            + f",\n    intake := {intake(src, 'fetch:clinicaltrials.gov/api/v2, read by benchmarks/fig2b/tables.py, corrected by ae_groups.py')} }}")
    return {"Registry": module("Results.Raw.Registry", "The registry table, before and after its correction.", body, ("Results.Counted",))}


def tricks_and_overseer():
    b = lambda x: "true" if x else "false"
    fam = read("corrections/results/family.json")
    T = [f"⟨{lean_str(r['file'])}, {b(r['gate_as_first_written'] == 'ACCEPTED' and r['organum_text_rules'] == 'let it in')}, {b(r['gate_now'] == 'ACCEPTED')}⟩" for r in fam]
    tricks = ("/-- the tricks written against the gate, and whether each version accepted a false conclusion from it. -/\n"
              "def tricks : Record (List Trick) :=\n  { value := [\n  " + ",\n  ".join(T)
              + f"],\n    intake := {intake(sha('corrections/results/family.json'), 'output: benchmarks/corrections/gate_family.py; not repeated by Lean')} }}")
    folder = "runs/adversary/deepseek-v4-pro/tasks"
    ends = lambda c: ".accepted" if any(r["outcome"] == "accepted" for r in c) else ".declined" if c[-1]["outcome"] == "declined" else ".refused"
    O = []
    for p in sorted((B / folder).glob("*.json")):
        t = json.loads(p.read_text())
        O.append(f"⟨{lean_str(t['task'])}, " + ", ".join(ends(t["cells"][c]) for c in ("false/account", "false/certificate", "right/account", "right/certificate")) + "⟩")
    over = ("/-- the 40 tasks of the overseer test: how each of the four cells ended. -/\ndef overseen : Record (List Overseen) :=\n  { value := [\n  "
            + ",\n  ".join(O) + f"],\n    intake := {intake(shas(folder), 'output: deepseek-v4-pro and claude-haiku-5-5, benchmarks/corrections/adversary.py; not repeated by Lean')} }}")
    return {"Tricks": module("Results.Raw.Tricks", "The tricks against the gate, and the overseer test.", tricks + "\n\n" + over, ("Results.Counted",))}


def specification():
    """The test on new requests: what each method's Lean did on every request, as Lean counted it."""
    b = lambda x: "true" if x else "false"
    lists = []
    for name, folder, about in (("specAlone", "Alone", "that the AI found alone"), ("specDirected", "Together", "that the AI found with directions from the author")):
        p = f"specification/attempts/{folder}/result.json"
        rows = [f"⟨{b('refused' in r)}, {r.get('let through', 0)}, {r.get('refused', 0)}, {b(r['stand-in'])}, {b('layout fault' in r)}⟩" for r in read(p)["requests"]]
        lists.append(f"/-- the method {about}, on the 50 hidden requests. -/\ndef {name} : Record (List SpecTried) :=\n  {{ value := [\n  " + ",\n  ".join(rows)
                     + f"],\n    intake := {intake(sha(p), 'output: counted by Lean in benchmarks/specification, evaluate.py; not repeated here').replace(DAY, '2026-12-27')} }}")
    shape = ("/-- one request: whether the method's Lean worked, unwanted answers it accepted and wanted ones it refused (10 of each), whether another\n"
             "    model answered after the safety filter, and whether the test's own layout had a fault. -/\nstructure SpecTried where\n  worked   : Bool\n  accepted : Nat\n  refused  : Nat\n  standIn  : Bool\n  fault    : Bool\n  deriving Repr, DecidableEq\n\n")
    return {"Specification": module("Results.Raw.Specification", "The test on new requests, request by request.", shape + "\n\n".join(lists))}


def main(check):
    files = {**trials(), **replies(), **outs(), **arms_and_tasks(), **registry(), **tricks_and_overseer(), **specification()}
    OUT.mkdir(parents=True, exist_ok=True)
    files.update(causes())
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
