"""MAT-READ-4d step 5: 4c's run (run4c.py: 2104.10991 and 2103.17110, r1 and r2, from stage 2 on the same stage-1 labels, staged_4c)
with step 3's retired words left out of the index and the unit list, and the definer's same-name check. Every reply is saved.

  python3 -u run4d.py check      code only: the blocks, the stage-2 calls and the retired words no longer listed
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run4d.py run
Outputs in ~/organum-data/mat-read-4/4d/ (ORG3D_D); calls.jsonl (tokens) and replies.jsonl (text), one line per call."""
import hashlib
import json
import os
import sys
import tempfile
import threading
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check4d-") if CHECK else str(Path.home() / "organum-data" / "mat-read-4" / "4d"))

import run4c  # noqa: E402  (sets the labels, the reader class and the harness path; ORG3D_D is already set)
from run4c import run3d  # noqa: E402
from organum_harness import libindex, llm  # noqa: E402

libindex.RETIRED.update(json.loads((HERE / "retired4d.json").read_text()))


def save_replies(path: Path):
    call, lock = llm.LLM.call, threading.Lock()

    def saved(self, stage, model, content, *, msgs=None, **kw):
        text = call(self, stage, model, content, msgs=msgs, **kw)
        prompt = msgs[0]["content"] if msgs else content
        with lock, path.open("a") as f:
            f.write(json.dumps({"stage": stage, "model": model, "turns": len(msgs or [1]), "prompt_sha": hashlib.sha256(str(prompt).encode()).hexdigest()[:16],
                                "reply": text}, ensure_ascii=False) + "\n")
        return text

    llm.LLM.call = saved


if __name__ == "__main__":
    if CHECK:
        L, _ = run3d.layer()
        listed = L.index_lines()
        print(len(libindex.RETIRED), "retired;", sum(f"| {q} |" in listed for q in libindex.RETIRED), "of them still in the index;",
              len(listed.splitlines()), "index lines")
        run4c.check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    else:
        if run3d.ROUTE != "sub":
            sys.exit("4d runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.D.mkdir(parents=True, exist_ok=True)
        llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
        save_replies(run3d.D / "replies.jsonl")
        run3d.run(run4c.PAPERS, run3d.RUNS)
