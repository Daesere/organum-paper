"""Turns the saved results of the reasoning test and the record check into Lean, where each claim is decided.

  results.py reason     writes LoopTests/Checked.lean and LoopTests/Results/Reasoning.lean, and compiles them
  results.py main       after all four tests: LoopTests/Results/Main.lean, the main claim or its negation

Every accepted attempt comes with the model's own proof on the records as entered, and with our proof that its answer
still meets the challenge on the checked records, or that it doesn't. If a line here were wrong, Lean would refuse it.
Which statements hold is not chosen here: Lean decides each claim, and the file says it or its negation."""
import ast
import json
import math
import re
import subprocess
import sys

import draw
import loop
import reason
import records
import table
from loop import NS, PROJECT, RESULTS, read, save

RAW = [dict(r) for r in draw.T]                                 # the table as entered


def lit(x):
    """A Python value as Lean text."""
    if x is None:
        return "none"
    if isinstance(x, bool):
        return str(x).lower()
    if isinstance(x, str):
        return json.dumps(x, ensure_ascii=False)
    if isinstance(x, (list, tuple)):
        return "[" + ", ".join(map(lit, x)) + "]"
    return str(x)


def opt(x):
    return "none" if x is None else f"(some {lit(x)})"


def checked_lit(c):
    return f"⟨{lit(c['record'])}, [" + ", ".join(f"({lit(f)}, {opt(ok)})" for f, ok in c["fields"]) + "]⟩"


def attempt_lit(a):
    return (f"⟨{lit(a['accepted'])}, {lit(a['used'])}, {a['tries']}, {a['cents']},\n    [" + ", ".join(f"row {i}" for i in a["rows"])
            + f"], {opt(a['holds'])}⟩")


# --- the checked records ----------------------------------------------------------------------------------------------

def corrected():
    """The rows as their sources give them, and the marks of the check."""
    typed = {"placebo": lambda v: v == "true", "better": lambda v: None if v == "" else v == "true", "gain": lambda v: v if v else None}
    rows = [{k: typed[k](v) if k in typed else (None if v == "" else int(v)) if k not in ("id", "trial", "drug") else v for k, v in r.items()}
            for r in records.csv.DictReader(open(PROJECT / "data/arms_checked.csv", encoding="utf-8"))]
    for r in rows:
        if r["gain"] is None:                                   # no posted change, so the arm can't count
            r.update(gain="0", better=None)
    return rows, read(RESULTS / "checked.json")


def rows_lean(rows):
    return "[" + ",\n   ".join("{ " + ", ".join(f"{k} := {opt(v) if k in ('better', 'events', 'patients', 'compEvents', 'compPatients') else v if k == 'gain' else lit(v)}"
                                                  for k, v in r.items() if k in table.COLUMNS) + " }" for r in rows) + "]"


def checked_module(rows, sets):
    """The words that read the table, and the challenges, once more on the checked rows. Their text is copied, not retyped."""
    w = (PROJECT / "LoopTests/Words.lean").read_text(encoding="utf-8")
    a, b = w.index("/-- the arms of a drug that count"), w.index("/-- an arm's serious events, in percent")
    lemma = (PROJECT / "LoopTests/Lemmas.lean").read_text(encoding="utf-8")
    c, d = lemma.index("/-- a drug with an arm"), lemma.index("/-- a straight line")
    q = "\n".join(reason.lean_question(x) for s in sets for x in reason.challenges(s))
    save(PROJECT / "LoopTests/Checked.lean", f"import LoopTests.Words\nimport LoopTests.Lemmas\n/-! The same words and challenges on the records as their sources give them.\n"
         f"Written by `results.py` from data/arms_checked.csv, `Words.lean` and the drawn challenges. -/\nnamespace {NS}.Checked\n\n/-- the records after the check. -/\n"
         f"def table : List Arm :=\n  {rows_lean(rows)}\n\n{w[a:b]}{lemma[c:d]}{q}\nend {NS}.Checked\n")


# --- does an answer still hold? ---------------------------------------------------------------------------------------

def use(rows):
    draw.T[:] = rows


def right_on(rows, c):
    use(rows)
    return draw.solve(c["rule"][0], c["rule"][1], c["rule"][2], params(c))[0]


def params(c):
    """The rule as draw.py wants it, back from JSON."""
    kind, _, _, p = c["rule"]
    q = lambda s: draw.F(str(s))
    return (q(p[0]), q(p[1])) if kind == "A" else (q(p[0]), tuple(p[1])) if kind == "C" else p


