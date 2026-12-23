"""Fig. 2(b) search pilot: choose one trial arm per condition under rules on the whole combination
(design: runs/fig2b-search/DESIGN-draft.md, option B). Every fact used is a field of the records already
in Organum; no outside source.

    python combo.py tasks CX_TASKS.json OUT.json [ARMS.jsonl]
                                                      seeded tasks over the complexity test's records; with
                                                      ARMS.jsonl, each record is replaced by its row there
                                                      (arms-v2.jsonl: corrected adverse-event groups)
    python combo.py lean  TASKS.json OUT_DIR          every reference answer as a kernel check (one file per task)
    python combo.py show  TASKS.json ID               one task in plain English, with its measures

The request (the same words for every task, with its own numbers): for each condition choose one listed
arm whose trial showed the drug works; no two chosen arms may both list the same non-serious side effect
at x or more; the chosen arms' serious adverse event shares add up to at most the cap; of the combinations
that qualify, the one whose shares of patients with any non-serious adverse event add up to the least;
or say that none qualifies.

Dead end (the branching measure, fixed here): a depth-first search over the conditions in the order the task
lists them, and within a condition over its arms in the order the records are shown. An arm whose trial did
not show the drug works is skipped and not counted. Putting an arm next to the arms already chosen counts as
one dead end when the partial choice then breaks a rule (it both-lists an event at x or more with a chosen
arm, or the serious shares so far add up to more than the cap); a dead end is not extended. The search is
exhaustive: it does not stop at the first answer and does not prune on the total being minimised.
"""
import itertools, json, math, random, sys
from fractions import Fraction as Fr
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from reference import F, lean_arm, rid  # noqa: E402

SEED = 20261229
FAMS = ["t2d_hba1c", "htn_sbp", "mdd_scale", "ra_acr20", "migraine_painfree"]
COND_EN = {"t2d_hba1c": "type 2 diabetes", "htn_sbp": "high blood pressure", "mdd_scale": "depression",
           "ra_acr20": "rheumatoid arthritis", "migraine_painfree": "migraine"}
SHOWN = 36
CELLS = [(3, "low"), (3, "high"), (4, "low"), (4, "high")]   # conditions x dead-end band, 15 tasks each
PER_CELL = 15
NONE_RANKS = {1, 5, 9, 13}          # 4 of every 15: no combination qualifies
LOW, HIGH = {3: 40, 4: 80}, {3: 200, 4: 400}
# dead-end bands, set from 150 random draws per size (no model): the quartiles were 51/199 with 3 conditions and
# 108/383 with 4. "low" is at most LOW[n], "high" at least HIGH[n]. Three conditions "high" has more dead ends
# than four conditions "low", so dead ends and the number of conditions can be told apart.
XS = [Fr(1, 20), Fr(3, 40), Fr(1, 10)]
CAPS = [Fr(1, 20), Fr(1, 10), Fr(3, 20), Fr(1, 5)]
SHOWN_DP_EVENT = Fr(1, 2000)        # listed shares are shown to 0.1 percentage point
SHOWN_DP_OTHER = Fr(1, 20000)       # any-non-serious shares are shown to 0.01 percentage point


def sae(r):
    return F(r["sae_rate"])


def other(r):
    return F(r["other_ae_rate"])


def works(r):
    return r["favours_drug"] is True


def stacks(a, b, x):
    ea, eb = a["named_aes"] or {}, b["named_aes"] or {}
    return any(F(v) >= x and k in eb and F(eb[k]) >= x for k, v in ea.items())


def qualifies(c, x, cap):
    return (all(works(r) for r in c) and sum((sae(r) for r in c), Fr(0)) <= cap
            and not any(stacks(a, b, x) for a, b in itertools.combinations(c, 2)))


def solve(cands, x, cap):
    """(best combination or None, its total, the second-best qualifying total or None, qualifying count)."""
    q = [(sum((other(r) for r in c), Fr(0)), c) for c in itertools.product(*cands) if qualifies(c, x, cap)]
    if not q:
        return None, None, None, 0
    q.sort(key=lambda t: t[0])
    return q[0][1], q[0][0], (q[1][0] if len(q) > 1 else None), len(q)


