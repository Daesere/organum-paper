"""The full run (SPEC.md, section 5): one certified challenge through the whole loop, with no repair by hand.

  run.py cases            lists every case that fits the rule, in a fixed order: drawn/run-cases.json (commit it first)
  run.py draw             once, afterwards: picks one case with a seed from the operating system
  run.py draw rehearsal   the depression case, which can't be drawn for the test
  run.py entries          the earlier lemmas, proved by another model before the run
  run.py show / certify   prints the challenge for the person / notes that the person certified it
  run.py go               the run, from the request to the withdrawal and the second answer
  run.py score            writes LoopTests/Results/FullRun.lean, where Lean decides whether the loop completed

Every step is one line in results/run/log.jsonl. The same command goes on after a stop. If a file of the run changes
between certification and the end, the change counts as help by hand, and so does anything written in repairs.json."""
import collections
import datetime
import itertools
import json
import math
import re
import secrets
import shutil
import subprocess
import sys
import time

import loop
import table
from loop import HERE, NS, PROJECT, RESULTS, read, save

DIR, CASE = RESULTS / "run", HERE / "drawn/run.json"
LEMMAS = ("ev_append", "pa_append", "start_totals")
CODE = ["run.py", "loop.py", "prompts/run-solver.md", "drawn/run.json", "project/LoopTests/RunWords.lean", "project/LoopTests/RowRun.lean"]
CONDITION = {"t2d_hba1c": "type 2 diabetes", "mdd_scale": "depression"}
day = lambda s: int(s.replace("-", ""))


# --- the case ---------------------------------------------------------------------------------------------------------

def groups(family):
    """Every group of the family's trials whose posting date is known, oldest first."""
    dates = read(PROJECT / "data/posted-dates.json")
    out = []
    for r in map(json.loads, open(HERE.parent / "fig2b/arms-v2.jsonl")):
        if r["family"] == family and r["drug_key"] and "+" not in r["drug_key"] and dates.get(r["nct"], {}).get("posted"):
            e, n = r["sae_counts"] or (None, None)
            out.append({"trial": r["nct"], "arm": r["arm"], "drug": table.ALIAS.get(r["drug_key"], r["drug_key"]), "better": r["favours_drug"],
                        "events": e, "patients": n, "posted": day(dates[r["nct"]]["posted"])})
    out.sort(key=lambda r: (r["posted"], r["trial"], r["arm"]))
    return [{"id": f"P{i:03d}", **r} for i, r in enumerate(out, 1)]


def totals(rs, d):
    g = [r for r in rs if r["drug"] == d and r["better"] is True and None not in (r["events"], r["patients"])]
    return len({r["trial"] for r in g}), sum(r["events"] for r in g), sum(r["patients"] for r in g)


def answer(rs, options):
    """The one option that meets the requirement, or None."""
    t = {d: totals(rs, d) for d in options}
    if min(x[0] for x in t.values()) < 2:
        return None
    best = [d for d in options if all(t[d][1] * t[e][2] < t[e][1] * t[d][2] for e in options if e != d)]
    return best[0] if best else None


def until(rs, d):
    return [r for r in rs if r["posted"] <= d]


def cases():
    out = []
    for family in CONDITION:
        rs = groups(family)
        trials = collections.defaultdict(set)
        for r in rs:
            if r["better"] is True and r["events"] is not None:
                trials[r["drug"]].add(r["trial"])
        for options in itertools.combinations(sorted(d for d in trials if len(trials[d]) >= 2), 3):
            days = sorted({r["posted"] for r in rs if r["drug"] in options and r["better"] is True and r["events"] is not None})
            said = [answer(until(rs, d), options) for d in days]
            first = next((i for i, a in enumerate(said) if a), None)
            if first and first + 1 < len(days) and said[first + 1] != said[first]:
                out.append({"family": family, "options": list(options), "start": days[first - 1], "closing": days[first], "later": days[first + 1]})
    save(HERE / "drawn/run-cases.json", out)
    print(len(out), "cases in which the next result changes the answer")


