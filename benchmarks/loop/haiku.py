"""Option B: Haiku with and without Organum, on the same questions, records and number of replies (SPEC.md, section 8).

  haiku.py draw       once: ten practice questions for each table size
  haiku.py practice   both ways on every practice question; picks the table size by the rule below

  haiku.py draw test  30 new questions at the size the rule picked, with a new seed
  haiku.py run        the test
  haiku.py score      writes LoopTests/Results/Haiku.lean, where Lean decides both claims

The rule, fixed before any reply: take the shortest table where Haiku alone ends with a wrong answer on at least 4 of 10
questions and proves at least 3 of the 10 with Organum. New questions are then drawn at that size with a new seed. If no
size qualifies, the comparison is not run, and that is what the paper reports. The 100-row table has too few other
questions for a test, so if it is picked, the test uses 300 rows. No question is ever dropped because of a reply."""
import collections
import csv
import itertools
import json
import random
import secrets
import sys
from fractions import Fraction as F

import loop
from loop import HERE, NS, PROJECT, RESULTS, read, save

HAIKU, CAP = "claude-haiku-5-5", 0.25
SIZES, WRONG, PROVED = {"X": 100, "Y": 300, "Z": 719}, 4, 3
COND = {"didBetter": ("the group did better than its comparison group", lambda r: r["better"] is True),
        "large": ("at least 100 patients were at risk", lambda r: r["patients"] >= 100),
        "placebo": ("the comparison was a placebo", lambda r: r["placebo"]),
        "noMoreHarm": ("serious events were no more frequent than in the comparison group", lambda r: None not in (r["compEvents"], r["compPatients"])
                       and r["events"] * r["compPatients"] <= r["compEvents"] * r["patients"])}
ASK = {"low": ("has the lowest share of patients with a serious event, over those groups together", "harmed t P n * atRisk t P e ≤ harmed t P e * atRisk t P n"),
       "high": ("has the highest share of patients with a serious event, over those groups together", "harmed t P e * atRisk t P n ≤ harmed t P n * atRisk t P e"),
       "patients": ("has the most patients at risk, over those groups together", "atRisk t P e ≤ atRisk t P n")}


def rows():
    word = {"": None, "true": True, "false": False}
    out = [{k: word[v] if v in word else int(v) if v.isdigit() else v for k, v in r.items()} for r in csv.DictReader(open(PROJECT / "data/all.csv", encoding="utf-8"))]
    return out


ROWS = rows()


def solve(size, conds, ask, k=2):
    g = collections.defaultdict(list)
    for r in ROWS[:size]:
        if None not in (r["events"], r["patients"]) and all(COND[c][1](r) for c in conds):
            g[r["drug"]].append(r)
    g = {d: v for d, v in g.items() if len({r["trial"] for r in v}) >= k}
    score = {d: sum(r["patients"] for r in v) if ask == "patients" else F(sum(r["events"] for r in v), sum(r["patients"] for r in v)) for d, v in g.items()}
    best = (min if ask == "low" else max)(score.values(), default=None)
    return [d for d in score if score[d] == best], len(score)


def question(i, size, conds, ask, k=2):
    P = "(fun r => " + (" && ".join(("!" if c == "active" else "") + "r." + c for c in conds)) + ")"
    en = (f"Count only the groups whose serious events and patients are known, where {' and '.join(COND[c][0] for c in conds)}. Among the medicines "
          f"with such groups in at least {k} different trials, which one {ASK[ask][0]}?")
    fill = lambda s: s.replace("t P", f"(everyRow.take {size}) {P}")
    lean = (f"{fill('n ∈ names t P')} ∧ {fill(f'{k} ≤ trials t P n')} ∧\n  {fill('∀ e ∈ names t P')}, {fill(f'{k} ≤ trials t P e')} →\n    {fill(ASK[ask][1])}")
    return {"id": i, "size": size, "rule": [size, list(conds), ask] + [k] * (k != 2), "english": en, "lean": lean, "right": solve(size, conds, ask, k)[0]}


def draw(seed, letter, size, n, avoid=(), ks=(2,)):
    """n questions of one size: one right answer, at least 3 medicines to compare, no two alike."""
    pool = [(c, a, k) for k in ks for many in (1, 2, 3) for c in itertools.combinations(COND, many) for a in ASK]
    random.Random(seed).shuffle(pool)
    good = [x for x in pool if [size, list(x[0]), x[1]] + [x[2]] * (x[2] != 2) not in avoid and len((s := solve(size, *x))[0]) == 1 and s[1] >= 3]
    if len(good) < n:
        sys.exit(f"only {len(good)} questions of size {size} fit the rule")
    return [question(f"H{letter}{i:02d}", size, *x) for i, x in enumerate(good[:n], 1)]