def variants(rows, marks):
    """The table with each unreadable value set to what it could be, one value at a time."""
    could = {"placebo": lambda r: [True, False], "better": lambda r: [True, False, None], "gain": lambda r: ["-5", "5"],
             "events": lambda r: [None, 0, r["patients"] or 0], "patients": lambda r: [None, max(1, r["events"] or 1), 100000],
             "compEvents": lambda r: [None, 0, r["compPatients"] or 0], "compPatients": lambda r: [None, max(1, r["compEvents"] or 1), 100000],
             "drug": lambda r: ["another medicine"] + sorted({x["drug"] for x in rows})}
    for i, c in enumerate(marks):
        for f, ok in c["fields"]:
            if ok is None:
                for v in could[f](rows[i]):
                    yield rows[:i] + [{**rows[i], f: v}] + rows[i + 1:]


def holds(c, name, rows, marks):
    """Whether the answer meets the challenge on the checked rows; None if an unreadable value could change that."""
    ok = lambda t: (name in right_on(t, c)) if name else not right_on(t, c)
    now = ok(rows)
    return None if any(ok(t) != now for t in variants(rows, marks)) else now


# --- the attempts -----------------------------------------------------------------------------------------------------

def scored(c, kind, rows, marks, entry_ids):
    s = read(RESULTS / f"reason/{c['id']}{kind}.json")
    if not s["done"]:
        sys.exit(f"{c['id']}{kind} is not finished")
    a = {"accepted": s["accepted"], "tries": sum(not r["free"] for r in s["replies"]), "cents": math.ceil(100 * sum(r["usd"] for r in s["replies"]) - 1e-9),
         "used": [], "rows": [], "holds": None}
    if not s["accepted"]:
        return a, f"unsolved {attempt_lit(a)} rfl"
    name = None if s["answer"] == "NONE" else s["answer"]
    mine = f"{c['id']}.{kind}.certified"
    used = {u.removeprefix(NS + ".").split(".")[0] for u in loop.uses(f"LoopTests.Answers.{c['id']}{kind}", f"{NS}.{mine}", NS) if ".Earlier." in u}
    a["used"] = sorted(used & set(entry_ids))
    key = "id" if c["rule"][0] == "C" else "drug"
    a["rows"] = [i for i, r in enumerate(rows) if name is None or r[key] == name or RAW[i][key] == name]
    a["holds"] = holds(c, name, rows, marks)
    said, right = reason.own(name), right_on(rows, c)
    use(rows)
    proof = draw.proof({**c, "right": [name] if name else []}) if a["holds"] else draw.refute({**c, "right": right}, name) if a["holds"] is False else None
    lemma = (f"namespace {NS}.Checked.{c['id']}\n/-- {kind}: the answer on the checked records. -/\ntheorem {kind} : {'¬ ' if a['holds'] is False else ''}"
             f"Solves Q {said} := {proof}\nend {NS}.Checked.{c['id']}\n") if proof else ""
    fit = f"Checked.{c['id']}.{kind}"
    back = {True: f"⟨{mine}, fun _ => {fit}, fun h => (by cases h)⟩", False: f"⟨{mine}, fun h => (by cases h), fun _ => {fit}⟩",
            None: f"⟨{mine}, fun h => (by cases h), fun h => (by cases h)⟩"}[a["holds"]]
    return a, (lemma, f"⟨{attempt_lit(a)},\n    Solves {c['id']}.Q {said}, Solves Checked.{c['id']}.Q {said}, fun _ => {back}⟩")


def decide(name, about, claim, module="LoopTests.Results.Reasoning", space=f"{NS}.Results"):
    """The claim or its negation, whichever Lean accepts."""
    how = "by " + (f"unfold {claim.split()[0]}; " if claim.split()[0] in ("Level1a", "Levels3", "Fits3", "LevelItems") else "") + "decide +kernel"
    for no in ("", "¬ "):
        ok, out = loop.lean("LoopTests.Scratch", f"import {module}\nnamespace {space}\nopen PaperClaims\ntheorem x : {no}{claim} := {how}\nend {space}\n")
        if ok:
            return not no, f"/-- {about}{'' if not no else ' IT FAILED.'} -/\ntheorem {name}{'' if not no else '_fails'} : {no}{claim} := {how}\n"
    sys.exit(f"Lean decided neither {name} nor its negation: {out[:600]}")


