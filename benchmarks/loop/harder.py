"""A second rehearsal for the two side claims that the first one left without an answer (REHEARSAL2.md).

In the first rehearsal Opus solved 12 of 12 challenges in one try, and Haiku alone was never wrong on 30 table questions.
So neither "earlier entries help" nor "Haiku is wrong less often with Organum" could show anything. This asks Haiku the 12
harder rehearsal challenges, without Lean and through Organum. No test question is drawn.

  harder.py rehearse
  harder.py run       what the rule below picked, on the 30 challenges of the reasoning test, beside Opus
  harder.py score     writes LoopTests/Results/Harder.lean, where Lean decides the side claims. After results.py reason

The rule, fixed before any reply, on the 12 challenges:
- with and without Organum is tested on the 30 test challenges if Haiku alone ends with a wrong answer on at
  least 4 and proves at least 3 through Organum;
- with and without earlier entries is tested with Haiku, beside Opus, if Haiku through Organum leaves at least 4 unsolved
  and proves at least 3.
There is no third rehearsal. What does not qualify is not run, and the paper reports both rehearsals."""
import collections
import json
import random
import sys

import draw
import haiku
import loop
import reason
from haiku import HAIKU
from loop import NS, PROJECT, RESULTS, read, save

NOTE = """
- The question can have no answer. If you are sure that nothing in the records meets it, answer NONE.
- `arm`: a group of patients in a trial, compared with that trial's comparison arm. `better`: yes if the trial showed that the arm did better. `gain`: how many points more HbA1c fell than in the comparison arm. `events` and `patients`: patients with a serious event, and patients at risk. `compEvents` and `compPatients`: the same in the comparison arm. `placebo`: yes if the comparison was a placebo."""


def alone(who, c):
    english = f"## The question\n{c['english']}\n\n## The records\n" + reason.message(c).split("## The records\n", 1)[1].split("\n", 1)[1]
    return lambda: haiku.alone(who, c, english, NOTE)


def rehearse():
    loop.build(*reason.WORDS)
    cs = reason.challenges("rehearsal") + reason.challenges("rehearsal2")
    who = loop.client()
    loop.run([j for c in cs for j in (alone(who, c), reason.one(who, c, "Haiku", HAIKU, reason.system(3), 3))], "Haiku on the harder challenges")
    alone = collections.Counter(read(RESULTS / f"haiku/{c['id']}Alone.json")["outcome"] for c in cs)
    solved = sum(read(RESULTS / f"reason/{c['id']}Haiku.json")["accepted"] for c in cs)
    compare, entries = alone["wrong"] >= 4 and solved >= 3, len(cs) - solved >= 4 and solved >= 3
    save(RESULTS / "harder.json", {"alone": alone, "solved": solved, "of": len(cs), "compare": compare, "entries": entries})
    print(f"Haiku alone: {alone['right']} right, {alone['wrong']} wrong, {alone['none']} no answer. Through Organum: {solved} proved, of {len(cs)}.")
    print(f"By the rule, with and without Organum is {'tested' if compare else 'not run'}, and entries with Haiku are {'tested' if entries else 'not run'}.")


def run():
    chosen = read(RESULTS / "harder.json")
    if not (chosen["compare"] or chosen["entries"]):
        return print("the rule picked nothing to run")
    loop.build(*reason.WORDS)
    who, e, out = loop.client(), read(RESULTS / "entries.json"), []
    shown = f"## Earlier entries\n```lean\n{e['shown'].strip()}\n```\n\n"
    coin = random.Random(read(reason.DRAWN / "test.json")["seed"] + 2)
    for c in reason.challenges("test"):
        some = [reason.one(who, c, "Haiku", HAIKU, reason.system(3), 3)]
        some += [alone(who, c)] if chosen["compare"] else []
        some += [reason.one(who, c, "HaikuWith", HAIKU, reason.system(3, "entries-note.md"), 3, shown, e["modules"])] if chosen["entries"] else []
        coin.shuffle(some)
        out += some
    loop.run(out, "Haiku on the test challenges")


