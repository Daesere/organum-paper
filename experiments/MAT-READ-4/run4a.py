"""MAT-READ-4a step 6: 2104.10991 from LaTeX, r1 and r2 from stage 2 on 3p's stage-1 labels, one shared definition pass, with the
block reader (staged_4a), 3r's caching layout and 3q's whole index.

  python3 -u run4a.py check      code only: the blocks, the stage-2 calls and their sizes
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run4a.py run
Outputs in ~/organum-data/mat-read-3/4a/ (ORG3D_D); one line per model call in calls.jsonl."""
import json
import os
import sys
import tempfile
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check4a-") if CHECK else str(H / "4a"))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "MAT-READ-3"))

import run3p  # noqa: E402  (run3d with the LaTeX reader; also puts the harness on sys.path)
from run3p import run3d  # noqa: E402
from organum_harness import llm, staged_3d, staged_4a  # noqa: E402

PAPER = "2104.10991"
run3d.labels_of = lambda run_, k: json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]
staged_3d.Reader3d = staged_4a.Reader4a                  # run3p.reader builds this class


def check():
    L, known = run3d.layer()
    r = run3p.reader(PAPER, "r1", L, run3d.labels_of("r1", PAPER), known=known)
    idx = r.work.index_lines(members=r.members)
    live = [it for it in r.items if it["kind"] == "data" and it["status"] is None]
    print(len(live), "numbers in", len(r.block_batches_of(live)), "blocks:",
          {r.block_id(b[0]["unit"]): len(b) for b in r.block_batches_of(live)})
    for b in r.block_batches(live):
        print(f"call: {len(b)} numbers, {len(r.block_prompt('', b, idx)):,} chars")


if __name__ == "__main__":
    if CHECK:
        check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    else:
        if run3d.ROUTE != "sub":
            sys.exit("4a runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.D.mkdir(parents=True, exist_ok=True)
        llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
        run3d.run([PAPER], run3d.RUNS)