def reasoning():
    e, (rows, marks) = read(RESULTS / "entries.json"), corrected()
    checked_module(rows, ["test"])
    pairs, lemmas, items, imports = [], [], [], []
    for c in reason.challenges("test"):
        both = []
        for kind in ("With", "Alone"):
            a, line = scored(c, kind, rows, marks, e["kept"])
            if a["accepted"]:
                imports.append(f"LoopTests.Answers.{c['id']}{kind}")
                lemmas += [line[0]] if line[0] else []
                line = line[1]
            items.append(line)
            both.append(attempt_lit(a))
        pairs.append(f"⟨{lit(c['id'])}, {both[0]},\n   {both[1]}⟩")
    entries = "[" + ", ".join(f"({lit(i)}, {lit(loop.SONNET)})" for i in e["kept"]) + "]"
    ids = f"(LoopTests.table.map (·.id))"
    full = read(RESULTS / "readers.json")["read_in_full_by_a_person"] if (RESULTS / "readers.json").exists() else [m["record"] for m in marks]
    body = (f"/-- the record check: what was found for every field of every record, by a person, or by an AI with a person settling the differences. -/\ndef checkedRecords : List Checked :=\n  [" + ",\n   ".join(map(checked_lit, marks)) + "]\n"
            f"/-- the records that a person read in full. -/\ndef readByPerson : List String := {lit(full)}\n\n"
            f"/-- one of them, by its place in the table. -/\ndef row (i : Nat) : Checked := checkedRecords.getD i ⟨\"\", []⟩\n\n"
            f"/-- the earlier entries that could be used, and who wrote them. -/\ndef entries : List (String × String) := {entries}\n\n"
            f"/-- the results: every challenge with the entries and without. -/\ndef pairs : List Pair :=\n  [" + ",\n   ".join(pairs) + "]\n\n"
            "/-- every attempt with the challenge it answers and the proof of its outcome. -/\ndef scored : List Scored :=\n  [" + ",\n   ".join(items) + "]\n\n"
            "/-- the results are exactly the attempts that carry such a proof. -/\ntheorem all_backed : scored.map (·.attempt) = pairs.flatMap (fun p => [p.withE, p.without]) := rfl\n")
    head = "import LoopTests.Scored\nimport LoopTests.Checked\nimport LoopTests.Questions\n" + "".join(f"import {i}\n" for i in imports)
    text = lambda claims: (f"{head}/-! Results of the record check and of the reasoning test. Written by `results.py`; every line is checked by Lean. -/\n\n"
                           + "\n".join(lemmas) + f"\nnamespace {NS}.Results\nopen PaperClaims\n\n{body}\n{claims}end {NS}.Results\n")
    path = PROJECT / "LoopTests/Results/Reasoning.lean"
    save(path, text(""))
    loop.build("LoopTests.Results.Reasoning")
    n = {"wrong": sum(any(f[1] is False for f in m["fields"]) for m in marks)}
    n["unclear"] = sum(any(f[1] is None for f in m["fields"]) and not any(f[1] is False for f in m["fields"]) for m in marks)
    got = [[read(RESULTS / f"reason/{c['id']}{k}.json")["accepted"] for c in reason.challenges("test")] for k in ("With", "Alone")]
    claims = [("fits_records", "Every record that the test uses was checked, once and in order.", f"Fits1a {ids} {lit(records.FIELDS)} checkedRecords"),
              ("level_records", "How many records are wrong, and how many could not be told.", f"Level1a checkedRecords {n['wrong']} {n['unclear']}"),
              ("read_by_person", "How many of them a person read in full. For the others an AI read the source, and a person settled the differences.",
               f"(readByPerson.length = {len(full)} ∧ readByPerson.Nodup ∧ ∀ i ∈ readByPerson, i ∈ checkedRecords.map (·.record))"),
              ("fits", "The results have the planned size and kept to the limits.", f"Fits3 {lit(loop.OPUS)} entries pairs"),
              ("levels", "How many challenges were solved with the entries, and without.", f"Levels3 pairs {sum(got[0])} {sum(got[1])}"),
              ("solves", "The AI found and proved at least one answer by itself.", "AISolves pairs"),
              ("answer_right", "At least one answer is right to its sources.", "SomeAnswerRight pairs"),
              ("help", "Side claim: earlier entries help the AI solve more challenges.", "EntriesHelp pairs"),
              ("cheaper", "Of the challenges solved both ways, entries make them cheaper.", "EntriesCheaper pairs")]
    told, lines = {}, []
    for c in claims:
        told[c[0]], line = decide(*c)
        lines.append(line)
    save(path, text("\n".join(lines)))
    loop.build("LoopTests.Results.Reasoning")
    save(RESULTS / "reasoning-claims.json", told)
    for (k, about, _) in claims:
        print(f"{'holds' if told[k] else 'FAILS'}: {about}")


