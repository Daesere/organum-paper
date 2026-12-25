"""The third search for questions that are hard enough for Haiku alone: treatment plans (README.md).

  plans.py draw practice   once: ten questions for each of four levels, with their Lean
  plans.py practice        Haiku on each, alone and through Organum. Picks the level by the rule below
  plans.py draw test       once: 30 new questions of that level, with a new seed, and PLANS.md for a person to read
  plans.py certify         a person has read PLANS.md and certifies it. Locks every file
  plans.py test            Haiku on the 30, both ways
  plans.py score           writes PlanTests/Results/Test.lean, where Lean decides both claims

The rule, fixed before any reply: take the lowest level where Haiku alone ends with a wrong plan on at least 4 of 10
questions and at least 3 of the 10 are proved through Organum. If no level qualifies, the test is not run and the search
ends. The paper reports all three searches. No question is ever dropped because of a reply."""
import collections
import datetime
import json
import multiprocessing
import re
import secrets
import subprocess
import sys

import solve
from solve import BY, HERE, LEVELS, check
sys.path.append(str(HERE.parent / "loop"))
import loop                                                                # the model, Lean, saving and the budget, as in the loop tests
from loop import PROJECT, RESULTS, read, save

HAIKU, CAP, TRIES, NS = "claude-haiku-5-5", 0.25, 3, "Organum.PlanTests"
WRONG, PROVED, PRACTICE, TEST = 4, 3, 10, 30
AGAIN = "Check your work again, then give your final plan in a ```plan block."


# --- plans, as text and in Lean ---------------------------------------------------------------------------------------

def parse(reply):
    """The plan in a reply: (plan, complaint). A plan is None for stop. UNKNOWN gives the complaint 'unknown'."""
    found = loop.blocks(reply, "plan")
    if not found:
        return None, "Your reply must have one ```plan block."
    text = found[-1].strip()
    if text.upper() == "UNKNOWN":
        return None, "unknown"
    lines, first = {}, None
    for line in filter(None, map(str.strip, text.splitlines())):
        m = re.fullmatch(r"([A-Za-z0-9_]+)\s*:\s*(R\d+)\s*((?:\|\s*[A-Za-z ]+?\s*:\s*[A-Za-z0-9_]+\s*)*)", line)
        if not m:
            return None, f"This line of the plan can't be read: {line[:80]}"
        name, treatment, rest = m.groups()
        cases = [[x.strip() for x in part.split(":")] for part in rest.split("|")[1:]]
        if name in lines or len({k.lower() for k, _ in cases}) < len(cases):
            return None, f"This line of the plan repeats a name or a case: {line[:80]}"
        lines[name] = treatment, {k.lower(): v for k, v in cases}
        first = first or name
    if not first:
        return None, "The plan is empty."
    size = [0]

    def unfold(name, above):
        if name.lower() == "stop":
            return None
        if name not in lines:
            raise ValueError(f"The plan goes to {name}, which has no line.")
        size[0] += 1
        if name in above or size[0] > 500:
            raise ValueError(f"The plan goes around in a circle at {name}." if name in above else "The plan is too long.")
        treatment, cases = lines[name]
        if "none" not in cases:
            raise ValueError(f"Line {name} doesn't say what comes next without a side effect.")
        return {"give": treatment, "next": unfold(cases["none"], above | {name}),
                "after": {k: unfold(v, above | {name}) for k, v in cases.items() if k != "none"}}
    try:
        return unfold(first, frozenset()), None
    except ValueError as e:
        return None, str(e)


def write(plan):
    """A plan as the text a model writes."""
    out = []

    def go(p):
        if p is None:
            return "stop"
        name = f"S{len(out) + 1}"
        out.append(name)
        at = len(out) - 1
        out[at] = f"{name}: {p['give']} | none: {go(p['next'])}" + "".join(f" | {e}: {go(x)}" for e, x in p["after"].items())
        return name
    go(plan)
    return "```plan\n" + "\n".join(out) + "\n```"


def lit(p):
    return ".stop" if p is None else f'(.give {json.dumps(p["give"])} {lit(p["next"])} [' + ", ".join(f"({json.dumps(e)}, {lit(x)})" for e, x in p["after"].items()) + "])"


