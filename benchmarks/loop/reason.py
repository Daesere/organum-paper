"""Test 3, reasoning (SPEC.md, section 4).

  reason.py draw SETS    once for each set, such as `rehearsal rehearsal2` or `test earlier`; seeds from the operating system
  reason.py prove        proves the right answer to every challenge (no model)
  reason.py rehearse     challenges outside the test, without entries; sets the number of tries by the rule
  reason.py entries      Sonnet writes the earlier entries; the first 10 accepted that settle no test challenge are kept
  reason.py run          Opus, every challenge with and without the entries
"""
import json
import random
import re
import secrets
import sys

import draw
import loop
from table import COLUMNS, cell
from loop import HERE, NS, OPUS, PROJECT, RESULTS, SONNET, read, save

DRAWN = HERE / "drawn"
SETS = {"rehearsal": ("R", 6), "rehearsal2": ("S", 6), "test": ("T", 30), "earlier": ("E", 15)}
KEEP, ENOUGH, EASY = 10, 5, 5
WORDS = ["LoopTests.Words", "LoopTests.Questions"]
NAMES = sorted({r["drug"] for r in draw.T}) + [r["id"] for r in draw.T]
MANY = ("You have up to three tries. If a try fails, you see Lean's message and reply again with both blocks. A reply that is missing a "
        "block uses a try.")
prompt = lambda f: (HERE / "prompts" / f).read_text(encoding="utf-8").strip()


def system(tries, extra=None):
    text = prompt("solver.md")
    if MANY not in text:
        sys.exit("prompts/solver.md has changed")
    if tries == 1:
        text = text.replace(MANY, "You have one try. A reply that is missing a block uses it.")
    return text + ("\n\n" + prompt(extra) if extra else "")


def challenges(name):
    return read(DRAWN / f"{name}.json")["challenges"]


def drawn():
    return [s for s in SETS if (DRAWN / f"{s}.json").exists()]


def draw_sets():
    for name in sys.argv[2:]:
        if name in drawn():
            sys.exit(f"{name} is already drawn; a draw is never repeated")
        letter, n = SETS[name]
        seed = secrets.randbits(64)
        avoid = [c["rule"] for s in drawn() for c in challenges(s)]
        save(DRAWN / f"{name}.json", {"seed": seed, "challenges": draw.draw(seed, n, avoid, letter)})
        print(f"{n} drawn: {name}")
    questions()


def lean_question(c):
    return f"/-- {c['english']} -/\ndef {c['id']}.Q (n : String) : Prop :=\n  {c['lean']}\n"


def questions():
    save(PROJECT / "LoopTests/Questions.lean", "import LoopTests.Words\n/-! Every challenge drawn so far, written by "
         f"`reason.py draw`. -/\nnamespace {NS}\n\n" + "\n".join(lean_question(c) for s in drawn() for c in challenges(s)) + f"\nend {NS}\n")


def own(name):
    return f"(some {json.dumps(name)})" if name else "none"


def prove():
    """Our own proofs of the right answers. They are never shown to a model."""
    loop.build(*WORDS, "LoopTests.Lemmas")
    bad = []
    for s in drawn():
        for c in challenges(s):
            ok, out = loop.lean("LoopTests.Scratch", f"import LoopTests.Questions\nimport LoopTests.Lemmas\nnamespace {NS}.{c['id']}\n"
                                f"theorem right : Solves Q {own((c['right'] or [None])[0])} := {draw.proof(c)}\nend {NS}.{c['id']}\n")
            bad += [] if ok else [(c["id"], out[:500])]
        print(f"{s}: {len(challenges(s))} challenges, {len(bad)} not proved", flush=True)
    if bad:
        sys.exit(str(bad))


def message(c, entries=""):
    words = (PROJECT / "LoopTests/Words.lean").read_text(encoding="utf-8")
    words = (PROJECT / "LoopTests/Row.lean").read_text(encoding="utf-8") + re.sub(r"(?m)^import .*\n", "", words)
    rows = "\n".join([",".join(COLUMNS)] + [",".join({"true": "yes", "false": "no"}.get(cell(r[k]), cell(r[k])) for k in COLUMNS) for r in draw.T])
    return (f"## The question\n{c['english']}\n\n```lean\n/-- the question, for a name n. -/\ndef Q (n : String) : Prop :=\n  {c['lean']}\n```\n\n"
            f"## The words\n```lean\n{words}```\n\n{entries}## The records\n`table` holds these rows, in this order. `better`: yes = `some true`, "
            f"no = `some false`, empty = `none`.\n```\n{rows}\n```")


def one(who, c, kind, model, instructions, tries, entries="", imports=()):
    module = f"LoopTests.Answers.{c['id']}{kind}"
    return lambda: loop.attempt(who, f"reason/{c['id']}{kind}", model, instructions, message(c, entries), c, NAMES, [*WORDS, *imports], module, tries)


