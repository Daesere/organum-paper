"""MAT-READ-4b step 4: 2104.10991 (LaTeX) and 2103.17110 (PDF text), r1 and r2 from stage 2 on the stage-1 labels of 3p and 3c,
one shared definition pass, with the voted block reader (staged_4b).

  python3 -u run4b.py check      code only: the blocks, the labels an override can act on, the stage-2 calls and their sizes
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run4b.py run
Outputs in ~/organum-data/mat-read-4/4b/ (ORG3D_D); one line per model call in calls.jsonl. No call past LIMIT imputed $."""
import json
import os
import sys
import tempfile
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check4b-") if CHECK else str(H.parent / "mat-read-4" / "4b"))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "MAT-READ-3"))

import run3p  # noqa: E402  (run3d with the LaTeX reader; also puts the harness on sys.path)
from run3p import run3d  # noqa: E402
from organum_harness import llm, staged_3d, staged_4b  # noqa: E402

PAPERS = run3d.PAPERS                                    # 2104.10991, 2103.17110
LIMIT = 9.0                                              # imputed $ of the run; the round's ceiling is 10


def labels_of(run_, k):
    if k == "2104.10991":
        return json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]
    res = json.loads((run3d.C / f"read_{run_}" / f"{k}.json").read_text())      # 3c's, the labels 3l read 2103.17110 from
    return {c["id"]: {"label": c.get("label"), "votes": c.get("votes")} for c in res["cands"]}


run3d.labels_of = labels_of
staged_3d.Reader3d = staged_4b.Reader4b                  # run3p.reader builds this class


def guard():
    """Stop the run past LIMIT imputed $, the calls already logged included."""
    log = run3d.D / "calls.jsonl"
    spent = [sum(llm.usd(x["model"], x) for x in map(json.loads, log.read_text().splitlines())) if log.exists() else 0.0]
    add = llm.LLM._add

    def _add(self, stage, model, u):
        add(self, stage, model, u)
        with llm._GLOCK:
            spent[0] += llm.usd(model, {k: u.get(k2, 0) or 0 for k, k2 in zip(llm.KEYS, llm.API_KEYS)})
            if spent[0] > LIMIT:
                llm.STOP.set()
                raise llm.BudgetExceeded(f"imputed cost {spent[0]:.2f} passed {LIMIT}")

    llm.LLM._add = _add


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
            sys.exit("4b runs on the subscription route only (ORG_ROUTE=sub)")
        run3d.D.mkdir(parents=True, exist_ok=True)
        llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
        guard()
        run3d.run(PAPERS, run3d.RUNS)