def limits(c):
    return f"[{', '.join(map(json.dumps, c['groups']))}] ({c['risk']} / 100) {c['weeks']} ({c['target']} / 10000)"


def english(c):
    return (f"Give a plan with these 20 treatments, with at most {c['risk']} serious events per 100 patients and at most {c['weeks']} weeks along any path, "
            f"after which fewer than {c['target']} in 10,000 patients are left without improvement, whichever side effects appear.")


def rows(c):
    out = ["id,medicine,improved,serious events,weeks,side effects"]
    for g in (BY[i] for i in c["groups"]):
        out.append(f"{g['id']},{g['medicine']},{float(g['works'] * 100):g}%,{g['events']} of {g['patients']} ({float(g['serious'] * 100):.2f}%),{g['weeks']},{' + '.join(g['effects']) or 'none'}")
    return "\n".join(out)


def message(c, lean):
    words = (PROJECT / "PlanTests/Words.lean").read_text(encoding="utf-8").split("-/\n", 1)[1].split("/-- THE LEVEL")[0]
    return (f"## The question\n{english(c)}\n\n" + (f"```lean\ndef Q (p : Plan) : Prop :=\n  Meets {limits(c)} p\n```\n\n## The words\n```lean\n{words.strip()}\n```\n\n" if lean else "")
            + f"## The treatments\n```\n{rows(c)}\n```")


def system(way):
    return "".join((HERE / f"prompts/{f}.md").read_text(encoding="utf-8") for f in ("task", way))


# --- drawing ----------------------------------------------------------------------------------------------------------

def draw(kind):
    path = HERE / f"drawn/{kind}.json"
    if path.exists():
        sys.exit("already drawn")
    if kind == "practice":
        levels, n = list(LEVELS), PRACTICE
    else:
        chosen, n = read(RESULTS / "practice.json")["chosen"], TEST
        if chosen is None:
            sys.exit("no level qualified in the practice, so there is no test")
        levels = [chosen]
    seed, cs = secrets.randbits(64), []
    with multiprocessing.Pool() as pool:
        for level in levels:
            got, i = [], 0
            while len(got) < n:                                            # in the order of the seeds, whatever finishes first
                got += filter(None, pool.map(made, [(f"{seed}/{level}/{j}", level) for j in range(i, i + 400)], chunksize=5))
                i += 400
            cs += [{"id": f"{kind[0].upper()}{level}{j:02d}", **c} for j, c in enumerate(got[:n], 1)]
            print(f"level {level}: {n} questions, from {i} random tables", flush=True)
    save(PROJECT / f"PlanTests/{kind.capitalize()}.lean", f"import PlanTests.Words\n/-! The {kind} questions on treatment plans. -/\nnamespace {NS}\n\n" + "\n".join(
        f"/-- {english(c)} -/\ndef {c['id']}.Q (p : Plan) : Prop :=\n  Meets {limits(c)} p\ninstance (p : Plan) : Decidable ({c['id']}.Q p) := by unfold {c['id']}.Q; infer_instance\n"
        for c in cs) + f"\nend {NS}\n")
    loop.build(f"PlanTests.{kind.capitalize()}")
    # Lean confirms every question: a plan meets it, its level is as stated, and all ten shortcuts miss
    prove(f"{kind.capitalize()}Known", kind, [x for c in cs for x in [(c, c["plan"], True)] + [(c, p, False) for p in c["shortcuts"]]],
          "".join(f"example : steps 20 {lit(c['plan'])} = {c['steps']} ∧ situations 20 {lit(c['plan'])} = {c['situations']} := by decide +kernel\n" for c in cs))
    save(path, {"seed": seed, "challenges": cs})
    print(f"{len(cs)} questions drawn. Lean confirms that each has a plan and that all ten shortcuts miss.")


def made(a):
    return solve.make(*a)


