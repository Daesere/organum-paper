"""Gives the 342 decisions to the organum tool, command by command, as a user would, and keeps what it says.

    python run.py enter  FOLDER [TASK ...]      a new project: the records, then the challenges
    python run.py answer FOLDER                 certify each challenge (as an AI) and hand in each saved decision
    python run.py wrong  FOLDER                 mark each record that turned out wrong
    python run.py correct FOLDER                enter the right data, and check
    python run.py settle FOLDER                 take out the answers that no longer hold, and check

Every step is a command of the tool. They run in one Python process, because starting it 1,400 times takes long."""
import contextlib, io, json, os, sys, time
from pathlib import Path

import entry
from entry import PROJECT, demo
from organum import cli

CERTIFIER, AUTHOR = "Claude Opus 5.6", "Claude Haiku 5.5"
HOW = "program benchmarks/fig2b/tables.py, from the trial's page on ClinicalTrials.gov saved 2026-12-18 to 22 ({})"


def organum(*args):
    """One command of the tool: (exit code, what it printed, seconds)."""
    start = time.time()
    sys.argv = ["organum", *args]
    class Plain(io.StringIO):                   # the tool sets how its output is encoded
        def reconfigure(self, **_): pass
    out = Plain()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
        try: cli.main(); code = 0
        except SystemExit as e: code = e.code or 0
    return code, out.getvalue(), round(time.time() - start, 1)


def must(*args):
    code, said, s = organum(*args)
    if code: raise SystemExit(f"organum {' '.join(args[:3])}: {said[-3000:]}")
    return said, s


def tasks(only=()):
    D, S = demo.saved()
    return D["arms"], [(x, a) for x, a in S if not only or x["id"] in only]


def note(name, what):
    with open(Path(".organum") / name, "a") as f: f.write(json.dumps(what, ensure_ascii=False) + "\n")


def enter(folder, *only):
    arms, S = tasks(only)
    name_of = entry.names(arms)
    sources = json.loads(Path(os.environ["SOURCES"]).read_text())
    used = {i for x, _ in S for i in x["pool"]}
    os.chdir(folder)
    print(must("new", PROJECT, "--called", "Correction demonstration")[0])
    os.chdir(PROJECT)
    must("withdraw", "--example")
    (Path(PROJECT) / "Claims.lean").unlink()
    (Path(PROJECT) / "Words.lean").write_text(entry.words())
    kinds = [x for n, t, _ in entry.COLUMNS for x in ("--type", f"{n}={t}")]
    took = 0
    for i, r in arms.items():
        if i not in used: continue
        Path("data", f"{name_of[i]}.csv").write_text(entry.table(r))
        took += must("record", f"data/{name_of[i]}.csv", "--about", f"{i}, against {r['comparator']}: one arm of a trial as posted on ClinicalTrials.gov", "--from", "program",
                     "--detail", HOW.format(sources[r["nct"]]), "--shape", "Posted", "--unseen", *kinds)[1]
    print(len(used), "records in", round(took), "s", flush=True)
    for x, _ in S: (Path(PROJECT) / entry.file_name(x)).write_text(entry.challenge(x, name_of))


def answer(folder, *only):
    _, S = tasks(only)
    os.chdir(Path(folder) / PROJECT)
    Path("/tmp/answers").mkdir(exist_ok=True)
    for x, a in S:
        t = entry.lean_name(x)
        if not Path("challenges", f"{t}.json").is_file(): said, s = must("certify", t, "--ai", CERTIFIER); note("certified.jsonl", {"task": x["id"], "seconds": s})
        f = Path("/tmp/answers") / entry.file_name(x)
        if (Path(PROJECT) / "Answers" / f.name).exists(): continue
        f.write_text(entry.answer(x, a))
        code, said, s = organum("answer", t, str(f), "--ai", AUTHOR)
        note("answered.jsonl", {"task": x["id"], "accepted": not code, "seconds": s, "said": said})
        print(x["id"], "accepted" if not code else "REFUSED " + said[:600], s, "s", flush=True)


def check(name):
    """Check everything, and keep what the tool says and what it wrote down."""
    code, said, s = organum("check", "--claims")
    Path(".organum", f"{name}.txt").write_text(said)
    for f in ("check.json", "again.json"):
        if Path(".organum", f).is_file(): Path(".organum", f"{name}-{f}").write_bytes(Path(".organum", f).read_bytes())
    print(f"{name}: exit {code}, {s} s", flush=True)


def wrong(folder):
    """The mark that each corrected record was wrong. The new data are not in yet."""
    arms, _ = tasks()
    name_of, F = entry.names(arms), demo.fixes()
    os.chdir(Path(folder) / PROJECT)
    check("before")
    for i, f in F.items():
        if Path("data", f"{name_of[i]}.csv").is_file():
            said, s = must("withdraw", name_of[i], "--wrong", f["reason"])
            note("wrong.jsonl", {"record": i, "name": name_of[i], "seconds": s, "said": said})
    check("marked")


def correct(folder):
    """The right data under the same names."""
    arms, _ = tasks()
    name_of = entry.names(arms)
    os.chdir(Path(folder) / PROJECT)
    for i, f in demo.fixes().items():
        d = Path("data", f"{name_of[i]}.csv")
        if d.is_file(): d.write_text(entry.table(f["record"]))
    print(must("record", "--unseen")[0][-300:])
    check("corrected")


def settle(folder):
    """Take out each answer that the tool says no longer holds, and check what is left."""
    os.chdir(Path(folder) / PROJECT)
    found = json.loads(Path(".organum", "corrected-again.json").read_text())["claims"]
    Path("fallen").mkdir(exist_ok=True)
    for n, c in found.items():
        if c["verdict"] != "proved":
            f = Path(PROJECT, "Answers", n.split(".")[-2] + ".lean")
            f.rename(Path("fallen") / f.name)
    check("settled")


if __name__ == "__main__": {"enter": enter, "answer": answer, "wrong": wrong, "correct": correct, "settle": settle}[sys.argv[1]](*sys.argv[2:])