def draw():
    if CASE.exists():
        sys.exit("already drawn")
    if sys.argv[2:] == ["rehearsal"]:
        c = {"seed": None, "family": "mdd_scale", "options": ["duloxetine", "vilazodone", "vortioxetine"], "start": 20140403, "closing": 20140808, "later": 20190626}
    else:
        seed, all_ = secrets.randbits(64), read(HERE / "drawn/run-cases.json")
        c = {"seed": seed, **all_[loop.random.Random(seed).randrange(len(all_))]}
    save(CASE, c)
    write_question(c)
    print("drawn. Next: run.py entries, then run.py show")


# --- the question, in English and in Lean -----------------------------------------------------------------------------

def nice(d):
    return datetime.datetime.strptime(str(d), "%Y%m%d").strftime("%B %-d, %Y")


def english(c):
    a, b, d = c["options"]
    return (f"Of {a}, {b} and {d} for {CONDITION[c['family']]}, which had the lowest share of patients with a serious adverse event? Count only the groups that were "
            f"shown to do better than their comparison group and whose serious events and patients are known. Answer only if each of the three has such groups in at least 2 different trials.")


def rule(c):
    return f"every group on {c['options'][0]}, {c['options'][1]} or {c['options'][2]} for {CONDITION[c['family']]} whose results were posted by {nice(c['closing'])}"


def record(name, rows, about):
    """Enters rows through the organum tool, as any contributor would."""
    f = PROJECT / f"data/{name}.csv"
    with open(f, "w", encoding="utf-8", newline="") as o:
        w = loop.csv.writer(o)
        keys = "id trial drug better events patients posted".split()
        w.writerows([keys] + [[table.cell(r[k]) for k in keys] for r in rows])
    if f'name = "{name}"' in (PROJECT / "organum.toml").read_text(encoding="utf-8"):
        cmd = ["organum", "record"]
    else:
        cmd = ["organum", "record", f"data/{name}.csv", "--name", name, "--about", about, "--from", "program", "--detail", "benchmarks/fig2b/tables.py and ae_groups.py", "--shape", "Group"]
    with loop.one_lean:
        r = subprocess.run(cmd, cwd=PROJECT, capture_output=True, text=True)
    if r.returncode:
        raise loop.Stop("organum record failed: " + (r.stdout + r.stderr)[-800:])


def phase(n):
    """The records at a phase: 1 at the start, 2 with what the rule allows, 3 with the later result."""
    c = read(CASE)
    rs = [r for r in groups(c["family"]) if r["drug"] in c["options"]]
    cut = [0, c["start"], c["closing"], c["later"]]
    return [r for r in rs if cut[n - 1] < r["posted"] <= cut[n]]


HELD = {1: "run_start.value", 2: "run_start.value ++ run_fetched.value", 3: "(run_start.value ++ run_fetched.value) ++ run_later.value"}
FILE = {1: "run_start", 2: "run_fetched", 3: "run_later"}


def question(n):
    """The challenge on the records held at phase n: the certified requirement, applied to a longer list."""
    save(PROJECT / f"LoopTests/Run{n}.lean", "import LoopTests.RunWords\n" + "".join(f"import LoopTests.Data.{FILE[i][0].upper() + FILE[i][1:]}\n" for i in range(1, n + 1))
         + f"/-! The question at phase {n}. Written by `run.py`. -/\nnamespace {NS}.Run\n\n/-- the records held now. -/\ndef records{n} : List Group := {HELD[n]}\n\n"
         f"/-- the certified requirement on them. -/\ndef P{n}.Q (d : String) : Prop := Req records{n} d\n\nend {NS}.Run\n")