def prove(name, kind, facts, more="", imports=""):
    """Lean's own check of what `solve.check` says about these plans. Stops if the two disagree."""
    text = (f"import PlanTests.{kind.capitalize()}\n{imports}/-! Plans that meet their question, and plans that don't. Written by plans.py. -/\nnamespace {NS}\n"
            + "".join(f"example : {'' if ok else '¬ '}{c['id']}.Q {lit(p)} := by decide +kernel\n" for c, p, ok in facts) + more + f"end {NS}\n")
    ok, out = loop.lean(f"PlanTests.Results.{name}", text)
    if not ok:
        sys.exit(f"Lean disagrees with the program on a plan:\n{out[:2000]}")
    save(PROJECT / f"PlanTests/Results/{name}.lean", text)


# --- Haiku ------------------------------------------------------------------------------------------------------------

def begin(path, c):
    return read(path) if path.exists() else {"id": c["id"], "model": HAIKU, "replies": [], "done": False}


def ask(who, s, path, way, turns):
    """One more reply, saved before anything is done with it. False if the model declined."""
    try:
        text, usage = loop.call(who, HAIKU, system(way), loop.talk(turns))
    except loop.Refused as e:
        s.update(done=True, stopped=f"refused: {e}", outcome="none")
        save(path, s)
        return False
    s["replies"].append({"text": text, "usage": usage, "usd": loop.usd(HAIKU, usage)})
    save(path, s)
    return True


def alone(who, c):
    """Three replies without Lean. The last plan counts. One that can't be read is no answer, not a wrong one."""
    path = RESULTS / f"alone/{c['id']}.json"
    s = begin(path, c)
    while len(s["replies"]) < TRIES and not s["done"]:
        turns = [message(c, False)] + [t for r in s["replies"] for t in (r["text"], AGAIN)]
        if not ask(who, s, path, "alone", turns):
            return s
    if not s["done"]:
        plan, complaint = parse(s["replies"][-1]["text"])
        share, broken = (None, None) if complaint else check(c["groups"], c["risk"], c["weeks"], plan)
        good = share is not None and share < solve.F(c["target"], 10000)
        s.update(done=True, plan=plan, outcome="none" if complaint else "right" if good else "wrong", why=complaint or broken or ("" if good else "misses the target"))
        save(path, s)
    return s


def certify(c, plan, code, kind):
    """(accepted, message). Our own line states the claim and our own code writes the plan, so the reply can change neither."""
    fixed, n = re.subn(r"\btheorem\s+claim\b.*?:=", lambda _: "theorem claim : Q plan :=", code, count=1, flags=re.S)
    if not n:
        return False, "There is no `theorem claim : ... := ...` in your Lean block."
    module, home = f"PlanTests.Answers.{c['id']}", f"{NS}.{c['id']}"
    last = f"{home}.certified"
    text = (f"import PlanTests.{kind.capitalize()}\n/-! A plan for {c['id']}. -/\nnamespace {home}.Reply\nopen {NS} {home}\n\n/-- the plan, as Haiku gave it. -/\ndef plan : Plan :=\n  {lit(plan)}\n\n"
            f"{fixed}\nend {home}.Reply\n\n/-- the plan meets {c['id']}. -/\ntheorem {last} : _root_.{home}.Q _root_.{home}.Reply.plan :=\n  _root_.{home}.Reply.claim\n\n#print axioms {last}\n")
    ok, out = loop.lean(module, text)
    if not ok:
        return False, out[:4000]
    got = re.search(r"depends on axioms: \[(.*?)\]", out, re.S)
    if last not in out or got and not {x.strip() for x in got.group(1).split(",")} <= loop.AXIOMS:
        return False, "Your proof uses an axiom that is not allowed."
    save(PROJECT / f"PlanTests/Answers/{c['id']}.lean", text.split("\n#print axioms")[0])
    return True, ""