def write_questions(module, about, cs):
    save(PROJECT / f"LoopTests/{module}.lean", f"import LoopTests.All\n/-! {about} -/\n"
         f"namespace {NS}\nopen All\n\n" + "\n".join(f"/-- {c['english']} -/\ndef {c['id']}.Q (n : String) : Prop :=\n  {c['lean']}\n"
         f"instance {c['id']}.dec (n : String) : Decidable ({c['id']}.Q n) := by unfold {c['id']}.Q; infer_instance\n" for c in cs) + f"\nend {NS}\n")


def draw_test():
    if (HERE / "drawn/haiku-test.json").exists():
        sys.exit("already drawn")
    size = read(RESULTS / "haiku-practice.json")["chosen"]
    if size is None:
        sys.exit("no size qualified in the practice, so the comparison is not run")
    seed, before = secrets.randbits(64), [c["rule"] for c in read(HERE / "drawn/haiku-practice.json")["challenges"]]
    cs = draw(seed, "T", max(size, 300), 30, before, (2, 3))
    save(HERE / "drawn/haiku-test.json", {"seed": seed, "challenges": cs})
    write_questions("HaikuTest", "The questions of the Haiku comparison.", cs)
    print("30 questions drawn")


def draw_practice():
    if sys.argv[2:] == ["test"]:
        return draw_test()
    if (HERE / "drawn/haiku-practice.json").exists():
        sys.exit("already drawn")
    seed, cs = secrets.randbits(64), []
    for letter, size in SIZES.items():
        cs += draw(seed, letter, size, 10)
    save(HERE / "drawn/haiku-practice.json", {"seed": seed, "challenges": cs})
    write_questions("HaikuPractice", "The practice questions of the Haiku comparison.", cs)
    print(len(cs), "practice questions drawn")


def table(size):
    cols = list(ROWS[0])
    cell = lambda v: "" if v is None else {True: "yes", False: "no"}[v] if isinstance(v, bool) else json.dumps(v, ensure_ascii=False) if "," in str(v) else str(v)
    return "\n".join([",".join(cols)] + [",".join(cell(r[k]) for k in cols) for r in ROWS[:size]])


def message(c, lean):
    words = "".join((PROJECT / f"LoopTests/{f}.lean").read_text(encoding="utf-8").split("-/\n", 1)[1] for f in ("RowAll", "All"))
    return (f"## The question\n{c['english']}\n\n" + (f"```lean\n/-- the question, for a name n. -/\ndef Q (n : String) : Prop :=\n  {c['lean']}\n```\n\n"
            f"## The words\n```lean\n{words}```\n\n" if lean else "") + "## The records\n`better`: yes or no, empty when the source doesn't say.\n"
            f"```\n{table(c['size'])}\n```")


def alone(who, c, text=None, note=""):
    """Three replies without Lean. The last answer counts."""
    path = RESULTS / f"haiku/{c['id']}Alone.json"
    s = read(path) if path.exists() else {"id": c["id"], "model": HAIKU, "replies": [], "done": False}
    turns = [text or message(c, False)]
    for r in s["replies"]:
        turns += [r["text"], "Check your work again, then give your final answer in an ```answer block."]
    while len(s["replies"]) < 3 and not s["done"]:
        try:
            text, usage = loop.call(who, HAIKU, (HERE / "prompts/haiku-alone.md").read_text(encoding="utf-8") + note, loop.talk(turns))
        except loop.Refused as e:
            s["stopped"] = f"refused: {e}"
            break
        s["replies"].append({"text": text, "usage": usage, "usd": loop.usd(HAIKU, usage)})
        turns += [text, "Check your work again, then give your final answer in an ```answer block."]
        save(path, s)
    said = loop.blocks(s["replies"][-1]["text"], "answer") if s["replies"] and "stopped" not in s else []
    said = " ".join(said[-1].split()).strip('"`').lower() if said else "unknown"
    s.update(done=True, answer=said, outcome="none" if said == "unknown" else "right" if said in [x.lower() for x in c["right"] or ["none"]] else "wrong")
    save(path, s)
    return s


def jobs(cs, module):
    who, names = loop.client(), sorted({r["drug"] for r in ROWS})
    lean = (HERE / "prompts/haiku-lean.md").read_text(encoding="utf-8")
    out = []
    for c in cs:
        out += [lambda c=c: alone(who, c),
                lambda c=c: loop.attempt(who, f"haiku/{c['id']}Lean", HAIKU, lean, message(c, True), c, names, ["LoopTests.All", module],
                                         f"LoopTests.Answers.{c['id']}Lean", 3, cap=CAP, statement="{q} {n}")]
    return out


