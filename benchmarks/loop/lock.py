"""The lock of the loop tests.

  lock.py page    writes CERTIFY.md: every challenge drawn so far, in English and in Lean, for a person to read
  lock.py close   the person certifies them: writes the fingerprint of every file that the tests depend on to lock.json
  lock.py check   stops if one of them has changed since"""
import sys
import time

import loop
import reason
from loop import HERE, PROJECT, read, save

LEAN = "Row Words Lemmas Questions RowAll All RowRun RunWords KindsWords Scored HaikuClaim HaikuTest".split()


def files():
    fs = [*HERE.glob("*.py"), *HERE.glob("prompts/*"), *HERE.glob("drawn/*"), *HERE.glob("sources/*"), *(HERE / f"results/{n}.json" for n in ("tries", "haiku-practice", "harder")), *(HERE.parent.parent / f for f in ("PaperClaims.lean", "loop-tests/start.sh", "loop-tests/CERTIFY.md")),
          *(PROJECT / f"LoopTests/{n}.lean" for n in LEAN), *(PROJECT / f for f in ("data/arms.csv", "data/all.csv", "lean-toolchain", "lake-manifest.json", "lakefile.toml"))]
    return {str(f.relative_to(HERE.parent.parent)): loop.sha(f) for f in sorted(fs) if f.exists()}


def text(name):
    return (PROJECT / f"LoopTests/{name}.lean").read_text(encoding="utf-8")


def page():
    import run
    out = ["# What you certify\n\nYou certify that each question in Lean asks what its English says. Lean decides everything after that. No answer is shown here.\n",
           f"## The words of the 30 diabetes questions\n\n```lean\n{text('Row')}{text('Words')}```\n\n## The 30 diabetes questions\n"]
    out += [f"**{c['id']}.** {c['english']}\n\n```lean\n{c['lean']}\n```\n" for c in reason.challenges("test")]
    c = read(run.CASE)
    out += [f"## The full run\n\n{run.english(c)}\n\nNew records it accepts: {run.rule(c)}.\n\n```lean\n{text('RunWords')}```\n"]
    if (HERE / "drawn/haiku-test.json").exists():
        out += [f"## The words of the Haiku questions\n\n```lean\n{text('RowAll')}{text('All')}```\n\n## The 30 Haiku questions\n"]
        out += [f"**{c['id']}.** {c['english']}\n\n```lean\n{c['lean']}\n```\n" for c in read(HERE / "drawn/haiku-test.json")["challenges"]]
    save(HERE.parent.parent / "loop-tests/CERTIFY.md", "\n".join(out))
    print("Read loop-tests/CERTIFY.md")


def close():
    if (HERE / "lock.json").exists():
        sys.exit("already locked")
    save(HERE / "lock.json", {"at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "files": files()})
    print("locked")


def check():
    if not (HERE / "lock.json").exists():
        sys.exit("nothing is certified yet")
    then, now = read(HERE / "lock.json")["files"], files()
    changed = sorted(f for f in {*then, *now} if then.get(f) != now.get(f))
    if changed:
        sys.exit(f"Stopped: changed since the lock: {', '.join(changed)}")


if __name__ == "__main__":
    {"page": page, "close": close, "check": check}[sys.argv[1]]()