# --- the main claim ---------------------------------------------------------------------------------------------------

def method(name, model, prompts, tries, cents, code, runner=True):
    """A method as the definition of simple wants it. Code: the shared runner, and the functions that make its messages
    and read its replies. Drawing the questions and scoring are left out. Rounds: drawn/rounds.json, kept by hand."""
    count = len((loop.HERE / "loop.py").read_text(encoding="utf-8").splitlines()) if runner else 0
    for f, names in code.items():
        tree = ast.parse((loop.HERE / f).read_text(encoding="utf-8"))
        count += sum(n.end_lineno - n.lineno + 1 for n in tree.body if isinstance(n, ast.FunctionDef) and n.name in names)
    said = sum(len((loop.HERE / "prompts" / p).read_text(encoding="utf-8").split()) for p in prompts)
    return (f"{{ name := {lit(name)}, models := {lit([model] if model else [])}, trained := false, words := {said}, tries := {tries}, "
            f"limit := {opt(cents)}, code := {count}, rounds := {read(loop.HERE / 'drawn/rounds.json')[name]} }}")


def main():
    import run
    cap = int(loop.CAP * 100)
    ask = {"reason.py": ("lean_question", "message", "one", "system", "own")}
    methods = [method("reasoner", loop.OPUS, ["solver.md", "entries-note.md"], 3, cap, ask), method("entry writer", loop.SONNET, ["solver.md", "writer-note.md"], 3, cap, ask),
               method("solver in the full run", loop.OPUS, ["run-solver.md"], 3, cap, {"run.py": ("words", "shown", "ask", "judge", "used", "reason_at")})]
    check = subprocess.run(["organum", "check"], cwd=PROJECT, capture_output=True, text=True)
    print((check.stdout + check.stderr).strip())
    entries = sum(read(f)["accepted"] for f in RESULTS.glob("reason/[TE]*.json")) + len(run.LEMMAS) + sum(bool(run.had(s)) for s in ("proved", "answered again"))
    version = subprocess.run(["organum", "--version"], capture_output=True, text=True).stdout.strip() or "organum-tool d12b471"
    path, space = PROJECT / "LoopTests/Results/Main.lean", f"{NS}.Main"
    head = ("import LoopTests.Results.Reasoning\nimport LoopTests.Results.FullRun\nimport LoopTests.Results.Kinds\n/-! The four tests together. Written by `results.py main`; every line is checked by Lean. -/\n"
            f"namespace {space}\nopen PaperClaims\n\n/-- the results of the reasoning test and the full run. -/\ndef evidence : Evidence Group := ⟨Results.pairs, LoopTests.Run.run⟩\n\n"
            "/-- every method that the tests used, beside the readers of the kinds of data. -/\ndef methods : List Method :=\n  [registryProgram,\n   " + ",\n   ".join(methods) + "]\n\n"
            f"/-- entries of the reasoning test and the full run, and how many of them the tool recorded and checked. -/\ndef tool : ToolFacts := ⟨\"v0.2.0\", {lit(version)}, {entries}, {entries if check.returncode == 0 else 0}⟩\n\n")
    save(path, head + f"end {space}\n")
    loop.build("LoopTests.Results.Main")
    lines, told = [], {}
    for key, about, claim in (("supported", "The reasoning test and the full run support the main claim.", "TestsSupportMain evidence"),
                              ("all_simple", "Every method is simple.", "(∀ m ∈ methods, Simple m)"), ("tool_carries", "The tool carried every entry.", "ToolCarriesTests tool"),
                              ("in_practice", "Part 2 of the main claim: it can be done in practice.", "InPractice evidence KindsResults.kinds methods tool")):
        told[key], line = decide(key, about, claim, "LoopTests.Results.Main", space)
        lines.append(line)
        print(f"{'holds' if told[key] else 'FAILS'}: {about}")
    if told["in_practice"]:
        lines.append("/-- THE MAIN CLAIM, both parts. -/\ntheorem main_claim : MainClaim evidence KindsResults.kinds methods tool := main_from_practice _ _ _ _ in_practice\n\n#print axioms main_claim\n")
    save(path, head + "\n".join(lines) + f"end {space}\n")
    loop.build("LoopTests.Results.Main")
    print("THE MAIN CLAIM IS PROVED from these results." if told["in_practice"] else "The main claim is not supported by these results.")


if __name__ == "__main__":
    held = loop.alone()
    {"reason": reasoning, "main": main}[sys.argv[1]]()