def practice():
    cs = read(HERE / "drawn/haiku-practice.json")["challenges"]
    loop.build("LoopTests.HaikuPractice")
    loop.run(jobs(cs, "LoopTests.HaikuPractice"), "Haiku practice")
    chosen, report = None, []
    for letter, size in SIZES.items():
        a = [read(RESULTS / f"haiku/{c['id']}Alone.json") for c in cs if c["size"] == size]
        b = [read(RESULTS / f"haiku/{c['id']}Lean.json") for c in cs if c["size"] == size]
        o = collections.Counter(x["outcome"] for x in a)
        report.append({"rows": size, "alone": dict(o), "proved": sum(x["accepted"] for x in b)})
        print(f"{size} rows: alone {o['right']} right, {o['wrong']} wrong, {o['none']} no answer; with Organum {report[-1]['proved']} proved, of {len(a)}")
        if chosen is None and o["wrong"] >= WRONG and report[-1]["proved"] >= PROVED:
            chosen = size
    save(RESULTS / "haiku-practice.json", {"sizes": report, "chosen": chosen})
    print(f"The rule picks {chosen} rows." if chosen else "No size qualifies, so by the rule the comparison is not run.")


def run():
    loop.build("LoopTests.HaikuTest")
    loop.run(jobs(read(HERE / "drawn/haiku-test.json")["challenges"], "LoopTests.HaikuTest"), "Haiku test")


def score():
    import results
    cs, lines, proofs, imports = read(HERE / "drawn/haiku-test.json")["challenges"], [], [], []
    count = collections.Counter()
    for c in cs:
        a, b = (read(RESULTS / f"haiku/{c['id']}{k}.json") for k in ("Alone", "Lean"))
        if not (a["done"] and b["done"]):
            sys.exit(f"{c['id']} is not finished")
        o = "right" if b["accepted"] else "none"
        lines.append(f"⟨{json.dumps(c['id'])}, .{a['outcome']}, .{o}⟩")
        count.update([("alone", a["outcome"]), ("organum", o)])
        if b["accepted"]:
            imports.append(f"import LoopTests.Answers.{c['id']}Lean\n")
            proofs.append(f"example : {c['id']}.Q {json.dumps(b['answer'])} := {c['id']}.Lean.certified\n")
        said = {r["drug"].lower(): r["drug"] for r in ROWS}.get(a["answer"])
        if said:                                                # Lean also marks what the model said alone
            proofs.append(f"example : {'' if a['outcome'] == 'right' else '¬ '}{c['id']}.Q {json.dumps(said)} := by decide +kernel\n")
    head = ("import LoopTests.HaikuClaim\nimport LoopTests.HaikuTest\n" + "".join(imports) + f"/-! Result of the Haiku comparison. Written by `haiku.py score`; every line is checked by Lean. -/\nnamespace {NS}.HaikuResults\n\n"
            "/-! The marks: each accepted answer with the model's own proof, and each answer given alone, right or not. -/\n" + "".join(proofs) + "\n/-- the results. -/\ndef compared : List Compared :=\n  [" + ",\n   ".join(lines) + "]\n\n")
    path, told, out = PROJECT / "LoopTests/Results/Haiku.lean", {}, []
    save(path, head + f"end {NS}.HaikuResults\n")
    loop.build("LoopTests.Results.Haiku")
    level = " ".join(str(count[w, o]) for w in ("alone", "organum") for o in ("right", "wrong", "none"))
    for key, about, claim in (("fits", "30 different questions.", "FitsCompared compared"), ("level", "Right, wrong and no answer, alone and then through Organum.", f"LevelCompared compared {level}"),
                              ("fewer_wrong", "Haiku gives fewer wrong answers through Organum.", "FewerWrong compared"), ("more_right", "Haiku gives more right answers through Organum.", "MoreRight compared")):
        told[key], line = results.decide(key, about, claim, "LoopTests.Results.Haiku", f"{NS}.HaikuResults")
        out.append(line)
        print(f"{'holds' if told[key] else 'FAILS'}: {about}")
    save(path, head + "\n".join(out) + f"end {NS}.HaikuResults\n")
    loop.build("LoopTests.Results.Haiku")
    save(RESULTS / "haiku-claims.json", {**told, "counts": level})


if __name__ == "__main__":
    held = loop.alone()
    {"draw": draw_practice, "practice": practice, "run": run, "score": score}[sys.argv[1]]()