def rehearse():
    """Three tries, unless five or more of six are solved. Then one try, and a second rehearsal."""
    loop.build(*WORDS, "LoopTests.Lemmas")
    tries = loop.TRIES
    for s in ("rehearsal", "rehearsal2"):
        loop.run([one(loop.client(), c, "Alone", OPUS, system(tries), tries) for c in challenges(s)], s)
        got = [read(RESULTS / f"reason/{c['id']}Alone.json") for c in challenges(s)]
        solved = sum(g["accepted"] for g in got)
        print(f"{s}: {solved} of {len(got)} solved with up to {tries} tries, ${sum(r['usd'] for g in got for r in g['replies']) / len(got):.2f} an attempt")
        again = s == "rehearsal" and solved >= EASY
        tries = 1 if again else tries
        if not again:
            break
    save(RESULTS / "tries.json", {"tries": tries})


# --- earlier entries --------------------------------------------------------------------------------------------------

def theorems(c):
    """Names of the theorems and lemmas of one earlier entry, in order."""
    text = loop.plain((PROJECT / f"LoopTests/Answers/{c['id']}Earlier.lean").read_text(encoding="utf-8"))
    return [f"{c['id']}.Earlier.{n}" for n in re.findall(r"\b(?:theorem|lemma)\s+([^\s:({\[]+)", text) if not n.endswith("certified")]


def settles(c, tests):
    """{theorem: test challenges it settles by itself}. Lean prints HIT and a number for each pair that works. A pair
    that Lean gives up on within the limit counts as not settled."""
    pairs = [(n, t, a) for n in theorems(c) for t in tests for a in t["right"] or [None]]
    ok, out = loop.lean("LoopTests.Scratch", f"import LoopTests.Answers.{c['id']}Earlier\nnamespace {NS}\nset_option maxHeartbeats 20000\n" + "".join(
        f"example : True := by\n  first\n  | have : Solves {t['id']}.Q {own(a)} := by first | exact {n} | simpa using {n} | exact ⟨{n}, by decide +kernel⟩\n"
        f"    trace \"HIT {i}.\"\n    trivial\n  | trivial\n" for i, (n, t, a) in enumerate(pairs)) + f"end {NS}\n")
    if not ok and any("maximum number of heartbeats" not in x and "maximum recursion depth" not in x for x in re.findall(r"(?m)^line \d+:\d+: error.*", out)):
        sys.exit("the check of the entries did not run: " + out[:500])
    hits = {}
    for i in re.findall(r"HIT (\d+)\.", out):
        n, t, _ = pairs[int(i)]
        hits.setdefault(n, []).append(t["id"])
    return hits


def entries():
    loop.build(*WORDS, "LoopTests.Questions", "LoopTests.Lemmas")
    who, cs = loop.client(), challenges("earlier")
    loop.run([one(who, c, "Earlier", SONNET, system(loop.TRIES, "writer-note.md"), loop.TRIES) for c in cs], "earlier entries")
    kept, log = [], []
    for c in cs:
        if len(kept) == KEEP or not read(RESULTS / f"reason/{c['id']}Earlier.json")["accepted"]:
            continue
        hits = settles(c, challenges("test"))
        log.append({"id": c["id"], "kept": not hits, "settles": hits})
        kept += [] if hits else [c]
    if len(kept) < ENOUGH:
        save(RESULTS / "entries.json", {"log": log, "kept": []})
        sys.exit(f"only {len(kept)} earlier entries can be used, and the rule asks for {ENOUGH}. Stop here and tell Thomas.")
    mods = [f"LoopTests.Answers.{c['id']}Earlier" for c in kept]
    names = [t for c in kept for t in theorems(c)]
    ok, out = loop.lean("LoopTests.Scratch", "".join(f"import {m}\n" for m in mods) + f"set_option format.width 110\nopen {NS}\n" + "".join(f"#check @{n}\n" for n in names))
    if not ok:
        sys.exit("cannot list the entries: " + out[:500])
    shown = "\n".join(lean_question(c) for c in kept) + "\n" + re.sub(r"(?m)^line \d+:\d+: \S+ ?", "", out).replace(f"{NS}.", "")
    save(RESULTS / "entries.json", {"log": log, "kept": [c["id"] for c in kept], "modules": mods, "names": names, "shown": shown})
    print(f"{len(kept)} earlier entries kept, with {len(names)} theorems")


def run():
    loop.build(*WORDS, "LoopTests.Questions")
    who, e, tries = loop.client(), read(RESULTS / "entries.json"), read(RESULTS / "tries.json")["tries"]
    shown = f"## Earlier entries\n```lean\n{e['shown'].strip()}\n```\n\n"
    coin, jobs = random.Random(read(DRAWN / "test.json")["seed"] + 1), []
    for c in challenges("test"):
        pair = [one(who, c, "With", OPUS, system(tries, "entries-note.md"), tries, shown, e["modules"]), one(who, c, "Alone", OPUS, system(tries), tries)]
        jobs += pair if coin.random() < 0.5 else pair[::-1]
    loop.run(jobs, "reasoning test")


if __name__ == "__main__":
    held = loop.alone()
    {"draw": draw_sets, "prove": prove, "rehearse": rehearse, "entries": entries, "run": run}[sys.argv[1]]()
