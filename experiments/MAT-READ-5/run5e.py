"""MAT-READ-5e: 4d's run (run4d.py: 2104.10991 and 2103.17110, r1 and r2, from stage 2 on the same stage-1 labels, retired words
left out, one shared definition pass, then the judge) with the block reader's 5e defaults (staged_5b.Reader5b): Sonnet for stage 2
on the whole index, the fill and prose-method rules, trimmed replies, 3 voted block samples. Stages 4 and 5 and the judge are 4d's.

  python3 -u run5e.py check      code only
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run5e.py run
A stopped run: the same command with ORG3D_RESUME=1; a read's stage 2 is saved (s2_{run}/{paper}.json) and not asked again, judge
verdicts are saved after every call. Outputs in ~/organum-data/mat-read-5/5e/ (ORG3D_D)."""
import json
import os
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check5e-") if CHECK else str(Path.home() / "organum-data" / "mat-read-5" / "5e"))
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))

import run4d  # noqa: E402  (4c's labels and runner, 4d's retired words; puts the harness on sys.path)
from run4c import labels_of, run3d, run3p  # noqa: E402
from organum_harness import libindex, llm, staged_3d, staged_4b, staged_5b  # noqa: E402

KEPT_S2 = ("items", "new_words", "decisions", "log")


class Reader5e(staged_5b.Reader5b):
    def __init__(self, key, text, model, work, *, run, **kw):
        super().__init__(key, text, model, work, run=run, **kw)
        self.judge_path = run3d.D / f"judge_{run}" / f"{key}.json"

    def stage2(self):
        path = run3d.D / f"s2_{self.run}" / f"{self.key}.json"
        if path.exists():
            saved = json.loads(path.read_text())
            for name in KEPT_S2:
                setattr(self, name, saved[name])
            self.m.tally = {(s, m): t for s, m, t in saved["tally"]}
            return
        super().stage2()
        path.parent.mkdir(parents=True, exist_ok=True)
        tmp = path.with_suffix(".tmp")
        tmp.write_text(json.dumps({**{n: getattr(self, n) for n in KEPT_S2}, "tally": [[s, m, t] for (s, m), t in self.m.tally.items()]},
                                  ensure_ascii=False))
        tmp.replace(path)
        print("stage2", self.run, self.key, f"${self.m.cost():.3f}", flush=True)


staged_3d.Reader3d = Reader5e                                    # run3p.reader builds this class


def check():
    L, known = run3d.layer()
    calls = 0
    for k in run3d.PAPERS:
        r = run3p.reader(k, "r1", L, labels_of("r1", k), known=known)
        assert labels_of("r1", k) and r.s2_model == llm.SONNET and r.trim and r.fill and r.own_method and not r.cut and staged_4b.VOTES == 3
        idx = r.work.index_lines(members=r.members)
        live = [it for it in r.items if it["kind"] == "data" and it["status"] is None]
        batches = r.block_batches(live)
        calls += 2 * 4 * len(batches)
        blocks = dict.fromkeys(r.block_id(it["unit"]) for it in live)
        print(k, len(live), "numbers,", len(blocks), "blocks,", len(batches), "batches; index", len(idx.splitlines()), "lines;",
              sum(f"| {q} |" in idx for q in libindex.RETIRED), "retired words in it; no block method in", len([b for b in blocks if r.several_methods(b)]))
        print("  block prompt chars per batch:", [len(r.block_prompt("", b, idx)) for b in batches])
    print("stage-2 calls, two reads of each paper (no second pass):", calls)


if __name__ == "__main__":
    if CHECK:
        check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    else:
        if run3d.ROUTE != "sub":
            sys.exit("5e runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.D.mkdir(parents=True, exist_ok=True)
        llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
        run4d.save_replies(run3d.D / "replies.jsonl")
        run3d.run(run3d.PAPERS, run3d.RUNS)
