"""MAT-READ-4c step 4: 2104.10991 and 2103.17110, r1 and r2, from stage 2 on the same stage-1 labels as 4b, with the block rule
(staged_4c), voted blocks, one shared definition pass, and the judge with its replies saved after every call.

  python3 -u run4c.py check      code only: the blocks and the stage-2 calls
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run4c.py run
Outputs in ~/organum-data/mat-read-4/4c/ (ORG3D_D); one line per model call in calls.jsonl. No $ stop (soft ceiling)."""
import json
import os
import sys
import tempfile
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check4c-") if CHECK else str(H.parent / "mat-read-4" / "4c"))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "MAT-READ-3"))

import run3p  # noqa: E402  (run3d with the LaTeX reader; also puts the harness on sys.path)
from run3p import run3d  # noqa: E402
from organum_harness import llm, staged_3d, staged_4c  # noqa: E402

PAPERS = run3d.PAPERS                                    # 2104.10991, 2103.17110


def labels_of(run_, k):
    if k == "2104.10991":
        return json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]
    res = json.loads((run3d.C / f"read_{run_}" / f"{k}.json").read_text())      # 3c's, the labels 3l read 2103.17110 from
    return {c["id"]: {"label": c.get("label"), "votes": c.get("votes")} for c in res["cands"]}


run3d.labels_of = labels_of


class Saving(staged_4c.Reader4c):
    def __init__(self, key, text, model, work, *, run, **kw):
        super().__init__(key, text, model, work, run=run, **kw)
        self.judge_path = run3d.D / f"judge_{run}" / f"{key}.json"


staged_3d.Reader3d = Saving                              # run3p.reader builds this class


def check():
    L, known = run3d.layer()
    for k in PAPERS:
        r = run3p.reader(k, "r1", L, labels_of("r1", k), known=known)
        idx = r.work.index_lines(members=r.members)
        live = [it for it in r.items if it["kind"] == "data" and it["status"] is None]
        parts = {p: sum(bool((r.named_cell(it["cells"][0]) or ({},))[0].get(p)) for it in live if it["cells"]) for p in ("row", "column")}
        print(k, len(live), "numbers in", len(r.block_batches_of(live)), "blocks; numbers with a row / column label:", parts)
        print(f"  constant part {len(r.head(idx)):,} chars")
        for b in r.block_batches(live):
            print(f"  batch: {len(b)} numbers, {len(r.block_prompt('', b, idx)):,} chars (3 block calls + 1 numbers call)")


if __name__ == "__main__":
    if CHECK:
        check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    else:
        if run3d.ROUTE != "sub":
            sys.exit("4c runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.D.mkdir(parents=True, exist_ok=True)
        llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
        run3d.run(PAPERS, run3d.RUNS)