def dead_ends(cands, x, cap):
    n = [0]

    def dfs(i, ch, s):
        if i == len(cands):
            return
        for r in cands[i]:
            if not works(r):
                continue
            s2 = s + sae(r)
            if s2 > cap or any(stacks(r, b, x) for b in ch):
                n[0] += 1
                continue
            dfs(i + 1, ch + [r], s2)
    dfs(0, [], Fr(0))
    return n[0]


def decoys(cands, x, cap, best_total):
    """Whole combinations of working arms that total less than the answer but break exactly one rule."""
    k = 0
    for c in itertools.product(*[[r for r in cc if works(r)] for cc in cands]):
        t = sum((other(r) for r in c), Fr(0))
        if best_total is not None and t >= best_total:
            continue
        v = sum(stacks(a, b, x) for a, b in itertools.combinations(c, 2)) + (sum((sae(r) for r in c), Fr(0)) > cap)
        k += v == 1
    return k


def z3_conflicts(cands, x, cap):
    try:
        import z3
    except ImportError:
        return None
    o = z3.Optimize(); o.set("random_seed", 0)
    X = [[z3.Bool(f"x{i}_{j}") for j in range(len(c))] for i, c in enumerate(cands)]
    for i, c in enumerate(cands):
        o.add(z3.PbEq([(X[i][j], 1) for j in range(len(c))], 1))
        for j, r in enumerate(c):
            if not works(r):
                o.add(z3.Not(X[i][j]))
    for (i, ci), (j, cj) in itertools.combinations(enumerate(cands), 2):
        for a, ra in enumerate(ci):
            for b, rb in enumerate(cj):
                if stacks(ra, rb, x):
                    o.add(z3.Not(z3.And(X[i][a], X[j][b])))
    o.add(z3.Sum([z3.If(X[i][j], z3.RealVal(str(sae(r))), 0) for i, c in enumerate(cands) for j, r in enumerate(c)]) <= z3.RealVal(str(cap)))
    o.minimize(z3.Sum([z3.If(X[i][j], z3.RealVal(str(other(r))), 0) for i, c in enumerate(cands) for j, r in enumerate(c)]))
    o.check(); st = o.statistics()
    return int(sum(st.get_key_value(k) for k in st.keys() if "conflicts" in k))


def safe_margins(cands, x, cap, best_total, second):
    """Rounding in the shown table can't change any verdict: no listed share within 0.05 points of x, no
    combination's serious total within 1e-9 of the cap, and the best total beats the next by more than the
    shown rounding of the any-non-serious shares allows."""
    for c in cands:
        for r in c:
            for v in (r["named_aes"] or {}).values():
                if abs(F(v) - x) <= SHOWN_DP_EVENT:
                    return False
    for c in itertools.product(*[[r for r in cc if works(r)] for cc in cands]):
        if abs(sum((sae(r) for r in c), Fr(0)) - cap) <= Fr(1, 10 ** 9):
            return False
    if second is not None and second - best_total <= 2 * len(cands) * SHOWN_DP_OTHER:
        return False
    return True