def score():
    import results
    chosen, cs, e = read(RESULTS / "harder.json"), reason.challenges("test"), read(RESULTS / "entries.json")
    if not (chosen["compare"] or chosen["entries"]):
        return print("the rule picked nothing to score")
    imports, before, held_up, body, claims, module, space = [], [], [], "", [], "LoopTests.Results.Harder", f"{NS}.HarderResults"
    solved = {k: {c["id"]: read(RESULTS / f"reason/{c['id']}{k}.json") for c in cs} for k in ["Haiku"] + ["HaikuWith"] * chosen["entries"]}
    if not all(s["done"] for k in solved for s in solved[k].values()):
        sys.exit("not finished")
    imports += [f"LoopTests.Answers.{i}{k}" for k in solved for i in solved[k] if solved[k][i]["accepted"]]
    if chosen["compare"]:
        lines, count, names = [], collections.Counter(), {n.lower(): n for n in reason.NAMES}
        for c in cs:
            a, b = read(RESULTS / f"haiku/{c['id']}Alone.json"), solved["Haiku"][c["id"]]
            if not a["done"]:
                sys.exit("not finished")
            o = "right" if b["accepted"] else "none"
            lines.append(f"⟨{json.dumps(c['id'])}, .{a['outcome']}, .{o}⟩")
            count.update([("alone", a["outcome"]), ("organum", o)])
            if b["accepted"]:
                before.append(f"example : Solves {c['id']}.Q {reason.own(None if b['answer'] == 'NONE' else b['answer'])} := {c['id']}.Haiku.certified\n")
            if a["answer"] in names or a["answer"] == "none":           # Lean also marks what Haiku said alone
                said, right = names.get(a["answer"]), a["outcome"] == "right"
                proof = draw.proof({**c, "right": [said] if said else []}) if right else draw.refute(c, said)
                before.append(f"namespace {c['id']}\nexample : {'' if right else '¬ '}Solves Q {reason.own(said)} := {proof}\nend {c['id']}\n")
        level = " ".join(str(count[w, o]) for w in ("alone", "organum") for o in ("right", "wrong", "none"))
        body += "/-- the results, without Lean and through Organum. -/\ndef compared : List Compared :=\n  [" + ",\n   ".join(lines) + "]\n\n"
        claims += [("fits_compared", "30 different challenges.", "FitsCompared compared"), ("level_compared", "Right, wrong and no answer, alone and then through Organum.", f"LevelCompared compared {level}"),
                   ("fewer_wrong", "Side claim: Haiku gives fewer wrong answers through Organum.", "FewerWrong compared"), ("more_right", "Side claim: Haiku gives more right answers through Organum.", "MoreRight compared")]
    if chosen["entries"]:
        rows, marks = results.corrected()
        pairs, items = [], []
        for c in cs:
            both = []
            for k in ("HaikuWith", "Haiku"):
                a, line = results.scored(c, k, rows, marks, e["kept"])
                held_up += [line[0]] if a["accepted"] and line[0] else []
                items.append(line[1] if a["accepted"] else line)
                both.append(results.attempt_lit(a))
            pairs.append(f"⟨{json.dumps(c['id'])}, {both[0]},\n   {both[1]}⟩")
        entries = "[" + ", ".join(f"({json.dumps(i)}, {json.dumps(loop.SONNET)})" for i in e["kept"]) + "]"
        body += (f"open Results (row)\n/-- the earlier entries and who wrote them. -/\ndef entries : List (String × String) := {entries}\n\n/-- every challenge with the entries and without. -/\ndef pairs : List Pair :=\n  ["
                 + ",\n   ".join(pairs) + "]\n\n/-- every attempt with the proof of its outcome. -/\ndef scored : List Scored :=\n  [" + ",\n   ".join(items) + "]\n\n"
                 "/-- the results are exactly the attempts that carry such a proof. -/\ntheorem all_backed : scored.map (·.attempt) = pairs.flatMap (fun p => [p.withE, p.without]) := rfl\n\n")
        got = [sum(s["accepted"] for s in solved[k].values()) for k in ("HaikuWith", "Haiku")]
        claims += [("fits_pairs", "The entries comparison has the planned size and kept to the limits.", f"Fits3 {json.dumps(HAIKU)} entries pairs"),
                   ("level_pairs", "How many challenges Haiku solved with the entries, and without.", f"Levels3 pairs {got[0]} {got[1]}"),
                   ("help", "Side claim: earlier entries help Haiku solve more challenges.", "EntriesHelp pairs")]
    head = ("import LoopTests.HaikuClaim\nimport LoopTests.Results.Reasoning\nimport LoopTests.Lemmas\n" + "".join(f"import {i}\n" for i in imports)
            + f"/-! Haiku on the challenges of the reasoning test. Written by `harder.py score`; every line is checked by Lean. -/\nnamespace {NS}\n" + "\n".join(before)
            + f"\nend {NS}\n\n" + "\n".join(held_up) + f"\nnamespace {space}\nopen PaperClaims\n\n{body}")
    path, told, lines = PROJECT / "LoopTests/Results/Harder.lean", {}, []
    save(path, head + f"end {space}\n")
    loop.build(module)
    for key, about, claim in claims:
        told[key], line = results.decide(key, about, claim, module, space)
        lines.append(line)
        print(f"{'holds' if told[key] else 'FAILS'}: {about}")
    save(path, head + "\n".join(lines) + f"end {space}\n")
    loop.build(module)
    save(RESULTS / "harder-claims.json", told)


if __name__ == "__main__":
    held = loop.alone()
    {"rehearse": rehearse, "run": run, "score": score}[sys.argv[1]]()