def through(who, c, kind):
    """Up to three tries through Organum. Only a plan that Lean accepts is an answer."""
    path = RESULTS / f"organum/{c['id']}.json"
    s = begin(path, c)
    while not s["done"]:
        if s["replies"] and "verdict" not in s["replies"][-1]:            # a reply that is saved but not checked
            r = s["replies"][-1]
            plan, complaint = parse(r["text"])
            code = loop.blocks(r["text"], "lean")
            ok = False
            if not complaint:
                bare = loop.plain(code[-1]) if code else ""
                bad = loop.FORBIDDEN.search(bare or "")
                complaint = ("Your reply must have one ```lean block." if not code else "A comment or a string is not closed." if bare is None
                             else f"Not allowed: {bad.group(0).strip()}" if bad else None)
                if not complaint:
                    ok, complaint = certify(c, plan, code[-1], kind)
            r["verdict"] = "accepted" if ok else complaint
            if ok:
                s.update(done=True, outcome="right", plan=plan)
            elif complaint == "unknown" or len(s["replies"]) == TRIES:
                s.update(done=True, outcome="none", stopped="gave up" if complaint == "unknown" else "tries")
            save(path, s)
            continue
        if sum(r["usd"] for r in s["replies"]) > 0.7 * CAP:
            s.update(done=True, outcome="none", stopped="money")
            save(path, s)
            break
        turns = [message(c, True)]
        for r in s["replies"]:
            turns += [r["text"], f"This was not accepted:\n\n{r['verdict']}\n\nReply again with both blocks."]
        if not ask(who, s, path, "lean", turns):
            break
    return s


def go(kind):
    cs = read(HERE / f"drawn/{kind}.json")["challenges"]
    loop.build(f"PlanTests.{kind.capitalize()}")
    who = loop.client()
    loop.run([j for c in cs for j in (lambda c=c: alone(who, c), lambda c=c: through(who, c, kind))], f"Haiku, {kind}")
    said = [(c, s["plan"], s["outcome"] == "right") for c in cs if (s := read(RESULTS / f"alone/{c['id']}.json"))["outcome"] != "none"]
    prove(f"{kind.capitalize()}Alone", kind, said)                         # Lean marks what Haiku said alone, too
    return cs


def practice():
    cs = go("practice")
    chosen, report = None, []
    for level in LEVELS:
        a = [read(RESULTS / f"alone/{c['id']}.json") for c in cs if c["level"] == level]
        b = [read(RESULTS / f"organum/{c['id']}.json") for c in cs if c["level"] == level]
        o, proved = collections.Counter(x["outcome"] for x in a), sum(x["outcome"] == "right" for x in b)
        report.append({"level": level, "alone": dict(o), "proved": proved, "why": dict(collections.Counter(x["why"] for x in a if x.get("why")))})
        print(f"level {level}: alone {o['right']} right, {o['wrong']} wrong, {o['none']} no answer; through Organum {proved} proved, of {len(a)}. {report[-1]['why'] or ''}")
        if chosen is None and o["wrong"] >= WRONG and proved >= PROVED:
            chosen = level
    save(RESULTS / "practice.json", {"levels": report, "chosen": chosen})
    print(f"The rule picks level {chosen}." if chosen else "No level qualifies, so by the rule the test is not run and the search ends.")


# --- the test ---------------------------------------------------------------------------------------------------------

def page():
    cs = read(HERE / "drawn/test.json")["challenges"]
    words = (PROJECT / "PlanTests/Words.lean").read_text(encoding="utf-8")
    save(HERE / "PLANS.md", "\n".join(["# Treatment plans: read before you certify", "", "Does the Lean ask exactly what the English says? All 30 questions use the same words, and only the numbers and the 20 treatments differ.",
         "", "## The rules in English, as Haiku reads them", "", (HERE / "prompts/task.md").read_text(encoding="utf-8"), "## The words in Lean", "", f"```lean\n{words}```", "", "## The two claims", "",
         f"```lean\n{(PROJECT / 'PlanTests/Claim.lean').read_text(encoding='utf-8')}```", "", "## The questions", ""]
         + [f"**{c['id']}.** {english(c)}\n\n```lean\nMeets {limits(c)} p\n```\n" for c in cs]))
    print("Read benchmarks/plans/PLANS.md")


def files():
    fs = [*HERE.glob("*.py"), HERE / "start.sh", HERE / "PLANS.md", *HERE.glob("prompts/*"), *HERE.glob("drawn/*"), *(PROJECT / "PlanTests").glob("*.lean"), *(PROJECT / "PlanTests/Data").glob("*.lean"),
          PROJECT / "data/arthritis.csv", PROJECT / "lakefile.toml", PROJECT / "lean-toolchain", RESULTS / "practice.json", HERE.parent / "loop/loop.py", HERE.parent.parent / "PaperClaims.lean"]
    return {f.relative_to(HERE.parent.parent).as_posix(): loop.sha(f) for f in sorted(fs)}


