"""Fig. 2(b) follow-up (DRAFT, designed after the pilots and after the complexity test was locked; runs
only after the locked Haiku results): near misses varied with the total checks held fixed.

    python cx_near.py ARMS.jsonl OUT.json EXCLUDE.json ...

Same kinds, words, harness and counting rules as the locked complexity test (cx.py is imported, not
changed). Every task has C_all within a factor 1.15 of 800. Near misses (records that would take the
pick, or end an abstention, if one of their condition checks flipped) are 0, 1, 2 or 4: 60 tasks at
each, 10 per kind, with the same abstention mix as the locked test. Seed 20261227; no task repeats a
task of the files given.
"""
import json, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cx  # noqa: E402

NEARS = [0, 1, 2, 4]


def main(arms, out, *exclude):
    X, arms_used = [], {}
    tmp = Path(out).with_suffix(".part.json")
    for k, c in enumerate(NEARS):
        cx.SEED = 20261227 + k
        cx.LEVELS = [800]
        cx.NEAR = [c, c, c, c]
        cx.tasks(arms, str(tmp), *exclude, *([str(Path(out))] if X else []))
        D = json.loads(tmp.read_text())
        for x in D["tasks"]:
            x["id"] = f"nm-{c}-{x['kind']}-{x['rank']:02d}"
            x["level"] = c          # the axis of this follow-up is the near-miss count
            X.append(x)
        arms_used.update(D["arms"])
        Path(out).write_text(json.dumps({"tasks": X}))   # so later near levels avoid these tasks too
    tmp.unlink()
    Path(out).write_text(json.dumps({"seed": 20261227, "levels": NEARS, "kinds": cx.KINDS, "axis": "near misses, C_all = 800",
                                     "stages": {"claude-haiku-5-5": [NEARS, 10, ["prompt", "selfcheck", "gated"]]},
                                     "cols": ["age"], "tasks": X, "arms": arms_used}, indent=1, default=str))
    print(len(X), "tasks")


if __name__ == "__main__":
    main(*sys.argv[1:])
