"""MAT-READ-3r step 4: 3q's run again (2104.10991 from LaTeX, r1 and r2 from stage 2 on 3p's stage-1 labels, one shared definition
pass) with each prompt's constant part first and cached, stage 2 shown the union of the 15 nearest index lines per number and
slot, and up to 50 numbers per stage-2 call under 30k tokens (estimated). Models, judge and voting as in 3q.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run3r.py run
Outputs in ~/organum-data/mat-read-3/3r/ (ORG3D_D); one line per model call in calls.jsonl."""
import json
import os
import sys
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
os.environ.setdefault("ORG3D_D", str(H / "3r"))

import run3p  # noqa: E402  (run3d with the LaTeX reader; also puts the harness on sys.path)
from run3p import run3d  # noqa: E402
from organum_harness import llm, staged_3d  # noqa: E402

PAPER = "2104.10991"
run3d.labels_of = lambda run_, k: json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]
staged_3d.Reader3d.index_n = 15
staged_3d.Reader3d.batch_tokens = 30000
staged_3d.Reader3d.batch_items = 50

if __name__ == "__main__":
    if sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    if run3d.ROUTE != "sub":
        sys.exit("3r runs on the subscription route only (ORG_ROUTE=sub)")
    run3d.D.mkdir(parents=True, exist_ok=True)
    llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
    run3d.run([PAPER], run3d.RUNS)