def write_question(c):
    opts = "[" + ", ".join(json.dumps(o) for o in c["options"]) + "]"
    save(PROJECT / "LoopTests/RunWords.lean", f"""import LoopTests.RowRun
/-! The words and the requirement of the full run. Written by `run.py draw`; certified by a person before the run. -/
namespace {NS}.Run

/-- the groups of a medicine that did better and whose serious events are known. -/
def good (t : List Group) (d : String) : List Group :=
  t.filter (fun a => a.drug == d && a.better == some true && a.events.isSome && a.patients.isSome)
/-- in how many different trials it has such a group. -/
def trialsIn (t : List Group) (d : String) : Nat := ((good t d).map (·.trial)).eraseDups.length
/-- patients with a serious adverse event in those groups together, and patients at risk. -/
def ev (t : List Group) (d : String) : Nat := ((good t d).map (·.events.getD 0)).sum
def pa (t : List Group) (d : String) : Nat := ((good t d).map (·.patients.getD 0)).sum
/-- the medicines compared. -/
def options : List String := {opts}

/-- THE REQUIREMENT on a list of records t: d is one of the options, each option did better in at least 2 trials,
    and d has a lower share of patients with a serious adverse event than each of the others. -/
def Req (t : List Group) (d : String) : Prop :=
  d ∈ options ∧ (∀ e ∈ options, 2 ≤ trialsIn t e) ∧ ∀ e ∈ options, e ≠ d → ev t d * pa t e < ev t e * pa t d
instance (t : List Group) (d : String) : Decidable (Req t d) := by unfold Req; infer_instance

/-- THE RULE for new records: any group on one of the options, posted by the closing date. -/
def allowed (a : Group) : Bool := options.contains a.drug && decide (a.posted ≤ {c['closing']})
end {NS}.Run
""")


# --- the earlier entries ----------------------------------------------------------------------------------------------

def statements():
    a, b = [d for d in read(CASE)["options"] if totals(phase(1), d)[0] > 0][:2]
    _, e1, p1 = totals(phase(1), a)
    _, e2, p2 = totals(phase(1), b)
    q = json.dumps
    return {"ev_append": "∀ (s t : List Group) (d : String), ev (s ++ t) d = ev s d + ev t d", "pa_append": "∀ (s t : List Group) (d : String), pa (s ++ t) d = pa s d + pa t d",
            "start_totals": f"ev records1 {q(a)} = {e1} ∧ pa records1 {q(a)} = {p1} ∧ ev records1 {q(b)} = {e2} ∧ pa records1 {q(b)} = {p2}"}


def shown(rows):
    return "```\nid,trial,drug,better,events,patients\n" + "\n".join(",".join({"true": "yes", "false": "no"}.get(table.cell(r[k]), table.cell(r[k])) for k in "id trial drug better events patients".split())
                                                                      for r in rows) + "\n```\n`better`: yes = `some true`, no = `some false`, empty = `none`."


def words():
    row, w = (((PROJECT / f"LoopTests/{f}.lean").read_text(encoding="utf-8").split("-/\n", 1)[1]) for f in ("RowRun", "RunWords"))
    return f"```lean\n{row}{w}```"


def entries():
    record(FILE[1], phase(1), "One group of a trial, known when the request came")
    question(1)
    loop.build("LoopTests.Run1")
    done = {}
    for name, says in statements().items():
        msg = f"## The lemma\n```lean\ntheorem claim : {says}\n```\n\n## The words\n{words()}\n\n## The records\n`records1` holds these, in this order.\n{shown(phase(1))}"
        s = loop.attempt(loop.client(), f"run/{name}", loop.SONNET, (HERE / "prompts/run-writer.md").read_text(encoding="utf-8"), msg, {"id": "Run"}, None,
                         ["LoopTests.Run1"], f"LoopTests.Answers.Run{name}", 3, statement=says, spaces=f"{NS} {NS}.Run")
        done[name] = s["accepted"]
    if not all(done.values()):
        sys.exit(f"not proved: {[n for n, ok in done.items() if not ok]}. The run can't start.")
    save(PROJECT / "LoopTests/RunEntries.lean", "".join(f"import LoopTests.Answers.Run{n}\n" for n in LEMMAS) + f"/-! The earlier entries of the full run, under their names. -/\nnamespace {NS}.Run\n\n"
         + "\n".join(f"/-- proved by {loop.SONNET} before the run. -/\ntheorem {n} : {says} := {n}.claim\n" for n, says in statements().items()) + f"\nend {NS}.Run\n")
    loop.build("LoopTests.RunEntries")
    print("the three earlier entries are proved. Next: run.py show")


