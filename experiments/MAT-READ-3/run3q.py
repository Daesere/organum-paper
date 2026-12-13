"""MAT-READ-3q step 5: 2104.10991 from LaTeX source, r1 and r2, from stage 2 on 3p's stage-1 labels, one shared definition pass,
with 3q's item unit line, P2D unit rule and stage-6 unit check.

  python3 -u run3q.py prompts     code only: a few stage-2 and stage-4 item lines
  ORG_ROUTE=sub python3 -u run3q.py run
Outputs in ~/organum-data/mat-read-3/3q/ (ORG3D_D)."""
import json
import os
import sys
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
os.environ.setdefault("ORG3D_D", str(H / "3q"))

import run3p  # noqa: E402  (run3d with the LaTeX reader; also puts the harness on sys.path)
from run3p import run3d  # noqa: E402

PAPER = "2104.10991"
run3d.labels_of = lambda run_, k: json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]


def prompts():
    r = run3p.reader(PAPER, "r1", None, run3d.labels_of("r1", PAPER))
    for uid in ("T1r3", "T2r3", "T3r2"):
        its = [it for it in r.items if it["unit"] == uid and it["kind"] == "data"][:2]
        for it in its:
            print(r.number_line(it))
    print(r._words_line(dict(its[0], what="w", s2={"words": {}})))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "prompts":
        prompts()
    elif cmd == "run":
        if run3d.ROUTE != "sub":
            sys.exit("3q runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.run([PAPER], run3d.RUNS)
    else:
        sys.exit(__doc__)