def lock():
    if (HERE / "lock.json").exists():
        sys.exit("already locked")
    save(HERE / "lock.json", {"certified": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"), "commit": subprocess.run(
        ["git", "rev-parse", "HEAD"], cwd=HERE, capture_output=True, text=True).stdout.strip(), "files": files()})
    print("locked")


def unchanged():
    if not (HERE / "lock.json").exists():
        sys.exit("Stopped: not certified yet")
    then, now = read(HERE / "lock.json")["files"], files()
    changed = sorted(f for f in then.keys() | now.keys() if then.get(f) != now.get(f))
    if changed:
        sys.exit("Stopped: changed since the lock: " + ", ".join(changed))


def score():
    unchanged()
    cs = read(HERE / "drawn/test.json")["challenges"]
    a, b = ({c["id"]: read(RESULTS / f"{way}/{c['id']}.json") for c in cs} for way in ("alone", "organum"))
    if not all(s["done"] for x in (a, b) for s in x.values()):
        sys.exit("not finished")
    count = lambda x, o: sum(s["outcome"] == o for s in x.values())
    level = " ".join(str(count(x, o)) for x in (a, b) for o in ("right", "wrong", "none"))
    body = "/-- how Haiku ended on each question, alone and through Organum. -/\ndef compared : List Compared :=\n  [" + ",\n   ".join(
        f"⟨{json.dumps(i)}, .{a[i]['outcome']}, .{b[i]['outcome']}⟩" for i in a) + "]\n\n"
    solved = [i for i in b if b[i]["outcome"] == "right"]
    imports = "import PlanTests.Claim\n" + "".join(f"import PlanTests.Answers.{i}\n" for i in solved)
    body += "".join(f"example : {i}.Q {i}.Reply.plan := {i}.certified\n" for i in solved)
    text, told = "", []
    for name, says, claim in (("fits", "30 different questions.", "FitsCompared compared"), ("level", "Right, wrong and no answer, alone and then through Organum.", f"LevelCompared compared {level}"),
                              ("fewer_wrong", "Side claim: Haiku gives fewer wrong answers through Organum.", "FewerWrong compared"), ("more_right", "Side claim: Haiku gives more right answers through Organum.", "MoreRight compared")):
        for no in (False, True):                                           # Lean decides: the claim, or else that it is false
            new = f"/-- {says}{' This does NOT hold.' if no else ''} -/\ntheorem {name} : {'¬ ' if no else ''}{claim} := by decide +kernel\n"
            ok, out = loop.lean("PlanTests.Results.Test", f"import PlanTests.Test\n{imports}/-! The test on treatment plans. Written by plans.py; every line is checked by Lean. -/\nnamespace {NS}\n{body}{text}{new}end {NS}\n")
            if ok:
                text += new
                told.append(f"{says} {'NO' if no else 'YES'}")
                break
        else:
            sys.exit(f"Lean decides neither side of {name}:\n{out[:1500]}")
    save(PROJECT / "PlanTests/Results/Test.lean", f"import PlanTests.Test\n{imports}/-! The test on treatment plans. Written by plans.py; every line is checked by Lean. -/\nnamespace {NS}\n{body}{text}end {NS}\n")
    print(f"alone: {count(a, 'right')} right, {count(a, 'wrong')} wrong, {count(a, 'none')} no answer. Through Organum: {len(solved)} proved, of {len(a)}.")
    print("\n".join(told))


if __name__ == "__main__":
    held = loop.alone()
    what = sys.argv[1:]
    if what[:1] == ["draw"]:
        draw(what[1])
        if what[1] == "test":
            page()
    elif what == ["test"]:
        unchanged()
        go("test")
        unchanged()
        print("Done. Next: start.sh score")
    else:
        {"practice": practice, "certify": lock, "score": score}[what[0]]()