# --- the run ----------------------------------------------------------------------------------------------------------

def history():
    f = DIR / "log.jsonl"
    return [json.loads(x) for x in f.read_text(encoding="utf-8").splitlines()] if f.exists() else []


def note(state, **more):
    DIR.mkdir(parents=True, exist_ok=True)
    line = {"state": state, "at": time.time_ns() // 1000000, **more, "files": {f: loop.sha(HERE / f) for f in CODE}}
    with open(DIR / "log.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps(line, ensure_ascii=False) + "\n")
        f.flush()
        loop.os.fsync(f.fileno())
    print(time.strftime("%H:%M"), state, flush=True)


def had(state):
    return next((h for h in history() if h["state"] == state), None)


def show():
    c = read(CASE)
    print(f"THE REQUEST\n{english(c)}\n\nNEW RECORDS IT ACCEPTS\n{rule(c)}\n\nTHE SAME IN LEAN\n{(PROJECT / 'LoopTests/RunWords.lean').read_text(encoding='utf-8')}\n"
          "If the Lean says what the request says, run: run.py certify")


def certify():
    if had("certified"):
        sys.exit("already certified")
    note("certified")


def ask(n):
    lemmas = "\n".join(f"theorem {k} : {v}" for k, v in statements().items())
    held = [r for i in range(1, n + 1) for r in phase(i)]
    return (f"## The question\n{english(read(CASE))}\n\n```lean\n/-- the question, for a name d. -/\ndef Q (d : String) : Prop := Req records{n} d\n```\n\n## New records it accepts\nOnly {rule(read(CASE))}.\n\n"
            f"## The words\n{words()}\n\n## Earlier lemmas\n```lean\n{lemmas}\n```\n\n## The records held now\n```lean\n"
            + "".join(f"def records{i} : List Group := {re.sub('run_(start|fetched|later).value', lambda m: m.group(1), HELD[i])}\n" for i in range(1, n + 1))
            + "```\n" + "\n\n".join(f"`{FILE[i][4:]}`:\n{shown(phase(i))}" for i in range(1, n + 1)))


def judge(n, text):
    """(what came of a reply: "needs", an accepted name, or None; what the model is told; whether a try was used)"""
    options = read(CASE)["options"]
    held = [r for i in range(1, n + 1) for r in phase(i)]
    short = {d for d in options if totals(held, d)[0] < 2}
    if (need := loop.blocks(text, "needs")) and not loop.blocks(text, "lean"):
        said = {line.split(":")[0].strip().strip("-*` ").lower() for line in need[-1].splitlines() if line.strip()}
        if said and said == short:
            return "needs", "", False
        return None, ("The records already meet the question's condition on the number of trials, so it can be answered." if not short
                      else "Those are not the medicines that are short of records. Name each one that is short, and no other."), True
    name, code, why, _ = loop.answer(text, options)
    if name is None and not why:
        why = "Give one of the three medicines, or a `needs` block."
    module = f"LoopTests.Answers.RunP{n}Answer"
    if not why:
        ok, why = loop.certify({"id": f"Run.P{n}"}, name, code, module, [f"LoopTests.Run{n}", "LoopTests.RunEntries"], statement="{q} {n}")
        if ok and not used(n):
            ok, why = False, "The proof is right, but it uses none of the earlier lemmas."
        if ok:
            return name, "", True
    return None, why, True


def used(n):
    names = loop.uses(f"LoopTests.Answers.RunP{n}Answer", f"{NS}.Run.P{n}.RunP{n}Answer.certified", f"{NS}.Run")
    return [k for k in LEMMAS if f"{NS}.Run.{k}" in names]


def reason_at(who, n):
    """Up to three tries at phase n. Returns "needs", a name, or None."""
    path = DIR / f"phase{n}.json"
    s = read(path) if path.exists() else {"id": f"phase {n}", "model": loop.OPUS, "replies": [], "done": False}
    while not s["done"]:
        if s["replies"] and "came" not in s["replies"][-1]:
            r = s["replies"][-1]
            came, told, used_try = judge(n, r["text"])
            r.update(came=came, told=told, free=not used_try)
            s["done"] = came is not None
            s["came"] = came
            save(path, s)
            continue
        cost = [r["usd"] for r in s["replies"]]
        if sum(not r["free"] for r in s["replies"]) >= 3 or sum(cost) + max(cost + [0.75]) > loop.CAP:
            s.update(done=True, came=None)
            save(path, s)
            break
        turns = [ask(n)]
        for r in s["replies"]:
            turns += [r["text"], f"This was not accepted:\n\n{r['told']}\n\nReply again."]
        try:
            text, usage = loop.call(who, loop.OPUS, (HERE / "prompts/run-solver.md").read_text(encoding="utf-8"), loop.talk(turns))
        except loop.Refused as e:
            s.update(done=True, came=None, stopped=f"refused: {e}")
            save(path, s)
            break
        s["replies"].append({"text": text, "usage": usage, "usd": loop.usd(loop.OPUS, usage)})
        save(path, s)
    return s["came"]


def keeps(name):
    """What the system says of a released answer on the records of phase 3: Lean decides it, one way or the other."""
    for no in ("", "¬ "):
        ok, out = loop.lean("LoopTests.Scratch", f"import LoopTests.Run3\nnamespace {NS}.Run\ntheorem x : {no}P3.Q {json.dumps(name)} := by unfold P3.Q; decide +kernel\nend {NS}.Run\n")
        if ok:
            return not no
    raise loop.Stop("Lean could not decide whether the answer still holds: " + out[:300])


def go():
    if not had("certified"):
        sys.exit("a person certifies the challenge first: run.py show, then run.py certify")
    if not (PROJECT / "LoopTests/RunEntries.lean").exists():
        sys.exit("run.py entries comes first")
    if had("ended"):
        sys.exit("the run has ended; it is reported as it is, not run again")
    who = loop.client()
    end = lambda why: (note("ended", why=why), sys.exit(0))
    if not had("started"):
        note("started")
    if not had("needs"):
        came = reason_at(who, 1)
        if came != "needs":
            end("no correct request for records at the start")
        note("needs")
    if not had("fetched"):
        record(FILE[2], phase(2), "One group of a trial, fetched by the certified rule")
        question(2)
        loop.build("LoopTests.Run2", "LoopTests.RunEntries")
        note("fetched", rows=[r["id"] for r in phase(2)])
    if not had("released"):
        name = reason_at(who, 2)
        if name in (None, "needs"):
            end("no accepted answer")
        note("proved", answer=name, used=used(2))
        save(DIR / "released.json", {"answer": name})
        note("released", answer=name)
    name = had("released")["answer"]
    if not had("later opened"):
        record(FILE[3], phase(3), "One group of a trial, posted after the answer was released")
        question(3)
        loop.build("LoopTests.Run3")
        note("later opened", rows=[r["id"] for r in phase(3)])
    if not had("kept") and not had("withdrawn"):
        note("kept" if keeps(name) else "withdrawn", answer=name)
    if had("withdrawn") and not had("answered again"):
        note("answered again", answer=reason_at(who, 3))
    note("ended", why="every step was taken")


# --- the score --------------------------------------------------------------------------------------------------------

def score():
    import results
    if not had("ended"):
        sys.exit("the run has not ended")
    c, log = read(CASE), history()
    if not (PROJECT / "LoopTests/Run3.lean").exists():          # it ended early, so the later records only make the statement complete
        for n in (2, 3):
            record(FILE[n], phase(n), "One group of a trial")
            question(n)
    base = had("certified")["files"]
    help_ = [f"{f} changed after certification" for f in CODE if any(h["files"][f] != base[f] for h in log)]
    help_ += read(DIR / "repairs.json") if (DIR / "repairs.json").exists() else []
    all_ = [r for r in groups(c["family"]) if r["posted"] <= c["closing"]]
    row = lambda r: f"⟨{results.lit(r['id'])}, {results.lit(r['trial'])}, {results.lit(r['drug'])}, {results.opt(r['better'])}, {results.opt(r['events'])}, {results.opt(r['patients'])}, {r['posted']}⟩"
    released, proved = had("released"), had("proved")
    name = released["answer"] if released else ""
    proof = (f"/-- the model's own proof of the released answer. -/\ntheorem released_proved : P2.Q {json.dumps(name)} := P2.RunP2Answer.certified\n\n" if released else "")
    fetched = "records2" if had("fetched") else "[]"
    head = (f"import PaperClaims\nimport LoopTests.Run3\nimport LoopTests.RunEntries\nimport LoopTests.Run2\n" + ("import LoopTests.Answers.RunP2Answer\n" if released else "")
            + f"/-! Result of the full run. Written by `run.py score`; every line is checked by Lean. -/\nnamespace {NS}.Run\nopen PaperClaims\n\n"
            "/-- everything the source had posted for this condition by the closing date, on any medicine. -/\ndef postedThen : List Group :=\n  [" + ",\n   ".join(map(row, all_)) + "]\n\n" + proof +
            f"/-- the run, from its log. -/\ndef run : PaperClaims.Run Group :=\n  {{ certifiedAt := {had('certified')['at']}, startedAt := {had('started')['at']}, req := fun t d => decide (Req t d), rule := allowed,\n"
            f"    options := options, atStart := records1, posted := postedThen, fetched := {fetched}, answer := {json.dumps(name)},\n"
            f"    entriesBefore := {results.lit(list(LEMMAS))}, used := {results.lit(proved['used'] if proved else [])}, released := {results.opt(name or None)},\n"
            f"    later := {'run_later.value' if had('later opened') else '[]'}, saidAfter := {results.lit(bool(had('kept')))}, handHelp := {results.lit(help_)} }}\n\n")
    path, lines, told = PROJECT / "LoopTests/Results/FullRun.lean", [], {}
    save(path, head + f"end {NS}.Run\n")
    loop.build("LoopTests.Results.FullRun")
    for key, about, claim in (("completes", "The run went through all seven handoffs with no help by hand.", "LoopCompletes run"),
                              ("corrected", "The later result overturned the answer, so a correction was needed.", "CorrectionExercised run")):
        told[key], line = results.decide(key, about, claim, "LoopTests.Results.FullRun", f"{NS}.Run")
        lines.append(line)
        print(f"{'holds' if told[key] else 'FAILS'}: {about}")
    save(path, head + "\n".join(lines) + f"end {NS}.Run\n")
    loop.build("LoopTests.Results.FullRun")
    save(RESULTS / "run-claims.json", told)


if __name__ == "__main__":
    held = loop.alone()
    if sys.argv[1] in ("draw", "entries", "go", "score") and not shutil.which("organum"):
        sys.exit("the organum tool is not on the PATH (REHEARSAL.md says how to install it)")
    try:
        {"cases": cases, "draw": draw, "entries": entries, "show": show, "certify": certify, "go": go, "score": score}[sys.argv[1]]()
    except loop.Stop as e:
        sys.exit(f"Stopped: {e}\nNothing is lost. The same command goes on from here.")
