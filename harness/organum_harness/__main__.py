"""Command line: `python -m organum_harness {challenge,check,score,tables} ...`."""
import argparse
import json
import sys
from pathlib import Path

from . import core, tables

PACKAGE = Path(__file__).resolve().parents[2]


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="organum_harness")
    sub = p.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("challenge", help="fix groups, draw, write the challenge")
    c.add_argument("--rows", type=Path, required=True, help="JSON list of rows")
    c.add_argument("--sources", type=Path, required=True,
                   help='JSON object: source number -> {"name": ..., "locator": ...}')
    c.add_argument("--group-by", required=True, help="comma-separated feature names")
    c.add_argument("--unit", required=True, help="a Lean term of type Organum.U, e.g. Organum.U.one")
    c.add_argument("--fraction", type=float, required=True)
    c.add_argument("--seed", type=int, required=True)
    c.add_argument("--data-version", required=True)
    c.add_argument("--level", default="9/10", help="k/n: the band must cover k of n")
    c.add_argument("--out", type=Path, required=True)
    k = sub.add_parser("check", help="check an answer by compiling it")
    k.add_argument("--out", type=Path, required=True)
    k.add_argument("--answer", type=Path, required=True)
    s = sub.add_parser("score", help="score the checked answer on the hidden cases")
    s.add_argument("--out", type=Path, required=True)
    t = sub.add_parser("tables", help="rebuild every experiment table from stored results")
    t.add_argument("--root", type=Path, default=PACKAGE / "experiments")
    a = p.parse_args(argv)
    lean = core.Lean(PACKAGE)
    if a.cmd == "challenge":
        rows = [core.Row.from_dict(d) for d in json.loads(a.rows.read_text())]
        g = core.fix_groups(rows, a.group_by.split(","))
        d = core.draw(g, a.fraction, a.seed)
        src = {int(k): (v["name"], v["locator"]) for k, v in json.loads(a.sources.read_text()).items()}
        level = tuple(int(x) for x in a.level.split("/"))
        core.write_challenge(a.out, rows, g, d, a.unit, a.data_version, src, level)
        print((a.out / "public" / "draw.json").read_text(), end="")
        return 0
    if a.cmd == "check":
        r = core.check(a.out, a.answer.read_text(), lean)
        print(json.dumps(r, indent=1))
        return 0 if r["accepted"] else 1
    if a.cmd == "score":
        print(json.dumps(core.score(a.out, lean), indent=1))
        return 0
    for path in tables.rebuild(a.root):
        print(path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