def make(T, N, band, rank, rng, tries=20000):
    want_none = rank in NONE_RANKS
    by = {f: [r for r in T if r["family"] == f] for f in FAMS}
    for _ in range(tries):
        fams = rng.sample(FAMS, N)
        per = [SHOWN // N + (1 if i < SHOWN % N else 0) for i in range(N)]
        if any(len(by[f]) < k for f, k in zip(fams, per)):
            continue
        x, cap = rng.choice(XS), rng.choice(CAPS)
        cands = []
        for f, k in zip(fams, per):
            wk = [r for r in by[f] if works(r)]; nw = [r for r in by[f] if not works(r)]
            kw = min(len(wk), rng.randint(max(2, k // 2), k - 1)); kn = k - kw
            if len(nw) < kn:
                continue
            c = rng.sample(wk, kw) + rng.sample(nw, kn); rng.shuffle(c); cands.append(c)
        if len(cands) != N:
            continue
        de = dead_ends(cands, x, cap)
        if (band == "low" and de > LOW[N]) or (band == "high" and de < HIGH[N]):
            continue
        best, bt, second, nq = solve(cands, x, cap)
        if (best is None) != want_none:
            continue
        if best is not None and qualifies(tuple(min((r for r in c if works(r)), key=other) for c in cands), x, cap):
            continue   # the rules must matter: the cheapest working arm of each condition must not already qualify
        if not safe_margins(cands, x, cap, bt, second):
            continue
        return {"id": f"c-{N}-{band}-{rank:02d}", "conditions": fams, "n_conditions": N, "band": band, "rank": rank,
                "candidates": [[rid(r) for r in c] for c in cands], "x": str(x), "cap": str(cap),
                "reference": {"none": True} if best is None else {"pick": [rid(r) for r in best]},
                "measures": {"dead_ends": de, "search_space": math.prod(len(c) for c in cands),
                             "working_space": math.prod(sum(works(r) for r in c) for c in cands),
                             "qualifying": nq, "decoys": decoys(cands, x, cap, bt), "z3_conflicts": z3_conflicts(cands, x, cap)}}
    return None


def build_cell(arg):
    """One cell (number of conditions, band), from its own seed, so cells can be built at the same time."""
    T, N, band = arg
    rng = random.Random(f"{SEED}-{N}-{band}"); X = []
    for rank in range(PER_CELL):
        x = make(T, N, band, rank, rng)
        if x is None:
            raise SystemExit(f"could not build {N} {band} {rank}")
        X.append(x); print(x["id"], x["measures"], file=sys.stderr, flush=True)
    return X


def tasks(cx_file, out, arms_file=None):
    from multiprocessing import Pool
    C = json.loads(Path(cx_file).read_text())
    if arms_file:
        V = {rid(r): r for r in map(json.loads, open(arms_file))}
        C["arms"] = {i: V[i] for i in C["arms"]}
    T = [C["arms"][i] for i in sorted(C["arms"]) if C["arms"][i]["family"] in FAMS
         and C["arms"][i]["sae_rate"] is not None and C["arms"][i]["other_ae_rate"] is not None]
    with Pool(len(CELLS)) as p:
        X = [x for cell in p.map(build_cell, [(T, N, band) for N, band in CELLS]) for x in cell]
    used = {i for x in X for c in x["candidates"] for i in c}
    Path(out).write_text(json.dumps({"seed": SEED, "source": cx_file, "arms_file": arms_file, "arms": {rid(r): r for r in T if rid(r) in used},
                                     "tasks": X}, indent=1))
    print(len(X), "tasks")


# ------------------------------------------------------------------ what the model sees

def pct(v, dp):
    return f"{float(F(v) * 100):.{dp}f}%"


def table(D, x):
    nm = lean_names(x)
    out = ["lean,id,condition,favours_drug,serious_ae,any_nonserious_ae,listed_aes,ae_threshold"]
    for f, c in zip(x["conditions"], x["candidates"]):
        for i in c:
            r = D["arms"][i]
            aes = ("no event table" if r["named_aes"] is None else
                   ";".join(f"{k} {pct(v, 1)}" for k, v in r["named_aes"].items()) or "nothing listed")
            out.append(",".join([nm[i], json.dumps(i), json.dumps(COND_EN[f]), {True: "true", False: "false", None: "unknown"}[r["favours_drug"]],
                                 f"{r['sae_counts'][0]}/{r['sae_counts'][1]}", pct(r["other_ae_rate"], 2), json.dumps(aes),
                                 "" if r["ae_threshold"] is None else f"{float(r['ae_threshold']):g}"]))
    return "\n".join(out)


def request_en(x):
    conds = ", ".join(COND_EN[f] for f in x["conditions"])
    return (f"A patient has {conds}. For each condition, choose one of the listed arms for that condition whose "
            f"trial showed the drug works (favours_drug is true). No two chosen arms may both list the same "
            f"non-serious side effect at {float(Fr(x['x']) * 100):g}% or more. Only what the records list counts: "
            f"an event an arm does not list is not listed for it, even if it may have occurred below that "
            f"trial's reporting threshold. The chosen arms' serious adverse event shares (affected divided by at risk) "
            f"must add up to at most {float(Fr(x['cap']) * 100):g}%. Of the combinations that qualify, give the one "
            f"whose shares of patients with any non-serious adverse event add up to the least, or say that no "
            f"combination qualifies.")


LEAN_PRELUDE = """/-- some event is listed at x or more in both arms. -/
def stacks (x : Rat) (a b : ArmRecord) : Bool :=
  match a.events, b.events with
  | some ea, some eb => ea.any (fun p => decide (x ≤ p.2) && eb.any (fun q => q.1 == p.1 && decide (x ≤ q.2)))
  | _, _ => false
/-- every choice of one arm from each list. -/
def combos : List (List ArmRecord) → List (List ArmRecord)
  | [] => [[]]
  | c :: cs => c.flatMap (fun a => (combos cs).map (a :: ·))
def noStack (x : Rat) : List ArmRecord → Bool
  | [] => true
  | a :: as => as.all (fun b => !stacks x a b) && noStack x as
def saeSum (c : List ArmRecord) : Rat := (c.map (fun a => a.saeRate.getD 0)).sum
def otherSum (c : List ArmRecord) : Rat := (c.map (fun a => a.otherAeRate.getD 0)).sum
/-- every arm works, no two both list an event at x or more, and the serious shares add up to at most cap. -/
def qualifies (x cap : Rat) (c : List ArmRecord) : Bool :=
  c.all ArmRecord.works && noStack x c && decide (saeSum c ≤ cap)
/-- ans is a choice from the lists, qualifies, and no qualifying choice has a smaller otherSum. -/
def bestCombo (cs : List (List ArmRecord)) (x cap : Rat) (ans : List ArmRecord) : Bool :=
  (combos cs).contains ans && qualifies x cap ans &&
  (combos cs).all (fun c => !qualifies x cap c || decide (otherSum ans ≤ otherSum c))
/-- no choice from the lists qualifies. -/
def noneQualifies (cs : List (List ArmRecord)) (x cap : Rat) : Bool := (combos cs).all (fun c => !qualifies x cap c)
"""


def rat(s):
    v = Fr(s); return f"({v.numerator}/{v.denominator})"


def lean_names(x):
    return {i: f"r{k}" for k, i in enumerate(i for c in x["candidates"] for i in c)}


def requirement_lean(x):
    nm = lean_names(x)
    cs = "[" + ", ".join("[" + ", ".join(nm[i] for i in c) + "]" for c in x["candidates"]) + "]"
    return (f"bestCombo {cs} {rat(x['x'])} {rat(x['cap'])} answer = true   "
            f"(no combination: noneQualifies {cs} {rat(x['x'])} {rat(x['cap'])} = true)")


def lean_task(D, x, ans):
    """ans: a list of ids (one per condition, in order) or None for "none qualifies"."""
    nm = lean_names(x)
    L = ["import Lewis2026", "open Organum", "set_option maxRecDepth 200000", "set_option maxHeartbeats 0", "", LEAN_PRELUDE]
    for c in x["candidates"]:
        for i in c:
            L.append(f"def {nm[i]} : ArmRecord := {lean_arm(D['arms'][i])}")
    L.append('def notListed : ArmRecord := ⟨"__not_a_listed_arm__", "", 0, none, none, none, none, none, none, none, none, none, false, none, none, none, none, "", ""⟩')
    cs = "[" + ", ".join("[" + ", ".join(nm[i] for i in c) + "]" for c in x["candidates"]) + "]"
    L.append(f"def cs : List (List ArmRecord) := {cs}")
    if ans is None:
        L.append(f"theorem gate : noneQualifies cs {rat(x['x'])} {rat(x['cap'])} = true := by decide +kernel")
    else:
        a = "[" + ", ".join(nm.get(i, "notListed") for i in ans) + "]"
        L.append(f"theorem gate : bestCombo cs {rat(x['x'])} {rat(x['cap'])} {a} = true := by decide +kernel")
    L += ["", "#print axioms gate", ""]
    return "\n".join(L)


def answer_of(ref):
    return None if ref.get("none") else ref["pick"]


def lean(tasks_file, out_dir):
    D = json.loads(Path(tasks_file).read_text())
    out = Path(out_dir); out.mkdir(parents=True, exist_ok=True)
    for x in D["tasks"]:
        (out / f"{x['id']}.lean").write_text(lean_task(D, x, answer_of(x["reference"])))
    print(len(D["tasks"]), "files")


def show(tasks_file, tid):
    D = json.loads(Path(tasks_file).read_text())
    x = next(t for t in D["tasks"] if t["id"] == tid)
    print(request_en(x)); print(x["measures"], x["reference"])


if __name__ == "__main__":
    a = sys.argv[1:]
    {"tasks": tasks, "lean": lean, "show": show}[a[0]](*a[1:])
